import 'package:material_ui/material_ui.dart';

import '../theme/surface_scope.dart';
import '../theme/theme_context.dart';
import 'icon_button.dart';

/// 抽屉面板：不透明渐变底 + 标题/正文/底栏，不含遮罩与进出场。
/// Drawer panel with an opaque gradient surface; renders no scrim or transition.
///
/// 只负责面板本身，由调用方放入浮层或现有多抽屉容器。
/// Renders the panel only; the caller places it in an overlay or multi-drawer host.
class CDrawerPanel extends StatelessWidget {
  const CDrawerPanel({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.onClose,
    this.closeTooltip,
  });

  /// 面板标题。
  /// Panel title.
  final String title;

  /// 正文内容；高度受限时由调用方自行提供滚动。
  /// Body content; the caller provides scrolling when height is constrained.
  final Widget child;

  /// 底部操作区，为空时不渲染。
  /// Footer area; omitted when null.
  final Widget? footer;

  /// 关闭回调；传入时在标题行右侧显示关闭按钮。
  /// Close callback; shows a close button in the title row when non-null.
  final VoidCallback? onClose;

  /// 关闭按钮的提示文案，为空时不展示 Tooltip。
  /// Tooltip text for the close button; hidden when null.
  final String? closeTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final material = context.cMaterial;
    final gradientEnabled = material.resolveGradient(null);
    final closeTooltipText = closeTooltip;
    Widget? closeButton;
    if (onClose != null) {
      // 包裹为输入框内部点击区域：关闭抽屉时不先触发输入框失焦确认。
      // Wrap as part of the text field tap region so closing the drawer does not blur the field first.
      closeButton = TextFieldTapRegion(
        child: CIconButton(
          icon: const Icon(Icons.close),
          onPressed: onClose,
          size: .sm,
          tooltip: closeTooltipText,
        ),
      );
    }
    return CSurfaceScope(
      // 抽屉与弹窗同为蓝紫渐变底，中性 hover 需用同族低透明度着色。
      // The drawer shares the dialog's gradient surface, so neutral hover
      // must use a same-hue low-alpha tint.
      neutralHoverColor: colors.brandHoverBg,
      child: Container(
        decoration: BoxDecoration(
          gradient: colors.resolveOverlayGradient(useGradient: gradientEnabled),
          borderRadius: radii.borderOverlay,
          boxShadow: shadows.overlay,
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(sp.sp5, sp.sp4, sp.sp5, sp.sp3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    ?closeButton,
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: sp.sp5),
                  child: child,
                ),
              ),
              if (footer != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(sp.sp5, sp.sp3, sp.sp5, sp.sp4),
                  child: footer!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}