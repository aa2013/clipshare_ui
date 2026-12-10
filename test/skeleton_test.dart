import 'dart:ui' as ui;

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Future<List<List<int>>> _scanline(WidgetTester tester, Key boundaryKey) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(boundaryKey),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    try {
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      return [
        for (var x = 0; x < image.width; x++)
          [
            for (var channel = 0; channel < 4; channel++)
              bytes.getUint8((16 * image.width + x) * 4 + channel),
          ],
      ];
    } finally {
      image.dispose();
    }
  }))!;
}

void main() {
  for (final brightness in Brightness.values) {
    final theme = brightness == Brightness.light
        ? CTheme.light()
        : CTheme.dark();
    final colors = theme.extension<AppColors>()!;

    testWidgets('${brightness.name} sheen fades without dark bands', (
      tester,
    ) async {
      final boundaryKey = UniqueKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: const CSkeleton(width: 240, height: 32),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 800));
      final pixels = await _scanline(tester, boundaryKey);
      final base = colors.surface3.toARGB32();
      var peak = 0;
      for (var x = 8; x < 232; x++) {
        final coverage = 1 - ((x + 0.5) / 120 - 1).abs();
        final expected = Color.alphaBlend(
          colors.sheen.withValues(alpha: colors.sheen.a * coverage),
          colors.surface3,
        ).toARGB32();
        for (var channel = 0; channel < 3; channel++) {
          final shift = 16 - channel * 8;
          final baseChannel = (base >> shift) & 0xff;
          final expectedChannel = (expected >> shift) & 0xff;
          expect(
            pixels[x][channel],
            greaterThanOrEqualTo(baseChannel - 1),
            reason: 'Sheen must not darken the base at x=$x, channel=$channel',
          );
          expect(
            pixels[x][channel],
            closeTo(expectedChannel, 2),
            reason: 'Fade alpha only at x=$x, channel=$channel',
          );
        }
        if (pixels[x][0] > peak) peak = pixels[x][0];
      }
      expect(peak, greaterThan((base >> 16) & 0xff));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('${brightness.name} static skeleton has no moving sheen', (
      tester,
    ) async {
      final boundaryKey = UniqueKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: const CSkeleton(width: 240, height: 32, animated: false),
              ),
            ),
          ),
        ),
      );
      final before = await _scanline(tester, boundaryKey);
      await tester.pump(const Duration(milliseconds: 800));
      expect(await _scanline(tester, boundaryKey), before);
      expect(
        find.descendant(
          of: find.byType(CSkeleton),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNothing,
      );
      expect(tester.hasRunningAnimations, isFalse);
    });
  }
}
