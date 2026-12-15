import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class ContextMenuSection extends StatelessWidget {
  const ContextMenuSection({super.key, required this.toast});

  final CToastController toast;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    return DemoSection(
      title: l10n.contextMenuTitle,
      desc: l10n.contextMenuDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: EdgeInsets.all(sp.sp2),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: radii.borderMd,
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onSecondaryTapDown: (details) =>
                  showPageMenu(context, details.globalPosition, toast),
              child: CListRow(
                ripple: true,
                onTap: () {},
                icon: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colors.success.withValues(alpha: 0.14),
                    borderRadius: radii.borderSm,
                  ),
                  child: Icon(
                    Icons.chat_bubble,
                    size: 18,
                    color: colors.success,
                  ),
                ),
                action: Icon(
                  Icons.more_horiz,
                  size: sp.iconSm,
                  color: colors.muted,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.contextMenuRowTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                    Text(
                      l10n.contextMenuRowSub,
                      style: TextStyle(fontSize: 12, color: colors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Text(
            l10n.contextMenuNote,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
