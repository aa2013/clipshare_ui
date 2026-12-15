import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class SelectionMenuSection extends StatelessWidget {
  const SelectionMenuSection({super.key, required this.toast});

  final CToastController toast;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    return DemoSection(
      title: l10n.selectionMenuTitle,
      desc: l10n.selectionMenuDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: EdgeInsets.all(sp.sp4),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: radii.borderMd,
            ),
            child: CSelectionMenu(
              actions: [
                CSelectionAction(
                  icon: Icons.content_copy,
                  label: l10n.commonCopy,
                  onPressed: () => toast.show(l10n.toastCopied, type: CToastType.ok),
                ),
                CSelectionAction(
                  icon: Icons.select_all,
                  label: l10n.commonSelectAll,
                  selectAll: true,
                  onPressed: () {},
                ),
                CSelectionAction(
                  icon: Icons.spellcheck,
                  label: l10n.selectionWordSeg,
                  onPressed: () => toast.show(l10n.toastWordSegDemo, type: CToastType.ok),
                ),
                CSelectionAction(
                  icon: Icons.share,
                  label: l10n.selectionShare,
                  onPressed: () => toast.show(l10n.toastShareDemo, type: CToastType.ok),
                ),
              ],
              child: Text(
                l10n.selectionSampleText,
                style: TextStyle(fontSize: 13, height: 1.55, color: colors.ink),
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Text(
            l10n.selectionNote,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
