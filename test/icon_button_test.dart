import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {

  // 图标之外的留白必须参与命中，桌面平台仍保留紧凑尺寸。
  // Padding outside the icon must be hittable, while desktop stays compact.
  for (final platform in [TargetPlatform.android, TargetPlatform.iOS, TargetPlatform.windows]) {
    testWidgets('$platform 图标按钮尺寸与边缘点击', (tester) async {
      var presses = 0;
      await tester.pumpWidget(MaterialApp(
        theme: CTheme.light(),
        home: Scaffold(
          body: Center(
            child: CIconButton(
              size: .sm,
              icon: const Icon(Icons.search),
              onPressed: () => presses++,
            ),
          ),
        ),
      ));
      final mobile = platform != TargetPlatform.windows;
      final rect = tester.getRect(find.byType(CIconButton));
      expect(rect.size, mobile ? const Size(44, 44) : const Size(28, 28));
      final iconContext = tester.element(find.byIcon(Icons.search));
      expect(IconTheme.of(iconContext).size, mobile ? 22 : 16);
      await tester.tapAt(Offset(rect.left + 3, rect.center.dy));
      await tester.pump();
      expect(presses, 1);
      expect(tester.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(platform));
  }
}
