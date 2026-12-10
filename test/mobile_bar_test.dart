import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 顶栏测试宿主，需提供 CTheme 的 token 扩展。
/// Mobile bar test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets('title hugs the leading edge when a section icon is present / 有节图标时标题靠左', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 360,
          child: CMobileBar(
            title: 'History',
            icon: Icon(Icons.history),
          ),
        ),
      ),
    );

    final barLeft = tester.getRect(find.byType(CMobileBar)).left;
    final titleLeft = tester.getRect(find.text('History')).left;
    // sp4 左内边距 + 20 图标 + sp2 间距 / sp4 padding + 20 icon + sp2 gap.
    expect(titleLeft - barLeft, closeTo(44, 0.5));
  });

  testWidgets('title hugs the leading edge without icon or brand logo / 无图标与品牌标时标题靠左', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 360,
          child: CMobileBar(
            title: 'History',
            showBrandLogo: false,
          ),
        ),
      ),
    );

    final barLeft = tester.getRect(find.byType(CMobileBar)).left;
    final titleLeft = tester.getRect(find.text('History')).left;
    // 仅剩 sp4 左内边距 / Only the sp4 leading padding remains.
    expect(titleLeft - barLeft, closeTo(16, 0.5));
  });
}
