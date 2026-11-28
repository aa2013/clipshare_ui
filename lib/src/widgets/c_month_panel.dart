import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_icon_button.dart';
import 'c_year_grid.dart';

/// Normalized year-month reference for CMonthPanel and CMonthRangePicker.
@immutable
class CMonthValue implements Comparable<CMonthValue> {
  const CMonthValue(this.year, this.month);

  final int year;
  final int month;

  int get _ordinal => year * 12 + (month - 1);

  @override
  int compareTo(CMonthValue other) => _ordinal.compareTo(other._ordinal);

  @override
  bool operator ==(Object other) =>
      other is CMonthValue && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);

  String format() => '$year-${month.toString().padLeft(2, '0')}';
}

/// Single-year month grid (3x4) with year-grid switcher matching CMonthPanel.
class CMonthPanel extends StatefulWidget {
  const CMonthPanel({
    super.key,
    required this.year,
    required this.onYearChanged,
    required this.onSelectMonth,
    this.start,
    this.end,
    this.minYear = 1970,
    this.maxYear = 2100,
  });

  final int year;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<CMonthValue> onSelectMonth;
  final CMonthValue? start;
  final CMonthValue? end;
  final int minYear;
  final int maxYear;

  @override
  State<CMonthPanel> createState() => _CMonthPanelState();
}

class _CMonthPanelState extends State<CMonthPanel> {
  bool _yearMode = false;

  static const _monthLabels = [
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
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final now = DateTime.now();
    final currentMonth = CMonthValue(now.year, now.month);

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
                      '${widget.year}',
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
                    onPressed: widget.year > widget.minYear
                        ? () => widget.onYearChanged(widget.year - 1)
                        : null,
                  ),
                  CIconButton(
                    size: CIconButtonSize.sm,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: widget.year < widget.maxYear
                        ? () => widget.onYearChanged(widget.year + 1)
                        : null,
                  ),
                ],
              ),
          ],
        ),
        SizedBox(height: sp.sp2),
        if (_yearMode)
          CYearGrid(
            year: widget.year,
            minYear: widget.minYear,
            maxYear: widget.maxYear,
            onPickYear: (picked) {
              widget.onYearChanged(picked);
              setState(() => _yearMode = false);
            },
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 12,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisExtent: 36,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              final cell = CMonthValue(widget.year, index + 1);
              final isStart = widget.start == cell;
              final isEnd = widget.end == cell;
              final isEdge = isStart || isEnd;
              final inRange =
                  widget.start != null &&
                  widget.end != null &&
                  cell.compareTo(widget.start!) > 0 &&
                  cell.compareTo(widget.end!) < 0;
              final isCurrent = cell == currentMonth;

              return Material(
                color: isEdge
                    ? colors.brandFill
                    : inRange
                    ? colors.brandSoft
                    : Colors.transparent,
                borderRadius: radii.borderFull,
                child: InkWell(
                  borderRadius: radii.borderFull,
                  onTap: () => widget.onSelectMonth(cell),
                  child: Center(
                    child: Text(
                      _monthLabels[index],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: isEdge || isCurrent
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: isEdge
                            ? colors.onBrand
                            : inRange || isCurrent
                            ? colors.brandSoftInk
                            : colors.ink,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
