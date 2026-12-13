import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class SliderSection extends StatefulWidget {
  const SliderSection({super.key});

  @override
  State<SliderSection> createState() => _SliderSectionState();
}

class _SliderSectionState extends State<SliderSection> {
  double _volume = 32;
  double _temp = 22;
  double _bare = 56;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    return DemoSection(
      title: '滑块',
      desc:
          '单值滑动选择：起止刻度贴轨两侧，进度与圆点实时同步；'
          '悬停圆点、按下或拖动时，数值气泡在圆点上方淡入跟随',
      child: DemoCols(
        children: [
          DemoCol(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              DemoField(
                '音量',
                CSlider(
                  value: _volume,
                  min: 0,
                  max: 100,
                  onChanged: (v) => setState(() => _volume = v),
                ),
              ),
              DemoField(
                '温度',
                CSlider(
                  value: _temp,
                  min: -10,
                  max: 40,
                  formatValue: (v) => '${v.round()}°C',
                  onChanged: (v) => setState(() => _temp = v),
                ),
              ),
            ],
          ),
          DemoCol(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              DemoField('禁用', const CSlider(value: 64, disabled: true)),
              DemoField(
                '无刻度',
                CSlider(
                  value: _bare,
                  showStartTick: false,
                  showEndTick: false,
                  onChanged: (v) => setState(() => _bare = v),
                ),
              ),
              Text(
                '悬停圆点、按下或拖动时显示数值气泡；支持方向键步进、Home/End 跳到端点；'
                '起止刻度可分别独立隐藏。',
                style: TextStyle(fontSize: 12, color: context.appColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
