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
    this.customLabel = '自定义',
    this.customFallback,
    this.alignEnd = false,
  });

  final String value;
  final List<CColorOption> options;
  final ValueChanged<String> onChanged;
  final Color? customColor;
  final ValueChanged<Color>? onCustomChanged;

  /// Label of the custom color row (web .c-color-custom).
  final String customLabel;

  /// Swatch shown before a custom color is picked (web customFallback).
  final Color? customFallback;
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

    return CPopover(
      minWidth: 120,
      maxWidth: 220,
      padding: const EdgeInsets.all(12),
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
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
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
              ],
            ),
            if (onCustomChanged != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _CustomColorRow(
                  label: customLabel,
                  fallback:
                      customColor ?? customFallback ?? options.first.color,
                  onPick: (color) {
                    onCustomChanged!(color);
                    close();
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Custom color row: label + swatch; tapping expands an inline swatch grid.
/// The web uses a native `input[type=color]` here, which has no Flutter web
/// equivalent — the grid stands in for the native picker dialog.
class _CustomColorRow extends StatefulWidget {
  const _CustomColorRow({
    required this.label,
    required this.fallback,
    required this.onPick,
  });

  final String label;
  final Color fallback;
  final ValueChanged<Color> onPick;

  @override
  State<_CustomColorRow> createState() => _CustomColorRowState();
}

class _CustomColorRowState extends State<_CustomColorRow> {
  bool _expanded = false;

  static const _swatches = [
    Color(0xFFE5484D),
    Color(0xFFE58A48),
    Color(0xFFE5C048),
    Color(0xFF8BC34A),
    Color(0xFF26A69A),
    Color(0xFF42A5F5),
    Color(0xFF5C6BC0),
    Color(0xFF8B7FF0),
    Color(0xFFAB47BC),
    Color(0xFF795548),
    Color(0xFF607D8B),
    Color(0xFF37474F),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radii.borderSm,
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Text(
                    widget.label,
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                  const Spacer(),
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: widget.fallback,
                      borderRadius: radii.borderSm,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_expanded) ...[
          SizedBox(height: sp.sp2),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final swatch in _swatches)
                GestureDetector(
                  onTap: () => widget.onPick(swatch),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: swatch,
                      borderRadius: radii.borderSm,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
