import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SelectedContent;

import '../theme/c_theme_context.dart';
import 'c_glass_surface.dart';

/// Action item displayed in CSelectionMenu.
class CSelectionAction {
  const CSelectionAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.danger = false,
    this.selectAll = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool danger;

  /// Selects the whole host text before [onPressed] runs (web demo select-all).
  final bool selectAll;
}

/// Floating glass selection menu matching ClipShare CSelectionMenu.
///
/// SelectionArea stays as the selection engine (highlight + select-all);
/// the menu itself is a custom overlay shown on pointer-up over a non-empty
/// selection. Flutter's own toolbar is unusable here: on web it is suppressed
/// by the browser context menu, and disabling that in turn breaks drag
/// selection, so the prototype owns the menu the same way the web does.
class CSelectionMenu extends StatefulWidget {
  const CSelectionMenu({super.key, required this.actions, required this.child});

  final List<CSelectionAction> actions;
  final Widget child;

  @override
  State<CSelectionMenu> createState() => _CSelectionMenuState();
}

class _CSelectionMenuState extends State<CSelectionMenu> {
  static const _gap = 8.0;
  static const _edge = 4.0;

  final GlobalKey _panelKey = GlobalKey();
  OverlayEntry? _entry;
  Offset _anchor = Offset.zero;
  SelectedContent? _lastContent;
  SelectableRegionState? _region;

  bool get _hasSelection =>
      _lastContent != null && _lastContent!.plainText.isNotEmpty;

  void _hide() {
    _entry?.remove();
    _entry = null;
  }

  void _show() {
    if (_entry != null) {
      // Re-anchor the open panel above the fresh selection.
      _entry!.markNeedsBuild();
      return;
    }
    _entry = OverlayEntry(builder: _buildMenu);
    Overlay.of(context).insert(_entry!);
    // Rebuild once the panel has a size so the clamped position is exact.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _entry?.markNeedsBuild();
    });
  }

  void _syncSelection(SelectedContent? content) {
    // SelectableRegion clears its selection on pointer-down even when the
    // tap lands on this overlay panel, so hiding here would cancel the
    // in-flight tap on the menu buttons. Closing is owned by the button
    // tap and the outside-tap detector instead.
    _lastContent = content;
  }

  Widget _buildMenu(BuildContext overlayContext) {
    final colors = overlayContext.appColors;
    final radii = overlayContext.cRadii;
    final shadows = overlayContext.cShadows;
    final sp = overlayContext.cSpacings;

    final panel = Material(
      type: MaterialType.transparency,
      child: CGlassSurface(
        key: _panelKey,
        borderRadius: radii.borderMd,
        boxShadow: shadows.pop,
        padding: EdgeInsets.all(sp.sp1),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final action in widget.actions)
              Material(
                color: Colors.transparent,
                borderRadius: radii.borderSm,
                child: InkWell(
                  borderRadius: radii.borderSm,
                  onTap: () {
                    if (action.selectAll) {
                      _region?.selectAll(SelectionChangedCause.toolbar);
                    }
                    _hide();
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
                            color: action.danger ? colors.danger : colors.ink,
                          ),
                          SizedBox(width: sp.sp1),
                        ],
                        Text(
                          action.label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: action.danger ? colors.danger : colors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    // Float above the release point (web places the menu above the selection
    // rect with the same gap); flip below near the top edge, clamp to the
    // viewport with the shared edge inset.
    final screen = MediaQuery.sizeOf(overlayContext);
    final box = _panelKey.currentContext?.findRenderObject() as RenderBox?;
    final size = (box != null && box.hasSize)
        ? box.size
        : const Size(300, 44); // first-frame estimate before measurement
    double x = _anchor.dx - size.width / 2;
    double y = _anchor.dy - _gap - size.height;
    if (y < _edge && _anchor.dy + _gap + size.height <= screen.height - _edge) {
      y = _anchor.dy + _gap;
    } else {
      y = y.clamp(_edge, screen.height - size.height - _edge);
    }
    x = x.clamp(_edge, screen.width - size.width - _edge);

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _hide,
          ),
        ),
        Positioned(left: x, top: y, child: panel),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      onSelectionChanged: _syncSelection,
      child: Builder(
        builder: (innerContext) {
          // The selectable region lives above this subtree inside the
          // SelectionArea; grab it once so select-all can drive the engine.
          _region = innerContext
              .findAncestorStateOfType<SelectableRegionState>();
          return Listener(
            onPointerUp: (event) {
              _anchor = event.position;
              if (_hasSelection) {
                _show();
              }
            },
            child: widget.child,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _hide();
    super.dispose();
  }
}
