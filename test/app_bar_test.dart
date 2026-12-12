import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 顶栏测试宿主，需提供 CTheme 的 token 扩展。
/// App bar test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {

  // Scaffold 的 body 偏移必须与触控栏高一致。
  // Scaffold body offset must match the touch toolbar height.
  testWidgets('移动端顶栏使用触控高度并完整显示按钮', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: CTheme.light(),
      home: Scaffold(
        appBar: CAppBar(
          title: 'Settings',
          leading: CIconButton(size: .sm, icon: const Icon(Icons.arrow_back), onPressed: () {}),
        ),
        body: const SizedBox.expand(key: Key('touch-body')),
      ),
    ));
    expect(tester.getSize(find.byType(CAppBar)).height, 52);
    expect(tester.getTopLeft(find.byKey(const Key('touch-body'))).dy, 52);
    expect(tester.getSize(find.byType(CIconButton)), const Size(44, 44));
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  test('preferredSize 使用紧凑栏高度 / preferredSize uses the compact bar height', () {
    expect(
      const CAppBar(title: 'Settings').preferredSize,
      Size.fromHeight(CAppBar.toolbarHeight),
    );
  });

  testWidgets('title hugs the leading edge when a section icon is present / 有节图标时标题靠左', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 360,
          child: CAppBar(
            title: 'History',
            icon: Icon(Icons.history),
          ),
        ),
      ),
    );

    final barLeft = tester.getRect(find.byType(CAppBar)).left;
    final titleLeft = tester.getRect(find.text('History')).left;
    // sp4 左内边距 + 20 图标 + sp2 间距 / sp4 padding + 20 icon + sp2 gap.
    expect(titleLeft - barLeft, closeTo(44, 0.5));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('title hugs the leading edge without icon or brand logo / 无图标与品牌标时标题靠左', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 360,
          child: CAppBar(
            title: 'History',
            showBrandLogo: false,
          ),
        ),
      ),
    );

    final barLeft = tester.getRect(find.byType(CAppBar)).left;
    final titleLeft = tester.getRect(find.text('History')).left;
    // 仅剩 sp4 左内边距 / Only the sp4 leading padding remains.
    expect(titleLeft - barLeft, closeTo(16, 0.5));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('leading 位于标题前并推开标题 / leading sits before the title and offsets it', (
    tester,
  ) async {
    const leadingKey = Key('leading');
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 360,
          child: CAppBar(
            title: 'Settings',
            leading: SizedBox(key: leadingKey, width: 24, height: 24),
            icon: Icon(Icons.settings),
          ),
        ),
      ),
    );

    final barLeft = tester.getRect(find.byType(CAppBar)).left;
    final leadingLeft = tester.getRect(find.byKey(leadingKey)).left;
    final titleLeft = tester.getRect(find.text('Settings')).left;
    // sp4 左内边距 / sp4 leading padding.
    expect(leadingLeft - barLeft, closeTo(16, 0.5));
    // sp4 + 24 返回位 + sp2 + 20 图标 + sp2 / sp4 + 24 leading + sp2 + 20 icon + sp2.
    expect(titleLeft - barLeft, closeTo(76, 0.5));
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('作为 Scaffold.appBar 时自行消费状态栏安全区 / consumes the top inset as Scaffold.appBar', (
    tester,
  ) async {
    const bodyKey = Key('body');
    const topInset = 24.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: topInset)),
            child: const Scaffold(
              appBar: CAppBar(title: 'Settings'),
              body: SizedBox.expand(key: bodyKey),
            ),
          ),
        ),
      ),
    );

    final barHeight = CAppBar.minHeight + topInset;
    expect(tester.getSize(find.byType(CAppBar)).height, barHeight);
    // Scaffold 以栏的实际高度作为 body 顶部偏移 / Scaffold offsets the body by the actual bar height.
    expect(tester.getTopLeft(find.byKey(bodyKey)).dy, barHeight);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('primary 为 false 时不重复消费安全区 / primary false skips the top inset', (
    tester,
  ) async {
    const topInset = 24.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(padding: const EdgeInsets.only(top: topInset)),
            child: const Scaffold(
              appBar: CAppBar(title: 'Settings', primary: false),
              body: SizedBox.expand(),
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(CAppBar)).height, CAppBar.minHeight);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
