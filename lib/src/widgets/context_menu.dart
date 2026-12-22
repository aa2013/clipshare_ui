import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import '../theme/text_theme.dart';
import '../theme/theme_context.dart';
import 'frame_drain.dart';
import 'glass_surface.dart';
import 'pop_transition.dart';
import 'row_tile.dart';
import 'transient_overlay.dart';

/// 上下文菜单条目。
/// Context menu entry.
class CMenuEntry {
  const CMenuEntry.item({
    required this.label,
    this.icon,
    this.danger = false,
    this.enabled = true,
    this.onTap,
    this.children,
  }) : isSeparator = false;

  const CMenuEntry.separator()
    : isSeparator = true,
      label = '',
      icon = null,
      danger = false,
      enabled = true,
      onTap = null,
      children = null;

  final bool isSeparator;
  final String label;
  final Widget? icon;
  final bool danger;

  /// 是否可交互；为 false 时置灰且不响应点击与悬浮。
  /// Whether interactive; false renders dimmed and ignores tap and hover.
  final bool enabled;
  final VoidCallback? onTap;

  /// 子菜单条目；非空时该项渲染为子菜单入口，悬浮或点击后展开。
  /// Submenu entries; non-empty renders a submenu trigger opened on hover or tap.
  final List<CMenuEntry>? children;

  /// 是否包含子菜单。
  /// Whether this entry opens a submenu.
  bool get hasSubmenu => children?.isNotEmpty ?? false;
}

/// 毛玻璃上下文菜单面板。
/// Glass context menu panel.
class CContextMenuPanel extends StatelessWidget {
  const CContextMenuPanel({
    super.key,
    required this.entries,
    required this.onDismiss,
    this.minWidth = defaultMinWidth,
  }) : onEntryHover = null,
       onEntryTap = null,
       onHoverChanged = null,
       entryKeyBuilder = null;

  const CContextMenuPanel._interactive({
    super.key,
    required this.entries,
    required this.onDismiss,
    this.minWidth = defaultMinWidth,
    required this.onEntryHover,
    required this.onEntryTap,
    required this.onHoverChanged,
    required this.entryKeyBuilder,
  });

  static const double defaultMinWidth = 150;

  /// 菜单与锚定控件之间的默认间距。
  /// Default gap between the menu and its anchor widget.
  static const double defaultAnchorGap = 6;

  static const double _adaptiveExtraWidth = 5;
  static const double _panelPadding = 6;

  final List<CMenuEntry> entries;
  final VoidCallback onDismiss;
  final double minWidth;

  /// 条目悬浮回调；供菜单浮层联动子菜单，外部直接实例化面板时为空。
  /// Entry hover callback for submenu coordination in the menu overlay; null
  /// when the panel is instantiated directly.
  final void Function(int index, CMenuEntry entry, bool hovered)?
  onEntryHover;

  /// 条目点击回调；由浮层接管子菜单展开与叶子点击关闭。
  /// Entry tap callback; the overlay uses it to open submenus and dismiss on
  /// leaf taps.
  final void Function(int index, CMenuEntry entry)? onEntryTap;

  /// 面板整体悬浮进出回调。
  /// Hover enter/exit callback for the whole panel.
  final ValueChanged<bool>? onHoverChanged;

  /// 条目定位 key 构造器，用于计算子菜单锚点。
  /// Key builder for entries, used to measure submenu anchors.
  final Key? Function(int index)? entryKeyBuilder;

  /// 当前活动菜单实例，重复右键时先移除再开新。
  /// Current open menu; re-right-click drops it before opening a new one.
  static OverlayEntry? _activeEntry;

  /// 当前活动菜单所在的 Overlay，用于按窗口关闭菜单。
  /// Overlay that hosts the current menu, used to dismiss per window.
  static OverlayState? _activeOverlay;

  /// 当前活动菜单的立即移除入口。
  /// Immediate detach callback of the current menu.
  static VoidCallback? _activeDetach;

