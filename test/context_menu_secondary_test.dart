import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void _open(BuildContext context, Offset position, {required bool forward}) {
  CContextMenuPanel.show(
    context,
    globalPosition: position,
    barrierHitTestBehavior: HitTestBehavior.opaque,
    onSecondaryTapDown: forward
        ? (details) => _open(context, details.globalPosition, forward: true)
        : null,
    entries: const [CMenuEntry.item(label: 'Copy')],
  );
}

Widget _app({required bool forward}) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Builder(
      builder: (context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onSecondaryTapDown: (details) => _open(
          context,
          details.globalPosition,
          forward: forward,
        ),
        child: const SizedBox.expand(),
      ),
    ),
  );
}

void main() {
  testWidgets('opaque 遮罩转发右键，在新位置重开菜单', (tester) async {
    // Opaque barrier forwards secondary taps so the menu reopens at the new
    // position.
    await tester.pumpWidget(_app(forward: true));

    await tester.tapAt(const Offset(300, 300), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(CContextMenuPanel)),
      const Offset(300, 300),
    );

    await tester.tapAt(const Offset(600, 500), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.byType(CContextMenuPanel), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(CContextMenuPanel)),
      const Offset(600, 500),
    );
  });

  testWidgets('opaque 遮罩未转发右键时保持原菜单', (tester) async {
    // Without forwarding, a secondary tap under an opaque barrier keeps the
    // current menu unchanged.
    await tester.pumpWidget(_app(forward: false));

    await tester.tapAt(const Offset(300, 300), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(CContextMenuPanel)),
      const Offset(300, 300),
    );

    await tester.tapAt(const Offset(600, 500), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.byType(CContextMenuPanel), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(CContextMenuPanel)),
      const Offset(300, 300),
    );
  });
}