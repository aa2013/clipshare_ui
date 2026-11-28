import 'package:flutter/material.dart';

import 'c_button.dart';
import 'c_dialog.dart';

/// Confirmation dialog built on CDialog with Cancel / Confirm actions.
class CConfirmDialog extends StatelessWidget {
  const CConfirmDialog({
    super.key,
    required this.open,
    required this.title,
    this.message,
    this.cancelText = 'Cancel',
    this.confirmText = 'Confirm',
    this.danger = false,
    required this.onCancel,
    required this.onConfirm,
  });

  final bool open;
  final String title;
  final String? message;
  final String cancelText;
  final String confirmText;
  final bool danger;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return CDialog(
      open: open,
      title: title,
      message: message,
      onClose: onCancel,
      actions: [
        CButton(
          label: cancelText,
          tone: CButtonTone.plain,
          onPressed: onCancel,
        ),
        CButton(
          label: confirmText,
          tone: danger ? CButtonTone.danger : CButtonTone.brand,
          onPressed: onConfirm,
        ),
      ],
    );
  }
}
