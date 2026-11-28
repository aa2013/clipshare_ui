import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Lightweight glass tooltip matching ClipShare CTooltip.
class CTooltip extends StatelessWidget {
  const CTooltip({
    super.key,
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 120),
    this.disabled = false,
  });

  final String message;
  final Widget child;
  final Duration waitDuration;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    if (disabled || message.isEmpty) return child;
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;

    return Tooltip(
      message: message,
      waitDuration: waitDuration,
      padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: 6),
      decoration: BoxDecoration(
        color: colors.glassBg,
        borderRadius: radii.borderSm,
        boxShadow: shadows.pop,
      ),
      textStyle: TextStyle(fontSize: 12, color: colors.ink, height: 1.35),
      child: child,
    );
  }
}
