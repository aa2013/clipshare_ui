import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_button.dart';
import 'c_icon_button.dart';
import 'c_popover.dart';
import 'c_year_grid.dart';

/// Date range value for CDateRangePicker.
class CDateRange {
  const CDateRange({this.start, this.end});

  final DateTime? start;
  final DateTime? end;
}

/// Single date field with calendar popover and year-grid jump.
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

  /// Weekday headers in Monday-first order (web FIRST_DAY_OF_WEEK = 1).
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
    final sp = context.cSpacings;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CPopover(
          minWidth: 272,
          maxWidth: 296,
          maxHeight: 372,
          color: colors.surface.withValues(alpha: 0.52),
          sigma: 7,
          borderRadius: radii.borderLg,
          triggerBuilder: (context, open, toggle) {
            return Material(
              color: colors.surface2,
              borderRadius: radii.borderMd,
              child: InkWell(
                borderRadius: radii.borderMd,
                onTap: toggle,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: sp.sp3,
                    vertical: sp.sp2,
                  ),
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
                        value != null ? _format(value!) : placeholder,
                        style: TextStyle(
                          fontSize: 13,
                          color: value != null ? colors.ink : colors.faint,
                        ),
                      ),
                    ],
                  ),
                ),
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
        ),
        if (value != null) ...[
          SizedBox(width: sp.sp1),
          CIconButton(
            size: CIconButtonSize.sm,
            icon: const Icon(Icons.close),
            onPressed: () => onChanged(null),
          ),
        ],
      ],
    );
  }
}

/// Date-range picker field sharing a single calendar popover with start/end triggers.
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
  });

  final CDateRange value;
  final ValueChanged<CDateRange> onChanged;
  final String startPlaceholder;
  final String endPlaceholder;

  /// Weekday headers in Monday-first order (web FIRST_DAY_OF_WEEK = 1).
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
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: empty ? colors.faint : colors.ink,
                    ),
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
        Flexible(
          child: CPopover(
            minWidth: 272,
            maxWidth: 296,
            maxHeight: 372,
            color: colors.surface.withValues(alpha: 0.52),
            sigma: 7,
            borderRadius: radii.borderLg,
            triggerBuilder: (context, open, toggle) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: buildTrigger(
                      value.start != null
                          ? _format(value.start!)
                          : startPlaceholder,
                      value.start == null,
                      toggle,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: sp.sp2),
                    child: Text('–', style: TextStyle(color: colors.muted)),
                  ),
                  Flexible(
                    child: buildTrigger(
                      value.end != null ? _format(value.end!) : endPlaceholder,
                      value.end == null,
                      toggle,
                    ),
                  ),
                ],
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
          ),
        ),
        if (hasAny) ...[
          SizedBox(width: sp.sp1),
          CIconButton(
            size: CIconButtonSize.sm,
            icon: const Icon(Icons.close),
            onPressed: () => onChanged(const CDateRange()),
          ),
        ],
      ],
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
    // Monday-first week order (web FIRST_DAY_OF_WEEK = Monday).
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
                    size: CIconButtonSize.sm,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    ),
                  ),
                  CIconButton(
                    size: CIconButtonSize.sm,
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
        if (_yearMode)
          CYearGrid(
            year: _month.year,
            onPickYear: (picked) => setState(() {
              _month = DateTime(picked, _month.month);
              _yearMode = false;
            }),
          )
        else
          GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                      final isStart = _start != null && _sameDay(day, _start!);
                      final isEnd = _end != null && _sameDay(day, _end!);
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
                      // Range band (web .cdate-band): one continuous strip
                      // across cells; start/end cells keep only the inner
                      // half. Hidden for a single-end draft.
                      final showBand =
                          !isSingle &&
                          _start != null &&
                          _end != null &&
                          (isEdge || inRange);
                      // ignore: avoid_print
                      print(
                        'day=${day.day} edge=$isEdge inRange=$inRange band=$showBand',
                      );
                      return Stack(
                        children: [
                          if (showBand)
                            Positioned.fill(
                              child: Align(
                                alignment: isStart
                                    ? Alignment.centerRight
                                    : isEnd
                                    ? Alignment.centerLeft
                                    : Alignment.center,
                                child: FractionallySizedBox(
                                  widthFactor: isEdge ? 0.5 : 1.0,
                                  // Web band: 35 of the 37px cell height.
                                  heightFactor: 35 / 37,
                                  child: ColoredBox(
                                    color: colors.brandSoft.withValues(
                                      alpha: 0.55,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          Center(
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                splashFactory: InkRipple.splashFactory,
                                splashColor: colors.ink.withValues(alpha: 0.16),
                                highlightColor: Colors.transparent,
                                hoverColor: isEdge
                                    ? Colors.transparent
                                    : colors.stateHover,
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
                          ),
                        ],
                      );
                    },
                  ),
            ],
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
