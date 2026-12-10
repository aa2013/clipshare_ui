import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class ChoiceSection extends StatefulWidget {
  const ChoiceSection({super.key});

  @override
  State<ChoiceSection> createState() => _ChoiceSectionState();
}

class _ChoiceSectionState extends State<ChoiceSection> {
  String _radioTrigger = 'after_copy';
  List<String> _content = ['text', 'image'];

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final allChecked = _content.length == 3;
    final indeterminate = _content.isNotEmpty && !allChecked;

    return DemoSection(
      title: '单选与复选',
      desc:
          '选择控件：未选中为浅灰实色底，选中为 135° 品牌微渐变（浅蓝→浅紫，'
          '与 Logo/滑块同源）配白色图形，全程无边框；勾选与圆点进入带回弹动效，'
          '复选框另有半选态可用于全选联动',
      child: DemoCols(
        children: [
          DemoCol(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              const DemoCaption('触发时机（单选组）'),
              SizedBox(height: sp.sp1),
              CRadioGroup<String>(
                value: _radioTrigger,
                onChanged: (v) => setState(() => _radioTrigger = v),
                children: const [
                  CRadio<String>(value: 'after_copy', label: '复制后'),
                  CRadio<String>(value: 'notify', label: '新通知时'),
                  CRadio<String>(value: 'manual', label: '手动触发'),
                  CRadio<String>(
                    value: 'off',
                    label: '已停用（选项禁用）',
                    disabled: true,
                  ),
                ],
              ),
            ],
          ),
          DemoCol(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              const DemoCaption('同步内容类型（复选组）'),
              SizedBox(height: sp.sp1),
              CCheckbox(
                checked: allChecked,
                indeterminate: indeterminate,
                label: '全选',
                onChanged: (v) => setState(() {
                  _content = v ? ['text', 'image', 'file'] : [];
                }),
              ),
              CCheckboxGroup<String>(
                values: _content,
                onChanged: (v) => setState(() => _content = v),
                children: const [
                  CCheckbox<String>(value: 'text', label: '文本'),
                  CCheckbox<String>(value: 'image', label: '图片'),
                  CCheckbox<String>(value: 'file', label: '文件'),
                ],
              ),
            ],
          ),
          DemoCol(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              const DemoCaption('独立复选框状态'),
              SizedBox(height: sp.sp1),
              const CCheckbox(checked: true, label: '默认选中'),
              const CCheckbox(
                checked: false,
                label: '禁用 · 未选中',
                disabled: true,
              ),
              const CCheckbox(checked: true, label: '禁用 · 选中', disabled: true),
              const CCheckbox(
                checked: false,
                indeterminate: true,
                label: '半选状态',
              ),
              SizedBox(height: sp.sp2),
              Text(
                '方向键可在单选组内切换；取消只做反向过渡，回弹仅属于选中。',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
