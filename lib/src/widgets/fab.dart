import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'tooltip.dart';

/// 悬浮操作按钮。
/// Floating action button.
class CFab extends StatefulWidget {
  const CFab({super.key, required this.icon, this.onPressed, this.tooltip});

  final Widget icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  State<CFab> createState() => _CFabState();
}

class _CFabState extends State<CFab> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final motion = context.cMotion;
    final enabled = widget.onPressed != null;

    final bgColor = !enabled
        ? colors.faint
        : _hovered
        ? colors.brandFillStrong
        : colors.brandFill;

    Widget fab = AnimatedScale(
      scale: _pressed && enabled ? 0.95 : 1.0,
      duration: motion.micro,
      curve: motion.ease,
      child: AnimatedContainer(
        duration: motion.micro,
        curve: motion.ease,
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: radii.borderXl,
          boxShadow: enabled ? shadows.pop : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radii.borderXl,
            splashColor: colors.onBrand.withValues(alpha: 0.20),
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onHover: enabled
                ? (value) { if (mounted) setState(() => _hovered = value); }
                : null,
            onHighlightChanged: enabled
                ? (value) => setState(() => _pressed = value)
                : null,
            onTap: widget.onPressed,
            child: Center(
              child: IconTheme(
                data: IconThemeData(size: sp.iconLg, color: colors.onBrand),
                child: widget.icon,
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      fab = CTooltip(message: widget.tooltip!, child: fab);
    }

    return Semantics(button: true, enabled: enabled, child: fab);
  }
}
