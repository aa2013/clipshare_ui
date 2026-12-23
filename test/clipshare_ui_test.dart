import 'dart:ui' as ui;

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind, kSecondaryButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _glassPanelBounds = Rect.fromLTWH(100, 84, 120, 88);

Map<String, Offset> _glassProbePoints(BorderRadius radius) {
  const panel = _glassPanelBounds;
  // Stay near the rounded corner while leaving an antialiasing margin, so normal edge blending is not treated as contamination.
  Offset cornerInset(Radius corner) => Offset(corner.x * 0.3 + 3, corner.y * 0.3 + 3);
  final topRight = cornerInset(radius.topRight);
  final bottomLeft = cornerInset(radius.bottomLeft);
  return {
    'inside center': panel.center,
    'inside left': panel.centerLeft + const Offset(2, 0),
    'inside right': panel.centerRight - const Offset(3, 0),
    'inside top': panel.topCenter + const Offset(0, 2),
    'inside bottom': panel.bottomCenter - const Offset(0, 3),
    'inside top-left corner': panel.topLeft + cornerInset(radius.topLeft),
    'inside top-right corner':
        panel.topRight + Offset(-topRight.dx, topRight.dy),
    'inside bottom-right corner':
        panel.bottomRight - cornerInset(radius.bottomRight),
    'inside bottom-left corner':
        panel.bottomLeft + Offset(bottomLeft.dx, -bottomLeft.dy),
    'outside left': panel.centerLeft - const Offset(4, 0),
    'outside right': panel.centerRight + const Offset(3, 0),
    'outside top': panel.topCenter - const Offset(0, 4),
    'outside bottom': panel.bottomCenter + const Offset(0, 3),
    'untouched background': const Offset(16, 16),
  };
}

void _expectGlassPixel(
  List<int> actual,
  Color expected, {
  required String reason,
}) {
  final argb = expected.toARGB32();
  final channels = [
    (argb >> 16) & 0xff,
    (argb >> 8) & 0xff,
    argb & 0xff,
    (argb >> 24) & 0xff,
  ];
  for (var channel = 0; channel < channels.length; channel++) {
    expect(
      actual[channel],
      closeTo(channels[channel], 2),
      reason: '$reason, absolute RGBA channel $channel',
    );
  }
}

