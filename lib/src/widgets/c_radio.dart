import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/c_theme_context.dart';

/// Per-radio registration for group keyboard navigation. The web relies on
/// native `<input type=radio>` for arrow-key cycling; Flutter recreates it
/// from this registry.
class CRadioGroupEntry<T> {
  CRadioGroupEntry(this.value, this.focusNode, this.enabled);

  /// Kept in sync when the CRadio widget is rebuilt with another value.
  T value;
  final FocusNode focusNode;
  final bool Function() enabled;
}

/// Shared state holder for CRadioGroup.
class CRadioGroupScope<T> extends InheritedWidget {
  const CRadioGroupScope({
    super.key,
    required this.groupValue,
    required this.disabled,
    required this.onSelect,
    required this.entries,
    required this.register,
    required this.unregister,
    required super.child,
  });

  final T? groupValue;
  final bool disabled;
  final ValueChanged<T> onSelect;
  final List<CRadioGroupEntry<T>> entries;
  final void Function(CRadioGroupEntry<T>) register;
  final void Function(CRadioGroupEntry<T>) unregister;

  static CRadioGroupScope<T>? maybeOf<T>(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CRadioGroupScope<T>>();
  }

  @override
  bool updateShouldNotify(covariant CRadioGroupScope<T> oldWidget) {
    return groupValue != oldWidget.groupValue || disabled != oldWidget.disabled;
  }
}

/// Radio group holding the active selected value.
class CRadioGroup<T> extends StatefulWidget {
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
  State<CRadioGroup<T>> createState() => _CRadioGroupState<T>();
}

class _CRadioGroupState<T> extends State<CRadioGroup<T>> {
  // Owned by the state so the registry survives rebuilds of the group.
  final List<CRadioGroupEntry<T>> _entries = [];

  void _register(CRadioGroupEntry<T> entry) => _entries.add(entry);
  void _unregister(CRadioGroupEntry<T> entry) => _entries.remove(entry);

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return CRadioGroupScope<T>(
      groupValue: widget.value,
      disabled: widget.disabled,
      onSelect: widget.onChanged,
      entries: _entries,
      register: _register,
      unregister: _unregister,
      child: widget.direction == Axis.horizontal
          ? Wrap(spacing: sp.sp2, runSpacing: sp.sp1, children: widget.children)
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < widget.children.length; i++) ...[
                  if (i > 0) SizedBox(height: sp.sp1),
                  widget.children[i],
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
  late final FocusNode _focusNode;
  CRadioGroupScope<T>? _scope;
  CRadioGroupEntry<T>? _entry;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(debugLabel: 'CRadio');
    _focusNode.onKeyEvent = _onKey;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final group = CRadioGroupScope.maybeOf<T>(context);
    if (_scope == null && group != null) {
      _scope = group;
      _entry = CRadioGroupEntry<T>(widget.value, _focusNode, _isEnabled);
      group.register(_entry!);
    } else if (_entry != null) {
      _entry!.value = widget.value;
    }
  }

  bool _isEnabled() {
    final group = CRadioGroupScope.maybeOf<T>(context);
    return !widget.disabled && !(group?.disabled ?? false);
  }

  // Native radio parity: arrows cycle to the next/previous enabled option
  // (wrapping) and select it; disabled options are skipped.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final group = _scope;
    if (group == null || group.entries.length < 2) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    final forward =
        key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowRight;
    final backward =
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowLeft;
    if (!forward && !backward) return KeyEventResult.ignored;
    final entries = group.entries;
    final self = entries.indexWhere((e) => e.focusNode == _focusNode);
    if (self < 0) return KeyEventResult.ignored;
    final n = entries.length;
    var i = self;
    for (var step = 0; step < n - 1; step++) {
      i = (i + (forward ? 1 : -1) + n) % n;
      if (entries[i].enabled()) {
        entries[i].focusNode.requestFocus();
        group.onSelect(entries[i].value);
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _scope?.unregister(_entry!);
    _focusNode.dispose();
    super.dispose();
  }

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
      // Native radios take focus on click; without it arrow-key cycling
      // never starts after a mouse selection.
      _focusNode.requestFocus();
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
          focusNode: _focusNode,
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
