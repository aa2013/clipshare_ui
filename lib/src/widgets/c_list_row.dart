import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Three-slot list row (leading icon, main content, trailing action).
class CListRow extends StatelessWidget {
  const CListRow({
    super.key,
    required this.child,
    this.icon,
    this.action,
    this.onTap,
    this.hoverable = false,
    this.ripple,
    this.padding,
  });

  final Widget child;
  final Widget? icon;
  final Widget? action;
  final VoidCallback? onTap;
  final bool hoverable;
  final bool? ripple;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;

    final interactive = onTap != null;
    final enableRipple = ripple ?? interactive;
    final resolvedPadding =
        padding ?? EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp2);

    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: 32 + sp.sp2 * 2),
      child: Padding(
        padding: resolvedPadding,
        child: Row(
          children: [
            if (icon != null) ...[
              SizedBox(
                width: 32,
                height: 32,
                child: Center(
                  child: IconTheme(
                    data: IconThemeData(size: sp.iconMd, color: colors.ink2),
                    child: icon!,
                  ),
                ),
              ),
              SizedBox(width: sp.sp3),
            ],
            Expanded(child: child),
            if (action != null) ...[
              SizedBox(width: sp.sp3),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                child: Align(alignment: Alignment.centerRight, child: action!),
              ),
            ],
          ],
        ),
      ),
    );

    if (!interactive && !hoverable) {
      return row;
    }

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: radii.borderLg,
        splashFactory: enableRipple
            ? InkRipple.splashFactory
            : NoSplash.splashFactory,
        splashColor: enableRipple
            ? colors.ink.withValues(alpha: 0.12)
            : Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: (interactive || hoverable)
            ? colors.stateHover
            : Colors.transparent,
        onTap: onTap,
        child: row,
      ),
    );
  }
}
