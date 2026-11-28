import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale aligned with ClipShare fs-100..fs-700 tokens.
class CTextTheme {
  const CTextTheme._();

  static const double fs100 = 12;
  static const double fs200 = 13;
  static const double fs300 = 14;
  static const double fs400 = 16;
  static const double fs500 = 20;
  static const double fs600 = 26;
  static const double fs700 = 34;

  static const double lhTight = 1.25;
  static const double lhSnug = 1.4;
  static const double lhNormal = 1.55;

  static TextTheme build(AppColors colors, {String? fontFamily}) {
    TextStyle style(
      double size,
      double height,
      FontWeight weight,
      Color color,
    ) {
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        height: height,
        fontWeight: weight,
        color: color,
      );
    }

    return TextTheme(
      displayLarge: style(fs700, lhTight, FontWeight.w700, colors.ink),
      displayMedium: style(fs600, lhTight, FontWeight.w700, colors.ink),
      headlineMedium: style(fs500, lhSnug, FontWeight.w600, colors.ink),
      titleMedium: style(fs400, lhSnug, FontWeight.w600, colors.ink),
      titleSmall: style(fs300, lhSnug, FontWeight.w500, colors.ink),
      bodyLarge: style(fs300, lhNormal, FontWeight.w400, colors.ink),
      bodyMedium: style(fs200, lhNormal, FontWeight.w400, colors.ink2),
      bodySmall: style(fs100, lhNormal, FontWeight.w400, colors.muted),
      labelLarge: style(fs300, lhSnug, FontWeight.w500, colors.ink),
      labelMedium: style(fs200, lhSnug, FontWeight.w500, colors.ink2),
      labelSmall: style(fs100, lhSnug, FontWeight.w500, colors.muted),
    );
  }
}
