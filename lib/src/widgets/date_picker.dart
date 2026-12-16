import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'center_splash.dart';
import 'icon_button.dart';
import 'picker_dialog.dart';
import 'pop_transition.dart';
import 'popover.dart';
import 'range_band.dart';
import 'year_grid.dart';

/// 日期区间值。
/// Date range value.
class CDateRange {
  const CDateRange({this.start, this.end});

  final DateTime? start;
  final DateTime? end;
}

/// 单日期选择输入框。
/// Single date picker field.
class CDatePicker extends StatelessWidget {
  const CDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Select date',
    this.weekdayLabels,
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Confirm',
  });

  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final String placeholder;

  /// 周日开头的星期表头，缺省取 [MaterialLocalizations.narrowWeekdays]。
  /// 从周几开始展示由 [MaterialLocalizations.firstDayOfWeekIndex] 决定。
  /// Weekday headers starting with Sunday, defaulting to
  /// [MaterialLocalizations.narrowWeekdays]. The displayed first day follows
  /// [MaterialLocalizations.firstDayOfWeekIndex].
  final List<String>? weekdayLabels;
  final String cancelLabel;
  final String confirmLabel;

  String _format(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final controls = context.cControls;
    final material = context.cMaterial;

    return CPopover(
      // 七列日期保留触控宽度，面板高度允许完整显示六周。
      // Seven date columns keep touch sizing, with room for six weeks.
      minWidth: controls.touch ? controls.calendarWidth : 272,
      maxWidth: controls.calendarWidth,
      maxHeight: controls.calendarMaxHeight,
      color: colors.resolvePickerBg(material.useBlur),
      sigma: 7,
      borderRadius: radii.borderLg,
      triggerBuilder: (context, open, toggle) {
        return CPickerField(
          open: open,
          onTap: toggle,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CPickerFieldContent(
                child: CPickerFieldValue(
                  label: value != null ? _format(value!) : placeholder,
                  empty: value == null,
                ),
              ),
              if (value != null)
                CIconButton(
                  size: .sm,
                  icon: const Icon(Icons.close),
                  onPressed: () => onChanged(null),
                ),
            ],
          ),
        );
      },
      contentBuilder: (context, close) => _CalendarPopoverBody(
        initialStart: value,
        initialEnd: value,
        rangeMode: false,
        weekdayLabels: weekdayLabels,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        onCancel: close,
        onConfirm: (start, _) {
          onChanged(start);
          close();
        },
      ),
    );
  }
}

