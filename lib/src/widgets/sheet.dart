import 'package:material_ui/material_ui.dart';

import '../theme/surface_scope.dart';
import '../theme/theme_context.dart';
import 'overlay.dart';

/// 移动端底部面板，带顶部握把。
/// Mobile bottom sheet with a top grip handle.
class CSheet extends StatelessWidget {
  const CSheet({
    super.key,
    required this.open,
    required this.child,
    this.onClose,
    this.maxHeightRatio = 0.8,
    this.useBlur,
    this.useGradient,
  });

  final bool open;
  final Widget child;
  final VoidCallback? onClose;
  final double maxHeightRatio;
  final bool? useBlur;
  final bool? useGradient;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final motion = context.cMotion;
    final material = context.cMaterial;
    final gradientEnabled = material.resolveGradient(useGradient);

    return COverlay(
      open: open,
      variant: COverlayVariant.sheet,
      onClose: onClose,
      useBlur: useBlur,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxH = constraints.maxHeight * maxHeightRatio;
          return Padding(
            padding: EdgeInsets.only(
              left: sp.sp2,
              right: sp.sp2,
              bottom: sp.sp2,
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedSlide(
                offset: open ? Offset.zero : const Offset(0, 1.1),
                duration: motion.overlay,
                curve: motion.ease,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxH),
                  // 底部弹层与弹窗同为渐变底，中性 hover 需用同族着色。
                  // The sheet shares the dialog's gradient surface.
                  child: CSurfaceScope(
                    neutralHoverColor: colors.brandHoverBg,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: colors.resolveOverlayGradient(
                          useGradient: gradientEnabled,
                        ),
                        borderRadius: radii.borderOverlay,
                        boxShadow: shadows.overlay,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: sp.sp2),
                          Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: colors.line2,
                              borderRadius: radii.borderFull,
                            ),
                          ),
                          Flexible(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.all(sp.sp4),
                              child: child,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
