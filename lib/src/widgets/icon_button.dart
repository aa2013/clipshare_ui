import 'package:material_ui/material_ui.dart';

import '../theme/surface_scope.dart';
import '../theme/theme_context.dart';
import 'button.dart';
import 'tooltip.dart';

/// 图标按钮尺寸预设。
/// Icon button size presets.
enum CIconButtonSize {
  /// 行内密集场景（tab 内提示图标等）的紧凑盒，不保证触控最小热区。
  /// Compact box for dense inline use (hint icons inside tabs, etc.); the touch minimum target is not guaranteed.
  xs,
  sm,
  md,
}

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
    this.iconSize,
    this.color,
    this.hoverColor,
    this.mouseCursor,
  });

  final Widget icon;
  final VoidCallback? onPressed;
  final bool selected;
  final CIconButtonSize size;
  final CButtonTone tone;
  final String? tooltip;

  /// 图标尺寸覆盖值，为空时按 [size] 预设。
  /// Icon size override; falls back to the [size] preset when null.
  final double? iconSize;

  /// 图标颜色覆盖值，为空时按 [tone] 与选中态取色。
  /// Icon color override; falls back to [tone] and selection colors when null.
  final Color? color;

  /// 悬停底色覆盖值，为空时按 [tone] 取色。
  /// Hover background override; falls back to the [tone] color when null.
  final Color? hoverColor;

  /// 自定义鼠标指针；为空时可用为手型、禁用为普通箭头。
  /// Custom mouse cursor; defaults to a hand when enabled and arrow when disabled.
  final MouseCursor? mouseCursor;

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

    // 触控规格同时约束图标与 InkWell 命中区域。
    // Touch sizing covers both the icon and the InkWell hit area.
    final controls = context.cControls;
    final boxSize = switch (widget.size) {
      .xs => controls.iconButtonXs,
      .sm => controls.iconButtonSm,
      .md => controls.iconButtonMd,
    };
    final iconSize = widget.iconSize ?? switch (widget.size) {
      .xs => controls.iconXs,
      .sm => controls.touch ? controls.iconSm : sp.iconSm,
      .md => controls.touch ? controls.iconMd : sp.iconMd,
    };

    final toneColor = widget.selected
        ? colors.brandSoftInk
        : switch (widget.tone) {
            CButtonTone.brand => _hovered ? colors.brandSoftInk : colors.brand,
            CButtonTone.plain => _hovered ? colors.ink : colors.ink2,
            CButtonTone.danger => colors.danger,
          };
    final fgColor = !enabled ? colors.faint : (widget.color ?? toneColor);

    final hoverToneBg = widget.hoverColor ??
        switch (widget.tone) {
          CButtonTone.brand => colors.brandHoverBg,
          // 渐变面板上实灰会显脏，优先取面板声明的同族中性 hover。
          // On gradient panels a solid grey reads dirty; prefer the
          // same-hue neutral hover declared by the panel.
          CButtonTone.plain =>
            CSurfaceScope.maybeOf(context)?.neutralHoverColor ??
                colors.stateHover,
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
          mouseCursor: widget.mouseCursor ??
              (enabled ? SystemMouseCursors.click : SystemMouseCursors.basic),
          onHover: enabled ? (value) { if (mounted) setState(() => _hovered = value); } : null,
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
