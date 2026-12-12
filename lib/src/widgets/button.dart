import 'package:material_ui/material_ui.dart';

import '../theme/surface_scope.dart';
import '../theme/theme_context.dart';

/// 按钮尺寸预设。
/// Button size presets.
enum CButtonSize { sm, md, lg }

/// 文本按钮语义色调。
/// Semantic text-button tones.
enum CButtonTone { brand, plain, danger }

/// 文本样式按钮。
/// Text-style button.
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
    this.hoverColor,
    this.block = false,
  }) : assert(label != null || child != null);

  final String? label;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final CButtonSize size;
  final CButtonTone tone;

  /// 自定义 hover 底色；为空时按 [tone] 取默认值。
  /// Custom hover background; falls back to the tone default when null.
  final Color? hoverColor;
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

    // 移动平台保留可触控的最小高度，字号与图标同步采用触控规格。
    // Mobile platforms keep a touchable height with matching text and icons.
    final controls = context.cControls;
    final compactHeight = switch (widget.size) {
      CButtonSize.sm => 28.0,
      CButtonSize.md => 32.0,
      CButtonSize.lg => 36.0,
    };

    final minHeight = controls.touch ? controls.actionMinHeight : compactHeight;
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
    final fontSize = controls.touch ? controls.pickerFont
        : widget.size == .sm ? 12.0 : 13.0;
    final iconSize = controls.touch ? sp.iconMd : sp.iconSm;

    final fgColor = !enabled
        ? colors.faint
        : switch (widget.tone) {
            CButtonTone.brand => _hovered ? colors.brandSoftInk : colors.brand,
            CButtonTone.plain => colors.ink2,
            CButtonTone.danger => colors.danger,
          };

    final hoverBg = !enabled
        ? Colors.transparent
        : widget.hoverColor ??
              switch (widget.tone) {
                CButtonTone.brand => colors.brandHoverBg,
                // 渐变面板上实灰会显脏，优先取面板声明的同族中性 hover。
                // On gradient panels a solid grey reads dirty; prefer the
                // same-hue neutral hover declared by the panel.
                CButtonTone.plain =>
                  CSurfaceScope.maybeOf(context)?.neutralHoverColor ??
                      colors.surface3,
                CButtonTone.danger => colors.dangerSoft,
              };

    // 按钮可能出现在 Overlay/Builder 根节点，那里没有主题文本样式，
    // 直接以主题正文样式为基底，避免继承到 MaterialApp 的 monospace fallback。
    // Derive from the theme: overlay roots only provide the monospace fallback style.
    final textStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          color: fgColor,
          height: 1.25,
        );

    final children = <Widget>[
      if (widget.leading != null) ...[
        IconTheme(
          data: IconThemeData(size: iconSize, color: fgColor),
          child: widget.leading!,
        ),
        SizedBox(width: gap),
      ],
      widget.child ?? Text(widget.label!, style: textStyle),
      if (widget.trailing != null) ...[
        SizedBox(width: gap),
        IconTheme(
          data: IconThemeData(size: iconSize, color: fgColor),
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
          onHover: enabled ? (value) { if (mounted) setState(() => _hovered = value); } : null,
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
