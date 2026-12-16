import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// 控件尺寸：移动平台使用触控规格，桌面平台使用紧凑规格。
/// Control sizes: touch targets on mobile platforms and compact sizes on desktop.
class CControlSizes {
  const CControlSizes._(this.touch);

  /// 是否使用触控规格；与窗口宽度无关。
  /// Whether touch sizing is enabled, independently of window width.
  final bool touch;

  /// 按运行平台解析控件规格，支持 Flutter 的平台测试覆盖。
  /// Resolves control sizing from the runtime platform, including test overrides.
  static CControlSizes get current => switch (defaultTargetPlatform) {
    TargetPlatform.android || TargetPlatform.iOS => const CControlSizes._(true),
    _ => const CControlSizes._(false),
  };

  double get iconButtonXs => touch ? 32 : 24;
  double get iconButtonSm => touch ? 44 : 28;
  double get iconButtonMd => touch ? 48 : 32;
  double get iconXs => touch ? 16 : 14;
  double get iconSm => touch ? 22 : 16;
  double get iconMd => touch ? 24 : 20;
  double get appBarHeight => touch ? 52 : 44;
  double get appBarTitle => touch ? 16 : 14;
  double get pickerHeight => touch ? 44 : 32;
  double get pickerFont => touch ? 14 : 13;
  double get calendarWidth => touch ? 340 : 296;
  double get calendarMaxHeight => touch ? 440 : 372;
  double get calendarRow => touch ? 44 : 37;
  double get calendarDay => touch ? 44 : 36;
  double get calendarFont => touch ? 14 : 12;
  double get calendarWeekdayFont => touch ? 12 : 11;
  double get calendarHeaderFont => touch ? 15 : 13;
  double get calendarBandHeight => touch ? 42 : 35;
  double get timeRow => touch ? 44 : 32;
  double get timePickerWidth => touch ? 280 : 220;
  double get actionMinHeight => touch ? 44 : 0;
}

/// 间距与图标尺寸 token。
/// Spacing and icon size tokens.
class CSpacings extends ThemeExtension<CSpacings> {
  const CSpacings({
    required this.sp1,
    required this.sp2,
    required this.sp3,
    required this.sp4,
    required this.sp5,
    required this.sp6,
    required this.sp8,
    required this.sp10,
    required this.sp12,
    required this.iconSm,
    required this.iconMd,
    required this.iconLg,
  });

  final double sp1;
  final double sp2;
  final double sp3;
  final double sp4;
  final double sp5;
  final double sp6;
  final double sp8;
  final double sp10;
  final double sp12;
  final double iconSm;
  final double iconMd;
  final double iconLg;

  static const CSpacings standard = CSpacings(
    sp1: 4,
    sp2: 8,
    sp3: 12,
    sp4: 16,
    sp5: 20,
    sp6: 24,
    sp8: 32,
    sp10: 40,
    sp12: 48,
    iconSm: 16,
    iconMd: 20,
    iconLg: 24,
  );

  @override
  CSpacings copyWith({
    double? sp1,
    double? sp2,
    double? sp3,
    double? sp4,
    double? sp5,
    double? sp6,
    double? sp8,
    double? sp10,
    double? sp12,
    double? iconSm,
    double? iconMd,
    double? iconLg,
  }) {
    return CSpacings(
      sp1: sp1 ?? this.sp1,
      sp2: sp2 ?? this.sp2,
      sp3: sp3 ?? this.sp3,
      sp4: sp4 ?? this.sp4,
      sp5: sp5 ?? this.sp5,
      sp6: sp6 ?? this.sp6,
      sp8: sp8 ?? this.sp8,
      sp10: sp10 ?? this.sp10,
      sp12: sp12 ?? this.sp12,
      iconSm: iconSm ?? this.iconSm,
      iconMd: iconMd ?? this.iconMd,
      iconLg: iconLg ?? this.iconLg,
    );
  }

  @override
  CSpacings lerp(ThemeExtension<CSpacings>? other, double t) {
    if (other is! CSpacings) return this;
    return CSpacings(
      sp1: lerpDouble(sp1, other.sp1, t)!,
      sp2: lerpDouble(sp2, other.sp2, t)!,
      sp3: lerpDouble(sp3, other.sp3, t)!,
      sp4: lerpDouble(sp4, other.sp4, t)!,
      sp5: lerpDouble(sp5, other.sp5, t)!,
      sp6: lerpDouble(sp6, other.sp6, t)!,
      sp8: lerpDouble(sp8, other.sp8, t)!,
      sp10: lerpDouble(sp10, other.sp10, t)!,
      sp12: lerpDouble(sp12, other.sp12, t)!,
      iconSm: lerpDouble(iconSm, other.iconSm, t)!,
      iconMd: lerpDouble(iconMd, other.iconMd, t)!,
      iconLg: lerpDouble(iconLg, other.iconLg, t)!,
    );
  }
}
