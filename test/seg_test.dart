import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 分段控件测试宿主，需提供 CTheme 的 token 扩展。
/// Segmented control test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

const _longOptions = ['Alpha', 'Beta', 'Gamma', 'Delta', 'Epsilon'];

/// 断言条目完整落在分段控件视口内。
/// Asserts an item sits fully inside the segmented control viewport.
void _expectVisible(WidgetTester tester, String label) {
  final segRect = tester.getRect(find.byType(CSeg));
  final itemRect = tester.getRect(
    find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
  );
  expect(itemRect.left, greaterThanOrEqualTo(segRect.left - 0.01));
  expect(itemRect.right, lessThanOrEqualTo(segRect.right + 0.01));
}

/// 断言指示块与选中条目完全重合。
/// Asserts the indicator matches the selected item exactly.
void _expectIndicatorMatches(WidgetTester tester, String label) {
  final thumbRect = tester.getRect(
    find.descendant(
      of: find.byType(CSeg),
      matching: find.byType(AnimatedPositioned),
    ),
  );
  final itemRect = tester.getRect(
    find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
  );
  expect(thumbRect, itemRect);
}

void main() {
  testWidgets(
    'stretch keeps oversized option inside the segment width',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 240,
            child: CSeg(
              stretch: true,
              selectedIndex: 0,
              options: [
                const Text('规则'),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('模块'),
                    const SizedBox(width: 3),
                    CIconButton(
                      size: .xs,
                      icon: const Icon(Icons.info_outline),
                      onPressed: () {},
                    ),
                  ],
                ),
                const Text('脚本'),
              ],
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      double itemWidth(String label) {
        return tester.getSize(
          find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
        ).width;
      }

      final rulesWidth = itemWidth('规则');
      final modulesWidth = itemWidth('模块');
      final scriptsWidth = itemWidth('脚本');
      expect(modulesWidth - rulesWidth, lessThanOrEqualTo(1));
      expect(modulesWidth - scriptsWidth, lessThanOrEqualTo(1));
      expect(tester.getSize(find.byType(CSeg)).width, 240);
    },
  );

  testWidgets(
    'initially clipped selection is scrolled into view',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 200,
            child: CSeg.fromStrings(
              selectedIndex: 4,
              options: _longOptions,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      _expectVisible(tester, 'Epsilon');
      _expectIndicatorMatches(tester, 'Epsilon');
    },
  );

  testWidgets(
    'selection change reveals the newly selected clipped option',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      Widget build({required int selectedIndex}) {
        return _wrap(
          SizedBox(
            width: 200,
            child: CSeg.fromStrings(
              selectedIndex: selectedIndex,
              options: _longOptions,
              onChanged: (_) {},
            ),
          ),
        );
      }

      await tester.pumpWidget(build(selectedIndex: 0));
      await tester.pumpAndSettle();
      _expectVisible(tester, 'Alpha');

      await tester.pumpWidget(build(selectedIndex: 4));
      await tester.pumpAndSettle();
      _expectVisible(tester, 'Epsilon');
      _expectIndicatorMatches(tester, 'Epsilon');

      // 反向滚动：选中回前项时同样完整露出。
      // Reverse scrolling reveals the earlier option as well.
      await tester.pumpWidget(build(selectedIndex: 0));
      await tester.pumpAndSettle();
      _expectVisible(tester, 'Alpha');
      _expectIndicatorMatches(tester, 'Alpha');
    },
  );

  testWidgets(
    'tapping a clipped option scrolls it fully into view',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: 150,
                child: CSeg.fromStrings(
                  selectedIndex: selected,
                  options: _longOptions,
                  onChanged: (index) => setState(() => selected = index),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 第二个条目右侧被视口裁切，点击后应滚动到完整可见。
      // The second item is clipped at the right edge; tapping it should scroll it into view.
      final segRect = tester.getRect(find.byType(CSeg));
      final betaRect = tester.getRect(
        find.ancestor(of: find.text('Beta'), matching: find.byType(InkWell)),
      );
      expect(betaRect.right, greaterThan(segRect.right));
      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();

      expect(selected, 1);
      _expectVisible(tester, 'Beta');
      _expectIndicatorMatches(tester, 'Beta');
    },
  );

  testWidgets(
    'already visible selection keeps the scroll offset',
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
    (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: 200,
                child: CSeg.fromStrings(
                  selectedIndex: selected,
                  options: _longOptions,
                  onChanged: (index) => setState(() => selected = index),
                ),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final before = tester.getRect(
        find.ancestor(of: find.text('Alpha'), matching: find.byType(InkWell)),
      );
      await tester.tap(find.text('Beta'));
      await tester.pumpAndSettle();
      final after = tester.getRect(
        find.ancestor(of: find.text('Alpha'), matching: find.byType(InkWell)),
      );

      // 选中的可见项无需滚动，视口位置保持不变。
      // A visible selection needs no scrolling, so the viewport stays put.
      expect(after.left, closeTo(before.left, 0.01));
    },
  );
}