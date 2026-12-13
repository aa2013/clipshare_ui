import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/theme_context.dart';
import 'pop_transition.dart';

/// 单值滑杆，带品牌渐变填充、刻度与数值气泡。
/// Single-value slider with gradient fill, ticks, and a value bubble.
class CSlider extends StatefulWidget {
  const CSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.disabled = false,
    this.showStartTick = true,
    this.showEndTick = true,
    this.formatValue,
    this.useGradient,
    this.onChangeEnd,
  });

  final double value;
  final ValueChanged<double>? onChanged;

  /// 指针交互结束且期间值有变化时回调最终值，适合在此持久化。
  /// Called once with the final value when a pointer interaction ends and changed the value.
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final double step;
  final bool disabled;
  final bool showStartTick;
  final bool showEndTick;
  final String Function(double value)? formatValue;
  final bool? useGradient;

  @override
  State<CSlider> createState() => _CSliderState();
}

class _CSliderState extends State<CSlider> {
  static const double _knobSize = 16;
  static const Duration _bubbleLinger = Duration(milliseconds: 120);

  final FocusNode _focusNode = FocusNode(debugLabel: 'CSlider');
  bool _hoveringRail = false;
  bool _hoveringThumb = false;
  bool _pressed = false;
  bool _dragging = false;
  bool _keyboardFocused = false;
  bool _bubbleOpen = false;
  Timer? _hideTimer;

  /// 本次指针交互中最后一次提交的值与是否有变化，松手时用于 onChangeEnd。
  /// Last value committed by the current pointer interaction, reported on release.
  double? _lastCommitted;
  bool _changedInInteraction = false;

  @override
  void initState() {
    super.initState();
    _focusNode.onKeyEvent = _onKey;
  }

  bool get _enabled => !widget.disabled && widget.onChanged != null;

  double get _span => (widget.max - widget.min).clamp(0.0, double.infinity);

  double get _pct {
    if (_span <= 0) return 0;
    return ((widget.value - widget.min) / _span).clamp(0.0, 1.0);
  }

  String _format(double val) {
    if (widget.formatValue != null) return widget.formatValue!(val);
    if (val == val.roundToDouble()) return val.round().toString();
    return val.toString();
  }

  void _syncBubble() {
    if (_hoveringThumb || _pressed || _dragging || _keyboardFocused) {
      _hideTimer?.cancel();
      _hideTimer = null;
      if (!_bubbleOpen) setState(() => _bubbleOpen = true);
    } else if (_hideTimer == null && _bubbleOpen) {
      _hideTimer = Timer(_bubbleLinger, () {
        _hideTimer = null;
        if (mounted) setState(() => _bubbleOpen = false);
      });
    }
  }

