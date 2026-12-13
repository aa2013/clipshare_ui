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
  testWidgets('custom border radius shapes the chip background', (
    tester,
  ) async {
    const radius = BorderRadius.all(Radius.circular(999));
    await tester.pumpWidget(
      _wrap(const CChip(label: 'tag', borderRadius: radius)),
    );

    final container = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(CChip),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.borderRadius, radius);
  });

  testWidgets('transparent background keeps the hover hue at zero alpha', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        CChip(
          label: 'tag',
          backgroundColor: Colors.transparent,
          onTap: () {},
        ),
      ),
    );

    final container = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(CChip),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final color = (container.decoration! as BoxDecoration).color!;
    // 静止态与悬停色同源，插值不会经过透明黑而闪出灰影。
    // The resting fill shares the hover hue, so the transition never greys out.
    expect(color.a, 0);
    expect(color.withValues(alpha: 1), AppColors.light.surface3);
  });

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
