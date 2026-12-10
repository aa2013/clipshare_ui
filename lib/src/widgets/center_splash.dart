import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

/// 居中扩散圈按压反馈。
/// Center-expanding splash press feedback.
class CCenterSplash extends StatefulWidget {
  const CCenterSplash({
    super.key,
    required this.child,
    required this.onTap,
    required this.splashColor,
    this.hoverColor,
    this.customBorder,
    this.borderRadius,
  });

  final Widget child;

  final VoidCallback? onTap;

  final Color splashColor;

  final Color? hoverColor;

  final ShapeBorder? customBorder;
  final BorderRadius? borderRadius;

  @override
  State<CCenterSplash> createState() => _CCenterSplashState();
}

class _CCenterSplashState extends State<CCenterSplash>
    with SingleTickerProviderStateMixin {
  static const _holdAt = 0.55;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: context.cMotion.ripple,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.cMotion;
    return Stack(
      fit: StackFit.passthrough,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: widget.customBorder,
            borderRadius: widget.borderRadius,
            splashFactory: NoSplash.splashFactory,
            hoverColor: widget.hoverColor ?? Colors.transparent,
            onTap: widget.onTap,
            onTapDown: (_) => _controller.forward(from: 0),
            child: widget.child,
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                if (t == 0) return const SizedBox.shrink();
                final fade = t <= _holdAt
                    ? 1.0
                    : 1.0 -
                          motion.ease.transform((t - _holdAt) / (1 - _holdAt));
                final base = widget.splashColor;
                return CustomPaint(
                  painter: _CenterSplashPainter(
                    color: base.withValues(alpha: base.a * fade),
                    scale: motion.ease.transform(t),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _CenterSplashPainter extends CustomPainter {
  const _CenterSplashPainter({required this.color, required this.scale});

  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final d = math.min(size.width, size.height) * 1.5 * scale;
    canvas.drawCircle(size.center(Offset.zero), d / 2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CenterSplashPainter old) =>
      old.color != color || old.scale != scale;
}
