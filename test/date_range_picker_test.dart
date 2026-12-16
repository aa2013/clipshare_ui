import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 测试宿主宽度：模拟小屏表单的可用行宽。
/// Host width: the row width available to a compact form.
const double _hostWidth = 320;

/// 区间锚点日：2026-12-01，所在月份的 1 号是周二。
/// Range anchor: 2026-12-01, whose month starts on a Tuesday.
final DateTime _rangeAnchor = DateTime(2026, 12, 1);

/// 单日期锚点日：2026-11-15，所在月份的 1 号是周日。
/// Single-date anchor: 2026-11-15, whose month starts on a Sunday.
final DateTime _singleAnchor = DateTime(2026, 11, 15);

/// 自定义表头，与 narrowWeekdays 一样按周日开头存放。
/// Custom headers stored Sunday first, like narrowWeekdays.
const List<String> _customHeaders = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

/// 日历宿主窗口：高度足以容纳任一入口展开后的整张面板。
/// Calendar host window: tall enough for the full panel of either entry.
const Size _calendarWindowSize = Size(800, 1100);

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

  testWidgets('stretch 撑满一行，分隔符居中且起止日期分占两侧', (tester) async {
    await tester.pumpWidget(_host(stretch: true));

    final field = tester.getRect(find.byType(CPickerField));
    expect(field.width, _hostWidth);

    final separator = tester.getRect(find.text('–'));
    expect(separator.center.dx, closeTo(field.center.dx, 0.01));

    final start = tester.getRect(find.text('开始日期'));
    final end = tester.getRect(find.text('结束日期'));
    expect(start.left, lessThan(_hostWidth * 0.2));
    expect(end.left, greaterThan(separator.right));
    expect(end.left, lessThan(field.center.dx + _hostWidth * 0.25));
  });

  // 表头顺序与 1 号所在列都以锚点月份 1 号的星期为前提。
  test('锚点月份的 1 号分别为周二与周日', () {
    expect(_rangeAnchor.weekday, DateTime.tuesday);
    expect(_singleAnchor.weekday, DateTime.sunday);
  });

  testWidgets('中文环境下表头为「一…日」且从周一开始', (tester) async {
    _useCalendarWindow(tester);
    const headers = ['一', '二', '三', '四', '五', '六', '日'];
    await tester.pumpWidget(_calendarHost(locale: const Locale('zh')));
    await _expectCalendarOf(
      tester,
      trigger: '2026-12-01',
      headers: headers,
      dayOneColumn: 1,
    );
    await _expectCalendarOf(
      tester,
      trigger: '2026-11-15',
      headers: headers,
      dayOneColumn: 6,
    );
  });

  testWidgets('英文环境下表头为单字母且从周日开始，不依赖本地化配置', (tester) async {
    _useCalendarWindow(tester);
    const headers = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    for (final locale in [null, const Locale('en')]) {
      await tester.pumpWidget(_calendarHost(locale: locale));
      await _expectCalendarOf(
        tester,
        trigger: '2026-12-01',
        headers: headers,
        dayOneColumn: 2,
      );
      await _expectCalendarOf(
        tester,
        trigger: '2026-11-15',
        headers: headers,
        dayOneColumn: 0,
      );
    }
  });

  testWidgets('传入表头时按传入词条展示并随周起始轮转', (tester) async {
    _useCalendarWindow(tester);
    await tester.pumpWidget(
      _calendarHost(locale: const Locale('zh'), weekdayLabels: _customHeaders),
    );
    const chineseOrder = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    await _expectCalendarOf(
      tester,
      trigger: '2026-12-01',
      headers: chineseOrder,
      dayOneColumn: 1,
    );
    await _expectCalendarOf(
      tester,
      trigger: '2026-11-15',
      headers: chineseOrder,
      dayOneColumn: 6,
    );

    await tester.pumpWidget(
      _calendarHost(locale: const Locale('en'), weekdayLabels: _customHeaders),
    );
    await _expectCalendarOf(
      tester,
      trigger: '2026-12-01',
      headers: _customHeaders,
      dayOneColumn: 2,
    );
    await _expectCalendarOf(
      tester,
      trigger: '2026-11-15',
      headers: _customHeaders,
      dayOneColumn: 0,
    );
  });
}

/// 日历宿主：同时放置日期区间与单日期两个入口。
/// [locale] 为空时不配置本地化代理，沿用测试默认的英文环境。
/// Calendar host holding both the range picker and the single date picker.
/// A null [locale] leaves localization unconfigured, keeping the English
/// test default.
Widget _calendarHost({Locale? locale, List<String>? weekdayLabels}) {
  final localized = locale != null;
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    locale: locale,
    localizationsDelegates: localized
        ? GlobalMaterialLocalizations.delegates
        : null,
    supportedLocales: const [Locale('en'), Locale('zh')],
    home: Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CDateRangePicker(
              value: CDateRange(start: _rangeAnchor),
              onChanged: (_) {},
              weekdayLabels: weekdayLabels,
            ),
            CDatePicker(
              value: _singleAnchor,
              onChanged: (_) {},
              weekdayLabels: weekdayLabels,
            ),
          ],
        ),
      ),
    ),
  );
}

/// 把测试窗口放大到能完整容纳日期面板，避免底部按钮落到屏幕外。
/// Enlarges the test window so the whole date panel, including its footer
/// buttons, stays on screen.
void _useCalendarWindow(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _calendarWindowSize;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

/// 打开触发文本为 [trigger] 的面板，校验表头顺序与 1 号所在列后点「取消」收起。
/// [dayOneColumn] 为 1 号所在列的下标，从 0 开始。
/// Opens the panel whose trigger shows [trigger], checks the header order and
/// the column holding day 1, then dismisses it with Cancel.
/// [dayOneColumn] is the zero-based column index holding day 1.
Future<void> _expectCalendarOf(
  WidgetTester tester, {
  required String trigger,
  required List<String> headers,
  required int dayOneColumn,
}) async {
  await tester.tap(find.text(trigger));
  await tester.pumpAndSettle();

  final grid = find.byType(GridView);
  final textFinder = find.descendant(of: grid, matching: find.byType(Text));
  final headerTexts = tester.widgetList<Text>(textFinder).take(DateTime.daysPerWeek);
  final shownHeaders = headerTexts.map((text) => text.data).toList();
  expect(shownHeaders, headers);

  final columnWidth = tester.getSize(grid).width / DateTime.daysPerWeek;
  final columnCenter = tester.getTopLeft(grid).dx + (dayOneColumn + 0.5) * columnWidth;
  final dayOneCenter = tester.getCenter(find.text('1')).dx;
  expect(dayOneCenter, closeTo(columnCenter, 0.01));

  await tester.tap(find.text('Cancel'));
  await tester.pumpAndSettle();
  expect(grid, findsNothing);
}
