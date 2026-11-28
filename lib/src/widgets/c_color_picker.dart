import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_popover.dart';

/// Preset color option for CColorPicker.
class CColorOption {
  const CColorOption({
    required this.value,
    required this.color,
    required this.label,
  });

  final String value;
  final Color color;
  final String label;
}

/// Swatch trigger + preset color popover picker.
class CColorPicker extends StatelessWidget {
  const CColorPicker({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.customColor,
    this.onCustomChanged,
    this.alignEnd = false,
  });

  final String value;
  final List<CColorOption> options;
  final ValueChanged<String> onChanged;
  final Color? customColor;
  final ValueChanged<Color>? onCustomChanged;
  final bool alignEnd;

  Color get _activeColor {
    if (customColor != null) return customColor!;
    for (final opt in options) {
      if (opt.value == value) return opt.color;
    }
    return options.isNotEmpty ? options.first.color : Colors.transparent;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    return CPopover(
      minWidth: 120,
      maxWidth: 220,
      alignEnd: alignEnd,
      triggerBuilder: (context, open, toggle) {
        return InkWell(
          borderRadius: radii.borderSm,
          onTap: toggle,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _activeColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        );
      },
      contentBuilder: (context, close) {
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final opt in options)
              GestureDetector(
                onTap: () {
                  onChanged(opt.value);
                  close();
                },
                child: Tooltip(
                  message: opt.label,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: opt.color,
                      borderRadius: radii.borderSm,
                    ),
                    child: (customColor == null && opt.value == value)
                        ? Icon(Icons.check, size: 14, color: colors.onBrand)
                        : null,
                  ),
                ),
              ),
            if (onCustomChanged != null)
              Padding(
                padding: EdgeInsets.only(top: sp.sp1),
                child: Text(
                  'Custom',
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ),
          ],
        );
      },
    );
  }
}
