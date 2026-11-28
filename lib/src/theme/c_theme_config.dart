import 'dart:convert';

import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'c_material_config.dart';
import 'c_radii.dart';
import 'c_shadows.dart';

/// External theme configuration supporting runtime tuning and versioned JSON.
class CThemeConfig {
  const CThemeConfig({
    this.version = currentVersion,
    this.name = 'default',
    required this.lightColors,
    required this.darkColors,
    this.radii = CRadii.standard,
    this.material = CMaterialConfig.standard,
    this.lightShadows = CShadows.light,
    this.darkShadows = CShadows.dark,
    this.fontFamily,
  });

  static const int currentVersion = 1;

  final int version;
  final String name;
  final AppColors lightColors;
  final AppColors darkColors;
  final CRadii radii;
  final CMaterialConfig material;
  final CShadows lightShadows;
  final CShadows darkShadows;
  final String? fontFamily;

  static const CThemeConfig standard = CThemeConfig(
    lightColors: AppColors.light,
    darkColors: AppColors.dark,
  );

  AppColors colorsFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkColors : lightColors;

  CShadows shadowsFor(Brightness brightness) =>
      brightness == Brightness.dark ? darkShadows : lightShadows;

  CThemeConfig copyWith({
    int? version,
    String? name,
    AppColors? lightColors,
    AppColors? darkColors,
    CRadii? radii,
    CMaterialConfig? material,
    CShadows? lightShadows,
    CShadows? darkShadows,
    String? fontFamily,
  }) {
    return CThemeConfig(
      version: version ?? this.version,
      name: name ?? this.name,
      lightColors: lightColors ?? this.lightColors,
      darkColors: darkColors ?? this.darkColors,
      radii: radii ?? this.radii,
      material: material ?? this.material,
      lightShadows: lightShadows ?? this.lightShadows,
      darkShadows: darkShadows ?? this.darkShadows,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }

  Map<String, dynamic> toJson() => {
    'version': version,
    'name': name,
    'lightColors': lightColors.toJson(),
    'darkColors': darkColors.toJson(),
    'radii': radii.toJson(),
    'material': material.toJson(),
    if (fontFamily != null) 'fontFamily': fontFamily,
  };

  String toJsonString({bool pretty = true}) {
    if (pretty) {
      return const JsonEncoder.withIndent('  ').convert(toJson());
    }
    return jsonEncode(toJson());
  }

  factory CThemeConfig.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    if (version is! int || version < 1) {
      throw const FormatException('Invalid theme config version.');
    }

    final lightMap = json['lightColors'] is Map<String, dynamic>
        ? json['lightColors'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final darkMap = json['darkColors'] is Map<String, dynamic>
        ? json['darkColors'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final radiiMap = json['radii'] is Map<String, dynamic>
        ? json['radii'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final materialMap = json['material'] is Map<String, dynamic>
        ? json['material'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return CThemeConfig(
      version: version,
      name: json['name'] is String ? json['name'] as String : 'custom',
      lightColors: AppColors.fromJson(lightMap, fallback: AppColors.light),
      darkColors: AppColors.fromJson(darkMap, fallback: AppColors.dark),
      radii: CRadii.fromJson(radiiMap, fallback: CRadii.standard),
      material: CMaterialConfig.fromJson(
        materialMap,
        fallback: CMaterialConfig.standard,
      ),
      fontFamily: json['fontFamily'] is String
          ? json['fontFamily'] as String
          : null,
    );
  }

  factory CThemeConfig.fromJsonString(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Theme config JSON must be an object.');
    }
    return CThemeConfig.fromJson(decoded);
  }
}
