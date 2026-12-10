import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class DateSection extends StatefulWidget {
  const DateSection({super.key});

  @override
  State<DateSection> createState() => _DateSectionState();
}

class _DateSectionState extends State<DateSection> {
  CDateRange _dateRange = CDateRange(
    start: DateTime(2026, 11, 3),
    end: DateTime(2026, 11, 18),
  );
  DateTime? _singleDate = DateTime(2026, 11, 28);

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;

    String fmt(DateTime? d) =>
        d == null ? '—' : '${d.year}-${two(d.month)}-${two(d.day)}';

    Widget readout(String text) => Text(
      text,
      style: TextStyle(
        fontSize: 12,
        color: colors.muted,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    return DemoSection(
      title: '日期范围',
      desc:
          '整条字段是一个触发区，起止值内嵌其中，共用一个单月 popover：起止在同一面板点选，跨月用翻月完成；'
          '点选进草稿，底部「确定」才写回，「取消」/Esc/外部点击丢弃草稿',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DemoCols(
            children: [
              DemoCol(
                maxWidth: 380,
                gap: sp.sp2,
                children: [
                  const DemoCaption('范围选择'),
                  CDateRangePicker(
                    value: _dateRange,
                    onChanged: (r) => setState(() => _dateRange = r),
                    startPlaceholder: '开始日期',
                    endPlaceholder: '结束日期',
                    weekdayLabels: const ['一', '二', '三', '四', '五', '六', '日'],
                    cancelLabel: '取消',
                    confirmLabel: '确定',
                  ),
                  readout(
                    '当前：${fmt(_dateRange.start)} → ${fmt(_dateRange.end)}',
                  ),
                ],
              ),
              DemoCol(
                maxWidth: 380,
                gap: sp.sp2,
                children: [
                  const DemoCaption('单日期'),
                  CDatePicker(
                    value: _singleDate,
                    onChanged: (d) => setState(() => _singleDate = d),
                    placeholder: '选择日期',
                    weekdayLabels: const ['一', '二', '三', '四', '五', '六', '日'],
                    cancelLabel: '取消',
                    confirmLabel: '确定',
                  ),
                  readout('当前：${fmt(_singleDate)}'),
                ],
              ),
            ],
          ),
          SizedBox(height: sp.sp2),
          Text(
            '今天用品牌淡底圆标记；区间内连续淡底、端点实色圆；年视图仅 1970–2100；'
            '点选只进草稿，「确定」才应用。',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
