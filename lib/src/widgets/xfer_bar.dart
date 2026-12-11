import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

/// 双层传输进度条，填充区内反色文本。
/// Two-layer transfer bar with inverted text over the fill.
class CXferBar extends StatelessWidget {
  const CXferBar({
    super.key,
    required this.value,
    this.left = '',
    this.right = '',
    this.error = false,
  });

  final double value;
  final String left;
  final String right;

  /// 失败态：填充层改用错误色。
  /// Failure state: the fill layer switches to the danger color.
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;

    final clamped = value.clamp(0.0, 100.0);
    final pctText = '${clamped.round()}%';

    Widget buildLabels(Color textColor) {
      final style = TextStyle(
        fontSize: 12,
        color: textColor,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: sp.sp2),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    left,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
                SizedBox(width: sp.sp6),
                Flexible(
                  child: Text(
                    right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                ),
              ],
            ),
            Text(pctText, style: style),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: radii.borderSm,
      child: SizedBox(
        height: 22,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final barWidth = constraints.maxWidth;
            final fillWidth = barWidth * (clamped / 100);
            return Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: colors.surface3),
                buildLabels(colors.muted),
                AnimatedPositioned(
                  duration: motion.transLg,
                  curve: motion.easeInOut,
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: fillWidth,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.centerLeft,
                      minWidth: 0,
                      maxWidth: barWidth,
                      child: SizedBox(
                        width: barWidth,
                        height: 22,
                        child: ColoredBox(
                          color: error ? colors.danger : colors.brandFill,
                          child: buildLabels(colors.onBrand),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
