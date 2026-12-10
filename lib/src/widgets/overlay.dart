import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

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
  });

  final bool open;
  final Widget child;
  final VoidCallback? onClose;
  final COverlayVariant variant;
  final bool? useBlur;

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

    return IgnorePointer(
      ignoring: !open,
      child: AnimatedOpacity(
        opacity: open ? 1.0 : 0.0,
        duration: motion.overlay,
        curve: motion.ease,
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
}
