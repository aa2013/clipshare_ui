import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

/// Section card mirroring the web DemoSection wrapper (CCard md: 12px pad,
/// 8px radius; head title 14/600 + desc 13 muted).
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

/// Small muted caption above demo groups (web .size-label / .demo-label).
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

/// Column wrapper used by multi-column sections (web .cols / .col).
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

/// Label + control field pair (web .field).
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

/// Two-column demo layout (web .cols: wrap with sp-6 gap).
class DemoCols extends StatelessWidget {
  const DemoCols({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return Wrap(spacing: sp.sp6, runSpacing: sp.sp4, children: children);
  }
}

/// Right-click menu shared by page-level demos; entries report via toast.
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
        label: '打开',
        icon: const Icon(Icons.open_in_new),
        onTap: () => toast.show('已打开', type: CToastType.ok),
      ),
      CMenuEntry.item(
        label: '复制',
        icon: const Icon(Icons.content_copy),
        onTap: () => toast.show('已复制到剪贴板', type: CToastType.ok),
      ),
      CMenuEntry.item(
        label: '置顶',
        icon: const Icon(Icons.push_pin),
        onTap: () => toast.show('已置顶', type: CToastType.ok),
      ),
      CMenuEntry.separator(),
      CMenuEntry.item(
        label: '删除',
        icon: const Icon(Icons.delete_outline),
        danger: true,
        onTap: () => toast.show('已删除', type: CToastType.err),
      ),
    ],
  );
}

/// Zero-padded two-digit number used in demo labels.
String two(int v) => v.toString().padLeft(2, '0');
