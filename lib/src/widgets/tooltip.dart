import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'frame_drain.dart';
import 'glass_surface.dart';
import 'transient_overlay.dart';

/// 气泡提示方位。
/// Tooltip placement side.
enum CTooltipPlacement { above, below, left, right }

/// 触摸抬起后提示的默认保留时长，与 Material `Tooltip.showDuration` 默认值一致。
/// Default linger time after a touch release, matching Material `Tooltip.showDuration`.
const _defaultShowDuration = Duration(milliseconds: 1500);

/// 鼠标移出后提示的默认保留时长，与 Material `Tooltip.exitDuration` 默认值一致。
/// Default linger time after the mouse exits, matching Material `Tooltip.exitDuration`.
const _defaultExitDuration = Duration(milliseconds: 100);

/// 可触发长按提示的指针设备；鼠标由 hover 触发，不参与长按。
/// Pointer devices that can trigger the long-press tooltip; mice trigger via hover instead.
const _longPressDevices = <PointerDeviceKind>{
  PointerDeviceKind.touch,
  PointerDeviceKind.stylus,
  PointerDeviceKind.invertedStylus,
  PointerDeviceKind.trackpad,
  PointerDeviceKind.unknown,
};

/// 轻量毛玻璃气泡提示。
/// Lightweight glass tooltip.
class CTooltip extends StatefulWidget {
  const CTooltip({
    super.key,
    this.message,
    required this.child,
    this.rich,
    this.placement = CTooltipPlacement.below,
    this.waitDuration = const Duration(milliseconds: 120),
    this.showDuration = _defaultShowDuration,
    this.exitDuration = _defaultExitDuration,
    this.disabled = false,
    this.overlayResolver,
  });

  /// 提示文案，为空或 null 时不显示。
  /// Tooltip text; hidden when null or empty.
  final String? message;
  final Widget child;
  final CTooltipPlacement placement;

  /// 显示前等待时长，悬停与长按共用。
  /// Delay before showing, shared by hover and long press.
  final Duration waitDuration;

  /// 触摸长按松手后提示继续显示的时长。
  /// How long the tooltip stays visible after a touch long press is released.
  final Duration showDuration;

  /// 鼠标移出后提示继续显示的时长。
  /// How long the tooltip stays visible after the mouse exits.
  final Duration exitDuration;

  final bool disabled;

  /// 自定义浮层宿主解析器，供位于 Navigator Overlay 子树之外的调用方使用
  /// （例如窗口标题栏等全局装饰层）；返回 null 时不展示提示。
  /// Custom overlay host resolver for callers outside the Navigator Overlay subtree
  /// (e.g. global chrome such as the window title bar). Returning null hides the tooltip.
  final OverlayState? Function()? overlayResolver;

  /// 富文本面板主体，空时回退纯文本。
  /// Rich panel body; falls back to plain text when null.
  final Widget? rich;

  @override
  State<CTooltip> createState() => _CTooltipState();
}

class _CTooltipState extends State<CTooltip> {
  static const _gap = 8.0;
  static const _edge = 8.0;

  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;
  CTransientOverlayHandle? _handle;

  /// 显示前等待定时器，悬停与长按共用。
  /// Wait-before-show timer shared by hover and long press.
  Timer? _showTimer;

  /// 收起前延迟定时器，用于鼠标移出与触摸松手。
  /// Delayed-dismiss timer used by mouse exit and touch release.
  Timer? _dismissTimer;

  late CTooltipPlacement _placement;

  /// 浮层位置相对默认居中锚点的视口内修正量。
  /// Viewport correction applied to the default centered anchor.
  var _edgeShift = Offset.zero;

  /// 首次布局完成并确定最终方位前保持透明，避免默认方位先闪一帧。
  /// Stay transparent until the first layout resolves the final placement, avoiding a one-frame flash.
  var _ready = false;

  bool get _open => _entry != null;

