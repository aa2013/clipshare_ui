import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// 居中扩散圈按压反馈（web `data-ripple="center"`，2026-11-28 定案）：
/// 圆心 = 格心、直径 = 短边 × 1.5、ink 12%，长出后在 55% 处开始淡出。
/// 刻意不用 InkWell 默认水波纹——它从按点扩散且铺满整格；
/// 溢出单格的部分不做单格圆裁剪，交给网格面（GridView 视口自带裁剪），
/// 与 web「圈收在网格面内」一致。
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

  /// 视觉内容（格圆与文字），也是扩散圈直径的短边基准
  final Widget child;

  final VoidCallback? onTap;

  /// 扩散圈颜色；调用方传 ink 12%，与 hover 色解耦
  final Color splashColor;

  /// 悬停底色；不传或透明即该格无悬停底（实底端点格、选中/当前格）
  final Color? hoverColor;

  /// 悬停底色的裁剪形状（格子圆 / 圆角矩形）
  final ShapeBorder? customBorder;
  final BorderRadius? borderRadius;

  @override
  State<CCenterSplash> createState() => _CCenterSplashState();
}

class _CCenterSplashState extends State<CCenterSplash>
    with SingleTickerProviderStateMixin {
  /// web cs-ripple-soft：透明度保持到 55%，随后沿 --ease 淡出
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
        // 扩散圈盖在内容上（web 是按钮里最后插入的 span），不拦截指针
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                if (t == 0) return const SizedBox.shrink();
                // 缩放全程走 --ease；透明度先保持后淡出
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
    // 直径 = 短边 × 1.5：溢出格圆外再淡出
    final d = math.min(size.width, size.height) * 1.5 * scale;
    canvas.drawCircle(size.center(Offset.zero), d / 2, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CenterSplashPainter old) =>
      old.color != color || old.scale != scale;
}