  /// 立即关闭 [context] 所属 Overlay 中打开的菜单，无退场动画。
  ///
  /// 供窗口隐藏等没有点击事件的场景复用；Overlay 不一致时不处理，
  /// 避免关闭其它窗口的菜单。
  /// Immediately dismisses the menu open in [context]'s overlay without an exit
  /// animation. Used by non-pointer scenarios such as host window hiding; menus
  /// in other overlays are left untouched.
  static void dismissActiveIn(BuildContext context) {
    final entry = _activeEntry;
    if (entry == null) {
      return;
    }
    final overlay = Overlay.maybeOf(context);
    if (overlay == null || !identical(_activeOverlay, overlay)) {
      return;
    }
    _activeDetach?.call();
  }

  /// 遮罩层的命中行为。
  /// Barrier hit test behavior.
  ///
  /// 默认 [HitTestBehavior.translucent]：下层控件仍参与命中测试，菜单打开期间
  /// 可继续右键其它目标直接切换菜单。
  /// Defaults to [HitTestBehavior.translucent]: widgets below still take part in
  /// hit testing, so another target can be right-clicked to switch menus.
  /// 传 [HitTestBehavior.opaque]：完全拦截下层，点击空白立即关闭；宿主若在
  /// 下层持有双击等长等待识别器，避免关闭被其扣住手势竞技场拖慢。
  /// Pass [HitTestBehavior.opaque] to block the layers below and dismiss on the
  /// first blank click, so a long-holding recognizer such as double tap under
  /// the host cannot stall the gesture arena.
  ///
  /// [onSecondaryTapDown] 用于 opaque 遮罩：下层收不到右键时，遮罩关闭当前菜单
  /// 后回调宿主，由宿主在新位置重开。
  /// [onSecondaryTapDown] is for the opaque barrier: when the layers below cannot
  /// receive secondary taps, the barrier closes the current menu and then calls
  /// back so the host can reopen it at the new position.
  /// [globalPosition] 与 [anchorRect] 二选一，均为全局坐标。
  /// [globalPosition] 把菜单的某个角对齐到指针；[anchorRect] 把菜单贴到控件
  /// 下方并与控件右缘对齐，下方放不下时翻到控件上方，间距为 [anchorGap]。
  ///
  /// [globalPosition] and [anchorRect] are mutually exclusive, both in global
  /// coordinates. [globalPosition] anchors a corner to the pointer;
  /// [anchorRect] attaches the menu below the widget, right edges aligned,
  /// flipping above when space below is tight, separated by [anchorGap].
  ///
  /// [minWidth] 为面板最小宽度；传 0 时面板按内容自适应宽度。
  /// [minWidth] is the panel's minimum width; pass 0 to size the panel to
  /// its content.
  static Future<void> show(
    BuildContext context, {
    Offset? globalPosition,
    Rect? anchorRect,
    required List<CMenuEntry> entries,
    double minWidth = defaultMinWidth,
    double anchorGap = defaultAnchorGap,
    HitTestBehavior barrierHitTestBehavior = HitTestBehavior.translucent,
    void Function(TapDownDetails details)? onSecondaryTapDown,
  }) async {
    assert(
      (globalPosition == null) != (anchorRect == null),
      'Provide exactly one of globalPosition and anchorRect.',
    );
    _activeDetach?.call();
    _activeEntry = null;
    _activeOverlay = null;
    _activeDetach = null;

    final overlay = Overlay.of(context);
    _activeOverlay = overlay;
    // Overlay 可能整体位于窗口标题栏之下，定位必须换算成 Overlay 局部坐标；
    // 直接套用全局坐标会让面板整体下移标题栏高度。可视区也以 Overlay 尺寸为准，
    // 避免面板越出可点击范围。
    // The overlay may sit below the window title bar, so positions must be
    // converted into overlay-local coordinates; using global coordinates would
    // shift the panel down by the title bar height. The viewport also follows
    // the overlay size so the panel never leaves the hit-testable area.
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    final hasOverlayBox = overlayBox != null && overlayBox.hasSize;
    final overlayOrigin = hasOverlayBox
        ? overlayBox.localToGlobal(Offset.zero)
        : Offset.zero;
    final position = globalPosition ?? Offset.zero;
    final localPosition = hasOverlayBox
        ? position - overlayOrigin
        : position;
    final localAnchorRect = hasOverlayBox && anchorRect != null
        ? anchorRect.shift(-overlayOrigin)
        : anchorRect;
    var closing = false;
    var detached = false;
    late OverlayEntry entry;
    late CTransientOverlayHandle overlayHandle;

    /// 从 Overlay 移除菜单并清理登记；重复调用只执行一次。
    void detach() {
      if (detached) {
        return;
      }
      detached = true;
      closing = false;
      if (identical(_activeEntry, entry)) {
        _activeEntry = null;
        _activeOverlay = null;
        _activeDetach = null;
      }
      overlayHandle.markRemoved();
      removeOverlayEntry(entry);
    }

    void close() {
      if (closing) {
        return;
      }
      closing = true;
      entry.markNeedsBuild();
    }

    /// 跳过退场动画立即移除菜单；移除动作延后到微任务，避开指针事件分发。
    /// Removes the menu immediately without the exit animation; removal is
    /// deferred to a microtask so pointer dispatch is not reentered.
    void requestDismissNow() {
      if (detached) {
        return;
      }
      closing = true;
      scheduleMicrotask(detach);
    }

    entry = OverlayEntry(
      builder: (ctx) {
        return Material(
          type: MaterialType.transparency,
          child: _ContextMenuOverlay(
            entries: entries,
            open: !closing,
            onDismiss: close,
            onExited: detach,
            minWidth: minWidth,
            pointer: localPosition,
            anchorRect: localAnchorRect,
            anchorGap: anchorGap,
            barrierHitTestBehavior: barrierHitTestBehavior,
            onSecondaryTapDown: onSecondaryTapDown,
          ),
        );
      },
    );
    overlayHandle = CTransientOverlay.register(
      overlay: overlay,
      dismissNow: requestDismissNow,
    );
    _activeEntry = entry;
    _activeDetach = detach;
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;

    final maxWidth = (MediaQuery.sizeOf(context).width - 8).clamp(
      0.0,
      double.infinity,
    );
    final panel = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth.clamp(0.0, maxWidth),
        maxWidth: maxWidth,
      ),
      child: _IntrinsicWidthPlus(
        extra: _adaptiveExtraWidth,
        child: CGlassSurface(
          borderRadius: radii.borderMd,
          boxShadow: shadows.pop,
          padding: const EdgeInsets.all(_panelPadding),
          // 内容超过可用高度（贴控件定位时以视口为限）后面板内滚动
          // Content scrolls inside the panel once it exceeds the available
          // height (capped to the viewport when anchored to a widget).
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var index = 0; index < entries.length; index++)
                  if (entries[index].isSeparator)
                    Container(
                      height: 1,
                      margin: EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: sp.sp2,
                      ),
                      color: colors.line,
                    )
                  else
                    _MenuItemTile(
                      key: entryKeyBuilder?.call(index),
                      entry: entries[index],
                      onTap: () {
                        final entry = entries[index];
                        final handler = onEntryTap;
                        if (handler != null) {
                          handler(index, entry);
                          return;
                        }
                        onDismiss();
                        entry.onTap?.call();
                      },
                      onHoverChanged: onEntryHover == null
                          ? null
                          : (hovered) =>
                                onEntryHover!(index, entries[index], hovered),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
    final hoverChanged = onHoverChanged;
    if (hoverChanged == null) {
      return panel;
    }
    return MouseRegion(
      onEnter: (_) => hoverChanged(true),
      onExit: (_) => hoverChanged(false),
      child: panel,
    );
  }
}

