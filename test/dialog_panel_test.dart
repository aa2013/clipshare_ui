import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 用浅色主题承载待测面板，避免测试依赖应用层主题。
/// Hosts the panel under the light theme so the test does not depend on the app.
Widget _wrap(Widget child) {
  const material = CMaterialConfig(useBlur: false);
  return MaterialApp(
    theme: CTheme.light(material: material),
    home: Scaffold(
      body: Center(child: child),
    ),
  );
}

/// 构造一个带标题、正文和确认按钮的提示面板。
/// Builds a tips panel with a title, body and confirm button.
Widget _panel({
  required String text,
  bool shrinkWrap = true,
  bool withAction = true,
}) {
  return CDialogPanel(
    title: '提示',
    maxHeight: 600,
    minWidth: 320,
    shrinkWrap: shrinkWrap,
    body: Text(text),
    actions: withAction
        ? [
            CButton(
              label: '确定',
              onPressed: () {},
            ),
          ]
        : const [],
  );
}

/// 面板的实际宽度由玻璃底材承载，取它的尺寸作为断言依据。
/// The panel width is carried by the glass surface; assert on its size.
Finder get _surface => find.descendant(
      of: find.byType(CDialogPanel),
      matching: find.byType(CGlassSurface),
    );

void main() {
  testWidgets('shrinkWrap 短文案收缩到最小宽度', (tester) async {
    await tester.pumpWidget(_wrap(_panel(text: '未连接中转服务器')));
    expect(tester.getSize(_surface).width, 320);
  });

  testWidgets('shrinkWrap 含 Expanded 的按钮条可正常布局', (tester) async {
    await tester.pumpWidget(
      _wrap(
        CDialogPanel(
          title: '提示',
          maxHeight: 600,
          minWidth: 320,
          shrinkWrap: true,
          body: const Text('未连接中转服务器'),
          actions: [
            // 模拟 DialogActionsBar：整行铺满、右侧按钮由 Expanded 撑开。
            Row(
              children: [
                Expanded(
                  child: CButton(label: '确定', onPressed: () {}),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_surface).width, 320);
  });

  testWidgets('shrinkWrap 长文案仍受最大宽度限制', (tester) async {
    await tester.pumpWidget(_wrap(_panel(text: '长文案内容' * 100)));
    expect(tester.getSize(_surface).width, 480);
  });

  testWidgets('未开启 shrinkWrap 时保持铺满最大宽度', (tester) async {
    await tester.pumpWidget(
      _wrap(_panel(text: '未连接中转服务器', shrinkWrap: false)),
    );
    expect(tester.getSize(_surface).width, 480);
  });

  testWidgets('标题图标按传入值渲染在标题前', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const CDialogPanel(
          title: '修改热键',
          icon: Icons.keyboard_alt_outlined,
          body: Text('组合键'),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(CDialogPanel),
        matching: find.byIcon(Icons.keyboard_alt_outlined),
      ),
      findsOneWidget,
    );
  });

  testWidgets('未传标题图标时不渲染图标', (tester) async {
    await tester.pumpWidget(_wrap(const CDialogPanel(title: '提示')));
    expect(
      find.descendant(
        of: find.byType(CDialogPanel),
        matching: find.byType(Icon),
      ),
      findsNothing,
    );
  });
}
