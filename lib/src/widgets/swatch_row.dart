import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// Color swatch row: 10x10 color dot + single-line label + optional trailing slot.
class CSwatchRow extends StatefulWidget {
  const CSwatchRow({
    super.key,
    required this.color,
    required this.label,
    this.active = false,
    this.onTap,
    this.actionBuilder,
    this.ripple,
  });

  final Color color;
  final String label;
  final bool active;
  final VoidCallback? onTap;
  final Widget Function(BuildContext context, bool active)? actionBuilder;
  final bool? ripple;

  @override
  State<CSwatchRow> createState() => _CSwatchRowState();
}

class _CSwatchRowState extends State<CSwatchRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final enableRipple = widget.ripple ?? (widget.onTap != null);

    final fgColor = widget.active
        ? colors.brandSoftInk
        : (_hovered ? colors.ink : colors.ink2);

    return AnimatedContainer(
      duration: motion.micro,
      curve: motion.ease,
      constraints: const BoxConstraints(minHeight: 36),
      // 选中与 hover 色相、透明度都不同：单容器 Color.lerp 交叉渐变的中帧会把两色
      // RGB 对半混出深灰（CSS 预乘插值无此问题）；拆内外两层，各在自己的 RGB 上做纯透明度渐变
      decoration: BoxDecoration(
        color: !widget.active && _hovered
            ? colors.stateHover
            : colors.stateHover.withValues(alpha: 0),
        borderRadius: radii.borderMd,
      ),
      child: AnimatedContainer(
        duration: motion.micro,
        curve: motion.ease,
        decoration: BoxDecoration(
          color: widget.active
              ? colors.brandSoftNav
              : colors.brandSoftNav.withValues(alpha: 0),
          borderRadius: radii.borderMd,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radii.borderMd,
            splashFactory: enableRipple
                ? InkRipple.splashFactory
                : NoSplash.splashFactory,
            splashColor: enableRipple
                ? fgColor.withValues(alpha: 0.14)
                : Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onHover: widget.onTap != null
                ? (value) => setState(() => _hovered = value)
                : null,
            onTap: widget.onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: sp.sp2),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: widget.color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  SizedBox(width: sp.sp2),
                  Expanded(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: widget.active
                            ? FontWeight.w500
                            : FontWeight.w400,
                        color: fgColor,
                      ),
                    ),
                  ),
                  if (widget.actionBuilder != null) ...[
                    SizedBox(width: sp.sp2),
                    widget.actionBuilder!(context, widget.active),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
