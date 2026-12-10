import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 读取指定按钮当前渲染出的 hover 底色。
///
/// 悬停态由 InkWell 的 onHover 驱动，测试里直接用 MouseTracker 投递悬停
/// 事件，再读取按钮最外层 AnimatedContainer 的装饰色。
Color? _hoverFillOf(WidgetTester tester, Finder buttonFinder) {
  final container = tester.widget<AnimatedContainer>(
    find.descendant(
      of: buttonFinder,
      matching: find.byType(AnimatedContainer),
    ).first,
  );
  final decoration = container.decoration;
  if (decoration is! BoxDecoration) {
    return null;
  }
  return decoration.color;
}

void main() {
  Widget wrap(Widget child, {bool inPanel = false}) {
    final themed = MaterialApp(
      theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
      home: Scaffold(
        body: Center(
          child: inPanel ? CDialogPanel(body: child) : child,
        ),
      ),
    );
    return themed;
  }

  testWidgets('弹窗面板内的 plain 按钮 hover 使用面板声明的同族色', (tester) async {
    await tester.pumpWidget(
      wrap(
        CButton(label: 'cancel', tone: CButtonTone.plain, onPressed: () {}),
        inPanel: true,
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();

    final button = find.byType(CButton);
    await gesture.moveTo(tester.getCenter(button));
    await tester.pumpAndSettle();

    expect(_hoverFillOf(tester, button), AppColors.light.brandHoverBg);
  });

  testWidgets('面板外的 plain 按钮保持默认 surface3 hover', (tester) async {
    await tester.pumpWidget(
      wrap(
        CButton(label: 'cancel', tone: CButtonTone.plain, onPressed: () {}),
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();

    final button = find.byType(CButton);
    await gesture.moveTo(tester.getCenter(button));
    await tester.pumpAndSettle();

    expect(_hoverFillOf(tester, button), AppColors.light.surface3);
  });

  testWidgets('显式传入 hoverColor 时优先于面板声明', (tester) async {
    const custom = Color(0xFF00FF00);
    await tester.pumpWidget(
      wrap(
        CButton(
          label: 'cancel',
          tone: CButtonTone.plain,
          hoverColor: custom,
          onPressed: () {},
        ),
        inPanel: true,
      ),
    );

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);
    await tester.pump();

    final button = find.byType(CButton);
    await gesture.moveTo(tester.getCenter(button));
    await tester.pumpAndSettle();

    expect(_hoverFillOf(tester, button), custom);
  });
}
