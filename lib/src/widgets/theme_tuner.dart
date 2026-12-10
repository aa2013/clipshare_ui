import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/theme_config.dart';
import '../theme/theme_context.dart';
import 'button.dart';
import 'color_picker.dart';
import 'switch.dart';

/// 运行时主题调色面板。
/// Runtime theme tuner panel.
class CThemeTuner extends StatelessWidget {
  const CThemeTuner({
    super.key,
    required this.config,
    required this.onChanged,
    required this.onReset,
    this.onExportJson,
  });

  final CThemeConfig config;
  final ValueChanged<CThemeConfig> onChanged;
  final VoidCallback onReset;
  final ValueChanged<String>? onExportJson;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColors = config.colorsFor(
      isDark ? Brightness.dark : Brightness.light,
    );

    const brandPresets = [
      CColorOption(
        value: 'blue',
        color: Color(0xFF4262B8),
        label: 'Brand Blue',
      ),
      CColorOption(value: 'violet', color: Color(0xFF7B6CE8), label: 'Violet'),
      CColorOption(value: 'teal', color: Color(0xFF1F9D6B), label: 'Teal'),
      CColorOption(value: 'amber', color: Color(0xFFD08726), label: 'Amber'),
    ];

    void updateColors(AppColors next) {
      onChanged(
        isDark
            ? config.copyWith(darkColors: next)
            : config.copyWith(lightColors: next),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Use Blur', style: TextStyle(fontSize: 13, color: colors.ink)),
            CSwitch(
              value: config.material.useBlur,
              onChanged: (v) {
                onChanged(
                  config.copyWith(
                    material: config.material.copyWith(useBlur: v),
                  ),
                );
                return true;
              },
            ),
          ],
        ),
        SizedBox(height: sp.sp2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Use Gradient',
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
            CSwitch(
              value: config.material.useGradient,
              onChanged: (v) {
                onChanged(
                  config.copyWith(
                    material: config.material.copyWith(useGradient: v),
                  ),
                );
                return true;
              },
            ),
          ],
        ),
        SizedBox(height: sp.sp2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Brand Accent',
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
            CColorPicker(
              value: 'blue',
              customColor: activeColors.brandFill,
              options: brandPresets,
              onChanged: (key) {
                final picked = brandPresets.firstWhere((e) => e.value == key);
                updateColors(
                  activeColors.copyWith(
                    brand: picked.color,
                    brandFill: picked.color,
                    gradA: picked.color,
                  ),
                );
              },
            ),
          ],
        ),
        SizedBox(height: sp.sp3),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            CButton(
              label: 'Reset',
              size: CButtonSize.sm,
              tone: CButtonTone.plain,
              onPressed: onReset,
            ),
            if (onExportJson != null) ...[
              SizedBox(width: sp.sp2),
              CButton(
                label: 'Export JSON',
                size: CButtonSize.sm,
                onPressed: () => onExportJson!(config.toJsonString()),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
