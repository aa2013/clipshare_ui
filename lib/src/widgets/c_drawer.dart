import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_overlay.dart';

/// Right-edge sliding drawer with solid micro-gradient panel (no panel blur).
class CDrawer extends StatelessWidget {
  const CDrawer({
    super.key,
    required this.open,
    required this.title,
    required this.child,
    this.footer,
    this.onClose,
    this.wide = false,
    this.useBlur,
    this.useGradient,
  });

  final bool open;
  final String title;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onClose;
  final bool wide;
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
      variant: COverlayVariant.drawer,
      onClose: onClose,
      useBlur: useBlur,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final panelWidth = wide
              ? (constraints.maxWidth * 0.8).clamp(320.0, 760.0)
              : 400.0.clamp(0.0, constraints.maxWidth - sp.sp4);

          return Stack(
            children: [
              AnimatedPositioned(
                duration: motion.overlay,
                curve: motion.ease,
                top: sp.sp2,
                bottom: sp.sp2,
                right: open ? sp.sp2 : -(panelWidth + sp.sp4),
                width: panelWidth,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: colors.resolveOverlayGradient(
                      useGradient: gradientEnabled,
                    ),
                    borderRadius: radii.borderOverlay,
                    boxShadow: shadows.overlay,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          sp.sp5,
                          sp.sp4,
                          sp.sp5,
                          sp.sp3,
                        ),
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colors.ink,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: sp.sp5),
                          child: child,
                        ),
                      ),
                      if (footer != null)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            sp.sp5,
                            sp.sp3,
                            sp.sp5,
                            sp.sp4,
                          ),
                          child: footer!,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
