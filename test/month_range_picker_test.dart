import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('上下界禁用越界月份并限制年份翻页', (tester) async {
    await tester.pumpWidget(
      _host(
        value: const CMonthRange(
          start: CMonthValue(2024, 3),
          end: CMonthValue(2025, 6),
        ),
        firstMonth: const CMonthValue(2024, 3),
        lastMonth: const CMonthValue(2025, 6),
        onChanged: (_) {},
      ),
    );

    await tester.tap(find.text('2024-03'));
    await tester.pumpAndSettle();

    // 2024 年 3 月之前不可选，3 月本身可选。
    // Months before March 2024 are disabled; March itself is enabled.
    expect(_splashOf('Feb'), findsNothing);
    expect(_splashOf('Mar'), findsOneWidget);

    // 最小年份左箭头禁用，右边可翻到最大年份后同样禁用。
    // The left arrow is disabled at the minimum year; the right one stops at the maximum.
    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('2024'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('2025'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.text('2025'), findsOneWidget);

    // 2025 年 6 月之后不可选。
    // Months after June 2025 are disabled.
    expect(_splashOf('Jul'), findsNothing);
    expect(_splashOf('Jun'), findsOneWidget);
  });

  testWidgets('边界内选择月份并确认回传', (tester) async {
    CMonthRange? changed;
    await tester.pumpWidget(
      _host(
        value: const CMonthRange(
          start: CMonthValue(2024, 1),
          end: CMonthValue(2024, 12),
        ),
        firstMonth: const CMonthValue(2024, 1),
        lastMonth: const CMonthValue(2024, 12),
        onChanged: (value) => changed = value,
      ),
    );

    await tester.tap(find.text('2024-01'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Feb'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('May'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(changed, isNotNull);
    expect(changed!.start, const CMonthValue(2024, 2));
    expect(changed!.end, const CMonthValue(2024, 5));
    expect(find.byType(CMonthPanel), findsNothing);
  });

  testWidgets('clearable 为 false 时不展示清空按钮', (tester) async {
    await tester.pumpWidget(
      _host(
        value: const CMonthRange(
          start: CMonthValue(2024, 1),
          end: CMonthValue(2024, 12),
        ),
        clearable: false,
        onChanged: (_) {},
      ),
    );

    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('年份视图只展示上下界覆盖的年份', (tester) async {
    await tester.pumpWidget(
      _host(
        value: const CMonthRange(
          start: CMonthValue(2024, 3),
          end: CMonthValue(2025, 6),
        ),
        firstMonth: const CMonthValue(2024, 3),
        lastMonth: const CMonthValue(2025, 6),
        onChanged: (_) {},
      ),
    );

    await tester.tap(find.text('2024-03'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024'));
    await tester.pumpAndSettle();

    final yearTexts = find.descendant(
      of: find.byType(CYearGrid),
      matching: find.byType(Text),
    );
    expect(yearTexts, findsNWidgets(2));
    expect(
      find.descendant(of: find.byType(CYearGrid), matching: find.text('2024')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: find.byType(CYearGrid), matching: find.text('2025')),
      findsOneWidget,
    );
  });
}

/// 月份格子的点击反馈层；越界月份不渲染该层。
/// Splash layer of a month cell; out-of-range months do not render it.
Finder _splashOf(String monthLabel) {
  return find.ancestor(
    of: find.text(monthLabel),
    matching: find.byType(CCenterSplash),
  );
}

/// 月份范围选择器宿主。
/// Host for the month-range picker.
Widget _host({
  required CMonthRange value,
  CMonthValue? firstMonth,
  CMonthValue? lastMonth,
  bool clearable = true,
  required ValueChanged<CMonthRange> onChanged,
}) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: CMonthRangePicker(
            value: value,
            firstMonth: firstMonth,
            lastMonth: lastMonth,
            clearable: clearable,
            startPlaceholder: '开始月份',
            endPlaceholder: '结束月份',
            onChanged: onChanged,
          ),
        ),
      ),
    ),
  );
}
