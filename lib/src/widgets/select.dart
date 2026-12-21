import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/theme_context.dart';
import 'frame_drain.dart';
import 'glass_surface.dart';
import 'pop_transition.dart';
import 'row_tile.dart';
import 'transient_overlay.dart';

/// 选项描述项。
/// A select option descriptor.
class CSelectOption<T> {
  const CSelectOption({
    required this.value,
    required this.label,
    this.icon,
    this.disabled = false,
  });

  final T value;
  final String label;
  final Widget? icon;
  final bool disabled;
}

/// 文本触发下拉选择器，带毛玻璃菜单与左侧选中指示。
/// Text-trigger dropdown with a glass menu and left selection indicator.
class CSelect<T> extends StatefulWidget {
  const CSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.placeholder = '',
    this.disabled = false,
    this.emptyText = 'No options',
  });

  final T? value;
  final List<CSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final String placeholder;
  final bool disabled;
  final String emptyText;

  @override
  State<CSelect<T>> createState() => _CSelectState<T>();
}

class _CSelectState<T> extends State<CSelect<T>> {
  static const double _edge = 8.0;
  static const double _minPopWidth = 120.0;
  static const double _minPopHeight = 120.0;
  static const double _maxPopHeight = 280.0;
  static const double _panelPadding = 6.0;
  static const double _menuGap = 4.0;

  /// 菜单项图标槽宽度：同时容纳 16 图标与 20 自定义徽标，参与浮层宽度估算。
  /// Option icon slot width: fits both 16px icons and 20px custom badges, and feeds the width estimate.
  static const double _optionIconSlot = 20.0;

  final LayerLink _link = LayerLink();
  final GlobalKey _panelKey = GlobalKey();
  final FocusNode _focusNode = FocusNode(debugLabel: 'CSelect');
  final Map<int, GlobalKey> _rowKeys = {};

  OverlayEntry? _entry;
  CTransientOverlayHandle? _handle;
  int _active = -1;
  bool _hovered = false;
  bool _closing = false;

  bool get _open => _entry != null && !_closing;

  @override
  void initState() {
    super.initState();
    _focusNode.onKeyEvent = _onKey;
  }

