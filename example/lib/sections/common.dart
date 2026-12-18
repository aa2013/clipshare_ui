import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// 演示分区卡片。
/// Demo section card.
class DemoSection extends StatelessWidget {
  const DemoSection({super.key, this.title, this.desc, required this.child});

  final String? title;
  final String? desc;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final sp = context.cSpacings;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(sp.sp3),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: context.cRadii.borderMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(
              title!,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.ink,
              ),
            ),
          if (desc != null) ...[
            SizedBox(height: sp.sp1),
            Text(desc!, style: TextStyle(fontSize: 13, color: colors.muted)),
          ],
          if (title != null) SizedBox(height: sp.sp4),
          child,
        ],
      ),
    );
  }
}

/// 演示组的浅色小标题。
/// Small muted caption above demo groups.
class DemoCaption extends StatelessWidget {
  const DemoCaption(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 12, color: context.appColors.muted),
    );
  }
}

/// 多列分区中的单列容器。
/// Column wrapper for multi-column sections.
class DemoCol extends StatelessWidget {
  const DemoCol({
    super.key,
    required this.children,
    this.maxWidth = 300,
    this.gap = 8,
  });

  final List<Widget> children;
  final double maxWidth;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// 标签加控件的字段对。
/// Label and control field pair.
class DemoField extends StatelessWidget {
  const DemoField(this.label, this.child, {super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.appColors.muted),
        ),
        SizedBox(height: sp.sp1),
        child,
      ],
    );
  }
}

/// 多列演示布局。
/// Multi-column demo layout.
class DemoCols extends StatelessWidget {
  const DemoCols({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return Wrap(spacing: sp.sp6, runSpacing: sp.sp4, children: children);
  }
}

/// 页面演示共用的右键菜单。
/// Right-click menu shared by page demos.
void showPageMenu(
  BuildContext context,
  Offset position,
  CToastController toast,
) {
  CContextMenuPanel.show(
    context,
    globalPosition: position,
    entries: [
      CMenuEntry.item(
        label: l10n.commonOpen,
        icon: const Icon(Icons.open_in_new),
        onTap: () => toast.show(l10n.toastOpened, type: CToastType.ok),
      ),
      CMenuEntry.item(
        label: l10n.commonCopy,
        icon: const Icon(Icons.content_copy),
        onTap: () => toast.show(l10n.toastCopied, type: CToastType.ok),
      ),
      CMenuEntry.item(
        label: l10n.commonExport,
        icon: const Icon(Icons.file_download_outlined),
        children: [
          CMenuEntry.item(
            label: l10n.commonExportJson,
            icon: const Icon(Icons.data_object),
            onTap: () => toast.show(l10n.toastCopied, type: CToastType.ok),
          ),
          CMenuEntry.item(
            label: l10n.commonExportText,
            icon: const Icon(Icons.text_snippet_outlined),
            onTap: () => toast.show(l10n.toastCopied, type: CToastType.ok),
          ),
          CMenuEntry.separator(),
          CMenuEntry.item(
            label: l10n.commonDisabledAction,
            icon: const Icon(Icons.lock_outline),
            enabled: false,
          ),
        ],
      ),
      CMenuEntry.item(
        label: l10n.commonPin,
        icon: const Icon(Icons.push_pin),
        onTap: () => toast.show(l10n.toastPinned, type: CToastType.ok),
      ),
      CMenuEntry.separator(),
      CMenuEntry.item(
        label: l10n.commonDelete,
        icon: const Icon(Icons.delete_outline),
        danger: true,
        onTap: () => toast.show(l10n.toastDeleted, type: CToastType.err),
      ),
    ],
  );
}

/// 两位数补零。
/// Zero-padded two-digit number.
String two(int v) => v.toString().padLeft(2, '0');
