import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// 标签 chip。
/// Tag chip.
class CChip extends StatefulWidget {
  const CChip({
    super.key,
    this.label,
    this.child,
    this.leading,
    this.trailing,
    this.selected = false,
    this.onTap,
    this.backgroundColor,
    this.selectedBackgroundColor,
  }) : assert(label != null || child != null);

  final String? label;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final bool selected;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? selectedBackgroundColor;

  @override
  State<CChip> createState() => _CChipState();
}

class _CChipState extends State<CChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final interactive = widget.onTap != null;

    final fgColor = widget.selected ? colors.brandSoftInk : colors.ink2;
    final bgColor = widget.selected
        ? (widget.selectedBackgroundColor ?? colors.selectionTint)
        : (_hovered && interactive
              ? colors.surface3
              : (widget.backgroundColor ?? colors.surface2));

    final textStyle = TextStyle(
      fontSize: 13,
      fontWeight: widget.selected ? FontWeight.w500 : FontWeight.w400,
      color: fgColor,
      height: 1.25,
    );

    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.leading != null) ...[
          IconTheme(
            data: IconThemeData(size: sp.iconSm, color: fgColor),
            child: widget.leading!,
          ),
          SizedBox(width: sp.sp1),
        ],
        widget.child ?? Text(widget.label!, style: textStyle),
        if (widget.trailing != null) ...[
          SizedBox(width: sp.sp1),
          IconTheme(
            data: IconThemeData(size: sp.iconSm, color: fgColor),
            child: widget.trailing!,
          ),
        ],
      ],
    );

    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp1),
      child: DefaultTextStyle.merge(style: textStyle, child: row),
    );

    return AnimatedContainer(
      duration: motion.microLg,
      curve: motion.easePop,
      decoration: BoxDecoration(color: bgColor, borderRadius: radii.borderMd),
      child: interactive
          ? Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radii.borderMd,
                splashColor: fgColor.withValues(alpha: 0.16),
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                onHover: (value) { if (mounted) setState(() => _hovered = value); },
                onTap: widget.onTap,
                child: content,
              ),
            )
          : content,
    );
  }
}
