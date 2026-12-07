import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'button.dart';
import 'dialog.dart';
import 'fold.dart';
import 'row_tile.dart';
import 'tooltip.dart';

/// 分组折叠块底部间距。
/// Bottom gap between grouped sections.
const double _foldGap = 2;

/// 扁平选项项。
/// A flat picker option.
class CPickerOption {
  const CPickerOption({
    required this.key,
    required this.label,
    this.sub,
    this.icon,
  });

  final String key;
  final String label;
  final String? sub;
  final Widget? icon;
}

/// 分组选项段。
/// A grouped picker section.
class CPickerGroup {
  const CPickerGroup({
    required this.key,
    required this.title,
    required this.options,
    this.icon,
    this.suffix,
  });

  final String key;
  final String title;
  final List<CPickerOption> options;
  final Widget? icon;
  final String? suffix;
}

/// 可搜索的单选/多选选择弹窗。
/// A searchable single/multi-select picker dialog.
class CPickerDialog extends StatefulWidget {
  const CPickerDialog({
    super.key,
    required this.open,
    required this.title,
    this.options = const [],
    this.groups = const [],
    this.selected = const [],
    this.multiple = true,
    this.searchable = true,
    this.creatable = false,
    this.searchHint = 'Search...',
    this.emptyText = 'No matches',
    this.cancelText = 'Cancel',
    this.confirmText = 'Confirm',
    this.createLabelBuilder,
    required this.onCommit,
    required this.onClose,
  });

  final bool open;
  final String title;
  final List<CPickerOption> options;
  final List<CPickerGroup> groups;
  final List<String> selected;
  final bool multiple;
  final bool searchable;
  final bool creatable;
  final String searchHint;
  final String emptyText;
  final String cancelText;
  final String confirmText;

  /// 创建行文案生成器；为空时使用 `Create "name"`。
  /// Builds the create-row label; falls back to `Create "name"` when null.
  final String Function(String name)? createLabelBuilder;

  final ValueChanged<List<String>> onCommit;
  final VoidCallback onClose;

  @override
  State<CPickerDialog> createState() => _CPickerDialogState();
}

