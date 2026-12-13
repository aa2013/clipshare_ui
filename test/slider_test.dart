import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 滑杆测试宿主，提供 CTheme 的 token 扩展。
/// Slider test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: Center(child: child)),
  );
}

/// 读取数值气泡的目标透明度（1 为展开，0 为收起）。
/// Reads the bubble's target opacity (1 open, 0 closed).
double _bubbleOpacity(WidgetTester tester) {
  final bubble = tester.widget<AnimatedOpacity>(
    find.descendant(
      of: find.byType(CSlider),
      matching: find.byType(AnimatedOpacity),
    ),
  );
  return bubble.opacity;
}

void main() {
  testWidgets('touch press opens the value bubble before any movement', (
    tester,
  ) async {
    var value = 50.0;
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, setState) => CSlider(
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      ),
    );
    expect(_bubbleOpacity(tester), 0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(CSlider)),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump();
    expect(_bubbleOpacity(tester), 1);

    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_bubbleOpacity(tester), 0);
  });

  testWidgets('drag reports onChangeEnd once with the final value', (
    tester,
  ) async {
    var value = 50.0;
    final changes = <double>[];
    final ends = <double>[];
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, setState) => CSlider(
              value: value,
              step: 1,
              onChanged: (next) {
                changes.add(next);
                setState(() => value = next);
              },
              onChangeEnd: ends.add,
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(CSlider)),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump();
    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(changes, isNotEmpty);
    expect(ends, isEmpty);

    await gesture.moveBy(const Offset(40, 0));
    await tester.pump();
    final finalValue = value;
    expect(ends, isEmpty);

    await gesture.up();
    await tester.pump();
    expect(ends, [finalValue]);

    await tester.pump(const Duration(milliseconds: 200));
  });

  testWidgets('tap reports onChangeEnd with the jumped value', (tester) async {
    var value = 20.0;
    final ends = <double>[];
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 300,
          child: StatefulBuilder(
            builder: (context, setState) => CSlider(
              value: value,
              onChanged: (next) => setState(() => value = next),
              onChangeEnd: ends.add,
            ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(CSlider)),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump(const Duration(milliseconds: 150));
    expect(value, greaterThan(20));

    await gesture.up();
    await tester.pump();
    expect(ends, [value]);

    await tester.pump(const Duration(milliseconds: 200));
  });

  testWidgets('tap without a value change never reports onChangeEnd', (
    tester,
  ) async {
    final ends = <double>[];
    await tester.pumpWidget(
      _wrap(
        SizedBox(
          width: 300,
          child: CSlider(
            value: 50,
            showStartTick: false,
            showEndTick: false,
            onChanged: (_) {},
            onChangeEnd: ends.add,
          ),
        ),
      ),
    );
    // 无刻度时轨道占满宽度，正中位置正好对应当前值 50。
    // Without ticks the rail fills the width, so the center maps back to 50.
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(CSlider)),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump(const Duration(milliseconds: 150));
    await gesture.up();
    await tester.pump();
    expect(ends, isEmpty);

    await tester.pump(const Duration(milliseconds: 200));
  });
}
