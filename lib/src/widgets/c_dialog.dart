import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_glass_surface.dart';
import 'c_overlay.dart';

/// Centered glass/gradient dialog aligned with ClipShare CDialog.
class CDialog extends StatelessWidget {
  const CDialog({
    super.key,
    required this.open,
    required this.title,
    this.message,
    this.body,
    required this.actions,
    this.onClose,
    this.width = 400,
    this.maxHeight,
    this.useBlur,
    this.useGradient,
  });

  final bool open;
  final String title;
  final String? message;
  final Widget? body;
  final List<Widget> actions;
  final VoidCallback? onClose;
  final double width;
  final double? maxHeight;
  final bool? useBlur;
  final bool? useGradient;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final material = context.cMaterial;

    final blurEnabled = material.resolveBlur(useBlur);
    final gradientEnabled = material.resolveGradient(useGradient);

    return COverlay(
      open: open,
      variant: COverlayVariant.dialog,
      onClose: onClose,
      useBlur: useBlur,
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(sp.sp4),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: width,
              maxHeight: maxHeight ?? double.infinity,
            ),
            child: CGlassSurface(
              small: true,
              useBlur: blurEnabled,
              borderRadius: radii.borderOverlay,
              gradient: colors.resolveDialogGradient(
                useBlur: blurEnabled,
                useGradient: gradientEnabled,
              ),
              boxShadow: shadows.overlay,
              padding: EdgeInsets.all(sp.sp5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                  if (message != null && message!.isNotEmpty) ...[
                    SizedBox(height: sp.sp2),
                    Text(
                      message!,
                      style: TextStyle(fontSize: 13, color: colors.muted),
                    ),
                  ],
                  if (body != null) ...[
                    SizedBox(height: sp.sp3),
                    Flexible(child: body!),
                  ],
                  SizedBox(height: sp.sp4),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: sp.sp2,
                    runSpacing: sp.sp2,
                    children: actions,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
