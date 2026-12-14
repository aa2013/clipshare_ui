import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:clipshare_ui/src/widgets/pop_transition.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 宿主页面，可在整页叠加双击识别器复现"双击放大"场景。
/// Host page; an optional full-screen double tap mirrors the preview zoom case.
Widget _app({
  required HitTestBehavior barrierHitTestBehavior,
  required bool doubleTapBelow,
}) {
  Widget inner = Builder(
    builder: (context) => Center(
      child: TextButton(
        onPressed: () => CContextMenuPanel.show(
          context,
          globalPosition: const Offset(300, 300),
          barrierHitTestBehavior: barrierHitTestBehavior,
          entries: const [CMenuEntry.item(label: 'Copy')],
        ),
        child: const Text('open'),
      ),
    ),
  );
  if (doubleTapBelow) {
    inner = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onDoubleTap: () {},
      child: inner,
    );
  }
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: inner,
  );
}

/// 遮罩是否仍处于展开态；展开态说明关闭回调尚未触发。
/// Whether the barrier is still open, i.e. the close callback has not run.
bool _menuOpen(WidgetTester tester) {
  final transition = find.byType(CPopTransition).evaluate().single;
  return (transition.widget as CPopTransition).open;
}

/// 打开菜单并等过下层双击识别器的竞技场等待。
/// Opens the menu and waits out the lower double tap recognizer's arena hold.
Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
  expect(find.byType(CContextMenuPanel), findsOneWidget);
}

void main() {
  testWidgets('translucent 遮罩被下层双击识别器扣住，空白点击不会立即关闭', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        barrierHitTestBehavior: HitTestBehavior.translucent,
        doubleTapBelow: true,
      ),
    );
    await _openMenu(tester);

    await tester.tapAt(const Offset(50, 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(_menuOpen(tester), isTrue);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.byType(CContextMenuPanel), findsNothing);
  });

  testWidgets('opaque 遮罩不受下层双击识别器影响，空白点击立即关闭', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        barrierHitTestBehavior: HitTestBehavior.opaque,
        doubleTapBelow: true,
      ),
    );
    await _openMenu(tester);

    await tester.tapAt(const Offset(50, 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(_menuOpen(tester), isFalse);

    await tester.pumpAndSettle();
    expect(find.byType(CContextMenuPanel), findsNothing);
  });

  testWidgets('dismissActiveIn 立即移除宿主 Overlay 中打开的菜单', (tester) async {
    late BuildContext hostContext;
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: Builder(
          builder: (context) {
            hostContext = context;
            return Center(
              child: TextButton(
                onPressed: () => CContextMenuPanel.show(
                  context,
                  globalPosition: const Offset(300, 300),
                  entries: const [CMenuEntry.item(label: 'Copy')],
                ),
                child: const Text('open'),
              ),
            );
          },
        ),
      ),
    );
    await _openMenu(tester);

    CContextMenuPanel.dismissActiveIn(hostContext);
    await tester.pump();

    expect(find.byType(CContextMenuPanel), findsNothing);
  });
}
