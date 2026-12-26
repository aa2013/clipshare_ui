import 'dart:ui' as ui;

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 面板标识，用来定位包住它的透明度层。
/// Panel key used to locate the opacity layer wrapping it.
const _panelKey = ValueKey('panel');

/// 浮层自身的指针屏蔽层。
/// The pointer-ignoring layer owned by the overlay.
final _ignore = find.descendant(
  of: find.byType(COverlay),
  matching: find.byType(IgnorePointer),
).first;

/// 包住面板的透明度层。
/// The opacity layer wrapping the panel.
final _panelOpacity = find.ancestor(
  of: find.byKey(_panelKey),
  matching: find.byType(Opacity),
);

Widget _app({
  required bool open,
  bool? useBlur,
  bool scrim = true,
  double? progress,
  VoidCallback? onClose,
}) {
  return MaterialApp(
    home: Stack(
      fit: StackFit.expand,
      children: [
        const Placeholder(),
        COverlay(
          open: open,
          useBlur: useBlur,
          scrim: scrim,
          progress: progress,
          onClose: onClose,
          child: const SizedBox(key: _panelKey, width: 120, height: 60),
        ),
      ],
    ),
  );
}

/// 当前遮罩层的实时模糊滤镜。
/// The live blur filter of the current scrim backdrop.
ui.ImageFilter _blur(WidgetTester tester) {
  final filter = tester.widget<BackdropFilter>(find.byType(BackdropFilter)).filter;
  return filter as ui.ImageFilter;
}

/// 浮层遮罩的完整模糊。
/// The full blur of the overlay scrim.
final _fullBlur = ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5);

void main() {
  testWidgets('无外部进度时遮罩模糊与面板透明度共用同一插值', (tester) async {
    await tester.pumpWidget(_app(open: true));
    await tester.pump(const Duration(milliseconds: 150));

    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(_blur(tester), isNot(_fullBlur));
    final panelOpacity = tester.widget<Opacity>(_panelOpacity).opacity;
    expect(panelOpacity, greaterThan(0));
    expect(panelOpacity, lessThan(1));
    expect(tester.widget<CScrimBackdrop>(find.byType(CScrimBackdrop)).sigma, 5);

    await tester.pumpAndSettle();
    expect(_blur(tester), _fullBlur);
    expect(tester.widget<Opacity>(_panelOpacity).opacity, 1);
    expect(tester.widget<IgnorePointer>(_ignore).ignoring, isFalse);
  });

  testWidgets('关闭时模糊随进度退净，动画结束后不挂滤镜', (tester) async {
    await tester.pumpWidget(_app(open: true));
    await tester.pumpAndSettle();

    await tester.pumpWidget(_app(open: false));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(_blur(tester), isNot(_fullBlur));
    expect(tester.widget<IgnorePointer>(_ignore).ignoring, isTrue);

    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsNothing);
    expect(tester.widget<Opacity>(_panelOpacity).opacity, 0);
  });

  testWidgets('scrim 关闭时不绘制遮罩，空白处点击仍回调 onClose', (tester) async {
    var closed = 0;
    await tester.pumpWidget(_app(open: true, scrim: false, onClose: () => closed++));
    await tester.pumpAndSettle();

    expect(find.byType(CScrimBackdrop), findsNothing);
    expect(find.byType(BackdropFilter), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    expect(closed, 1);
  });

  testWidgets('关闭模糊时遮罩退化为加深的遮罩色', (tester) async {
    await tester.pumpWidget(_app(open: true, useBlur: false));
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsNothing);
    final scrim = tester.widget<CScrimBackdrop>(find.byType(CScrimBackdrop));
    expect(scrim.tint, AppColors.light.scrimDegraded);
  });

  testWidgets('外部进度直接驱动遮罩，面板不再叠加透明度动画', (tester) async {
    await tester.pumpWidget(_app(open: true, progress: 0.5));
    await tester.pumpAndSettle();

    expect(tester.widget<CScrimBackdrop>(find.byType(CScrimBackdrop)).progress, 0.5);
    expect(_blur(tester), ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5));
    expect(_panelOpacity, findsNothing);
  });
}
