import 'package:flutter/material.dart';

/// Elevation shadow tokens for floating layers only.
class CShadows extends ThemeExtension<CShadows> {
  const CShadows({
    required this.pop,
    required this.overlay,
    required this.window,
  });

  final List<BoxShadow> pop;
  final List<BoxShadow> overlay;
  final List<BoxShadow> window;

  static const CShadows light = CShadows(
    pop: [
      BoxShadow(color: Color(0x1F101824), offset: Offset(0, 4), blurRadius: 12),
      BoxShadow(
        color: Color(0x1A101824),
        offset: Offset(0, 12),
        blurRadius: 32,
      ),
    ],
    overlay: [
      BoxShadow(color: Color(0x24101824), offset: Offset(0, 8), blurRadius: 20),
      BoxShadow(
        color: Color(0x2E101824),
        offset: Offset(0, 24),
        blurRadius: 56,
      ),
    ],
    window: [
      BoxShadow(
        color: Color(0x290D2040),
        offset: Offset(0, 16),
        blurRadius: 48,
      ),
      BoxShadow(color: Color(0x140D2040), offset: Offset(0, 2), blurRadius: 8),
    ],
  );

  static const CShadows dark = CShadows(
    pop: [
      BoxShadow(color: Color(0x73000000), offset: Offset(0, 4), blurRadius: 12),
      BoxShadow(
        color: Color(0x66000000),
        offset: Offset(0, 12),
        blurRadius: 32,
      ),
    ],
    overlay: [
      BoxShadow(color: Color(0x80000000), offset: Offset(0, 8), blurRadius: 20),
      BoxShadow(
        color: Color(0x8C000000),
        offset: Offset(0, 24),
        blurRadius: 56,
      ),
    ],
    window: [
      BoxShadow(
        color: Color(0x8C000000),
        offset: Offset(0, 16),
        blurRadius: 48,
      ),
      BoxShadow(color: Color(0x59000000), offset: Offset(0, 2), blurRadius: 8),
    ],
  );

  @override
  CShadows copyWith({
    List<BoxShadow>? pop,
    List<BoxShadow>? overlay,
    List<BoxShadow>? window,
  }) {
    return CShadows(
      pop: pop ?? this.pop,
      overlay: overlay ?? this.overlay,
      window: window ?? this.window,
    );
  }

  @override
  CShadows lerp(ThemeExtension<CShadows>? other, double t) {
    if (other is! CShadows) return this;
    return CShadows(
      pop: BoxShadow.lerpList(pop, other.pop, t) ?? pop,
      overlay: BoxShadow.lerpList(overlay, other.overlay, t) ?? overlay,
      window: BoxShadow.lerpList(window, other.window, t) ?? window,
    );
  }
}
