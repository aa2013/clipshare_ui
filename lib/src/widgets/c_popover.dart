import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, LogicalKeyboardKey;

import '../theme/c_theme_context.dart';
import 'c_glass_surface.dart';

/// Glass popover panel anchored to a trigger widget.
class CPopover extends StatefulWidget {
  const CPopover({
    super.key,
    required this.triggerBuilder,
    required this.contentBuilder,
    this.gap = 6,
    // Match the web popover's compact minimum; content determines the width.
    this.minWidth = 200,
    this.maxWidth = double.infinity,
    this.maxHeight = 320,
    this.alignEnd = false,
    this.padding,
    this.color,
    this.sigma,
    this.borderRadius,
  });

  final Widget Function(BuildContext context, bool open, VoidCallback toggle)
  triggerBuilder;
  final Widget Function(BuildContext context, VoidCallback close)
  contentBuilder;
  final double gap;
  final double minWidth;
  final double maxWidth;
  final double maxHeight;
  final bool alignEnd;

  /// Inner panel spacing; defaults to the generic menu's 6px padding.
  final EdgeInsetsGeometry? padding;

  /// Panel material overrides; defaults to the generic menu glass
  /// (22% glassBg + blur 20px + saturate). Picker popovers pass the
  /// dedicated 52% surface + blur 14px material from the web prototype.
  final Color? color;
  final double? sigma;
  final BorderRadius? borderRadius;

  @override
  State<CPopover> createState() => _CPopoverState();
}

class _CPopoverState extends State<CPopover> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;

  bool get _open => _entry != null;

  // Esc discards the draft and closes, matching the web popover contract.
  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) _close();
      });
      return true;
    }
    return false;
  }

  void _toggle() {
    if (_open) {
      _close();
    } else {
      _openPanel();
    }
  }

  void _openPanel() {
    if (_entry != null) return;
    HardwareKeyboard.instance.addHandler(_onKey);
    final overlay = Overlay.of(context);
    final panelKey = GlobalKey();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) {
        final colors = context.appColors;
        final radii = context.cRadii;
        final shadows = context.cShadows;
        final sp = context.cSpacings;
        final viewportWidth = MediaQuery.sizeOf(overlayContext).width;
        final viewportMaxWidth = (viewportWidth - 16).clamp(
          0.0,
          double.infinity,
        );
        final maxWidth = widget.maxWidth.clamp(0.0, viewportMaxWidth);
        final triggerBox = context.findRenderObject() as RenderBox;
        final triggerLeft = triggerBox.localToGlobal(Offset.zero).dx;
        final panelBox =
            panelKey.currentContext?.findRenderObject() as RenderBox?;
        final panelSize = panelBox != null && panelBox.hasSize
            ? panelBox.size
            : null;
        final panelWidth =
            panelSize?.width ?? widget.minWidth.clamp(0.0, maxWidth);
        final preferredLeft = widget.alignEnd
            ? triggerLeft + triggerBox.size.width - panelWidth
            : triggerLeft;
        final left = preferredLeft.clamp(
          8.0,
          (viewportWidth - panelWidth - 8).clamp(8.0, double.infinity),
        );
        Widget panel = CGlassSurface(
          key: panelKey,
          borderRadius: widget.borderRadius ?? radii.borderMd,
          color: widget.color,
          sigma: widget.sigma,
          boxShadow: shadows.pop,
          padding: widget.padding ?? EdgeInsets.all(sp.sp1 + 2),
          child: SingleChildScrollView(
            child: DefaultTextStyle(
              style: TextStyle(fontSize: 13, color: colors.ink),
              child: widget.contentBuilder(overlayContext, _close),
            ),
          ),
        );
        // Fixed-width picker grids do not support intrinsic measurement.
        if (widget.maxWidth.isInfinite) panel = IntrinsicWidth(child: panel);
        final measured = panelSize != null;
        final visiblePanel = IgnorePointer(
          ignoring: !measured,
          child: Opacity(opacity: measured ? 1 : 0, child: panel),
        );
        return Stack(
          // Panel shadow may extend past the overlay bounds near screen edges.
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _close,
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: widget.alignEnd
                  ? Alignment.bottomRight
                  : Alignment.bottomLeft,
              followerAnchor: widget.alignEnd
                  ? Alignment.topRight
                  : Alignment.topLeft,
              offset: Offset(left - preferredLeft, widget.gap),
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.minWidth.clamp(0.0, maxWidth),
                    maxWidth: maxWidth,
                    maxHeight: widget.maxHeight,
                  ),
                  child: visiblePanel,
                ),
              ),
            ),
          ],
        );
      },
    );
    _entry = entry;
    overlay.insert(entry);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_entry, entry) && entry.mounted) {
        entry.markNeedsBuild();
      }
    });
    setState(() {});
  }

  void _close() {
    if (_entry == null) return;
    HardwareKeyboard.instance.removeHandler(_onKey);
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: widget.triggerBuilder(context, _open, _toggle),
    );
  }
}
