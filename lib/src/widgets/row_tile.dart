import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

/// 可按压行瓦片，带 hover 与选中底色。
/// Pressable row tile with hover and selected tints.
class CRowTile extends StatefulWidget {
  const CRowTile({
    super.key,
    required this.child,
    this.onTap,
    this.onTapDown,
    this.radius,
    this.height,
    this.minHeight,
    this.padding,
    this.hoverTint,
    this.selected = false,
    this.selectedTint,
    this.splashColor,
    this.animated = false,
    this.onHoverChanged,
  });

  final Widget child;
  final VoidCallback? onTap;
  final GestureTapDownCallback? onTapDown;

  final BorderRadius? radius;
  final double? height;
  final double? minHeight;
  final EdgeInsetsGeometry? padding;

  /// hover 底色。
  /// Hover tint.
  final Color? hoverTint;
  final bool selected;

  /// 选中底色。
  /// Selected tint.
  final Color? selectedTint;

  /// 按压水波纹色。
  /// Press splash color.
  final Color? splashColor;
  final bool animated;
  final ValueChanged<bool>? onHoverChanged;

  @override
  State<CRowTile> createState() => _CRowTileState();
}

class _CRowTileState extends State<CRowTile> {
  bool _hovered = false;

  void _handleHover(bool value) {
    if (!mounted || _hovered == value) return;
    setState(() => _hovered = value);
    widget.onHoverChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.cMotion;
    final radius = widget.radius;
    final trackHover =
        widget.hoverTint != null || widget.onHoverChanged != null;

    Widget content = widget.child;
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }
    content = Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: radius,
        splashFactory: widget.splashColor != null
            ? InkRipple.splashFactory
            : NoSplash.splashFactory,
        splashColor: widget.splashColor ?? Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onHover: trackHover ? _handleHover : null,
        onTap: widget.onTap,
        onTapDown: widget.onTapDown,
        child: content,
      ),
    );

    if (widget.animated) {
      final hoverTint = widget.hoverTint;
      final selectedTint = widget.selectedTint;
      if (hoverTint != null) {
        content = AnimatedContainer(
          duration: motion.micro,
          curve: motion.ease,
          decoration: BoxDecoration(
            color: _hovered && !widget.selected
                ? hoverTint
                : hoverTint.withValues(alpha: 0),
            borderRadius: radius,
          ),
          child: content,
        );
      }
      if (selectedTint != null) {
        content = AnimatedContainer(
          duration: motion.micro,
          curve: motion.ease,
          decoration: BoxDecoration(
            color: widget.selected
                ? selectedTint
                : selectedTint.withValues(alpha: 0),
            borderRadius: radius,
          ),
          child: content,
        );
      }
    } else {
      final tint = widget.selected && widget.selectedTint != null
          ? widget.selectedTint!
          : _hovered && widget.hoverTint != null
          ? widget.hoverTint!
          : Colors.transparent;
      content = Container(
        decoration: BoxDecoration(color: tint, borderRadius: radius),
        child: content,
      );
    }

    if (widget.minHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.minHeight!),
        child: content,
      );
    }
    if (widget.height != null) {
      content = SizedBox(height: widget.height, child: content);
    }

    return content;
  }
}
