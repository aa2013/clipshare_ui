import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'button.dart';
import 'dialog.dart';
import 'fold.dart';
import 'row_tile.dart';

/// Flat option item for CPickerDialog.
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

/// Grouped option section for CPickerDialog.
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

/// Searchable single/multi-select picker dialog with flat or grouped options.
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
                          CFold(
                            open: _foldOpen[group.key] ?? true,
                            onChanged: (v) =>
                                setState(() => _foldOpen[group.key] = v),
                            title: group.suffix != null
                                ? '${group.title} · ${group.suffix}'
                                : group.title,
                            icon: group.icon,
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
                              label: 'Create "$createName"',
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
        // web 选项行 hover/选中底都是 micro 动画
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
                    Text(
                      option.sub!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: selected ? colors.brandSoftInk : colors.muted,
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

/// 选择弹窗 footer：右对齐取消/确认按钮行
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
