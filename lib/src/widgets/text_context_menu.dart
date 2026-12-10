import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import 'context_menu.dart';

/// 当前是否为桌面平台。
/// Whether the current platform is a desktop platform.
bool get _isDesktop =>
    defaultTargetPlatform == TargetPlatform.windows ||
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.linux;

/// 文本控件的统一上下文菜单构建器。
/// Shared context menu builder for text widgets.
///
/// 桌面端使用 [CContextMenuPanel] 弹出与应用一致的毛玻璃菜单；
/// 移动端沿用系统选择工具栏。菜单项按 [EditableTextState] 的可编辑、
/// 可选中状态自动取舍。
/// Desktop uses [CContextMenuPanel]; mobile keeps the system selection
/// toolbar. Entries follow the editable/selection state of
/// [EditableTextState].
Widget buildCTextContextMenu(
  BuildContext context,
  EditableTextState editableTextState,
) {
  final localizations = MaterialLocalizations.of(context);
  final hasSelection =
      !editableTextState.textEditingValue.selection.isCollapsed;
  final canCut = hasSelection && editableTextState.cutEnabled;
  final canCopy = hasSelection && editableTextState.copyEnabled;
  // 粘贴可用性依赖异步剪贴板状态，菜单同步构建时通常尚未返回；
  // 可编辑控件一律提供粘贴，空剪贴板由粘贴动作自行忽略。
  // Paste availability depends on the asynchronous clipboard status, which is
  // usually still pending when the menu builds synchronously; editable fields
  // always offer paste, and pasting an empty clipboard is a no-op.
  final canPaste = !editableTextState.widget.readOnly;
  final canSelectAll = editableTextState.selectAllEnabled;

  if (!_isDesktop) {
    final buttonItems = <ContextMenuButtonItem>[
      if (canCut)
        ContextMenuButtonItem(
          onPressed: () {
            editableTextState.cutSelection(SelectionChangedCause.toolbar);
          },
          type: ContextMenuButtonType.cut,
        ),
      if (canCopy)
        ContextMenuButtonItem(
          onPressed: () {
            editableTextState.copySelection(SelectionChangedCause.toolbar);
          },
          type: ContextMenuButtonType.copy,
        ),
      if (canPaste)
        ContextMenuButtonItem(
          onPressed: () {
            editableTextState.pasteText(SelectionChangedCause.toolbar);
          },
          type: ContextMenuButtonType.paste,
        ),
      if (canSelectAll)
        ContextMenuButtonItem(
          onPressed: () {
            editableTextState.selectAll(SelectionChangedCause.toolbar);
          },
          type: ContextMenuButtonType.selectAll,
        ),
    ];
    if (buttonItems.isEmpty) {
      return const SizedBox.shrink();
    }
    return AdaptiveTextSelectionToolbar.buttonItems(
      anchors: editableTextState.contextMenuAnchors,
      buttonItems: buttonItems,
    );
  }

  final entries = <CMenuEntry>[
    if (canCut)
      CMenuEntry.item(
        label: localizations.cutButtonLabel,
        icon: const Icon(Icons.content_cut),
        onTap: () {
          editableTextState.cutSelection(SelectionChangedCause.toolbar);
        },
      ),
    if (canCopy)
      CMenuEntry.item(
        label: localizations.copyButtonLabel,
        icon: const Icon(Icons.copy),
        onTap: () {
          editableTextState.copySelection(SelectionChangedCause.toolbar);
        },
      ),
    if (canPaste)
      CMenuEntry.item(
        label: localizations.pasteButtonLabel,
        icon: const Icon(Icons.content_paste),
        onTap: () {
          editableTextState.pasteText(SelectionChangedCause.toolbar);
        },
      ),
    if (canSelectAll)
      CMenuEntry.item(
        label: localizations.selectAllButtonLabel,
        icon: const Icon(Icons.select_all),
        onTap: () {
          editableTextState.selectAll(SelectionChangedCause.toolbar);
        },
      ),
  ];
  if (entries.isEmpty) {
    return const SizedBox.shrink();
  }

  final anchor = editableTextState.contextMenuAnchors.primaryAnchor;
  // 框架同步取用 builder 返回值，自定义菜单依赖 Overlay 异步弹出：
  // 先返回空占位，帧末收回系统工具栏并打开自定义菜单。
  // The framework consumes the builder result synchronously while the custom
  // menu is inserted into the Overlay asynchronously: return an empty
  // placeholder, then hide the system toolbar and open the custom menu after
  // the frame.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) {
      return;
    }
    CContextMenuPanel.show(
      context,
      globalPosition: anchor,
      entries: entries,
    );
    editableTextState.hideToolbar();
  });
  return const SizedBox.shrink();
}
