import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class MonthSection extends StatefulWidget {
  const MonthSection({super.key});

  @override
  State<MonthSection> createState() => _MonthSectionState();
}

class _MonthSectionState extends State<MonthSection> {
  CMonthRange _monthRange = const CMonthRange(
    start: CMonthValue(2026, 9),
    end: CMonthValue(2026, 11),
  );

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;

    return DemoSection(
      title: '月份范围',
      desc:
          '整条字段是一个触发区，起止值内嵌其中，共用一个单年 popover：起止在同一面板点选，跨年用翻年完成；'
          '点选进草稿，底部「确定」才写回，「取消」/Esc/外部点击丢弃草稿',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DemoCol(
            maxWidth: 380,
            gap: sp.sp2,
            children: [
              const DemoCaption('范围选择'),
              CMonthRangePicker(
                value: _monthRange,
                onChanged: (r) => setState(() => _monthRange = r),
                startPlaceholder: '开始月份',
                endPlaceholder: '结束月份',
                cancelLabel: '取消',
                confirmLabel: '确定',
                monthLabels: const [
                  '1月',
                  '2月',
                  '3月',
                  '4月',
                  '5月',
                  '6月',
                  '7月',
                  '8月',
                  '9月',
                  '10月',
                  '11月',
                  '12月',
                ],
              ),
              Text(
                '当前：${_monthRange.start?.format() ?? '—'} → '
                '${_monthRange.end?.format() ?? '—'}',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.muted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          SizedBox(height: sp.sp2),
          Text(
            '当前月用品牌淡底圆标记；区间内连续淡底、端点实色圆；年视图仅 1970–2100；'
            '点选只进草稿，「确定」才应用。',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
