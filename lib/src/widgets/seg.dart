import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// 带滑动指示块的分段控件或页签栏。
/// Segmented control or tab bar with a sliding indicator.
class CSeg extends StatefulWidget {
  const CSeg({
    super.key,
    required this.selectedIndex,
    required this.options,
    required this.onChanged,
    this.tabs = false,
    this.disabled = false,
  });

  /// 字符串选项的便捷构造：每个文案包装为无样式 Text，由条目统一着色。
  /// Convenience constructor for string options: wraps each label in an unstyled Text so items apply the shared color.
  factory CSeg.fromStrings({
    Key? key,
    required int selectedIndex,
    required List<String> options,
    required ValueChanged<int> onChanged,
    bool tabs = false,
    bool disabled = false,
  }) {
    return CSeg(
      key: key,
      selectedIndex: selectedIndex,
      options: options.map((label) => Text(label)).toList(),
      onChanged: onChanged,
      tabs: tabs,
      disabled: disabled,
    );
  }

  final int selectedIndex;

  /// 选项内容支持任意 Widget；字符串选项用 [CSeg.fromStrings] 构造。
  /// Options accept arbitrary widgets; build string options with [CSeg.fromStrings].
  final List<Widget> options;
  final ValueChanged<int> onChanged;
  final bool tabs;
  final bool disabled;

  @override
  State<CSeg> createState() => _CSegState();
}

class _CSegState extends State<CSeg> {
  late List<GlobalKey> _keys;
  double _thumbLeft = 0;
  double _thumbWidth = 0;
  bool _hasLayout = false;
  bool _animateThumb = false;

  @override
  void initState() {
    super.initState();
    _keys = List.generate(widget.options.length, (_) => GlobalKey());
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureThumb(false));
  }

  @override
  void didUpdateWidget(covariant CSeg oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.options.length != widget.options.length) {
      _keys = List.generate(widget.options.length, (_) => GlobalKey());
      _hasLayout = false;
    }
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _measureThumb(oldWidget.selectedIndex != widget.selectedIndex),
    );
  }

  void _measureThumb(bool animate) {
    if (!mounted ||
        widget.selectedIndex < 0 ||
        widget.selectedIndex >= _keys.length) {
      return;
    }
    final targetContext = _keys[widget.selectedIndex].currentContext;
    final containerBox = context.findRenderObject() as RenderBox?;
    final targetBox = targetContext?.findRenderObject() as RenderBox?;
    if (containerBox == null || targetBox == null || !targetBox.hasSize) return;

    final offset = targetBox.localToGlobal(Offset.zero, ancestor: containerBox);
    setState(() {
      _thumbLeft = offset.dx;
      _thumbWidth = targetBox.size.width;
      _hasLayout = true;
      _animateThumb = animate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;

    final padding = widget.tabs ? EdgeInsets.zero : const EdgeInsets.all(2);
    final thumbTop = widget.tabs ? 0.0 : 2.0;
    final thumbBottom = widget.tabs ? 0.0 : 2.0;
    final thumbRadius = widget.tabs ? radii.borderMd : radii.borderSm;
    final thumbColor = widget.tabs ? colors.brandSoft : colors.surface;

    return Container(
      padding: padding,
      decoration: widget.tabs
          ? null
          : BoxDecoration(color: colors.surface2, borderRadius: radii.borderMd),
      child: Stack(
        children: [
          if (_hasLayout)
            AnimatedPositioned(
              duration: _animateThumb ? motion.indicator : Duration.zero,
              curve: motion.ease,
              left: _thumbLeft - (widget.tabs ? 0 : 2),
              top: thumbTop,
              bottom: thumbBottom,
              width: _thumbWidth,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: thumbColor,
                    borderRadius: thumbRadius,
                  ),
                ),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.options.length; i++) ...[
                if (i > 0) SizedBox(width: widget.tabs ? sp.sp1 : 2),
                _SegItem(
                  key: _keys[i],
                  selected: i == widget.selectedIndex,
                  tabs: widget.tabs,
                  disabled: widget.disabled,
                  onTap: () => widget.onChanged(i),
                  child: widget.options[i],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SegItem extends StatefulWidget {
  const _SegItem({
    super.key,
    required this.child,
    required this.selected,
    required this.tabs,
    required this.disabled,
    required this.onTap,
  });

  final Widget child;
  final bool selected;
  final bool tabs;
  final bool disabled;
  final VoidCallback onTap;

  @override
  State<_SegItem> createState() => _SegItemState();
}

class _SegItemState extends State<_SegItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;

    final fgColor = widget.disabled
        ? colors.faint
        : widget.selected
        ? (widget.tabs ? colors.brandSoftInk : colors.ink)
        : widget.tabs
        ? (_hovered ? colors.ink : colors.muted)
        : colors.ink2;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: widget.tabs ? radii.borderMd : radii.borderSm,
        splashColor: widget.disabled
            ? Colors.transparent
            : fgColor.withValues(alpha: 0.14),
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onHover: widget.disabled
            ? null
            : (value) { if (mounted) setState(() => _hovered = value); },
        onTap: widget.disabled ? null : widget.onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp1),
          child: AnimatedDefaultTextStyle(
            duration: motion.micro,
            curve: motion.ease,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 13,
              fontWeight: widget.selected ? FontWeight.w500 : FontWeight.w400,
              color: fgColor,
            ),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: fgColor),
              duration: motion.micro,
              curve: motion.ease,
              builder: (context, animatedColor, child) {
                return IconTheme(
                  data: IconThemeData(color: animatedColor),
                  child: child!,
                );
              },
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
