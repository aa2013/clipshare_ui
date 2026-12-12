import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, Brightness brightness) {
  const material = CMaterialConfig(useBlur: false);
  return MaterialApp(
    theme: brightness == Brightness.light
        ? CTheme.light(material: material)
        : CTheme.dark(material: material),
    home: Scaffold(body: child),
  );
}

Widget _select({
  List<CSelectOption<int>>? options,
  ValueChanged<int>? onChanged,
}) {
  return CSelect<int>(
    value: 1,
    options:
        options ??
        const [
          CSelectOption(value: 1, label: 'All'),
          CSelectOption(value: 2, label: 'Text'),
        ],
    onChanged: onChanged ?? (_) {},
  );
}

Widget _popover({Widget? content, bool alignEnd = false}) {
  return CPopover(
    alignEnd: alignEnd,
    triggerBuilder: (_, open, toggle) =>
        TextButton(onPressed: toggle, child: const Text('Open popover')),
    contentBuilder: (_, close) =>
        content ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextButton(onPressed: close, child: const Text('Close panel')),
          ],
        ),
  );
}

void main() {
  final panel = find.byType(CGlassSurface);

  /// 断言浮层内的某个选项标签未被省略号截断。
  /// Asserts an option label inside the open menu is not ellipsized.
  void expectNotTruncated(WidgetTester tester, String label) {
    final text = find.descendant(of: panel, matching: find.text(label));
    expect(text, findsOneWidget, reason: label);
    final paragraph = tester.renderObject<RenderParagraph>(text);
    expect(paragraph.didExceedMaxLines, isFalse, reason: '$label truncated');
  }

  for (final brightness in Brightness.values) {
    group('${brightness.name} menu widths', () {
      testWidgets('short select uses 120 and still selects', (tester) async {
        int? selected;
        await tester.pumpWidget(
          _wrap(
            Center(
              child: SizedBox(
                width: 96,
                child: _select(onChanged: (value) => selected = value),
              ),
            ),
            brightness,
          ),
        );
        await tester.tap(find.byType(CSelect<int>));
        await tester.pumpAndSettle();
        expect(tester.getSize(panel).width, 120);
        await tester.tap(find.text('Text'));
        await tester.pumpAndSettle();
        expect(selected, 2);
        expect(panel, findsNothing);
      });

      testWidgets('select follows triggers wider than 280', (tester) async {
        await tester.pumpWidget(
          _wrap(
            Center(child: SizedBox(width: 360, child: _select())),
            brightness,
          ),
        );
        await tester.tap(find.byType(CSelect<int>));
        await tester.pumpAndSettle();
        expect(tester.getSize(panel).width, 360);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(panel, findsNothing);
      });

      testWidgets('select grows with labels and respects the right edge', (
        tester,
      ) async {
        const options = [
          CSelectOption(value: 1, label: 'All'),
          CSelectOption(
            value: 2,
            label: 'A much longer option for a desktop menu',
          ),
        ];
        for (final left in [20.0, 660.0]) {
          await tester.pumpWidget(
            _wrap(
              Stack(
                children: [
                  Positioned(
                    left: left,
                    top: 40,
                    width: 100,
                    child: _select(options: options),
                  ),
                ],
              ),
              brightness,
            ),
          );
          await tester.tap(find.byType(CSelect<int>));
          await tester.pumpAndSettle();
          final rect = tester.getRect(panel);
          if (left == 20) expect(rect.width, greaterThan(280));
          expect(rect.right, lessThanOrEqualTo(792));
          expect(tester.takeException(), isNull);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      });

      testWidgets('select shifts left instead of clipping on a narrow screen', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(393, 800);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        const options = [
          CSelectOption(
            value: 1,
            label: '跟随系统',
            icon: Icon(Icons.brightness_auto_outlined),
          ),
          CSelectOption(
            value: 2,
            label: '亮色',
            icon: Icon(Icons.light_mode_outlined),
          ),
          CSelectOption(
            value: 3,
            label: '暗色',
            icon: Icon(Icons.dark_mode_outlined),
          ),
        ];
        await tester.pumpWidget(
          _wrap(
            Stack(
              children: [
                Positioned(
                  left: 281,
                  top: 40,
                  width: 96,
                  child: _select(options: options),
                ),
              ],
            ),
            brightness,
          ),
        );
        await tester.tap(find.byType(CSelect<int>));
        await tester.pumpAndSettle();
        final rect = tester.getRect(panel);
        expect(rect.width, greaterThanOrEqualTo(120));
        expect(rect.left, greaterThanOrEqualTo(8));
        expect(rect.right, lessThanOrEqualTo(385));
        // 贴右触发器时菜单整体左移，而不是被压窄。
        expect(rect.left, lessThan(281));
        for (final option in options) {
          expectNotTruncated(tester, option.label);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(panel, findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('icon options reserve the icon slot in the menu width', (
        tester,
      ) async {
        const label = 'A much longer option for a desktop menu';
        const options = [
          CSelectOption(
            value: 1,
            label: label,
            icon: Icon(Icons.brightness_auto_outlined),
          ),
        ];
        await tester.pumpWidget(
          _wrap(
            Stack(
              children: [
                Positioned(
                  left: 20,
                  top: 40,
                  width: 96,
                  child: _select(options: options),
                ),
              ],
            ),
            brightness,
          ),
        );
        await tester.tap(find.byType(CSelect<int>));
        await tester.pumpAndSettle();
        final rect = tester.getRect(panel);
        final painter = TextPainter(
          text: const TextSpan(
            text: label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        )..layout();
        final labelWidth = painter.width;
        painter.dispose();
        // 图标槽 20 + 图标间距 8 + 行左右内边距 24 + 面板内边距 12
        expect(rect.width, greaterThanOrEqualTo(labelWidth + 64));
        expect(rect.right, lessThanOrEqualTo(792));
        expectNotTruncated(tester, label);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('empty select sizes to its message', (tester) async {
        await tester.pumpWidget(
          _wrap(
            Center(
              child: SizedBox(width: 96, child: _select(options: [])),
            ),
            brightness,
          ),
        );
        await tester.tap(find.byType(CSelect<int>));
        await tester.pumpAndSettle();
        expect(tester.getSize(panel).width, greaterThanOrEqualTo(120));
        expect(tester.getSize(panel).width, lessThan(280));
        expect(find.text('No options'), findsOneWidget);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(panel, findsNothing);
      });

      testWidgets('context menu sizes to content and repositions at edges', (
        tester,
      ) async {
        var invoked = false;
        for (final label in [
          'Copy',
          'A much longer context menu action label',
        ]) {
          await tester.pumpWidget(
            _wrap(
              Builder(
                builder: (context) => TextButton(
                  onPressed: () => CContextMenuPanel.show(
                    context,
                    globalPosition: const Offset(796, 596),
                    entries: [
                      CMenuEntry.item(
                        label: label,
                        icon: const Icon(Icons.copy),
                        onTap: () => invoked = true,
                      ),
                    ],
                  ),
                  child: const Text('Open context menu'),
                ),
              ),
              brightness,
            ),
          );
          await tester.tap(find.text('Open context menu'));
          await tester.pumpAndSettle();
          final rect = tester.getRect(panel);
          if (label == 'Copy') {
            expect(rect.width, CContextMenuPanel.defaultMinWidth);
          } else {
            expect(rect.width, greaterThan(260));
          }
          expect(rect.right, lessThanOrEqualTo(796));
          expect(rect.bottom, lessThanOrEqualTo(596));
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(invoked, isTrue);
          expect(panel, findsNothing);
          expect(tester.takeException(), isNull);
        }
      });

      testWidgets('popover first visible frame uses the measured width', (
        tester,
      ) async {
        for (final alignEnd in [false, true]) {
          for (final maxWidth in [double.infinity, 220.0]) {
            for (final left in [0.0, 300.0, 660.0]) {
              await tester.pumpWidget(
                _wrap(
                  Stack(
                    children: [
                      Positioned(
                        left: left,
                        top: 40,
                        width: 120,
                        child: CPopover(
                          alignEnd: alignEnd,
                          maxWidth: maxWidth,
                          triggerBuilder: (_, open, toggle) => TextButton(
                            onPressed: toggle,
                            child: const Text('Open popover'),
                          ),
                          contentBuilder: (_, close) => SizedBox(
                            width: 220,
                            height: 40,
                            child: TextButton(
                              onPressed: close,
                              child: const Text('Panel action'),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  brightness,
                ),
              );
              await tester.tap(find.text('Open popover'));
              await tester.pump();
              final opacity = find.ancestor(
                of: panel,
                matching: find.byType(Opacity),
              );
              expect(tester.widget<Opacity>(opacity).opacity, 0);
              expect(find.text('Panel action').hitTestable(), findsNothing);

              await tester.pump();
              expect(tester.widget<Opacity>(opacity).opacity, 1);
              final rect = tester.getRect(panel);
              final preferredLeft = alignEnd ? left + 120 - rect.width : left;
              expect(rect.left, preferredLeft.clamp(8.0, 792 - rect.width));
              expect(rect.width, maxWidth.isInfinite ? 232 : 220);
              expect(find.text('Panel action').hitTestable(), findsOneWidget);
              // 入场动画自带 4px 位移，位置在动画结束时上移；布局尺寸与水平位置不变。
              // The enter animation translates the panel by 4px; size and horizontal
              // position stay fixed while the vertical offset settles.
              await tester.pumpAndSettle();
              final settled = tester.getRect(panel);
              expect(settled.left, rect.left);
              expect(settled.width, rect.width);
              expect(settled.height, rect.height);
              expect(settled.top, rect.top - 4);
              await tester.tap(find.text('Panel action'));
              await tester.pumpAndSettle();
              expect(panel, findsNothing);
              expect(tester.takeException(), isNull);
            }
          }
        }
      });

      testWidgets('color picker keeps 12px padding and 6px swatch gaps', (
        tester,
      ) async {
        String? selected;
        await tester.pumpWidget(
          _wrap(
            Center(
              child: CColorPicker(
                value: 'blue',
                options: [
                  CColorOption(
                    value: 'blue',
                    color: AppColors.light.brand,
                    label: 'Blue',
                  ),
                  CColorOption(
                    value: 'green',
                    color: AppColors.light.success,
                    label: 'Green',
                  ),
                ],
                onChanged: (value) => selected = value,
              ),
            ),
            brightness,
          ),
        );
        await tester.tap(find.byType(CColorPicker));
        await tester.pumpAndSettle();
        final blue = find.byWidgetPredicate(
          (widget) => widget is CTooltip && widget.message == 'Blue',
        );
        final green = find.byWidgetPredicate(
          (widget) => widget is CTooltip && widget.message == 'Green',
        );
        final rect = tester.getRect(panel);
        final blueRect = tester.getRect(blue);
        final greenRect = tester.getRect(green);
        expect(blueRect.top - rect.top, 12);
        expect(blueRect.left - rect.left, 12);
        expect(greenRect.left - blueRect.right, 6);
        await tester.tap(green);
        await tester.pumpAndSettle();
        expect(selected, 'green');
        expect(panel, findsNothing);
      });

      testWidgets('popover defaults to 200 and grows with content', (
        tester,
      ) async {
        for (final contentWidth in [0.0, 340.0]) {
          await tester.pumpWidget(
            _wrap(
              Center(
                child: _popover(
                  content: contentWidth == 0
                      ? null
                      : SizedBox(
                          width: contentWidth,
                          height: 40,
                          child: const Text('Wide content'),
                        ),
                ),
              ),
              brightness,
            ),
          );
          await tester.tap(find.text('Open popover'));
          await tester.pumpAndSettle();
          expect(tester.getSize(panel).width, contentWidth == 0 ? 200 : 352);
          if (contentWidth != 0) {
            expect(
              tester.getTopLeft(find.text('Wide content')) -
                  tester.getTopLeft(panel),
              const Offset(6, 6),
            );
          }
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(panel, findsNothing);
          expect(tester.takeException(), isNull);
        }
      });

      testWidgets('popover clamps both alignments inside a small viewport', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(384, 679);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        for (final alignEnd in [false, true]) {
          for (final left in [0.0, 264.0]) {
            await tester.pumpWidget(
              _wrap(
                Stack(
                  children: [
                    Positioned(
                      left: left,
                      top: 40,
                      width: 120,
                      child: _popover(
                        alignEnd: alignEnd,
                        content: const SizedBox(width: 500, height: 40),
                      ),
                    ),
                  ],
                ),
                brightness,
              ),
            );
            await tester.tap(find.text('Open popover'));
            await tester.pumpAndSettle();
            final rect = tester.getRect(panel);
            expect(rect.width, 368);
            expect(rect.left, greaterThanOrEqualTo(8));
            expect(rect.right, lessThanOrEqualTo(376));
            await tester.tapAt(const Offset(5, 5));
            await tester.pumpAndSettle();
            expect(panel, findsNothing);
            expect(tester.takeException(), isNull);
          }
        }
      });

      testWidgets('explicit picker widths still support calendar grids', (
        tester,
      ) async {
        // 日期选择器的宽度随控件规格变化：触控规格更宽，桌面规格较窄。
        // The date picker width follows control sizing: wider for touch,
        // narrower for desktop.
        const dateWidths = <(TargetPlatform, double)>[
          (TargetPlatform.windows, 296),
          (TargetPlatform.android, 340),
        ];
        for (final (platform, dateWidth) in dateWidths) {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          // 月份区间选择器的宽度不随控件规格变化。
          // The month range picker keeps one width across control sizings.
          final pickers = <(Widget, String, double)>[
            (
              CDatePicker(value: null, onChanged: (_) {}),
              'Select date',
              dateWidth,
            ),
            (
              CMonthRangePicker(
                value: const CMonthRange(),
                onChanged: (_) {},
              ),
              'Start month',
              288,
            ),
          ];
          for (final (picker, label, width) in pickers) {
            await tester.pumpWidget(_wrap(Center(child: picker), brightness));
            await tester.tap(find.text(label));
            await tester.pumpAndSettle();
            expect(
              tester.getSize(panel).width,
              width,
              reason: '${platform.name} $label',
            );
            expect(find.byType(GridView), findsWidgets);
            expect(tester.takeException(), isNull);
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();
            expect(panel, findsNothing);
          }
        }
      });
    });
  }
}
