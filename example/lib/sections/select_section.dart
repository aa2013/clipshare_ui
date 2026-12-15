import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class SelectSection extends StatefulWidget {
  const SelectSection({super.key, required this.toast});

  final CToastController toast;

  @override
  State<SelectSection> createState() => _SelectSectionState();
}

class _SelectSectionState extends State<SelectSection> {
  String? _category = 'all';
  String? _status = 'synced';
  String? _longSelect = 'l0';

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    void announce(String label) =>
        widget.toast.show(l10n.commonCurrentSelection(label), type: CToastType.ok);

    return DemoSection(
      title: l10n.selectTitle,
      desc: l10n.selectDesc,
      child: DemoCols(
        children: [
          DemoCol(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              DemoField(
                l10n.selectCategoryLabel,
                CSelect<String>(
                  value: _category,
                  placeholder: l10n.selectChooseCategory,
                  options: [
                    CSelectOption(
                      value: 'all',
                      label: l10n.selectAllContent,
                      icon: Icon(Icons.sort),
                    ),
                    CSelectOption(
                      value: 'text',
                      label: l10n.commonText,
                      icon: Icon(Icons.text_snippet),
                    ),
                    CSelectOption(
                      value: 'image',
                      label: l10n.commonImage,
                      icon: Icon(Icons.image_outlined),
                    ),
                    CSelectOption(
                      value: 'file',
                      label: l10n.commonFile,
                      icon: Icon(Icons.folder_outlined),
                    ),
                    CSelectOption(
                      value: 'sms',
                      label: l10n.commonSms,
                      icon: Icon(Icons.sms_outlined),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() => _category = v);
                    final label = switch (v) {
                      'all' => l10n.selectAllContent,
                      'text' => l10n.commonText,
                      'image' => l10n.commonImage,
                      'file' => l10n.commonFile,
                      _ => l10n.commonSms,
                    };
                    announce(label);
                  },
                ),
              ),
              DemoField(
                l10n.selectSourceDeviceDisabled,
                CSelect<String>(
                  value: null,
                  placeholder: l10n.selectAllDevices,
                  disabled: true,
                  options: [
                    CSelectOption(value: 'd1', label: 'Pixel 9'),
                    CSelectOption(value: 'd2', label: l10n.deviceKiteMacbook),
                    CSelectOption(value: 'd3', label: l10n.deviceWorkstation),
                    CSelectOption(value: 'd4', label: 'iPad Air'),
                    CSelectOption(
                      value: 'd5',
                      label: l10n.deviceOldPadUnpaired,
                      disabled: true,
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ),
              DemoField(
                l10n.selectNoOptions,
                CSelect<String>(
                  value: null,
                  placeholder: l10n.selectChooseCategory,
                  emptyText: l10n.selectNoOptions,
                  options: [],
                  onChanged: (_) {},
                ),
              ),
              DemoField(
                l10n.selectLongList,
                CSelect<String>(
                  value: _longSelect,
                  placeholder: l10n.selectChooseCategory,
                  options: [
                    for (var i = 0; i < 24; i++)
                      CSelectOption(value: 'l$i', label: l10n.selectOption(two(i + 1))),
                  ],
                  onChanged: (v) {
                    setState(() => _longSelect = v);
                    announce(l10n.selectOption(two(int.parse(v.substring(1)))));
                  },
                ),
              ),
            ],
          ),
          DemoCol(
            maxWidth: 300,
            gap: sp.sp3,
            children: [
              DemoField(
                l10n.selectChooseDevice,
                CSelect<String>(
                  value: 'd1',
                  placeholder: l10n.selectAllDevices,
                  options: [
                    CSelectOption(value: 'd1', label: 'Pixel 9'),
                    CSelectOption(value: 'd2', label: l10n.deviceKiteMacbook),
                    CSelectOption(value: 'd3', label: l10n.deviceWorkstation),
                    CSelectOption(value: 'd4', label: 'iPad Air'),
                    CSelectOption(
                      value: 'd5',
                      label: l10n.deviceOldPadUnpaired,
                      disabled: true,
                    ),
                  ],
                  onChanged: (v) {
                    final label = switch (v) {
                      'd1' => 'Pixel 9',
                      'd2' => l10n.deviceKiteMacbook,
                      'd3' => l10n.deviceWorkstation,
                      'd4' => 'iPad Air',
                      _ => l10n.deviceOldPadUnpaired,
                    };
                    announce(label);
                  },
                ),
              ),
              DemoField(
                l10n.selectSyncStatus,
                CSelect<String>(
                  value: _status,
                  placeholder: l10n.selectChooseCategory,
                  options: [
                    CSelectOption(value: 'all', label: l10n.selectAllStatus),
                    CSelectOption(value: 'synced', label: l10n.selectSynced),
                    CSelectOption(value: 'pending', label: l10n.selectPending),
                    CSelectOption(value: 'failed', label: l10n.selectFailed),
                  ],
                  onChanged: (v) {
                    setState(() => _status = v);
                    final label = switch (v) {
                      'all' => l10n.selectAllStatus,
                      'synced' => l10n.selectSynced,
                      'pending' => l10n.selectPending,
                      _ => l10n.selectFailed,
                    };
                    announce(label);
                  },
                ),
              ),
              Text(
                l10n.selectNote,
                style: TextStyle(fontSize: 12, color: context.appColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
