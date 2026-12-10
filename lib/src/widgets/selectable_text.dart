import 'package:material_ui/material_ui.dart';

import 'text_context_menu.dart';

/// 可选择文本：桌面端右键菜单使用 [CContextMenuPanel]。
/// Selectable text whose desktop context menu uses [CContextMenuPanel].
///
/// 用法与 [SelectableText] 一致；文本选择菜单自动替换为应用统一风格。
/// Behaves like [SelectableText], with the text selection menu replaced by the
/// shared app-styled menu.
class CSelectableText extends SelectableText {
  const CSelectableText(
    super.data, {
    super.key,
    super.focusNode,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textDirection,
    super.textScaler,
    super.showCursor,
    super.autofocus,
    super.minLines,
    super.maxLines,
    super.cursorWidth,
    super.cursorHeight,
    super.cursorRadius,
    super.cursorColor,
    super.selectionColor,
    super.selectionHeightStyle,
    super.selectionWidthStyle,
    super.dragStartBehavior,
    super.enableInteractiveSelection,
    super.selectionControls,
    super.onTap,
    super.scrollPhysics,
    super.scrollBehavior,
    super.semanticsLabel,
    super.textHeightBehavior,
    super.textWidthBasis,
    super.onSelectionChanged,
    super.magnifierConfiguration,
  }) : super(contextMenuBuilder: buildCTextContextMenu);

  const CSelectableText.rich(
    super.textSpan, {
    super.key,
    super.focusNode,
    super.style,
    super.strutStyle,
    super.textAlign,
    super.textDirection,
    super.textScaler,
    super.showCursor,
    super.autofocus,
    super.minLines,
    super.maxLines,
    super.cursorWidth,
    super.cursorHeight,
    super.cursorRadius,
    super.cursorColor,
    super.selectionColor,
    super.selectionHeightStyle,
    super.selectionWidthStyle,
    super.dragStartBehavior,
    super.enableInteractiveSelection,
    super.selectionControls,
    super.onTap,
    super.scrollPhysics,
    super.scrollBehavior,
    super.semanticsLabel,
    super.textHeightBehavior,
    super.textWidthBasis,
    super.onSelectionChanged,
    super.magnifierConfiguration,
  }) : super.rich(contextMenuBuilder: buildCTextContextMenu);
}
