import 'package:material_ui/material_ui.dart';

import '../theme/spacings.dart';
import '../theme/theme_context.dart';
import 'center_splash.dart';

/// 可滚动的年份网格。
/// Scrollable year grid.
class CYearGrid extends StatefulWidget {
  const CYearGrid({
    super.key,
    required this.year,
    required this.onPickYear,
    this.minYear = 1970,
    this.maxYear = 2100,
    this.currentYear,
  });

  final int year;
  final ValueChanged<int> onPickYear;
  final int minYear;
  final int maxYear;
  final int? currentYear;

  @override
  State<CYearGrid> createState() => _CYearGridState();
}

class _CYearGridState extends State<CYearGrid> {
  static const _columns = 3;
  static const _rowHeight = 36.0;
  static const _rowSpacing = 4.0;

  /// 年份行与日期单元共享触控高度。
  /// Year rows share the date cell touch height.
  double get _effectiveRowHeight => CControlSizes.current.touch
      ? CControlSizes.current.calendarDay : _rowHeight;

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final index = (widget.year - widget.minYear).clamp(
      0,
      widget.maxYear - widget.minYear,
    );
    final row = index ~/ _columns;
    final initialOffset = (row * (_effectiveRowHeight + _rowSpacing) - 64).clamp(
      0.0,
      double.infinity,
    );
    _scrollController = ScrollController(initialScrollOffset: initialOffset);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final nowYear = widget.currentYear ?? DateTime.now().year;
    final count = widget.maxYear - widget.minYear + 1;

    return SizedBox(
      height: context.cControls.touch ? 236 : 196,
      child: GridView.builder(
        // 年份列表位于弹层内部，不继承页面的安全区留白。
        // The embedded year list does not inherit page safe-area padding.
        padding: EdgeInsets.zero,
        controller: _scrollController,
        itemCount: count,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _columns,
          mainAxisExtent: _effectiveRowHeight,
          mainAxisSpacing: _rowSpacing,
          crossAxisSpacing: 6,
        ),
        itemBuilder: (context, index) {
          final item = widget.minYear + index;
          final selected = item == widget.year;
          final isCurrent = item == nowYear;
          return Material(
            color: selected
                ? colors.brandFill
                : isCurrent
                ? colors.brandSoft
                : Colors.transparent,
            borderRadius: radii.borderFull,
            child: CCenterSplash(
              splashColor: colors.ink.withValues(alpha: 0.12),
              hoverColor: selected || isCurrent
                  ? Colors.transparent
                  : colors.stateHover,
              borderRadius: radii.borderFull,
              onTap: () => widget.onPickYear(item),
              child: Center(
                child: Text(
                  '$item',
                  style: TextStyle(
                    fontSize: context.cControls.touch ? context.cControls.calendarFont : 12.5,
                    fontWeight: selected || isCurrent
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: selected
                        ? colors.onBrand
                        : isCurrent
                        ? colors.brandSoftInk
                        : colors.ink,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
