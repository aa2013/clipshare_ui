import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'glass_surface.dart';

/// 气泡提示方位。
/// Tooltip placement side.
enum CTooltipPlacement { above, below, left, right }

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
    this.disabled = false,
    this.overlayResolver,
  });

  /// 提示文案，为空或 null 时不显示。
  /// Tooltip text; hidden when null or empty.
  final String? message;
  final Widget child;
  final CTooltipPlacement placement;
  final Duration waitDuration;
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
  Timer? _timer;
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
    _timer?.cancel();
    _timer = null;
    if (_open) {
      return;
    }
    _placement = widget.placement;
    _edgeShift = Offset.zero;
    _ready = false;
    _timer = Timer(widget.waitDuration, () {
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
      overlay.insert(entry);
      WidgetsBinding.instance.addPostFrameCallback((_) => _flipIfNeeded(tipKey, entry));
    });
  }

  void _hide() {
    _timer?.cancel();
    _timer = null;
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
      // 只要 entry 仍在 Overlay 列表里就必须移除；mounted 只是当前有没有被构建，
      // 插入后首帧前或临时卸载时移除也要真正从列表摘掉，否则会残留无法再移除的僵尸浮层。
      // Remove whenever the entry is still listed; mounted only means it is currently built.
      // Skipping removal before the first build or while unbuilt leaks a permanent zombie entry.
      entry.remove();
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
      onExit: (_) => _hide(),
      child: GestureDetector(
        // 触屏长按触发，补齐无 hover 平台的提示入口。
        // Long press trigger for touch platforms without hover.
        onLongPressStart: (_) => _show(),
        onLongPressEnd: (_) => _hide(),
        // 长按被系统手势、掌拒或窗口失焦取消时不会回调 onLongPressEnd，需单独收起提示。
        // Pointer cancellation skips onLongPressEnd, so hide the tooltip on cancel explicitly.
        onLongPressCancel: _hide,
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
