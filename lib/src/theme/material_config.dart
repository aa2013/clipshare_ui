import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// 材质效果开关与模糊 sigma token。
/// Material effect toggles and blur sigma tokens.
class CMaterialConfig extends ThemeExtension<CMaterialConfig> {
  const CMaterialConfig({
    this.useBlur = true,
    this.useGradient = true,
    this.menuIconHoverAnimation = false,
    this.glassSigma = 10,
    this.glassSigmaSm = 5,
    this.scrimSigma = 5,
    this.dialogSigma = 2.5,
    this.glassSaturation = 1.5,
  });

  final bool useBlur;
  final bool useGradient;

  /// 上下文菜单条目悬浮时图标是否播放弹性缩放动画，默认关闭。
  /// Whether context menu entry icons play a bounce-scale animation on hover;
  /// disabled by default.
  final bool menuIconHoverAnimation;

  final double glassSigma;
  final double glassSigmaSm;
  final double scrimSigma;
  final double dialogSigma;
  final double glassSaturation;

  static const CMaterialConfig standard = CMaterialConfig();

  static const CMaterialConfig degraded = CMaterialConfig(
    useBlur: false,
    useGradient: false,
  );

  bool resolveBlur(bool? override) => override ?? useBlur;

  bool resolveGradient(bool? override) => override ?? useGradient;

  @override
  CMaterialConfig copyWith({
    bool? useBlur,
    bool? useGradient,
    bool? menuIconHoverAnimation,
    double? glassSigma,
    double? glassSigmaSm,
    double? scrimSigma,
    double? dialogSigma,
    double? glassSaturation,
  }) {
    return CMaterialConfig(
      useBlur: useBlur ?? this.useBlur,
      useGradient: useGradient ?? this.useGradient,
      menuIconHoverAnimation:
          menuIconHoverAnimation ?? this.menuIconHoverAnimation,
      glassSigma: glassSigma ?? this.glassSigma,
      glassSigmaSm: glassSigmaSm ?? this.glassSigmaSm,
      scrimSigma: scrimSigma ?? this.scrimSigma,
      dialogSigma: dialogSigma ?? this.dialogSigma,
      glassSaturation: glassSaturation ?? this.glassSaturation,
    );
  }

  @override
  CMaterialConfig lerp(ThemeExtension<CMaterialConfig>? other, double t) {
    if (other is! CMaterialConfig) return this;
    return CMaterialConfig(
      useBlur: t < 0.5 ? useBlur : other.useBlur,
      useGradient: t < 0.5 ? useGradient : other.useGradient,
      menuIconHoverAnimation: t < 0.5
          ? menuIconHoverAnimation
          : other.menuIconHoverAnimation,
      glassSigma: lerpDouble(glassSigma, other.glassSigma, t)!,
      glassSigmaSm: lerpDouble(glassSigmaSm, other.glassSigmaSm, t)!,
      scrimSigma: lerpDouble(scrimSigma, other.scrimSigma, t)!,
      dialogSigma: lerpDouble(dialogSigma, other.dialogSigma, t)!,
      glassSaturation: lerpDouble(glassSaturation, other.glassSaturation, t)!,
    );
  }

  Map<String, dynamic> toJson() => {
    'useBlur': useBlur,
    'useGradient': useGradient,
    'menuIconHoverAnimation': menuIconHoverAnimation,
    'glassSigma': glassSigma,
    'glassSigmaSm': glassSigmaSm,
    'scrimSigma': scrimSigma,
    'dialogSigma': dialogSigma,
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
      menuIconHoverAnimation: json['menuIconHoverAnimation'] is bool
          ? json['menuIconHoverAnimation'] as bool
          : fallback.menuIconHoverAnimation,
      glassSigma: readDouble('glassSigma', fallback.glassSigma),
      glassSigmaSm: readDouble('glassSigmaSm', fallback.glassSigmaSm),
      scrimSigma: readDouble('scrimSigma', fallback.scrimSigma),
      dialogSigma: readDouble('dialogSigma', fallback.dialogSigma),
      glassSaturation: readDouble('glassSaturation', fallback.glassSaturation),
    );
  }
}