class _MenuItemTile extends StatefulWidget {
  const _MenuItemTile({
    super.key,
    required this.entry,
    required this.onTap,
    this.onHoverChanged,
  });

  final CMenuEntry entry;
  final VoidCallback onTap;
  final ValueChanged<bool>? onHoverChanged;

  @override
  State<_MenuItemTile> createState() => _MenuItemTileState();
}

class _MenuItemTileState extends State<_MenuItemTile>
    with SingleTickerProviderStateMixin {
  /// 图标悬浮弹性缩放：过冲、回落、小反弹、归位四段，总时长约 0.5s。
  /// Icon hover bounce: overshoot, dip, small rebound, settle; about 0.5s.
  static const Duration _bounceDuration = Duration(milliseconds: 480);
  static const double _overshootScale = 1.12;
  static const double _dipScale = 0.97;
  static const double _reboundScale = 1.04;

  late final AnimationController _bounceController = AnimationController(
    vsync: this,
    duration: _bounceDuration,
  );

  late final Animation<double> _bounceScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.0,
        end: _overshootScale,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 35,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: _overshootScale,
        end: _dipScale,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 27,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: _dipScale,
        end: _reboundScale,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 27,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: _reboundScale,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 11,
    ),
  ]).animate(_bounceController);

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  /// 由主题开关控制：悬浮进入播放一次弹性动画，离开立刻复位，无退场动画。
  /// Gated by the theme switch: play the bounce once on hover enter, reset
  /// immediately on exit without a reverse animation.
  void _handleHoverChanged(bool hovered) {
    if (context.cMaterial.menuIconHoverAnimation) {
      if (hovered) {
        _bounceController.forward(from: 0);
      } else {
        _bounceController.value = 0;
      }
    }
    widget.onHoverChanged?.call(hovered);
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final enabled = entry.enabled;
    final danger = entry.danger;

    final fg = !enabled
        ? colors.faint
        : danger
        ? colors.danger
        : colors.ink;
    final iconColor = !enabled
        ? colors.faint
        : danger
        ? colors.danger
        : colors.ink2;
    final textStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
      fontSize: 13,
      height: CTextTheme.lhTight,
      color: fg,
    );

    return CRowTile(
      height: 32,
      radius: radii.borderSm,
      hoverTint: enabled
          ? (danger ? colors.dangerSoft : colors.stateHover)
          : null,
      splashColor: enabled ? fg.withValues(alpha: 0.14) : null,
      onTap: enabled ? widget.onTap : null,
      onHoverChanged: enabled ? _handleHoverChanged : null,
      padding: EdgeInsets.symmetric(horizontal: sp.sp2),
      child: Row(
        children: [
          if (entry.icon != null) ...[
            ScaleTransition(
              scale: _bounceScale,
              child: IconTheme(
                data: IconThemeData(size: sp.iconSm, color: iconColor),
                child: entry.icon!,
              ),
            ),
            SizedBox(width: sp.sp3),
          ],
          Expanded(
            child: Text(
              entry.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle,
            ),
          ),
          if (entry.hasSubmenu) ...[
            SizedBox(width: sp.sp1),
            Icon(
              Icons.chevron_right_rounded,
              size: sp.iconSm,
              color: iconColor,
            ),
          ],
        ],
      ),
    );
  }
}

