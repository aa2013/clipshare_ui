import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
      title: l10n.mobileNavTitle,
      desc: l10n.mobileNavDesc,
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
                items: [
                  CBottomNavItem(icon: Icon(Icons.history), label: l10n.commonHistory),
                  CBottomNavItem(icon: Icon(Icons.devices), label: l10n.commonDevices),
                  CBottomNavItem(icon: Icon(Icons.swap_vert), label: l10n.commonTransfer),
                  CBottomNavItem(icon: Icon(Icons.settings), label: l10n.commonSettings),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