class _CPickerDialogState extends State<CPickerDialog> {
  late List<String> _local;
  String _query = '';
  final Map<String, bool> _foldOpen = {};
  final List<CPickerOption> _created = [];
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _local = [...widget.selected];
    _searchCtrl = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant CPickerDialog oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && !oldWidget.open) {
      _local = [...widget.selected];
      _query = '';
      _foldOpen.clear();
      _created.clear();
      _searchCtrl.clear();
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matches(CPickerOption opt) {
    final kw = _query.trim().toLowerCase();
    if (kw.isEmpty) return true;
    return '${opt.label} ${opt.sub ?? ''}'.toLowerCase().contains(kw);
  }

  void _toggle(String key) {
    setState(() {
      if (!widget.multiple) {
        _local = [key];
      } else if (_local.contains(key)) {
        _local = _local.where((e) => e != key).toList();
      } else {
        _local = [..._local, key];
      }
    });
  }

  void _createOption(String name) {
    final opt = CPickerOption(key: name, label: name);
    setState(() {
      _created.add(opt);
      _local = widget.multiple ? [..._local, opt.key] : [opt.key];
      _query = '';
      _searchCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    final allFlat = [..._created, ...widget.options];
    final filteredFlat = allFlat.where(_matches).toList();
    final filteredGroups = widget.groups
        .map(
          (g) => CPickerGroup(
            key: g.key,
            title: g.title,
            icon: g.icon,
            suffix: g.suffix,
            options: g.options.where(_matches).toList(),
          ),
        )
        .where((g) => g.options.isNotEmpty)
        .toList();

    final createName = _query.trim().replaceFirst(RegExp(r'^#'), '');
    final canCreate =
        widget.creatable &&
        widget.groups.isEmpty &&
        createName.isNotEmpty &&
        !allFlat.any(
          (o) => o.label.trim().toLowerCase() == createName.toLowerCase(),
        );

    final hasResults = widget.groups.isNotEmpty
        ? filteredGroups.isNotEmpty
        : filteredFlat.isNotEmpty;

    return CDialog(
      open: widget.open,
      title: widget.title,
      maxHeight: 460,
      onClose: widget.onClose,
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.searchable) ...[
            TextField(
              controller: _searchCtrl,
              onChanged: (value) => setState(() => _query = value),
              style: TextStyle(fontSize: 13, color: colors.ink),
              decoration: InputDecoration(
                hintText: widget.searchHint,
                hintStyle: TextStyle(fontSize: 13, color: colors.faint),
                filled: true,
                fillColor: colors.surface2,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: sp.sp3,
                  vertical: sp.sp2,
                ),
                border: OutlineInputBorder(
                  borderRadius: radii.borderLg,
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: radii.borderLg,
                  borderSide: BorderSide(color: colors.brand, width: 1.5),
                ),
              ),
            ),
            SizedBox(height: sp.sp2),
          ],
          Flexible(
            child: !hasResults && !canCreate
                ? Padding(
                    padding: EdgeInsets.all(sp.sp3),
                    child: Text(
                      widget.emptyText,
                      style: TextStyle(fontSize: 13, color: colors.faint),
                    ),
                  )
                : ListView(
                    shrinkWrap: true,
                    children: [
                      if (widget.groups.isNotEmpty)
                        for (final group in filteredGroups)
                          Padding(
                            padding: const EdgeInsets.only(bottom: _foldGap),
                            child: CFold(
                              open: _foldOpen[group.key] ?? true,
                              onChanged: (v) =>
                                  setState(() => _foldOpen[group.key] = v),
                              title: group.suffix != null
                                  ? '${group.title} · ${group.suffix}'
                                  : group.title,
                              icon: group.icon,
                              child: Padding(
                                padding: EdgeInsets.only(
                                  top: sp.sp1,
                                  bottom: _foldGap,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final opt in group.options)
                                      _PickerRow(
                                        option: opt,
                                        selected: _local.contains(opt.key),
                                        onTap: () => _toggle(opt.key),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          )
                      else ...[
                        for (final opt in filteredFlat)
                          _PickerRow(
                            option: opt,
                            selected: _local.contains(opt.key),
                            onTap: () => _toggle(opt.key),
                          ),
                        if (canCreate)
                          _PickerRow(
                            option: CPickerOption(
                              key: createName,
                              label:
                                  widget.createLabelBuilder?.call(createName) ??
                                  'Create "$createName"',
                              icon: Icon(
                                Icons.add,
                                size: sp.iconSm,
                                color: colors.brand,
                              ),
                            ),
                            selected: false,
                            accentLabel: true,
                            onTap: () => _createOption(createName),
                          ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      actions: [
        CButton(
          label: widget.cancelText,
          tone: CButtonTone.plain,
          onPressed: widget.onClose,
        ),
        CButton(
          label: widget.confirmText,
          onPressed: () {
            widget.onCommit([..._local]);
            widget.onClose();
          },
        ),
      ],
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.option,
    required this.selected,
    required this.onTap,
    this.accentLabel = false,
  });

  final CPickerOption option;
  final bool selected;
  final VoidCallback onTap;
  final bool accentLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    final fg = selected
        ? colors.brandSoftInk
        : accentLabel
        ? colors.brand
        : colors.ink;

    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: CRowTile(
        radius: radii.borderLg,
        animated: true,
        hoverTint: colors.stateHover,
        selected: selected,
        selectedTint: colors.brandSoft,
        splashColor: fg.withValues(alpha: 0.14),
        onTap: onTap,
        padding: EdgeInsets.symmetric(
          horizontal: sp.sp2,
          vertical: option.sub != null ? sp.sp2 : sp.sp1,
        ),
        child: Row(
          children: [
            if (option.icon != null) ...[
              SizedBox(
                width: option.sub != null ? 32 : 24,
                height: option.sub != null ? 32 : 24,
                child: Center(child: option.icon),
              ),
              SizedBox(width: sp.sp3),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: fg,
                    ),
                  ),
                  if (option.sub != null)
                    // 次行多为长路径，超宽省略后用气泡补全内容。
                    // The sub line is often a long path; show it fully in a tooltip when truncated.
                    CTooltip(
                      message: option.sub,
                      child: Text(
                        option.sub!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: selected ? colors.brandSoftInk : colors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check, size: sp.iconSm, color: colors.brandSoftInk),
          ],
        ),
      ),
    );
  }
}

/// 选择弹窗底部按钮行。
/// Picker dialog footer button row.
class CPickerFooter extends StatelessWidget {
  const CPickerFooter({
    super.key,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        CButton(
          label: cancelLabel,
          size: CButtonSize.sm,
          tone: CButtonTone.plain,
          onPressed: onCancel,
        ),
        SizedBox(width: sp.sp1),
        CButton(
          label: confirmLabel,
          size: CButtonSize.sm,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}

/// 选择器字段整体壳：底色与水波纹承载在壳上（点任一处波纹铺满整条，
/// 内嵌清除钮自身点按仍在钮内起波），hover/展开时加深一档。
/// Picker field shell; fill and splash live here (one ripple across the
/// whole field, the embedded clear button ripples inside itself),
/// and it deepens on hover or open.
class CPickerField extends StatefulWidget {
  const CPickerField({
    super.key,
    required this.open,
    required this.onTap,
    required this.child,
  });

  final bool open;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<CPickerField> createState() => _CPickerFieldState();
}

class _CPickerFieldState extends State<CPickerField> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final motion = context.cMotion;
    return MouseRegion(
      onEnter: (_) { if (mounted) setState(() => _hovered = true); },
      onExit: (_) { if (mounted) setState(() => _hovered = false); },
      child: AnimatedContainer(
        duration: motion.micro,
        curve: motion.ease,
        height: 32,
        decoration: BoxDecoration(
          color: (_hovered || widget.open) ? colors.surface3 : colors.surface2,
          borderRadius: radii.borderMd,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: radii.borderMd,
            splashColor: colors.ink.withValues(alpha: 0.14),
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// 字段内容：两侧留白、贴内容宽；点按与水波纹在整体壳上。
/// Field content; padding here, tap and splash live on the shell.
class CPickerFieldContent extends StatelessWidget {
  const CPickerFieldContent({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return Flexible(
      child: Container(
        height: 32,
        padding: EdgeInsets.symmetric(horizontal: sp.sp3),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          child: child,
        ),
      ),
    );
  }
}

/// 字段值：日历图标 + 文本。
/// A field value: calendar icon plus text.
class CPickerFieldValue extends StatelessWidget {
  const CPickerFieldValue({
    super.key,
    required this.label,
    required this.empty,
  });

  final String label;
  final bool empty;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.calendar_month, size: sp.iconSm, color: colors.muted),
        SizedBox(width: sp.sp1),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              color: empty ? colors.faint : colors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
