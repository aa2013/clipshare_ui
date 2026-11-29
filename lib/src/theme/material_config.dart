import 'dart:ui';

import 'package:flutter/material.dart';

/// Material effect toggles and blur sigma tokens.
class CMaterialConfig extends ThemeExtension<CMaterialConfig> {
  const CMaterialConfig({
    this.useBlur = true,
    this.useGradient = true,
    this.glassSigma = 10,
    this.glassSigmaSm = 5,
    this.scrimSigma = 5,
    this.dialogSigma = 2.5,
    this.meshSigma = 36,
    this.glassSaturation = 1.5,
  });

  final bool useBlur;
  final bool useGradient;

  // CSS blur(px) maps to roughly half sigma in Flutter ImageFilter.blur.
  final double glassSigma;
  final double glassSigmaSm;
  final double scrimSigma;
  final double dialogSigma;
  final double meshSigma;
  final double glassSaturation;

  static const CMaterialConfig standard = CMaterialConfig();

  static const CMaterialConfig degraded = CMaterialConfig(
    useBlur: false,
    useGradient: false,
  );

  /// Widget-level override takes precedence over theme context.
  bool resolveBlur(bool? override) => override ?? useBlur;

  /// Widget-level override takes precedence over theme context.
  bool resolveGradient(bool? override) => override ?? useGradient;

  @override
  CMaterialConfig copyWith({
    bool? useBlur,
    bool? useGradient,
    double? glassSigma,
    double? glassSigmaSm,
    double? scrimSigma,
    double? dialogSigma,
    double? meshSigma,
    double? glassSaturation,
  }) {
    return CMaterialConfig(
      useBlur: useBlur ?? this.useBlur,
      useGradient: useGradient ?? this.useGradient,
      glassSigma: glassSigma ?? this.glassSigma,
      glassSigmaSm: glassSigmaSm ?? this.glassSigmaSm,
      scrimSigma: scrimSigma ?? this.scrimSigma,
      dialogSigma: dialogSigma ?? this.dialogSigma,
      meshSigma: meshSigma ?? this.meshSigma,
      glassSaturation: glassSaturation ?? this.glassSaturation,
    );
  }

  @override
  CMaterialConfig lerp(ThemeExtension<CMaterialConfig>? other, double t) {
    if (other is! CMaterialConfig) return this;
    return CMaterialConfig(
      useBlur: t < 0.5 ? useBlur : other.useBlur,
      useGradient: t < 0.5 ? useGradient : other.useGradient,
      glassSigma: lerpDouble(glassSigma, other.glassSigma, t)!,
      glassSigmaSm: lerpDouble(glassSigmaSm, other.glassSigmaSm, t)!,
      scrimSigma: lerpDouble(scrimSigma, other.scrimSigma, t)!,
      dialogSigma: lerpDouble(dialogSigma, other.dialogSigma, t)!,
      meshSigma: lerpDouble(meshSigma, other.meshSigma, t)!,
      glassSaturation: lerpDouble(glassSaturation, other.glassSaturation, t)!,
    );
  }

  Map<String, dynamic> toJson() => {
    'useBlur': useBlur,
    'useGradient': useGradient,
    'glassSigma': glassSigma,
    'glassSigmaSm': glassSigmaSm,
    'scrimSigma': scrimSigma,
    'dialogSigma': dialogSigma,
    'meshSigma': meshSigma,
    'glassSaturation': glassSaturation,
  };

  factory CMaterialConfig.fromJson(
    Map<String, dynamic> json, {
    CMaterialConfig fallback = CMaterialConfig.standard,
  }) {
    double readDouble(String key, double def) {
      final raw = json[key];
      if (raw is num) return raw.toDouble();
      return def;
    }

    return CMaterialConfig(
      useBlur: json['useBlur'] is bool
          ? json['useBlur'] as bool
          : fallback.useBlur,
      useGradient: json['useGradient'] is bool
          ? json['useGradient'] as bool
          : fallback.useGradient,
      glassSigma: readDouble('glassSigma', fallback.glassSigma),
      glassSigmaSm: readDouble('glassSigmaSm', fallback.glassSigmaSm),
      scrimSigma: readDouble('scrimSigma', fallback.scrimSigma),
      dialogSigma: readDouble('dialogSigma', fallback.dialogSigma),
      meshSigma: readDouble('meshSigma', fallback.meshSigma),
      glassSaturation: readDouble('glassSaturation', fallback.glassSaturation),
    );
  }
}
