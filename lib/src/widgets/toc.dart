import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

/// 目录章节条目。
/// Table-of-contents section entry.
class CTocItem {
  const CTocItem({required this.label});

  final String label;
}

/// 带编号的文本目录导航列表。
/// Numbered text table-of-contents navigation list.
class CToc extends StatelessWidget {
  const CToc({
    super.key,
    required this.items,
    required this.activeIndex,
    required this.onSelect,
  });

  final List<CTocItem> items;
  final int activeIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: 2),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radii.borderSm,
              splashColor: colors.brand.withValues(alpha: 0.12),
              highlightColor: Colors.transparent,
              hoverColor: colors.stateHover,
              onTap: () => onSelect(i),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: sp.sp2, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      child: Text(
                        (i + 1).toString().padLeft(2, '0'),
                        style: TextStyle(
                          fontSize: 12,
                          color: i == activeIndex ? colors.brand : colors.muted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    SizedBox(width: sp.sp2),
                    Text(
                      items[i].label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: i == activeIndex
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: i == activeIndex ? colors.brand : colors.ink2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
