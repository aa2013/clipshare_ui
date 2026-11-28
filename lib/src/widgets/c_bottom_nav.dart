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
    setState(() {
      _thumbLeft = offset.dx;
      _thumbWidth = targetBox.size.width;
      _hasLayout = true;
      _animateThumb = animate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final motion = context.cMotion;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pillColor = isDark
        ? colors.ink.withValues(alpha: 0.14)
        : colors.brand.withValues(alpha: 0.12);
    final activeFg = isDark ? colors.onBrand : colors.brandSoftInk;

    return Stack(
      children: [
        Positioned.fill(
          child: CGlassSurface(
            small: true,
            borderRadius: radii.borderXl,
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
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: pillColor,
                  borderRadius: radii.borderLg,
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              for (var i = 0; i < widget.items.length; i++)
                Expanded(
                  child: _BottomNavButton(
                    key: _keys[i],
                    item: widget.items[i],
                    selected: i == widget.selectedIndex,
                    activeFg: activeFg,
                    inactiveFg: colors.ink2,
                    spacing: sp.sp1 / 2,
                    borderRadius: radii.borderLg,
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

class _BottomNavButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final fg = selected ? activeFg : inactiveFg;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: borderRadius,
        splashColor: fg.withValues(alpha: 0.16),
        highlightColor: Colors.transparent,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconTheme(
                data: IconThemeData(size: 20, color: fg),
                child: item.icon,
              ),
              SizedBox(height: spacing),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
