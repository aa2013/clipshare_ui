import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 进度条测试宿主，需提供 CTheme 的 token 扩展。
/// Transfer bar test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: SizedBox(width: 320, height: 40, child: child)),
  );
}

void main() {
  testWidgets('renders left, center percent and right labels', (tester) async {
    await tester.pumpWidget(_wrap(const CXferBar(value: 42, left: '1 MB / 2 MB', right: '2.0 MB/s')));
    await tester.pumpAndSettle();

    expect(find.text('1 MB / 2 MB'), findsNWidgets(2));
    expect(find.text('42%'), findsNWidgets(2));
    expect(find.text('2.0 MB/s'), findsNWidgets(2));
  });

  testWidgets('error state paints the fill with the danger color', (tester) async {
    await tester.pumpWidget(_wrap(const CXferBar(value: 50, error: true)));
    await tester.pumpAndSettle();

    final boxes = tester.widgetList<ColoredBox>(find.byType(ColoredBox)).toList();
    expect(boxes.any((box) => box.color == AppColors.light.danger), isTrue);
  });

  testWidgets('clamps out-of-range values', (tester) async {
    await tester.pumpWidget(_wrap(const CXferBar(value: 180)));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsNWidgets(2));
  });
}
