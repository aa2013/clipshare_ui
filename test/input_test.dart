import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(
      body: Center(
        child: SizedBox(width: 320, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('trailing 插槽渲染在输入框行尾', (tester) async {
    // Trailing slot renders after the text field.
    var cleared = 0;
    await tester.pumpWidget(
      _wrap(
        CInput(
          placeholder: 'search',
          prefixIcon: const Icon(Icons.search),
          trailing: IconButton(
            key: const Key('clear'),
            icon: const Icon(Icons.close),
            onPressed: () => cleared++,
          ),
        ),
      ),
    );

    expect(find.text('search'), findsOneWidget);
    expect(find.byKey(const Key('clear')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const Key('clear'))).dx,
      greaterThan(tester.getTopLeft(find.byType(EditableText)).dx),
    );

    await tester.tap(find.byKey(const Key('clear')));
    expect(cleared, 1);
  });

  testWidgets('输入内容通过 onChanged 回调', (tester) async {
    // Typing reports through onChanged.
    String? value;
    await tester.pumpWidget(
      _wrap(CInput(onChanged: (text) => value = text)),
    );
    await tester.enterText(find.byType(EditableText), 'abc');
    expect(value, 'abc');
  });

  testWidgets('点击输入区触发 onTap', (tester) async {
    // Tapping the input reports through onTap.
    var taps = 0;
    await tester.pumpWidget(_wrap(CInput(onTap: () => taps++)));
    await tester.tap(find.byType(EditableText));
    expect(taps, 1);
  });

  testWidgets('autofocus 与 keyboardType 透传给文本框', (tester) async {
    // autofocus and keyboardType are forwarded to the text field.
    await tester.pumpWidget(
      _wrap(CInput(autofocus: true, keyboardType: TextInputType.number)),
    );

    final field = tester.widget<TextField>(find.byType(CTextField));
    expect(field.autofocus, isTrue);
    expect(field.keyboardType, TextInputType.number);
  });

  testWidgets('inputFormatters 过滤非数字字符', (tester) async {
    // inputFormatters strip non-digit characters from typing and pasting.
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _wrap(
        CInput(
          controller: controller,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
      ),
    );

    await tester.enterText(find.byType(EditableText), 'ab12cd');
    expect(controller.text, '12');
  });

  testWidgets('readOnly、错误提示与行数范围透传', (tester) async {
    // readOnly, error text and line range are forwarded to the text field.
    await tester.pumpWidget(
      _wrap(
        CInput(
          initialValue: 'fixed',
          readOnly: true,
          errorText: 'invalid',
          minLines: 4,
          maxLines: 4,
        ),
      ),
    );

    final field = tester.widget<TextField>(find.byType(CTextField));
    expect(field.readOnly, isTrue);
    expect(field.minLines, 4);
    expect(field.maxLines, 4);
    expect(find.text('invalid'), findsOneWidget);
  });

  testWidgets('clearable 在有文本时显示清除按钮并回调', (tester) async {
    // The built-in clear button appears with text, clears the controller and fires onClear.
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var cleared = 0;

    await tester.pumpWidget(
      _wrap(
        CInput(
          controller: controller,
          clearable: true,
          clearTooltip: 'clear',
          onClear: () => cleared++,
        ),
      ),
    );

    expect(find.byIcon(Icons.close), findsNothing);

    await tester.enterText(find.byType(EditableText), 'abc');
    await tester.pump();

    expect(find.byIcon(Icons.close), findsOneWidget);
    final buttonSize = tester.getSize(
      find.ancestor(
        of: find.byIcon(Icons.close),
        matching: find.byType(InkWell),
      ),
    );
    expect(buttonSize, const Size(24, 24));

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(controller.text, isEmpty);
    expect(cleared, 1);
    expect(find.byIcon(Icons.close), findsNothing);

    controller.text = 'x';
    await tester.pump();
    expect(find.byIcon(Icons.close), findsOneWidget);
  });
}