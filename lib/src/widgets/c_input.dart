import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Borderless filled text field with animated 1.5px brand focus ring.
class CInput extends StatefulWidget {
  const CInput({
    super.key,
    this.controller,
    this.initialValue,
    this.placeholder,
    this.label,
    this.prefixIcon,
    this.mono = false,
    this.multiline = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? placeholder;
  final String? label;
  final Widget? prefixIcon;
  final bool mono;
  final bool multiline;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<CInput> createState() => _CInputState();
}

class _CInputState extends State<CInput> {
  final FocusNode _focusNode = FocusNode();
  TextEditingController? _ownedController;
  bool _focused = false;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;

    final field = AnimatedContainer(
      duration: motion.trans,
      curve: motion.ease,
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: radii.borderMd,
        border: Border.all(
          color: _focused ? colors.brand : colors.brand.withValues(alpha: 0),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: widget.multiline
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (widget.prefixIcon != null)
            Padding(
              padding: EdgeInsets.only(
                left: sp.sp3,
                top: widget.multiline ? sp.sp2 : 0,
              ),
              child: IconTheme(
                data: IconThemeData(size: sp.iconSm, color: colors.faint),
                child: widget.prefixIcon!,
              ),
            ),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              enabled: widget.enabled,
              minLines: widget.multiline ? 3 : 1,
              maxLines: widget.multiline ? 6 : 1,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              style: TextStyle(
                fontFamily: widget.mono ? 'monospace' : null,
                fontSize: widget.mono ? 13 : 14,
                color: widget.enabled ? colors.ink : colors.faint,
                height: 1.35,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: widget.placeholder,
                hintStyle: TextStyle(
                  fontFamily: widget.mono ? 'monospace' : null,
                  fontSize: widget.mono ? 13 : 14,
                  color: colors.faint,
                ),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: widget.prefixIcon != null ? sp.sp2 : sp.sp3,
                  vertical: sp.sp2,
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (widget.label == null) return field;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(left: sp.sp1, bottom: sp.sp1),
          child: Text(
            widget.label!,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ),
        field,
      ],
    );
  }
}
