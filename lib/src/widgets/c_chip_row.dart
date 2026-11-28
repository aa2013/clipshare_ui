import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_chip.dart';

/// Item descriptor for CChipRow.
class CChipRowItem {
  const CChipRowItem({required this.key, required this.label, this.color});

  final String key;
  final String label;
  final Color? color;
}

/// Horizontally scrollable single-select chip row with optional color dots.
class CChipRow extends StatelessWidget {
  const CChipRow({
    super.key,
    required this.items,
    required this.selectedKey,
    required this.onChanged,
    this.padding,
  });

  final List<CChipRowItem> items;
  final String selectedKey;
  final ValueChanged<String> onChanged;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final radii = context.cRadii;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding:
          padding ?? EdgeInsets.symmetric(horizontal: sp.sp4, vertical: sp.sp1),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: sp.sp2),
            CChip(
              label: items[i].label,
              selected: items[i].key == selectedKey,
              leading: items[i].color != null
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: items[i].color,
                        borderRadius: radii.borderSm,
                      ),
                    )
                  : null,
              onTap: () => onChanged(items[i].key),
            ),
          ],
        ],
      ),
    );
  }
}
