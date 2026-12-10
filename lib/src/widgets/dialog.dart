import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'dialog_panel.dart';
import 'overlay.dart';

/// 居中不透明渐变对话框。
/// Centered opaque-gradient dialog.
class CDialog extends StatelessWidget {
  const CDialog({
    super.key,
    required this.open,
    required this.title,
    this.message,
    this.body,
    required this.actions,
    this.onClose,
    this.width = 400,
    this.maxHeight,
  });

  final bool open;
  final String title;
  final String? message;
  final Widget? body;
  final List<Widget> actions;
  final VoidCallback? onClose;
  final double width;
  final double? maxHeight;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    return COverlay(
      open: open,
      variant: COverlayVariant.dialog,
      onClose: onClose,
      child: CDialogPanel(
        title: title,
        message: message,
        body: body,
        actions: actions,
        maxWidth: width,
        maxHeight: maxHeight,
        padding: EdgeInsets.all(sp.sp5),
        titleGap: sp.sp2,
        bodyGap: sp.sp3,
        actionsGap: sp.sp4,
      ),
    );
  }
}
