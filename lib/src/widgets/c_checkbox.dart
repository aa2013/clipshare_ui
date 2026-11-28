import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Shared state holder for CCheckboxGroup.
class CCheckboxGroupScope<T> extends InheritedWidget {
  const CCheckboxGroupScope({
    super.key,
    required this.values,
    required this.disabled,
    required this.onToggle,
    required super.child,
  });

  final List<T> values;
  final bool disabled;
  final void Function(T value, bool checked) onToggle;

  static CCheckboxGroupScope<T>? maybeOf<T>(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CCheckboxGroupScope<T>>();
  }

  @override
  bool updateShouldNotify(covariant CCheckboxGroupScope<T> oldWidget) {
    return values != oldWidget.values || disabled != oldWidget.disabled;
  }
}

/// Checkbox group managing a list of selected values.
class CCheckboxGroup<T> extends StatelessWidget {
  const CCheckboxGroup({
    super.key,
    required this.values,
    required this.onChanged,
    required this.children,
    this.disabled = false,
    this.direction = Axis.vertical,
  });

  final List<T> values;
  final ValueChanged<List<T>> onChanged;
  final List<Widget> children;
  final bool disabled;
  final Axis direction;

  void _handleToggle(T value, bool checked) {
    final next = checked
        ? (values.contains(value) ? values : [...values, value])
        : values.where((item) => item != value).toList();
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return CCheckboxGroupScope<T>(
      values: values,
      disabled: disabled,
      onToggle: _handleToggle,
      child: direction == Axis.horizontal
          ? Wrap(spacing: sp.sp2, runSpacing: sp.sp1, children: children)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) SizedBox(height: sp.sp1),
                  children[i],
                ],
              ],
            ),
    );
  }
}

/// Borderless checkbox matching ClipShare choice styling.
class CCheckbox<T> extends StatefulWidget {
  const CCheckbox({
    super.key,
    this.checked,
    this.value,
    this.onChanged,
    this.indeterminate = false,
    this.disabled = false,
    this.label,
    this.child,
    this.useGradient,
  });

  final bool? checked;
  final T? value;
  final ValueChanged<bool>? onChanged;
  final bool indeterminate;
  final bool disabled;
  final String? label;
  final Widget? child;
  final bool? useGradient;

  @override
  State<CCheckbox<T>> createState() => _CCheckboxState<T>();
}

class _CCheckboxState<T> extends State<CCheckbox<T>>
    with SingleTickerProviderStateMixin {
  bool _hovered = false;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final material = context.cMaterial;

    final group = CCheckboxGroupScope.maybeOf<T>(context);
    final inGroup = group != null && widget.value != null;
    final isChecked = inGroup
        ? group.values.contains(widget.value as T)
        : (widget.checked ?? false);
    final isDisabled = widget.disabled || (group?.disabled ?? false);
    final isActive = isChecked || widget.indeterminate;
    final gradientEnabled = material.resolveGradient(widget.useGradient);

    if (isChecked && !widget.indeterminate) {
      _controller.forward();
    } else {
      _controller.reverse();
    }

    final BoxDecoration markDecoration;
    if (isDisabled) {
      markDecoration = BoxDecoration(
        color: colors.ink.withValues(alpha: isActive ? 0.12 : 0.06),
        borderRadius: radii.borderSm,
      );
    } else if (isActive) {
      markDecoration = BoxDecoration(
        gradient: colors.resolveBrandGradient(useGradient: gradientEnabled),
        borderRadius: radii.borderSm,
      );
    } else {
      markDecoration = BoxDecoration(
        color: colors.ink.withValues(alpha: _hovered ? 0.16 : 0.10),
        borderRadius: radii.borderSm,
      );
    }

    final markFg = isDisabled ? colors.faint : colors.onBrand;
    final textColor = isDisabled ? colors.faint : colors.ink;
    final labelWidget =
        widget.child ??
        (widget.label != null
            ? Text(
                widget.label!,
                style: TextStyle(fontSize: 13, color: textColor),
              )
            : null);

    void handleTap() {
      if (isDisabled) return;
      final next = widget.indeterminate ? true : !isChecked;
      if (inGroup) {
        group.onToggle(widget.value as T, next);
      } else {
        widget.onChanged?.call(next);
      }
    }

    return Semantics(
      checked: isChecked,
      mixed: widget.indeterminate,
      enabled: !isDisabled,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radii.borderLg,
          splashColor: isDisabled
              ? Colors.transparent
              : colors.ink.withValues(alpha: 0.12),
          highlightColor: Colors.transparent,
          hoverColor: isDisabled ? Colors.transparent : colors.stateHover,
          onHover: isDisabled
              ? null
              : (value) => setState(() => _hovered = value),
          onTap: isDisabled ? null : handleTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: sp.sp2, vertical: sp.sp1),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: motion.micro,
                  curve: motion.ease,
                  width: 18,
                  height: 18,
                  decoration: markDecoration,
                  child: Center(
                    child: widget.indeterminate
                        ? Container(
                            width: 10,
                            height: 2,
                            decoration: BoxDecoration(
                              color: markFg,
                              borderRadius: radii.borderFull,
                            ),
                          )
                        : AnimatedBuilder(
                            animation: _controller,
                            builder: (context, _) {
                              return CustomPaint(
                                size: const Size(12, 12),
                                painter: _CheckPainter(
                                  progress: CurvedAnimation(
                                    parent: _controller,
                                    curve: motion.ease,
                                  ).value,
                                  color: markFg,
                                ),
                              );
                            },
                          ),
                  ),
                ),
                if (labelWidget != null) ...[
                  SizedBox(width: sp.sp2),
                  DefaultTextStyle(
                    style: TextStyle(fontSize: 13, color: textColor),
                    child: labelWidget,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * (2.5 / 12), size.height * (6.4 / 12))
      ..lineTo(size.width * (5.0 / 12), size.height * (9.0 / 12))
      ..lineTo(size.width * (9.5 / 12), size.height * (3.0 / 12));

    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
