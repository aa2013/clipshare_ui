import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 展开态内容比收起宽度更宽的侧栏宿主。
/// Sidebar host whose expanded content is wider than the collapsed width.
class _SidebarHost extends StatefulWidget {
  const _SidebarHost();

  @override
  State<_SidebarHost> createState() => _SidebarHostState();
}

class _SidebarHostState extends State<_SidebarHost> {
  bool _collapsed = true;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    return Scaffold(
      body: Row(
        children: [
          CSidebar(
            collapsed: _collapsed,
            brand: _collapsed
                ? Center(
                    child: IconButton(
                      key: const Key('expand'),
                      icon: const Icon(Icons.menu),
                      onPressed: () => setState(() => _collapsed = false),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        const SizedBox(width: 22, height: 22),
                        SizedBox(width: sp.sp2),
                        Text(
                          'ClipShare',
                          style: TextStyle(color: colors.ink),
                        ),
                        const Spacer(),
                        CIconButton(
                          key: const Key('collapse'),
                          size: CIconButtonSize.md,
                          icon: const Icon(Icons.chevron_left),
                          onPressed: () => setState(() => _collapsed = true),
                        ),
                      ],
                    ),
                  ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_collapsed) const Text('Body'),
              ],
            ),
          ),
          const Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}

void main() {
  testWidgets('展开/收起期间按目标宽度布局，不产生 RenderFlex 溢出', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: const _SidebarHost(),
      ),
    );

    await tester.tap(find.byKey(const Key('expand')));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    expect(tester.getSize(find.byType(CSidebar)).width, 240);

    await tester.tap(find.byKey(const Key('collapse')));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      expect(tester.takeException(), isNull);
    }
    expect(tester.getSize(find.byType(CSidebar)).width, 64);
  });

  testWidgets('padding 内缩各段，内容按扣除内边距后的目标宽度布局', (tester) async {
    // 验证内边距内缩与内容宽度。
    // Verify padding insets and content width.
    const padding = EdgeInsets.fromLTRB(8, 12, 8, 8);
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: Scaffold(
          body: Row(
            children: [
              CSidebar(
                collapsed: false,
                padding: padding,
                brand: const SizedBox(key: Key('brand-slot'), height: 20),
                body: const SizedBox(key: Key('body-slot'), height: 20),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.byKey(const Key('brand-slot'))),
      const Offset(8, 12),
    );
    expect(
      tester.getSize(find.byKey(const Key('brand-slot'))).width,
      240 - padding.horizontal,
    );
  });

  testWidgets('收起过程中内容宽度跟随动画', (tester) async {
    // Collapse follows the animated width instead of jumping to the target.
    var collapsed = false;
    late StateSetter setState;
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
        home: Scaffold(
          body: Row(
            children: [
              StatefulBuilder(
                builder: (context, ss) {
                  setState = ss;
                  return CSidebar(
                    collapsed: collapsed,
                    brand: const SizedBox(key: Key('brand-slot'), height: 20),
                    body: const SizedBox(height: 20),
                  );
                },
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    setState(() => collapsed = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));

    final midWidth = tester.getSize(find.byKey(const Key('brand-slot'))).width;
    expect(midWidth, greaterThan(64));
    expect(midWidth, lessThan(240));

    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const Key('brand-slot'))).width, 64);
  });
}
