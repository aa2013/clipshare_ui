import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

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
      title: '右键菜单',
      desc: '在列表行上右键打开菜单：图标项、分隔线与危险操作；点击空白处或 Esc 关闭',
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
                      '在此区域右键试试',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                    Text(
                      '菜单会出现在鼠标位置',
                      style: TextStyle(fontSize: 12, color: colors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Text(
            '菜单包含图标、分隔线与危险项；点击菜单项后会以 toast 反馈操作结果。',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
