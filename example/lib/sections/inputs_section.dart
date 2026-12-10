import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class InputsSection extends StatefulWidget {
  const InputsSection({super.key});

  @override
  State<InputsSection> createState() => _InputsSectionState();
}

class _InputsSectionState extends State<InputsSection> {
  bool _autoSync = true;
  bool _cloudBackup = false;
  bool _expChannel = false;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget switchLine(String label, bool value, VoidCallback toggle) {
      return Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
          ),
          SizedBox(width: sp.sp3),
          CSwitch(
            value: value,
            onChanged: (_) {
              toggle();
              return true;
            },
          ),
        ],
      );
    }

    Widget asyncSwitchLine(
      String label,
      bool value,
      ValueChanged<bool> set,
      Duration delay,
      bool succeed,
    ) {
      return Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
          ),
          SizedBox(width: sp.sp3),
          CSwitch(
            value: value,
            onChanged: (v) async {
              await Future<void>.delayed(delay);
              if (succeed) {
                set(v);
              }
              return succeed;
            },
          ),
        ],
      );
    }

    return DemoSection(
      title: '输入与开关',
      desc: '输入聚焦环 0→1.5px @250ms；开关为 M3 大圆钮，异步时圆钮内播不确定进度弧',
      child: DemoCols(
        children: [
          DemoCol(
            maxWidth: 280,
            gap: sp.sp3,
            children: [
              CInput(
                placeholder: '搜索剪贴板内容…',
                prefixIcon: const Icon(Icons.search),
              ),
              CInput(label: '规则名称', initialValue: '提取链接并打标签'),
              switchLine(
                '自动同步',
                _autoSync,
                () => setState(() => _autoSync = !_autoSync),
              ),
            ],
          ),
          DemoCol(
            maxWidth: 280,
            gap: sp.sp3,
            children: [
              CInput(
                label: '识别规则（正则）',
                initialValue: r'(https?://[^\s]+)',
                mono: true,
              ),
              asyncSwitchLine(
                '云端备份（5s 异步）',
                _cloudBackup,
                (v) => setState(() => _cloudBackup = v),
                const Duration(milliseconds: 5000),
                true,
              ),
              asyncSwitchLine(
                '实验通道（失败演示）',
                _expChannel,
                (v) => setState(() => _expChannel = v),
                const Duration(milliseconds: 1200),
                false,
              ),
              Text(
                '圆钮可拖拽换边：拖动时轨道越过中点即预览目标色，过中点松手才取反'
                '（等同一次点击），拖回原侧松手不提交；异步档点击先滑动落位并起进度弧，'
                '失败才回弹原位。',
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
