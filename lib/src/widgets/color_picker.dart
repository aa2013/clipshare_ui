import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'color_picker_panel.dart';
import 'popover.dart';
import 'tooltip.dart';

/// 预置色块边长。
/// Preset swatch side length.
const double _presetSwatchSize = 24;

/// 预置色块之间的间距。
/// Gap between preset swatches.
const double _presetSwatchGap = 6;

/// 自定义行内色块边长，比预置色块小一档，给行内留出上下呼吸。
/// Swatch side inside the custom row; one step smaller than presets so the row breathes.
const double _customSwatchSize = 20;

/// 自定义行的垂直内边距，与缩小后的色块共同决定行高。
/// Vertical padding of the custom row; with the smaller swatch it sets the row height.
const double _customRowPaddingV = 4;

/// 自定义行顶部与预置色块之间的间距。
/// Gap above the custom row, below the preset swatches.
const double _customRowTopGap = 10;

/// 自定义行内勾选图标尺寸。
/// Check icon size inside the custom row.
const double _customCheckIconSize = 14;

/// 预设颜色选项。
/// Preset color option.
class CColorOption {
  const CColorOption({
    required this.value,
    required this.color,
    required this.label,
  });

  final String value;
  final Color color;
  final String label;
}

/// 色板触发器 + 预设颜色弹层选择器。
/// Swatch trigger with preset color popover picker.
class CColorPicker extends StatelessWidget {
  const CColorPicker({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.customColor,
    this.onCustomChanged,
    this.customLabel = '自定义',
    this.customFallback,
    this.customDialogTitle,
    this.alignEnd = false,
  });

  final String value;
  final List<CColorOption> options;
  final ValueChanged<String> onChanged;
  final Color? customColor;
  final ValueChanged<Color>? onCustomChanged;

  final String customLabel;

  /// 自定义颜色未选定时的占位色板。
  /// Swatch shown before a custom color is picked.
  final Color? customFallback;

  /// 取色对话框标题；为空时取 [customLabel]。
  /// Picker dialog title; falls back to [customLabel] when null.
  final String? customDialogTitle;
  final bool alignEnd;

  Color get _activeColor {
    if (customColor != null) return customColor!;
    for (final opt in options) {
      if (opt.value == value) return opt.color;
    }
    return options.isNotEmpty ? options.first.color : Colors.transparent;
  }

