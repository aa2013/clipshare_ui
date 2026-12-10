import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'row_tile.dart';

/// 三槽列表行。
/// Three-slot list row.
class CListRow extends StatelessWidget {
  const CListRow({
    super.key,
    required this.child,
    this.icon,
    this.action,
    this.onTap,
    this.onTapDown,
    this.hoverable = false,
    this.ripple,
    this.padding,
  });

  final Widget child;
  final Widget? icon;
  final Widget? action;
  final VoidCallback? onTap;
  final GestureTapDownCallback? onTapDown;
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

    final rowContent = Row(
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
    );

    if (!interactive && !hoverable) {
      return ConstrainedBox(
        constraints: BoxConstraints(minHeight: 32 + sp.sp2 * 2),
        child: Padding(padding: resolvedPadding, child: rowContent),
      );
    }

    return CRowTile(
      radius: radii.borderMd,
      minHeight: 32 + sp.sp2 * 2,
      hoverTint: colors.stateHover,
      splashColor: enableRipple ? colors.ink.withValues(alpha: 0.12) : null,
      onTap: onTap,
      onTapDown: onTapDown,
      padding: resolvedPadding,
      child: rowContent,
    );
  }
}
