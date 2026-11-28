import 'package:clipshare_ui_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders showcase app', (tester) async {
    await tester.pumpWidget(const ClipShareUiExampleApp());
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('ClipShare UI Showcase'), findsOneWidget);
    expect(find.text('Material & Theme Tuner'), findsOneWidget);
  });
}
