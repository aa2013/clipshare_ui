import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_glass_surface.dart';

/// Card padding presets aligned with ClipShare CCard.
enum CCardPadding { none, sm, md }

/// Card surface tone.
enum CCardTone { plain, glass }

/// Borderless surface card with optional glass material and ripple feedback.
class CCard extends StatelessWidget {
  const CCard({
    super.key,
    required this.child,
    this.padding = CCardPadding.md,
    this.customPadding,
    this.tone = CCardTone.plain,
    this.borderRadius,
    this.color,
    this.useBlur,
    this.ripple,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTapDown,
  });

  final Widget child;
  final CCardPadding padding;
  final EdgeInsetsGeometry? customPadding;
  final CCardTone tone;
  final BorderRadius? borderRadius;
  final Color? color;
  final bool? useBlur;
  final bool? ripple;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final GestureTapDownCallback? onSecondaryTapDown;

  EdgeInsetsGeometry _resolvePadding(BuildContext context) {
    if (customPadding != null) return customPadding!;
    final sp = context.cSpacings;
    return switch (padding) {
      CCardPadding.none => EdgeInsets.zero,
      CCardPadding.sm => EdgeInsets.all(sp.sp2),
      CCardPadding.md => EdgeInsets.all(sp.sp3),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final material = context.cMaterial;

    final resolvedRadius = borderRadius ?? radii.borderMd;
    final resolvedPadding = _resolvePadding(context);
    final isInteractive = onTap != null || onLongPress != null;
    final enableRipple = ripple ?? isInteractive;
    final blurEnabled = material.resolveBlur(useBlur);

    Widget inner = Padding(padding: resolvedPadding, child: child);

    if (isInteractive || onSecondaryTapDown != null) {
      final splashFactory = enableRipple
          ? InkRipple.splashFactory
          : NoSplash.splashFactory;
      Widget interactive = Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: resolvedRadius,
          splashFactory: splashFactory,
          splashColor: enableRipple
              ? colors.ink.withValues(alpha: 0.12)
              : Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: isInteractive ? colors.stateHover : Colors.transparent,
          onTap: onTap,
          onLongPress: onLongPress,
          child: inner,
        ),
      );
      if (onSecondaryTapDown != null) {
        interactive = GestureDetector(
          behavior: HitTestBehavior.translucent,
          onSecondaryTapDown: onSecondaryTapDown,
          child: interactive,
        );
      }
      inner = interactive;
    }

    if (tone == CCardTone.glass) {
      return CGlassSurface(
        borderRadius: resolvedRadius,
        color: color ?? colors.resolveCardGlassBg(blurEnabled),
        useBlur: useBlur,
        child: inner,
      );
    }

    return ClipRRect(
      borderRadius: resolvedRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color ?? colors.surface,
          borderRadius: resolvedRadius,
        ),
        child: inner,
      ),
    );
  }
}
