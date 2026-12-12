import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 测试宿主宽度：模拟小屏表单的可用行宽。
/// Host width: the row width available to a compact form.
const double _hostWidth = 320;

/// 表单宿主：Column 的 start 对齐让子项拿到 0..[_hostWidth] 的松约束，
/// 与 FilterDetail 的分组布局一致。
/// Form host: the start-aligned Column gives its child loose 0..[_hostWidth]
/// constraints, matching the FilterDetail group layout.
Widget _host({
  required bool stretch,
  EdgeInsets padding = EdgeInsets.zero,
  CDateRange value = const CDateRange(),
}) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(padding: padding),
      child: child!,
    ),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: _hostWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CDateRangePicker(
                value: value,
                onChanged: (_) {},
                startPlaceholder: '开始日期',
                endPlaceholder: '结束日期',
                stretch: stretch,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {

  // 六周月份与页面安全区同时存在时，日历仍保持内容高度。
  // A six-week month keeps its content height even with page safe-area insets.
  testWidgets('移动端日历完整显示六周并支持范围确认', (tester) async {
    await tester.pumpWidget(_host(
      stretch: true,
      padding: const EdgeInsets.only(top: 30, bottom: 40),
      value: CDateRange(start: DateTime(2026, 8, 1)),
    ));
    expect(tester.getSize(find.byType(CPickerField)).height, 44);
    await tester.tap(find.text('2026-08-01'));
    await tester.pumpAndSettle();
    final grid = tester.widget<GridView>(find.byType(GridView));
    expect(grid.padding, EdgeInsets.zero);
    expect(tester.getSize(find.byType(GridView)).height, 44 * 7);
    final first = tester.getRect(find.text('1'));
    final last = tester.getRect(find.text('31'));
    final confirm = tester.getRect(find.text('Confirm'));
    expect(last.bottom, lessThan(confirm.top));
    expect(first.width, greaterThan(0));
    await tester.tap(find.text('2026-08'));
    await tester.pumpAndSettle();
    expect(find.byType(CYearGrid), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(CYearGrid), matching: find.text('2026')));
    await tester.pumpAndSettle();
    expect(find.text('31'), findsOneWidget);
    await tester.tap(find.text('31'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.byType(GridView), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('默认贴合内容宽度', (tester) async {
    await tester.pumpWidget(_host(stretch: false));

    final fieldWidth = tester.getSize(find.byType(CPickerField)).width;
    expect(fieldWidth, lessThan(_hostWidth));
  });

  testWidgets('stretch 撑满一行且起止日期分列两端', (tester) async {
    await tester.pumpWidget(_host(stretch: true));

    final field = tester.getRect(find.byType(CPickerField));
    expect(field.width, _hostWidth);

    final start = tester.getRect(find.text('开始日期'));
    final end = tester.getRect(find.text('结束日期'));
    expect(start.left, lessThan(_hostWidth * 0.2));
    expect(end.right, greaterThan(_hostWidth * 0.8));
  });
}
