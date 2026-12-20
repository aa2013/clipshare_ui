import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _panelSize = Size(240, 160);
const _opaqueGradient = LinearGradient(
  colors: [Color(0xFFE7EDF9), Color(0xFFD6E1F4)],
);

/// 弹窗面板同款的不透明渐变玻璃面，内部放一张玻璃卡。
/// Dialog-panel-like opaque gradient glass surface with a glass card inside.
Widget _opaquePanel(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(
      body: Center(
        child: SizedBox.fromSize(
          size: _panelSize,
          child: CGlassSurface(
            gradient: _opaqueGradient,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// 不透明面板内的玻璃卡。
/// A glass card sized to fit inside the opaque panel.
Widget _glassCard() {
  return CCard(
    tone: CCardTone.glass,
    child: const SizedBox(height: 48, width: 200),
  );
}

void main() {
  testWidgets('不透明渐变面板与其内部卡片都不再实时抓取模糊', (tester) async {
    await tester.pumpWidget(_opaquePanel(_glassCard()));
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsNothing);

    // 着色仍按模糊态取玻璃卡底色，外观不随跳过模糊而改变。
    // The tint still uses the blur-enabled card color, so skipping the blur
    // does not change the appearance.
    final tinted = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).color == AppColors.light.cardGlassBg,
    );
    expect(tinted, findsOneWidget);
  });

  testWidgets('不在不透明范围内的玻璃卡仍实时抓取背景', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(),
        home: Scaffold(
          body: Center(child: _glassCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('不透明纯色填充同样向子树提供不透明背景范围', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(),
        home: Scaffold(
          body: Center(
            child: CGlassSurface(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: _glassCard(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('已声明不透明背景的容器无需玻璃面也能跳过实时模糊', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: CTheme.light(),
        home: Scaffold(
          body: Center(
            child: CGlassOpaqueBackdropScope(
              child: ColoredBox(
                color: Colors.white,
                child: _glassCard(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BackdropFilter), findsNothing);
  });
}
