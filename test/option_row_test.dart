import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 承载待测选项的有界行宽。
/// Bounded row width hosting the option under test.
const _rowWidth = 360.0;

/// 点击行尾空白处时距右边缘的内缩量。
/// Inset from the right edge when tapping the blank trailing area.
const _edgeInset = 4.0;

/// 超过行宽的标签字符数。
/// Character count of a label longer than the row.
const _longLabelLength = 40;

/// 比选项内容更宽的正文文案，用于撑开按内容收缩的弹窗正文。
/// Body copy wider than the option content, used to widen a shrink-wrapped
/// dialog body.
const _wideBodyText = '一段比选项内容更宽的正文';

/// 复选框与单选钮共用同一套铺满规则。
/// Checkbox and radio share the same fill rule.
enum _Kind { checkbox, radio }

/// 选中变化回调；两种控件都回传选项标签。
/// Selection callback; both controls report the option label.
typedef _OnChanged = void Function(String label);

/// 用浅色主题承载待测控件，避免测试依赖应用层主题。
/// Hosts widgets under the light theme so tests do not depend on the app.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(body: Center(child: child)),
  );
}

/// 构造指定类型的选项，标签与值同为 [label]。
/// Builds an option of the given kind whose label and value are both [label].
Widget _option(_Kind kind, String label, {bool shrinkWrap = false, _OnChanged? onChanged}) {
  return switch (kind) {
    .checkbox => CCheckbox<String>(
      label: label,
      shrinkWrap: shrinkWrap,
      onChanged: (_) => onChanged?.call(label),
    ),
    .radio => CRadio<String>(
      value: label,
      label: label,
      shrinkWrap: shrinkWrap,
      onChanged: onChanged,
    ),
  };
}

/// 构造包含两个选项的控件分组。
/// Builds a group holding two options.
Widget _group(_Kind kind, Axis direction) {
  final options = [
    _option(kind, 'A'),
    _option(kind, 'B'),
  ];
  return switch (kind) {
    .checkbox => CCheckboxGroup<String>(
      values: const [],
      onChanged: (_) {},
      direction: direction,
      children: options,
    ),
    .radio => CRadioGroup<String>(
      value: null,
      onChanged: (_) {},
      direction: direction,
      children: options,
    ),
  };
}

/// 按类型定位选项控件。
/// Locates the option widgets of the given kind.
Finder _optionOf(_Kind kind) {
  return find.byWidgetPredicate((widget) => switch (kind) {
    .checkbox => widget is CCheckbox<String>,
    .radio => widget is CRadio<String>,
  });
}

/// 读取选项的可点击区域宽度，即其内部 InkWell 的宽度。
/// Reads the option's tap area width, carried by its inner InkWell.
double _tapWidthOf(WidgetTester tester, _Kind kind) {
  final ink = find.descendant(
    of: _optionOf(kind),
    matching: find.byType(InkWell),
  );
  return tester.getSize(ink).width;
}

/// 父级宽度有界但约束松驰，对应弹窗正文里纵向排列的场景。
/// Bounded yet loose parent, as in options stacked in a dialog body.
Widget _stacked(Widget option) {
  return SizedBox(
    width: _rowWidth,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [option],
    ),
  );
}

/// 父级宽度无界且高度有界，对应放在 Row 内的场景。
/// Unbounded width with a bounded height, as inside a Row.
Widget _inline(Widget option) {
  return SizedBox(
    width: _rowWidth,
    child: Row(children: [option]),
  );
}

