import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class ToastSection extends StatefulWidget {
  const ToastSection({super.key, required this.bottom, required this.top});

  final CToastController bottom;
  final CToastController top;

  @override
  State<ToastSection> createState() => _ToastSectionState();
}

class _ToastSectionState extends State<ToastSection> {
  int _toastPosition = 0;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    void fire(CToastType type, String message) {
      final host = _toastPosition == 1 ? widget.top : widget.bottom;
      host.show(message, type: type);
    }

    // 撤销条：15s 倒计时环 + 尾部撤销钮；连点同 key 顶替，旧条立即退场不叠条。
    // Undo bar: 15s countdown ring with a trailing undo; repeat taps supersede.
    void fireUndo() {
      final host = _toastPosition == 1 ? widget.top : widget.bottom;
      host.show(
        l10n.toastDeletedRows,
        type: CToastType.warn,
        duration: const Duration(seconds: 15),
        key: 'toast-undo-demo',
        actions: [CToastAction(label: l10n.toastUndo,icon: Icon(Icons.add), onTap: (ctx) => ctx.dismiss())],
      );
    }

    return DemoSection(
      title: l10n.toastTitle,
      desc: l10n.toastDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DemoCaption(l10n.toastPositionCaption),
              SizedBox(width: sp.sp3),
              CSeg.fromStrings(
                selectedIndex: _toastPosition,
                options: [
                  l10n.toastBottom,
                  l10n.toastTop,
                ],
                onChanged: (i) => setState(() => _toastPosition = i),
              ),
            ],
          ),
          SizedBox(height: sp.sp3),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            children: [
              CButton(
                label: l10n.toastSuccess,
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.ok, l10n.toastSynced),
              ),
              CButton(
                label: l10n.toastFailure,
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.err, l10n.toastSyncFail),
              ),
              CButton(
                label: l10n.toastWarn,
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.warn, l10n.toastStorageLow),
              ),
              CButton(
                label: l10n.toastInfo,
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.info, l10n.toastCopied),
              ),
              CButton(
                label: l10n.toastUndoBar,
                tone: CButtonTone.plain,
                onPressed: fireUndo,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
