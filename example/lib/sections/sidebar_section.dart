import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class SidebarSection extends StatelessWidget {
  const SidebarSection({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    return DemoSection(
      title: '侧栏',
      desc:
          '可折叠侧栏壳：只负责 240 ↔ 64 的宽度过渡与状态下发，'
          '每个条目用 collapsed / expanded 两套插槽自定义 UI；折叠态 hover 在右侧浮出毛玻璃标签',
      child: Wrap(
        spacing: sp.sp8,
        runSpacing: sp.sp4,
        children: const [
          _SidebarDemo(initiallyCollapsed: false),
          _SidebarDemo(initiallyCollapsed: true),
        ],
      ),
    );
  }
}

class _SidebarDemo extends StatefulWidget {
  const _SidebarDemo({required this.initiallyCollapsed});

  final bool initiallyCollapsed;

  @override
  State<_SidebarDemo> createState() => _SidebarDemoState();
}

class _SidebarDemoState extends State<_SidebarDemo> {
  late bool _collapsed = widget.initiallyCollapsed;
  late String _active = widget.initiallyCollapsed ? 'devices' : 'history';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final material = context.cMaterial;

    Widget railButton(IconData icon, String key, String tip) => Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radii.borderMd,
        hoverColor: colors.stateHover,
        onTap: () => setState(() => _active = key),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _active == key ? colors.brandSoft : Colors.transparent,
            borderRadius: radii.borderMd,
          ),
          child: Icon(
            icon,
            size: sp.iconMd,
            color: _active == key ? colors.brandSoftInk : colors.ink2,
          ),
        ),
      ),
    );

    Widget navButton(IconData icon, String label, String key) => Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: radii.borderMd,
        hoverColor: colors.stateHover,
        onTap: () => setState(() => _active = key),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: EdgeInsets.symmetric(horizontal: sp.sp2),
          decoration: BoxDecoration(
            color: _active == key ? colors.brandSoft : Colors.transparent,
            borderRadius: radii.borderMd,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: sp.iconMd,
                color: _active == key ? colors.brandSoftInk : colors.ink2,
              ),
              SizedBox(width: sp.sp2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: _active == key
                      ? FontWeight.w500
                      : FontWeight.w400,
                  color: _active == key ? colors.brandSoftInk : colors.ink2,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    Widget brandHeader(bool collapsed) {
      if (collapsed) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: radii.borderMd,
              onTap: () => setState(() => _collapsed = false),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.menu, size: sp.iconMd, color: colors.ink2),
              ),
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                gradient: colors.resolveBrandGradient(
                  useGradient: material.resolveGradient(null),
                ),
                borderRadius: radii.borderSm,
              ),
            ),
            SizedBox(width: sp.sp2),
            Text(
              'ClipShare',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.ink,
              ),
            ),
            const Spacer(),
            CIconButton(
              size: CIconButtonSize.sm,
              icon: const Icon(Icons.chevron_left),
              tooltip: '折叠侧栏',
              onPressed: () => setState(() => _collapsed = true),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DemoCaption(_collapsed ? '折叠态' : '展开态'),
        SizedBox(height: sp.sp2),
        SizedBox(
          height: 340,
          child: CSidebar(
            collapsed: _collapsed,
            brand: Padding(
              padding: EdgeInsets.symmetric(vertical: sp.sp1),
              child: brandHeader(_collapsed),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _collapsed
                    ? railButton(Icons.history, 'history', '历史')
                    : navButton(Icons.history, '历史', 'history'),
                const SizedBox(height: 2),
                _collapsed
                    ? railButton(Icons.devices, 'devices', '设备')
                    : navButton(Icons.devices, '设备', 'devices'),
                const SizedBox(height: 2),
                _collapsed
                    ? railButton(Icons.rule, 'rules', '规则')
                    : navButton(Icons.rule, '规则', 'rules'),
              ],
            ),
            footer: Padding(
              padding: EdgeInsets.only(bottom: sp.sp2),
              child: _collapsed
                  ? railButton(Icons.settings, 'settings', '设置')
                  : navButton(Icons.settings, '设置', 'settings'),
            ),
          ),
        ),
      ],
    );
  }
}
