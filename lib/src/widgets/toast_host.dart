import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../theme/theme_context.dart';
import 'button.dart';
import 'frame_drain.dart';
import 'glass_surface.dart';
import 'pop_transition.dart';
import 'ring_progress.dart';

/// 通知严重级别。
/// Toast severity levels.
enum CToastType { info, ok, warn, err }

/// 动作回调上下文：由动作自行决定是否关闭。
/// Action context; the action decides whether to dismiss.
class CToastActionContext {
  const CToastActionContext({required this.dismiss});

  final VoidCallback dismiss;
}

/// toast 尾部动作（撤销类交互）。
/// Toast trailing action (undo-style interaction).
class CToastAction {
  const CToastAction({required this.label, this.icon, required this.onTap});

  final String label;
  final Widget? icon;
  final void Function(CToastActionContext ctx) onTap;
}

/// 通知数据模型。
/// Toast notification model.
class CToastItem {
  const CToastItem({
    required this.id,
    required this.message,
    this.type = CToastType.info,
    this.key,
    this.actions = const [],
    this.remain = 100,
    this.seconds,
  });

  final String id;
  final String message;
  final CToastType type;

  /// 顶替键：同槽未退场的同 key 旧条会被新条顶掉。
  /// Supersede key; a live item with the same key exits when a new one arrives.
  final String? key;

  final List<CToastAction> actions;

  /// 剩余比例 0-100，驱动头部倒计时环；常驻 toast 恒 100。
  /// Remaining ratio 0-100 for the countdown ring; sticky toasts stay at 100.
  final double remain;

  /// 剩余整秒（环内数字）；常驻 toast 为 null。
  /// Remaining whole seconds inside the ring; null for sticky toasts.
  final int? seconds;

  CToastItem copyWith({double? remain, int? seconds}) {
    return CToastItem(
      id: id,
      message: message,
      type: type,
      key: key,
      actions: actions,
      remain: remain ?? this.remain,
      seconds: seconds ?? this.seconds,
    );
  }
}

class _Countdown {
  _Countdown({required this.duration, required this.remaining});

  final Duration duration;
  Duration remaining;
  bool paused = false;
}

/// 管理活动通知的控制器。
/// Controller managing active toast items.
class CToastController extends ChangeNotifier {
  static const Duration _defaultLifetime = Duration(milliseconds: 2600);

  /// 动作上限：再多胶囊就挤了，小屏尤甚。
  /// Action cap; the pill gets crowded beyond this.
  static const int actionsMax = 2;

  final List<CToastItem> _items = [];
  final Set<String> _exiting = {};
  final Map<String, _Countdown> _countdowns = {};
  int _seq = 0;

  // 逐帧时钟由宿主提供（TickerProvider）：宿主离开时会随 TickerMode 静音，
  // 控制器自己不持有 vsync。暂停只吞帧不扣时间，与 Web 的 rAF 同语义。
  // The frame clock is supplied by the host so TickerMode can mute it.
  Ticker? _ticker;
  Duration _lastElapsed = Duration.zero;

  List<CToastItem> get items => List.unmodifiable(_items);

  bool isExiting(String id) => _exiting.contains(id);

  /// 宿主把自带的 ticker 挂上来；新宿主接管时停掉旧宿主的 ticker。
  /// The host mounts its ticker here; a new host takes over and stops the previous one.
  void bindTicker(Ticker ticker) {
    if (identical(_ticker, ticker)) return;
    _ticker?.stop();
    _ticker = ticker;
    if (_countdowns.isNotEmpty) _startTicker();
  }

  /// 宿主卸载时只解绑自己绑定的 ticker，避免误清已被新宿主接管的 ticker。
  /// Unbinds only the ticker this host bound, never a newer host's ticker.
  void unbindTicker(Ticker ticker) {
    if (!identical(_ticker, ticker)) return;
    _ticker?.stop();
    _ticker = null;
    _lastElapsed = Duration.zero;
  }

  void show(
    String message, {
    CToastType type = CToastType.info,
    Duration duration = _defaultLifetime,
    String? key,
    List<CToastAction> actions = const [],
  }) {
    // 同 key 顶替：旧条立即走退场，新条顶上，不叠条。
    // Supersede: the old item exits right away so repeat feedback never stacks.
    if (key != null) {
      final stale = _items
          .where((e) => e.key == key && !_exiting.contains(e.id))
          .map((e) => e.id)
          .toList();
      for (final id in stale) {
        dismiss(id);
      }
    }

    final id = 'toast_${_seq++}';
    final timed = duration > Duration.zero;

    _items.add(
      CToastItem(
        id: id,
        message: message,
        type: type,
        key: key,
        actions: actions.take(actionsMax).toList(growable: false),
        seconds: timed ? _secondsOf(duration) : null,
      ),
    );
    if (timed) {
      _countdowns[id] = _Countdown(duration: duration, remaining: duration);
      _startTicker();
    }
    notifyListeners();
  }

