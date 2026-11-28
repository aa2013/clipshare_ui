import 'package:clipshare_ui_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders showcase app', (tester) async {
    // The showcase mirrors the 1100px-wide web components page.
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ClipShareUiExampleApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('ClipShare UI Showcase'), findsOneWidget);
    expect(find.text('Material & Theme Tuner'), findsOneWidget);
    expect(find.text('08 Components'), findsOneWidget);
  });
}