Future<Map<String, List<int>>> _captureGlassSamples(
  WidgetTester tester, {
  required ThemeData theme,
  required Color background,
  required BorderRadius radius,
  required List<BoxShadow>? shadows,
  required Map<String, Offset> points,
}) async {
  final key = UniqueKey();
  final link = LayerLink();
  final entries = [
    OverlayEntry(
      builder: (_) => Stack(
        children: [
          Positioned.fill(child: ColoredBox(color: background)),
          Positioned(
            left: _glassPanelBounds.left,
            top: _glassPanelBounds.top - 24,
            width: _glassPanelBounds.width,
            height: 24,
            child: CompositedTransformTarget(
              link: link,
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    ),
    OverlayEntry(
      builder: (_) => Stack(
        clipBehavior: Clip.none,
        children: [
          CompositedTransformFollower(
            link: link,
            showWhenUnlinked: false,
            targetAnchor: Alignment.bottomLeft,
            followerAnchor: Alignment.topLeft,
            child: Material(
              type: MaterialType.transparency,
              child: SizedBox.fromSize(
                size: _glassPanelBounds.size,
                child: CGlassSurface(
                  borderRadius: radius,
                  boxShadow: shadows,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  ];
  try {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 320,
              height: 256,
              // Capture the shared ancestor of the page background and the real overlay to preserve the backdrop input.
              child: RepaintBoundary(
                key: key,
                child: Overlay(initialEntries: entries),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CGlassSurface)), _glassPanelBounds.size);
    expect(
      tester.getTopLeft(find.byType(CGlassSurface)),
      tester.getTopLeft(find.byKey(key)) + _glassPanelBounds.topLeft,
    );
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(key),
    );
    return (await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      try {
        final bytes = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        return {
          for (final point in points.entries)
            point.key: [
              for (var channel = 0; channel < 4; channel++)
                bytes.getUint8(
                  (point.value.dy.floor() * image.width +
                              point.value.dx.floor()) *
                          4 +
                      channel,
                ),
            ],
        };
      } finally {
        image.dispose();
      }
    }))!;
  } finally {
    for (final entry in entries) {
      entry.remove();
    }
    await tester.pumpWidget(const SizedBox.shrink());
    for (final entry in entries) {
      entry.dispose();
    }
  }
}

void main() {
  group('CTheme', () {
    test('light and dark themes register all ThemeExtensions', () {
      final light = CTheme.light();
      final dark = CTheme.dark();

      expect(light.extension<AppColors>(), isNotNull);
      expect(light.extension<CRadii>(), isNotNull);
      expect(light.extension<CSpacings>(), isNotNull);
      expect(light.extension<CShadows>(), isNotNull);
      expect(light.extension<CMotion>(), isNotNull);
      expect(light.extension<CMaterialConfig>(), isNotNull);

      expect(dark.extension<AppColors>(), isNotNull);
      expect(dark.colorScheme.brightness, Brightness.dark);
    });

    test('ColorScheme maps key roles from AppColors', () {
      final light = CTheme.light();
      expect(light.colorScheme.primary, AppColors.light.brandFill);
      expect(light.colorScheme.primaryContainer, AppColors.light.brandSoft);
      expect(
        light.colorScheme.onPrimaryContainer,
        AppColors.light.brandSoftInk,
      );
      expect(light.colorScheme.surface, AppColors.light.surface);
      expect(light.colorScheme.onSurface, AppColors.light.ink);
    });

    test('AppColors lerp interpolates precomputed endpoints', () {
      final mid = AppColors.light.lerp(AppColors.dark, 0.5);
      expect(mid.bg, Color.lerp(AppColors.light.bg, AppColors.dark.bg, 0.5));
      expect(
        mid.brandSoftInk,
        Color.lerp(
          AppColors.light.brandSoftInk,
          AppColors.dark.brandSoftInk,
          0.5,
        ),
      );
    });

    test('material degradation rules match specification', () {
      const colors = AppColors.light;
      expect(colors.resolveGlassBg(true), colors.glassBg);
      expect(colors.resolveGlassBg(false), colors.surface);
      expect(colors.resolveCardGlassBg(false), colors.surface);
      expect(colors.resolveScrim(false), colors.scrimDegraded);
      expect(colors.resolvePanelBg(false), colors.surface2);
      final dialogGradient = colors.resolveDialogGradient();
      expect((dialogGradient as LinearGradient).colors, [
        colors.overlayPanelTintFrom,
        colors.overlayPanelTintTo,
      ]);

      final solidBrand = colors.resolveBrandGradient(useGradient: false);
      expect((solidBrand as LinearGradient).colors, [
        colors.brandFill,
        colors.brandFill,
      ]);
    });

    test('CThemeConfig round-trips versioned JSON', () {
      final custom = CThemeConfig.standard.copyWith(
        name: 'custom-blue',
        lightColors: AppColors.light.copyWith(brand: const Color(0xFF123456)),
        material: const CMaterialConfig(useBlur: false, useGradient: true),
      );

      final encoded = custom.toJsonString();
      final decoded = CThemeConfig.fromJsonString(encoded);

      expect(decoded.version, CThemeConfig.currentVersion);
      expect(decoded.name, 'custom-blue');
      expect(decoded.lightColors.brand, const Color(0xFF123456));
      expect(decoded.material.useBlur, isFalse);
      expect(decoded.material.useGradient, isTrue);
    });
  });

  group('ClipShare UI widgets', () {
    Widget wrap(Widget child, {CMaterialConfig? material}) {
      return MaterialApp(
        theme: CTheme.light(material: material),
        home: Scaffold(body: Center(child: child)),
      );
    }

    /// 读取开关圆钮的左偏移，用于断言视觉状态是否回退。
    /// Read the switch knob's left offset to assert whether the visual state reverted.
    double switchKnobLeft(WidgetTester tester) {
      final positioned = tester.widget<AnimatedPositioned>(
        find.descendant(
          of: find.byType(CSwitch),
          matching: find.byType(AnimatedPositioned),
        ),
      );
      return positioned.left!;
    }

    for (final brightness in Brightness.values) {
      for (final blur in [true, false]) {
        testWidgets(
          'CGlassSurface ${brightness.name} blur=$blur keeps shadows outside',
          (tester) async {
            final previousDisableShadows = debugDisableShadows;
            debugDisableShadows = false;
            addTearDown(() => debugDisableShadows = previousDisableShadows);
            final material = CMaterialConfig(useBlur: blur);
            final theme = brightness == Brightness.light
                ? CTheme.light(material: material)
                : CTheme.dark(material: material);
            final colors = theme.extension<AppColors>()!;
            final pop = theme.extension<CShadows>()!.pop;
            final shadowColor = pop.first.color.withValues(alpha: 0.6);
            final scenarios = [
              (name: 'pop', radius: BorderRadius.circular(8), shadows: pop),
              (
                name: 'negative offset, spread, asymmetric corners',
                radius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.elliptical(12, 20),
                  bottomRight: Radius.circular(18),
                  bottomLeft: Radius.elliptical(20, 12),
                ),
                shadows: [
                  BoxShadow(
                    color: shadowColor,
                    offset: const Offset(-10, -8),
                    blurRadius: 16,
                    spreadRadius: 4,
                  ),
                ],
              ),
              (
                name: 'horizontal offset, negative spread',
                radius: BorderRadius.circular(16),
                shadows: [
                  BoxShadow(
                    color: shadowColor,
                    offset: const Offset(12, 0),
                    blurRadius: 18,
                    spreadRadius: -2,
                  ),
                ],
              ),
            ];
            final expectedPanel = blur
                ? Color.alphaBlend(colors.glassBg, colors.surface)
                : colors.surface;

            try {
              for (final scenario in scenarios) {
                final points = _glassProbePoints(scenario.radius);
                Future<Map<String, List<int>>> capture(
                  List<BoxShadow>? shadows,
                ) => _captureGlassSamples(
                  tester,
                  theme: theme,
                  background: colors.surface,
                  radius: scenario.radius,
                  shadows: shadows,
                  points: points,
                );

                final withoutShadow = await capture(null);
                final withShadow = await capture(scenario.shadows);
                for (final name in points.keys) {
                  final reason = '${scenario.name}, $name';
                  final baseline = withoutShadow[name]!;
                  final actual = withShadow[name]!;
                  if (name.startsWith('inside')) {
                    // Check absolute colors so both shadowed and unshadowed cases cannot pass with the same gray contamination.
                    _expectGlassPixel(baseline, expectedPanel, reason: reason);
                    _expectGlassPixel(actual, expectedPanel, reason: reason);
                    for (var channel = 0; channel < actual.length; channel++) {
                      expect(
                        actual[channel],
                        closeTo(baseline[channel], 1),
                        reason: '$reason, shadow changed channel $channel',
                      );
                    }
                  } else {
                    _expectGlassPixel(baseline, colors.surface, reason: reason);
                    expect(
                      actual[3],
                      255,
                      reason: '$reason, background erased',
                    );
                    if (name.startsWith('outside')) {
                      expect(
                        actual.take(3).reduce((a, b) => a + b),
                        lessThan(baseline.take(3).reduce((a, b) => a + b)),
                        reason: '$reason, external shadow missing',
                      );
                    } else {
                      _expectGlassPixel(actual, colors.surface, reason: reason);
                    }
                  }
                }
              }
            } finally {
              debugDisableShadows = previousDisableShadows;
            }
          },
          timeout: const Timeout(Duration(seconds: 30)),
        );
      }
    }

    testWidgets('CButton, CIconButton, and CChip trigger callbacks', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        wrap(
          Wrap(
            children: [
              CButton(label: 'Action', onPressed: () => taps++),
              CIconButton(
                icon: const Icon(Icons.copy),
                onPressed: () => taps++,
              ),
              CChip(label: 'Tag', selected: true, onTap: () => taps++),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Action'));
      await tester.tap(find.byIcon(Icons.copy));
      await tester.tap(find.text('Tag'));
      expect(taps, 3);
    });

    testWidgets('CButton keeps the theme font family', (tester) async {
      const family = 'ClipShareTestFont';
      await tester.pumpWidget(
        MaterialApp(
          theme: CTheme.light(
            config: CThemeConfig.standard.copyWith(fontFamily: family),
          ),
          home: Scaffold(
            body: Center(
              child: CButton(label: '确定', onPressed: () {}),
            ),
          ),
        ),
      );

      final rich = tester.widget<RichText>(
        find.descendant(of: find.text('确定'), matching: find.byType(RichText)),
      );
      expect(rich.text.style?.fontFamily, family);
    });

    testWidgets('CButton at the app root keeps the theme font family', (
      tester,
    ) async {
      const family = 'ClipShareTestFont';
      await tester.pumpWidget(
        MaterialApp(
          theme: CTheme.light(
            config: CThemeConfig.standard.copyWith(fontFamily: family),
          ),
          builder: (context, child) => Stack(
            children: [
              child!,
              Center(child: CButton(label: 'RootBtn', onPressed: () {})),
            ],
          ),
          home: const SizedBox.shrink(),
        ),
      );

      final rich = tester.widget<RichText>(
        find.descendant(of: find.text('RootBtn'), matching: find.byType(RichText)),
      );
      expect(rich.text.style?.fontFamily, family);
    });

    testWidgets('text widgets keep the ambient font family', (tester) async {
      const family = 'ClipShareTestFont';
      await tester.pumpWidget(
        MaterialApp(
          theme: CTheme.light(
            config: CThemeConfig.standard.copyWith(fontFamily: family),
          ),
          home: Scaffold(
            body: Column(
              children: [
                CButton(label: 'Btn', onPressed: () {}),
                CChip(label: 'Chip'),
                CCheckbox<String>(
                  value: 'a',
                  checked: true,
                  label: 'Check',
                ),
                CRadio<String>(value: 'r', label: 'Radio'),
                CSeg.fromStrings(
                  selectedIndex: 0,
                  options: const ['SegA', 'SegB'],
                  onChanged: (_) {},
                ),
                CProgressStatus(percent: 32, value: const Text('32%')),
              ],
            ),
          ),
        ),
      );

      String? familyOf(String label) {
        final rich = tester.widget<RichText>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        );
        return rich.text.style?.fontFamily;
      }

      for (final label in ['Btn', 'Chip', 'Check', 'Radio', 'SegA', '32%']) {
        expect(familyOf(label), family, reason: label);
      }
    });

    testWidgets('CPopover content keeps the ambient font family', (tester) async {
      const family = 'ClipShareTestFont';
      await tester.pumpWidget(
        MaterialApp(
          theme: CTheme.light(
            config: CThemeConfig.standard.copyWith(fontFamily: family),
          ),
          home: Scaffold(
            body: CPopover(
              triggerBuilder: (context, open, toggle) =>
                  CButton(label: 'Open', onPressed: toggle),
              contentBuilder: (context, close) => const Text('PopContent'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final rich = tester.widget<RichText>(
        find.descendant(
          of: find.text('PopContent'),
          matching: find.byType(RichText),
        ),
      );
      expect(rich.text.style?.fontFamily, family);
    });

    testWidgets('CPopover content updates when parent rebuilds while open', (
      tester,
    ) async {
      var count = 0;
      late StateSetter setHostState;
      await tester.pumpWidget(
        MaterialApp(
          theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setHostState = setState;
                return CPopover(
                  triggerBuilder: (context, open, toggle) =>
                      CButton(label: 'Open', onPressed: toggle),
                  contentBuilder: (context, close) => Text('Count $count'),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Count 0'), findsOneWidget);

      setHostState(() => count = 1);
      await tester.pumpAndSettle();

      expect(find.text('Count 1'), findsOneWidget);
      expect(find.text('Count 0'), findsNothing);
    });

    testWidgets('CDialogPanel text keeps the ambient font family', (
      tester,
    ) async {
      const family = 'ClipShareTestFont';
      await tester.pumpWidget(
        MaterialApp(
          theme: CTheme.light(
            config: CThemeConfig.standard.copyWith(fontFamily: family),
          ),
          home: Scaffold(
            body: CDialogPanel(
              title: 'PanelTitle',
              message: 'PanelMsg',
              body: const Text('PanelBody'),
            ),
          ),
        ),
      );

      for (final label in ['PanelTitle', 'PanelMsg', 'PanelBody']) {
        final rich = tester.widget<RichText>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        );
        expect(rich.text.style?.fontFamily, family, reason: label);
      }
    });

    testWidgets('CSwitch, CCheckbox, CRadio, CSeg, CSlider update state', (
      tester,
    ) async {
      var switched = false;
      var checked = <String>['a'];
      var radio = 'r1';
      var seg = 0;
      var slider = 20.0;

      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CSwitch(
                    value: switched,
                    onChanged: (v) {
                      setState(() => switched = v);
                      return true;
                    },
                  ),
                  CCheckboxGroup<String>(
                    values: checked,
                    onChanged: (v) => setState(() => checked = v),
                    children: const [
                      CCheckbox<String>(value: 'a', label: 'A'),
                      CCheckbox<String>(value: 'b', label: 'B'),
                    ],
                  ),
                  CRadioGroup<String>(
                    value: radio,
                    onChanged: (v) => setState(() => radio = v),
                    children: const [
                      CRadio<String>(value: 'r1', label: 'R1'),
                      CRadio<String>(value: 'r2', label: 'R2'),
                    ],
                  ),
                  CSeg.fromStrings(
                    selectedIndex: seg,
                    options: const ['One', 'Two'],
                    onChanged: (v) => setState(() => seg = v),
                  ),
                  CSlider(
                    value: slider,
                    onChanged: (v) => setState(() => slider = v),
                  ),
                ],
              );
            },
          ),
        ),
      );

      await tester.tap(find.byType(CSwitch));
      await tester.tap(find.text('B'));
      await tester.tap(find.text('R2'));
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();

      expect(switched, isTrue);
      expect(checked, ['a', 'b']);
      expect(radio, 'r2');
      expect(seg, 1);
    });

    testWidgets('CSeg renders widget options and reports taps', (tester) async {
      var seg = 0;

      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return CSeg(
                selectedIndex: seg,
                options: const [
                  Text('One'),
                  Row(
                    children: [
                      Text('Two'),
                      SizedBox(width: 2),
                      Icon(Icons.circle, size: 6),
                    ],
                  ),
                ],
                onChanged: (v) => setState(() => seg = v),
              );
            },
          ),
        ),
      );

      expect(find.byIcon(Icons.circle), findsOneWidget);

      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();

      expect(seg, 1);
    });

    testWidgets('CSeg stretch fills the row and splits segments evenly', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 300,
            child: CSeg.fromStrings(
              stretch: true,
              selectedIndex: 0,
              options: const ['One', 'Two'],
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(CSeg)).width, 300);

      final oneWidth = tester.getSize(
        find.ancestor(of: find.text('One'), matching: find.byType(InkWell)),
      ).width;
      final twoWidth = tester.getSize(
        find.ancestor(of: find.text('Two'), matching: find.byType(InkWell)),
      ).width;

      expect(oneWidth, closeTo(twoWidth, 0.1));
      expect(oneWidth, closeTo(147, 0.1));
    });

    testWidgets('CSeg indicator matches the segment size', (tester) async {
      await tester.pumpWidget(
        wrap(
          CSeg.fromStrings(
            selectedIndex: 0,
            options: const ['One', 'Two'],
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final thumbSize = tester.getSize(
        find.descendant(
          of: find.byType(CSeg),
          matching: find.byType(AnimatedPositioned),
        ),
      );
      final itemSize = tester.getSize(
        find.ancestor(of: find.text('One'), matching: find.byType(InkWell)),
      );

      expect(thumbSize, itemSize);
    });

    testWidgets(
      'CSeg stretches mixed-height options and keeps the indicator matched',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        await tester.pumpWidget(
          wrap(
            SizedBox(
              width: 300,
              child: CSeg(
                stretch: true,
                selectedIndex: 0,
                options: [
                  const Text('Rules'),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Modules'),
                      const SizedBox(width: 3),
                      CIconButton(
                        size: .xs,
                        icon: const Icon(Icons.info_outline),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ],
                onChanged: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final thumbRect = tester.getRect(
          find.descendant(
            of: find.byType(CSeg),
            matching: find.byType(AnimatedPositioned),
          ),
        );
        final rulesRect = tester.getRect(
          find.ancestor(of: find.text('Rules'), matching: find.byType(InkWell)),
        );
        final modulesRect = tester.getRect(
          find.ancestor(
            of: find.text('Modules'),
            matching: find.byType(InkWell),
          ),
        );

        expect(thumbRect, rulesRect);
        expect(rulesRect.height, modulesRect.height);
      },
    );

    testWidgets(
      'CIconButton xs uses compact desktop sizing',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        await tester.pumpWidget(
          wrap(
            CIconButton(
              size: .xs,
              icon: const Icon(Icons.info_outline),
              onPressed: () {},
            ),
          ),
        );

        expect(tester.getSize(find.byType(CIconButton)), const Size(24, 24));
        expect(tester.getSize(find.byIcon(Icons.info_outline)), const Size(14, 14));
      },
    );

    testWidgets(
      'CIconButton xs uses compact touch sizing',
      variant: TargetPlatformVariant.only(TargetPlatform.android),
      (tester) async {
        await tester.pumpWidget(
          wrap(
            CIconButton(
              size: .xs,
              icon: const Icon(Icons.info_outline),
              onPressed: () {},
            ),
          ),
        );

        expect(tester.getSize(find.byType(CIconButton)), const Size(32, 32));
        expect(tester.getSize(find.byIcon(Icons.info_outline)), const Size(16, 16));
      },
    );

    testWidgets('CSwitch reverts when a synchronous change is rejected', (
      tester,
    ) async {
      var switched = false;
      var calls = 0;

      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return CSwitch(
                value: switched,
                onChanged: (v) {
                  calls++;
                  return false;
                },
              );
            },
          ),
        ),
      );

      final initialLeft = switchKnobLeft(tester);
      await tester.tap(find.byType(CSwitch));
      await tester.pumpAndSettle();

      expect(calls, 1);
      expect(switched, isFalse);
      expect(switchKnobLeft(tester), initialLeft);
    });

    testWidgets('CSwitch reverts after an async change fails', (tester) async {
      var switched = false;
      var calls = 0;

      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return CSwitch(
                value: switched,
                onChanged: (v) async {
                  calls++;
                  await Future<void>.delayed(
                    const Duration(milliseconds: 30),
                  );
                  return false;
                },
              );
            },
          ),
        ),
      );

      final initialLeft = switchKnobLeft(tester);
      await tester.tap(find.byType(CSwitch));
      await tester.pump();

      // 异步等待期间乐观移动到目标位置并显示加载态
      // While awaiting, the knob moves to the target optimistically with a loading spinner
      expect(switchKnobLeft(tester), isNot(initialLeft));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(calls, 1);
      expect(switched, isFalse);
      expect(switchKnobLeft(tester), initialLeft);
    });

    testWidgets('CSwitch applies an async change on success', (tester) async {
      var switched = false;

      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return CSwitch(
                value: switched,
                onChanged: (v) async {
                  await Future<void>.delayed(
                    const Duration(milliseconds: 30),
                  );
                  setState(() => switched = v);
                  return true;
                },
              );
            },
          ),
        ),
      );

      final initialLeft = switchKnobLeft(tester);
      await tester.tap(find.byType(CSwitch));
      await tester.pumpAndSettle();

      expect(switched, isTrue);
      expect(switchKnobLeft(tester), isNot(initialLeft));
    });

    testWidgets('CXferBar, CStatusTag, and CDialog render', (
      tester,
    ) async {
      var dialogOpen = true;
      await tester.pumpWidget(
        wrap(
          StatefulBuilder(
            builder: (context, setState) {
              return Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CXferBar(value: 42, left: '12 MB', right: '2 MB/s'),
                      const CStatusTag(
                        count: 3,
                        icon: Icon(Icons.devices),
                      ),
                      const CStatusTag(
                        count: 0,
                        icon: Icon(Icons.devices),
                      ),
                    ],
                  ),
                  CDialog(
                    open: dialogOpen,
                    title: 'Confirm',
                    message: 'Proceed?',
                    actions: [
                      CButton(
                        label: 'Close',
                        onPressed: () => setState(() => dialogOpen = false),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      );

      expect(find.text('42%'), findsNWidgets(2));
      expect(find.text('3'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(dialogOpen, isFalse);
    });

    testWidgets('CDialogPanel lays out title, body, and actions', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrap(
          CDialogPanel(
            title: 'Panel',
            message: 'Hint',
            body: const Text('Body'),
            actions: [CButton(label: 'OK', onPressed: () {})],
          ),
        ),
      );

      expect(find.text('Panel'), findsOneWidget);
      expect(find.text('Hint'), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);
      final glass = tester.widget<CGlassSurface>(
        find.byType(CGlassSurface).first,
      );
      expect(glass.useBlur, isFalse);
      final gradient = glass.gradient! as LinearGradient;
      expect(gradient.colors.first, isNot(gradient.colors.last));
      for (final color in gradient.colors) {
        expect(color.toARGB32() >> 24, 0xFF);
      }
      expect(
        tester.getSize(find.byType(CGlassSurface).first).width,
        CDialogPanel.defaultMaxWidth,
      );
    });

    testWidgets('CDialogPanel omits the action row when empty', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const CDialogPanel(title: 'Empty')));

      expect(find.text('Empty'), findsOneWidget);
      expect(find.byType(CButton), findsNothing);
    });

    testWidgets('CSelectableText uses the shared context menu builder', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const CSelectableText('Selectable sample')));

      final selectable = tester.widget<SelectableText>(
        find.byType(CSelectableText),
      );
      expect(selectable.contextMenuBuilder, buildCTextContextMenu);
      expect(find.text('Selectable sample'), findsOneWidget);
    });

    testWidgets(
      'CSelectableText opens the glass menu on desktop right click',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        await tester.pumpWidget(
          wrap(const CSelectableText('Selectable sample')),
        );
        await tester.tap(
          find.text('Selectable sample'),
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();

        expect(find.byType(CContextMenuPanel), findsOneWidget);
      },
    );

    testWidgets('CTextField uses the shared context menu builder', (
      tester,
    ) async {
      await tester.pumpWidget(wrap(const CTextField()));

      final field = tester.widget<TextField>(find.byType(CTextField));
      expect(field.contextMenuBuilder, buildCTextContextMenu);
    });

    testWidgets(
      'CTextField builds editable context menu entries',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(wrap(CTextField(controller: controller)));

        final textFinder = find.byType(EditableText);
        final state = tester.state<EditableTextState>(textFinder);
        controller.selection = const TextSelection(
          baseOffset: 0,
          extentOffset: 5,
        );
        await tester.pump();

        buildCTextContextMenu(tester.element(textFinder), state);
        // 直接调用构建器不会像工具栏那样触发新帧，这里手动补一帧。
        WidgetsBinding.instance.scheduleFrame();
        await tester.pumpAndSettle();

        expect(find.byType(CContextMenuPanel), findsOneWidget);
        expect(find.text('Cut'), findsOneWidget);
        expect(find.text('Copy'), findsOneWidget);
        expect(find.text('Paste'), findsOneWidget);
        expect(find.text('Select all'), findsOneWidget);
      },
    );

    testWidgets(
      'CTextField menu opens at the pointer on the first frame',
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
      (tester) async {
        final controller = TextEditingController(text: 'hello world');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            theme: CTheme.light(
              material: const CMaterialConfig(useBlur: false),
            ),
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  // 指针距底部 160px：按估算高度放不下、按实测高度放得下，
                  // 修复前会先翻到指针上方再跳回来。
                  padding: const EdgeInsets.only(bottom: 160),
                  child: CTextField(controller: controller),
                ),
              ),
            ),
          ),
        );

        final field = find.byType(CTextField);
        final pointer = tester.getCenter(field);
        await tester.tap(
          field,
          buttons: kSecondaryButton,
          kind: PointerDeviceKind.mouse,
        );
        // 右键在帧末才请求菜单：第一帧构建系统工具栏占位，下一帧菜单入 Overlay。
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        final firstFrame = tester.getRect(find.byType(CContextMenuPanel));

        await tester.pumpAndSettle();
        final settled = tester.getRect(find.byType(CContextMenuPanel));

        // 菜单按实测高度贴在指针下方展开；首帧即终态位置，进场动画的
        // 位移/缩放允许少量偏差。
        expect(settled.topLeft, pointer);
        expect((firstFrame.top - settled.top).abs(), lessThan(12));
        expect((firstFrame.bottom - settled.bottom).abs(), lessThan(12));
      },
    );

    testWidgets('CXferBar fill window tracks value', (tester) async {
      const barWidth = 400.0;
      Widget host(double value) =>
          wrap(SizedBox(width: barWidth, child: CXferBar(value: value)));

      await tester.pumpWidget(host(50));
      // 首帧即落位，两层各有一份居中百分比文本
      expect(tester.getSize(find.byType(AnimatedPositioned)).width, closeTo(200, 0.01));
      expect(find.text('50%'), findsNWidgets(2));

      await tester.pumpWidget(host(75));
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(AnimatedPositioned)).width, closeTo(300, 0.01));
      expect(find.text('75%'), findsNWidgets(2));
    });

    testWidgets(
      'CYearGrid, CMonthPanel, CMonthRangePicker, CSelectionMenu, CTooltip render',
      (tester) async {
        var pickedYear = 2026;
        CMonthValue? pickedMonth;
        var range = const CMonthRange(
          start: CMonthValue(2026, 3),
          end: CMonthValue(2026, 5),
        );

        await tester.pumpWidget(
          wrap(
            StatefulBuilder(
              builder: (context, setState) {
                return SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CTooltip(
                        message: 'Hint',
                        child: const Text('Hover target'),
                      ),
                      CYearGrid(
                        year: pickedYear,
                        onPickYear: (y) => setState(() => pickedYear = y),
                      ),
                      CMonthPanel(
                        year: pickedYear,
                        start: range.start,
                        end: range.end,
                        onYearChanged: (y) => setState(() => pickedYear = y),
                        onSelectMonth: (m) => setState(() => pickedMonth = m),
                      ),
                      CMonthRangePicker(
                        value: range,
                        onChanged: (r) => setState(() => range = r),
                      ),
                      CSelectionMenu(
                        actions: [
                          CSelectionAction(label: 'Copy', onPressed: () {}),
                        ],
                        child: const Text('Selectable sample'),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('2027'));
        await tester.pump();
        expect(pickedYear, 2027);

        await tester.tap(find.text('Apr'));
        await tester.pump();
        expect(pickedMonth, const CMonthValue(2027, 4));
        expect(find.text('2026-03'), findsOneWidget);
        expect(find.text('2026-05'), findsOneWidget);
        expect(find.text('Selectable sample'), findsOneWidget);
      },
    );
  });
}
