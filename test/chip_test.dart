import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// chip 测试宿主，需提供 CTheme 的 token 扩展。
/// Chip test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('tapping the remove button fires onDeleted only', (
    tester,
  ) async {
    var deleted = 0;
    var tapped = 0;
    await tester.pumpWidget(
      _wrap(
        CChip(
          label: 'tag',
          onTap: () => tapped++,
          onDeleted: () => deleted++,
        ),
      ),
    );

    expect(find.byIcon(Icons.close), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(deleted, 1);
    expect(tapped, 0);
  });

  testWidgets('chip body still fires onTap when a remove button is present', (
    tester,
  ) async {
    var deleted = 0;
    var tapped = 0;
    await tester.pumpWidget(
      _wrap(
        CChip(
          label: 'tag',
          onTap: () => tapped++,
          onDeleted: () => deleted++,
        ),
      ),
    );

    await tester.tap(find.text('tag'));
    await tester.pump();

    expect(tapped, 1);
    expect(deleted, 0);
  });

  testWidgets('custom delete icon replaces the default close icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        CChip(
          label: 'tag',
          deleteIcon: const Icon(Icons.delete),
          onDeleted: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.delete), findsOneWidget);
    expect(find.byIcon(Icons.close), findsNothing);
  });

  testWidgets('remove button is absent without onDeleted', (tester) async {
    await tester.pumpWidget(_wrap(const CChip(label: 'tag')));

    expect(find.byIcon(Icons.close), findsNothing);
  });
}
