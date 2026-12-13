import 'package:material_ui/material_ui.dart';

import '../theme/spacings.dart';
import '../theme/theme_context.dart';
import 'picker_dialog.dart';
import 'popover.dart';
import 'row_tile.dart';

/// 时、分候选列同时可见的行数，选中项落在中间一行。
/// Rows visible in each time column; the selected value sits in the middle.
const int _visibleRows = 5;

/// 一天中的时刻（24 小时制，精确到分）。
/// A time of day on a 24-hour clock, to the minute.
@immutable
class CTime {
  const CTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour < 24),
      assert(minute >= 0 && minute < 60);

  final int hour;
  final int minute;

  /// `HH:mm` 文本。
  /// `HH:mm` text.
  String format() {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  bool operator ==(Object other) =>
      other is CTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

/// 时间选择输入框：字段展示 `HH:mm`，点击弹出时、分两列选择。
/// Time picker field: shows `HH:mm` and opens hour/minute columns on tap.
///
/// 只提供 24 小时制；时刻总是有值，不设清除按钮。
/// 24-hour clock only; the time always has a value, so there is no clear button.
class CTimePicker extends StatelessWidget {
  const CTimePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Confirm',
  });

  final CTime value;
  final ValueChanged<CTime> onChanged;
  final String cancelLabel;
  final String confirmLabel;

  /// 弹层高度上限：候选列高度加上头部预览、底部按钮与内边距。
  /// Popover height cap: the column height plus the header preview, footer
  /// buttons and paddings.
  static double _maxHeight(CControlSizes controls) =>
      _visibleRows * controls.timeRow + (controls.touch ? 120 : 90);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final controls = context.cControls;
    final material = context.cMaterial;

    return CPopover(
      minWidth: controls.timePickerWidth,
      maxWidth: controls.timePickerWidth,
      maxHeight: _maxHeight(controls),
      color: colors.resolvePickerBg(material.useBlur),
      sigma: 7,
      borderRadius: radii.borderLg,
      triggerBuilder: (context, open, toggle) {
        return CPickerField(
          open: open,
          onTap: toggle,
          // 字段内容自带 Flexible，须作为 Row 的直接子项。
          // The field content carries a Flexible, so it must sit directly in a Row.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CPickerFieldContent(
                child: CPickerFieldValue(
                  icon: Icons.schedule,
                  label: value.format(),
                  empty: false,
                ),
              ),
            ],
          ),
        );
      },
      contentBuilder: (context, close) => _TimePopoverBody(
        initial: value,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        onCancel: close,
        onConfirm: (picked) {
          onChanged(picked);
          close();
        },
      ),
    );
  }
}

class _TimePopoverBody extends StatefulWidget {
  const _TimePopoverBody({
    required this.initial,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  final CTime initial;
  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final ValueChanged<CTime> onConfirm;

  @override
  State<_TimePopoverBody> createState() => _TimePopoverBodyState();
}

class _TimePopoverBodyState extends State<_TimePopoverBody> {
  late int _hour;
  late int _minute;

  @override
  void initState() {
    super.initState();
    _hour = widget.initial.hour;
    _minute = widget.initial.minute;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    final controls = context.cControls;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          CTime(hour: _hour, minute: _minute).format(),
          style: TextStyle(
            fontSize: controls.calendarHeaderFont,
            fontWeight: FontWeight.w600,
            color: colors.ink,
          ),
        ),
        SizedBox(height: sp.sp2),
        Row(
          children: [
            Expanded(
              child: _TimeColumn(
                count: Duration.hoursPerDay,
                selected: _hour,
                onPick: (value) => setState(() => _hour = value),
              ),
            ),
            SizedBox(width: sp.sp2),
            Expanded(
              child: _TimeColumn(
                count: Duration.minutesPerHour,
                selected: _minute,
                onPick: (value) => setState(() => _minute = value),
              ),
            ),
          ],
        ),
        SizedBox(height: sp.sp2),
        CPickerFooter(
          cancelLabel: widget.cancelLabel,
          confirmLabel: widget.confirmLabel,
          onCancel: widget.onCancel,
          onConfirm: () =>
              widget.onConfirm(CTime(hour: _hour, minute: _minute)),
        ),
      ],
    );
  }
}

/// 时或分候选列：取值 0..[count]-1，列表可滚动，点选一行即选中。
/// Hour or minute column: values 0..[count]-1 in a scrollable list; tapping a
/// row selects it.
class _TimeColumn extends StatefulWidget {
  const _TimeColumn({
    required this.count,
    required this.selected,
    required this.onPick,
  });

  final int count;
  final int selected;
  final ValueChanged<int> onPick;

  @override
  State<_TimeColumn> createState() => _TimeColumnState();
}

class _TimeColumnState extends State<_TimeColumn> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController(initialScrollOffset: _offsetOf(widget.selected));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 让 [value] 落在中间一行所需的偏移；靠近两端时贴边，不越界滚动。
  /// Offset that centers [value]; near either end it stops at the scroll limit.
  double _offsetOf(int value) {
    final rowHeight = CControlSizes.current.timeRow;
    final maxOffset = (widget.count - _visibleRows) * rowHeight;
    final centered = (value - _visibleRows ~/ 2) * rowHeight;
    return centered.clamp(0.0, maxOffset);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final controls = context.cControls;

    return SizedBox(
      height: _visibleRows * controls.timeRow,
      child: ListView.builder(
        // 弹层内列表不继承页面安全区留白。
        // The embedded list does not inherit page safe-area padding.
        padding: EdgeInsets.zero,
        controller: _controller,
        itemExtent: controls.timeRow,
        itemCount: widget.count,
        itemBuilder: (context, index) {
          final selected = index == widget.selected;
          final fg = selected ? colors.brandSoftInk : colors.ink;
          return CRowTile(
            radius: radii.borderMd,
            height: controls.timeRow,
            selected: selected,
            selectedTint: colors.brandSoft,
            hoverTint: colors.stateHover,
            splashColor: fg.withValues(alpha: 0.14),
            onTap: () => widget.onPick(index),
            child: Center(
              child: Text(
                index.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: controls.pickerFont,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: fg,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
