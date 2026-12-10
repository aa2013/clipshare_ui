import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class SelectSection extends StatefulWidget {
  const SelectSection({super.key, required this.toast});

  final CToastController toast;

  @override
  State<SelectSection> createState() => _SelectSectionState();
}

class _SelectSectionState extends State<SelectSection> {
  String? _category = 'all';
  String? _status = 'synced';
  String? _longSelect = 'l0';

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    void announce(String label) =>
        widget.toast.show('当前选择：$label', type: CToastType.ok);

    return DemoSection(
      title: '下拉选择',
      desc:
          '单选下拉：轻量文本式触发器 + 毛玻璃面板，250ms 淡入并按窗口边缘翻转避让；'
          '支持键盘、禁用项与空态，大屏小屏同一形态',
      child: DemoCols(
        children: [
          DemoCol(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              DemoField(
                '下拉选择',
                CSelect<String>(
                  value: _category,
                  placeholder: '选择类别',
                  options: const [
                    CSelectOption(
                      value: 'all',
                      label: '全部内容',
                      icon: Icon(Icons.sort),
                    ),
                    CSelectOption(
                      value: 'text',
                      label: '文本',
                      icon: Icon(Icons.text_snippet),
                    ),
                    CSelectOption(
                      value: 'image',
                      label: '图片',
                      icon: Icon(Icons.image_outlined),
                    ),
                    CSelectOption(
                      value: 'file',
                      label: '文件',
                      icon: Icon(Icons.folder_outlined),
                    ),
                    CSelectOption(
                      value: 'sms',
                      label: '短信',
                      icon: Icon(Icons.sms_outlined),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() => _category = v);
                    final label = switch (v) {
                      'all' => '全部内容',
                      'text' => '文本',
                      'image' => '图片',
                      'file' => '文件',
                      _ => '短信',
                    };
                    announce(label);
                  },
                ),
              ),
              DemoField(
                '来源设备（禁用）',
                CSelect<String>(
                  value: null,
                  placeholder: '全部设备',
                  disabled: true,
                  options: const [
                    CSelectOption(value: 'd1', label: 'Pixel 9'),
                    CSelectOption(value: 'd2', label: 'Kite 的 MacBook'),
                    CSelectOption(value: 'd3', label: '工作台主机'),
                    CSelectOption(value: 'd4', label: 'iPad Air'),
                    CSelectOption(
                      value: 'd5',
                      label: '旧平板（已解绑）',
                      disabled: true,
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ),
              DemoField(
                '没有可选项',
                CSelect<String>(
                  value: null,
                  placeholder: '选择类别',
                  emptyText: '没有可选项',
                  options: const [],
                  onChanged: (_) {},
                ),
              ),
              DemoField(
                '长列表',
                CSelect<String>(
                  value: _longSelect,
                  placeholder: '选择类别',
                  options: [
                    for (var i = 0; i < 24; i++)
                      CSelectOption(value: 'l$i', label: '选项 ${two(i + 1)}'),
                  ],
                  onChanged: (v) {
                    setState(() => _longSelect = v);
                    announce('选项 ${two(int.parse(v.substring(1)))}');
                  },
                ),
              ),
            ],
          ),
          DemoCol(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              DemoField(
                '选择设备',
                CSelect<String>(
                  value: 'd1',
                  placeholder: '全部设备',
                  options: const [
                    CSelectOption(value: 'd1', label: 'Pixel 9'),
                    CSelectOption(value: 'd2', label: 'Kite 的 MacBook'),
                    CSelectOption(value: 'd3', label: '工作台主机'),
                    CSelectOption(value: 'd4', label: 'iPad Air'),
                    CSelectOption(
                      value: 'd5',
                      label: '旧平板（已解绑）',
                      disabled: true,
                    ),
                  ],
                  onChanged: (v) {
                    final label = switch (v) {
                      'd1' => 'Pixel 9',
                      'd2' => 'Kite 的 MacBook',
                      'd3' => '工作台主机',
                      'd4' => 'iPad Air',
                      _ => '旧平板（已解绑）',
                    };
                    announce(label);
                  },
                ),
              ),
              DemoField(
                '同步状态',
                CSelect<String>(
                  value: _status,
                  placeholder: '选择类别',
                  options: const [
                    CSelectOption(value: 'all', label: '全部状态'),
                    CSelectOption(value: 'synced', label: '已同步'),
                    CSelectOption(value: 'pending', label: '未同步'),
                    CSelectOption(value: 'failed', label: '失败'),
                  ],
                  onChanged: (v) {
                    setState(() => _status = v);
                    final label = switch (v) {
                      'all' => '全部状态',
                      'synced' => '已同步',
                      'pending' => '未同步',
                      _ => '失败',
                    };
                    announce(label);
                  },
                ),
              ),
              Text(
                '面板打开时按方向键移动高亮，回车提交、Esc 收起；页面滚动或点击空白处'
                '自动关闭，选项过多时面板内部滚动。',
                style: TextStyle(fontSize: 12, color: context.appColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
