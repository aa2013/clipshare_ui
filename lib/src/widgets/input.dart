import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/theme_context.dart';

/// 无边框填充输入框。
/// Borderless filled text field.
class CInput extends StatefulWidget {
  const CInput({
    super.key,
    this.controller,
    this.focusNode,
    this.initialValue,
    this.placeholder,
    this.label,
    this.prefixIcon,
    this.trailing,
    this.mono = false,
    this.multiline = false,
    this.enabled = true,
    this.readOnly = false,
    this.errorText,
    this.minLines,
    this.maxLines,
    this.autofocus = false,
    this.keyboardType,
    this.inputFormatters,
    this.fillColor,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
  })  : assert(minLines == null || minLines > 0),
        assert(maxLines == null || maxLines > 0),
        assert(minLines == null || maxLines == null || minLines <= maxLines);

  final TextEditingController? controller;

  /// 外部持有的焦点节点，用于在焦点变化时联动外部状态。
  /// Externally owned focus node so callers can react to focus changes.
  final FocusNode? focusNode;

  final String? initialValue;
  final String? placeholder;
  final String? label;
  final Widget? prefixIcon;

  /// 行尾插槽，例如清空按钮。
  /// Trailing slot, e.g. a clear button.
  final Widget? trailing;

  /// 填充底色覆盖值，为空时取 [surface2]。
  /// Fill color override; defaults to [surface2].
  final Color? fillColor;

  /// 点击输入区回调。
  /// Called when the input area is tapped.
  final VoidCallback? onTap;

  final bool mono;
  final bool multiline;
  final bool enabled;

  /// 只读：可选中复制，不接受输入。
  /// Read-only: selectable and copyable, but not editable.
  final bool readOnly;

  /// 校验错误文案；非空时描边转危险色并在下方展示。
  /// Validation message; when non-null the border turns danger and the message shows below.
  final String? errorText;

  /// 文本行数范围；为空时单行，[multiline] 为 true 时默认 3~6 行。
  /// Line range; defaults to one line, or 3–6 lines when [multiline] is true.
  final int? minLines;
  final int? maxLines;

  /// 挂载后自动获取焦点；模态输入框打开即可输入。
  /// Requests focus right after mount so modal inputs are ready for typing.
  final bool autofocus;

  /// 软键盘类型，例如端口输入使用数字键盘。
  /// Soft keyboard type, e.g. a numeric keyboard for port fields.
  final TextInputType? keyboardType;

  /// 输入过滤规则；与 [keyboardType] 不同，它同时约束物理键盘与粘贴内容。
  /// Input filters; unlike [keyboardType] they also constrain hardware keyboards and pastes.
  final List<TextInputFormatter>? inputFormatters;

  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<CInput> createState() => _CInputState();
}

class _CInputState extends State<CInput> {
  final FocusNode _ownedFocus = FocusNode();
  TextEditingController? _ownedController;
  bool _focused = false;

  FocusNode get _focusNode => widget.focusNode ?? _ownedFocus;

  TextEditingController get _controller =>
      widget.controller ??
      (_ownedController ??= TextEditingController(text: widget.initialValue));

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    _focused = _focusNode.hasFocus;
  }

  @override
  void didUpdateWidget(covariant CInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode == oldWidget.focusNode) {
      return;
    }
    (oldWidget.focusNode ?? _ownedFocus).removeListener(_onFocusChange);
    _focusNode.addListener(_onFocusChange);
    _focused = _focusNode.hasFocus;
  }

  void _onFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _ownedFocus.dispose();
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
        color: widget.fillColor ?? colors.surface2,
        borderRadius: radii.borderMd,
        border: Border.all(
          color: widget.errorText != null
              ? colors.danger
              : _focused
              ? colors.brand
              : colors.brand.withValues(alpha: 0),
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
              readOnly: widget.readOnly,
              autofocus: widget.autofocus,
              keyboardType: widget.keyboardType,
              inputFormatters: widget.inputFormatters,
              minLines: widget.minLines ?? (widget.multiline ? 3 : 1),
              maxLines: widget.maxLines ?? (widget.multiline ? 6 : 1),
              onTap: widget.onTap,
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
          if (widget.trailing != null)
            Padding(
              padding: EdgeInsets.only(right: sp.sp2),
              child: widget.trailing!,
            ),
        ],
      ),
    );

    final Widget content;
    if (widget.label == null) {
      content = field;
    } else {
      content = Column(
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

    final errorText = widget.errorText;
    if (errorText == null) {
      return content;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        content,
        Padding(
          padding: EdgeInsets.only(left: sp.sp1, top: sp.sp1),
          child: Text(
            errorText,
            style: TextStyle(fontSize: 12, color: colors.danger),
          ),
        ),
      ],
    );
  }
}
