import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_glass_surface.dart';

/// Item descriptor for CBottomNav.
class CBottomNavItem {
  const CBottomNavItem({required this.icon, required this.label});

  final Widget icon;
  final String label;
}

/// Mobile floating glass bottom navigation bar with sliding tinted pill.
class CBottomNav extends StatefulWidget {
  const CBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<CBottomNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  State<CBottomNav> createState() => _CBottomNavState();
}

class _CBottomNavState extends State<CBottomNav> {
  late List<GlobalKey> _keys;
  double _thumbLeft = 0;
  double _thumbWidth = 0;
  bool _hasLayout = false;
  bool _animateThumb = false;

  @override
  void initState() {
    super.initState();
    _keys = List.generate(widget.items.length, (_) => GlobalKey());
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureThumb(false));
  }

  @override
  void didUpdateWidget(covariant CBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      _keys = List.generate(widget.items.length, (_) => GlobalKey());
      _hasLayout = false;
    }
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _measureThumb(oldWidget.selectedIndex != widget.selectedIndex),
    );
  }

  void _measureThumb(bool animate) {
    if (!mounted ||
        widget.selectedIndex < 0 ||
        widget.selectedIndex >= _keys.length) {
      return;
    }
    final targetContext = _keys[widget.selectedIndex].currentContext;
    final containerBox = context.findRenderObject() as RenderBox?;
    final targetBox = targetContext?.findRenderObject() as RenderBox?;
    if (containerBox == null || targetBox == null || !targetBox.hasSize) return;

    final offset = targetBox.localToGlobal(Offset.zero, ancestor: containerBox);
    final left = offset.dx;
    final width = targetBox.size.width;
    // Parent rebuilds fire this every frame while scrolling; skip the
    // setState when the thumb geometry did not actually change.
    if (_hasLayout && left == _thumbLeft && width == _thumbWidth) return;
    setState(() {
      _thumbLeft = left;
      _thumbWidth = width;
      _hasLayout = true;
      _animateThumb = animate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final shadows = context.cShadows;
    final motion = context.cMotion;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final material = context.cMaterial;

    // DEBUG: temporary red pill to isolate geometry vs tint color.
    final pillColor = isDark
        ? colors.ink.withValues(alpha: 0.14)
        : colors.brand.withValues(alpha: 0.12);
    final activeFg = isDark ? colors.onBrand : colors.brandSoftInk;
    // Pill-sized layer hits the CanvasKit dark-fringe issue hard; overscan
    // the second-pass frost the same way CGlassSurface does.
    final frostMargin = (material.glassSigmaSm * 3).clamp(24.0, 96.0);

    return Stack(
      // Let the dock's pop shadow extend past the nav bounds unclipped.
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: CGlassSurface(
            small: true,
            borderRadius: radii.borderFull,
            boxShadow: shadows.pop,
            child: const SizedBox.expand(),
          ),
        ),
        if (_hasLayout)
          AnimatedPositioned(
            duration: _animateThumb ? motion.indicator : Duration.zero,
            curve: motion.ease,
            left: _thumbLeft,
            top: 4,
            bottom: 4,
            width: _thumbWidth,
            child: ClipRRect(
              borderRadius: radii.borderFull,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Sized base: a childless DecoratedBox would collapse the
                  // Stack to 0x0 under the loose Stack-fit constraints.
                  const SizedBox.expand(),
                  Positioned(
                    left: -frostMargin,
                    top: -frostMargin,
                    right: -frostMargin,
                    bottom: -frostMargin,
                    child: BackdropFilter(
                      // Second-pass frost on the selection pill (web
                      // .bn-thumb).
                      filter: ImageFilter.blur(
                        sigmaX: material.glassSigmaSm,
                        sigmaY: material.glassSigmaSm,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: pillColor,
                          borderRadius: radii.borderFull,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: Row(
            spacing: 4,
            children: [
              for (var i = 0; i < widget.items.length; i++)
                Expanded(
                  child: _BottomNavButton(
                    key: _keys[i],
                    item: widget.items[i],
                    selected: i == widget.selectedIndex,
                    activeFg: activeFg,
                    inactiveFg: colors.muted,
                    spacing: 2,
                    borderRadius: radii.borderFull,
                    onTap: () => widget.onChanged(i),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomNavButton extends StatefulWidget {
  const _BottomNavButton({
    super.key,
    required this.item,
    required this.selected,
    required this.activeFg,
    required this.inactiveFg,
    required this.spacing,
    required this.borderRadius,
    required this.onTap,
  });

  final CBottomNavItem item;
  final bool selected;
  final Color activeFg;
  final Color inactiveFg;
  final double spacing;
  final BorderRadius borderRadius;
  final VoidCallback onTap;

  @override
  State<_BottomNavButton> createState() => _BottomNavButtonState();
}

class _BottomNavButtonState extends State<_BottomNavButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final motion = context.cMotion;
    // Web: selected label uses the active fg; idle items sit at muted and
    // lift to ink-2 on hover (not on the selected one).
    final fg = widget.selected
        ? widget.activeFg
        : (_hovered ? context.appColors.ink2 : widget.inactiveFg);

    // The SizedBox is the render object the nav measures for the thumb;
    // full-width so the pill matches the web .bn-thumb cell span.
    return SizedBox(
      width: double.infinity,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: widget.borderRadius,
          splashColor: fg.withValues(alpha: 0.16),
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onHover: (value) => setState(() => _hovered = value),
          onTap: widget.onTap,
          child: Listener(
            onPointerDown: (_) => setState(() => _pressed = true),
            onPointerUp: (_) => setState(() => _pressed = false),
            onPointerCancel: (_) => setState(() => _pressed = false),
            child: AnimatedScale(
              // Press feedback (web .bottom-nav button:active scale 0.94).
              scale: _pressed ? 0.94 : 1.0,
              duration: motion.micro,
              curve: motion.ease,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTheme(
                      data: IconThemeData(size: 20, color: fg),
                      child: widget.item.icon,
                    ),
                    SizedBox(height: widget.spacing),
                    Text(
                      widget.item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: widget.selected
                            ? FontWeight.w500
                            : FontWeight.w400,
                        color: fg,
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
  }
}
