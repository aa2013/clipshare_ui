import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_button.dart';
import 'c_icon_button.dart';
import 'c_month_panel.dart';
import 'c_popover.dart';

/// Month range value for CMonthRangePicker.
@immutable
class CMonthRange {
  const CMonthRange({this.start, this.end});

  final CMonthValue? start;
  final CMonthValue? end;
}

/// Month-range picker field matching ClipShare CMonthRangePicker.
class CMonthRangePicker extends StatelessWidget {
  const CMonthRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.startPlaceholder = 'Start month',
    this.endPlaceholder = 'End month',
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Confirm',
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

  /// Month cell labels, January first (web formats via Intl per locale).
  final List<String> monthLabels;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final hasAny = value.start != null || value.end != null;

    Widget buildTrigger(String text, bool empty, VoidCallback onTap) {
      return Material(
        color: colors.surface2,
        borderRadius: radii.borderMd,
        child: InkWell(
          borderRadius: radii.borderMd,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month,
                  size: sp.iconSm,
                  color: colors.muted,
                ),
                SizedBox(width: sp.sp2),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 13,
                    color: empty ? colors.faint : colors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CPopover(
          minWidth: 264,
          maxWidth: 288,
          maxHeight: 340,
          color: colors.surface.withValues(alpha: 0.52),
          sigma: 7,
          borderRadius: radii.borderLg,
          triggerBuilder: (context, open, toggle) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildTrigger(
                  value.start?.format() ?? startPlaceholder,
                  value.start == null,
                  toggle,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: sp.sp2),
                  child: Text('–', style: TextStyle(color: colors.muted)),
                ),
                buildTrigger(
                  value.end?.format() ?? endPlaceholder,
                  value.end == null,
                  toggle,
                ),
              ],
            );
          },
          contentBuilder: (context, close) => _MonthRangePopoverBody(
            initialStart: value.start,
            initialEnd: value.end,
            cancelLabel: cancelLabel,
            confirmLabel: confirmLabel,
            monthLabels: monthLabels,
            onCancel: close,
            onConfirm: (start, end) {
              if (start != null && end != null) {
                onChanged(CMonthRange(start: start, end: end));
              }
              close();
            },
          ),
        ),
        if (hasAny) ...[
          SizedBox(width: sp.sp1),
          CIconButton(
            size: CIconButtonSize.sm,
            icon: const Icon(Icons.close),
            onPressed: () => onChanged(const CMonthRange()),
          ),
        ],
      ],
    );
  }
}

class _MonthRangePopoverBody extends StatefulWidget {
  const _MonthRangePopoverBody({
    required this.initialStart,
    required this.initialEnd,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.monthLabels,
    required this.onCancel,
    required this.onConfirm,
  });

  final CMonthValue? initialStart;
  final CMonthValue? initialEnd;
  final String cancelLabel;
  final String confirmLabel;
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
    _year = widget.initialStart?.year ?? DateTime.now().year;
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
          monthLabels: widget.monthLabels,
          onYearChanged: (next) => setState(() => _year = next),
          onSelectMonth: _pickMonth,
        ),
        SizedBox(height: sp.sp2),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CButton(
              label: widget.cancelLabel,
              size: CButtonSize.sm,
              tone: CButtonTone.plain,
              onPressed: widget.onCancel,
            ),
            SizedBox(width: sp.sp1),
            CButton(
              label: widget.confirmLabel,
              size: CButtonSize.sm,
              onPressed: () => widget.onConfirm(_start, _end),
            ),
          ],
        ),
      ],
    );
  }
}
