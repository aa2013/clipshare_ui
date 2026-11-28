import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_center_splash.dart';

/// Scrollable 3-column year grid (1970-2100) matching ClipShare CYearGrid.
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

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    final index = (widget.year - widget.minYear).clamp(
      0,
      widget.maxYear - widget.minYear,
    );
    final row = index ~/ _columns;
    final initialOffset = (row * (_rowHeight + _rowSpacing) - 64).clamp(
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
      height: 196,
      child: GridView.builder(
        controller: _scrollController,
        itemCount: count,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: _columns,
          mainAxisExtent: _rowHeight,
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
              // 实底格不给悬停底，与日/月端点格一致
              hoverColor: selected || isCurrent
                  ? Colors.transparent
                  : colors.stateHover,
              borderRadius: radii.borderFull,
              onTap: () => widget.onPickYear(item),
              child: Center(
                child: Text(
                  '$item',
                  style: TextStyle(
                    fontSize: 12.5,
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
