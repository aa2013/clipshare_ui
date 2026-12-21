import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show SelectedContent;

import '../theme/theme_context.dart';
import 'frame_drain.dart';
import 'glass_surface.dart';
import 'pop_transition.dart';
import 'transient_overlay.dart';

/// 划词菜单动作项。
/// An action item in the selection menu.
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

  /// 触发前先全选宿主文本。
  /// Selects all host text before running.
  final bool selectAll;
}

/// 划词浮出的毛玻璃操作菜单。
/// Floating glass menu over a text selection.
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
  CTransientOverlayHandle? _handle;
  Offset _anchor = Offset.zero;
  SelectedContent? _lastContent;
  SelectableRegionState? _region;
  bool _closing = false;

  bool get _hasSelection =>
      _lastContent != null && _lastContent!.plainText.isNotEmpty;

  void _hide() {
    if (_entry == null || _closing) return;
    _closing = true;
    _entry?.markNeedsBuild();
  }

  void _finalizeHide() {
    _removeEntry();
    _closing = false;
  }

  /// 移除当前浮层并排水，让菜单模糊读背景用的整页离屏纹理到期。
  /// Removes the current overlay entry and drains so the window-sized offscreen
  /// texture read by the menu blur expires.
  void _removeEntry() {
    final entry = _entry;
    if (entry == null) {
      return;
    }
    _entry = null;
    final handle = _handle;
    _handle = null;
    handle?.markRemoved();
    removeOverlayEntry(entry);
  }

  /// 跳过退场动画立即移除划词菜单；移除动作延后到微任务，避开指针事件分发。
  /// Removes the selection menu immediately without the exit animation; removal
  /// is deferred to a microtask so pointer dispatch is not reentered.
  void _dismissNow() {
    final entry = _entry;
    if (entry == null) {
      return;
    }
    _closing = false;
    _entry = null;
    final handle = _handle;
    _handle = null;
    scheduleMicrotask(() {
      handle?.markRemoved();
      removeOverlayEntry(entry);
    });
  }

  void _show() {
    if (_closing) _finalizeHide();
    if (_entry != null) {
      _entry!.markNeedsBuild();
      return;
    }
    final overlay = Overlay.of(context);
    _entry = OverlayEntry(builder: _buildMenu);
    overlay.insert(_entry!);
    _handle = CTransientOverlay.register(
      overlay: overlay,
      dismissNow: _dismissNow,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _entry?.markNeedsBuild();
    });
  }

  void _syncSelection(SelectedContent? content) {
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

    final screen = MediaQuery.sizeOf(overlayContext);
    final box = _panelKey.currentContext?.findRenderObject() as RenderBox?;
    final size = (box != null && box.hasSize) ? box.size : const Size(300, 44);
    double x = _anchor.dx - size.width / 2;
    double y = _anchor.dy - _gap - size.height;
    final below =
        y < _edge && _anchor.dy + _gap + size.height <= screen.height - _edge;
    if (below) {
      y = _anchor.dy + _gap;
    } else {
      y = y.clamp(_edge, screen.height - size.height - _edge);
    }
    x = x.clamp(_edge, screen.width - size.width - _edge);
    final motion = overlayContext.cMotion;
    final menu = CPopTransition(
      open: !_closing,
      enter: CPopSpec(
        duration: motion.trans,
        curve: motion.ease,
        offset: Offset(0, below ? -4 : 4),
        scale: 0.96,
      ),
      exit: CPopSpec(
        duration: motion.micro,
        curve: motion.ease,
        offset: Offset(0, below ? -4 : 4),
        scale: 0.96,
      ),
      onExited: _finalizeHide,
      child: panel,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _hide,
          ),
        ),
        Positioned(left: x, top: y, child: menu),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      onSelectionChanged: _syncSelection,
      child: Builder(
        builder: (innerContext) {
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
    _removeEntry();
    super.dispose();
  }
}
