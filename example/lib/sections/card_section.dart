import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

import 'common.dart';

class CardSection extends StatelessWidget {
  const CardSection({super.key, required this.toast});

  final CToastController toast;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    Widget sampleCard(
      String title,
      String body, {
      CCardTone tone = CCardTone.plain,
    }) {
      return Flexible(
        fit: FlexFit.loose,
        child: CCard(
          tone: tone,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.ink,
                ),
              ),
              SizedBox(height: sp.sp1),
              Text(body, style: TextStyle(fontSize: 13, color: colors.ink2)),
            ],
          ),
        ),
      );
    }

    return DemoSection(
      title: 'Card',
      desc:
          '统一 8px 圆角与 12px 内容内边距；同一组件提供实色与毛玻璃两种材质，'
          '内建水波纹与单击 / 长按 / 右键事件',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: radii.borderMd,
            child: Container(
              color: colors.surface2,
              padding: EdgeInsets.all(sp.sp6),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(-0.7, -0.6),
                          radius: 0.8,
                          colors: [colors.stageCyan, Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: const Alignment(0.7, 0.7),
                          radius: 0.8,
                          colors: [colors.stageViolet, Colors.transparent],
                        ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          sampleCard(
                            '实色',
                            '卡片负责表面、圆角、内边距与水波纹；'
                                'hover / 选中仍由页面按需组合。',
                          ),
                          SizedBox(width: sp.sp3),
                          sampleCard(
                            '毛玻璃',
                            '卡片负责表面、圆角、内边距与水波纹；'
                                'hover / 选中仍由页面按需组合。',
                            tone: CCardTone.glass,
                          ),
                        ],
                      ),
                      SizedBox(height: sp.sp3),
                      CCard(
                        ripple: true,
                        onTap: () => toast.show('单击', type: CToastType.ok),
                        onLongPress: () =>
                            toast.show('长按', type: CToastType.warn),
                        onSecondaryTapDown: (details) => showPageMenu(
                          context,
                          details.globalPosition,
                          toast,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '交互卡',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.ink,
                              ),
                            ),
                            SizedBox(height: sp.sp1),
                            Text(
                              '单击、长按 0.5s、右键分别触发事件；'
                              '水波纹随 pointerdown 扩散',
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.ink2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            children: const [
              CChip(label: '--r · 8px 圆角'),
              CChip(label: '内容卡 12px'),
              CChip(label: '紧凑卡 8px'),
              CChip(label: '分组列表卡 0'),
              CChip(label: '卡间距 12px'),
            ],
          ),
        ],
      ),
    );
  }
}
