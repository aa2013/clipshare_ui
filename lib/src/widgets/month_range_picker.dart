import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'icon_button.dart';
import 'month_panel.dart';
import 'picker_dialog.dart';
import 'popover.dart';

/// 月份区间值。
/// A month range value.
@immutable
class CMonthRange {
  const CMonthRange({this.start, this.end});

  final CMonthValue? start;
  final CMonthValue? end;
}

/// 月份区间选择器。
/// A month-range picker field.
class CMonthRangePicker extends StatelessWidget {
  const CMonthRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.startPlaceholder = 'Start month',
    this.endPlaceholder = 'End month',
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Confirm',
    this.firstMonth,
    this.lastMonth,
    this.clearable = true,
    this.monthLabels = const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ],
  });

  final CMonthRange value;
  final ValueChanged<CMonthRange> onChanged;
  final String startPlaceholder;
  final String endPlaceholder;
  final String cancelLabel;
  final String confirmLabel;

  /// 可选月份下界，为空时不限制。
  /// Optional lower bound of selectable months.
  final CMonthValue? firstMonth;

  /// 可选月份上界，为空时不限制。
  /// Optional upper bound of selectable months.
  final CMonthValue? lastMonth;

  /// 是否展示清空按钮；必填范围的场景可关闭。
  /// Whether the clear button is shown; required-range scenarios can hide it.
  final bool clearable;

  final List<String> monthLabels;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final material = context.cMaterial;
    final hasAny = value.start != null || value.end != null;

    return CPopover(
      minWidth: 264,
      maxWidth: 288,
      maxHeight: 340,
      color: colors.resolvePickerBg(material.useBlur),
      sigma: 7,
      borderRadius: radii.borderLg,
      triggerBuilder: (context, open, toggle) {
        return CPickerField(
          open: open,
          onTap: toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CPickerFieldContent(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CPickerFieldValue(
                      label: value.start?.format() ?? startPlaceholder,
                      empty: value.start == null,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: sp.sp3),
                      child: Text(
                        '–',
                        style: TextStyle(fontSize: 13, color: colors.muted),
                      ),
                    ),
                    CPickerFieldValue(
                      label: value.end?.format() ?? endPlaceholder,
                      empty: value.end == null,
                    ),
                  ],
                ),
              ),
              if (hasAny && clearable)
                CIconButton(
                  size: CIconButtonSize.sm,
                  icon: const Icon(Icons.close),
                  onPressed: () => onChanged(const CMonthRange()),
                ),
            ],
          ),
        );
      },
      contentBuilder: (context, close) => _MonthRangePopoverBody(
        initialStart: value.start,
        initialEnd: value.end,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        firstMonth: firstMonth,
        lastMonth: lastMonth,
        monthLabels: monthLabels,
        onCancel: close,
        onConfirm: (start, end) {
          if (start != null && end != null) {
            onChanged(CMonthRange(start: start, end: end));
          }
          close();
        },
      ),
    );
  }
}

class _MonthRangePopoverBody extends StatefulWidget {
  const _MonthRangePopoverBody({
    required this.initialStart,
    required this.initialEnd,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.firstMonth,
    required this.lastMonth,
    required this.monthLabels,
    required this.onCancel,
    required this.onConfirm,
  });

  final CMonthValue? initialStart;
  final CMonthValue? initialEnd;
  final String cancelLabel;
  final String confirmLabel;
  final CMonthValue? firstMonth;
  final CMonthValue? lastMonth;
  final List<String> monthLabels;
  final VoidCallback onCancel;
  final void Function(CMonthValue? start, CMonthValue? end) onConfirm;

  @override
  State<_MonthRangePopoverBody> createState() => _MonthRangePopoverBodyState();
}

class _MonthRangePopoverBodyState extends State<_MonthRangePopoverBody> {
  late int _year;
  CMonthValue? _start;
  CMonthValue? _end;

  @override
  void initState() {
    super.initState();
    // 初始展示年份必须落在可选区间内，否则会停在越界年份。
    // The initially shown year must stay inside the selectable range.
    final now = DateTime.now();
    final initialYear = widget.initialStart?.year ?? now.year;
    final minYear = widget.firstMonth?.year ?? initialYear;
    final maxYear = widget.lastMonth?.year ?? initialYear;
    _year = initialYear.clamp(minYear, maxYear);
    _start = widget.initialStart;
    _end = widget.initialEnd;
  }

  void _pickMonth(CMonthValue month) {
    setState(() {
      if (_start == null || _end != null) {
        _start = month;
        _end = null;
      } else if (month.compareTo(_start!) < 0) {
        _end = _start;
        _start = month;
      } else {
        _end = month;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CMonthPanel(
          year: _year,
          start: _start,
          end: _end,
          firstMonth: widget.firstMonth,
          lastMonth: widget.lastMonth,
          monthLabels: widget.monthLabels,
          onYearChanged: (next) => setState(() => _year = next),
          onSelectMonth: _pickMonth,
        ),
        SizedBox(height: sp.sp2),
        CPickerFooter(
          cancelLabel: widget.cancelLabel,
          confirmLabel: widget.confirmLabel,
          onCancel: widget.onCancel,
          onConfirm: () => widget.onConfirm(_start, _end),
        ),
      ],
    );
  }
}
