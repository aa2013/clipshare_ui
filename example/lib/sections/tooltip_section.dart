import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class TooltipSection extends StatelessWidget {
  const TooltipSection({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    Widget cell(String label, CTooltipPlacement placement) => Center(
      child: CTooltip(
        message: label,
        placement: placement,
        child: CButton(label: label, tone: CButtonTone.plain, onPressed: () {}),
      ),
    );

    return DemoSection(
      title: l10n.tooltipTitle,
      desc: l10n.tooltipDesc,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.only(top: sp.sp10),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    cell(l10n.tooltipAbove, CTooltipPlacement.above),
                    cell(l10n.tooltipRight, CTooltipPlacement.right),
                  ],
                ),
                SizedBox(height: sp.sp8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    cell(l10n.tooltipBelow, CTooltipPlacement.below),
                    cell(l10n.tooltipLeft, CTooltipPlacement.left),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: sp.sp12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CTooltip(
                rich: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 14,
                      color: context.appColors.ink2,
                    ),
                    SizedBox(width: context.cSpacings.sp1),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tooltipGlass,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.appColors.ink,
                          ),
                        ),
                        Text(
                          l10n.tooltipSlotDesc,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.appColors.ink2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                message: l10n.tooltipGlass,
                child: CButton(
                  label: l10n.tooltipRich,
                  tone: CButtonTone.plain,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
