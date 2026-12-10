import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class MobileNavSection extends StatefulWidget {
  const MobileNavSection({super.key});

  @override
  State<MobileNavSection> createState() => _MobileNavSectionState();
}

class _MobileNavSectionState extends State<MobileNavSection> {
  int _navIndex = 0;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    return DemoSection(
      title: '移动端导航',
      desc:
          '小屏底部的毛玻璃悬浮导航：滑动选中胶囊 350ms，图标 + 文字；'
          '小屏壳内的完整用法见布局页',
      child: Container(
        constraints: const BoxConstraints(maxWidth: 384),
        height: 160,
        decoration: BoxDecoration(
          color: colors.bg,
          borderRadius: radii.borderLg,
        ),
        child: Stack(
          children: [
            Positioned(
              left: sp.sp4,
              right: sp.sp4,
              bottom: sp.sp4,
              child: CBottomNav(
                selectedIndex: _navIndex,
                onChanged: (i) => setState(() => _navIndex = i),
                items: const [
                  CBottomNavItem(icon: Icon(Icons.history), label: '历史'),
                  CBottomNavItem(icon: Icon(Icons.devices), label: '设备'),
                  CBottomNavItem(icon: Icon(Icons.swap_vert), label: '传输'),
                  CBottomNavItem(icon: Icon(Icons.settings), label: '设置'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