  /// 方向键步进，Home/End 跳到端点。
  /// Arrow keys step, Home/End jump to the endpoints.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (!_enabled || _span <= 0) return KeyEventResult.ignored;
    final key = event.logicalKey;
    double? next;
    switch (key) {
      case LogicalKeyboardKey.arrowLeft:
      case LogicalKeyboardKey.arrowDown:
        next = widget.value - widget.step;
        break;
      case LogicalKeyboardKey.arrowRight:
      case LogicalKeyboardKey.arrowUp:
        next = widget.value + widget.step;
        break;
      case LogicalKeyboardKey.home:
        next = widget.min;
        break;
      case LogicalKeyboardKey.end:
        next = widget.max;
        break;
      default:
        return KeyEventResult.ignored;
    }
    final committed = _quantize(next);
    if (committed != widget.value) {
      widget.onChanged?.call(committed);
    }
    setState(() => _keyboardFocused = true);
    _syncBubble();
    return KeyEventResult.handled;
  }

  double _quantize(double raw) {
    final clamped = raw.clamp(widget.min, widget.max);
    if (widget.step <= 0) return clamped;
    final stepped =
        ((clamped - widget.min) / widget.step).round() * widget.step +
        widget.min;
    return double.parse(stepped.toStringAsFixed(10))
        .clamp(widget.min, widget.max);
  }

  void _commitFromDx(double dx, double width) {
    if (!_enabled || _span <= 0) return;
    final travel = width - _knobSize;
    if (travel <= 0) return;
    final pct = ((dx - _knobSize / 2) / travel).clamp(0.0, 1.0);
    final next = _quantize(widget.min + pct * _span);
    if (next != widget.value) {
      _lastCommitted = next;
      _changedInInteraction = true;
      widget.onChanged?.call(next);
    }
  }

  /// 结束本次指针交互：期间有变化时把最终值交给 onChangeEnd。
  /// Ends the pointer interaction, reporting the final value when it changed.
  void _endInteraction() {
    final committed = _lastCommitted;
    final changed = _changedInInteraction;
    _lastCommitted = null;
    _changedInInteraction = false;
    if (changed && committed != null) {
      widget.onChangeEnd?.call(committed);
    }
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final motion = context.cMotion;
    final material = context.cMaterial;

    final gradientEnabled = material.resolveGradient(widget.useGradient);
    final activeGradient = colors.resolveBrandGradient(
      useGradient: gradientEnabled,
    );
    final tickColor = _enabled ? colors.muted : colors.faint;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: sp.sp3),
      child: Row(
        children: [
          if (widget.showStartTick) ...[
            Text(
              _format(widget.min),
              style: TextStyle(
                fontSize: 12,
                color: tickColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            SizedBox(width: sp.sp2),
          ],
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final railWidth = constraints.maxWidth;
                final travel = (railWidth - _knobSize).clamp(
                  0.0,
                  double.infinity,
                );
                final thumbCenter = _knobSize / 2 + travel * _pct;
                final dotScale = !_enabled
                    ? 1.0
                    : _dragging
                    ? 1.15
                    : _hoveringThumb
                    ? 1.08
                    : 1.0;

                return MouseRegion(
                  cursor: _enabled
                      ? SystemMouseCursors.click
                      : SystemMouseCursors.basic,
                  onEnter: _enabled
                      ? (_) => setState(() => _hoveringRail = true)
                      : null,
                  onExit: _enabled
                      ? (_) => setState(() => _hoveringRail = false)
                      : null,
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapDown: _enabled
                        ? (details) {
                            _focusNode.requestFocus();
                            setState(() => _keyboardFocused = false);
                            _syncBubble();
                            _commitFromDx(details.localPosition.dx, railWidth);
                          }
                        : null,
                    onTapUp: _enabled
                        ? (_) {
                            setState(() => _pressed = false);
                            _syncBubble();
                            _endInteraction();
                          }
                        : null,
                    // 指针一按下就开气泡，不等待 18dp 的横向拖动 slop。
                    // Open the bubble on pointer-down instead of waiting for the drag slop.
                    onHorizontalDragDown: _enabled
                        ? (_) {
                            _lastCommitted = null;
                            _changedInInteraction = false;
                            setState(() => _pressed = true);
                            _syncBubble();
                          }
                        : null,
                    onHorizontalDragStart: _enabled
                        ? (details) {
                            _focusNode.requestFocus();
                            setState(() {
                              _pressed = true;
                              _dragging = true;
                              _keyboardFocused = false;
                            });
                            _syncBubble();
                            _commitFromDx(details.localPosition.dx, railWidth);
                          }
                        : null,
                    onHorizontalDragUpdate: _enabled
                        ? (details) =>
                              _commitFromDx(details.localPosition.dx, railWidth)
                        : null,
                    onHorizontalDragEnd: _enabled
                        ? (_) {
                            setState(() {
                              _pressed = false;
                              _dragging = false;
                            });
                            _syncBubble();
                            _endInteraction();
                          }
                        : null,
                    onHorizontalDragCancel: _enabled
                        ? () {
                            setState(() {
                              _pressed = false;
                              _dragging = false;
                            });
                            _syncBubble();
                            _endInteraction();
                          }
                        : null,
                    child: Focus(
                      focusNode: _focusNode,
                      onFocusChange: (focused) {
                        if (!focused && mounted) {
                          setState(() => _keyboardFocused = false);
                          _syncBubble();
                        }
                      },
                      child: SizedBox(
                        height: 24,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.centerLeft,
                          children: [
                            AnimatedContainer(
                              duration: motion.micro,
                              height: 4,
                              width: railWidth,
                              decoration: BoxDecoration(
                                color: _enabled && _hoveringRail
                                    ? colors.surface3
                                    : colors.surface2,
                                borderRadius: radii.borderFull,
                              ),
                            ),
                            AnimatedContainer(
                              duration: _dragging
                                  ? Duration.zero
                                  : motion.micro,
                              height: 4,
                              width: thumbCenter,
                              decoration: BoxDecoration(
                                color: _enabled ? null : colors.faint,
                                gradient: _enabled ? activeGradient : null,
                                borderRadius: radii.borderFull,
                              ),
                            ),
                            AnimatedPositioned(
                              duration: _dragging
                                  ? Duration.zero
                                  : motion.micro,
                              left: thumbCenter - _knobSize / 2,
                              top: 4,
                              width: _knobSize,
                              height: _knobSize,
                              child: MouseRegion(
                                onEnter: _enabled
                                    ? (_) {
                                        setState(() => _hoveringThumb = true);
                                        _syncBubble();
                                      }
                                    : null,
                                onExit: _enabled
                                    ? (_) {
                                        setState(() => _hoveringThumb = false);
                                        _syncBubble();
                                      }
                                    : null,
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  alignment: Alignment.center,
                                  children: [
                                    AnimatedScale(
                                      scale: dotScale,
                                      duration: motion.micro,
                                      curve: motion.ease,
                                      child: Container(
                                        width: _knobSize,
                                        height: _knobSize,
                                        decoration: BoxDecoration(
                                          color: _enabled ? null : colors.faint,
                                          gradient: _enabled
                                              ? activeGradient
                                              : null,
                                          shape: BoxShape.circle,
                                          boxShadow: _enabled
                                              ? [
                                                  if (_hoveringThumb ||
                                                      _dragging)
                                                    BoxShadow(
                                                      color:
                                                          colors.brandHoverBg,
                                                      spreadRadius: _dragging
                                                          ? 4
                                                          : 3,
                                                    ),
                                                  ...shadows.pop.take(1),
                                                ]
                                              : null,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: _knobSize + 10,
                                      child: IgnorePointer(
                                        child: AnimatedOpacity(
                                          opacity: _bubbleOpen ? 1 : 0,
                                          duration: _bubbleOpen
                                              ? motion.microLg
                                              : motion.micro,
                                          curve: motion.ease,
                                          child: CPopTransition(
                                            open: _bubbleOpen,
                                            enter: CPopSpec(
                                              duration: motion.microLg,
                                              curve: motion.ease,
                                              offset: const Offset(0, 6),
                                              scale: 0.9,
                                              alignment: Alignment.bottomCenter,
                                            ),
                                            exit: CPopSpec(
                                              duration: motion.micro,
                                              curve: motion.ease,
                                              offset: const Offset(0, 3),
                                              scale: 0.95,
                                              alignment: Alignment.bottomCenter,
                                            ),
                                            child: Stack(
                                              clipBehavior: Clip.none,
                                              children: [
                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: sp.sp2,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: colors.brandSoft,
                                                    borderRadius:
                                                        radii.borderMd,
                                                    boxShadow: shadows.pop,
                                                  ),
                                                  child: Text(
                                                    _format(widget.value),
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      color:
                                                          colors.brandSoftInk,
                                                    ),
                                                  ),
                                                ),
                                                Positioned(
                                                  left: 0,
                                                  right: 0,
                                                  bottom: -4,
                                                  height: 8,
                                                  child: Align(
                                                    child: Transform.rotate(
                                                      angle: math.pi / 4,
                                                      child: Container(
                                                        width: 8,
                                                        height: 8,
                                                        color: colors.brandSoft,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.showEndTick) ...[
            SizedBox(width: sp.sp2),
            Text(
              _format(widget.max),
              style: TextStyle(
                fontSize: 12,
                color: tickColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
