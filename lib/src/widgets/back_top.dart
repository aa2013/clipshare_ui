import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'glass_surface.dart';
import 'tooltip.dart';

/// 毛玻璃圆形回到顶部按钮。
/// Glass circular back-to-top button.
class CBackTop extends StatefulWidget {
  const CBackTop({
    super.key,
    required this.controller,
    this.showAfter = 420,
    this.tooltip = 'Back to top',
    this.icon,
  });

  final ScrollController controller;
  final double showAfter;
  final String tooltip;
  final Widget? icon;

  @override
  State<CBackTop> createState() => _CBackTopState();
}

class _CBackTopState extends State<CBackTop> {
  bool _visible = false;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onScroll);
    _onScroll();
  }

  @override
  void didUpdateWidget(covariant CBackTop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onScroll);
      widget.controller.addListener(_onScroll);
      _onScroll();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    if (!widget.controller.hasClients) return;
    final next = widget.controller.offset >= widget.showAfter;
    if (next != _visible) {
      setState(() => _visible = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final motion = context.cMotion;

    return IgnorePointer(
      ignoring: !_visible,
      child: AnimatedOpacity(
        opacity: _visible ? 1.0 : 0.0,
        duration: motion.microLg,
        curve: motion.ease,
        child: CTooltip(
          message: widget.tooltip,
          child: CGlassSurface(
            borderRadius: radii.borderFull,
            boxShadow: shadows.pop,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: radii.borderFull,
                  splashColor: colors.brand.withValues(alpha: 0.16),
                  highlightColor: Colors.transparent,
                  hoverColor: Colors.transparent,
                  onHover: (v) { if (mounted) setState(() => _hovered = v); },
                  onTap: () => widget.controller.animateTo(
                    0,
                    duration: motion.page,
                    curve: motion.ease,
                  ),
                  child: Center(
                    child: IconTheme(
                      data: IconThemeData(
                        size: sp.iconLg,
                        color: _hovered ? colors.brand : colors.ink2,
                      ),
                      child: widget.icon ?? const Icon(Icons.keyboard_arrow_up),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