/// 子菜单锚点：父条目路径与展开时的面板、条目矩形（Overlay 局部坐标）。
/// Submenu anchor: parent entry path plus panel and item rects at open time
/// (overlay-local coordinates).
class _SubmenuAnchor {
  const _SubmenuAnchor({
    required this.path,
    required this.parentPanelRect,
    required this.itemRect,
  });

  final List<int> path;
  final Rect parentPanelRect;
  final Rect itemRect;

  bool sameGeometry(_SubmenuAnchor other) {
    return _samePath(path, other.path) &&
        parentPanelRect == other.parentPanelRect &&
        itemRect == other.itemRect;
  }
}

bool _samePath(List<int> a, List<int> b) {
  if (a.length != b.length) {
    return false;
  }
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) {
      return false;
    }
  }
  return true;
}

bool _isPrefixPath(List<int> prefix, List<int> path) {
  if (prefix.length > path.length) {
    return false;
  }
  for (var i = 0; i < prefix.length; i++) {
    if (prefix[i] != path[i]) {
      return false;
    }
  }
  return true;
}

/// 菜单浮层：托管根面板、子菜单与遮罩。
/// Menu overlay: hosts the root panel, submenus and the barrier.
class _ContextMenuOverlay extends StatefulWidget {
  const _ContextMenuOverlay({
    required this.entries,
    required this.open,
    required this.onDismiss,
    required this.onExited,
    required this.minWidth,
    required this.pointer,
    required this.anchorRect,
    required this.anchorGap,
    required this.barrierHitTestBehavior,
    required this.onSecondaryTapDown,
  });

