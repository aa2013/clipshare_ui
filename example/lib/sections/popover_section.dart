import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class PopoverSection extends StatefulWidget {
  const PopoverSection({super.key, required this.toast});

  final CToastController toast;

  @override
  State<PopoverSection> createState() => _PopoverSectionState();
}

class _PopoverSectionState extends State<PopoverSection> {
  String _kind = 'all';

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget menuRow({
      IconData? icon,
      required String label,
      bool danger = false,
      VoidCallback? onTap,
    }) {
      final fg = danger ? colors.danger : colors.ink;
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radii.borderSm,
          onTap: onTap,
          child: Container(
            height: 32,
            padding: EdgeInsets.symmetric(horizontal: sp.sp2),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: sp.iconSm,
                    color: danger ? colors.danger : colors.ink2,
                  ),
                  SizedBox(width: sp.sp3),
                ],
                Text(label, style: TextStyle(fontSize: 13, color: fg)),
              ],
            ),
          ),
        ),
      );
    }

    Widget demo(String label, Widget trigger) => SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DemoCaption(label),
          SizedBox(height: sp.sp2),
          trigger,
        ],
      ),
    );

    return DemoSection(
      title: l10n.popoverTitle,
      desc: l10n.popoverDesc,
      child: Wrap(
        spacing: sp.sp8,
        runSpacing: sp.sp4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          demo(
            l10n.popoverStartAlign,
            CPopover(
              triggerBuilder: (context, open, toggle) => CIconButton(
                size: CIconButtonSize.sm,
                icon: const Icon(Icons.more_horiz),
                tooltip: l10n.buttonsMore,
                onPressed: toggle,
              ),
              contentBuilder: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  menuRow(
                    icon: Icons.open_in_new,
                    label: l10n.commonOpen,
                    onTap: () {
                      close();
                      widget.toast.show(l10n.toastOpened, type: CToastType.ok);
                    },
                  ),
                  menuRow(
                    icon: Icons.content_copy,
                    label: l10n.commonCopy,
                    onTap: () {
                      close();
                      widget.toast.show(l10n.toastCopied, type: CToastType.ok);
                    },
                  ),
                  menuRow(
                    icon: Icons.push_pin,
                    label: l10n.commonPin,
                    onTap: () {
                      close();
                      widget.toast.show(l10n.toastPinned, type: CToastType.ok);
                    },
                  ),
                  Container(
                    height: 1,
                    margin: EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: sp.sp2,
                    ),
                    color: colors.line,
                  ),
                  menuRow(
                    icon: Icons.delete_outline,
                    label: l10n.commonDelete,
                    danger: true,
                    onTap: () {
                      close();
                      widget.toast.show(l10n.toastDeleted, type: CToastType.err);
                    },
                  ),
                ],
              ),
            ),
          ),
          demo(
            l10n.popoverEndAlign,
            CPopover(
              alignEnd: true,
              triggerBuilder: (context, open, toggle) {
                final kindLabel = switch (_kind) {
                  'all' => l10n.commonAll,
                  'text' => l10n.commonText,
                  'image' => l10n.commonImage,
                  _ => l10n.commonFile,
                };
                return CChip(
                  leading: const Icon(Icons.filter_alt, size: 16),
                  label: kindLabel,
                  onTap: toggle,
                );
              },
              contentBuilder: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final option in [
                    ('all', l10n.commonAll, Icons.sort),
                    ('text', l10n.commonText, Icons.text_snippet),
                    ('image', l10n.commonImage, Icons.image_outlined),
                    ('file', l10n.commonFile, Icons.folder_outlined),
                  ])
                    _selectableMenuRow(
                      icon: option.$3,
                      label: option.$2,
                      selected: _kind == option.$1,
                      onTap: () {
                        setState(() => _kind = option.$1);
                        close();
                        widget.toast.show(
                          l10n.commonCurrentCategory(option.$2),
                          type: CToastType.ok,
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectableMenuRow({
    IconData? icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final fg = selected ? colors.brand : colors.ink;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radii.borderSm,
        onTap: onTap,
        child: SizedBox(
          height: 32,
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              if (selected)
                Positioned(
                  left: sp.sp1,
                  child: Container(
                    width: 3,
                    height: 16,
                    decoration: BoxDecoration(
                      color: colors.brandFill,
                      borderRadius: radii.borderFull,
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(left: sp.sp4, right: sp.sp2),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: sp.iconSm, color: fg),
                      SizedBox(width: sp.sp3),
                    ],
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w500
                            : FontWeight.w400,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