  @override
  void didUpdateWidget(covariant CSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.options.length != oldWidget.options.length) {
      _rowKeys.clear();
      for (var i = 0; i < widget.options.length; i++) {
        _rowKeys[i] = GlobalKey();
      }
      if (_active >= widget.options.length) {
        _active = -1;
      }
    }
    if (_entry != null) {
      // 父级构建期间不能直接 markNeedsBuild，延后一帧刷新浮层内容。
      // Overlay content cannot be marked dirty during the parent build; refresh next frame.
      final entry = _entry!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (entry.mounted) {
          entry.markNeedsBuild();
        }
      });
    }
  }

  CSelectOption<T>? get _selectedOption {
    for (final option in widget.options) {
      if (option.value == widget.value) return option;
    }
    return null;
  }

  bool _pickable(int index) {
    if (index < 0 || index >= widget.options.length) return false;
    return !widget.options[index].disabled;
  }

  /// 从 [from] 起循环推进，跳过禁用项。
  /// Closed-loop step from [from], skipping disabled options.
  int _stepTo(int from, int step) {
    final total = widget.options.length;
    if (total == 0) return -1;
    final start = from < 0 ? (step > 0 ? -1 : 0) : from;
    for (var offset = 1; offset <= total; offset++) {
      final candidate = ((start + step * offset) % total + total) % total;
      if (_pickable(candidate)) return candidate;
    }
    return -1;
  }

  int get _firstPickable => _stepTo(-1, 1);
  int get _lastPickable => _stepTo(widget.options.length, -1);

  /// 键盘打开时的初始高亮项。
  /// Initial highlight when opened via keyboard.
  int get _initialActive {
    final index = widget.options.indexWhere(
      (option) => option.value == widget.value,
    );
    return _pickable(index) ? index : _firstPickable;
  }

  void _toggle() {
    if (widget.disabled) return;
    _focusNode.requestFocus();
    if (_open) {
      _close();
    } else {
      _openMenu(keyboard: false);
    }
  }

  void _openMenu({required bool keyboard}) {
    if (_closing) _finalizeClose();
    if (_entry != null) return;
    final overlay = Overlay.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final triggerWidth = box?.size.width ?? 120;
    final triggerOrigin = box?.localToGlobal(Offset.zero) ?? Offset.zero;
    final triggerTop = triggerOrigin.dy;
    final triggerBottom = triggerTop + (box?.size.height ?? 32);
    _rowKeys.clear();
    for (var i = 0; i < widget.options.length; i++) {
      _rowKeys[i] = GlobalKey();
    }
    setState(() => _active = keyboard ? _initialActive : -1);

    _entry = OverlayEntry(
      builder: (ctx) {
        final colors = ctx.appColors;
        final radii = ctx.cRadii;
        final shadows = ctx.cShadows;
        final sp = ctx.cSpacings;
        final motion = ctx.cMotion;
        final painter = TextPainter(
          textDirection: Directionality.of(ctx),
          textScaler: MediaQuery.textScalerOf(ctx),
        );
        final textStyle = Theme.of(ctx).textTheme.bodyMedium!
            .copyWith(fontSize: 13);
        // 最宽一行的内容宽度：标签加图标槽，需与 _SelectOptionRow 的布局保持一致。
        // Widest row content: label plus icon slot, kept in sync with the layout in _SelectOptionRow.
        var rowWidth = 0.0;
        for (final option in widget.options) {
          painter.text = TextSpan(
            text: option.label,
            style: textStyle.copyWith(
              fontWeight: option.value == widget.value
                  ? FontWeight.w500
                  : FontWeight.w400,
            ),
          );
          painter.layout();
          final iconWidth = option.icon == null
              ? 0.0
              : _optionIconSlot + sp.sp2;
          rowWidth = math.max(rowWidth, painter.width + iconWidth);
        }
        if (widget.options.isEmpty) {
          painter.text = TextSpan(text: widget.emptyText, style: textStyle);
          painter.layout();
          rowWidth = painter.width;
        }
        painter.dispose();
        final contentWidth = rowWidth + sp.sp4 + sp.sp2 + _panelPadding * 2;

        // 浮层在 Overlay 空间排布；外层布局（如标题栏）可能偏移 Overlay，统一换算到 Overlay 坐标。
        // The overlay lays out in Overlay space; outer layout (e.g. a title bar) may offset it, so convert.
        final overlayBox = overlay.context.findRenderObject() as RenderBox?;
        final viewport = overlayBox?.size ?? MediaQuery.sizeOf(ctx);
        final triggerBox = context.findRenderObject() as RenderBox?;
        final triggerRect = triggerBox != null && overlayBox != null
            ? MatrixUtils.transformRect(
                triggerBox.getTransformTo(overlayBox),
                Offset.zero & triggerBox.size,
              )
            : Rect.fromLTWH(
                triggerOrigin.dx,
                triggerOrigin.dy,
                triggerWidth,
                triggerBottom - triggerTop,
              );

        final maxMenuWidth = math.max(0.0, viewport.width - _edge * 2);
        final menuWidth = math.min(
          math.max(_minPopWidth, math.max(triggerRect.width, contentWidth)),
          maxMenuWidth,
        );
        // 优先与触发器左缘对齐；贴近屏幕右侧时整体左移，保证两端都在安全边距内。
        // Prefer left alignment with the trigger; shift left near the right edge so both sides stay inside.
        final preferredLeft = triggerRect.left;
        final left = preferredLeft.clamp(
          _edge,
          math.max(_edge, viewport.width - menuWidth - _edge),
        );

        final panelBox =
            _panelKey.currentContext?.findRenderObject() as RenderBox?;
        final panelHeight = panelBox != null && panelBox.hasSize
            ? panelBox.size.height
            : _maxPopHeight;
        final spaceBelow = viewport.height - triggerRect.bottom - _edge;
        final spaceAbove = triggerRect.top - _edge;
        final flip =
            spaceBelow < math.min(panelHeight, _minPopHeight) &&
            spaceAbove > spaceBelow;
        final maxHeight = math.min(
          _maxPopHeight,
          math.max(0.0, flip ? spaceAbove : spaceBelow),
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _close,
              ),
            ),
            CompositedTransformFollower(
              link: _link,
              showWhenUnlinked: false,
              targetAnchor: flip ? Alignment.topLeft : Alignment.bottomLeft,
              followerAnchor: flip ? Alignment.bottomLeft : Alignment.topLeft,
              offset: Offset(
                left - preferredLeft,
                flip ? -_menuGap : _menuGap,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: menuWidth,
                    maxWidth: menuWidth,
                    maxHeight: maxHeight,
                  ),
                  child: CPopTransition(
                    open: !_closing,
                    enter: CPopSpec(
                      duration: motion.trans,
                      curve: motion.ease,
                      offset: const Offset(0, -4),
                      scale: 0.98,
                      alignment: Alignment.topCenter,
                    ),
                    exit: CPopSpec(
                      duration: motion.micro,
                      curve: motion.ease,
                      offset: const Offset(0, -4),
                      scale: 0.98,
                      alignment: Alignment.topCenter,
                    ),
                    onExited: _finalizeClose,
                    child: CGlassSurface(
                      key: _panelKey,
                      borderRadius: radii.borderMd,
                      boxShadow: shadows.pop,
                      padding: const EdgeInsets.all(_panelPadding),
                      child: widget.options.isEmpty
                          ? Padding(
                              padding: EdgeInsets.all(sp.sp3),
                              child: Text(
                                widget.emptyText,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colors.faint,
                                ),
                              ),
                            )
                          : SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var index = 0; index < widget.options.length; index++)
                                    _SelectOptionRow<T>(
                                      key: _rowKeys[index],
                                      option: widget.options[index],
                                      active: index == _active,
                                      selected: widget.options[index].value == widget.value,
                                      onHover: () => _hoverIndex(index),
                                      onTap: () => _pickAt(index),
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
    overlay.insert(_entry!);
    _handle = CTransientOverlay.register(
      overlay: overlay,
      dismissNow: _dismissNow,
    );
    setState(() {});
    if (keyboard && _active >= 0) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _scrollActiveIntoView(),
      );
    }
  }

  void _hoverIndex(int index) {
    if (!mounted || index < 0 || index >= widget.options.length) return;
    if (widget.options[index].disabled) return;
    setState(() => _active = index);
    _entry?.markNeedsBuild();
  }

  /// 按下指定索引的选项；浮层可能因上层重建而持有过期索引。
  /// Picks the option at [index]; the overlay may hold a stale index after host rebuilds.
  void _pickAt(int index) {
    if (!mounted || index < 0 || index >= widget.options.length) return;
    _pick(widget.options[index]);
  }

  void _scrollActiveIntoView() {
    final key = _rowKeys[_active];
    final rowContext = key?.currentContext;
    if (rowContext == null) return;
    Scrollable.ensureVisible(
      rowContext,
      duration: const Duration(milliseconds: 120),
      alignment: 0.1,
    );
  }

  void _pick(CSelectOption<T> option) {
    if (option.disabled) return;
    _close();
    // 选中的仍是当前值时不回调，避免上层重复执行切换流程。
    // Picking the current value is a no-op so hosts do not rerun their switch flow.
    if (option.value == widget.value) {
      return;
    }
    final value = option.value;
    // 选项确认通常会触发上层主题/语言重建；延后到帧末，避开鼠标设备更新阶段。
    // Selection often rebuilds the host theme/locale; defer to the frame end to avoid mouse device updates.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.onChanged(value);
      }
    });
  }

  /// 触发件键盘流：关闭态打开，打开态移动高亮。
  /// Trigger keyboard flow: open when closed, move highlight when open.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (widget.disabled) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (!_open) {
      switch (key) {
        case LogicalKeyboardKey.arrowDown:
        case LogicalKeyboardKey.arrowUp:
        case LogicalKeyboardKey.enter:
        case LogicalKeyboardKey.space:
          _openMenu(keyboard: true);
          return KeyEventResult.handled;
        default:
          return KeyEventResult.ignored;
      }
    }
    switch (key) {
      case LogicalKeyboardKey.arrowDown:
        setState(
          () => _active = _active < 0 ? _firstPickable : _stepTo(_active, 1),
        );
        _scrollActiveIntoView();
        _entry?.markNeedsBuild();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        setState(
          () => _active = _active < 0 ? _lastPickable : _stepTo(_active, -1),
        );
        _scrollActiveIntoView();
        _entry?.markNeedsBuild();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.home:
        if (widget.options.isEmpty) return KeyEventResult.handled;
        setState(() => _active = _firstPickable);
        _scrollActiveIntoView();
        _entry?.markNeedsBuild();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.end:
        if (widget.options.isEmpty) return KeyEventResult.handled;
        setState(() => _active = _lastPickable);
        _scrollActiveIntoView();
        _entry?.markNeedsBuild();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.space:
        if (!_pickable(_active)) return KeyEventResult.handled;
        _pick(widget.options[_active]);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.escape:
        _close();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.tab:
        _close();
        return KeyEventResult.ignored;
      default:
        return KeyEventResult.ignored;
    }
  }

  void _close() {
    if (_entry == null || _closing) return;
    _closing = true;
    if (mounted) {
      setState(() => _active = -1);
    }
    _entry?.markNeedsBuild();
  }

  /// 跳过退场动画立即移除下拉浮层；移除动作延后到微任务，避开指针事件分发。
  /// Removes the dropdown immediately without the exit animation; removal is
  /// deferred to a microtask so pointer dispatch is not reentered.
  void _dismissNow() {
    final entry = _entry;
    if (entry == null) {
      return;
    }
    _entry = null;
    _closing = false;
    final handle = _handle;
    _handle = null;
    if (mounted) {
      setState(() => _active = -1);
    }
    scheduleMicrotask(() {
      handle?.markRemoved();
      removeOverlayEntry(entry);
    });
  }

  void _finalizeClose() {
    final entry = _entry;
    _entry = null;
    _closing = false;
    final handle = _handle;
    _handle = null;
    if (mounted) {
      setState(() {});
    }
    if (entry == null) {
      return;
    }
    // 退出动画结束时可能仍在鼠标设备更新阶段，直接移除含 MouseRegion 的浮层
    // 会让 MouseTracker 重入断言；延后到帧末再移除。
    // The exit animation may still sit inside a mouse device update; removing an overlay with MouseRegion
    // synchronously would reenter MouseTracker, so defer removal to the end of the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      handle?.markRemoved();
      removeOverlayEntry(entry);
    });
  }

  @override
  void dispose() {
    final entry = _entry;
    _entry = null;
    final handle = _handle;
    _handle = null;
    _focusNode.dispose();
    if (entry != null) {
      // 销毁也可能发生在鼠标设备更新阶段；同步移除浮层会触发 MouseTracker 重入。
      // Disposal can also happen during mouse device updates; removing the overlay synchronously reenters MouseTracker.
      scheduleMicrotask(() {
        handle?.markRemoved();
        removeOverlayEntry(entry);
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final selected = _selectedOption;

    final fg = widget.disabled
        ? colors.faint
        : (_hovered || _open)
        ? colors.ink
        : colors.ink2;

    return CompositedTransformTarget(
      link: _link,
      child: AnimatedContainer(
        duration: motion.micro,
        curve: motion.ease,
        constraints: const BoxConstraints(minHeight: 32),
        decoration: BoxDecoration(
          color: (_hovered || _open) && !widget.disabled
              ? colors.stateHover
              : colors.stateHover.withValues(alpha: 0),
          borderRadius: radii.borderMd,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            focusNode: _focusNode,
            borderRadius: radii.borderMd,
            splashColor: widget.disabled
                ? Colors.transparent
                : fg.withValues(alpha: 0.14),
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            onHover: widget.disabled
                ? null
                : (value) { if (mounted) setState(() => _hovered = value); },
            onTap: widget.disabled ? null : _toggle,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: sp.sp2,
                vertical: sp.sp1,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (selected?.icon != null) ...[
                    SizedBox(
                      width: _optionIconSlot,
                      height: _optionIconSlot,
                      child: IconTheme(
                        data: IconThemeData(size: sp.iconSm, color: fg),
                        child: selected!.icon!,
                      ),
                    ),
                    SizedBox(width: sp.sp1),
                  ],
                  Flexible(
                    child: Text(
                      selected?.label ?? widget.placeholder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: selected == null ? colors.faint : fg,
                      ),
                    ),
                  ),
                  SizedBox(width: sp.sp1),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0.0,
                    duration: motion.microLg,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: sp.iconSm,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectOptionRow<T> extends StatelessWidget {
  const _SelectOptionRow({
    super.key,
    required this.option,
    required this.active,
    required this.selected,
    required this.onHover,
    required this.onTap,
  });

  final CSelectOption<T> option;
  final bool active;
  final bool selected;
  final VoidCallback onHover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final disabled = option.disabled;

    final fg = disabled
        ? colors.faint
        : selected
        ? colors.brand
        : colors.ink;

    return CRowTile(
      height: 32,
      radius: radii.borderSm,
      selected: active && !disabled,
      selectedTint: disabled ? null : colors.stateHover,
      splashColor: disabled ? null : fg.withValues(alpha: 0.14),
      onHoverChanged: disabled
          ? null
          : (value) {
              if (value) onHover();
            },
      onTap: disabled ? null : onTap,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          if (selected)
            Positioned(
              left: sp.sp1,
              child: Container(
                width: 3,
                height: 16,
                decoration: BoxDecoration(
                  color: colors.brandFill,
                  borderRadius: radii.borderFull,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.only(left: sp.sp4, right: sp.sp2),
            child: Row(
              children: [
                if (option.icon != null) ...[
                  SizedBox(
                    width: _CSelectState._optionIconSlot,
                    height: _CSelectState._optionIconSlot,
                    child: IconTheme(
                      data: IconThemeData(
                        size: sp.iconSm,
                        color: selected ? colors.brand : colors.ink2,
                      ),
                      child: option.icon!,
                    ),
                  ),
                  SizedBox(width: sp.sp2),
                ],
                Flexible(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
