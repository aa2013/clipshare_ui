import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'glass_surface.dart';

/// 卡片内边距预设。
/// Card padding presets.
enum CCardPadding { none, sm, md }

/// 卡片表面色调。
/// Card surface tone.
enum CCardTone { plain, glass }

/// 无边框表面卡片。
/// Borderless surface card.
class CCard extends StatefulWidget {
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

  @override
  State<CCard> createState() => _CCardState();
}

class _CCardState extends State<CCard> {
  bool _hovered = false;

  EdgeInsetsGeometry _resolvePadding(BuildContext context) {
    if (widget.customPadding != null) return widget.customPadding!;
    final sp = context.cSpacings;
    return switch (widget.padding) {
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
    final motion = context.cMotion;

    final resolvedRadius = widget.borderRadius ?? radii.borderMd;
    final resolvedPadding = _resolvePadding(context);
    final isInteractive = widget.onTap != null || widget.onLongPress != null;
    final enableRipple = widget.ripple ?? isInteractive;
    final blurEnabled = material.resolveBlur(widget.useBlur);

    Widget inner = AnimatedContainer(
      duration: motion.micro,
      curve: motion.ease,
      decoration: BoxDecoration(
        color: _hovered && isInteractive
            ? colors.stateHover
            : colors.stateHover.withValues(alpha: 0),
        borderRadius: resolvedRadius,
      ),
      child: Padding(padding: resolvedPadding, child: widget.child),
    );

    if (isInteractive || widget.onSecondaryTapDown != null) {
      final splashFactory = enableRipple
          ? InkRipple.splashFactory
          : NoSplash.splashFactory;
      Widget interactive = Material(
        type: MaterialType.transparency,
        child: MouseRegion(
          onEnter: isInteractive
              ? (_) { if (mounted) setState(() => _hovered = true); }
              : null,
          onExit: isInteractive
              ? (_) { if (mounted) setState(() => _hovered = false); }
              : null,
          child: InkWell(
            borderRadius: resolvedRadius,
            splashFactory: splashFactory,
            splashColor: enableRipple
                ? colors.ink.withValues(alpha: 0.12)
                : Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: inner,
          ),
        ),
      );
      if (widget.onSecondaryTapDown != null) {
        interactive = GestureDetector(
          behavior: HitTestBehavior.translucent,
          onSecondaryTapDown: widget.onSecondaryTapDown,
          child: interactive,
        );
      }
      inner = interactive;
    }

    if (widget.tone == CCardTone.glass) {
      return CGlassSurface(
        borderRadius: resolvedRadius,
        color: widget.color ?? colors.resolveCardGlassBg(blurEnabled),
        useBlur: widget.useBlur,
        child: inner,
      );
    }

    return ClipRRect(
      borderRadius: resolvedRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: widget.color ?? colors.surface,
          borderRadius: resolvedRadius,
        ),
        child: inner,
      ),
    );
  }
}
