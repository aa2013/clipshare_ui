import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 空态测试宿主，需提供 CTheme 的 token 扩展。
/// Empty state test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('renders centered text without an icon', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 300,
          height: 200,
          child: CEmpty(text: '暂无数据'),
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('暂无数据'));
    expect(text.textAlign, TextAlign.center);
    expect(tester.getCenter(find.text('暂无数据')), tester.getCenter(find.byType(CEmpty)));
  });

  testWidgets('uses the muted token by default', (tester) async {
    await tester.pumpWidget(_wrap(const CEmpty(text: 'empty')));

    final text = tester.widget<Text>(find.text('empty'));
    expect(text.style?.color, AppColors.light.muted);
  });

  testWidgets('custom padding and text style override the defaults', (
    tester,
  ) async {
    const customStyle = TextStyle(color: Colors.red, fontSize: 16);
    await tester.pumpWidget(
      _wrap(
        const CEmpty(
          text: 'error',
          padding: EdgeInsets.zero,
          textStyle: customStyle,
        ),
      ),
    );

    final text = tester.widget<Text>(find.text('error'));
    expect(text.style, customStyle);
    final padding = tester.widget<Padding>(
      find
          .descendant(of: find.byType(CEmpty), matching: find.byType(Padding))
          .first,
    );
    expect(padding.padding, EdgeInsets.zero);
  });
}
