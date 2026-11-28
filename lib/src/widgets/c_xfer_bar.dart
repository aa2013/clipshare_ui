import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Dual-layer transfer progress bar with inverted text over the filled region.
class CXferBar extends StatelessWidget {
  const CXferBar({
    super.key,
    required this.value,
    this.left = '',
    this.right = '',
  });

  /// Progress from 0 to 100.
  final double value;
  final String left;
  final String right;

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
                // 品牌层：裁剪窗宽=进度，内部仍按整条宽排版（OverflowBox
                // 允许溢出），两层文本位置一致，只有窗口随进度右移，
                // 对齐 web 的 clip-path: inset(0 calc(100% - var(--p)) 0 0)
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
                          color: colors.brandFill,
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
