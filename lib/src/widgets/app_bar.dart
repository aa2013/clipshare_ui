import 'package:material_ui/material_ui.dart';

import '../theme/spacings.dart';
import '../theme/theme_context.dart';

/// 紧凑顶栏：返回入口、节图标、标题与尾部操作。
///
/// 实现 [PreferredSizeWidget]，可直接作为 `Scaffold.appBar` 使用。
/// Compact top bar with leading slot, section icon, title and trailing actions.
///
/// Implements [PreferredSizeWidget] so it can be used directly as
/// `Scaffold.appBar`.
class CAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// 顶栏最小高度；搜索行等紧凑栏复用同一高度。
  /// Minimum bar height, shared by other compact bars such as the search row.
  static const double minHeight = 44;

  /// 当前平台的栏高；Scaffold 与内联搜索行共享同一规格。
  /// Platform bar height shared by Scaffold and inline search rows.
  static double get toolbarHeight => CControlSizes.current.appBarHeight;

  const CAppBar({
    super.key,
    required this.title,
    this.icon,
    this.leading,
    this.showBrandLogo = true,
    this.trailing,
    this.primary = true,
  });

  final String title;
  final Widget? icon;

  /// 标题前的主操作，例如返回键。
  /// Primary action before the title, such as a back button.
  final Widget? leading;

  final bool showBrandLogo;
  final Widget? trailing;

  /// 是否自行处理顶部安全区，语义同 Material AppBar.primary。
  /// 作为 `Scaffold.appBar` 使用时保持 true；已包在 SafeArea 内的壳层传 false。
  /// Whether this bar handles the top safe area itself, mirroring AppBar.primary.
  /// Keep true inside `Scaffold.appBar`; pass false when already wrapped in SafeArea.
  final bool primary;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final material = context.cMaterial;

    // 栏高与首尾按钮使用相同的平台规格，避免触控按钮被压缩。
    // The bar and its actions share platform sizing so touch targets stay intact.
    final controls = context.cControls;
    Widget bar = Container(
      constraints: BoxConstraints(minHeight: toolbarHeight),
      padding: EdgeInsets.symmetric(horizontal: sp.sp4, vertical: sp.sp1),
      child: Row(
        children: [
          if (leading != null) ...[
            leading!,
            SizedBox(width: sp.sp2),
          ],
          Expanded(
            child: AnimatedSwitcher(
              duration: motion.micro,
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ...previousChildren,
                  ?currentChild,
                ],
              ),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.15),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Row(
                key: ValueKey(title),
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    IconTheme(
                      data: IconThemeData(size: controls.touch ? controls.iconMd : sp.iconMd, color: colors.brand),
                      child: icon!,
                    ),
                    SizedBox(width: sp.sp2),
                  ] else if (showBrandLogo) ...[
                    Container(
                      width: sp.sp5,
                      height: sp.sp5,
                      decoration: BoxDecoration(
                        gradient: colors.resolveBrandGradient(
                          useGradient: material.useGradient,
                        ),
                        borderRadius: radii.borderSm,
                      ),
                    ),
                    SizedBox(width: sp.sp2),
                  ],
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: controls.appBarTitle,
                        fontWeight: FontWeight.w600,
                        color: colors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (trailing != null) ...[SizedBox(width: sp.sp2), trailing!],
        ],
      ),
    );

    // Scaffold 以 preferredSize 加状态栏高度作为 appBarMaxHeight 上限，
    // 因此顶部安全区必须由栏自身消费，才能直接放进 Scaffold.appBar。
    // Scaffold caps appBarMaxHeight at preferredSize plus the top inset,
    // so the bar consumes that inset itself to fit Scaffold.appBar.
    if (primary) {
      bar = SafeArea(bottom: false, child: bar);
    }
    return bar;
  }
}