  /// 标记退场动画，动画完由宿主回调 [finalizeDismiss] 移除。
  /// Marks the exit animation; the host removes via [finalizeDismiss].
  void dismiss(String id) {
    if (_exiting.contains(id)) return;
    if (!_items.any((e) => e.id == id)) return;
    _countdowns.remove(id);
    _exiting.add(id);
    notifyListeners();
  }

  /// 悬停暂停/恢复该条的倒计时；普通 toast 不吃指针，不会走到这里。
  /// Pauses or resumes one countdown; plain toasts are click-through.
  void setPaused(String id, bool paused) {
    final countdown = _countdowns[id];
    if (countdown == null || countdown.paused == paused) return;
    countdown.paused = paused;
  }

  /// 退场动画播完，从队列移除。
  /// Removes an item once its exit animation finished.
  void finalizeDismiss(String id) {
    final before = _items.length;
    _items.removeWhere((e) => e.id == id);
    _exiting.remove(id);
    _countdowns.remove(id);
    if (_items.length != before) notifyListeners();
  }

  int _secondsOf(Duration duration) => (duration.inMilliseconds / 1000).ceil();

  void _startTicker() {
    final ticker = _ticker;
    if (ticker == null || ticker.isActive) return;
    _lastElapsed = Duration.zero;
    ticker.start();
  }

  void _onTick(Duration elapsed) {
    final delta = elapsed - _lastElapsed;
    _lastElapsed = elapsed;

    var changed = false;
    for (final entry in _countdowns.entries.toList()) {
      final id = entry.key;
      final countdown = entry.value;
      final index = _items.indexWhere((e) => e.id == id);
      if (index < 0 || _exiting.contains(id)) {
        _countdowns.remove(id);
        continue;
      }
      if (countdown.paused) continue;

      countdown.remaining -= delta;
      if (countdown.remaining < Duration.zero) {
        countdown.remaining = Duration.zero;
      }

      final remain =
          countdown.remaining.inMicroseconds /
          countdown.duration.inMicroseconds *
          100;
      final item = _items[index];
      final seconds = _secondsOf(countdown.remaining);
      if ((item.remain - remain).abs() > 0.01 || item.seconds != seconds) {
        _items[index] = item.copyWith(remain: remain, seconds: seconds);
        changed = true;
      }
      // 归零即进退场：复用 dismiss 的路径，宿主按同一动画移除。
      // Zero time starts the exit through the same path as a manual dismiss.
      if (countdown.remaining == Duration.zero) {
        _countdowns.remove(id);
        _exiting.add(id);
        changed = true;
      }
    }

    if (_countdowns.isEmpty) _ticker?.stop();
    if (changed) notifyListeners();
  }
}

/// 毛玻璃通知堆叠宿主。
/// Glass toast stack host.
class CToastHost extends StatefulWidget {
  const CToastHost({
    super.key,
    required this.controller,
    this.alignment = Alignment.bottomCenter,
    this.padding,
  });

  final CToastController controller;
  final Alignment alignment;
  final EdgeInsetsGeometry? padding;

  @override
  State<CToastHost> createState() => _CToastHostState();
}

