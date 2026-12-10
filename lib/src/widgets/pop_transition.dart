import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../theme/theme_context.dart';

/// 弹层进出场规格，离场沿同一变换反向播放。
/// Popup enter/exit spec; exit reverses the same transform.
class CPopSpec {
  const CPopSpec({
    required this.duration,
    required this.curve,
    this.offset = Offset.zero,
    this.scale,
    this.alignment = Alignment.center,
  });

  final Duration duration;
  final Curve curve;

  /// 起始位移（入场起点 = 离场终点）。
  /// Start offset (enter origin equals exit terminus).
  final Offset offset;

  /// 起始缩放，空则不缩放。
  /// Start scale; null disables scaling.
  final double? scale;

  /// 缩放原点，对齐原型 transform-origin。
  /// Scale origin, mirroring the prototype transform-origin.
  final Alignment alignment;
}

/// 弹层进出场动画：入场从规格起始值过渡到原位，离场反向播放。
/// Popup enter/exit; enters from the spec start values and exits in reverse.
/// 关闭态不隐藏内容，常驻树内的宿主需自行以透明度或卸载隐藏。
/// Closed state stays visible; always-mounted hosts hide via opacity or unmounting.
class CPopTransition extends StatefulWidget {
  const CPopTransition({
    super.key,
    required this.open,
    required this.enter,
    this.exit,
    this.onExited,
    required this.child,
  });

  final bool open;
  final CPopSpec enter;

  /// 离场规格，空则沿用入场规格与时长。
  /// Exit spec; falls back to the enter spec and duration.
  final CPopSpec? exit;

  /// 离场播完回调，宿主在此移除弹层。
  /// Called when the exit finishes; hosts remove the popup here.
  final VoidCallback? onExited;

  final Widget child;

  @override
  State<CPopTransition> createState() => _CPopTransitionState();
}

class _CPopTransitionState extends State<CPopTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  late CPopSpec _spec = widget.enter;
  late CurvedAnimation _anim = CurvedAnimation(
    parent: _controller,
    curve: _spec.curve,
  );

  /// 退场回调代次：重开时作废尚未执行的旧回调。
  /// Exit-callback generation; reopening invalidates pending callbacks.
  int _exitToken = 0;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
    _controller.value = 0;
    if (widget.open) {
      _controller.duration = widget.enter.duration;
      _controller.forward();
    } else {
      // 一上来就是关闭态（例如宿主把新条目直接放进退场队列）：动画再不会
      // 产生状态变化，必须立刻补一次回调，否则宿主永远等不到 onExited。
      // Born closed: no status change will ever come, so report the exit now.
      _scheduleExited();
    }
  }

  @override
  void didUpdateWidget(covariant CPopTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    // State 被同槽位的新条目复用（列表按位置重建，open 未变化）时，
    // 上一次退场已经作废：作废旧回调，并为新条目补注册。
    // A reused State keeps open unchanged; the previous exit is void, so
    // invalidate it and re-register for the entry that took over the slot.
    final reused = widget.key != oldWidget.key;

    if (widget.open == oldWidget.open) {
      if (!widget.open && _controller.isDismissed) {
        if (reused) _exitToken++;
        // 停在 dismissed 的残留态：补注册，否则宿主永远收不到 onExited。
        // Stuck at dismissed: re-register so the host can remove the entry.
        _scheduleExited();
      }
      return;
    }
    if (widget.open) {
      _exitToken++;
      _apply(widget.enter);
      _controller.forward();
    } else {
      _apply(widget.exit ?? widget.enter);
      _controller.reverse();
    }
  }

  void _apply(CPopSpec spec) {
    _spec = spec;
    _anim = CurvedAnimation(parent: _controller, curve: spec.curve);
    _controller.duration = spec.duration;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.dismissed && !widget.open) {
      _scheduleExited();
    }
  }

  /// 退场归零后延迟到帧末通知宿主。
  /// 建好即关闭时 reverse 同步归零，回调正落在 build 阶段，而宿主通常在回调里
  /// 移除条目（触发通知）；代次标记用于作废被新条目接管的旧回调。
  /// Defers the host notification to the frame end since dismissal can settle
  /// during build, where removing entries would notify listeners mid-build.
  void _scheduleExited() {
    final token = ++_exitToken;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted || token != _exitToken || widget.open) return;
      widget.onExited?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _anim.value;
        final scale = _spec.scale;
        return Transform.translate(
          offset: Offset.lerp(_spec.offset, Offset.zero, t)!,
          child: scale == null
              ? widget.child
              : Transform.scale(
                  scale: scale + (1 - scale) * t,
                  alignment: _spec.alignment,
                  child: widget.child,
                ),
        );
      },
    );
  }
}

/// 视图穿透式切换：旧层淡出后换新层淡入并回靠缩放，高度差随行补间。
/// Out-in view swap: old layer fades out, then the new fades in with a
/// settling scale; height differences tween along.
class COutInSwitch extends StatefulWidget {
  const COutInSwitch({super.key, required this.child});

  /// child 须带 ValueKey，键变化触发切换。
  /// The child carries a ValueKey; changing it triggers the swap.
  final Widget child;

  @override
  State<COutInSwitch> createState() => _COutInSwitchState();
}

class _COutInSwitchState extends State<COutInSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
  );
  late Widget _current = widget.child;
  bool _out = false;
  Duration _outDuration = const Duration(milliseconds: 150);
  Duration _inDuration = const Duration(milliseconds: 200);
  Curve _curve = Curves.ease;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.cMotion;
    _outDuration = motion.micro;
    _inDuration = motion.microLg;
    _curve = motion.ease;
  }

  @override
  void didUpdateWidget(covariant COutInSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child.key == oldWidget.child.key) {
      if (!_out) _current = widget.child;
      return;
    }
    setState(() => _out = true);
    _controller
      ..duration = _outDuration
      ..forward(from: 0);
  }

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatus);
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !_out) return;
    setState(() {
      _current = widget.child;
      _out = false;
    });
    _controller
      ..duration = _inDuration
      ..forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: _outDuration,
      curve: _curve,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = CurvedAnimation(parent: _controller, curve: _curve).value;
          if (_out) {
            return Opacity(opacity: 1 - t, child: _current);
          }
          return Opacity(
            opacity: t,
            child: Transform.scale(scale: 0.97 + 0.03 * t, child: _current),
          );
        },
      ),
    );
  }
}
