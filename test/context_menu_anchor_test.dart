import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app({
  required Offset position,
  int itemCount = 3,
}) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => CContextMenuPanel.show(
              context,
              globalPosition: position,
              entries: [
                for (var i = 0; i < itemCount; i++)
                  CMenuEntry.item(label: 'Item $i'),
              ],
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

Future<void> _open(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _close(WidgetTester tester) async {
  await tester.tapAt(const Offset(5, 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('空间足够时以左上角对齐指针', (tester) async {
    const pointer = Offset(100, 100);
    await _open(tester, _app(position: pointer));

    expect(tester.getTopLeft(find.byType(CContextMenuPanel)), pointer);
    await _close(tester);
  });

  testWidgets('下方放不下时以左下角对齐指针', (tester) async {
    const pointer = Offset(100, 590);
    await _open(tester, _app(position: pointer));

    final rect = tester.getRect(find.byType(CContextMenuPanel));
    expect(rect.left, pointer.dx);
    expect(rect.bottom, pointer.dy);
    await _close(tester);
  });

  testWidgets('右侧放不下时以右上角对齐指针', (tester) async {
    const pointer = Offset(790, 100);
    await _open(tester, _app(position: pointer));

    final rect = tester.getRect(find.byType(CContextMenuPanel));
    expect(rect.right, pointer.dx);
    expect(rect.top, pointer.dy);
    await _close(tester);
  });

  testWidgets('右下都放不下时以右下角对齐指针', (tester) async {
    const pointer = Offset(790, 590);
    await _open(tester, _app(position: pointer));

    final rect = tester.getRect(find.byType(CContextMenuPanel));
    expect(rect.bottomRight, pointer);
    await _close(tester);
  });

  testWidgets('菜单高于视口时向空间更大的一侧展开并保持角锚定', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 300);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await _open(tester, _app(position: const Offset(50, 100), itemCount: 12));
    final down = tester.getRect(find.byType(CContextMenuPanel));
    expect(down.top, 100);
    expect(down.bottom, greaterThan(300));
    await _close(tester);

    await _open(tester, _app(position: const Offset(50, 250), itemCount: 12));
    final up = tester.getRect(find.byType(CContextMenuPanel));
    expect(up.bottom, 250);
    expect(up.top, lessThan(0));
    await _close(tester);
  });
}