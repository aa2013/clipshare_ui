import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Button size presets: S28 / M32 / L36.
enum CButtonSize { sm, md, lg }

/// Semantic text-button tones.
enum CButtonTone { brand, plain, danger }

/// Text-style button with hover tint, ripple, and three size presets.
class CButton extends StatefulWidget {
  const CButton({
    super.key,
    this.label,
    this.child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.size = CButtonSize.md,
    this.tone = CButtonTone.brand,
    this.block = false,
  }) : assert(label != null || child != null);

  final String? label;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final CButtonSize size;
  final CButtonTone tone;
  final bool block;

  @override
  State<CButton> createState() => _CButtonState();
}

class _CButtonState extends State<CButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final enabled = widget.onPressed != null;

    final minHeight = switch (widget.size) {
      CButtonSize.sm => 28.0,
      CButtonSize.md => 32.0,
      CButtonSize.lg => 36.0,
    };

    final padding = switch (widget.size) {
      CButtonSize.sm => EdgeInsets.symmetric(horizontal: sp.sp2),
      CButtonSize.md => EdgeInsets.symmetric(
        horizontal: sp.sp3,
        vertical: sp.sp1,
      ),
      CButtonSize.lg => EdgeInsets.symmetric(
        horizontal: sp.sp4,
        vertical: sp.sp2,
      ),
    };

    final gap = widget.size == CButtonSize.sm ? sp.sp1 : sp.sp2;
    final fontSize = widget.size == CButtonSize.sm ? 12.0 : 13.0;

    final fgColor = !enabled
        ? colors.faint
        : switch (widget.tone) {
            CButtonTone.brand => _hovered ? colors.brandSoftInk : colors.brand,
            CButtonTone.plain => colors.ink2,
            CButtonTone.danger => colors.danger,
          };

    final hoverBg = !enabled
        ? Colors.transparent
        : switch (widget.tone) {
            CButtonTone.brand => colors.brandHoverBg,
            CButtonTone.plain => colors.surface3,
            CButtonTone.danger => colors.dangerSoft,
          };

    final textStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: fgColor,
      height: 1.25,
    );

    final children = <Widget>[
      if (widget.leading != null) ...[
        IconTheme(
          data: IconThemeData(size: sp.iconSm, color: fgColor),
          child: widget.leading!,
        ),
        SizedBox(width: gap),
      ],
      widget.child ?? Text(widget.label!, style: textStyle),
      if (widget.trailing != null) ...[
        SizedBox(width: gap),
        IconTheme(
          data: IconThemeData(size: sp.iconSm, color: fgColor),
          child: widget.trailing!,
        ),
      ],
    ];

    Widget button = AnimatedContainer(
      duration: motion.micro,
      curve: motion.ease,
      constraints: BoxConstraints(
        minHeight: minHeight,
        minWidth: widget.block ? double.infinity : 0,
      ),
      decoration: BoxDecoration(
        // 不用 Colors.transparent 作端点：Color.lerp 逐通道插值会把 RGB 拉向黑，
        // hover 进/出闪一帧深灰；同 RGB 的 alpha 0 才是纯透明度渐变
        color: _hovered && enabled ? hoverBg : hoverBg.withValues(alpha: 0),
        borderRadius: radii.borderMd,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radii.borderMd,
          splashColor: fgColor.withValues(alpha: 0.16),
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onHover: enabled ? (value) => setState(() => _hovered = value) : null,
          onTap: widget.onPressed,
          child: Padding(
            padding: padding,
            child: DefaultTextStyle(
              style: textStyle,
              child: Row(
                mainAxisSize: widget.block
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );

    return Semantics(button: true, enabled: enabled, child: button);
  }
}
