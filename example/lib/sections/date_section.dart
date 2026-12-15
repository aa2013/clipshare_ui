import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class DateSection extends StatefulWidget {
  const DateSection({super.key});

  @override
  State<DateSection> createState() => _DateSectionState();
}

class _DateSectionState extends State<DateSection> {
  CDateRange _dateRange = CDateRange(
    start: DateTime(2026, 11, 3),
    end: DateTime(2026, 11, 18),
  );
  DateTime? _singleDate = DateTime(2026, 11, 28);

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;

    String fmt(DateTime? d) =>
        d == null ? '—' : '${d.year}-${two(d.month)}-${two(d.day)}';

    Widget readout(String text) => Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: colors.muted,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    return DemoSection(
      title: l10n.dateTitle,
      desc: l10n.dateDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DemoCols(
            children: [
              DemoCol(
                maxWidth: 380,
                gap: sp.sp2,
                children: [
                  DemoCaption(l10n.dateRangeCaption),
                  CDateRangePicker(
                    value: _dateRange,
                    onChanged: (r) => setState(() => _dateRange = r),
                    startPlaceholder: l10n.dateStartPlaceholder,
                    endPlaceholder: l10n.dateEndPlaceholder,
                    weekdayLabels: [
                      l10n.dateWeekdaySun,
                      l10n.dateWeekdayMon,
                      l10n.dateWeekdayTue,
                      l10n.dateWeekdayWed,
                      l10n.dateWeekdayThu,
                      l10n.dateWeekdayFri,
                      l10n.dateWeekdaySat,
                    ],
                    cancelLabel: l10n.commonCancel,
                    confirmLabel: l10n.commonConfirm,
                  ),
                  readout(
                    l10n.dateCurrentRange(
                      fmt(_dateRange.start),
                      fmt(_dateRange.end),
                    ),
                  ),
                ],
              ),
              DemoCol(
                maxWidth: 380,
                gap: sp.sp2,
                children: [
                  DemoCaption(l10n.dateSingleCaption),
                  CDatePicker(
                    value: _singleDate,
                    onChanged: (d) => setState(() => _singleDate = d),
                    placeholder: l10n.dateChooseDate,
                    weekdayLabels: [
                      l10n.dateWeekdaySun,
                      l10n.dateWeekdayMon,
                      l10n.dateWeekdayTue,
                      l10n.dateWeekdayWed,
                      l10n.dateWeekdayThu,
                      l10n.dateWeekdayFri,
                      l10n.dateWeekdaySat,
                    ],
                    cancelLabel: l10n.commonCancel,
                    confirmLabel: l10n.commonConfirm,
                  ),
                  readout(l10n.commonCurrent(fmt(_singleDate))),
                ],
              ),
            ],
          ),
          SizedBox(height: sp.sp2),
          Text(
            l10n.dateNote,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
