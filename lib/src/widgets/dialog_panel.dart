import 'package:material_ui/material_ui.dart';

import '../theme/surface_scope.dart';
import '../theme/theme_context.dart';
import 'glass_surface.dart';

/// 居中弹窗面板：不透明渐变底 + 标题/正文/按钮排版。
/// Centered dialog panel with an opaque gradient surface.
///
/// 只负责面板本身，不含遮罩与进出场；由调用方放入浮层或路由。
/// Renders the panel only, without scrim or transitions.
class CDialogPanel extends StatelessWidget {
  /// 默认面板最大宽度。
  /// Default panel max width.
  static const double defaultMaxWidth = 480;

  /// 标题图标尺寸，与正文标题字号保持同一视觉层级。
  /// Title icon size, kept at the same visual level as the title text.
  static const double _titleIconSize = 20;

  const CDialogPanel({
    super.key,
    this.title,
    this.icon,
    this.message,
    this.body,
    this.actions = const [],
    this.maxWidth = defaultMaxWidth,
    this.minWidth = 0,
    this.shrinkWrap = false,
    this.maxHeight,
    this.insetPadding,
    this.padding,
    this.titleGap,
    this.bodyGap,
    this.actionsGap,
  });

  /// 面板标题。
  /// Panel title.
  final String? title;

  /// 标题前的可选图标。
  /// Optional icon shown before the title.
  final IconData? icon;

  /// 标题下方的说明文字。
  /// Supporting message below the title.
  final String? message;

  /// 标题/说明下方的正文；高度受限时可收缩滚动。
  /// Body content below the title; scrolls when height is constrained.
  final Widget? body;

  /// 底部按钮行，为空时不渲染按钮区。
  /// Bottom action row; omitted when empty.
  final List<Widget> actions;

  /// 面板最大宽度。
  /// Panel max width.
  final double maxWidth;

  /// 面板最小宽度；仅在 [shrinkWrap] 为 true 时生效。
  /// Panel min width; only applies when [shrinkWrap] is true.
  final double minWidth;

  /// 是否按内容宽度收缩面板。
  /// Whether the panel shrinks to fit its content width.
  ///
  /// 关闭时面板铺满 [maxWidth]；开启后宽度取最宽子项并限制在
  /// [minWidth] 与 [maxWidth] 之间。
  /// When disabled the panel fills [maxWidth]; when enabled the width follows the
  /// widest child, clamped between [minWidth] and [maxWidth].
  final bool shrinkWrap;

  /// 面板最大高度；为空时不限制高度。
  /// Panel max height; unbounded when null.
  final double? maxHeight;

  /// 面板距屏幕边缘的最小间距。
  /// Minimum gap between panel and screen edges.
  final EdgeInsetsGeometry? insetPadding;

  /// 面板内边距。
  /// Panel padding.
  final EdgeInsetsGeometry? padding;

  /// 标题与说明的间距。
  /// Gap between title and message.
  final double? titleGap;

  /// 说明与正文的间距。
  /// Gap between message and body.
  final double? bodyGap;

  /// 正文与按钮行的间距。
  /// Gap between body and actions.
  final double? actionsGap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final material = context.cMaterial;
    // 面板底色跟随全局渐变开关，关闭时退化为纯色。
    // The panel fill follows the global gradient toggle and degrades to a solid color.
    final gradientEnabled = material.resolveGradient(null);

    final resolvedPadding = padding ?? EdgeInsets.all(sp.sp5);
    final resolvedTitleGap = titleGap ?? sp.sp2;
    final resolvedBodyGap = bodyGap ?? sp.sp3;
    final resolvedActionsGap = actionsGap ?? sp.sp4;
    // Flex 子项要求高度约束有界；无上限时正文按自然高度排布。
    // Flex children need a bounded height; render the body naturally when unbounded.
    final hasBoundedHeight = maxHeight != null && maxHeight!.isFinite;
    final hasTitle = title != null && title!.isNotEmpty;
    final hasMessage = message != null && message!.isNotEmpty;

    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasTitle)
          Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: _titleIconSize,
                  color: colors.brand,
                ),
                SizedBox(width: resolvedTitleGap),
              ],
              // 标题过长时在图标右侧换行，不挤压图标空间。
              // Long titles wrap to the right of the icon instead of shrinking it.
              Flexible(
                child: Text(
                  title!,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
              ),
            ],
          ),
        if (hasMessage) ...[
          if (hasTitle) SizedBox(height: resolvedTitleGap),
          Text(
            message!,
            style: TextStyle(fontSize: 14, color: colors.ink2),
          ),
        ],
        if (body != null) ...[
          if (hasTitle || hasMessage) SizedBox(height: resolvedBodyGap),
          if (hasBoundedHeight) Flexible(child: body!) else body!,
        ],
        if (actions.isNotEmpty) ...[
          SizedBox(height: resolvedActionsGap),
          // 按钮行右对齐。收缩宽度时额外包一层 Row + Flexible，为按钮区提供有界宽度：
          // Column 的固有宽度测量会对非 flex 子项按无界宽度求固有高度，Wrap 在该宽度下
          // 无法 dry layout 含 Expanded 的按钮条；Row 是 Column 的非 flex 子项，布局时
          // 由 stretch 拿到 tight 宽度，Flexible 再把该宽度传给 Wrap。
          // Right-aligned action row. When shrink-wrapping, an extra Row + Flexible
          // bounds the action area: the column's intrinsic width measurement queries
          // intrinsic heights at unbounded width, where Wrap cannot dry-lay out an
          // action bar built with Expanded. The Row is a non-flex child of the
          // column, so stretch gives it a tight width that Flexible forwards to Wrap.
          if (shrinkWrap)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: sp.sp2,
                    runSpacing: sp.sp2,
                    children: actions,
                  ),
                ),
              ],
            )
          else
            Wrap(
              alignment: WrapAlignment.end,
              spacing: sp.sp2,
              runSpacing: sp.sp2,
              children: actions,
            ),
        ],
      ],
    );
    // Material 祖先供内部按钮/水波纹与默认文本样式使用。
    // Material ancestor for descendant ink effects and default text style.
    content = Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: resolvedPadding,
        child: content,
      ),
    );
    // 内容宽度优先：短文案不被按钮行撑满，宽度在 minWidth 与 maxWidth 之间。
    // Content-first width: short copy is not stretched by the action row, and the
    // width stays between minWidth and maxWidth.
    if (shrinkWrap) {
      content = IntrinsicWidth(child: content);
    }

    return Center(
      child: Padding(
        padding: insetPadding ?? EdgeInsets.all(sp.sp4),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: shrinkWrap ? minWidth.clamp(0.0, maxWidth).toDouble() : 0,
            maxWidth: maxWidth,
            maxHeight: hasBoundedHeight ? maxHeight! : double.infinity,
          ),
          // 渐变面板上的中性 hover 用品牌色低透明度，与面板同族不发灰。
          // Neutral hover on a gradient panel uses a low-alpha brand tint so it
          // stays in the panel's own hue family instead of reading as grey.
          child: CSurfaceScope(
            neutralHoverColor: colors.brandHoverBg,
            child: CGlassSurface(
              useBlur: false,
              gradient: colors.resolveDialogGradient(
                useGradient: gradientEnabled,
              ),
              borderRadius: radii.borderOverlay,
              boxShadow: shadows.overlay,
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
