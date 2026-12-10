import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

/// 空态占位：居中的提示文字，无图标。
/// Text-only empty state: centered copy without an icon.
class CEmpty extends StatelessWidget {
  const CEmpty({
    super.key,
    required this.text,
    this.padding,
    this.textStyle,
  });

  /// 提示文案。
  /// Copy shown at the center of the available space.
  final String text;

  /// 外层内边距；紧凑行或自带留白的容器可覆盖。
  /// Outer padding; override inside compact rows or containers that already
  /// provide their own spacing.
  final EdgeInsetsGeometry? padding;

  /// 文案样式覆盖，例如错误态使用错误色。
  /// Optional text style override, e.g. an error color for error states.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    final baseStyle = Theme.of(context).textTheme.bodyMedium!;
    return Padding(
      padding:
          padding ??
          EdgeInsets.symmetric(horizontal: sp.sp4, vertical: sp.sp6),
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: textStyle ?? baseStyle.copyWith(color: colors.muted),
        ),
      ),
    );
  }
}
