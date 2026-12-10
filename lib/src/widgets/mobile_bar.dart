import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';

/// 移动端顶栏：标题加前后可选插槽。
/// Mobile top bar: title with optional leading and trailing slots.
class CMobileBar extends StatelessWidget {
  const CMobileBar({
    super.key,
    required this.title,
    this.icon,
    this.showBrandLogo = true,
    this.trailing,
  });

  final String title;
  final Widget? icon;
  final bool showBrandLogo;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;
    final material = context.cMaterial;

    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: EdgeInsets.symmetric(horizontal: sp.sp4, vertical: sp.sp1),
      child: Row(
        children: [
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
                      data: IconThemeData(size: sp.iconMd, color: colors.brand),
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
                        fontSize: 14,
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
  }
}
