import 'package:material_ui/material_ui.dart';

/// 动画时长与曲线 token。
/// Animation duration and curve tokens.
class CMotion extends ThemeExtension<CMotion> {
  const CMotion({
    required this.micro,
    required this.microLg,
    required this.trans,
    required this.transLg,
    required this.overlay,
    required this.page,
    required this.indicator,
    required this.ripple,
    required this.ease,
    required this.easeInOut,
    required this.easePop,
  });

  final Duration micro;
  final Duration microLg;
  final Duration trans;
  final Duration transLg;
  final Duration overlay;
  final Duration page;
  final Duration indicator;
  final Duration ripple;

  final Curve ease;
  final Curve easeInOut;
  final Curve easePop;

  static const CMotion standard = CMotion(
    micro: Duration(milliseconds: 150),
    microLg: Duration(milliseconds: 200),
    trans: Duration(milliseconds: 250),
    transLg: Duration(milliseconds: 300),
    overlay: Duration(milliseconds: 300),
    page: Duration(milliseconds: 350),
    indicator: Duration(milliseconds: 350),
    ripple: Duration(milliseconds: 500),
    ease: Cubic(0.2, 0.8, 0.2, 1.0),
    easeInOut: Cubic(0.4, 0.0, 0.2, 1.0),
    easePop: Cubic(0.34, 1.56, 0.64, 1.0),
  );

  @override
  CMotion copyWith({
    Duration? micro,
    Duration? microLg,
    Duration? trans,
    Duration? transLg,
    Duration? overlay,
    Duration? page,
    Duration? indicator,
    Duration? ripple,
    Curve? ease,
    Curve? easeInOut,
    Curve? easePop,
  }) {
    return CMotion(
      micro: micro ?? this.micro,
      microLg: microLg ?? this.microLg,
      trans: trans ?? this.trans,
      transLg: transLg ?? this.transLg,
      overlay: overlay ?? this.overlay,
      page: page ?? this.page,
      indicator: indicator ?? this.indicator,
      ripple: ripple ?? this.ripple,
      ease: ease ?? this.ease,
      easeInOut: easeInOut ?? this.easeInOut,
      easePop: easePop ?? this.easePop,
    );
  }

  @override
  CMotion lerp(ThemeExtension<CMotion>? other, double t) {
    if (other is! CMotion) return this;
    return t < 0.5 ? this : other;
  }
}
