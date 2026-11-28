import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Shimmering skeleton placeholder block.
class CSkeleton extends StatefulWidget {
  const CSkeleton({
    super.key,
    this.width = double.infinity,
    this.height = 12,
    this.borderRadius,
    this.circle = false,
    this.animated = true,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;
  final bool circle;
  final bool animated;

  @override
  State<CSkeleton> createState() => _CSkeletonState();
}

class _CSkeletonState extends State<CSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.animated) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant CSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animated && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animated && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final resolvedRadius = widget.circle
        ? radii.borderFull
        : (widget.borderRadius ?? radii.borderSm);

    final base = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: colors.surface3,
        borderRadius: resolvedRadius,
      ),
    );

    if (!widget.animated) return base;

    return ClipRRect(
      borderRadius: resolvedRadius,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Preserve the sheen RGB while fading to avoid dark interpolation bands.
            final transparentSheen = colors.sheen.withAlpha(0);
            final t = _controller.value;
            return Stack(
              fit: StackFit.expand,
              children: [
                child!,
                FractionallySizedBox(
                  widthFactor: 1.0,
                  child: Transform.translate(
                    offset: Offset(
                      (t * 2 - 1) *
                          (widget.width.isFinite ? widget.width : 240),
                      0,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            transparentSheen,
                            colors.sheen,
                            transparentSheen,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          child: ColoredBox(color: colors.surface3),
        ),
      ),
    );
  }
}