void main() {
  for (final kind in _Kind.values) {
    final name = kind.name;

    testWidgets('$name fills the bounded row and keeps its content height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(_stacked(_option(kind, 'A', shrinkWrap: true))),
      );
      final content = tester.getSize(_optionOf(kind));

      await tester.pumpWidget(_wrap(_stacked(_option(kind, 'A'))));
      expect(tester.getSize(_optionOf(kind)), Size(_rowWidth, content.height));
      expect(_tapWidthOf(tester, kind), _rowWidth);
    });

    testWidgets('$name sizes to its content inside a Row', (tester) async {
      await tester.pumpWidget(_wrap(_inline(_option(kind, 'A'))));
      final inline = tester.getSize(_optionOf(kind));
      expect(inline.width, lessThan(_rowWidth));

      await tester.pumpWidget(
        _wrap(_stacked(_option(kind, 'A', shrinkWrap: true))),
      );
      // 无界宽度下的尺寸即内容尺寸，且不随 Row 的有界高度被拉伸。
      // The unbounded size is the content size, not stretched by the Row's
      // bounded height.
      expect(tester.getSize(_optionOf(kind)), inline);
      expect(_tapWidthOf(tester, kind), inline.width);
    });

    testWidgets('$name responds to a tap on the blank trailing area', (
      tester,
    ) async {
      final tapped = <String>[];
      final host = _stacked(_option(kind, 'A', onChanged: tapped.add));
      await tester.pumpWidget(_wrap(host));
      final rowRect = tester.getRect(find.byWidget(host));
      final centerY = tester.getRect(_optionOf(kind)).center.dy;
      final tapX = rowRect.right - _edgeInset;

      // 落点位于标签右侧的空白处，而非选项自身的内容区域。
      // The tap lands in the blank area right of the label, not on the content.
      expect(tapX, greaterThan(tester.getRect(find.text('A')).right));
      await tester.tapAt(Offset(tapX, centerY));
      expect(tapped, ['A']);
    });

    testWidgets('$name wraps a label longer than the row', (tester) async {
      await tester.pumpWidget(_wrap(_inline(_option(kind, 'A'))));
      final singleLineHeight = tester.getSize(_optionOf(kind)).height;

      await tester.pumpWidget(
        _wrap(_stacked(_option(kind, 'A' * _longLabelLength))),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(_optionOf(kind)).height,
        greaterThan(singleLineHeight),
      );
    });

    testWidgets('$name group stacks options as full-width rows', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(SizedBox(width: _rowWidth, child: _group(kind, Axis.vertical))),
      );
      expect(tester.getSize(_optionOf(kind).first).width, _rowWidth);
      expect(tester.getSize(_optionOf(kind).last).width, _rowWidth);
    });

    testWidgets('$name group lays out horizontal options by content width', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          SizedBox(width: _rowWidth, child: _group(kind, Axis.horizontal)),
        ),
      );
      final first = tester.getRect(_optionOf(kind).first);
      final last = tester.getRect(_optionOf(kind).last);
      expect(first.width, lessThan(_rowWidth));
      expect(last.width, lessThan(_rowWidth));
      // 同一行的两个选项顶部对齐且互不重叠。
      // Both options share a row: same top and no overlap.
      expect(last.top, first.top);
      expect(last.left, greaterThanOrEqualTo(first.right));
    });

    testWidgets('$name keeps a shrink-wrapped dialog panel at content width', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          CDialogPanel(
            title: '提示',
            shrinkWrap: true,
            body: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(_wideBodyText),
                _option(kind, 'A'),
              ],
            ),
          ),
        ),
      );

      // 面板的实际宽度由玻璃底材承载。
      // The panel width is carried by the glass surface.
      final surface = find.descendant(
        of: find.byType(CDialogPanel),
        matching: find.byType(CGlassSurface),
      );
      final panelWidth = tester.getSize(surface).width;
      final bodyWidth = tester
          .getSize(
            find.ancestor(of: _optionOf(kind), matching: find.byType(Column)).first,
          )
          .width;
      // 铺满不会把按内容收缩的面板撑到最大宽度，选项与正文同宽。
      // Filling does not stretch a shrink-wrapped panel to its max width; the
      // option is as wide as the body.
      expect(panelWidth, lessThan(CDialogPanel.defaultMaxWidth));
      expect(_tapWidthOf(tester, kind), bodyWidth);
    });
  }
}
