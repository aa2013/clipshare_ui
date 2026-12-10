import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class ProgressSection extends StatelessWidget {
  const ProgressSection({super.key, required this.toast});

  final CToastController toast;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    Widget group(String caption, List<Widget> rows) => ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 220),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DemoCaption(caption),
          SizedBox(height: sp.sp2),
          Row(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) SizedBox(width: sp.sp4),
                rows[i],
              ],
            ],
          ),
        ],
      ),
    );

    return DemoSection(
      title: '进度状态',
      desc:
          '环形进度读数：运行中显示环 + 文案 + 读数，完成后换对勾 + 完成文案；'
          '小屏顶栏的同步 pill 是它的胶囊壳，侧栏同步与文件传输共用同一内容件',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          group('同步 pill（小屏顶栏）', [
            CSyncChip(
              done: 52,
              total: 140,
              percent: 37,
              onTap: () =>
                  toast.show('演示：小屏壳顶栏点击会打开同步进度面板', type: CToastType.ok),
            ),
            CSyncChip(
              done: 140,
              total: 140,
              percent: 100,
              onTap: () =>
                  toast.show('演示：小屏壳顶栏点击会打开同步进度面板', type: CToastType.ok),
            ),
          ]),
          group('行内状态 14px', [
            CProgressStatus(
              percent: 37,
              label: '同步中',
              value: const Text('52/140'),
            ),
            const CProgressStatus(percent: 100, doneLabel: '同步完成'),
          ]),
          group('设备行 16px', [
            const CProgressStatus(percent: 37, size: 16, value: Text('52/140')),
            const CProgressStatus(percent: 100, size: 16, doneLabel: '同步完成'),
          ]),
          group('文件传输读数', [
            CProgressStatus(
              percent: 62,
              label: '文件传输中',
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('·', style: TextStyle(color: context.appColors.faint)),
                  const SizedBox(width: 4),
                  const Text('3.2 MB/s'),
                ],
              ),
            ),
            const CProgressStatus(
              percent: 100,
              complete: true,
              doneLabel: '传输完成',
            ),
          ]),
        ],
      ),
    );
  }
}