/// 日期区间选择输入框。
/// Date range picker field.
class CDateRangePicker extends StatelessWidget {
  const CDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.startPlaceholder = 'Start date',
    this.endPlaceholder = 'End date',
    this.weekdayLabels,
    this.cancelLabel = 'Cancel',
    this.confirmLabel = 'Confirm',
    this.stretch = false,
  });

  final CDateRange value;
  final ValueChanged<CDateRange> onChanged;
  final String startPlaceholder;
  final String endPlaceholder;

  /// 周日开头的星期表头，缺省取 [MaterialLocalizations.narrowWeekdays]。
  /// 从周几开始展示由 [MaterialLocalizations.firstDayOfWeekIndex] 决定。
  /// Weekday headers starting with Sunday, defaulting to
  /// [MaterialLocalizations.narrowWeekdays]. The displayed first day follows
  /// [MaterialLocalizations.firstDayOfWeekIndex].
  final List<String>? weekdayLabels;
  final String cancelLabel;
  final String confirmLabel;

  /// 触发字段是否撑满可用宽度：起止日期各占一半可分宽度，分隔符居中。
  /// Whether the trigger fills the available width, with start and end each
  /// taking half the shared space and the separator centered.
  final bool stretch;

  String _format(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final hasAny = value.start != null || value.end != null;
    final controls = context.cControls;
    final material = context.cMaterial;

    return CPopover(
      // 七列日期保留触控宽度，面板高度允许完整显示六周。
      // Seven date columns keep touch sizing, with room for six weeks.
      minWidth: controls.touch ? controls.calendarWidth : 272,
      maxWidth: controls.calendarWidth,
      maxHeight: controls.calendarMaxHeight,
      color: colors.resolvePickerBg(material.useBlur),
      sigma: 7,
      borderRadius: radii.borderLg,
      triggerBuilder: (context, open, toggle) {
        final axisSize = stretch ? MainAxisSize.max : MainAxisSize.min;
        // 铺满时两端各占一半宽度，分隔符落在中间；贴合内容时两端按内容宽度排布。
        // When stretched, each endpoint takes half the width with the separator
        // centered; otherwise endpoints keep their intrinsic width.
        Widget wrapEndpoint(Widget child) {
          if (stretch) {
            return Expanded(child: child);
          }
          return Flexible(child: child);
        }

        return CPickerField(
          open: open,
          onTap: toggle,
          child: Row(
            mainAxisSize: axisSize,
            children: [
              CPickerFieldContent(
                child: Row(
                  mainAxisSize: axisSize,
                  children: [
                    // 两端文本在清除按钮占位后按剩余宽度收缩。
                    // Endpoint text flexes within the space left by the clear button.
                    wrapEndpoint(
                      CPickerFieldValue(
                        label: value.start != null
                            ? _format(value.start!)
                            : startPlaceholder,
                        empty: value.start == null,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: sp.sp3),
                      child: Text(
                        '–',
                        style: TextStyle(fontSize: 13, color: colors.muted),
                      ),
                    ),
                    wrapEndpoint(
                      CPickerFieldValue(
                        label: value.end != null
                            ? _format(value.end!)
                            : endPlaceholder,
                        empty: value.end == null,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasAny)
                CIconButton(
                  size: .sm,
                  icon: const Icon(Icons.close),
                  onPressed: () => onChanged(const CDateRange()),
                ),
            ],
          ),
        );
      },
      contentBuilder: (context, close) => _CalendarPopoverBody(
        initialStart: value.start,
        initialEnd: value.end,
        rangeMode: true,
        weekdayLabels: weekdayLabels,
        cancelLabel: cancelLabel,
        confirmLabel: confirmLabel,
        onCancel: close,
        onConfirm: (start, end) {
          if (start != null && end != null) {
            onChanged(CDateRange(start: start, end: end));
          }
          close();
        },
      ),
    );
  }
}

class _CalendarPopoverBody extends StatefulWidget {
  const _CalendarPopoverBody({
    required this.initialStart,
    required this.initialEnd,
    required this.rangeMode,
    required this.weekdayLabels,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
  });

  final DateTime? initialStart;
  final DateTime? initialEnd;
  final bool rangeMode;
  final List<String>? weekdayLabels;
  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final void Function(DateTime? start, DateTime? end) onConfirm;

  @override
  State<_CalendarPopoverBody> createState() => _CalendarPopoverBodyState();
}

class _CalendarPopoverBodyState extends State<_CalendarPopoverBody> {
  late DateTime _month;
  DateTime? _start;
  DateTime? _end;
  bool _yearMode = false;

  @override
  void initState() {
    super.initState();
    final anchor = widget.initialStart ?? DateTime.now();
    _month = DateTime(anchor.year, anchor.month);
    _start = widget.initialStart;
    _end = widget.initialEnd;
  }

  void _pickDay(DateTime day) {
    setState(() {
      if (!widget.rangeMode) {
        _start = day;
        _end = day;
        return;
      }
      if (_start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _end = _start;
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final controls = context.cControls;
    final now = DateTime.now();

    // 周起始与星期表头跟随应用语言；传入的表头与 narrowWeekdays 一样周日开头。
    // Week start and weekday headers follow the app locale. Custom headers are
    // Sunday-first, like narrowWeekdays.
    final localizations = MaterialLocalizations.of(context);
    final firstDayOfWeekIndex = localizations.firstDayOfWeekIndex;
    final weekdayLabels = widget.weekdayLabels ?? localizations.narrowWeekdays;
    assert(
      weekdayLabels.length == DateTime.daysPerWeek,
      'weekdayLabels must hold 7 entries, starting with Sunday',
    );

    final firstDay = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leadingEmpty = _leadingEmptyCount(firstDay, firstDayOfWeekIndex);
    final cells = <DateTime?>[
      for (var i = 0; i < leadingEmpty; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        DateTime(_month.year, _month.month, d),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              borderRadius: radii.borderSm,
              onTap: () => setState(() => _yearMode = !_yearMode),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: controls.touch ? sp.sp3 : sp.sp1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _yearMode
                          ? '${_month.year}'
                          : '${_month.year}-${_month.month.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: controls.calendarHeaderFont,
                        fontWeight: FontWeight.w600,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(width: 2),
                    AnimatedRotation(
                      turns: _yearMode ? 0.5 : 0,
                      duration: context.cMotion.micro,
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        size: sp.iconSm,
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!_yearMode)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CIconButton(
                    size: .sm,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    ),
                  ),
                  CIconButton(
                    size: .sm,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    ),
                  ),
                ],
              ),
          ],
        ),
        SizedBox(height: sp.sp1),
        COutInSwitch(
          child: KeyedSubtree(
            key: ValueKey(_yearMode ? 'years' : 'days'),
            child: _yearMode
                ? CYearGrid(
                    year: _month.year,
                    onPickYear: (picked) => setState(() {
                      _month = DateTime(picked, _month.month);
                      _yearMode = false;
                    }),
                  )
                : GridView(
                    // 嵌入式日历不消费页面安全区，避免网格出现额外上下留白。
                    // Embedded calendars do not consume page safe-area padding.
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisExtent: controls.calendarRow,
                    ),
                    children: [
                      for (var i = 0; i < DateTime.daysPerWeek; i++)
                        Center(
                          child: Text(
                            weekdayLabels[(firstDayOfWeekIndex + i) % DateTime.daysPerWeek],
                            style: TextStyle(fontSize: controls.calendarWeekdayFont, color: colors.muted),
                          ),
                        ),
                      for (final day in cells)
                        if (day == null)
                          const SizedBox.shrink()
                        else
                          Builder(
                            builder: (context) {
                              final isStart =
                                  _start != null && _sameDay(day, _start!);
                              final isEnd =
                                  _end != null && _sameDay(day, _end!);
                              final isEdge = isStart || isEnd;
                              final isSingle =
                                  _start != null &&
                                  _end != null &&
                                  _sameDay(_start!, _end!);
                              final inRange =
                                  _start != null &&
                                  _end != null &&
                                  day.isAfter(_start!) &&
                                  day.isBefore(_end!);
                              final isToday = _sameDay(day, now);
                              final showBand =
                                  !isSingle &&
                                  _start != null &&
                                  _end != null &&
                                  (isEdge || inRange);
                              return Stack(
                                children: [
                                  if (showBand)
                                    Positioned.fill(
                                      child: CRangeBand(
                                        color: colors.brandSoft.withValues(
                                          alpha: 0.55,
                                        ),
                                        heightFactor: controls.calendarBandHeight / controls.calendarRow,
                                        edge: isStart
                                            ? CRangeBandEdge.start
                                            : isEnd
                                            ? CRangeBandEdge.end
                                            : CRangeBandEdge.none,
                                        cutRadius: controls.calendarDay / 2,
                                      ),
                                    ),
                                  Center(
                                    child: CCenterSplash(
                                      splashColor: colors.ink.withValues(
                                        alpha: 0.12,
                                      ),
                                      hoverColor: isEdge
                                          ? Colors.transparent
                                          : colors.stateHover,
                                      customBorder: const CircleBorder(),
                                      onTap: () => _pickDay(day),
                                      child: Container(
                                        width: controls.calendarDay,
                                        height: controls.calendarDay,
                                        decoration: BoxDecoration(
                                          color: isEdge
                                              ? colors.brandFill
                                              : isToday
                                              ? colors.brandSoft
                                              : Colors.transparent,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          '${day.day}',
                                          style: TextStyle(
                                            fontSize: controls.calendarFont,
                                            fontWeight: isEdge || isToday
                                                ? FontWeight.w600
                                                : FontWeight.w400,
                                            color: isEdge
                                                ? colors.onBrand
                                                : isToday
                                                ? colors.brandSoftInk
                                                : colors.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: sp.sp2),
        CPickerFooter(
          cancelLabel: widget.cancelLabel,
          confirmLabel: widget.confirmLabel,
          onCancel: widget.onCancel,
          onConfirm: () => widget.onConfirm(_start, _end),
        ),
      ],
    );
  }
}

/// 指定周起始下，当月 1 号之前需要留出的空格数。
/// [firstDayOfWeekIndex] 与 [MaterialLocalizations.firstDayOfWeekIndex] 同义：
/// 0 为周日。
/// Leading blanks before day 1 of the month for the given week start.
/// [firstDayOfWeekIndex] matches [MaterialLocalizations.firstDayOfWeekIndex]:
/// 0 means Sunday.
int _leadingEmptyCount(DateTime firstDay, int firstDayOfWeekIndex) {
  // DateTime.weekday 以周一为 1，取模后转为周日为 0 的索引再求差。
  // DateTime.weekday counts Monday as 1; modulo shifts it to a Sunday-zero
  // index before subtracting.
  final weekdayIndex = firstDay.weekday % DateTime.daysPerWeek;
  return (weekdayIndex - firstDayOfWeekIndex + DateTime.daysPerWeek) % DateTime.daysPerWeek;
}