  /// 收起弹层后打开取色对话框，确认时回传所选颜色。
  /// Close the popover, then open the picker dialog and report the picked color.
  ///
  /// [anchor] 必须取组件自身的 context：弹层收起后 overlay 内的 context 会失效。
  /// [anchor] must be the picker's own context; the overlay context dies with the popover.
  Future<void> _openCustomPicker(
    BuildContext anchor,
    VoidCallback close,
  ) async {
    final onCustomChanged = this.onCustomChanged;
    if (onCustomChanged == null) {
      return;
    }
    final initial = customColor ?? customFallback ?? _activeColor;
    close();
    final picked = await showCColorPickerDialog(
      anchor,
      initialColor: initial,
      title: customDialogTitle ?? customLabel,
    );
    if (picked != null) {
      onCustomChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;

    return CPopover(
      minWidth: 120,
      maxWidth: 220,
      padding: const EdgeInsets.all(12),
      alignEnd: alignEnd,
      triggerBuilder: (context, open, toggle) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radii.borderSm,
            splashFactory: InkRipple.splashFactory,
            splashColor: colors.ink.withValues(alpha: 0.16),
            highlightColor: Colors.transparent,
            hoverColor: colors.stateHover,
            onTap: toggle,
            child: SizedBox(
              width: 24,
              height: 24,
              child: Center(
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _activeColor,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      contentBuilder: (_, close) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: _presetSwatchGap,
              runSpacing: _presetSwatchGap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final opt in options)
                  GestureDetector(
                    onTap: () {
                      onChanged(opt.value);
                      close();
                    },
                    child: CTooltip(
                      message: opt.label,
                      child: Container(
                        width: _presetSwatchSize,
                        height: _presetSwatchSize,
                        decoration: BoxDecoration(
                          color: opt.color,
                          borderRadius: radii.borderSm,
                        ),
                        child: (customColor == null && opt.value == value)
                            ? Icon(
                                Icons.check,
                                size: _customCheckIconSize,
                                color: colors.onBrand,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            if (onCustomChanged != null)
              Padding(
                padding: const EdgeInsets.only(top: _customRowTopGap),
                child: _CustomColorEntry(
                  label: customLabel,
                  color: customColor,
                  fallback: customFallback ?? _activeColor,
                  onPickSwatch: (color) {
                    onCustomChanged!(color);
                    close();
                  },
                  onOpenWheel: () => _openCustomPicker(context, close),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 「自定义」入口：收起时只有标签与当前色块，展开后是补充色板与取色入口。
/// Custom entry: label plus current swatch when collapsed; an extra swatch
/// grid and a wheel entry when expanded.
class _CustomColorEntry extends StatefulWidget {
  const _CustomColorEntry({
    required this.label,
    required this.color,
    required this.fallback,
    required this.onPickSwatch,
    required this.onOpenWheel,
  });

  final String label;
  final Color? color;
  final Color fallback;

  /// 选中补充色板中的颜色。
  /// Picks a color from the extra swatch grid.
  final ValueChanged<Color> onPickSwatch;

  /// 打开取色对话框。
  /// Opens the wheel dialog.
  final VoidCallback onOpenWheel;

  @override
  State<_CustomColorEntry> createState() => _CustomColorEntryState();
}

class _CustomColorEntryState extends State<_CustomColorEntry> {
  bool _hovered = false;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final active = widget.color != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) {
            if (mounted) {
              setState(() => _hovered = true);
            }
          },
          onExit: (_) {
            if (mounted) {
              setState(() => _hovered = false);
            }
          },
          child: AnimatedContainer(
            duration: motion.micro,
            curve: motion.ease,
            decoration: BoxDecoration(
              color: _hovered ? colors.stateHover : Colors.transparent,
              borderRadius: radii.borderSm,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: radii.borderSm,
                splashColor: colors.ink.withValues(alpha: 0.12),
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                onTap: () => setState(() => _expanded = !_expanded),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: sp.sp2,
                    vertical: _customRowPaddingV,
                  ),
                  child: Row(
                    children: [
                      Text(
                        widget.label,
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                      const Spacer(),
                      Container(
                        width: _customSwatchSize,
                        height: _customSwatchSize,
                        decoration: BoxDecoration(
                          color: widget.color ?? widget.fallback,
                          borderRadius: radii.borderSm,
                        ),
                        child: active
                            ? Icon(
                                Icons.check,
                                size: _customCheckIconSize,
                                color: colors.onBrand,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_expanded) ...[
          SizedBox(height: sp.sp2),
          // 与入口行的左右留白对齐，展开的色块不贴弹层面板边。
          // Match the entry row's side padding so expanded swatches keep clear of the panel edge.
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sp.sp2),
            child: Wrap(
              spacing: _presetSwatchGap,
              runSpacing: _presetSwatchGap,
              children: [
                for (final swatch in _extraSwatches)
                  GestureDetector(
                    onTap: () => widget.onPickSwatch(swatch),
                    child: Container(
                      width: _customSwatchSize,
                      height: _customSwatchSize,
                      decoration: BoxDecoration(
                        color: swatch,
                        borderRadius: radii.borderSm,
                      ),
                    ),
                  ),
                _WheelEntry(
                  tooltip: widget.label,
                  size: _customSwatchSize,
                  onTap: widget.onOpenWheel,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// 补充色板：预设色档之外更细的一档颜色。
/// Extra swatches beyond the preset tones.
const List<Color> _extraSwatches = [
  Color(0xFFE5484D),
  Color(0xFFE58A48),
  Color(0xFFE5C048),
  Color(0xFF8BC34A),
  Color(0xFF26A69A),
  Color(0xFF42A5F5),
  Color(0xFF5C6BC0),
  Color(0xFF8B7FF0),
  Color(0xFFAB47BC),
  Color(0xFF795548),
  Color(0xFF607D8B),
  Color(0xFF37474F),
];

/// 取色入口：彩虹渐变方块加取色图标，点开系统无关的自绘取色面板。
/// Wheel entry: a rainbow tile with an eyedropper icon that opens the wheel.
class _WheelEntry extends StatefulWidget {
  const _WheelEntry({
    required this.tooltip,
    required this.size,
    required this.onTap,
  });

  final String tooltip;

  /// 方块边长，与同行的补充色块保持一致。
  /// Tile side length, kept in step with the sibling swatches.
  final double size;
  final VoidCallback onTap;

  @override
  State<_WheelEntry> createState() => _WheelEntryState();
}

class _WheelEntryState extends State<_WheelEntry> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final motion = context.cMotion;
    final size = widget.size;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        if (mounted) {
          setState(() => _hovered = true);
        }
      },
      onExit: (_) {
        if (mounted) {
          setState(() => _hovered = false);
        }
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: CTooltip(
          message: widget.tooltip,
          child: AnimatedScale(
            duration: motion.micro,
            curve: motion.ease,
            scale: _hovered ? 1.08 : 1,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                borderRadius: radii.borderSm,
                gradient: const SweepGradient(
                  colors: [
                    Color(0xFFE5484D),
                    Color(0xFFE5C048),
                    Color(0xFF8BC34A),
                    Color(0xFF26A69A),
                    Color(0xFF42A5F5),
                    Color(0xFFAB47BC),
                    Color(0xFFE5484D),
                  ],
                ),
              ),
              child: Icon(
                Icons.colorize,
                size: size * _wheelIconRatio,
                color: colors.onBrand,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 取色入口图标相对方块边长的比例。
/// Eyedropper icon size as a fraction of the tile side.
const double _wheelIconRatio = 0.55;
