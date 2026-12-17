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

/// 以松约束给出 chip 行的最大宽度，模拟收缩宽度并居中的实际调用点。
/// Gives the chip row a loose max width, matching a shrink-wrapped centered
/// call site.
Widget _wrapChipRow(Widget child, {required double maxWidth}) {
  return _wrap(
    ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// 测试用空回调。
/// No-op callback for tests.
void _noopChanged(String _) {}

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

/// 各 chip 右边界相对 chip 行左缘的位置（含行尾内边距）。
/// Each chip's right boundary relative to the row's left edge, including the
/// trailing row padding.
List<double> _chipBoundaries(WidgetTester tester, {double trailingPadding = 16}) {
  final rowLeft = tester.getRect(find.byType(CChipRow)).left;
  final chips = find.byType(CChip);
  return [
    for (var i = 0; i < chips.evaluate().length; i++)
      tester.getRect(chips.at(i)).right - rowLeft + trailingPadding,
  ];
}

/// 断言视口右缘不会裁断 chip：只允许落在渐隐带内的残余露出。
/// Asserts no chip is cut at the viewport's right edge; only a remainder
/// inside the edge fade may show.
void _expectNoClippedChip(WidgetTester tester, {required double fadeExtent}) {
  final rowRect = tester.getRect(find.byType(CChipRow));
  final chips = find.byType(CChip);
  for (var i = 0; i < chips.evaluate().length; i++) {
    final chipRect = tester.getRect(chips.at(i));
    final fullyInside = chipRect.right <= rowRect.right + 0.01;
    final insideFade = chipRect.left >= rowRect.right - fadeExtent - 0.01;
    expect(fullyInside || insideFade, isTrue);
  }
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

  testWidgets('wholeItemViewport is off by default and keeps the overflow width', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapChipRow(
        const CChipRow(
          items: _manyItems,
          selectedKey: 'i0',
          onChanged: _noopChanged,
          fadeExtent: 8,
        ),
        maxWidth: 320,
      ),
    );

    final rowRect = tester.getRect(find.byType(CChipRow));
    expect(rowRect.width, closeTo(320, 0.01));
  });

  testWidgets('wholeItemViewport shrinks the viewport to a whole chip boundary', (
    tester,
  ) async {
    const fadeExtent = 8.0;
    Widget build(double maxWidth) {
      return _wrapChipRow(
        CChipRow(
          items: _manyItems,
          selectedKey: 'i0',
          onChanged: (_) {},
          fadeExtent: fadeExtent,
          wholeItemViewport: true,
        ),
        maxWidth: maxWidth,
      );
    }

    // 先按足够宽的视口量出各 chip 的边界。
    await tester.pumpWidget(build(800));
    await tester.pumpAndSettle();
    final boundaries = _chipBoundaries(tester);
    // 视口越过第三项仍被裁掉 24px（超过渐隐带）：应收敛到第二项边界。
    final available = boundaries[2] + 24;
    expect(boundaries[3] - available, greaterThan(fadeExtent));

    await tester.pumpWidget(build(available));
    await tester.pumpAndSettle();

    final rowRect = tester.getRect(find.byType(CChipRow));
    expect(rowRect.width, closeTo(boundaries[2], 0.01));
    _expectNoClippedChip(tester, fadeExtent: fadeExtent);
  });

  testWidgets('wholeItemViewport keeps the width when the clip fits the edge fade', (
    tester,
  ) async {
    const fadeExtent = 8.0;
    Widget build(double maxWidth) {
      return _wrapChipRow(
        CChipRow(
          items: _manyItems,
          selectedKey: 'i0',
          onChanged: (_) {},
          fadeExtent: fadeExtent,
          wholeItemViewport: true,
        ),
        maxWidth: maxWidth,
      );
    }

    await tester.pumpWidget(build(800));
    await tester.pumpAndSettle();
    final boundaries = _chipBoundaries(tester);
    // 第四项仅被裁掉 2px，落在渐隐带内：保持可用宽度不收敛。
    final available = boundaries[3] - 2;

    await tester.pumpWidget(build(available));
    await tester.pumpAndSettle();

    final rowRect = tester.getRect(find.byType(CChipRow));
    expect(rowRect.width, closeTo(available, 0.01));
  });

  testWidgets('wholeItemViewport keeps shrink-wrapping when all chips fit', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapChipRow(
        const CChipRow(
          items: _manyItems,
          selectedKey: 'i0',
          onChanged: _noopChanged,
          fadeExtent: 8,
          wholeItemViewport: true,
        ),
        maxWidth: 800,
      ),
    );
    await tester.pumpAndSettle();

    final rowRect = tester.getRect(find.byType(CChipRow));
    final boundaries = _chipBoundaries(tester);
    expect(rowRect.width, closeTo(boundaries.last, 0.01));
    expect(rowRect.width, lessThan(800));
  });

  testWidgets('wholeItemViewport keeps the width when even the first chip overflows', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapChipRow(
        const CChipRow(
          items: _manyItems,
          selectedKey: 'i0',
          onChanged: _noopChanged,
          fadeExtent: 8,
          wholeItemViewport: true,
        ),
        maxWidth: 40,
      ),
    );
    await tester.pumpAndSettle();

    final rowRect = tester.getRect(find.byType(CChipRow));
    expect(rowRect.width, closeTo(40, 0.01));
  });
}
