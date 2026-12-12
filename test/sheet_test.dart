import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 与原型小屏容器同尺寸的宿主。
/// Host sized like the prototype's compact container.
const _hostSize = Size(384, 679);

/// 设计内缩：面板左右下各留 8。
/// Design inset: 8 on the left, right and bottom.
const _designInset = 8.0;

/// 默认正文（高 200）下面板的整体高度：握把区 12 + 正文内边距 36 + 正文。
/// Total panel height for the default 200-high body: grip area 12 + body
/// padding 36 + body.
const _panelHeight = 248.0;

/// 面板根节点，位置随滑入滑出变化。
/// Panel root; its rect follows the slide in and out.
final _panel = find.descendant(
  of: find.byType(CSheet),
  matching: find.byType(CSurfaceScope),
);
final _slide = find.descendant(
  of: find.byType(CSheet),
  matching: find.byType(AnimatedSlide),
);

/// 面板自带的正文滚动视图。
/// The body scroll view owned by the sheet.
final _bodyScroll = find.descendant(
  of: find.byType(CSheet),
  matching: find.byType(SingleChildScrollView),
);

/// 固定测试视口尺寸，用例结束后恢复默认。
/// Fixes the test viewport size and restores it afterwards.
void _useHost(WidgetTester tester, [Size size = _hostSize]) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
}

Widget _app({
  required bool open,
  Widget child = const SizedBox(height: 200),
  bool scrollable = true,
  double maxWidth = double.infinity,
  VoidCallback? onClose,
}) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Stack(
      fit: StackFit.expand,
      children: [
        const Placeholder(),
        CSheet(
          open: open,
          scrollable: scrollable,
          maxWidth: maxWidth,
          onClose: onClose,
          child: child,
        ),
      ],
    ),
  );
}

Offset _slideOffset(WidgetTester tester) {
  return tester.widget<AnimatedSlide>(_slide).offset;
}

void main() {
  testWidgets('以打开态挂载：首帧停在宿主之外，动画结束后停靠在内缩位置', (tester) async {
    _useHost(tester);
    await tester.pumpWidget(_app(open: true));

    expect(_slideOffset(tester), const Offset(0, 1));
    expect(tester.getRect(_panel).top, _hostSize.height);

    await tester.pumpAndSettle();

    expect(_slideOffset(tester), Offset.zero);
    final rect = tester.getRect(_panel);
    expect(rect.left, _designInset);
    expect(rect.right, _hostSize.width - _designInset);
    expect(rect.bottom, _hostSize.height - _designInset);
    expect(rect.height, _panelHeight);
  });

  testWidgets('以关闭态挂载后打开：从宿主底部滑入', (tester) async {
    _useHost(tester);
    await tester.pumpWidget(_app(open: false));
    await tester.pumpAndSettle();
    expect(_slideOffset(tester), const Offset(0, 1));

    await tester.pumpWidget(_app(open: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final dockedTop = _hostSize.height - _designInset - _panelHeight;
    final enteringTop = tester.getRect(_panel).top;
    expect(enteringTop, greaterThan(dockedTop));
    expect(enteringTop, lessThan(_hostSize.height));

    await tester.pumpAndSettle();
    expect(tester.getRect(_panel).bottom, _hostSize.height - _designInset);
  });

  testWidgets('点击遮罩回调 onClose，关闭后面板滑出宿主', (tester) async {
    _useHost(tester);
    var closeCalls = 0;
    await tester.pumpWidget(_app(open: true, onClose: () => closeCalls++));
    await tester.pumpAndSettle();

    await tester.tapAt(const Offset(5, 5));
    expect(closeCalls, 1);

    await tester.pumpWidget(_app(open: false, onClose: () => closeCalls++));
    await tester.pumpAndSettle();
    expect(_slideOffset(tester), const Offset(0, 1));
    expect(tester.getRect(_panel).top, _hostSize.height);
  });

  testWidgets('正文超高时面板最高为宿主高度的 76%', (tester) async {
    _useHost(tester);
    await tester.pumpWidget(_app(open: true, child: const SizedBox(height: 2000)));
    await tester.pumpAndSettle();

    final height = tester.getRect(_panel).height;
    expect(height, closeTo(_hostSize.height * CSheet.defaultMaxHeightRatio, 0.01));
    expect(tester.widget<SingleChildScrollView>(_bodyScroll).padding,
        const EdgeInsets.fromLTRB(20, 16, 20, 20));
  });

  testWidgets('设置 maxWidth 后面板限宽并在宿主内水平居中', (tester) async {
    const wideHost = Size(900, 700);
    const maxWidth = 640.0;
    _useHost(tester, wideHost);

    await tester.pumpWidget(_app(open: true));
    await tester.pumpAndSettle();
    expect(tester.getRect(_panel).width, wideHost.width - _designInset * 2);

    await tester.pumpWidget(_app(open: true, maxWidth: maxWidth));
    await tester.pumpAndSettle();

    final rect = tester.getRect(_panel);
    expect(rect.width, maxWidth);
    expect(rect.center.dx, wideHost.width / 2);
    expect(rect.bottom, wideHost.height - _designInset);
  });

  testWidgets('底部留白叠加系统安全区', (tester) async {
    _useHost(tester);
    tester.view.padding = const FakeViewPadding(bottom: 48);
    addTearDown(tester.view.resetPadding);
    await tester.pumpWidget(_app(open: true));
    await tester.pumpAndSettle();

    expect(tester.getRect(_panel).bottom, _hostSize.height - _designInset - 48);
  });

  testWidgets('底部留白避让键盘', (tester) async {
    _useHost(tester);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(_app(open: true));
    await tester.pumpAndSettle();

    expect(tester.getRect(_panel).bottom, _hostSize.height - _designInset - 300);
  });

  testWidgets('scrollable 为 false：正文不包滚动视图，自带滚动区在剩余高度内滚动', (tester) async {
    _useHost(tester);
    await tester.pumpWidget(
      _app(
        open: true,
        scrollable: false,
        child: ListView(children: const [SizedBox(height: 1500)]),
      ),
    );
    await tester.pumpAndSettle();

    expect(_bodyScroll, findsNothing);
    final list = find.descendant(
      of: find.byType(CSheet),
      matching: find.byType(ListView),
    );
    await tester.drag(list, const Offset(0, -200));
    await tester.pumpAndSettle();

    final position = tester.state<ScrollableState>(
      find.descendant(of: list, matching: find.byType(Scrollable)).first,
    ).position;
    expect(position.pixels, greaterThan(0));
    expect(position.pixels, lessThanOrEqualTo(position.maxScrollExtent));
  });
}
