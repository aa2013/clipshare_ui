import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'c_material_config.dart';
import 'c_motion.dart';
import 'c_spacings.dart';
import 'c_text_theme.dart';
import 'c_theme_config.dart';

/// Builds Material ThemeData wrapped with ClipShare ThemeExtensions.
class CTheme {
  const CTheme._();

  static ThemeData light({
    CThemeConfig config = CThemeConfig.standard,
    CMaterialConfig? material,
  }) {
    return fromConfig(
      brightness: Brightness.light,
      config: config,
      material: material,
    );
  }

  static ThemeData dark({
    CThemeConfig config = CThemeConfig.standard,
    CMaterialConfig? material,
  }) {
    return fromConfig(
      brightness: Brightness.dark,
      config: config,
      material: material,
    );
  }

  static ThemeData fromConfig({
    required Brightness brightness,
    CThemeConfig config = CThemeConfig.standard,
    CMaterialConfig? material,
    CSpacings spacings = CSpacings.standard,
    CMotion motion = CMotion.standard,
  }) {
    final colors = config.colorsFor(brightness);
    final shadows = config.shadowsFor(brightness);
    final resolvedMaterial = material ?? config.material;
    final colorScheme = _buildColorScheme(brightness, colors);
    final textTheme = CTextTheme.build(colors, fontFamily: config.fontFamily);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: config.fontFamily,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colors.bg,
      dividerColor: colors.line,
      splashColor: colors.ink.withValues(alpha: 0.16),
      highlightColor: Colors.transparent,
      hoverColor: colors.stateHover,
      extensions: <ThemeExtension<dynamic>>[
        colors,
        config.radii,
        spacings,
        shadows,
        motion,
        resolvedMaterial,
      ],
    );
  }

  static ColorScheme _buildColorScheme(
    Brightness brightness,
    AppColors colors,
  ) {
    return ColorScheme(
      brightness: brightness,
      primary: colors.brandFill,
      onPrimary: colors.onBrand,
      primaryContainer: colors.brandSoft,
      onPrimaryContainer: colors.brandSoftInk,
      secondary: colors.brand2,
      onSecondary: colors.onBrand,
      secondaryContainer: colors.brandSofter,
      onSecondaryContainer: colors.brandSoftInk,
      error: colors.danger,
      onError: colors.onBrand,
      errorContainer: colors.dangerSoft,
      onErrorContainer: colors.danger,
      surface: colors.surface,
      onSurface: colors.ink,
      onSurfaceVariant: colors.ink2,
      surfaceContainerLow: colors.bg,
      surfaceContainer: colors.surface2,
      surfaceContainerHigh: colors.surface3,
      surfaceContainerHighest: colors.panelBg,
      outline: colors.line2,
      outlineVariant: colors.line,
      shadow: colors.scrim,
      scrim: colors.scrim,
    );
  }
}
