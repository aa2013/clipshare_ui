import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'tooltip.dart';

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
    this.borderRadius,
    this.padding,
    this.onDeleted,
    this.deleteIcon,
    this.deleteButtonTooltipMessage,
  }) : assert(label != null || child != null);

  final String? label;
  final Widget? child;
  final Widget? leading;
  final Widget? trailing;
  final bool selected;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Color? selectedBackgroundColor;

  /// 背景与点击区域圆角；为空时使用主题默认圆角。
  /// Background and hit-area radius; defaults to the themed radius.
  final BorderRadius? borderRadius;

  /// 内容内边距；为空时使用主题默认间距。
  /// Content padding; defaults to the themed spacing.
  final EdgeInsetsGeometry? padding;

  /// 移除回调；非空时在尾部展示移除钮。
  /// Remove callback; renders a trailing remove button when non-null.
  final VoidCallback? onDeleted;

  /// 移除钮图标，默认 close。
  /// Remove button icon; defaults to close.
  final Widget? deleteIcon;

  /// 移除钮气泡提示文案。
  /// Tooltip text for the remove button.
  final String? deleteButtonTooltipMessage;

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
    final hoverFill = colors.surface3;
    final baseFill = widget.backgroundColor ?? colors.surface2;
    // 透明底取悬停色的零透明度版本：从透明黑插值会在过渡中闪出灰影。
    // A transparent fill mirrors the hover hue; lerping from transparent
    // black would flash a grey shadow mid-transition.
    final restFill = baseFill.a == 0
        ? hoverFill.withValues(alpha: 0)
        : baseFill;
    final bgColor = widget.selected
        ? (widget.selectedBackgroundColor ?? colors.selectionTint)
        : (_hovered && interactive ? hoverFill : restFill);
    final resolvedRadius = widget.borderRadius ?? radii.borderMd;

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
        if (widget.onDeleted != null) ...[
          SizedBox(width: sp.sp1),
          _ChipDeleteButton(
            icon: widget.deleteIcon ?? const Icon(Icons.close),
            color: fgColor,
            tooltip: widget.deleteButtonTooltipMessage,
            onTap: widget.onDeleted!,
          ),
        ],
      ],
    );

    final content = Padding(
      padding:
          widget.padding ??
          EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp1),
      child: DefaultTextStyle.merge(style: textStyle, child: row),
    );

    return AnimatedContainer(
      duration: motion.microLg,
      curve: motion.easePop,
      decoration: BoxDecoration(color: bgColor, borderRadius: resolvedRadius),
      child: interactive
          ? Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: resolvedRadius,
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

/// chip 内嵌移除钮：14px 圆形热区 + 10px 图标，悬停叠加淡墨底。
/// Inline chip remove button: 14px circular hit area with a 10px icon and ink hover tint.
class _ChipDeleteButton extends StatelessWidget {
  const _ChipDeleteButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.tooltip,
  });

  final Widget icon;
  final Color color;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    Widget button = Semantics(
      button: true,
      child: SizedBox(
        width: 14,
        height: 14,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            splashColor: color.withValues(alpha: 0.16),
            highlightColor: Colors.transparent,
            hoverColor: colors.ink.withValues(alpha: 0.12),
            mouseCursor: SystemMouseCursors.click,
            onTap: onTap,
            child: Center(
              child: IconTheme(
                data: IconThemeData(size: 10, color: color),
                child: icon,
              ),
            ),
          ),
        ),
      ),
    );
    final message = tooltip;
    if (message != null && message.isNotEmpty) {
      button = CTooltip(message: message, child: button);
    }
    return button;
  }
}
