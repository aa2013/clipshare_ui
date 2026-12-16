import 'package:material_ui/material_ui.dart';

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
    this.stretch = false,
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
    bool stretch = false,
  }) {
    return CSeg(
      key: key,
      selectedIndex: selectedIndex,
      options: options.map((label) => Text(label)).toList(),
      onChanged: onChanged,
      tabs: tabs,
      disabled: disabled,
      stretch: stretch,
    );
  }

  final int selectedIndex;

  /// 选项内容支持任意 Widget；字符串选项用 [CSeg.fromStrings] 构造。
  /// Options accept arbitrary widgets; build string options with [CSeg.fromStrings].
  final List<Widget> options;
  final ValueChanged<int> onChanged;
  final bool tabs;
  final bool disabled;

  /// 占满父级可用宽度并均分各分段，内容居中；父级需提供有界宽度。
  /// Fills the available width and splits segments evenly with centered content; the parent must provide a bounded width.
  final bool stretch;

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
    final thumbRadius = widget.tabs ? radii.borderMd : radii.borderSm;
    final thumbColor = widget.tabs ? colors.brandSoft : colors.surface;

    Widget buildItem(int index) {
      return _SegItem(
        key: _keys[index],
        selected: index == widget.selectedIndex,
        tabs: widget.tabs,
        disabled: widget.disabled,
        stretch: widget.stretch,
        onTap: () => widget.onChanged(index),
        child: widget.options[index],
      );
    }

    return Container(
      width: widget.stretch ? double.infinity : null,
      padding: padding,
      decoration: widget.tabs
          ? null
          : BoxDecoration(color: colors.surface2, borderRadius: radii.borderMd),
      // 选项内容高度可能不同（如内嵌图标按钮）：统一拉伸到最高项，指示块才与条目重合。
      // Option contents may differ in height (e.g. embedded icon buttons): stretch all items to the tallest one so the indicator matches its segment.
      child: IntrinsicHeight(
        child: Stack(
          children: [
            if (_hasLayout)
              AnimatedPositioned(
                duration: _animateThumb ? motion.indicator : Duration.zero,
                curve: motion.ease,
                left: _thumbLeft - (widget.tabs ? 0 : 2),
                top: 0,
                bottom: 0,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: widget.stretch ? MainAxisSize.max : MainAxisSize.min,
              children: [
                for (var i = 0; i < widget.options.length; i++) ...[
                  if (i > 0) SizedBox(width: widget.tabs ? sp.sp1 : 2),
                  if (widget.stretch)
                    Expanded(child: buildItem(i))
                  else
                    buildItem(i),
                ],
              ],
            ),
          ],
        ),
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
    required this.stretch,
    required this.onTap,
  });

  final Widget child;
  final bool selected;
  final bool tabs;
  final bool disabled;
  final bool stretch;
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

    final content = AnimatedDefaultTextStyle(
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
    );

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
          // 拉伸模式下条目高度取最高项，内容需在两轴上都收缩后居中。
          // In stretched mode the item takes the tallest height, so the content must shrink-wrap on both axes before centering.
          child: Align(
            alignment: Alignment.center,
            widthFactor: 1,
            heightFactor: 1,
            child: content,
          ),
        ),
      ),
    );
  }
}
