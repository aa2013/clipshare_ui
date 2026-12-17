import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'chip.dart';

/// chip 行条目。
/// Chip row item.
class CChipRowItem {
  const CChipRowItem({required this.key, required this.label, this.color});

  final String key;
  final String label;
  final Color? color;
}

/// 横向滚动的单选 chip 行。
/// Horizontally scrollable single-select chip row.
class CChipRow extends StatefulWidget {
  const CChipRow({
    super.key,
    required this.items,
    required this.selectedKey,
    required this.onChanged,
    this.padding,
    this.chipPadding,
    this.chipBackgroundColor,
    this.chipBorderRadius,
    this.fadeExtent = 0,
    this.wholeItemViewport = false,
  });

  final List<CChipRowItem> items;
  final String selectedKey;
  final ValueChanged<String> onChanged;
  final EdgeInsetsGeometry? padding;

  /// chip 内容内边距；为空时沿用 CChip 默认间距。
  /// Chip content padding; defaults to the CChip spacing.
  final EdgeInsetsGeometry? chipPadding;

  /// 非选中 chip 的统一底色；为空时沿用 CChip 默认底色。
  /// Shared background for unselected chips; defaults to the CChip style.
  final Color? chipBackgroundColor;

  /// chip 圆角；为空时沿用 CChip 默认圆角。
  /// Chip radius; defaults to the CChip radius.
  final BorderRadius? chipBorderRadius;

  /// 两端渐隐宽度；为 0 时不启用。
  /// Edge fade extent; disabled when 0.
  final double fadeExtent;

  /// 条目溢出时是否把视口宽度收缩到完整 chip 边界（向下取整）。
  /// 被裁切部分不超过 [fadeExtent] 视为落在渐隐带内，保持原宽度。
  /// Whether the viewport shrinks to a whole-chip boundary when items overflow,
  /// rounding down to whole chips. Clipping no wider than [fadeExtent] lies in
  /// the edge fade and keeps the full width.
  final bool wholeItemViewport;

  @override
  State<CChipRow> createState() => _CChipRowState();
}

class _CChipRowState extends State<CChipRow> {
  final _controller = ScrollController();

  /// 滚动视口 key，用于把 chip 坐标换算到视口坐标。
  /// Viewport key used to convert chip coordinates into viewport space.
  final _viewportKey = GlobalKey();

  /// 按条目 key 复用的 chip key，用于定位选中项。
  /// Per-item chip keys, reused across builds to locate the selected chip.
  final _chipKeys = <String, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    // 首帧后同样校正一次：初始筛选可能落在被裁切的位置。
    // Also adjust after the first frame: the initial selection may be clipped.
    _scheduleRevealSelected();
  }

  @override
  void didUpdateWidget(CChipRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedKey != widget.selectedKey) {
      _scheduleRevealSelected();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 布局完成后滚动，让选中 chip 完整露出。
  /// Scroll after layout so the selected chip is fully visible.
  void _scheduleRevealSelected() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _revealSelected());
  }

  /// 选中项在两端渐隐区内或被裁切时，把滚动位置调整到刚好完整可见。
  /// Scrolls the selected chip just enough to keep it out of the edge fades.
  void _revealSelected() {
    if (!mounted || !_controller.hasClients) {
      return;
    }
    final viewportObject = _viewportKey.currentContext?.findRenderObject();
    final chipObject = _chipKeys[widget.selectedKey]?.currentContext
        ?.findRenderObject();
    if (viewportObject is! RenderBox || chipObject is! RenderBox) {
      return;
    }
    if (!viewportObject.hasSize || !chipObject.hasSize) {
      return;
    }

    final position = _controller.position;
    final chipOffset = chipObject.localToGlobal(
      Offset.zero,
      ancestor: viewportObject,
    );
    final chipLeft = chipOffset.dx;
    final chipRight = chipLeft + chipObject.size.width;
    final viewportWidth = position.viewportDimension;
    // 留出渐隐宽度，避免选中项贴着渐隐区边缘发虚。
    final margin = widget.fadeExtent;

    var target = position.pixels;
    if (chipLeft < margin) {
      target = position.pixels - (margin - chipLeft);
    } else if (chipRight > viewportWidth - margin) {
      target = position.pixels + (chipRight - (viewportWidth - margin));
    } else {
      return;
    }
    final clamped = target.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((clamped - position.pixels).abs() < 0.5) {
      return;
    }
    final motion = context.cMotion;
    _controller.animateTo(clamped, duration: motion.microLg, curve: motion.ease);
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final radii = context.cRadii;
    final items = widget.items;
    final resolvedPadding =
        widget.padding ??
        EdgeInsets.symmetric(horizontal: sp.sp4, vertical: sp.sp1);
    final chipKeys = [
      for (final item in items)
        _chipKeys.putIfAbsent(item.key, () => GlobalKey()),
    ];

    Widget row = SingleChildScrollView(
      key: _viewportKey,
      controller: _controller,
      scrollDirection: Axis.horizontal,
      padding: resolvedPadding,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: sp.sp2),
            CChip(
              key: chipKeys[i],
              label: items[i].label,
              selected: items[i].key == widget.selectedKey,
              padding: widget.chipPadding,
              backgroundColor: widget.chipBackgroundColor,
              borderRadius: widget.chipBorderRadius,
              leading: items[i].color != null
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: items[i].color,
                        borderRadius: radii.borderSm,
                      ),
                    )
                  : null,
              onTap: () => widget.onChanged(items[i].key),
            ),
          ],
        ],
      ),
    );
    // 整项视口按 LTR 排布计算 chip 边界，RTL 下保持原有滚动宽度。
    // Whole-item viewport measures chip bounds in LTR layout only.
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    if (widget.wholeItemViewport && direction == TextDirection.ltr) {
      row = _WholeItemViewport(
        chipKeys: chipKeys,
        leftPadding: resolvedPadding.resolve(direction).left,
        minClip: widget.fadeExtent,
        child: row,
      );
    }
    if (widget.fadeExtent <= 0) {
      return row;
    }
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) {
        // 渐隐占满两侧时最多各占一半，避免 stop 越界。
        // Fades never exceed half of the viewport so stops stay in range.
        final stop = (widget.fadeExtent / bounds.width).clamp(0.0, 0.5);
        return LinearGradient(
          colors: const [
            Colors.transparent,
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0, stop, 1 - stop, 1],
        ).createShader(bounds);
      },
      child: row,
    );
  }
}

