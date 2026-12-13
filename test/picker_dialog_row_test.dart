import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 单行选项行的统一最小高度。
/// Uniform minimum height of a single-line option row.
const double _rowMinHeight = 40;

/// 覆盖纯文本、图标、次行三种形态的平铺选项。
/// Flat options covering the plain, icon and sub-line row shapes.
const _options = <CPickerOption>[
  CPickerOption(key: 'plain', label: '#工作'),
  CPickerOption(key: 'icon', label: '带图标', icon: Icon(Icons.category)),
  CPickerOption(
    key: 'sub',
    label: '来源应用',
    sub: 'com.example.app',
    icon: Icon(Icons.android),
  ),
];

/// 折叠分组内的平铺选项。
/// Plain options nested in a fold group.
const _groups = <CPickerGroup>[
  CPickerGroup(
    key: 'types',
    title: '内容类型',
    icon: Icon(Icons.category),
    options: [
      CPickerOption(key: 'text', label: '文本'),
      CPickerOption(key: 'image', label: '图片'),
    ],
  ),
];

/// 以关闭毛玻璃的主题承载选择弹窗，避免测试环境缺少模糊后端。
/// Hosts the picker with blur disabled so tests do not depend on a blur backend.
Widget _host(Widget child) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(body: Center(child: child)),
  );
}

/// 在 [platform] 的控件规格下渲染选择弹窗；[groups] 非空时按分组展示。
/// Pumps the picker with [platform]'s control sizing; shows [groups] when set.
Future<void> _pumpPicker(
  WidgetTester tester,
  TargetPlatform platform, {
  List<CPickerGroup> groups = const [],
}) async {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
  await tester.pumpWidget(
    _host(
      CPickerDialog(
        open: true,
        title: '添加到快捷栏',
        options: groups.isEmpty ? _options : const [],
        groups: groups,
        onCommit: (_) => true,
        onClose: () {},
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// 定位包含 [label] 的选项行。
/// Finds the option row containing [label].
Finder _rowOf(String label) {
  return find.ancestor(of: find.text(label), matching: find.byType(CRowTile));
}

void main() {
  testWidgets('单行选项行统一最小高度，内容垂直居中且贴边可点', (tester) async {
    await _pumpPicker(tester, TargetPlatform.windows);

    for (final label in ['#工作', '带图标']) {
      final row = _rowOf(label);
      expect(tester.getSize(row).height, _rowMinHeight, reason: '$label 行高');
      expect(
        tester.getCenter(find.text(label)).dy,
        tester.getCenter(row).dy,
        reason: '$label 未垂直居中',
      );
    }

    // 贴近行顶边缘点按同样落在行的可点范围内。
    // A tap near the top edge still lands inside the row's hit area.
    final rect = tester.getRect(_rowOf('#工作'));
    await tester.tapAt(Offset(rect.center.dx, rect.top + 2));
    await tester.pump();
    expect(find.byIcon(Icons.check), findsOneWidget);
  });

  testWidgets('带次行的行按内容撑开，两行文字都不超出行的范围', (tester) async {
    await _pumpPicker(tester, TargetPlatform.windows);

    final rect = tester.getRect(_rowOf('来源应用'));
    expect(rect.height, greaterThan(_rowMinHeight));
    for (final text in ['来源应用', 'com.example.app']) {
      expect(
        tester.getRect(find.text(text)).top,
        greaterThanOrEqualTo(rect.top),
        reason: '$text 超出行顶',
      );
      expect(
        tester.getRect(find.text(text)).bottom,
        lessThanOrEqualTo(rect.bottom),
        reason: '$text 超出行底',
      );
    }
  });

  testWidgets('分组内的选项行同样套用最小高度', (tester) async {
    await _pumpPicker(tester, TargetPlatform.windows, groups: _groups);

    for (final label in ['文本', '图片']) {
      expect(
        tester.getSize(_rowOf(label)).height,
        _rowMinHeight,
        reason: '$label 行高',
      );
    }
  });

  testWidgets('行高不随平台规格变化', (tester) async {
    const platforms = [
      TargetPlatform.windows,
      TargetPlatform.android,
      TargetPlatform.iOS,
    ];
    for (final platform in platforms) {
      await _pumpPicker(tester, platform);
      expect(
        tester.getSize(_rowOf('#工作')).height,
        _rowMinHeight,
        reason: '${platform.name} 行高',
      );
    }
  });

  // 自定义行主体代替默认标签与次行，且整行仍可点选。
  // A custom body replaces the default label and sub line, and the row stays tappable.
  testWidgets('自定义行主体代替标签与次行，仍可点选', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(
      _host(
        CPickerDialog(
          open: true,
          title: '选择来源',
          options: const [
            CPickerOption(
              key: 'custom',
              label: '自定义',
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Expanded(child: Text('自定义主体')),
                    Icon(Icons.edit),
                  ],
                ),
              ),
            ),
          ],
          onCommit: (_) => true,
          onClose: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('自定义'), findsNothing);
    final row = find.ancestor(
      of: find.text('自定义主体'),
      matching: find.byType(CRowTile),
    );
    expect(row, findsOneWidget);
    final rowRect = tester.getRect(row);
    expect(
      tester.getRect(find.byIcon(Icons.edit)).right,
      lessThanOrEqualTo(rowRect.right),
    );

    await tester.tap(find.text('自定义主体'));
    await tester.pump();
    expect(find.byIcon(Icons.check), findsOneWidget);
  });
}
