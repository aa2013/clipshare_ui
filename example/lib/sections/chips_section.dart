import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class ChipsSection extends StatefulWidget {
  const ChipsSection({super.key});

  @override
  State<ChipsSection> createState() => _ChipsSectionState();
}

class _ChipsSectionState extends State<ChipsSection> {
  int _chip = 0;
  int _seg = 0;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    const chipIcons = [
      null,
      null,
      Icons.image_outlined,
      Icons.folder_outlined,
      Icons.sms_outlined,
    ];
    const chipLabels = ['全部 128', '文本 86', '图片 24', '文件 12', '短信 6'];

    return DemoSection(
      title: '胶囊与分段',
      desc: 'chip 可单选可静态；下方分段控件与页签共用 350ms 滑动指示器',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < chipLabels.length; i++)
                CChip(
                  label: chipLabels[i],
                  leading: chipIcons[i] != null
                      ? Icon(chipIcons[i]!, size: 16)
                      : null,
                  selected: _chip == i,
                  onTap: () => setState(() => _chip = i),
                ),
              const CChip(label: '#链接'),
              const CChip(label: '#工作'),
            ],
          ),
          SizedBox(height: sp.sp3),
          Wrap(
            spacing: sp.sp4,
            runSpacing: sp.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CSeg.fromStrings(
                selectedIndex: _seg,
                options: const ['全部', '在线', '离线'],
                onChanged: (i) => setState(() => _seg = i),
              ),
              CSeg.fromStrings(
                selectedIndex: _tab,
                tabs: true,
                options: const ['历史', '接收', '发送'],
                onChanged: (i) => setState(() => _tab = i),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
