import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart'
    show HardwareKeyboard, KeyDownEvent, LogicalKeyboardKey;

import '../theme/theme_context.dart';
import 'frame_drain.dart';
import 'glass_surface.dart';
import 'pop_transition.dart';
import 'transient_overlay.dart';

/// 弹层触发方式。
/// Popover trigger mode.
enum CPopoverTrigger {
  /// 点击开合。
  /// Toggle by click.
  tap,

  /// 悬浮展开，移出触发器/面板后延时收起；点击同样可开合。
  /// Open on hover, close shortly after leaving trigger/panel; click still toggles.
  hover,
}

/// 锚定在触发件上的毛玻璃弹层，下方空间不足时自动翻转向上。
/// Glass popover panel anchored to a trigger; flips above when space below is tight.
class CPopover extends StatefulWidget {
  const CPopover({
    super.key,
    required this.triggerBuilder,
    required this.contentBuilder,
    this.gap = 6,
    this.minWidth = 200,
    this.maxWidth = double.infinity,
    this.maxHeight = 320,
    this.alignEnd = false,
    this.trigger = CPopoverTrigger.tap,
    this.padding,
    this.color,
    this.sigma,
    this.borderRadius,
  });

  final Widget Function(BuildContext context, bool open, VoidCallback toggle)
  triggerBuilder;
  final Widget Function(BuildContext context, VoidCallback close)
  contentBuilder;
  final double gap;
  final double minWidth;
  final double maxWidth;
  final double maxHeight;
  final bool alignEnd;

  /// 触发方式；悬浮模式下触发器自带手型光标。
  /// Trigger mode; hover mode applies a hand cursor on the trigger.
  final CPopoverTrigger trigger;

  final EdgeInsetsGeometry? padding;

  final Color? color;
  final double? sigma;
  final BorderRadius? borderRadius;

  @override
  State<CPopover> createState() => _CPopoverState();
}

class _CPopoverState extends State<CPopover> {
  static const double _edge = 8.0;
  static const double _minPopHeight = 120.0;

  /// 悬浮移出后的收起延时，留出从触发器移入面板的过桥时间。
  /// Close delay after hover leaves, so the pointer can bridge into the panel.
  static const Duration _hoverCloseDelay = Duration(milliseconds: 160);

  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;
  CTransientOverlayHandle? _handle;
  bool _closing = false;
  Timer? _hoverCloseTimer;
  bool _entryRebuildScheduled = false;

  bool get _open => _entry != null && !_closing;

  @override
  void didUpdateWidget(CPopover oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleEntryRebuild();
  }

