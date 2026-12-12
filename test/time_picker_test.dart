import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 初始时刻：两列的可见区间（10..14 时、28..32 分）互不重叠，便于按文案定位行。
/// Initial time whose visible rows (hours 10..14, minutes 28..32) do not
/// overlap, so rows can be located by their text.
const _initial = CTime(hour: 12, minute: 30);

/// 挂载时间选择字段并回传每次确认的值。
/// Mounts the time picker field and reports each confirmed value.
Future<void> _pump(WidgetTester tester, void Function(CTime) onChanged) {
  return tester.pumpWidget(
    MaterialApp(
      theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: CTimePicker(value: _initial, onChanged: onChanged),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('字段展示 HH:mm，打开后选中项落在可见区', (tester) async {
    await _pump(tester, (_) {});

    expect(find.text('12:30'), findsOneWidget);
    await tester.tap(find.text('12:30'));
    await tester.pumpAndSettle();

    // 标题预览是「12:30」，候选行里各只有一个「12」与「30」。
    // The header preview reads 12:30; each candidate column holds one 12 or 30.
    expect(find.text('12').hitTestable(), findsOneWidget);
    expect(find.text('30').hitTestable(), findsOneWidget);
    // 远离选中项的候选不在可见区内。
    // Candidates far from the selection stay out of the visible rows.
    expect(find.text('00'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('选择时、分并确定后回调新时刻并关闭弹层', (tester) async {
    CTime? picked;
    await _pump(tester, (value) => picked = value);

    await tester.tap(find.text('12:30'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('13'));
    await tester.pumpAndSettle();
    expect(find.text('13:30'), findsOneWidget);

    // 分列当前可见 28..32，直接点其中的 32。
    // The minute column currently shows 28..32; pick 32 from it.
    await tester.tap(find.text('32'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    expect(picked, const CTime(hour: 13, minute: 32));
    expect(find.text('Confirm'), findsNothing);
    // 未重新打开前字段仍展示原值，由调用方回写新值。
    // The field still shows the old value until the caller writes back.
    expect(find.text('12:30'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('取消不回调并关闭弹层', (tester) async {
    var calls = 0;
    await _pump(tester, (_) => calls++);

    await tester.tap(find.text('12:30'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('13'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(find.text('Cancel'), findsNothing);
    expect(find.text('13'), findsNothing);
  });

  testWidgets('靠近两端时贴边展示，不越界滚动', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: CTimePicker(
              value: CTime(hour: 23, minute: 59),
              onChanged: _ignore,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('23:59'));
    await tester.pumpAndSettle();

    expect(find.text('23').last.hitTestable(), findsOneWidget);
    expect(find.text('59').last.hitTestable(), findsOneWidget);
    expect(find.text('19'), findsOneWidget);
    expect(find.text('55'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('再次打开时回到当前值的可见区', (tester) async {
    await _pump(tester, (_) {});

    await tester.tap(find.text('12:30'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('12:30'));
    await tester.pumpAndSettle();

    expect(find.text('12').last.hitTestable(), findsOneWidget);
    expect(find.text('30').last.hitTestable(), findsOneWidget);
  });

  testWidgets('移动端使用触控行高与按钮高度', (tester) async {
    await _pump(tester, (_) {});

    expect(tester.getSize(find.byType(CPickerField)).height, 44);
    await tester.tap(find.text('12:30'));
    await tester.pumpAndSettle();

    final list = tester.getSize(find.byType(ListView).first);
    expect(list.height, 44 * 5);
    final tile = tester.getSize(find.byType(CRowTile).first);
    expect(tile.height, 44);
    expect(tester.getSize(find.widgetWithText(CButton, 'Confirm')).height, 44);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}

void _ignore(CTime value) {}
