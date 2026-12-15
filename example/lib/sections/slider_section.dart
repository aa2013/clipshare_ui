import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
      title: l10n.sliderTitle,
      desc: l10n.sliderDesc,
      child: DemoCols(
        children: [
          DemoCol(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              DemoField(
                l10n.sliderVolume,
                CSlider(
                  value: _volume,
                  min: 0,
                  max: 100,
                  onChanged: (v) => setState(() => _volume = v),
                ),
              ),
              DemoField(
                l10n.sliderTemp,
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
              DemoField(l10n.sliderDisabled, const CSlider(value: 64, disabled: true)),
              DemoField(
                l10n.sliderNoTicks,
                CSlider(
                  value: _bare,
                  showStartTick: false,
                  showEndTick: false,
                  onChanged: (v) => setState(() => _bare = v),
                ),
              ),
              Text(
                l10n.sliderNote,
                style: TextStyle(fontSize: 12, color: context.appColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
