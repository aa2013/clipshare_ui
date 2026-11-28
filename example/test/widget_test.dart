import 'package:clipshare_ui_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders token preview app', (tester) async {
    await tester.pumpWidget(const ClipShareUiExampleApp());
    expect(find.text('ClipShare UI Tokens'), findsOneWidget);
    expect(find.text('Material Controls'), findsOneWidget);
  });
}
