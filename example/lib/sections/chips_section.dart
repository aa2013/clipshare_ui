import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
  int _scrollSeg = 0;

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
    final chipLabels = [
      l10n.chipsAllCount,
      l10n.chipsTextCount,
      l10n.chipsImageCount,
      l10n.chipsFileCount,
      l10n.chipsSmsCount,
    ];

    return DemoSection(
      title: l10n.chipsTitle,
      desc: l10n.chipsDesc,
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
              CChip(label: l10n.chipsTagLink),
              CChip(label: l10n.chipsTagWork),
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
                options: [
                  l10n.chipsSegAll,
                  l10n.chipsSegOnline,
                  l10n.chipsSegOffline,
                ],
                onChanged: (i) => setState(() => _seg = i),
              ),
              CSeg.fromStrings(
                selectedIndex: _tab,
                tabs: true,
                options: [
                  l10n.chipsTabHistory,
                  l10n.chipsTabRecv,
                  l10n.chipsTabSent,
                ],
                onChanged: (i) => setState(() => _tab = i),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: CSeg.fromStrings(
                  selectedIndex: _scrollSeg,
                  stretch: true,
                  options: [
                    l10n.chipsSegAll,
                    l10n.chipsTabHistory,
                    l10n.chipsTabRecv,
                    l10n.chipsTabSent,
                  ],
                  onChanged: (i) => setState(() => _scrollSeg = i),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
