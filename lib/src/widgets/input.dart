import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../theme/theme_context.dart';
import 'text_field.dart';
import 'tooltip.dart';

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
    this.clearable = false,
    this.clearTooltip,
    this.onClear,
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
        assert(minLines == null || maxLines == null || minLines <= maxLines),
        assert(trailing == null || !clearable);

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

  /// 文本非空时展示内置清除按钮；与 [trailing] 互斥。
  /// Shows a built-in clear button while the text is non-empty; mutually exclusive with [trailing].
  final bool clearable;

  /// 清除按钮的气泡提示文案，为空时不展示。
  /// Tooltip text for the built-in clear button; hidden when null.
  final String? clearTooltip;

  /// 清除文本后的回调，用于同步外部筛选状态。
  /// Called after the text is cleared so callers can sync external filter state.
  final VoidCallback? onClear;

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

  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
    _focused = _focusNode.hasFocus;
    _controller.addListener(_onTextChange);
    _hasText = _controller.text.isNotEmpty;
  }

  @override
  void didUpdateWidget(covariant CInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _ownedController)?.removeListener(_onTextChange);
      _controller.addListener(_onTextChange);
      _hasText = _controller.text.isNotEmpty;
    } else if (widget.clearable != oldWidget.clearable) {
      _hasText = _controller.text.isNotEmpty;
    }
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocus).removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
      _focused = _focusNode.hasFocus;
    }
  }

  void _onFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  /// 文本非空状态变化时刷新清除按钮。
  /// Refresh the clear button when the text emptiness changes.
  void _onTextChange() {
    if (!widget.clearable) {
      return;
    }
    final hasText = _controller.text.isNotEmpty;
    if (mounted && hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  /// 内置清除按钮仅在可编辑且文本非空时展示。
  /// The built-in clear button shows only while editable and non-empty.
  bool get _showClearButton =>
      widget.clearable && _hasText && widget.enabled && !widget.readOnly;

  @override
  void dispose() {
    (widget.controller ?? _ownedController)?.removeListener(_onTextChange);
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

    // 单行输入保留触控高度，多行输入继续由行数决定高度。
    // Single-line inputs keep a touch height; multiline inputs follow line count.
    final field = AnimatedContainer(
      constraints: context.cControls.touch && !widget.multiline
          ? BoxConstraints(minHeight: context.cControls.pickerHeight) : null,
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
            child: CTextField(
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
            )
          else if (_showClearButton)
            Padding(
              padding: EdgeInsets.only(right: sp.sp1),
              child: _InputClearButton(
                tooltip: widget.clearTooltip,
                onPressed: () {
                  _controller.clear();
                  widget.onClear?.call();
                },
              ),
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

/// 输入框内置清除按钮。
/// Built-in clear button for the input.
class _InputClearButton extends StatefulWidget {
  const _InputClearButton({
    this.tooltip,
    required this.onPressed,
  });

  final String? tooltip;
  final VoidCallback onPressed;

  @override
  State<_InputClearButton> createState() => _InputClearButtonState();
}

class _InputClearButtonState extends State<_InputClearButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final motion = context.cMotion;

    Widget button = AnimatedContainer(
      duration: motion.micro,
      curve: motion.ease,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: _hovered ? colors.stateHover : Colors.transparent,
        borderRadius: radii.borderFull,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          splashColor: colors.ink.withValues(alpha: 0.12),
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,
          mouseCursor: SystemMouseCursors.click,
          onHover: (value) {
            if (mounted) setState(() => _hovered = value);
          },
          onTap: widget.onPressed,
          child: Center(
            child: Icon(
              Icons.close,
              size: 16,
              color: _hovered ? colors.ink2 : colors.faint,
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      button = CTooltip(message: widget.tooltip!, child: button);
    }

    return Semantics(button: true, child: button);
  }
}
