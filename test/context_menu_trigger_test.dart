import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _labels = ['复制内容', '取消置顶', '修改内容'];

/// 触发控件尺寸，同小号图标按钮。
/// Trigger size, same as the small icon button.
const _buttonSize = Size(28, 28);

/// 三条菜单项的面板高度：每项 32 加面板上下内边距 12。
/// Panel height of three items: 32 each plus 12 vertical padding.
const _menuHeight = 108.0;

/// 菜单在控件上下两侧都放不下的矮视口。
/// Short viewport where the menu fits on neither side of the control.
const _shortViewport = Size(384, 200);

/// 高过矮视口的九条菜单项。
/// Nine menu items, taller than the short viewport.
const _tallLabels = [
  'item 1',
  'item 2',
  'item 3',
  'item 4',
  'item 5',
  'item 6',
  'item 7',
  'item 8',
  'item 9',
];

const _buttonKey = Key('trigger');

final _button = find.byKey(_buttonKey);
final _menu = find.byType(CContextMenuPanel);

/// 长菜单的末项。
/// Last item of the tall menu.
final _lastItem = find.descendant(of: _menu, matching: find.text('item 9'));

List<CMenuEntry> get _entries => [
  for (final label in _labels)
    CMenuEntry.item(label: label, icon: const Icon(Icons.copy)),
];

List<CMenuEntry> get _tallEntries => [
  for (final label in _tallLabels)
    CMenuEntry.item(label: label, icon: const Icon(Icons.copy)),
];

/// 左上角放一个固定尺寸的触发控件。
/// Places a fixed-size trigger widget at the given offset.
Widget _app({Offset buttonOffset = const Offset(700, 200)}) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(
      body: Stack(
        children: [
          Positioned.fromRect(
            rect: buttonOffset & _buttonSize,
            child: const SizedBox(key: _buttonKey),
          ),
        ],
      ),
    ),
  );
}

/// 以指针或控件矩形为锚点打开菜单；[entries] 缺省为三条菜单项。
/// Opens the menu anchored to a pointer or to a widget rect; [entries]
/// defaults to the three-item menu.
Future<void> _open(
  WidgetTester tester, {
  Offset? pointer,
  Rect? anchorRect,
  double minWidth = 0,
  List<CMenuEntry>? entries,
}) async {
  await CContextMenuPanel.show(
    tester.element(_button),
    globalPosition: pointer,
    anchorRect: anchorRect,
    minWidth: minWidth,
    entries: entries ?? _entries,
  );
  await tester.pumpAndSettle();
}

/// 断言菜单项文案均未被省略号截断。
/// Asserts no menu label is ellipsized.
void _expectNotTruncated(WidgetTester tester) {
  for (final label in _labels) {
    final text = find.descendant(of: _menu, matching: find.text(label));
    expect(
      tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
      isFalse,
      reason: label,
    );
  }
}

void main() {
  group('菜单宽度', () {
    testWidgets('minWidth 为 0 时面板按内容自适应宽度', (tester) async {
      await tester.pumpWidget(_app());
      await _open(tester, pointer: const Offset(100, 100));

      final width = tester.getSize(_menu).width;
      expect(width, lessThan(CContextMenuPanel.defaultMinWidth));
      expect(width, greaterThan(0));
      _expectNotTruncated(tester);
    });

    testWidgets('minWidth 取默认值时不小于默认最小宽度', (tester) async {
      await tester.pumpWidget(_app());
      await _open(
        tester,
        pointer: const Offset(100, 100),
        minWidth: CContextMenuPanel.defaultMinWidth,
      );

      final width = tester.getSize(_menu).width;
      expect(width, greaterThanOrEqualTo(CContextMenuPanel.defaultMinWidth));
      _expectNotTruncated(tester);
    });
  });

  group('锚定到控件', () {
    testWidgets('下方放得下时贴在控件下方，右缘对齐', (tester) async {
      await tester.pumpWidget(_app());
      final anchor = tester.getRect(_button);
      await _open(tester, anchorRect: anchor);

      final rect = tester.getRect(_menu);
      expect(rect.top, anchor.bottom + CContextMenuPanel.defaultAnchorGap);
      expect(rect.right, anchor.right);
      expect(rect.height, _menuHeight);
    });

    testWidgets('下方放不下时翻到控件上方，右缘对齐', (tester) async {
      await tester.pumpWidget(_app(buttonOffset: const Offset(700, 520)));
      final anchor = tester.getRect(_button);
      await _open(tester, anchorRect: anchor);

      final rect = tester.getRect(_menu);
      expect(rect.bottom, anchor.top - CContextMenuPanel.defaultAnchorGap);
      expect(rect.right, anchor.right);
      expect(rect.height, _menuHeight);
    });

    testWidgets('控件贴近左缘时面板不越过视口左边界', (tester) async {
      await tester.pumpWidget(_app(buttonOffset: const Offset(4, 200)));
      final anchor = tester.getRect(_button);
      await _open(tester, anchorRect: anchor);

      expect(tester.getRect(_menu).left, 0);
    });
  });

  group('放不下时', () {
    /// 固定为矮视口，用例结束后恢复默认。
    /// Fixes the short viewport and restores it afterwards.
    void useShortViewport(WidgetTester tester) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = _shortViewport;
      addTearDown(tester.view.reset);
    }

    testWidgets('上下都放不下时面板收进视口，右缘仍对齐控件', (tester) async {
      useShortViewport(tester);
      await tester.pumpWidget(_app(buttonOffset: const Offset(200, 100)));
      final anchor = tester.getRect(_button);
      await _open(tester, anchorRect: anchor);

      final rect = tester.getRect(_menu);
      expect(rect.top, 0);
      expect(rect.bottom, lessThanOrEqualTo(_shortViewport.height));
      expect(rect.height, _menuHeight);
      expect(rect.right, anchor.right);
    });

    testWidgets('菜单比视口还高时按视口限高，面板内可滚动到末项', (tester) async {
      useShortViewport(tester);
      await tester.pumpWidget(_app(buttonOffset: const Offset(200, 40)));
      final anchor = tester.getRect(_button);
      await _open(tester, anchorRect: anchor, entries: _tallEntries);

      final rect = tester.getRect(_menu);
      expect(rect.top, 0);
      expect(rect.height, _shortViewport.height);
      expect(_lastItem.hitTestable(), findsNothing);

      await tester.drag(_menu, const Offset(0, -200));
      await tester.pumpAndSettle();

      expect(_lastItem.hitTestable(), findsOneWidget);
    });
  });
}
