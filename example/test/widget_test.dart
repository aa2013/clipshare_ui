import 'dart:ui' show Size;

import 'package:clipshare_ui_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders showcase app', (tester) async {
    // The showcase mirrors the 1100px-wide web components page.
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ClipShareUiExampleApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('ClipShare UI'), findsOneWidget);
    expect(find.textContaining('组件库'), findsWidgets);
    // Sections render in the same order as the web page.
    expect(find.text('Card'), findsOneWidget);
    expect(find.text('折叠面板'), findsOneWidget);
    expect(find.text('列表行与状态'), findsOneWidget);
  });

  testWidgets('switches between Chinese and English from the header', (tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ClipShareUiExampleApp());
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('English'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('Component Library'), findsWidgets);
    expect(find.text('Collapsible Panel'), findsOneWidget);
    expect(find.text('List Rows and States'), findsOneWidget);
    expect(find.text('折叠面板'), findsNothing);
    expect(find.text('中文'), findsOneWidget);
    expect(find.text('Buttons'), findsOneWidget);
    expect(find.text('按钮'), findsNothing);

    await tester.tap(find.text('中文'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('折叠面板'), findsOneWidget);
    expect(find.text('Collapsible Panel'), findsNothing);
    expect(find.text('按钮'), findsOneWidget);
    expect(find.text('Buttons'), findsNothing);
  });
}
