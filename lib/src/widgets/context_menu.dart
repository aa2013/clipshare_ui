import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import '../theme/theme_context.dart';
import 'glass_surface.dart';
import 'pop_transition.dart';
import 'row_tile.dart';

/// 上下文菜单条目。
/// Context menu entry.
class CMenuEntry {
  const CMenuEntry.item({
    required this.label,
    this.icon,
    this.danger = false,
    this.onTap,
  }) : isSeparator = false;

  const CMenuEntry.separator()
    : isSeparator = true,
      label = '',
      icon = null,
      danger = false,
      onTap = null;

  final bool isSeparator;
  final String label;
  final Widget? icon;
  final bool danger;
  final VoidCallback? onTap;
}

/// 毛玻璃上下文菜单面板。
/// Glass context menu panel.
class CContextMenuPanel extends StatelessWidget {
  const CContextMenuPanel({
    super.key,
    required this.entries,
    required this.onDismiss,
    this.minWidth = defaultMinWidth,
  });

  static const double defaultMinWidth = 150;

  static const double _adaptiveExtraWidth = 5;

  final List<CMenuEntry> entries;
  final VoidCallback onDismiss;
  final double minWidth;

  /// 当前活动菜单实例，重复右键时先移除再开新。
  /// Current open menu; re-right-click drops it before opening a new one.
  static OverlayEntry? _activeEntry;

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
  static Future<void> show(
    BuildContext context, {
    required Offset globalPosition,
    required List<CMenuEntry> entries,
    HitTestBehavior barrierHitTestBehavior = HitTestBehavior.translucent,
    void Function(TapDownDetails details)? onSecondaryTapDown,
  }) async {
    _activeEntry?.remove();
    _activeEntry = null;

    final overlay = Overlay.of(context);
    // Overlay 可能整体位于窗口标题栏之下，定位必须换算成 Overlay 局部坐标；
    // 直接套用全局坐标会让面板整体下移标题栏高度。可视区也以 Overlay 尺寸为准，
    // 避免面板越出可点击范围。
    // The overlay may sit below the window title bar, so positions must be
    // converted into overlay-local coordinates; using global coordinates would
    // shift the panel down by the title bar height. The viewport also follows
    // the overlay size so the panel never leaves the hit-testable area.
    final overlayBox = overlay.context.findRenderObject() as RenderBox?;
    final hasOverlayBox = overlayBox != null && overlayBox.hasSize;
    final localPosition = hasOverlayBox
        ? overlayBox.globalToLocal(globalPosition)
        : globalPosition;
    var closing = false;
    late OverlayEntry entry;
    void close() {
      if (closing) return;
      closing = true;
      entry.markNeedsBuild();
    }

    void finalize() {
      closing = false;
      if (identical(_activeEntry, entry)) _activeEntry = null;
      entry.remove();
    }

    entry = OverlayEntry(
      builder: (ctx) {
        final motion = ctx.cMotion;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: barrierHitTestBehavior,
                onTap: close,
                onSecondaryTapDown: onSecondaryTapDown == null
                    ? null
                    : (details) {
                        close();
                        onSecondaryTapDown(details);
                      },
              ),
            ),
            Positioned.fill(
              child: CustomSingleChildLayout(
                delegate: _MenuLayoutDelegate(pointer: localPosition),
                child: Material(
                  type: MaterialType.transparency,
                  child: CPopTransition(
                    open: !closing,
                    enter: CPopSpec(
                      duration: motion.trans,
                      curve: motion.ease,
                      offset: const Offset(0, -4),
                      scale: 0.96,
                    ),
                    exit: CPopSpec(
                      duration: motion.micro,
                      curve: motion.ease,
                      offset: const Offset(0, -4),
                      scale: 0.96,
                    ),
                    onExited: finalize,
                    child: CContextMenuPanel(
                      entries: entries,
                      onDismiss: close,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    _activeEntry = entry;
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
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth.clamp(0.0, maxWidth),
        maxWidth: maxWidth,
      ),
      child: _IntrinsicWidthPlus(
        extra: _adaptiveExtraWidth,
        child: CGlassSurface(
          borderRadius: radii.borderMd,
          boxShadow: shadows.pop,
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entry in entries)
                if (entry.isSeparator)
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
                    entry: entry,
                    onTap: () {
                      onDismiss();
                      entry.onTap?.call();
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  const _MenuItemTile({required this.entry, required this.onTap});

  final CMenuEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final danger = entry.danger;

    final fg = danger ? colors.danger : colors.ink;
    final iconColor = danger ? colors.danger : colors.ink2;

    return CRowTile(
      height: 32,
      radius: radii.borderSm,
      hoverTint: danger ? colors.dangerSoft : colors.stateHover,
      splashColor: fg.withValues(alpha: 0.14),
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: sp.sp2),
      child: Row(
        children: [
          if (entry.icon != null) ...[
            IconTheme(
              data: IconThemeData(size: sp.iconSm, color: iconColor),
              child: entry.icon!,
            ),
            SizedBox(width: sp.sp3),
          ],
          Expanded(
            child: Text(
              entry.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// 菜单定位：在同一趟布局里用子组件的实测尺寸把某个角对齐到指针。
/// Menu positioning: anchors a corner to the pointer using the child's measured
/// size within the same layout pass, so the first painted frame is final.
///
/// 正向放不下就反向展开；两端都放不下时选择空间更大的一侧，仍保持角锚定。
/// When the menu does not fit towards the end it expands towards the start;
/// when neither side fits it picks the larger space and still keeps the corner
/// anchor.
class _MenuLayoutDelegate extends SingleChildLayoutDelegate {
  const _MenuLayoutDelegate({required this.pointer});

  final Offset pointer;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    // 宽度受视口约束，高度保持无界以便菜单项较多时按内容撑开。
    // Width follows the viewport; height stays unbounded so long menus can
    // grow with their content.
    return BoxConstraints(maxWidth: constraints.maxWidth);
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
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
    return oldDelegate.pointer != pointer;
  }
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
