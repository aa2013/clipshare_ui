import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Frosted glass container with automatic blur degradation.
class CGlassSurface extends StatelessWidget {
  const CGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.sigma,
    this.small = false,
    this.color,
    this.gradient,
    this.boxShadow,
    this.padding,
    this.useBlur,
    this.clipBehavior = Clip.antiAlias,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double? sigma;
  final bool small;
  final Color? color;
  final Gradient? gradient;
  final List<BoxShadow>? boxShadow;
  final EdgeInsetsGeometry? padding;
  final bool? useBlur;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final material = context.cMaterial;

    final blurEnabled = material.resolveBlur(useBlur);
    final resolvedRadius = borderRadius ?? radii.borderLg;
    final resolvedSigma =
        sigma ?? (small ? material.glassSigmaSm : material.glassSigma);
    final resolvedColor = gradient == null
        ? (color ?? colors.resolveGlassBg(blurEnabled))
        : null;

    Widget content = DecoratedBox(
      decoration: BoxDecoration(
        color: resolvedColor,
        gradient: gradient,
        borderRadius: resolvedRadius,
      ),
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );

    if (blurEnabled && resolvedSigma > 0) {
      // Backdrop saturate (web backdrop-filter saturate) has no dart:ui
      // ImageFilter counterpart in the current SDK; blur-only is the
      // supported degradation and reads near-identical over neutral content.
      //
      // CanvasKit bounds the backdrop snapshot to the filtered layer, so the
      // blur kernel samples transparent black just beyond the panel edge and
      // drags a dark fringe inward (small panels read ~30 gray levels darker
      // than the web). Grow the filtered area by ~3x sigma; the ClipRRect
      // below trims the overscan back to the panel bounds.
      final margin = (resolvedSigma * 3).clamp(24.0, 96.0);
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -margin,
            top: -margin,
            right: -margin,
            bottom: -margin,
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: resolvedSigma,
                sigmaY: resolvedSigma,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          content,
        ],
      );
    }

    final clipped = ClipRRect(
      borderRadius: resolvedRadius,
      clipBehavior: clipBehavior,
      child: content,
    );

    if (boxShadow == null || boxShadow!.isEmpty) {
      return clipped;
    }

    // Paint the shadow above the blur layer: the filter snapshots everything
    // already on the canvas, so a shadow painted below would be blurred into
    // the panel interior and darken it. A hole-punched clip keeps the shadow
    // in the ring outside the border box only — Flutter does not clip a
    // shadow's own rect, so an unclipped overlay would smear the blurred
    // shadow across the translucent glass interior. Positioned.fill pins the
    // host to the panel size (a childless DecoratedBox in a Stack collapses
    // to 0x0 and paints nothing).
    return Stack(
      clipBehavior: Clip.none,
      children: [
        clipped,
        Positioned.fill(
          child: IgnorePointer(
            child: ClipPath(
              clipper: _OutsidePanelClipper(resolvedRadius),
              child: DecoratedBox(
                decoration: BoxDecoration(boxShadow: boxShadow),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Clip region = everything around the panel's rounded rect (shadow ring).
class _OutsidePanelClipper extends CustomClipper<Path> {
  const _OutsidePanelClipper(this.radius);

  final BorderRadius radius;

  @override
  Path getClip(Size size) {
    final outer = Path()..addRect(Offset.zero & size);
    final inner = Path()..addRRect(radius.toRRect(Offset.zero & size));
    return Path.combine(PathOperation.difference, outer, inner);
  }

  @override
  bool shouldReclip(_OutsidePanelClipper oldClipper) =>
      oldClipper.radius != radius;
}
