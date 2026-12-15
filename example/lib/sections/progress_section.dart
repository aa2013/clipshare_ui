import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
      title: l10n.progressTitle,
      desc: l10n.progressDesc,
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          group(l10n.progressChipCaption, [
            CSyncChip(
              done: 52,
              total: 140,
              percent: 37,
              onTap: () =>
                  toast.show(l10n.progressChipDemo, type: CToastType.ok),
            ),
            CSyncChip(
              done: 140,
              total: 140,
              percent: 100,
              onTap: () =>
                  toast.show(l10n.progressChipDemo, type: CToastType.ok),
            ),
          ]),
          group(l10n.progressInlineCaption, [
            CProgressStatus(
              percent: 37,
              label: l10n.progressSyncing,
              value: const Text('52/140'),
            ),
            CProgressStatus(percent: 100, doneLabel: l10n.progressSyncDone),
          ]),
          group(l10n.progressDeviceRowCaption, [
            CProgressStatus(percent: 37, size: 16, value: Text('52/140')),
            CProgressStatus(percent: 100, size: 16, doneLabel: l10n.progressSyncDone),
          ]),
          group(l10n.progressFileCaption, [
            CProgressStatus(
              percent: 62,
              label: l10n.progressFileTransfer,
              value: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('·', style: TextStyle(color: context.appColors.faint)),
                  const SizedBox(width: 4),
                  const Text('3.2 MB/s'),
                ],
              ),
            ),
            CProgressStatus(
              percent: 100,
              complete: true,
              doneLabel: l10n.progressTransferDone,
            ),
          ]),
        ],
      ),
    );
  }
}
