import 'dart:ui';

import 'package:flutter/material.dart';

/// Border radius tokens aligned with ClipShare design system.
class CRadii extends ThemeExtension<CRadii> {
  const CRadii({
    required this.sm,
    required this.md,
    required this.lg,
    required this.overlay,
    required this.xl,
    required this.full,
  });

  final double sm;
  final double md;
  final double lg;
  final double overlay;
  final double xl;
  final double full;

  static const CRadii standard = CRadii(
    sm: 6,
    md: 8,
    lg: 12,
    overlay: 12,
    xl: 16,
    full: 999,
  );

  BorderRadius get borderSm => BorderRadius.circular(sm);
  BorderRadius get borderMd => BorderRadius.circular(md);
  BorderRadius get borderLg => BorderRadius.circular(lg);
  BorderRadius get borderOverlay => BorderRadius.circular(overlay);
  BorderRadius get borderXl => BorderRadius.circular(xl);
  BorderRadius get borderFull => BorderRadius.circular(full);

  @override
  CRadii copyWith({
    double? sm,
    double? md,
    double? lg,
    double? overlay,
    double? xl,
    double? full,
  }) {
    return CRadii(
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      overlay: overlay ?? this.overlay,
      xl: xl ?? this.xl,
      full: full ?? this.full,
    );
  }

  @override
  CRadii lerp(ThemeExtension<CRadii>? other, double t) {
    if (other is! CRadii) return this;
    return CRadii(
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      overlay: lerpDouble(overlay, other.overlay, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      full: lerpDouble(full, other.full, t)!,
    );
  }

  Map<String, dynamic> toJson() => {
    'sm': sm,
    'md': md,
    'lg': lg,
    'overlay': overlay,
    'xl': xl,
    'full': full,
  };

  factory CRadii.fromJson(
    Map<String, dynamic> json, {
    CRadii fallback = CRadii.standard,
  }) {
    double read(String key, double def) {
      final raw = json[key];
      if (raw is num) return raw.toDouble();
      return def;
    }

    return CRadii(
      sm: read('sm', fallback.sm),
      md: read('md', fallback.md),
      lg: read('lg', fallback.lg),
      overlay: read('overlay', fallback.overlay),
      xl: read('xl', fallback.xl),
      full: read('full', fallback.full),
    );
  }
}
