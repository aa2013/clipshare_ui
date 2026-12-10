import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'ring_progress.dart';

/// 进度圈状态行，完成后切换为对勾。
/// Ring progress status row that switches to a checkmark when done.
class CProgressStatus extends StatelessWidget {
  const CProgressStatus({
    super.key,
    required this.percent,
    this.complete,
    this.size = 14,
    this.label,
    this.value,
    this.doneLabel,
    this.doneIcon,
  });

  final double percent;
  final bool? complete;
  final double size;
  final String? label;
  final Widget? value;
  final String? doneLabel;
  final Widget? doneIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    final isDone = complete ?? (percent >= 100);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      child: isDone
          ? Row(
              key: const ValueKey('done'),
              mainAxisSize: MainAxisSize.min,
              children: [
                IconTheme(
                  data: IconThemeData(size: sp.iconSm, color: colors.online),
                  child: doneIcon ?? const Icon(Icons.check_circle_outline),
                ),
                if (doneLabel != null && doneLabel!.isNotEmpty) ...[
                  SizedBox(width: sp.sp1),
                  Text(
                    doneLabel!,
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ],
              ],
            )
          : Row(
              key: const ValueKey('running'),
              mainAxisSize: MainAxisSize.min,
              children: [
                CRingProgress(value: percent, size: size),
                if (label != null && label!.isNotEmpty) ...[
                  SizedBox(width: sp.sp1),
                  Text(
                    label!,
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ],
                if (value != null) ...[
                  SizedBox(width: sp.sp1),
                  DefaultTextStyle.merge(
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: colors.ink2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    child: value!,
                  ),
                ],
              ],
            ),
    );
  }
}