  void _show() {
    final message = widget.message;
    if (widget.disabled || ((message == null || message.isEmpty) && widget.rich == null)) {
      return;
    }
    // 同一实例只保留一条浮层：hover 与长按可能先后触发，重复插入会复用 _tipKey。
    // Keep a single overlay per instance: hover and long-press can both fire and reuse _tipKey.
    _showTimer?.cancel();
    _showTimer = null;
    // 重新触发显示时取消待执行的收起，避免延迟定时器关掉刚显示的浮层。
    // Re-triggering show cancels any pending dismiss so a delayed timer cannot close the panel.
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_open) {
      return;
    }
    _placement = widget.placement;
    _edgeShift = Offset.zero;
    _ready = false;
    _showTimer = Timer(widget.waitDuration, () {
      if (!mounted || _entry != null) {
        return;
      }
      // 浮层宿主在插入前确定：自定义解析器返回 null 时直接放弃本次提示。
      // Resolve the host before creating the entry: a null custom host skips this tooltip.
      final resolver = widget.overlayResolver;
      final OverlayState? overlay;
      if (resolver != null) {
        overlay = resolver();
        if (overlay == null) {
          return;
        }
      } else {
        overlay = Overlay.of(context);
      }
      // 测量键随浮层实例创建，旧浮层延迟移除期间不会与新浮层复用同一个 key。
      // The measuring key is per overlay entry, so a deferred removal cannot share it with a newer panel.
      final tipKey = GlobalKey();
      final entry = OverlayEntry(
        builder: (overlayContext) => _buildPanel(overlayContext, tipKey),
      );
      _entry = entry;
      _handle = CTransientOverlay.register(
        overlay: overlay,
        dismissNow: _hide,
      );
      overlay.insert(entry);
      WidgetsBinding.instance.addPostFrameCallback((_) => _flipIfNeeded(tipKey, entry));
    });
  }

  /// 立即收起提示并取消待执行的显示/收起定时器。
  /// Hide the tooltip immediately and cancel pending show/dismiss timers.
  void _hide() {
    _showTimer?.cancel();
    _showTimer = null;
    _dismissTimer?.cancel();
    _dismissTimer = null;
    _removeEntry();
  }

  /// 延迟收起提示；延迟期间再次触发显示会取消待执行的收起。
  /// Hide the tooltip after [delay]; showing again cancels the pending hide.
  void _hideAfter(Duration delay) {
    _showTimer?.cancel();
    _showTimer = null;
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (!_open || delay <= Duration.zero) {
      _removeEntry();
      return;
    }
    _dismissTimer = Timer(delay, () {
      _dismissTimer = null;
      _removeEntry();
    });
  }

  /// 移除当前浮层；移除动作延后到事件分发结束后执行。
  /// Remove the current overlay entry after the current dispatch ends.
  void _removeEntry() {
    final entry = _entry;
    if (entry == null) {
      return;
    }
    // 指针事件/鼠标设备更新阶段同步移除带 MouseRegion 的浮层会触发
    // MouseTracker 重入断言，延后到当前事件分发结束后再移除。
    // Removing an overlay with MouseRegion during pointer/mouse device updates triggers
    // a MouseTracker reentry assertion; defer removal until the current dispatch ends.
    //
    // 延迟期间保留 _entry 引用，阻止再次插入浮层：否则新旧两个浮层会同时挂在树上，
    // 同一测量 key 会被两个 widget 使用并触发 "Multiple widgets used the same GlobalKey"。
    // Keep _entry during the deferred removal so no second panel is inserted; otherwise two panels
    // coexist and reuse the same measuring key, tripping the duplicate-GlobalKey assertion.
    scheduleMicrotask(() {
      if (!identical(_entry, entry)) {
        return;
      }
      _entry = null;
      final handle = _handle;
      _handle = null;
      handle?.markRemoved();
      // 只要 entry 仍在 Overlay 列表里就必须移除；mounted 只是当前有没有被构建，
      // 插入后首帧前或临时卸载时移除也要真正从列表摘掉，否则会残留无法再移除的僵尸浮层。
      // Remove whenever the entry is still listed; mounted only means it is currently built.
      // Skipping removal before the first build or while unbuilt leaks a permanent zombie entry.
      removeOverlayEntry(entry);
    });
  }

  void _flipIfNeeded(GlobalKey tipKey, OverlayEntry entry) {
    // 旧浮层的延迟测量回调不能在新浮层出现后继续重试，否则会每帧自旋。
    // A stale measuring callback must stop once the entry is replaced, or it spins every frame.
    if (!mounted || !identical(_entry, entry)) return;
    final box = context.findRenderObject() as RenderBox?;
    final tip = tipKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || tip == null || !tip.hasSize) {
      // 布局尚未完成时重试，期间保持透明。
      // Retry while layout is incomplete; keep the panel transparent meanwhile.
      WidgetsBinding.instance.addPostFrameCallback((_) => _flipIfNeeded(tipKey, entry));
      return;
    }
    final origin = box.localToGlobal(Offset.zero);
    final screen = MediaQuery.sizeOf(tipKey.currentContext ?? context);
    final room = (
      above: origin.dy,
      below: screen.height - origin.dy - box.size.height,
      left: origin.dx,
      right: screen.width - origin.dx - box.size.width,
    );
    final need = (
      above: tip.size.height + _gap + _edge,
      below: tip.size.height + _gap + _edge,
      left: tip.size.width + _gap + _edge,
      right: tip.size.width + _gap + _edge,
    );
    final flipped = switch (_placement) {
      CTooltipPlacement.above =>
        room.above < need.above && room.below > room.above
            ? CTooltipPlacement.below
            : _placement,
      CTooltipPlacement.below =>
        room.below < need.below && room.above > room.below
            ? CTooltipPlacement.above
            : _placement,
      CTooltipPlacement.left =>
        room.left < need.left && room.right > room.left
            ? CTooltipPlacement.right
            : _placement,
      CTooltipPlacement.right =>
        room.right < need.right && room.left > room.right
            ? CTooltipPlacement.left
            : _placement,
    };
    // 先按最终方位求默认居中位置，再把两轴贴边夹进屏幕。
    // Resolve the default centered anchor for the final placement, then clamp both axes into the screen.
    final centerX = origin.dx + box.size.width / 2;
    final centerY = origin.dy + box.size.height / 2;
    final desired = switch (flipped) {
      CTooltipPlacement.above => Offset(
        centerX - tip.size.width / 2,
        origin.dy - _gap - tip.size.height,
      ),
      CTooltipPlacement.below => Offset(
        centerX - tip.size.width / 2,
        origin.dy + box.size.height + _gap,
      ),
      CTooltipPlacement.left => Offset(
        origin.dx - _gap - tip.size.width,
        centerY - tip.size.height / 2,
      ),
      CTooltipPlacement.right => Offset(
        origin.dx + box.size.width + _gap,
        centerY - tip.size.height / 2,
      ),
    };
    final edgeShift = Offset(
      _clampAxis(desired.dx, tip.size.width, screen.width) - desired.dx,
      _clampAxis(desired.dy, tip.size.height, screen.height) - desired.dy,
    );
    final reveal = !_ready;
    if (flipped == _placement && edgeShift == _edgeShift && !reveal) {
      return;
    }
    setState(() {
      _placement = flipped;
      _edgeShift = edgeShift;
      _ready = true;
    });
    entry.markNeedsBuild();
  }

  /// 将单轴坐标夹进屏幕边距内，面板超出屏幕时贴起始边。
  /// Clamp one axis into the screen edge margin; pin to the leading edge when the panel exceeds the screen.
  static double _clampAxis(double desired, double extent, double viewport) {
    final max = viewport - extent - _edge;
    if (max <= _edge) {
      return _edge;
    }
    return desired.clamp(_edge, max).toDouble();
  }

  Widget _buildPanel(BuildContext overlayContext, GlobalKey tipKey) {
    final colors = overlayContext.appColors;
    final radii = overlayContext.cRadii;
    final shadows = overlayContext.cShadows;
    final sp = overlayContext.cSpacings;
    final viewportWidth = MediaQuery.sizeOf(overlayContext).width;
    final maxPanelWidth = (viewportWidth - _edge * 2)
        .clamp(0.0, double.infinity)
        .toDouble();

    final (target, follower, offset) = switch (_placement) {
      CTooltipPlacement.above => (
        Alignment.topCenter,
        Alignment.bottomCenter,
        const Offset(0, -_gap),
      ),
      CTooltipPlacement.below => (
        Alignment.bottomCenter,
        Alignment.topCenter,
        const Offset(0, _gap),
      ),
      CTooltipPlacement.left => (
        Alignment.centerLeft,
        Alignment.centerRight,
        const Offset(-_gap, 0),
      ),
      CTooltipPlacement.right => (
        Alignment.centerRight,
        Alignment.centerLeft,
        const Offset(_gap, 0),
      ),
    };

    return Stack(
      children: [
        // 任意位置按下即关闭提示；用 Listener 不参与手势竞技场，点击仍可穿透到下层控件。
        // Dismiss on any pointer down; Listener stays out of the gesture arena so taps still reach widgets below.
        Positioned.fill(
          child: Listener(
            behavior: HitTestBehavior.translucent,
            onPointerDown: (_) => _hide(),
            child: const SizedBox.expand(),
          ),
        ),
        Opacity(
          opacity: _ready ? 1 : 0,
          child: IgnorePointer(
            child: CompositedTransformFollower(
              link: _link,
              targetAnchor: target,
              followerAnchor: follower,
              offset: offset + _edgeShift,
              showWhenUnlinked: false,
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxPanelWidth),
                  child: CGlassSurface(
                    key: tipKey,
                    small: true,
                    borderRadius: radii.borderMd,
                    boxShadow: shadows.pop,
                    padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: 6),
                    child:
                        widget.rich ??
                        Text(
                          widget.message ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.ink,
                            height: 1.35,
                          ),
                        ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _show(),
      // 鼠标移出后保留 exitDuration 再收起，对齐 Material 的 dismissDelay。
      // Linger for exitDuration after the mouse exits, matching Material's dismissDelay.
      onExit: (_) => _hideAfter(widget.exitDuration),
      child: RawGestureDetector(
        gestures: {
          LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            // 仅触摸类设备触发长按提示：鼠标由 hover 触发，不参与长按。
            // Only touch-like devices trigger via long press; mice trigger via hover instead.
            () => LongPressGestureRecognizer(supportedDevices: _longPressDevices),
            (recognizer) {
              recognizer.onLongPressStart = (_) => _show();
              // 松手后保留 showDuration 再收起，对齐 Material 的 touchDelay。
              // Linger for showDuration after release, matching Material's touchDelay.
              recognizer.onLongPressEnd = (_) => _hideAfter(widget.showDuration);
              // 长按被系统手势、掌拒或窗口失焦取消时不会回调 onLongPressEnd，需单独收起提示。
              // Pointer cancellation skips onLongPressEnd, so hide the tooltip on cancel explicitly.
              recognizer.onLongPressCancel = _hide;
            },
          ),
        },
        child: CompositedTransformTarget(link: _link, child: widget.child),
      ),
    );
  }

  @override
  void dispose() {
    _hide();
    super.dispose();
  }
}
