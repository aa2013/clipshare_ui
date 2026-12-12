import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'material_config.dart';
import 'motion.dart';
import 'radii.dart';
import 'shadows.dart';
import 'spacings.dart';

/// 主题扩展的 BuildContext 访问器。
/// BuildContext accessors for theme extensions.
extension CThemeContext on BuildContext {
  ThemeData get _theme => Theme.of(this);
  bool get _isDark => _theme.brightness == Brightness.dark;

  AppColors get appColors =>
      _theme.extension<AppColors>() ??
      (_isDark ? AppColors.dark : AppColors.light);

  CRadii get cRadii => _theme.extension<CRadii>() ?? CRadii.standard;

  /// 当前平台的交互控件尺寸。
  /// Interactive control sizes for the current platform.
  CControlSizes get cControls => CControlSizes.current;

  CSpacings get cSpacings =>
      _theme.extension<CSpacings>() ?? CSpacings.standard;

  CShadows get cShadows =>
      _theme.extension<CShadows>() ??
      (_isDark ? CShadows.dark : CShadows.light);

  CMotion get cMotion => _theme.extension<CMotion>() ?? CMotion.standard;

  CMaterialConfig get cMaterial =>
      _theme.extension<CMaterialConfig>() ?? CMaterialConfig.standard;
}
