import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

/// 图标 + 数量的状态标签。
/// Icon and count status tag.
class CStatusTag extends StatelessWidget {
  const CStatusTag({
    super.key,
    required this.count,
    required this.icon,
  });

  /// 状态数量；为 0 时只显示浅色图标。
  final int count;

  /// 左侧状态图标。
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final hasCount = count > 0;

    final bgColor = hasCount
        ? colors.brandSofter
        : colors.ink.withValues(alpha: 0.06);
    final fgColor = hasCount ? colors.brand : colors.faint;

    return Container(
      height: 20,
      padding: EdgeInsets.fromLTRB(4, 0, hasCount ? 6 : 4, 0),
      decoration: BoxDecoration(color: bgColor, borderRadius: radii.borderMd),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme(
            data: IconThemeData(size: 13, color: fgColor),
            child: icon,
          ),
          if (hasCount) ...[
            const SizedBox(width: 3),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                height: 1.0,
                color: fgColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
