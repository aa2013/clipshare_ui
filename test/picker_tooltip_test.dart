import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _picker() {
  return CPickerDialog(
    open: true,
    title: '选择来源',
    groups: const [
      CPickerGroup(
        key: 'd1',
        title: '本机',
        options: [
          CPickerOption(key: 'a1', label: 'A1', sub: 'C:\a1\game.exe'),
          CPickerOption(key: 'a2', label: 'A2', sub: 'C:\a2\game.exe'),
        ],
      ),
    ],
    onCommit: (_) => true,
    onClose: () {},
  );
}

void main() {
  testWidgets('来源副行悬停显示提示，切换行后旧提示移除', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: Scaffold(body: Center(child: _picker())),
      ),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    final firstSub = find.text('C:\a1\game.exe').first;
    final secondSub = find.text('C:\a2\game.exe').first;

    await mouse.moveTo(tester.getCenter(firstSub));
    await tester.pump(const Duration(milliseconds: 200));
    // 副行文案在行内与提示浮层各出现一次。
    expect(find.text('C:\a1\game.exe'), findsNWidgets(2));
    expect(tester.takeException(), isNull);

    await mouse.moveTo(tester.getCenter(secondSub));
    await tester.pump(const Duration(milliseconds: 200));
    // 旧提示已移除，只剩当前行自己的提示。
    expect(find.text('C:\a1\game.exe'), findsOneWidget);
    expect(find.text('C:\a2\game.exe'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('提示打开时关闭弹窗路由，浮层不残留', (tester) async {
    late BuildContext pageContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: Scaffold(
          body: Center(
            child: Builder(
              builder: (context) {
                pageContext = context;
                return TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => _picker(),
                  ),
                  child: const Text('open'),
                );
              },
            ),
          ),
        ),
      ),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final sub = find.text('C:\a1\game.exe').first;
    await mouse.moveTo(tester.getCenter(sub));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('C:\a1\game.exe'), findsNWidgets(2));

    // 提示仍显示时直接关闭弹窗，浮层必须随行一起消失。
    Navigator.of(pageContext).pop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    expect(find.text('C:\a1\game.exe'), findsNothing);
  });
}