  final List<CMenuEntry> entries;
  final bool open;
  final VoidCallback onDismiss;
  final VoidCallback onExited;
  final double minWidth;
  final Offset pointer;
  final Rect? anchorRect;
  final double anchorGap;
  final HitTestBehavior barrierHitTestBehavior;
  final void Function(TapDownDetails details)? onSecondaryTapDown;

  @override
  State<_ContextMenuOverlay> createState() => _ContextMenuOverlayState();
}

class _ContextMenuOverlayState extends State<_ContextMenuOverlay> {
  /// 指针离开面板后关闭子菜单的延时，留出移入子菜单的过桥时间。
  /// Delay before closing submenus after leaving a panel, so the pointer can
  /// bridge into the submenu.
  static const Duration _hoverCloseDelay = Duration(milliseconds: 160);
  static const double _submenuGap = 4;

  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _rootPanelKey = GlobalKey();
  final Map<String, GlobalKey> _itemKeys = {};
  final Map<String, GlobalKey> _panelKeys = {};

  final List<_SubmenuAnchor> _submenus = [];
  Timer? _closeTimer;

  @override
  void dispose() {
    _closeTimer?.cancel();
    super.dispose();
  }

  String _pathKey(List<int> path) => path.join('.');

  Rect? _rectInOverlay(GlobalKey? key) {
    final stackBox = _stackKey.currentContext?.findRenderObject();
    final box = key?.currentContext?.findRenderObject();
    if (stackBox is! RenderBox ||
        box is! RenderBox ||
        !stackBox.hasSize ||
        !box.hasSize) {
      return null;
    }
    final topLeft = box.localToGlobal(Offset.zero, ancestor: stackBox);
    return topLeft & box.size;
  }

  /// 解析指定条目路径对应的子菜单条目列表。
  /// Resolves the submenu entries for the given entry path.
  List<CMenuEntry> _entriesOf(List<int> path) {
    CMenuEntry? entry;
    for (var i = 0; i < path.length; i++) {
      final entries = i == 0
          ? widget.entries
          : entry?.children ?? const <CMenuEntry>[];
      final index = path[i];
      if (index < 0 || index >= entries.length) {
        return const [];
      }
      entry = entries[index];
    }
    return entry?.children ?? const [];
  }

  void _cancelClose() {
    _closeTimer?.cancel();
    _closeTimer = null;
  }

  void _scheduleClose() {
    _cancelClose();
    if (_submenus.isEmpty) {
      return;
    }
    _closeTimer = Timer(_hoverCloseDelay, () {
      _closeTimer = null;
      if (!mounted || _submenus.isEmpty) {
        return;
      }
      setState(_submenus.clear);
    });
  }

  void _handlePanelHoverChanged(bool hovered) {
    if (hovered) {
      _cancelClose();
      return;
    }
    _scheduleClose();
  }

  /// 更新当前展开的子菜单链：保留条目路径的祖先分支，子菜单条目则展开自身。
  /// Updates the open submenu chain: keeps ancestors of the hovered entry path
  /// and opens the hovered entry's own submenu.
  void _updateSubmenus(List<int> itemPath, CMenuEntry entry) {
    final updated = <_SubmenuAnchor>[];
    var hasSelf = false;
    for (final submenu in _submenus) {
      if (_samePath(submenu.path, itemPath)) {
        if (entry.hasSubmenu) {
          updated.add(submenu);
          hasSelf = true;
        }
        continue;
      }
      if (_isPrefixPath(submenu.path, itemPath)) {
        updated.add(submenu);
      }
    }
    if (entry.hasSubmenu && !hasSelf) {
      final parentPath = itemPath.sublist(0, itemPath.length - 1);
      final panelKey = parentPath.isEmpty
          ? _rootPanelKey
          : _panelKeys[_pathKey(parentPath)];
      final itemKey = _itemKeys[_pathKey(itemPath)];
      final parentRect = _rectInOverlay(panelKey);
      final itemRect = _rectInOverlay(itemKey);
      if (parentRect != null && itemRect != null) {
        updated.add(
          _SubmenuAnchor(
            path: List<int>.unmodifiable(itemPath),
            parentPanelRect: parentRect,
            itemRect: itemRect,
          ),
        );
      }
    }
    if (updated.length == _submenus.length) {
      var unchanged = true;
      for (var i = 0; i < updated.length; i++) {
        if (!updated[i].sameGeometry(_submenus[i])) {
          unchanged = false;
          break;
        }
      }
      if (unchanged) {
        return;
      }
    }
    setState(() {
      _submenus
        ..clear()
        ..addAll(updated);
    });
  }

