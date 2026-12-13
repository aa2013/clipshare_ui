import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'center_splash.dart';
import 'icon_button.dart';
import 'pop_transition.dart';
import 'range_band.dart';
import 'year_grid.dart';

/// 年月值。
/// A normalized year-month value.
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

/// 单年月份网格面板，可切换年份选择。
/// Single-year month grid panel with a year switcher.
class CMonthPanel extends StatefulWidget {
  const CMonthPanel({
    super.key,
    required this.year,
    required this.onYearChanged,
    required this.onSelectMonth,
    this.start,
    this.end,
    this.firstMonth,
    this.lastMonth,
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

  /// 可选月份下界，为空时只看 [minYear]。
  /// Optional lower bound of selectable months; [minYear] applies when null.
  final CMonthValue? firstMonth;

  /// 可选月份上界，为空时只看 [maxYear]。
  /// Optional upper bound of selectable months; [maxYear] applies when null.
  final CMonthValue? lastMonth;

  final int minYear;
  final int maxYear;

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
    final minYear = widget.firstMonth?.year ?? widget.minYear;
    final maxYear = widget.lastMonth?.year ?? widget.maxYear;
    final year = widget.year.clamp(minYear, maxYear);

    /// 月份是否落在可选区间内。
    /// Whether the month falls inside the selectable bounds.
    bool isEnabled(CMonthValue month) {
      final first = widget.firstMonth;
      final last = widget.lastMonth;
      if (first != null && month.compareTo(first) < 0) {
        return false;
      }
      if (last != null && month.compareTo(last) > 0) {
        return false;
      }
      return true;
    }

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
                      '$year',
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
                    onPressed: year > minYear
                        ? () => widget.onYearChanged(year - 1)
                        : null,
                  ),
                  CIconButton(
                    size: .sm,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: year < maxYear
                        ? () => widget.onYearChanged(year + 1)
                        : null,
                  ),
                ],
              ),
          ],
        ),
        SizedBox(height: sp.sp2),
        COutInSwitch(
          child: KeyedSubtree(
            key: ValueKey(_yearMode ? 'years' : 'months'),
            child: _yearMode
                ? CYearGrid(
                    year: year,
                    minYear: minYear,
                    maxYear: maxYear,
                    onPickYear: (picked) {
                      widget.onYearChanged(picked);
                      setState(() => _yearMode = false);
                    },
                  )
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 12,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisExtent: 56,
                        ),
                    itemBuilder: (context, index) {
                      final cell = CMonthValue(year, index + 1);
                      final enabled = isEnabled(cell);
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
                      final isCurrent = enabled && cell == currentMonth;
                      final showBand =
                          enabled &&
                          !isSingle &&
                          widget.start != null &&
                          widget.end != null &&
                          (isEdge || inRange);

                      final cellBody = Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: isEdge
                              ? colors.brandFill
                              : isCurrent
                              ? colors.brandSoft
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          widget.monthLabels[index],
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isEdge || isCurrent
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: !enabled
                                ? colors.faint
                                : isEdge
                                ? colors.onBrand
                                : isCurrent
                                ? colors.brandSoftInk
                                : colors.ink,
                          ),
                        ),
                      );

                      return Stack(
                        children: [
                          if (showBand)
                            Positioned.fill(
                              child: CRangeBand(
                                color: colors.brandSoft.withValues(alpha: 0.55),
                                heightFactor: 54 / 56,
                                edge: isStart
                                    ? CRangeBandEdge.start
                                    : isEnd
                                    ? CRangeBandEdge.end
                                    : CRangeBandEdge.none,
                                cutRadius: 27,
                              ),
                            ),
                          Center(
                            child: enabled
                                ? CCenterSplash(
                                    splashColor: colors.ink.withValues(
                                      alpha: 0.12,
                                    ),
                                    hoverColor: isEdge
                                        ? Colors.transparent
                                        : colors.stateHover,
                                    customBorder: const CircleBorder(),
                                    onTap: () => widget.onSelectMonth(cell),
                                    child: cellBody,
                                  )
                                : cellBody,
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
