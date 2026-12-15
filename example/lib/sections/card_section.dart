import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
      title: l10n.cardTitle,
      desc: l10n.cardDesc,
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
                    child: CMeshBackground(
                      base: false,
                      glows: [
                        CMeshGlow(
                          center: const Alignment(-0.7, -0.6),
                          color: colors.stageCyan,
                        ),
                        CMeshGlow(
                          center: const Alignment(0.7, 0.7),
                          color: colors.stageViolet,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          sampleCard(l10n.cardSolid, l10n.cardSampleBody),
                          SizedBox(width: sp.sp3),
                          sampleCard(l10n.cardGlass, l10n.cardSampleBody, tone: CCardTone.glass),
                        ],
                      ),
                      SizedBox(height: sp.sp3),
                      CCard(
                        ripple: true,
                        onTap: () => toast.show(l10n.cardTap, type: CToastType.ok),
                        onLongPress: () =>
                            toast.show(l10n.cardLongPress, type: CToastType.warn),
                        onSecondaryTapDown: (details) => showPageMenu(
                          context,
                          details.globalPosition,
                          toast,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.cardInteractiveTitle,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.ink,
                              ),
                            ),
                            SizedBox(height: sp.sp1),
                            Text(
                              l10n.cardInteractiveBody,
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
            children: [
              CChip(label: l10n.cardChipRadius),
              CChip(label: l10n.cardChipContent),
              CChip(label: l10n.cardChipCompact),
              CChip(label: l10n.cardChipGrouped),
              CChip(label: l10n.cardChipGap),
            ],
          ),
        ],
      ),
    );
  }
}
