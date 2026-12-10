import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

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
      title: '列表行与状态',
      desc: '行可右键（菜单见页面级）、行内复制、骨架行、色块行、品牌图标与头像、空态',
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
                    tooltip: '复制',
                    onPressed: () =>
                        widget.toast.show('已复制到剪贴板', type: CToastType.ok),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '会议纪要：下周三评审…',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: colors.ink),
                      ),
                      Text(
                        '微信 · Pixel 9 · 3 分钟前',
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
                        'Chrome · MacBook · 12 分钟前',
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
                  ('全部', colors.brandFill),
                  ('工作', colors.info),
                  ('链接', colors.success),
                  ('收藏', colors.warning),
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
                        '备',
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
                        '没有匹配的结果',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: colors.ink2,
                        ),
                      ),
                      SizedBox(height: sp.sp1),
                      Text(
                        '试试更换关键字或清除筛选条件',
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
