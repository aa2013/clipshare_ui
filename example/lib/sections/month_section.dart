import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class MonthSection extends StatefulWidget {
  const MonthSection({super.key});

  @override
  State<MonthSection> createState() => _MonthSectionState();
}

class _MonthSectionState extends State<MonthSection> {
  CMonthRange _monthRange = const CMonthRange(
    start: CMonthValue(2026, 9),
    end: CMonthValue(2026, 11),
  );

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;

    return DemoSection(
      title: l10n.monthTitle,
      desc: l10n.monthDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DemoCol(
            maxWidth: 380,
            gap: sp.sp2,
            children: [
              DemoCaption(l10n.monthRangeCaption),
              CMonthRangePicker(
                value: _monthRange,
                onChanged: (r) => setState(() => _monthRange = r),
                startPlaceholder: l10n.monthStartPlaceholder,
                endPlaceholder: l10n.monthEndPlaceholder,
                cancelLabel: l10n.commonCancel,
                confirmLabel: l10n.commonConfirm,
                monthLabels: [
                  l10n.monthLabel1,
                  l10n.monthLabel2,
                  l10n.monthLabel3,
                  l10n.monthLabel4,
                  l10n.monthLabel5,
                  l10n.monthLabel6,
                  l10n.monthLabel7,
                  l10n.monthLabel8,
                  l10n.monthLabel9,
                  l10n.monthLabel10,
                  l10n.monthLabel11,
                  l10n.monthLabel12,
                ],
              ),
              Text(
                l10n.monthCurrentRange(
                  _monthRange.start?.format() ?? '—',
                  _monthRange.end?.format() ?? '—',
                ),
                style: TextStyle(
                  fontSize: 12,
                  color: colors.muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SizedBox(height: sp.sp2),
          Text(
            l10n.monthNote,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
