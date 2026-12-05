import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'button.dart';
import 'tooltip.dart';

/// 图标按钮尺寸预设。
/// Icon button size presets.
enum CIconButtonSize { sm, md }

/// 图标按钮。
/// Icon-only button.
class CIconButton extends StatefulWidget {
  const CIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.selected = false,
    this.size = CIconButtonSize.md,
    this.tone = CButtonTone.plain,
    this.tooltip,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final bool selected;
  final CIconButtonSize size;
  final CButtonTone tone;
  final String? tooltip;

  @override
  State<CIconButton> createState() => _CIconButtonState();
}

class _CIconButtonState extends State<CIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final enabled = widget.onPressed != null;

    final boxSize = widget.size == CIconButtonSize.sm ? 28.0 : 32.0;
    final iconSize = widget.size == CIconButtonSize.sm ? sp.iconSm : sp.iconMd;

    final fgColor = !enabled
        ? colors.faint
        : widget.selected
        ? colors.brandSoftInk
        : switch (widget.tone) {
            CButtonTone.brand => _hovered ? colors.brandSoftInk : colors.brand,
            CButtonTone.plain => _hovered ? colors.ink : colors.ink2,
            CButtonTone.danger => colors.danger,
          };

    final hoverToneBg = switch (widget.tone) {
      CButtonTone.brand => colors.brandHoverBg,
      CButtonTone.plain => colors.stateHover,
      CButtonTone.danger => colors.dangerSoft,
    };
    final bgColor = !enabled
        ? hoverToneBg.withValues(alpha: 0)
        : widget.selected
        ? colors.brandSoft
        : _hovered
        ? hoverToneBg
        : hoverToneBg.withValues(alpha: 0);

    Widget button = AnimatedContainer(
      duration: motion.micro,
      curve: motion.ease,
      width: boxSize,
      height: boxSize,
      decoration: BoxDecoration(color: bgColor, borderRadius: radii.borderMd),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radii.borderMd,
          splashColor: fgColor.withValues(alpha: 0.16),
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onHover: enabled ? (value) => setState(() => _hovered = value) : null,
          onTap: widget.onPressed,
          child: Center(
            child: IconTheme(
              data: IconThemeData(size: iconSize, color: fgColor),
              child: widget.icon,
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      button = CTooltip(message: widget.tooltip!, child: button);
    }

    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      child: button,
    );
  }
}
