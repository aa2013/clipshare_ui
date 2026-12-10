import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 以关闭毛玻璃的主题承载选择弹窗，避免测试环境缺少模糊后端。
/// Hosts the picker with blur disabled so tests do not depend on a blur backend.
Widget _host(Widget child) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('自定义创建控件替代内置创建行，新建项按构造器展示', (tester) async {
    final committed = <String>[];
    await tester.pumpWidget(
      _host(
        CPickerDialog(
          open: true,
          title: '添加标签',
          options: const [CPickerOption(key: '工作', label: '#工作')],
          selected: const ['工作'],
          creatable: true,
          confirmText: '确定',
          createActionBuilder: (name, onCreate) => TextButton(
            key: const ValueKey('custom-create'),
            onPressed: onCreate,
            child: Text('创建 "$name" 标签'),
          ),
          createdLabelBuilder: (name) => '#$name',
          onCommit: (keys) {
            committed.addAll(keys);
            return true;
          },
          onClose: () {},
        ),
      ),
    );

    // 输入已存在标签（含前导 #）不出现创建控件，内置创建行也不渲染。
    // No create action for an existing tag, with or without the leading #.
    await tester.enterText(find.byType(CTextField), '#工作');
    await tester.pump();
    expect(find.byKey(const ValueKey('custom-create')), findsNothing);
    expect(find.text('Create "工作"'), findsNothing);

    await tester.enterText(find.byType(CTextField), '  #新标签 ');
    await tester.pump();
    expect(find.byKey(const ValueKey('custom-create')), findsOneWidget);
    expect(find.text('创建 "新标签" 标签'), findsOneWidget);
    expect(find.text('Create "新标签"'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('custom-create')));
    await tester.pump();
    // 新建项立即置顶显示并沿用 # 前缀，创建控件随空关键字消失。
    // The created row appears with the # prefix and the create action disappears.
    expect(find.text('#新标签'), findsOneWidget);
    expect(find.byKey(const ValueKey('custom-create')), findsNothing);

    await tester.tap(find.text('确定'));
    await tester.pump();
    expect(committed, containsAll(['工作', '新标签']));
  });

  testWidgets('内置创建行按去 # 归一化判重', (tester) async {
    await tester.pumpWidget(
      _host(
        CPickerDialog(
          open: true,
          title: '选择标签',
          options: const [CPickerOption(key: '工作', label: '#工作')],
          creatable: true,
          onCommit: (_) => true,
          onClose: () {},
        ),
      ),
    );

    await tester.enterText(find.byType(CTextField), '工作');
    await tester.pump();
    expect(find.text('Create "工作"'), findsNothing);

    await tester.enterText(find.byType(CTextField), '阅读');
    await tester.pump();
    expect(find.text('Create "阅读"'), findsOneWidget);
  });

  testWidgets('确认回调返回 false 时保持打开，返回 true 后关闭', (tester) async {
    var closed = false;
    var succeed = false;
    final result = <String>[];
    await tester.pumpWidget(
      _host(
        CPickerDialog(
          open: true,
          title: '选择标签',
          options: const [CPickerOption(key: 'a', label: 'A')],
          selected: const ['a'],
          onCommit: (keys) async {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            result.addAll(keys);
            return succeed;
          },
          onClose: () => closed = true,
        ),
      ),
    );

    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(result, ['a']);
    expect(closed, isFalse);
    expect(tester.takeException(), isNull);

    succeed = true;
    await tester.tap(find.text('Confirm'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    expect(closed, isTrue);
    expect(tester.takeException(), isNull);
  });
}