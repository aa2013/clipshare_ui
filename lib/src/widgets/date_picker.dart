import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'center_splash.dart';
import 'icon_button.dart';
import 'picker_dialog.dart';
import 'pop_transition.dart';
import 'popover.dart';
import 'range_band.dart';
import 'year_grid.dart';

/// 日期区间值。
/// Date range value.
class CDateRange {
  const CDateRange({this.start, this.end});

  final DateTime? start;
  final DateTime? end;
}

/// 单日期选择输入框。
/// Single date picker field.
class CDatePicker extends StatelessWidget {
  const CDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Select date',
    this.weekdayLabels = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Confirm',
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String placeholder;

  /// 周一开头的星期表头。
  /// Weekday headers in Monday-first order.
  final List<String> weekdayLabels;
  final String cancelLabel;
  final String confirmLabel;

  String _format(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;

    return CPopover(
      minWidth: 272,
      maxWidth: 296,
      maxHeight: 372,
      color: colors.surface.withValues(alpha: 0.52),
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
                child: CPickerFieldValue(
                  label: value != null ? _format(value!) : placeholder,
                  empty: value == null,
                ),
              ),
              if (value != null)
                CIconButton(
                  size: .sm,
                  icon: const Icon(Icons.close),
                  onPressed: () => onChanged(null),
                ),
            ],
          ),
        );
      },
      contentBuilder: (context, close) => _CalendarPopoverBody(
        initialStart: value,
        initialEnd: value,
        rangeMode: false,
        weekdayLabels: weekdayLabels,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        onCancel: close,
        onConfirm: (start, _) {
          onChanged(start);
          close();
        },
      ),
    );
  }
}

/// 日期区间选择输入框。
/// Date range picker field.
class CDateRangePicker extends StatelessWidget {
  const CDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.startPlaceholder = 'Start date',
    this.endPlaceholder = 'End date',
    this.weekdayLabels = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Confirm',
    this.stretch = false,
  });

  final CDateRange value;
  final ValueChanged<CDateRange> onChanged;
  final String startPlaceholder;
  final String endPlaceholder;

  /// 周一开头的星期表头。
  /// Weekday headers in Monday-first order.
  final List<String> weekdayLabels;
  final String cancelLabel;
  final String confirmLabel;

  /// 触发字段是否撑满可用宽度，开始日期贴左、结束日期贴右。
  /// Whether the trigger fills the available width, with the start date on the
  /// left and the end date on the right.
  final bool stretch;

  String _format(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final hasAny = value.start != null || value.end != null;

    return CPopover(
      minWidth: 272,
      maxWidth: 296,
      maxHeight: 372,
      color: colors.surface.withValues(alpha: 0.52),
      sigma: 7,
      borderRadius: radii.borderLg,
      triggerBuilder: (context, open, toggle) {
        final axisSize = stretch ? MainAxisSize.max : MainAxisSize.min;
        final valuesAlignment = stretch
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start;
        return CPickerField(
          open: open,
          onTap: toggle,
          child: Row(
            mainAxisSize: axisSize,
            children: [
              CPickerFieldContent(
                child: Row(
                  mainAxisSize: axisSize,
                  mainAxisAlignment: valuesAlignment,
                  children: [
                    CPickerFieldValue(
                      label: value.start != null
                          ? _format(value.start!)
                          : startPlaceholder,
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
                      label: value.end != null
                          ? _format(value.end!)
                          : endPlaceholder,
                      empty: value.end == null,
                    ),
                  ],
                ),
              ),
              if (hasAny)
                CIconButton(
                  size: .sm,
                  icon: const Icon(Icons.close),
                  onPressed: () => onChanged(const CDateRange()),
                ),
            ],
          ),
        );
      },
      contentBuilder: (context, close) => _CalendarPopoverBody(
        initialStart: value.start,
        initialEnd: value.end,
        rangeMode: true,
        weekdayLabels: weekdayLabels,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        onCancel: close,
        onConfirm: (start, end) {
          if (start != null && end != null) {
            onChanged(CDateRange(start: start, end: end));
          }
          close();
        },
      ),
    );
  }
}

