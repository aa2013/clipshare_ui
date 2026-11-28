import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// M3-style switch (44x24 track, 20px knob) supporting drag preview and async state.
class CSwitch extends StatefulWidget {
  const CSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.onAsyncChanged,
    this.disabled = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Future<bool> Function(bool target)? onAsyncChanged;
  final bool disabled;

  @override
  State<CSwitch> createState() => _CSwitchState();
}

class _CSwitchState extends State<CSwitch> {
  static const double _trackWidth = 44;
  static const double _trackHeight = 24;
  static const double _knobSize = 20;
  static const double _inset = 2;
  static const double _travel = _trackWidth - _knobSize - _inset * 2;
  static const Duration _errorResetDelay = Duration(milliseconds: 600);

  late bool _visualValue;
  bool _loading = false;
  bool _error = false;
  bool _dragging = false;
  double _dragRatio = 0;

  bool get _enabled =>
      !widget.disabled &&
      (widget.onChanged != null || widget.onAsyncChanged != null);

  @override
  void initState() {
    super.initState();
    _visualValue = widget.value;
    _dragRatio = widget.value ? 1 : 0;
  }

  @override
  void didUpdateWidget(covariant CSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_loading && !_dragging) {
      _visualValue = widget.value;
      _dragRatio = widget.value ? 1 : 0;
    }
  }

  Future<void> _commit(bool target) async {
    if (!_enabled || _loading) return;

    if (widget.onAsyncChanged == null) {
      setState(() {
        _visualValue = target;
      });
      widget.onChanged?.call(target);
      return;
    }

    setState(() {
      _loading = true;
      _error = false;
      _visualValue = target;
    });

    var ok = false;
    try {
      ok = await widget.onAsyncChanged!(target);
    } catch (_) {
      ok = false;
    }

    if (!mounted) return;
    if (ok) {
      setState(() {
        _loading = false;
        _visualValue = target;
      });
      widget.onChanged?.call(target);
    } else {
      setState(() {
        _loading = false;
        _error = true;
        _visualValue = widget.value;
      });
      Future<void>.delayed(_errorResetDelay, () {
        if (mounted) setState(() => _error = false);
      });
    }
  }

  void _onTap() {
    if (!_enabled || _loading) return;
    _commit(!widget.value);
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    if (!_enabled || _loading) return;
    setState(() {
      _dragging = true;
      _dragRatio = _visualValue ? 1 : 0;
    });
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    final deltaRatio = details.delta.dx / _travel;
    setState(() {
      _dragRatio = (_dragRatio + deltaRatio).clamp(0.0, 1.0);
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (!_dragging) return;
    final target = _dragRatio >= 0.5;
    setState(() {
      _dragging = false;
    });
    if (target != widget.value) {
      _commit(target);
    }
  }

  void _onHorizontalDragCancel() {
    if (!_dragging) return;
    setState(() {
      _dragging = false;
      _dragRatio = _visualValue ? 1 : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final motion = context.cMotion;

    final shownOn = _dragging ? _dragRatio >= 0.5 : _visualValue;
    final ratio = _dragging ? _dragRatio : (shownOn ? 1.0 : 0.0);

    final trackColor = _error
        ? colors.danger
        : shownOn
        ? colors.switchTrackOn
        : colors.switchTrackOff;

    final knobColor = (_loading || _error)
        ? colors.surface
        : shownOn
        ? colors.switchKnobOn
        : colors.switchKnobOff;

    final knobLeft = _inset + ratio * _travel;

    return Semantics(
      toggled: widget.value,
      enabled: _enabled,
      child: Opacity(
        opacity: _enabled ? 1.0 : 0.5,
        child: Material(
          type: MaterialType.transparency,
          // The tap lives on the InkWell so the press spawns the shared water
          // ripple (web ripple hosts include .switch); the drag stays on the
          // inner GestureDetector — the drag arena wins over the tap and the
          // two never fight.
          child: InkWell(
            customBorder: const StadiumBorder(),
            splashColor: _enabled
                ? colors.ink.withValues(alpha: 0.16)
                : Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onTap: _enabled ? _onTap : null,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: _enabled ? _onHorizontalDragStart : null,
              onHorizontalDragUpdate: _enabled ? _onHorizontalDragUpdate : null,
              onHorizontalDragEnd: _enabled ? _onHorizontalDragEnd : null,
              onHorizontalDragCancel: _enabled ? _onHorizontalDragCancel : null,
              child: SizedBox(
                width: _trackWidth,
                height: _trackHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: motion.trans,
                      curve: motion.ease,
                      decoration: BoxDecoration(
                        color: trackColor,
                        borderRadius: radii.borderFull,
                      ),
                    ),
                    AnimatedPositioned(
                      duration: _dragging ? Duration.zero : motion.trans,
                      curve: motion.ease,
                      left: knobLeft,
                      top: _inset,
                      width: _knobSize,
                      height: _knobSize,
                      child: AnimatedContainer(
                        duration: motion.trans,
                        curve: motion.ease,
                        decoration: BoxDecoration(
                          color: knobColor,
                          borderRadius: radii.borderFull,
                        ),
                        child: _loading
                            ? Center(
                                child: SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      colors.brand,
                                    ),
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
