import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 宿主：当前值为 1，选项 1 与 2。
/// Host with current value 1 and options 1 and 2.
Widget _app({required List<int> changed}) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(
      body: Center(
        child: CSelect<int>(
          value: 1,
          options: const [
            CSelectOption(value: 1, label: 'One'),
            CSelectOption(value: 2, label: 'Two'),
          ],
          onChanged: changed.add,
        ),
      ),
    ),
  );
}

/// 打开下拉浮层。
/// Opens the dropdown overlay.
Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('One').first);
  await tester.pumpAndSettle();
  expect(find.byType(CGlassSurface), findsWidgets);
}

/// 浮层内的选项。
/// Option label inside the overlay.
Finder _option(String label) {
  return find.descendant(
    of: find.byType(CGlassSurface),
    matching: find.text(label),
  );
}

void main() {
  testWidgets('重复选中当前值不触发回调', (tester) async {
    final changed = <int>[];
    await tester.pumpWidget(_app(changed: changed));
    await _open(tester);

    await tester.tap(_option('One'));
    await tester.pumpAndSettle();

    expect(changed, isEmpty);
    expect(find.byType(CGlassSurface), findsNothing);
  });

  testWidgets('选择其他值正常触发回调', (tester) async {
    final changed = <int>[];
    await tester.pumpWidget(_app(changed: changed));
    await _open(tester);

    await tester.tap(_option('Two'));
    await tester.pumpAndSettle();

    expect(changed, [2]);
  });
}
