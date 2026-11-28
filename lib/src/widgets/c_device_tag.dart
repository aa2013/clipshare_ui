import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Online device count badge (collapses count & padding when count == 0).
class CDeviceTag extends StatelessWidget {
  const CDeviceTag({super.key, required this.count, this.icon});

  final int count;
  final Widget? icon;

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
            child: icon ?? const Icon(Icons.devices),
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