  /// 打开状态下父级重建时刷新浮层内容，避免 contentBuilder 闭包持有旧数据。
  /// Rebuild the open overlay when the parent rebuilds so contentBuilder does
  /// not keep rendering stale data from its previous closure.
  void _scheduleEntryRebuild() {
    if (_entry == null || _closing || _entryRebuildScheduled) {
      return;
    }
    _entryRebuildScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _entryRebuildScheduled = false;
      if (!mounted) {
        return;
      }
      _entry?.markNeedsBuild();
    });
  }

  /// 取消待执行的悬浮收起，指针回到触发器或面板时调用。
  /// Cancel the pending hover close when the pointer returns to the trigger or panel.
  void _cancelHoverClose() {
    _hoverCloseTimer?.cancel();
    _hoverCloseTimer = null;
  }

  /// 安排延时收起；仅悬浮触发生效。
  /// Schedule a delayed close; only applies to the hover trigger.
  void _scheduleHoverClose() {
    if (widget.trigger != CPopoverTrigger.hover) {
      return;
    }
    _cancelHoverClose();
    _hoverCloseTimer = Timer(_hoverCloseDelay, () {
      _hoverCloseTimer = null;
      _close();
    });
  }

  void _onTriggerEnter() {
    if (widget.trigger != CPopoverTrigger.hover) {
      return;
    }
    _cancelHoverClose();
    if (_entry == null || _closing) {
      _openPanel();
    }
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _open) _close();
      });
      return true;
    }
    return false;
  }

  void _toggle() {
    if (_open) {
      _close();
    } else {
      _openPanel();
    }
  }

  void _openPanel() {
    if (_closing) _finalizeClose();
    if (_entry != null) return;
    HardwareKeyboard.instance.addHandler(_onKey);
    final overlay = Overlay.of(context);
    final panelKey = GlobalKey();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (overlayContext) {
        final colors = context.appColors;
        final radii = context.cRadii;
        final shadows = context.cShadows;
        final sp = context.cSpacings;
        final motion = context.cMotion;
        final viewportWidth = MediaQuery.sizeOf(overlayContext).width;
        final viewportHeight = MediaQuery.sizeOf(overlayContext).height;
        final viewportMaxWidth = (viewportWidth - 16).clamp(
          0.0,
          double.infinity,
        );
        final maxWidth = widget.maxWidth.clamp(0.0, viewportMaxWidth);
        final triggerBox = context.findRenderObject() as RenderBox;
        final triggerOrigin = triggerBox.localToGlobal(Offset.zero);
        final triggerLeft = triggerOrigin.dx;
        final triggerTop = triggerOrigin.dy;
        final triggerBottom = triggerTop + triggerBox.size.height;
        final panelBox =
            panelKey.currentContext?.findRenderObject() as RenderBox?;
        final panelSize = panelBox != null && panelBox.hasSize
            ? panelBox.size
            : null;
        final panelWidth =
            panelSize?.width ?? widget.minWidth.clamp(0.0, maxWidth);
        final panelHeight = panelSize?.height ?? widget.maxHeight;
        final preferredLeft = widget.alignEnd
            ? triggerLeft + triggerBox.size.width - panelWidth
            : triggerLeft;
        final left = preferredLeft.clamp(
          _edge,
          (viewportWidth - panelWidth - _edge).clamp(_edge, double.infinity),
        );
        final spaceBelow = viewportHeight - triggerBottom - _edge;
        final spaceAbove = triggerTop - _edge;
        final flip =
            spaceBelow < math.min(panelHeight, _minPopHeight) &&
            spaceAbove > spaceBelow;
        Widget panel = CGlassSurface(
          key: panelKey,
          borderRadius: widget.borderRadius ?? radii.borderMd,
          color: widget.color,
          sigma: widget.sigma,
          boxShadow: shadows.pop,
          padding: widget.padding ?? EdgeInsets.all(sp.sp1 + 2),
          child: SingleChildScrollView(
            child: DefaultTextStyle(
              style: Theme.of(overlayContext).textTheme.bodyMedium!.copyWith(
                fontSize: 13,
                color: colors.ink,
              ),
              child: widget.contentBuilder(overlayContext, _close),
            ),
          ),
        );
        if (widget.maxWidth.isInfinite) panel = IntrinsicWidth(child: panel);
        panel = CPopTransition(
          open: !_closing,
          enter: CPopSpec(
            duration: const Duration(milliseconds: 160),
            curve: motion.ease,
            offset: const Offset(0, 4),
          ),
          onExited: _finalizeClose,
          child: panel,
        );
        final measured = panelSize != null;
        final visiblePanel = MouseRegion(
          onEnter: (_) => _cancelHoverClose(),
          onExit: (_) => _scheduleHoverClose(),
          child: IgnorePointer(
            ignoring: !measured,
            child: Opacity(opacity: measured ? 1 : 0, child: panel),
          ),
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
              targetAnchor: flip
                  ? (widget.alignEnd ? Alignment.topRight : Alignment.topLeft)
                  : (widget.alignEnd
                        ? Alignment.bottomRight
                        : Alignment.bottomLeft),
              followerAnchor: flip
                  ? (widget.alignEnd
                        ? Alignment.bottomRight
                        : Alignment.bottomLeft)
                  : (widget.alignEnd ? Alignment.topRight : Alignment.topLeft),
              offset: Offset(
                left - preferredLeft,
                flip ? -widget.gap : widget.gap,
              ),
              child: Material(
                type: MaterialType.transparency,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.minWidth.clamp(0.0, maxWidth),
                    maxWidth: maxWidth,
                    maxHeight: widget.maxHeight,
                  ),
                  child: visiblePanel,
                ),
              ),
            ),
          ],
        );
      },
    );
    _entry = entry;
    _handle = CTransientOverlay.register(
      overlay: overlay,
      dismissNow: _dismissNow,
    );
    overlay.insert(entry);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && identical(_entry, entry) && entry.mounted) {
        entry.markNeedsBuild();
      }
    });
    setState(() {});
  }

  void _close() {
    if (_entry == null || _closing) return;
    _cancelHoverClose();
    _closing = true;
    _entry?.markNeedsBuild();
    if (mounted) setState(() {});
  }

  void _finalizeClose() {
    _cancelHoverClose();
    HardwareKeyboard.instance.removeHandler(_onKey);
    _removeEntry();
    _closing = false;
    if (mounted) setState(() {});
  }

  /// 跳过退场动画立即移除浮层；移除动作延后到微任务，避开指针事件分发。
  /// Removes the overlay immediately without the exit animation; removal is
  /// deferred to a microtask so pointer dispatch is not reentered.
  void _dismissNow() {
    final entry = _entry;
    if (entry == null) {
      return;
    }
    _cancelHoverClose();
    HardwareKeyboard.instance.removeHandler(_onKey);
    _closing = false;
    final handle = _handle;
    _entry = null;
    _handle = null;
    scheduleMicrotask(() {
      handle?.markRemoved();
      removeOverlayEntry(entry);
    });
    if (mounted) {
      setState(() {});
    }
  }

  /// 移除当前浮层并排水，让面板模糊读背景用的整页离屏纹理到期。
  /// Removes the current overlay entry and drains so the window-sized offscreen
  /// texture read by the panel blur expires.
  void _removeEntry() {
    final entry = _entry;
    if (entry == null) {
      return;
    }
    _entry = null;
    final handle = _handle;
    _handle = null;
    handle?.markRemoved();
    removeOverlayEntry(entry);
  }

  @override
  void dispose() {
    _cancelHoverClose();
    HardwareKeyboard.instance.removeHandler(_onKey);
    _removeEntry();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget trigger = widget.triggerBuilder(context, _open, _toggle);
    if (widget.trigger == CPopoverTrigger.hover) {
      trigger = MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => _onTriggerEnter(),
        onExit: (_) => _scheduleHoverClose(),
        child: trigger,
      );
    }
    return CompositedTransformTarget(
      link: _link,
      child: trigger,
    );
  }
}
