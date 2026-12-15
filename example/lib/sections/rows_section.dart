import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class RowsSection extends StatefulWidget {
  const RowsSection({super.key, required this.toast});

  final CToastController toast;

  @override
  State<RowsSection> createState() => _RowsSectionState();
}

class _RowsSectionState extends State<RowsSection> {
  int _swatchSel = 0;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget panel(Widget child, {double maxWidth = 300}) => Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: EdgeInsets.all(sp.sp2),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: radii.borderMd,
      ),
      child: child,
    );

    Widget tile(Widget child) => Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: colors.surface3,
        borderRadius: radii.borderSm,
      ),
      alignment: Alignment.center,
      child: child,
    );

    return DemoSection(
      title: l10n.rowsTitle,
      desc: l10n.rowsDesc,
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          panel(
            Column(
              children: [
                CListRow(
                  ripple: true,
                  onTap: () {},
                  icon: tile(
                    Icon(Icons.chat_bubble, size: 18, color: colors.success),
                  ),
                  action: CIconButton(
                    size: CIconButtonSize.sm,
                    icon: const Icon(Icons.content_copy),
                    tooltip: l10n.commonCopy,
                    onPressed: () =>
                        widget.toast.show(l10n.toastCopied, type: CToastType.ok),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.rowsMeetingTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: colors.ink),
                      ),
                      Text(
                        l10n.rowsWechatMeta,
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                    ],
                  ),
                ),
                CListRow(
                  ripple: true,
                  onTap: () {},
                  icon: tile(
                    Icon(Icons.language, size: 18, color: colors.info),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'clipshare.coclyun.top/zh-CN…',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: colors.ink),
                      ),
                      Text(
                        l10n.rowsChromeMeta,
                        style: TextStyle(fontSize: 12, color: colors.muted),
                      ),
                    ],
                  ),
                ),
                const CListRow(
                  icon: CSkeleton(width: 32, height: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CSkeleton(width: 200, height: 12),
                      SizedBox(height: 4),
                      CSkeleton(width: 140, height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
          panel(
            Column(
              children: [
                for (final (index, spec) in [
                  (l10n.commonAll, colors.brandFill),
                  (l10n.commonWork, colors.info),
                  (l10n.commonLink, colors.success),
                  (l10n.commonFavorite, colors.warning),
                ].indexed)
                  CSwatchRow(
                    label: spec.$1,
                    color: spec.$2,
                    active: index == _swatchSel,
                    ripple: true,
                    actionBuilder: (context, active) => Icon(
                      Icons.lock,
                      size: 14,
                      color: active ? colors.brand : colors.faint,
                    ),
                    onTap: () => setState(() => _swatchSel = index),
                  ),
              ],
            ),
            maxWidth: 260,
          ),
          SizedBox(
            width: 280,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: sp.sp3,
                  runSpacing: sp.sp3,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    tile(Icon(Icons.send, size: 18, color: colors.info)),
                    tile(Icon(Icons.code, size: 18, color: colors.brand)),
                    tile(
                      Icon(
                        Icons.smart_display_outlined,
                        size: 18,
                        color: colors.danger,
                      ),
                    ),
                    tile(Icon(Icons.code, size: 18, color: colors.ink2)),
                    tile(
                      Text(
                        l10n.rowsAvatarInitial,
                        style: TextStyle(fontSize: 13, color: colors.ink2),
                      ),
                    ),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colors.brandSoft,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'K',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.brandSoftInk,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sp.sp4),
                Container(
                  width: 280,
                  padding: EdgeInsets.symmetric(
                    vertical: sp.sp10,
                    horizontal: sp.sp6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    borderRadius: radii.borderMd,
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.search_off, size: 48, color: colors.faint),
                      SizedBox(height: sp.sp2),
                      Text(
                        l10n.rowsEmptyTitle,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.ink2,
                        ),
                      ),
                      SizedBox(height: sp.sp1),
                      Text(
                        l10n.rowsEmptySub,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: colors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
