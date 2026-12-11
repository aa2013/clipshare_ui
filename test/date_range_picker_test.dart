import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 测试宿主宽度：模拟小屏表单的可用行宽。
/// Host width: the row width available to a compact form.
const double _hostWidth = 320;

/// 表单宿主：Column 的 start 对齐让子项拿到 0..[_hostWidth] 的松约束，
/// 与 FilterDetail 的分组布局一致。
/// Form host: the start-aligned Column gives its child loose 0..[_hostWidth]
/// constraints, matching the FilterDetail group layout.
Widget _host({required bool stretch}) {
  return MaterialApp(
    theme: CTheme.light(material: const CMaterialConfig(useBlur: false)),
    home: Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: _hostWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CDateRangePicker(
                value: const CDateRange(),
                onChanged: (_) {},
                startPlaceholder: '开始日期',
                endPlaceholder: '结束日期',
                stretch: stretch,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('默认贴合内容宽度', (tester) async {
    await tester.pumpWidget(_host(stretch: false));

    final fieldWidth = tester.getSize(find.byType(CPickerField)).width;
    expect(fieldWidth, lessThan(_hostWidth));
  });

  testWidgets('stretch 撑满一行且起止日期分列两端', (tester) async {
    await tester.pumpWidget(_host(stretch: true));

    final field = tester.getRect(find.byType(CPickerField));
    expect(field.width, _hostWidth);

    final start = tester.getRect(find.text('开始日期'));
    final end = tester.getRect(find.text('结束日期'));
    expect(start.left, lessThan(_hostWidth * 0.2));
    expect(end.right, greaterThan(_hostWidth * 0.8));
  });
}
