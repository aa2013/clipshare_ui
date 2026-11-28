import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_glass_surface.dart';

/// Action item displayed in CSelectionMenu.
class CSelectionAction {
  const CSelectionAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool danger;
}

/// Floating glass selection menu matching ClipShare CSelectionMenu.
class CSelectionMenu extends StatelessWidget {
  const CSelectionMenu({super.key, required this.actions, required this.child});

  final List<CSelectionAction> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final shadows = context.cShadows;
    final sp = context.cSpacings;

    return SelectionArea(
      contextMenuBuilder: (context, selectableRegionState) {
        final anchors = selectableRegionState.contextMenuAnchors;
        return TextSelectionToolbar(
          anchorAbove: anchors.primaryAnchor,
          anchorBelow: anchors.secondaryAnchor ?? anchors.primaryAnchor,
          toolbarBuilder: (toolbarContext, childWidget) {
            return CGlassSurface(
              borderRadius: radii.borderMd,
              boxShadow: shadows.pop,
              padding: EdgeInsets.all(sp.sp1),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final action in actions)
                    Material(
                      color: Colors.transparent,
                      borderRadius: radii.borderSm,
                      child: InkWell(
                        borderRadius: radii.borderSm,
                        onTap: () {
                          selectableRegionState.hideToolbar();
                          action.onPressed();
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: sp.sp2,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (action.icon != null) ...[
                                Icon(
                                  action.icon,
                                  size: sp.iconSm,
                                  color: action.danger
                                      ? colors.danger
                                      : colors.ink,
                                ),
                                SizedBox(width: sp.sp1),
                              ],
                              Text(
                                action.label,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: action.danger
                                      ? colors.danger
                                      : colors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
          children: const [],
        );
      },
      child: child,
    );
  }
}
