import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_popover.dart';
import 'c_tooltip.dart';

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
///
/// Trigger matches the web .c-color-trigger: a 24x24 rounded cell that owns
/// the hover background and the water ripple, with the 12px color chip
/// centered inside.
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
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radii.borderSm,
            splashFactory: InkRipple.splashFactory,
            splashColor: colors.ink.withValues(alpha: 0.16),
            highlightColor: Colors.transparent,
            hoverColor: colors.stateHover,
            onTap: toggle,
            child: SizedBox(
              width: 24,
              height: 24,
              child: Center(
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _activeColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      contentBuilder: (context, close) {
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final opt in options)
              GestureDetector(
                onTap: () {
                  onChanged(opt.value);
                  close();
                },
                child: CTooltip(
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
