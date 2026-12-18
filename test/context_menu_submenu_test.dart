import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _openMenu(
  WidgetTester tester, {
  required List<CMenuEntry> entries,
  Offset pointer = const Offset(100, 100),
  Rect? anchorRect,
  double minWidth = 0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
      home: const Scaffold(body: SizedBox.expand()),
    ),
  );
  CContextMenuPanel.show(
    tester.element(find.byType(Scaffold)),
    globalPosition: anchorRect == null ? pointer : null,
    anchorRect: anchorRect,
    minWidth: minWidth,
    entries: entries,
  );
  await tester.pumpAndSettle();
}

Future<TestGesture> _createMouse(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await tester.pump();
  return gesture;
}

Finder get _rootPanel => find.byType(CContextMenuPanel).first;

Finder _submenuOf(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(CContextMenuPanel),
);

void main() {
  testWidgets('悬浮子菜单项展开二级菜单，点击子项触发回调并关闭', (tester) async {
    var tapped = '';
    await _openMenu(
      tester,
      entries: [
        CMenuEntry.item(label: 'Copy', onTap: () => tapped = 'copy'),
        CMenuEntry.item(
          label: 'More',
          icon: const Icon(Icons.more_horiz),
          children: [
            CMenuEntry.item(label: 'Child A', onTap: () => tapped = 'a'),
            CMenuEntry.item(label: 'Child B', onTap: () => tapped = 'b'),
          ],
        ),
      ],
    );

    expect(find.text('Child A'), findsNothing);
    final gesture = await _createMouse(tester);
    await gesture.moveTo(tester.getCenter(find.text('More')));
    await tester.pumpAndSettle();

    expect(find.text('Child A'), findsOneWidget);
    expect(find.byType(CContextMenuPanel), findsNWidgets(2));
    final rootRect = tester.getRect(_rootPanel);
    final submenuRect = tester.getRect(_submenuOf('Child A'));
    expect(submenuRect.left, rootRect.right + 4);

    await tester.tap(find.text('Child A'));
    await tester.pumpAndSettle();
    expect(tapped, 'a');
    expect(find.byType(CContextMenuPanel), findsNothing);
  });

  testWidgets('子菜单靠近右边界时翻到父面板左侧', (tester) async {
    await _openMenu(
      tester,
      anchorRect: const Rect.fromLTWH(700, 100, 80, 28),
      entries: [
        CMenuEntry.item(
          label: 'More',
          children: [
            CMenuEntry.item(label: 'Child A'),
            CMenuEntry.item(label: 'Child B'),
          ],
        ),
      ],
    );

    final gesture = await _createMouse(tester);
    await gesture.moveTo(tester.getCenter(find.text('More')));
    await tester.pumpAndSettle();

    final rootRect = tester.getRect(_rootPanel);
    final submenuRect = tester.getRect(_submenuOf('Child A'));
    expect(submenuRect.right, rootRect.left - 4);
    expect(submenuRect.left, greaterThanOrEqualTo(0));
  });

  testWidgets('点击子菜单父项展开子菜单且不关闭根菜单', (tester) async {
    var childTapped = false;
    await _openMenu(
      tester,
      entries: [
        CMenuEntry.item(
          label: 'More',
          children: [
            CMenuEntry.item(
              label: 'Child A',
              onTap: () => childTapped = true,
            ),
          ],
        ),
      ],
    );

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Child A'), findsOneWidget);
    expect(find.byType(CContextMenuPanel), findsNWidgets(2));

    await tester.tap(find.text('Child A'));
    await tester.pumpAndSettle();
    expect(childTapped, isTrue);
    expect(find.byType(CContextMenuPanel), findsNothing);
  });

  testWidgets('禁用条目置灰、不可点击且不展开子菜单', (tester) async {
    var leafTapped = false;
    var parentTapped = false;
    await _openMenu(
      tester,
      entries: [
        CMenuEntry.item(
          label: 'Disabled Leaf',
          enabled: false,
          onTap: () => leafTapped = true,
        ),
        CMenuEntry.item(
          label: 'Disabled Parent',
          enabled: false,
          onTap: () => parentTapped = true,
          children: [CMenuEntry.item(label: 'Hidden Child')],
        ),
        CMenuEntry.item(label: 'Enabled Leaf'),
      ],
    );

    final disabledText = tester.widget<Text>(find.text('Disabled Leaf'));
    expect(disabledText.style?.color, AppColors.light.faint);

    await tester.tap(find.text('Disabled Leaf'));
    await tester.pumpAndSettle();
    expect(leafTapped, isFalse);
    expect(find.byType(CContextMenuPanel), findsOneWidget);

    final gesture = await _createMouse(tester);
    await gesture.moveTo(tester.getCenter(find.text('Disabled Parent')));
    await tester.pumpAndSettle();
    expect(find.text('Hidden Child'), findsNothing);

    await tester.tap(find.text('Disabled Parent'));
    await tester.pumpAndSettle();
    expect(parentTapped, isFalse);
    expect(find.text('Hidden Child'), findsNothing);
    expect(find.byType(CContextMenuPanel), findsOneWidget);
  });

  testWidgets('悬浮其他条目或移出菜单后关闭子菜单，移入子菜单时不关闭', (tester) async {
    await _openMenu(
      tester,
      entries: [
        CMenuEntry.item(label: 'Plain'),
        CMenuEntry.item(
          label: 'More',
          children: [CMenuEntry.item(label: 'Child A')],
        ),
      ],
    );

    final gesture = await _createMouse(tester);
    await gesture.moveTo(tester.getCenter(find.text('More')));
    await tester.pumpAndSettle();
    expect(find.text('Child A'), findsOneWidget);

    await gesture.moveTo(tester.getCenter(find.text('Child A')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Child A'), findsOneWidget);

    await gesture.moveTo(tester.getCenter(find.text('Plain')));
    await tester.pumpAndSettle();
    expect(find.text('Child A'), findsNothing);
    expect(find.byType(CContextMenuPanel), findsOneWidget);

    await gesture.moveTo(tester.getCenter(find.text('More')));
    await tester.pumpAndSettle();
    expect(find.text('Child A'), findsOneWidget);

    await gesture.moveTo(const Offset(500, 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Child A'), findsNothing);
    expect(find.byType(CContextMenuPanel), findsOneWidget);
  });

  testWidgets('支持多级子菜单展开与叶子点击', (tester) async {
    var nestedTapped = false;
    await _openMenu(
      tester,
      entries: [
        CMenuEntry.item(
          label: 'More',
          children: [
            CMenuEntry.item(
              label: 'Level 1',
              children: [
                CMenuEntry.item(
                  label: 'Level 2',
                  onTap: () => nestedTapped = true,
                ),
              ],
            ),
          ],
        ),
      ],
    );

    final gesture = await _createMouse(tester);
    await gesture.moveTo(tester.getCenter(find.text('More')));
    await tester.pumpAndSettle();
    await gesture.moveTo(tester.getCenter(find.text('Level 1')));
    await tester.pumpAndSettle();
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.byType(CContextMenuPanel), findsNWidgets(3));

    await tester.tap(find.text('Level 2'));
    await tester.pumpAndSettle();
    expect(nestedTapped, isTrue);
    expect(find.byType(CContextMenuPanel), findsNothing);
  });
}
