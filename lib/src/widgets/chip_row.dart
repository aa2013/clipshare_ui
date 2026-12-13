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

    final row = SingleChildScrollView(
      key: _viewportKey,
      controller: _controller,
      scrollDirection: Axis.horizontal,
      padding:
          widget.padding ??
          EdgeInsets.symmetric(horizontal: sp.sp4, vertical: sp.sp1),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(width: sp.sp2),
            CChip(
              key: _chipKeys.putIfAbsent(items[i].key, () => GlobalKey()),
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