class _CToastHostState extends State<CToastHost>
    with SingleTickerProviderStateMixin {
  // 宿主自持 vsync：随 TickerMode 静音，页面不可见时倒计时不再占帧。
  // Host-owned vsync honours TickerMode, so hidden pages stop burning frames.
  late final Ticker _ticker = createTicker(_handleTick);

  /// 把帧回调转发给当前 controller，控制器切换后 ticker 仍驱动新控制器。
  /// Forwards ticks to the current controller so a swapped controller still counts down.
  void _handleTick(Duration elapsed) {
    widget.controller._onTick(elapsed);
  }

  /// 上一次通知时队列是否为空，用来识别最后一条通知离开的时刻。
  /// Whether the queue was empty at the previous notification; identifies when the last toast leaves.
  var _wasEmpty = true;

  /// 最后一条通知退场后排水，让气泡模糊读背景用的整页离屏纹理到期。
  /// Drains once the last toast has left so the window-sized offscreen texture
  /// read by the bubble blur expires.
  void _handleControllerChanged() {
    final isEmpty = widget.controller.items.isEmpty;
    if (isEmpty && !_wasEmpty) {
      drainFrames();
    }
    _wasEmpty = isEmpty;
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
    widget.controller.bindTicker(_ticker);
  }

  @override
  void didUpdateWidget(covariant CToastHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      oldWidget.controller.unbindTicker(_ticker);
      widget.controller.addListener(_handleControllerChanged);
      widget.controller.bindTicker(_ticker);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    widget.controller.unbindTicker(_ticker);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final motion = context.cMotion;
    final fromTop = widget.alignment.y < 0;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final items = widget.controller.items;
        if (items.isEmpty) return const SizedBox.shrink();

        return Align(
          alignment: widget.alignment,
          child: Padding(
            padding: widget.padding ?? EdgeInsets.all(sp.sp4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) SizedBox(height: sp.sp2),
                  // 按 id 定 key：移除一条后其余条目不能顶替上一条的退场 State，
                  // 否则 CPopTransition 会停在 dismissed 且不再回调 onExited（永不消失）。
                  // Keyed by id: a removed row must not hand its dismissed exit state
                  // to the row sliding into its slot, which would never fire onExited.
                  _ToastHitArea(
                    key: ValueKey(items[i].id),
                    enabled: items[i].actions.isNotEmpty,
                    onHover: (hovering) =>
                        widget.controller.setPaused(items[i].id, hovering),
                    child: CPopTransition(
                      open: !widget.controller.isExiting(items[i].id),
                      enter: CPopSpec(
                        duration: motion.microLg,
                        curve: motion.easePop,
                        offset: Offset(0, fromTop ? -10 : 10),
                      ),
                      exit: CPopSpec(
                        duration: motion.microLg,
                        curve: motion.ease,
                        offset: Offset(0, fromTop ? -8 : 8),
                      ),
                      onExited: () =>
                          widget.controller.finalizeDismiss(items[i].id),
                      child: _ToastBubble(
                        item: items[i],
                        colors: colors,
                        radii: radii,
                        sp: sp,
                        shadows: shadows,
                        onAction: (action) => action.onTap(
                          CToastActionContext(
                            dismiss: () =>
                                widget.controller.dismiss(items[i].id),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 指针闸门：关闭时整块穿透，开启时上报悬停供暂停倒计时。
/// Pointer gate: click-through when disabled, hover-reporting when enabled.
class _ToastHitArea extends StatelessWidget {
  const _ToastHitArea({
    super.key,
    required this.enabled,
    required this.onHover,
    required this.child,
  });

  final bool enabled;
  final ValueChanged<bool> onHover;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return IgnorePointer(child: child);
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      cursor: SystemMouseCursors.basic,
      child: child,
    );
  }
}

class _ToastBubble extends StatelessWidget {
  const _ToastBubble({
    required this.item,
    required this.colors,
    required this.radii,
    required this.sp,
    required this.shadows,
    required this.onAction,
  });

  final CToastItem item;
  final dynamic colors;
  final dynamic radii;
  final dynamic sp;
  final dynamic shadows;
  final void Function(CToastAction action) onAction;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color iconColor) = switch (item.type) {
      CToastType.ok => (Icons.check_circle, colors.success as Color),
      CToastType.err => (Icons.error, colors.danger as Color),
      CToastType.warn => (Icons.warning, colors.warning as Color),
      CToastType.info => (Icons.info, colors.info as Color),
    };
    final seconds = item.seconds;

    return CGlassSurface(
      borderRadius: radii.borderFull,
      boxShadow: shadows.pop,
      padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: sp.sp2,
        children: [
          // 带动作且计时：头部换倒计时环；常驻无时限保留语义图标，不出空环。
          // Timed action toasts swap in the ring; sticky ones keep the icon.
          if (item.actions.isNotEmpty && seconds != null)
            _ToastCountdownRing(
              remain: item.remain,
              seconds: seconds,
              colors: colors,
            )
          else
            Icon(icon, size: sp.iconSm, color: iconColor),
          Flexible(
            child: Text(
              item.message,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                fontSize: 13,
                color: colors.ink,
              ),
            ),
          ),
          for (final action in item.actions)
            CButton(
              label: action.label,
              leading: action.icon,
              size: CButtonSize.sm,
              onPressed: () => onAction(action),
            ),
        ],
      ),
    );
  }
}

/// 头部倒计时环：20px 环内套剩余秒数。
/// Countdown ring with the remaining seconds nested inside.
class _ToastCountdownRing extends StatelessWidget {
  const _ToastCountdownRing({
    required this.remain,
    required this.seconds,
    required this.colors,
  });

  final double remain;
  final int seconds;
  final dynamic colors;

  @override
  Widget build(BuildContext context) {
    // 20px 环内腔约 16px，两位数起缩字防顶环；height:1 消掉行高留白使字形居中。
    // Digits shrink from two digits up; height 1 removes the line-gap slack.
    final fontSize = switch (seconds.toString().length) {
      1 => 12.0,
      2 => 10.5,
      _ => 9.0,
    };

    return SizedBox.square(
      dimension: 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 逐帧驱动，关掉补间否则环始终落后一帧。
          // Per-frame driven; tweening would leave the ring one frame behind.
          CRingProgress(
            value: remain,
            size: 20,
            strokeWidth: 2,
            animate: false,
          ),
          Text(
            '$seconds',
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: fontSize,
              height: 1,
              fontWeight: FontWeight.w500,
              color: colors.ink2 as Color,
              // 显式比例行距：Material 文本继承 even，会把取整行高上下均分，
              // 把秒数整体压低约 1px；主题字距也会让秒数多出尾隙。
              // Explicit proportional leading; inherited even plus theme tracking
              // sit the seconds ~1px low and off-centre.
              leadingDistribution: TextLeadingDistribution.proportional,
              letterSpacing: 0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
