import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

/// 开关值变更回调。
/// 返回 `true` 表示变更已生效；同步返回 `false`、异步失败或抛异常时，开关回退原值并短暂显示错误色。
/// Switch value change callback.
/// Return `true` when the change is applied; a synchronous `false`, async failure or throw
/// reverts the switch to its previous value and flashes the error color briefly.
typedef CSwitchChanged = FutureOr<bool> Function(bool value);

/// 支持拖拽预览与异步状态的开关。
/// Switch with drag preview and async state.
class CSwitch extends StatefulWidget {
  const CSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.disabled = false,
  });

  final bool value;

  /// 值变更回调，同步或异步均可；返回值语义见 [CSwitchChanged]。
  /// Value change callback, sync or async; see [CSwitchChanged] for the return contract.
  final CSwitchChanged? onChanged;
  final bool disabled;

  @override
  State<CSwitch> createState() => _CSwitchState();
}

class _CSwitchState extends State<CSwitch> {
  static const double _trackWidth = 44;
  static const double _trackHeight = 26;
  static const double _knobSize = 18;
  /// 圆钮与轨道上下边的间距，按轨道高度与圆钮直径居中推导，避免改圆钮尺寸后出现偏心。
  /// Gap between the knob and the track's top/bottom edges, derived from track height and knob
  /// size so resizing the knob keeps it vertically centered.
  static const double _inset = (_trackHeight - _knobSize) / 2;
  static const double _travel = _trackWidth - _knobSize - _inset * 2;
  static const Duration _errorResetDelay = Duration(milliseconds: 600);

  late bool _visualValue;
  bool _loading = false;
  bool _error = false;
  bool _dragging = false;
  double _dragRatio = 0;

  bool get _enabled =>
      !widget.disabled && widget.onChanged != null;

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

  /// 提交目标值：同步结果立即生效，异步结果期间展示加载态，未生效则回退并闪错误色。
  /// Commit the target value: sync results apply immediately, async ones show a loading state
  /// until settled, and an unapplied change reverts with an error flash.
  Future<void> _commit(bool target) async {
    final onChanged = widget.onChanged;
    if (!_enabled || _loading || onChanged == null) {
      return;
    }

    final FutureOr<bool> result;
    try {
      result = onChanged(target);
    } catch (_) {
      _revertWithError();
      return;
    }

    if (result is Future<bool>) {
      setState(() {
        _loading = true;
        _error = false;
        _visualValue = target;
      });

      var ok = false;
      try {
        ok = await result;
      } catch (_) {
        ok = false;
      }

      if (!mounted) {
        return;
      }
      if (ok) {
        setState(() {
          _loading = false;
          _visualValue = target;
        });
      } else {
        _revertWithError();
      }
      return;
    }

    if (result) {
      setState(() {
        _visualValue = target;
      });
    } else {
      _revertWithError();
    }
  }

  /// 回退到当前 [CSwitch.value] 并短暂显示错误色，异步失败与同步拒绝共用。
  /// Revert to the current [CSwitch.value] and flash the error color briefly; shared by
  /// async failures and synchronous rejections.
  void _revertWithError() {
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
      _error = true;
      _visualValue = widget.value;
    });
    Future<void>.delayed(_errorResetDelay, () {
      if (mounted) {
        setState(() => _error = false);
      }
    });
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
          child: InkWell(
            customBorder: const StadiumBorder(),
            // 可交互时显示手型光标，禁用态保持默认箭头，避免暗示可点击。
            // Show a hand cursor when interactive; keep the default arrow otherwise.
            mouseCursor: _enabled
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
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
