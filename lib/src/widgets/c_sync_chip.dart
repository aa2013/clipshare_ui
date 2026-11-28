import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_progress_status.dart';

/// Compact pill button showing sync ring progress and count.
class CSyncChip extends StatelessWidget {
  const CSyncChip({
    super.key,
    required this.done,
    required this.total,
    required this.percent,
    this.onTap,
  });

  final int done;
  final int total;
  final double percent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    return Material(
      color: colors.ink.withValues(alpha: 0.08),
      borderRadius: radii.borderFull,
      child: InkWell(
        borderRadius: radii.borderFull,
        splashColor: colors.ink.withValues(alpha: 0.14),
        highlightColor: Colors.transparent,
        hoverColor: colors.ink.withValues(alpha: 0.12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: sp.sp2, vertical: sp.sp1),
          child: CProgressStatus(percent: percent, value: Text('$done/$total')),
        ),
      ),
    );
  }
}