/// 把横向滚动视口宽度收敛到完整 chip 边界。
/// Shrinks the horizontal viewport width to a whole-chip boundary.
class _WholeItemViewport extends SingleChildRenderObjectWidget {
  const _WholeItemViewport({
    required this.chipKeys,
    required this.leftPadding,
    required this.minClip,
    required Widget child,
  }) : super(child: child);

  /// 按行内顺序排列的 chip key，用于读取各自宽度与行内偏移。
  /// Chip keys in row order, used to read each chip's width and row offset.
  final List<GlobalKey> chipKeys;

  /// chip 行内容相对滚动视口左缘的偏移。
  /// Offset of the chip row content from the viewport's left edge.
  final double leftPadding;

  /// 允许的裁切宽度：被裁部分不超过该值时保持原视口宽度。
  /// Tolerated clip width; the full viewport width is kept below it.
  final double minClip;

  @override
  _RenderWholeItemViewport createRenderObject(BuildContext context) {
    return _RenderWholeItemViewport(
      chipKeys: chipKeys,
      leftPadding: leftPadding,
      minClip: minClip,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWholeItemViewport renderObject,
  ) {
    renderObject
      ..chipKeys = chipKeys
      ..leftPadding = leftPadding
      ..minClip = minClip;
  }
}

/// 布局时按 chip 实际宽度向下取整视口宽度的代理盒。
/// Proxy box that rounds the viewport width down to whole chips at layout time.
class _RenderWholeItemViewport extends RenderProxyBox {
  _RenderWholeItemViewport({
    required this._chipKeys,
    required this._leftPadding,
    required this._minClip,
  });
  List<GlobalKey> _chipKeys;
  double _leftPadding;
  double _minClip;

  set chipKeys(List<GlobalKey> value) {
    if (_listEquals(value, _chipKeys)) {
      return;
    }
    _chipKeys = value;
    markNeedsLayout();
  }

  set leftPadding(double value) {
    if (value == _leftPadding) {
      return;
    }
    _leftPadding = value;
    markNeedsLayout();
  }

  set minClip(double value) {
    if (value == _minClip) {
      return;
    }
    _minClip = value;
    markNeedsLayout();
  }

  /// 逐项比较 key 列表，避免每次重建都触发重新布局。
  /// Compares keys element-wise so rebuilds with the same items do not relayout.
  static bool _listEquals(List<GlobalKey> a, List<GlobalKey> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) {
        return false;
      }
    }
    return true;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    // 先按可用宽度布局，读出 chip 宽度与偏移后再决定是否收紧。
    // Lay out at the available width first to read chip widths and offsets.
    child.layout(constraints, parentUsesSize: true);
    final target = _resolveWholeWidth();
    if (target == null) {
      size = constraints.constrain(child.size);
      return;
    }
    child.layout(constraints.copyWith(maxWidth: target), parentUsesSize: true);
    size = constraints.constrain(child.size);
  }

  /// 最后一个完整 chip 的右边界（含右侧内边距）；无需或无法收紧时返回 null。
  /// Right boundary of the last whole chip (including trailing padding);
  /// returns null when no snap is needed or possible.
  double? _resolveWholeWidth() {
    final available = constraints.maxWidth;
    // 宽度不受约束时滚动视图直接随内容展开，不存在裁切。
    // An unbounded width lets the scroll view expand to its content.
    if (!available.isFinite) {
      return null;
    }
    double? wholeRight;
    double? clippedRight;
    for (final key in _chipKeys) {
      final chip = key.currentContext?.findRenderObject();
      if (chip is! RenderBox || !chip.hasSize) {
        return null;
      }
      final parentData = chip.parentData;
      if (parentData is! FlexParentData) {
        return null;
      }
      // 布局期不能跨层读子节点 size，按 chip 收到的约束重新干布局求宽度。
      // Descendant sizes are unreadable across this layout layer; dry layout
      // with the chip's own constraints yields the same width.
      final width = chip.getDryLayout(chip.constraints).width;
      final right = _leftPadding + parentData.offset.dx + width;
      final boundary = right + _leftPadding;
      if (boundary <= available) {
        wholeRight = boundary;
      } else {
        clippedRight ??= boundary;
      }
    }
    final whole = wholeRight;
    final clipped = clippedRight;
    // 内容放得下或首个 chip 都放不下：保持原宽度。
    // Content fits or even the first chip does not: keep the full width.
    if (whole == null || clipped == null) {
      return null;
    }
    // 仅差几个像素（落在渐隐带内）时保持原宽度，观感无差别。
    // A clip within the edge fade is visually negligible.
    if (clipped - available <= _minClip) {
      return null;
    }
    if (available - whole < 0.5 || whole < constraints.minWidth) {
      return null;
    }
    return whole;
  }
}