class _CalendarPopoverBody extends StatefulWidget {
  const _CalendarPopoverBody({
    required this.initialStart,
    required this.initialEnd,
    required this.rangeMode,
    required this.weekdayLabels,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  final DateTime? initialStart;
  final DateTime? initialEnd;
  final bool rangeMode;
  final List<String> weekdayLabels;
  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final void Function(DateTime? start, DateTime? end) onConfirm;

  @override
  State<_CalendarPopoverBody> createState() => _CalendarPopoverBodyState();
}

class _CalendarPopoverBodyState extends State<_CalendarPopoverBody> {
  late DateTime _month;
  DateTime? _start;
  DateTime? _end;
  bool _yearMode = false;

  @override
  void initState() {
    super.initState();
    final anchor = widget.initialStart ?? DateTime.now();
    _month = DateTime(anchor.year, anchor.month);
    _start = widget.initialStart;
    _end = widget.initialEnd;
  }

  void _pickDay(DateTime day) {
    setState(() {
      if (!widget.rangeMode) {
        _start = day;
        _end = day;
        return;
      }
      if (_start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _end = _start;
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final now = DateTime.now();

    final firstDay = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leadingEmpty = firstDay.weekday - 1;
    final cells = <DateTime?>[
      for (var i = 0; i < leadingEmpty; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(_month.year, _month.month, d),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              borderRadius: radii.borderSm,
              onTap: () => setState(() => _yearMode = !_yearMode),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _yearMode
                          ? '${_month.year}'
                          : '${_month.year}-${_month.month.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(width: 2),
                    AnimatedRotation(
                      turns: _yearMode ? 0.5 : 0,
                      duration: context.cMotion.micro,
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        size: sp.iconSm,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_yearMode)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CIconButton(
                    size: .sm,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    ),
                  ),
                  CIconButton(
                    size: .sm,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    ),
                  ),
                ],
              ),
          ],
        ),
        SizedBox(height: sp.sp1),
        COutInSwitch(
          child: KeyedSubtree(
            key: ValueKey(_yearMode ? 'years' : 'days'),
            child: _yearMode
                ? CYearGrid(
                    year: _month.year,
                    onPickYear: (picked) => setState(() {
                      _month = DateTime(picked, _month.month);
                      _yearMode = false;
                    }),
                  )
                : GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          mainAxisExtent: 37,
                        ),
                    children: [
                      for (final w in widget.weekdayLabels)
                        Center(
                          child: Text(
                            w,
                            style: TextStyle(fontSize: 11, color: colors.muted),
                          ),
                        ),
                      for (final day in cells)
                        if (day == null)
                          const SizedBox.shrink()
                        else
                          Builder(
                            builder: (context) {
                              final isStart =
                                  _start != null && _sameDay(day, _start!);
                              final isEnd =
                                  _end != null && _sameDay(day, _end!);
                              final isEdge = isStart || isEnd;
                              final isSingle =
                                  _start != null &&
                                  _end != null &&
                                  _sameDay(_start!, _end!);
                              final inRange =
                                  _start != null &&
                                  _end != null &&
                                  day.isAfter(_start!) &&
                                  day.isBefore(_end!);
                              final isToday = _sameDay(day, now);
                              final showBand =
                                  !isSingle &&
                                  _start != null &&
                                  _end != null &&
                                  (isEdge || inRange);
                              return Stack(
                                children: [
                                  if (showBand)
                                    Positioned.fill(
                                      child: CRangeBand(
                                        color: colors.brandSoft.withValues(
                                          alpha: 0.55,
                                        ),
                                        heightFactor: 35 / 37,
                                        edge: isStart
                                            ? CRangeBandEdge.start
                                            : isEnd
                                            ? CRangeBandEdge.end
                                            : CRangeBandEdge.none,
                                        cutRadius: 18,
                                      ),
                                    ),
                                  Center(
                                    child: CCenterSplash(
                                      splashColor: colors.ink.withValues(
                                        alpha: 0.12,
                                      ),
                                      hoverColor: isEdge
                                          ? Colors.transparent
                                          : colors.stateHover,
                                      customBorder: const CircleBorder(),
                                      onTap: () => _pickDay(day),
                                      child: Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: isEdge
                                              ? colors.brandFill
                                              : isToday
                                              ? colors.brandSoft
                                              : Colors.transparent,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${day.day}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: isEdge || isToday
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: isEdge
                                                ? colors.onBrand
                                                : isToday
                                                ? colors.brandSoftInk
                                                : colors.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                    ],
                  ),
          ),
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
