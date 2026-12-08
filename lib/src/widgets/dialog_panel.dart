import 'package:flutter/material.dart';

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

  const CDialogPanel({
    super.key,
    this.title,
    this.message,
    this.body,
    this.actions = const [],
    this.maxWidth = defaultMaxWidth,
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
          Text(
            title!,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: colors.ink,
            ),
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

    return Center(
      child: Padding(
        padding: insetPadding ?? EdgeInsets.all(sp.sp4),
        child: ConstrainedBox(
          constraints: BoxConstraints(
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
              gradient: colors.resolveDialogGradient(),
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
