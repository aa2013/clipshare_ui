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

  final int year;
  final ValueChanged<int> onYearChanged;
  final ValueChanged<CMonthValue> onSelectMonth;
  final CMonthValue? start;
  final CMonthValue? end;
  final int minYear;
  final int maxYear;

  /// Month cell labels, January first (web formats via Intl per locale).
  final List<String> monthLabels;

  @override
  State<CMonthPanel> createState() => _CMonthPanelState();
}

class _CMonthPanelState extends State<CMonthPanel> {
  bool _yearMode = false;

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
              mainAxisExtent: 56,
            ),
            itemBuilder: (context, index) {
              final cell = CMonthValue(widget.year, index + 1);
              final isStart = widget.start == cell;
              final isEnd = widget.end == cell;
              final isEdge = isStart || isEnd;
              final isSingle =
                  widget.start != null && widget.start == widget.end;
              final inRange =
                  widget.start != null &&
                  widget.end != null &&
                  cell.compareTo(widget.start!) > 0 &&
                  cell.compareTo(widget.end!) < 0;
              final isCurrent = cell == currentMonth;
              // Range band (web .cmonth-band): continuous strip across the
              // adjacent cells, start/end keep the inner half only, hidden
              // for a single-end draft.
              final showBand =
                  !isSingle &&
                  widget.start != null &&
                  widget.end != null &&
                  (isEdge || inRange);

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
                          // Web band: 54 of the 56px cell height.
                          heightFactor: 54 / 56,
                          child: ColoredBox(
                            color: colors.brandSoft.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      splashFactory: InkRipple.splashFactory,
                      splashColor: colors.ink.withValues(alpha: 0.16),
                      highlightColor: Colors.transparent,
                      hoverColor: isEdge
                          ? Colors.transparent
                          : colors.stateHover,
                      onTap: () => widget.onSelectMonth(cell),
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          color: isEdge
                              ? colors.brandFill
                              : isCurrent
                              ? colors.brandSoft
                              : Colors.transparent,
                          borderRadius: radii.borderFull,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.monthLabels[index],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isEdge || isCurrent
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isEdge
                                ? colors.onBrand
                                : isCurrent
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
    );
  }
}
