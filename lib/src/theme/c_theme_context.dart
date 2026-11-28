import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'c_material_config.dart';
import 'c_motion.dart';
import 'c_radii.dart';
import 'c_shadows.dart';
import 'c_spacings.dart';

/// Ergonomic BuildContext accessors for ClipShare ThemeExtensions.
extension CThemeContext on BuildContext {
  ThemeData get _theme => Theme.of(this);
  bool get _isDark => _theme.brightness == Brightness.dark;

  AppColors get appColors =>
      _theme.extension<AppColors>() ??
      (_isDark ? AppColors.dark : AppColors.light);

  CRadii get cRadii => _theme.extension<CRadii>() ?? CRadii.standard;

  CSpacings get cSpacings =>
      _theme.extension<CSpacings>() ?? CSpacings.standard;

  CShadows get cShadows =>
      _theme.extension<CShadows>() ??
      (_isDark ? CShadows.dark : CShadows.light);

  CMotion get cMotion => _theme.extension<CMotion>() ?? CMotion.standard;

  CMaterialConfig get cMaterial =>
      _theme.extension<CMaterialConfig>() ?? CMaterialConfig.standard;
}
