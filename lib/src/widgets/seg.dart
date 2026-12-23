import 'package:flutter/rendering.dart';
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

  /// 占满父级可用宽度，条目优先保留内容自然宽度并均分剩余宽度，内容居中；父级需提供有界宽度。
  /// Fills the available width, keeps each item's natural content width and splits the
  /// leftover evenly with centered content; the parent must provide a bounded width.
  final bool stretch;

  @override
  State<CSeg> createState() => _CSegState();
}

class _CSegState extends State<CSeg> {
  late List<GlobalKey> _keys;
  final _scrollController = ScrollController();

  /// 滚动视口 key，用于把条目坐标换算到视口坐标。
  /// Scroll viewport key used to convert item coordinates into viewport space.
  final _viewportKey = GlobalKey();

  /// 内容层 key，指示块相对滚动内容定位，滚动时不随之偏移。
  /// Content key; the indicator is positioned in scroll-content space so scrolling
  /// does not shift it.
  final _contentKey = GlobalKey();
  double _thumbLeft = 0;
  double _thumbWidth = 0;
  bool _hasLayout = false;
  bool _animateThumb = false;

  @override
  void initState() {
    super.initState();
    _keys = List.generate(widget.options.length, (_) => GlobalKey());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureThumb(false);
      _revealIndex(widget.selectedIndex);
    });
  }

  @override
  void didUpdateWidget(covariant CSeg oldWidget) {
    super.didUpdateWidget(oldWidget);
    final optionsChanged = oldWidget.options.length != widget.options.length;
    if (optionsChanged) {
      _keys = List.generate(widget.options.length, (_) => GlobalKey());
      _hasLayout = false;
    }
    final selectionChanged = oldWidget.selectedIndex != widget.selectedIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureThumb(selectionChanged);
      if (selectionChanged || optionsChanged) {
        _revealIndex(widget.selectedIndex);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 测量选中条目在内容层的范围，避免内容变化时重复提交相同位置。
  /// Measures the selected item in content space, skipping redundant updates when unchanged.
  void _measureThumb(bool animate) {
    if (!mounted ||
        widget.selectedIndex < 0 ||
        widget.selectedIndex >= _keys.length) {
      return;
    }
    final targetContext = _keys[widget.selectedIndex].currentContext;
    final contentBox = _contentKey.currentContext?.findRenderObject() as RenderBox?;
    final targetBox = targetContext?.findRenderObject() as RenderBox?;
    if (contentBox == null || targetBox == null || !targetBox.hasSize) {
      return;
    }

    final offset = targetBox.localToGlobal(Offset.zero, ancestor: contentBox);
    final samePosition = _hasLayout && (offset.dx - _thumbLeft).abs() < 0.01;
    final sameWidth = _hasLayout && (targetBox.size.width - _thumbWidth).abs() < 0.01;
    if (samePosition && sameWidth && _animateThumb == animate) {
      return;
    }
    setState(() {
      _thumbLeft = offset.dx;
      _thumbWidth = targetBox.size.width;
      _hasLayout = true;
      _animateThumb = animate;
    });
  }

  /// 把指定条目滚入完整视野：仅在条目被视口裁切时做最小滚动。
  /// Scrolls the given item fully into view, moving only as far as needed.
  void _revealIndex(int index) {
    if (!mounted || index < 0 || index >= _keys.length) {
      return;
    }
    if (!_scrollController.hasClients) {
      return;
    }
    final position = _scrollController.position;
    // 内容未溢出时不滚动。
    // Nothing scrolls while the content fits the viewport.
    if (position.maxScrollExtent <= 0) {
      return;
    }
    final viewportBox = _viewportKey.currentContext?.findRenderObject() as RenderBox?;
    final itemBox = _keys[index].currentContext?.findRenderObject() as RenderBox?;
    if (viewportBox == null || itemBox == null || !viewportBox.hasSize || !itemBox.hasSize) {
      return;
    }

    final offset = itemBox.localToGlobal(Offset.zero, ancestor: viewportBox);
    final itemLeft = offset.dx;
    final itemRight = itemLeft + itemBox.size.width;
    final viewportWidth = position.viewportDimension;
    var target = position.pixels;
    if (itemLeft < 0) {
      target = position.pixels + itemLeft;
    } else if (itemRight > viewportWidth) {
      target = position.pixels + (itemRight - viewportWidth);
    } else {
      return;
    }
    final clamped = target.clamp(position.minScrollExtent, position.maxScrollExtent);
    if ((clamped - position.pixels).abs() < 0.5) {
      return;
    }
    final motion = context.cMotion;
    _scrollController.animateTo(clamped, duration: motion.microLg, curve: motion.ease);
  }

  /// 布局完成后把指定条目滚入完整视野。
  /// Scrolls the given item into view after layout completes.
  void _scheduleReveal(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealIndex(index));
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
    final gap = widget.tabs ? sp.sp1 : 2.0;

    Widget buildItem(int index) {
      return _SegItem(
        key: _keys[index],
        selected: index == widget.selectedIndex,
        tabs: widget.tabs,
        disabled: widget.disabled,
        stretch: widget.stretch,
        onTap: () {
          widget.onChanged(index);
          _scheduleReveal(index);
        },
        child: widget.options[index],
      );
    }

    return Container(
      width: widget.stretch ? double.infinity : null,
      padding: padding,
      decoration: widget.tabs
          ? null
          : BoxDecoration(color: colors.surface2, borderRadius: radii.borderMd),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // 视口宽度用于 stretch 分配剩余空间；无界时按内容自然宽度排布。
          // Viewport width drives stretch space sharing; unbounded width falls back to natural item widths.
          final availableWidth = constraints.hasBoundedWidth ? constraints.maxWidth : double.infinity;
          return ClipRRect(
            // 滚动裁切按容器内缘圆角，避免内容滑到圆角外。
            // Clip scrolling to the inner radius so content never paints outside the rounded corners.
            borderRadius: widget.tabs ? radii.borderMd : radii.borderSm,
            child: SingleChildScrollView(
              key: _viewportKey,
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              child: Stack(
                key: _contentKey,
                children: [
                  if (_hasLayout)
                    AnimatedPositioned(
                      duration: _animateThumb ? motion.indicator : Duration.zero,
                      curve: motion.ease,
                      left: _thumbLeft,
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
                  _SegRow(
                    gap: gap,
                    stretch: widget.stretch,
                    availableWidth: availableWidth,
                    children: [
                      for (var i = 0; i < widget.options.length; i++) buildItem(i),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 页签行：先量出各条目的自然宽度，再决定是否均分剩余宽度；溢出时保持自然宽度交由外层滚动。
/// Segmented row: measures each item's natural width first, then decides whether to split
/// leftover space; overflowing content keeps natural widths for the outer scroll view.
class _SegRow extends MultiChildRenderObjectWidget {
  const _SegRow({
    required this.gap,
    required this.stretch,
    required this.availableWidth,
    required super.children,
  });

  final double gap;
  final bool stretch;
  final double availableWidth;

  @override
  _RenderSegRow createRenderObject(BuildContext context) {
    return _RenderSegRow(gap, stretch, availableWidth);
  }

  @override
  void updateRenderObject(BuildContext context, _RenderSegRow renderObject) {
    renderObject
      ..gap = gap
      ..stretch = stretch
      ..availableWidth = availableWidth;
  }
}

class _SegRowParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderSegRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SegRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SegRowParentData> {
  _RenderSegRow(this._gap, this._stretch, this._availableWidth);

  double _gap;

  set gap(double value) {
    if (value == _gap) {
      return;
    }
    _gap = value;
    markNeedsLayout();
  }

  bool _stretch;

  set stretch(bool value) {
    if (value == _stretch) {
      return;
    }
    _stretch = value;
    markNeedsLayout();
  }

  double _availableWidth;

  set availableWidth(double value) {
    if (value == _availableWidth) {
      return;
    }
    _availableWidth = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SegRowParentData) {
      child.parentData = _SegRowParentData();
    }
  }

  /// 把可用宽度按“不低于自然宽度、其余等分”的方式分配给各项。
  /// Distributes the available width so each item keeps at least its natural
  /// width while the remaining space is shared evenly.
  static void _distribute(List<double> naturals, double target, List<double> widths) {
    final fixed = List<bool>.filled(naturals.length, false);
    var budget = target;
    var remainingCount = naturals.length;
    while (true) {
      final share = budget / remainingCount;
      var changed = false;
      for (var i = 0; i < naturals.length; i++) {
        final natural = naturals[i];
        if (fixed[i] || natural <= share) {
          continue;
        }
        fixed[i] = true;
        widths[i] = natural;
        budget -= natural;
        remainingCount--;
        changed = true;
      }
      if (!changed) {
        for (var i = 0; i < widths.length; i++) {
          if (!fixed[i]) {
            widths[i] = share;
          }
        }
        return;
      }
    }
  }

  @override
  void performLayout() {
    final children = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      children.add(child);
      child = (child.parentData! as _SegRowParentData).nextSibling;
    }
    final count = children.length;
    if (count == 0) {
      size = constraints.smallest;
      return;
    }
    final gapTotal = _gap * (count - 1);
    // 先以无界宽度量出自然尺寸，再按分配结果收紧条目宽度与统一高度。
    // Measure natural sizes at unbounded width, then tighten item widths and the shared height.
    final measureConstraints = BoxConstraints(maxHeight: constraints.maxHeight);
    final naturals = List<double>.filled(count, 0);
    var maxHeight = 0.0;
    for (var i = 0; i < count; i++) {
      final child = children[i];
      child.layout(measureConstraints, parentUsesSize: true);
      naturals[i] = child.size.width;
      if (child.size.height > maxHeight) {
        maxHeight = child.size.height;
      }
    }

    final naturalTotal = naturals.fold<double>(0, (sum, width) => sum + width) + gapTotal;
    final widths = List<double>.from(naturals);
    double totalWidth;
    if (_stretch && _availableWidth.isFinite && naturalTotal < _availableWidth) {
      _distribute(naturals, _availableWidth - gapTotal, widths);
      totalWidth = _availableWidth;
    } else {
      totalWidth = naturalTotal;
    }

    final rowHeight = constraints.constrainHeight(maxHeight);
    var x = 0.0;
    for (var i = 0; i < count; i++) {
      final child = children[i];
      child.layout(
        BoxConstraints.tightFor(width: widths[i], height: rowHeight),
        parentUsesSize: true,
      );
      final parentData = child.parentData! as _SegRowParentData;
      parentData.offset = Offset(x, 0);
      x += widths[i] + _gap;
    }
    size = constraints.constrain(Size(totalWidth, rowHeight));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    return defaultHitTestChildren(result, position: position);
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var total = 0.0;
    var count = 0;
    var child = firstChild;
    while (child != null) {
      total += child.getMinIntrinsicWidth(height);
      count++;
      child = (child.parentData! as _SegRowParentData).nextSibling;
    }
    return total + _gap * (count > 1 ? count - 1 : 0);
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    var total = 0.0;
    var count = 0;
    var child = firstChild;
    while (child != null) {
      total += child.getMaxIntrinsicWidth(height);
      count++;
      child = (child.parentData! as _SegRowParentData).nextSibling;
    }
    return total + _gap * (count > 1 ? count - 1 : 0);
  }

  @override
  double computeMinIntrinsicHeight(double width) {
    var maxHeight = 0.0;
    var child = firstChild;
    while (child != null) {
      final height = child.getMinIntrinsicHeight(width);
      if (height > maxHeight) {
        maxHeight = height;
      }
      child = (child.parentData! as _SegRowParentData).nextSibling;
    }
    return maxHeight;
  }

  @override
  double computeMaxIntrinsicHeight(double width) {
    var maxHeight = 0.0;
    var child = firstChild;
    while (child != null) {
      final height = child.getMaxIntrinsicHeight(width);
      if (height > maxHeight) {
        maxHeight = height;
      }
      child = (child.parentData! as _SegRowParentData).nextSibling;
    }
    return maxHeight;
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
          // 条目高度取最高项，内容需在两轴上都收缩后居中。
          // Items share the tallest height, so the content must shrink-wrap on both axes before centering.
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