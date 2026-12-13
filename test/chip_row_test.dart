import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// chip 行测试宿主，需提供 CTheme 的 token 扩展。
/// Chip row test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

const _items = [
  CChipRowItem(key: 'all', label: 'All'),
  CChipRowItem(key: 'text', label: 'Text'),
];

/// 条目足够多，窄视口下必有被裁切的 chip。
/// Enough items that a narrow viewport always clips some chips.
const _manyItems = [
  CChipRowItem(key: 'i0', label: 'Item 0'),
  CChipRowItem(key: 'i1', label: 'Item 1'),
  CChipRowItem(key: 'i2', label: 'Item 2'),
  CChipRowItem(key: 'i3', label: 'Item 3'),
  CChipRowItem(key: 'i4', label: 'Item 4'),
  CChipRowItem(key: 'i5', label: 'Item 5'),
];

/// 选中项需完整落在视口内。
/// The selected chip must sit fully inside the viewport.
void _expectVisible(WidgetTester tester, String label) {
  final rowRect = tester.getRect(find.byType(CChipRow));
  final chipRect = tester.getRect(find.widgetWithText(CChip, label));
  expect(chipRect.left, greaterThanOrEqualTo(rowRect.left - 0.01));
  expect(chipRect.right, lessThanOrEqualTo(rowRect.right + 0.01));
}

void main() {
  testWidgets('chip padding, background and radius are forwarded to every chip', (
    tester,
  ) async {
    const padding = EdgeInsets.symmetric(horizontal: 12, vertical: 8);
    const radius = BorderRadius.all(Radius.circular(999));
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 320,
          child: CChipRow(
            items: _items,
            selectedKey: 'all',
            onChanged: (_) {},
            chipPadding: padding,
            chipBackgroundColor: Colors.transparent,
            chipBorderRadius: radius,
          ),
        ),
      ),
    );

    final chips = tester.widgetList<CChip>(find.byType(CChip));
    expect(chips, hasLength(2));
    for (final chip in chips) {
      expect(chip.padding, padding);
      expect(chip.backgroundColor, Colors.transparent);
      expect(chip.borderRadius, radius);
    }
  });

  testWidgets('edge fade renders a dst-in shader mask only when enabled', (
    tester,
  ) async {
    Widget build({required double fadeExtent}) {
      return _wrap(
        SizedBox(
          width: 320,
          child: CChipRow(
            items: _items,
            selectedKey: 'all',
            onChanged: (_) {},
            fadeExtent: fadeExtent,
          ),
        ),
      );
    }

    await tester.pumpWidget(build(fadeExtent: 0));
    expect(find.byType(ShaderMask), findsNothing);

    await tester.pumpWidget(build(fadeExtent: 12));
    final mask = tester.widget<ShaderMask>(find.byType(ShaderMask));
    expect(mask.blendMode, BlendMode.dstIn);
  });

  testWidgets('initially clipped selection is scrolled into view', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 200,
          child: CChipRow(
            items: _manyItems,
            selectedKey: 'i5',
            onChanged: (_) {},
            fadeExtent: 8,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    _expectVisible(tester, 'Item 5');
  });

  testWidgets('selection change reveals the newly selected clipped chip', (
    tester,
  ) async {
    Widget build({required String selectedKey}) {
      return _wrap(
        SizedBox(
          width: 200,
          child: CChipRow(
            items: _manyItems,
            selectedKey: selectedKey,
            onChanged: (_) {},
            fadeExtent: 8,
          ),
        ),
      );
    }

    await tester.pumpWidget(build(selectedKey: 'i0'));
    await tester.pumpAndSettle();
    _expectVisible(tester, 'Item 0');

    await tester.pumpWidget(build(selectedKey: 'i5'));
    await tester.pumpAndSettle();
    _expectVisible(tester, 'Item 5');

    // 反向滚动：选中回首项时同样完整露出。
    await tester.pumpWidget(build(selectedKey: 'i0'));
    await tester.pumpAndSettle();
    _expectVisible(tester, 'Item 0');
  });

  testWidgets('already visible selection keeps the scroll offset', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 400,
          child: CChipRow(
            items: _manyItems,
            selectedKey: 'i1',
            onChanged: (_) {},
            fadeExtent: 8,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 选中项本就完整可见：首个 chip 保持在左侧内边距处，不发生滚动。
    final rowRect = tester.getRect(find.byType(CChipRow));
    final firstChip = tester.getRect(find.widgetWithText(CChip, 'Item 0'));
    expect(firstChip.left, closeTo(rowRect.left + 16, 0.01));
    _expectVisible(tester, 'Item 1');
  });
}
