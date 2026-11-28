import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Shared state holder for CRadioGroup.
class CRadioGroupScope<T> extends InheritedWidget {
  const CRadioGroupScope({
    super.key,
    required this.groupValue,
    required this.disabled,
    required this.onSelect,
    required super.child,
  });

  final T? groupValue;
  final bool disabled;
  final ValueChanged<T> onSelect;

  static CRadioGroupScope<T>? maybeOf<T>(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CRadioGroupScope<T>>();
  }

  @override
  bool updateShouldNotify(covariant CRadioGroupScope<T> oldWidget) {
    return groupValue != oldWidget.groupValue || disabled != oldWidget.disabled;
  }
}

/// Radio group holding the active selected value.
class CRadioGroup<T> extends StatelessWidget {
  const CRadioGroup({
    super.key,
    required this.value,
    required this.onChanged,
    required this.children,
    this.disabled = false,
    this.direction = Axis.vertical,
  });

  final T? value;
  final ValueChanged<T> onChanged;
  final List<Widget> children;
  final bool disabled;
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return CRadioGroupScope<T>(
      groupValue: value,
      disabled: disabled,
      onSelect: onChanged,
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

/// Borderless radio option matching ClipShare choice styling.
class CRadio<T> extends StatefulWidget {
  const CRadio({
    super.key,
    required this.value,
    this.groupValue,
    this.onChanged,
    this.disabled = false,
    this.label,
    this.child,
    this.useGradient,
  });

  final T value;
  final T? groupValue;
  final ValueChanged<T>? onChanged;
  final bool disabled;
  final String? label;
  final Widget? child;
  final bool? useGradient;

  @override
  State<CRadio<T>> createState() => _CRadioState<T>();
}

class _CRadioState<T> extends State<CRadio<T>> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final material = context.cMaterial;

    final group = CRadioGroupScope.maybeOf<T>(context);
    final activeValue = group != null ? group.groupValue : widget.groupValue;
    final checked = activeValue == widget.value;
    final isDisabled = widget.disabled || (group?.disabled ?? false);
    final gradientEnabled = material.resolveGradient(widget.useGradient);

    final BoxDecoration markDecoration;
    if (isDisabled) {
      markDecoration = BoxDecoration(
        color: colors.ink.withValues(alpha: checked ? 0.12 : 0.06),
        shape: BoxShape.circle,
      );
    } else if (checked) {
      markDecoration = BoxDecoration(
        gradient: colors.resolveBrandGradient(useGradient: gradientEnabled),
        shape: BoxShape.circle,
      );
    } else {
      markDecoration = BoxDecoration(
        color: colors.ink.withValues(alpha: _hovered ? 0.16 : 0.10),
        shape: BoxShape.circle,
      );
    }

    final dotColor = isDisabled ? colors.faint : colors.onBrand;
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
      if (group != null) {
        group.onSelect(widget.value);
      } else {
        widget.onChanged?.call(widget.value);
      }
    }

    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: checked,
      enabled: !isDisabled,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radii.borderMd,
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
                // Instant decoration swap (web background has no transition;
                // a color<->gradient lerp would flash through transparent).
                Container(
                  width: 18,
                  height: 18,
                  decoration: markDecoration,
                  child: Center(
                    child: AnimatedScale(
                      scale: checked ? 1.0 : 0.0,
                      duration: checked ? motion.microLg : motion.micro,
                      curve: checked ? motion.easePop : motion.ease,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                        ),
                      ),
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
