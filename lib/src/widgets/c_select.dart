import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_glass_surface.dart';

/// Option descriptor for CSelect.
class CSelectOption<T> {
  const CSelectOption({
    required this.value,
    required this.label,
    this.icon,
    this.disabled = false,
  });

  final T value;
  final String label;
  final Widget? icon;
  final bool disabled;
}

/// Text-trigger dropdown selector with glass menu and left selection indicator.
class CSelect<T> extends StatefulWidget {
  const CSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = '',
    this.disabled = false,
    this.emptyText = 'No options',
  });

  final T? value;
  final List<CSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final String placeholder;
  final bool disabled;
  final String emptyText;

  @override
  State<CSelect<T>> createState() => _CSelectState<T>();
}

class _CSelectState<T> extends State<CSelect<T>> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;
  bool _hovered = false;

  bool get _open => _entry != null;

  CSelectOption<T>? get _selectedOption {
    for (final option in widget.options) {
      if (option.value == widget.value) return option;
    }
    return null;
  }

  void _toggle() {
    if (widget.disabled) return;
    if (_open) {
      _close();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    if (_entry != null) return;
    final overlay = Overlay.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final triggerWidth = box?.size.width ?? 120;

    _entry = OverlayEntry(
      builder: (ctx) {
        final colors = context.appColors;
        final radii = context.cRadii;
        final shadows = context.cShadows;
        final sp = context.cSpacings;
        return Stack(
          // Menu shadow may extend past the overlay bounds near screen edges.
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
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 4),
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: triggerWidth.clamp(120.0, 280.0),
                    maxWidth: 280,
                    maxHeight: 280,
                  ),
                  child: CGlassSurface(
                    borderRadius: radii.borderMd,
                    boxShadow: shadows.pop,
                    padding: const EdgeInsets.all(6),
                    child: widget.options.isEmpty
                        ? Padding(
                            padding: EdgeInsets.all(sp.sp3),
                            child: Text(
                              widget.emptyText,
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.faint,
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final option in widget.options)
                                  _SelectOptionRow<T>(
                                    option: option,
                                    selected: option.value == widget.value,
                                    onTap: () {
                                      _close();
                                      widget.onChanged(option.value);
                                    },
                                  ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    overlay.insert(_entry!);
    setState(() {});
  }

  void _close() {
    _entry?.remove();
    _entry = null;
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _entry?.remove();
    _entry = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final selected = _selectedOption;

    final fg = widget.disabled
        ? colors.faint
        : (_hovered || _open)
        ? colors.ink
        : colors.ink2;

    return CompositedTransformTarget(
      link: _link,
      child: AnimatedContainer(
        duration: motion.micro,
        curve: motion.ease,
        constraints: const BoxConstraints(minHeight: 32),
        decoration: BoxDecoration(
          color: (_hovered || _open) && !widget.disabled
              ? colors.stateHover
              : Colors.transparent,
          borderRadius: radii.borderMd,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radii.borderMd,
            splashColor: widget.disabled
                ? Colors.transparent
                : fg.withValues(alpha: 0.14),
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onHover: widget.disabled
                ? null
                : (value) => setState(() => _hovered = value),
            onTap: widget.disabled ? null : _toggle,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sp.sp2,
                vertical: sp.sp1,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      selected?.label ?? widget.placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: selected == null ? colors.faint : fg,
                      ),
                    ),
                  ),
                  SizedBox(width: sp.sp1),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0.0,
                    duration: motion.micro,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: sp.iconSm,
                      color: fg,
                    ),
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

class _SelectOptionRow<T> extends StatefulWidget {
  const _SelectOptionRow({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final CSelectOption<T> option;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_SelectOptionRow<T>> createState() => _SelectOptionRowState<T>();
}

class _SelectOptionRowState<T> extends State<_SelectOptionRow<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final disabled = widget.option.disabled;

    final fg = disabled
        ? colors.faint
        : widget.selected
        ? colors.brand
        : colors.ink;

    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: _hovered && !disabled ? colors.stateHover : Colors.transparent,
        borderRadius: radii.borderSm,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radii.borderSm,
          splashColor: disabled
              ? Colors.transparent
              : fg.withValues(alpha: 0.14),
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onHover: disabled
              ? null
              : (value) => setState(() => _hovered = value),
          onTap: disabled ? null : widget.onTap,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              if (widget.selected)
                Positioned(
                  left: sp.sp1,
                  child: Container(
                    width: 3,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors.brandFill,
                      borderRadius: radii.borderFull,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(left: sp.sp4, right: sp.sp2),
                child: Row(
                  children: [
                    if (widget.option.icon != null) ...[
                      IconTheme(
                        data: IconThemeData(
                          size: sp.iconSm,
                          color: widget.selected ? colors.brand : colors.ink2,
                        ),
                        child: widget.option.icon!,
                      ),
                      SizedBox(width: sp.sp2),
                    ],
                    Expanded(
                      child: Text(
                        widget.option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: widget.selected
                              ? FontWeight.w500
                              : FontWeight.w400,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