  void _handleEntryHover(List<int> itemPath, CMenuEntry entry, bool hovered) {
    if (!hovered || !entry.enabled) {
      return;
    }
    _cancelClose();
    _updateSubmenus(itemPath, entry);
  }

  void _handleEntryTap(List<int> itemPath, CMenuEntry entry) {
    if (!entry.enabled) {
      return;
    }
    if (entry.hasSubmenu) {
      _cancelClose();
      _updateSubmenus(itemPath, entry);
      return;
    }
    widget.onDismiss();
    entry.onTap?.call();
  }

  Widget _buildSubmenu(BuildContext context, _SubmenuAnchor submenu) {
    final motion = context.cMotion;
    final panelPathKey = _pathKey(submenu.path);
    final panelKey = _panelKeys.putIfAbsent(panelPathKey, GlobalKey.new);
    return Positioned.fill(
      child: CustomSingleChildLayout(
        delegate: _SubmenuLayoutDelegate(
          parentPanelRect: submenu.parentPanelRect,
          itemRect: submenu.itemRect,
          gap: _submenuGap,
          panelPadding: CContextMenuPanel._panelPadding,
        ),
        child: CPopTransition(
          key: ValueKey(panelPathKey),
          open: true,
          enter: CPopSpec(
            duration: motion.trans,
            curve: motion.ease,
            offset: const Offset(-4, 0),
            scale: 0.96,
          ),
          child: CContextMenuPanel._interactive(
            key: panelKey,
            entries: _entriesOf(submenu.path),
            onDismiss: widget.onDismiss,
            minWidth: widget.minWidth,
            onEntryHover: (index, entry, hovered) => _handleEntryHover(
              [...submenu.path, index],
              entry,
              hovered,
            ),
            onEntryTap: (index, entry) =>
                _handleEntryTap([...submenu.path, index], entry),
            onHoverChanged: _handlePanelHoverChanged,
            entryKeyBuilder: (index) => _itemKeys.putIfAbsent(
              _pathKey([...submenu.path, index]),
              GlobalKey.new,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.cMotion;
    final enterSpec = CPopSpec(
      duration: motion.trans,
      curve: motion.ease,
      offset: const Offset(0, -4),
      scale: 0.96,
    );
    final exitSpec = CPopSpec(
      duration: motion.micro,
      curve: motion.ease,
      offset: const Offset(0, -4),
      scale: 0.96,
    );
    return Stack(
      key: _stackKey,
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: widget.barrierHitTestBehavior,
            onTap: widget.onDismiss,
            onSecondaryTapDown: widget.onSecondaryTapDown == null
                ? null
                : (details) {
                    widget.onDismiss();
                    widget.onSecondaryTapDown!(details);
                  },
          ),
        ),
        Positioned.fill(
          child: CustomSingleChildLayout(
            delegate: _MenuLayoutDelegate(
              pointer: widget.pointer,
              anchorRect: widget.anchorRect,
              anchorGap: widget.anchorGap,
            ),
            child: CPopTransition(
              open: widget.open,
              enter: enterSpec,
              exit: exitSpec,
              onExited: widget.onExited,
              child: CContextMenuPanel._interactive(
                key: _rootPanelKey,
                entries: widget.entries,
                onDismiss: widget.onDismiss,
                minWidth: widget.minWidth,
                onEntryHover: (index, entry, hovered) =>
                    _handleEntryHover([index], entry, hovered),
                onEntryTap: (index, entry) => _handleEntryTap([index], entry),
                onHoverChanged: _handlePanelHoverChanged,
                entryKeyBuilder: (index) =>
                    _itemKeys.putIfAbsent('$index', GlobalKey.new),
              ),
            ),
          ),
        ),
        if (widget.open)
          for (final submenu in _submenus) _buildSubmenu(context, submenu),
      ],
    );
  }
}

/// 子菜单定位：优先贴在父面板右侧，放不下翻到左侧，并限制在视口内。
/// Submenu positioning: prefers the right side of the parent panel, flips to
/// the left when tight, and stays inside the viewport.
class _SubmenuLayoutDelegate extends SingleChildLayoutDelegate {
  const _SubmenuLayoutDelegate({
    required this.parentPanelRect,
    required this.itemRect,
    required this.gap,
    required this.panelPadding,
  });

  final Rect parentPanelRect;
  final Rect itemRect;
  final double gap;
  final double panelPadding;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    return BoxConstraints(
      maxWidth: constraints.maxWidth,
      maxHeight: constraints.maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final maxLeft = (size.width - childSize.width).clamp(0.0, double.infinity);
    final right = parentPanelRect.right + gap;
    final left = parentPanelRect.left - gap - childSize.width;
    double x;
    if (right <= maxLeft) {
      x = right;
    } else if (left >= 0) {
      x = left;
    } else {
      final spaceRight = size.width - parentPanelRect.right;
      final spaceLeft = parentPanelRect.left;
      x = spaceRight >= spaceLeft ? right : left;
    }
    x = x.clamp(0.0, maxLeft);
    final maxTop = (size.height - childSize.height).clamp(
      0.0,
      double.infinity,
    );
    // 面板有上内边距，上移同量让首项与父条目对齐。
    // The panel has top padding; shift up by the same amount to align the
    // first row with the parent item.
    final y = (itemRect.top - panelPadding).clamp(0.0, maxTop);
    return Offset(x, y);
  }

  @override
  bool shouldRelayout(_SubmenuLayoutDelegate oldDelegate) {
    return oldDelegate.parentPanelRect != parentPanelRect ||
        oldDelegate.itemRect != itemRect ||
        oldDelegate.gap != gap ||
        oldDelegate.panelPadding != panelPadding;
  }
}

/// 菜单定位：在同一趟布局里用子组件的实测尺寸把面板贴到指针或锚定控件。
/// Menu positioning: attaches the panel to the pointer or the anchor widget
/// using the child's measured size within the same layout pass, so the first
/// painted frame is final.
///
/// 锚定到指针时把某个角对齐到指针：正向放不下就反向展开；两端都放不下时选择
/// 空间更大的一侧，仍保持角锚定。
/// Anchored to the pointer, a corner of the menu is aligned to it: when the menu
/// does not fit towards the end it expands towards the start; when neither side
/// fits it picks the larger space and still keeps the corner anchor.
class _MenuLayoutDelegate extends SingleChildLayoutDelegate {
  const _MenuLayoutDelegate({
    required this.pointer,
    this.anchorRect,
    this.anchorGap = CContextMenuPanel.defaultAnchorGap,
  });

  final Offset pointer;
  final Rect? anchorRect;
  final double anchorGap;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    // 宽度受视口约束；锚定到指针时高度保持无界，菜单项较多时按内容撑开，
    // 贴控件定位时高度以视口为限，放不下的部分由面板内部滚动承接。
    // Width follows the viewport. Anchored to a pointer the height stays
    // unbounded so long menus grow with their content; anchored to a widget
    // the height is capped to the viewport and the panel scrolls instead.
    if (anchorRect != null) {
      return BoxConstraints(
        maxWidth: constraints.maxWidth,
        maxHeight: constraints.maxHeight,
      );
    }
    return BoxConstraints(maxWidth: constraints.maxWidth);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final anchor = anchorRect;
    if (anchor != null) {
      return _resolveAnchoredMenuOffset(
        anchor: anchor,
        viewport: size,
        extent: childSize,
        gap: anchorGap,
      );
    }
    final left = _resolveMenuOffset(
      pointer: pointer.dx,
      viewport: size.width,
      extent: childSize.width,
    );
    final top = _resolveMenuOffset(
      pointer: pointer.dy,
      viewport: size.height,
      extent: childSize.height,
    );
    return Offset(left, top);
  }

  @override
  bool shouldRelayout(_MenuLayoutDelegate oldDelegate) {
    return oldDelegate.pointer != pointer ||
        oldDelegate.anchorRect != anchorRect ||
        oldDelegate.anchorGap != anchorGap;
  }
}

/// 贴控件定位：优先展开在控件下方，下方放不下时翻到控件上方；两端都放不下时
/// 选空间更大的一侧并整体收进视口。右缘与控件右缘对齐，且不越过视口左右边界。
/// Widget-anchored positioning: prefers the space below the widget and flips
/// above when it is too tight; when neither fits it picks the larger side and
/// pulls the whole menu back into the viewport. The right edges align and the
/// menu never crosses the viewport's side edges.
Offset _resolveAnchoredMenuOffset({
  required Rect anchor,
  required Size viewport,
  required Size extent,
  required double gap,
}) {
  final spaceBelow = viewport.height - anchor.bottom - gap;
  final spaceAbove = anchor.top - gap;
  final below = spaceBelow >= extent.height || spaceBelow >= spaceAbove;
  final preferredTop = below
      ? anchor.bottom + gap
      : anchor.top - gap - extent.height;
  final maxTop = (viewport.height - extent.height).clamp(0.0, double.infinity);
  final maxLeft = (viewport.width - extent.width).clamp(0.0, double.infinity);
  return Offset(
    (anchor.right - extent.width).clamp(0.0, maxLeft),
    preferredTop.clamp(0.0, maxTop),
  );
}

/// 单轴定位：正向放不下就反向展开；两端都放不下时选择空间更大的一侧。
/// Resolves one axis: expand forwards when it fits, otherwise backwards; when
/// neither side fits, pick the larger space.
double _resolveMenuOffset({
  required double pointer,
  required double viewport,
  required double extent,
}) {
  if (pointer + extent <= viewport) {
    return pointer;
  }
  if (pointer - extent >= 0) {
    return pointer - extent;
  }
  final spaceBefore = pointer;
  final spaceAfter = viewport - pointer;
  return spaceAfter >= spaceBefore ? pointer : pointer - extent;
}

/// 固有宽度加固定余量。
/// Adds a fixed amount to the intrinsic width.
class _IntrinsicWidthPlus extends SingleChildRenderObjectWidget {
  const _IntrinsicWidthPlus({required this.extra, super.child});

  final double extra;

  @override
  _RenderIntrinsicWidthPlus createRenderObject(BuildContext context) {
    return _RenderIntrinsicWidthPlus(extra: extra);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIntrinsicWidthPlus renderObject,
  ) {
    renderObject.extra = extra;
  }
}

class _RenderIntrinsicWidthPlus extends RenderProxyBox {
  _RenderIntrinsicWidthPlus({required this.extra});

  double extra;

  BoxConstraints _childConstraints(RenderBox child, BoxConstraints constraints) {
    if (constraints.hasTightWidth) {
      return constraints;
    }
    final width = constraints.constrainWidth(
      child.getMaxIntrinsicWidth(constraints.maxHeight) + extra,
    );
    return constraints.copyWith(minWidth: width, maxWidth: width);
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    if (child == null) {
      return 0.0;
    }
    return child!.getMaxIntrinsicWidth(height) + extra;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    return computeMinIntrinsicWidth(height);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) {
      return constraints.smallest;
    }
    return ChildLayoutHelper.dryLayoutChild(
      child,
      _childConstraints(child, constraints),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    size = ChildLayoutHelper.layoutChild(
      child,
      _childConstraints(child, constraints),
    );
  }
}
