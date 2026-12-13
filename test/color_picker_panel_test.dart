import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('colorToHex', () {
    test('formats opaque colors as #RRGGBB', () {
      expect(colorToHex(const Color(0xFF1F2329)), '#1F2329');
      expect(colorToHex(const Color(0xFFFFFFFF)), '#FFFFFF');
    });

    test('drops alpha', () {
      expect(colorToHex(const Color(0x801F2329)), '#1F2329');
    });

    test('pads short channels', () {
      expect(colorToHex(const Color(0xFF000102)), '#000102');
    });
  });

  group('colorFromHex', () {
    test('parses #RRGGBB', () {
      expect(colorFromHex('#4E71C6'), const Color(0xFF4E71C6));
    });

    test('parses without leading hash and lower case', () {
      expect(colorFromHex('4e71c6'), const Color(0xFF4E71C6));
    });

    test('expands #RGB shorthand', () {
      expect(colorFromHex('#abc'), const Color(0xFFAABBCC));
    });

    test('keeps alpha from #AARRGGBB', () {
      expect(colorFromHex('#804E71C6'), const Color(0x804E71C6));
    });

    test('ignores surrounding whitespace', () {
      expect(colorFromHex('  #4E71C6 '), const Color(0xFF4E71C6));
    });

    test('rejects invalid input', () {
      expect(colorFromHex(''), isNull);
      expect(colorFromHex('#'), isNull);
      expect(colorFromHex('#12345'), isNull);
      expect(colorFromHex('#GGGGGG'), isNull);
      expect(colorFromHex('#1234567'), isNull);
    });
  });

  group('colorToArgbHex', () {
    test('keeps alpha in #AARRGGBB', () {
      expect(colorToArgbHex(const Color(0x801F2329)), '#801F2329');
      expect(colorToArgbHex(const Color(0xFF000102)), '#FF000102');
    });
  });

  testWidgets('showAlpha 开启时展示 alpha 输入并回传透明度', (tester) async {
    Color? changed;
    await tester.pumpWidget(
      _host(
        CColorPickerPanel(
          color: const Color(0x801F2329),
          showAlpha: true,
          onChanged: (color) => changed = color,
        ),
      ),
    );

    // 初始十六进制保留 alpha。
    // The initial hex keeps alpha.
    expect(find.text('#801F2329'), findsOneWidget);
    expect(_inputWithText('128'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: _inputWithText('128'),
        matching: find.byType(EditableText),
      ),
      '255',
    );
    await tester.pump();

    expect(changed, isNotNull);
    expect((changed!.toARGB32() >> 24) & 0xFF, 255);
  });

  testWidgets('showAlpha 开启时拖动透明度色带可把 alpha 调到两端', (tester) async {
    Color? changed;
    await tester.pumpWidget(
      _host(
        CColorPickerPanel(
          color: const Color(0xFF1F2329),
          showAlpha: true,
          onChanged: (color) => changed = color,
        ),
      ),
    );

    final alphaBar = find.byWidgetPredicate(
      (widget) =>
          widget is CustomPaint &&
          widget.painter.runtimeType.toString() == '_AlphaBarPainter',
    );
    final rect = tester.getRect(alphaBar);
    await tester.tapAt(Offset(rect.right - 1, rect.center.dy));
    await tester.pump();
    expect(changed, isNotNull);
    expect((changed!.toARGB32() >> 24) & 0xFF, greaterThan(250));

    await tester.tapAt(Offset(rect.left + 1, rect.center.dy));
    await tester.pump();
    expect((changed!.toARGB32() >> 24) & 0xFF, lessThan(5));
  });

  testWidgets('未开启 alpha 时忽略传入透明度', (tester) async {
    Color? changed;
    await tester.pumpWidget(
      _host(
        CColorPickerPanel(
          color: const Color(0x801F2329),
          onChanged: (color) => changed = color,
        ),
      ),
    );

    // 不透明模式下十六进制只显示 RGB。
    // Opaque mode shows RGB only in the hex field.
    expect(find.text('#1F2329'), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: _inputWithText('#1F2329'),
        matching: find.byType(EditableText),
      ),
      '#801F2329',
    );
    await tester.pump();

    expect(changed, isNotNull);
    expect((changed!.toARGB32() >> 24) & 0xFF, 255);
  });

  group('CColorPickerGeometry', () {
    final geometry = CColorPickerGeometry.resolve();

    test('keeps the square square and the hue bar narrow', () {
      expect(geometry.square.width, geometry.square.height);
      expect(geometry.hueBar.width, lessThan(geometry.square.width / 4));
      expect(geometry.hueBar.height, geometry.square.height);
      // 色相条在方块右侧且不重叠。
      expect(geometry.hueBar.left, greaterThan(geometry.square.right));
    });

    test('keeps both widgets inside the canvas', () {
      final size = geometry.size;
      expect(geometry.square.left, greaterThan(0));
      expect(geometry.square.top, greaterThan(0));
      expect(geometry.hueBar.right, lessThan(size.width));
      expect(geometry.square.bottom, lessThan(size.height));
    });

    test('maps the square corners to the S/V extremes', () {
      final topLeft = geometry.square.topLeft;
      final bottomRight = geometry.square.bottomRight;
      expect(geometry.saturationAt(topLeft), 0);
      expect(geometry.valueAt(topLeft), 1);
      expect(geometry.saturationAt(bottomRight), 1);
      expect(geometry.valueAt(bottomRight), 0);
    });

    test('valuePoint inverts through saturationAt and valueAt', () {
      for (final pair in [(0.0, 1.0), (1.0, 1.0), (1.0, 0.0), (0.5, 0.5)]) {
        final point = geometry.valuePoint(pair.$1, pair.$2);
        expect(geometry.saturationAt(point), closeTo(pair.$1, 0.001));
        expect(geometry.valueAt(point), closeTo(pair.$2, 0.001));
      }
    });

    test('clamps points outside the square', () {
      final outside = geometry.square.bottomRight + const Offset(40, 40);
      expect(geometry.saturationAt(outside), 1.0);
      expect(geometry.valueAt(outside), 0.0);
    });

    test('hue 0 sits at the bar top and grows downward', () {
      final top = geometry.huePoint(0);
      expect(top.dx, closeTo(geometry.hueBar.center.dx, 0.001));
      expect(top.dy, closeTo(geometry.hueBar.top, 0.001));

      final bottom = geometry.huePoint(359.999);
      expect(bottom.dy, closeTo(geometry.hueBar.bottom, 0.01));
    });

    test('hueAt inverts huePoint', () {
      for (final hue in [0.0, 45.0, 90.0, 180.0, 270.0, 359.0]) {
        expect(geometry.hueAt(geometry.huePoint(hue)), closeTo(hue, 0.001));
      }
    });

    test('classifies square and bar points by region', () {
      expect(
        geometry.regionAt(geometry.valuePoint(0.5, 0.5)),
        CColorPickerRegion.square,
      );
      expect(geometry.regionAt(geometry.huePoint(120)), CColorPickerRegion.hue);
    });
  });
}

/// 取色面板宿主：提供主题与居中约束。
/// Picker host: supplies the theme and centered constraints.
Widget _host(Widget child) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(
      body: Center(
        child: SingleChildScrollView(child: child),
      ),
    ),
  );
}

/// 按 CInput 的当前文本定位输入框。
/// Locate an input by its current controller text.
Finder _inputWithText(String text) {
  return find.byWidgetPredicate(
    (widget) => widget is CInput && widget.controller?.text == text,
  );
}
