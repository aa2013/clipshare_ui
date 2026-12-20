import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'frame_drain.dart';

/// 浮层遮罩档位。
/// Overlay scrim variant.
enum COverlayVariant { dialog, drawer, sheet }

/// 浮层遮罩与面板宿主。
/// Overlay scrim and panel host.
class COverlay extends StatelessWidget {
  const COverlay({
    super.key,
    required this.open,
    required this.child,
    this.onClose,
    this.variant = COverlayVariant.dialog,
    this.useBlur,
    this.progress,
  });

  final bool open;
  final Widget child;
  final VoidCallback? onClose;
  final COverlayVariant variant;
  final bool? useBlur;

  /// 外部面板动画进度；为空时沿用浮层默认透明度动画。
  /// External sheet progress; null keeps the default overlay animation.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final motion = context.cMotion;
    final material = context.cMaterial;

    final blurEnabled = material.resolveBlur(useBlur);
    final sigma = variant == COverlayVariant.dialog
        ? material.dialogSigma
        : material.scrimSigma;
    final scrimColor = colors.resolveScrim(blurEnabled);

    if (progress == null) {
      return IgnorePointer(
        ignoring: !open,
        child: AnimatedOpacity(
          opacity: open ? 1.0 : 0.0,
          duration: motion.overlay,
          curve: motion.ease,
          // 透明度动画结束后排水，让透明度图层占用的整页离屏纹理到期。
          // Drains once the opacity animation ends so the window-sized offscreen texture of the opacity layer expires.
          onEnd: drainFrames,
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
                child: blurEnabled && sigma > 0
                    ? BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                        child: ColoredBox(color: scrimColor),
                      )
                    : ColoredBox(color: scrimColor),
              ),
              child,
            ],
          ),
        ),
      );
    }

    final value = progress!.clamp(0.0, 1.0);
    final frameScrim = ColoredBox(
      color: scrimColor.withValues(alpha: scrimColor.a * value),
    );
    final scrim = blurEnabled && sigma > 0 && value > 0
        ? BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: sigma * value,
              sigmaY: sigma * value,
            ),
            child: frameScrim,
          )
        : frameScrim;

    // 面板位移、遮罩透明度与模糊强度由同一进度绘制。
    // Sheet translation, scrim alpha and blur strength share one progress.
    return IgnorePointer(
      ignoring: !open,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: scrim,
          ),
          child,
        ],
      ),
    );
  }
}
