import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// 可折叠区块。
/// Collapsible section.
class CFold extends StatefulWidget {
  const CFold({
    super.key,
    required this.open,
    required this.onChanged,
    required this.title,
    required this.child,
    this.icon,
    this.action,
    this.caretIcon,
  });

  final bool open;
  final ValueChanged<bool> onChanged;
  final String title;
  final Widget child;
  final Widget? icon;
  final Widget? action;
  final Widget? caretIcon;

  @override
  State<CFold> createState() => _CFoldState();
}

class _CFoldState extends State<CFold> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedContainer(
          duration: motion.micro,
          curve: motion.ease,
          constraints: const BoxConstraints(minHeight: 36),
          decoration: BoxDecoration(
            color: _hovered
                ? colors.stateHover
                : colors.stateHover.withValues(alpha: 0),
            borderRadius: radii.borderMd,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radii.borderMd,
              splashColor: colors.ink.withValues(alpha: 0.12),
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              onHover: (value) { if (mounted) setState(() => _hovered = value); },
              onTap: () => widget.onChanged(!widget.open),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: sp.sp2),
                child: Row(
                  children: [
                    if (widget.icon != null) ...[
                      IconTheme(
                        data: IconThemeData(
                          size: sp.iconSm,
                          color: colors.brand,
                        ),
                        child: widget.icon!,
                      ),
                      SizedBox(width: sp.sp2),
                    ],
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.ink2,
                        ),
                      ),
                    ),
                    if (widget.action != null) ...[
                      SizedBox(width: sp.sp2),
                      widget.action!,
                    ],
                    SizedBox(width: sp.sp1),
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: Center(
                        child: AnimatedRotation(
                          turns: widget.open ? 0.0 : -0.25,
                          duration: motion.microLg,
                          curve: motion.ease,
                          child: IconTheme(
                            data: IconThemeData(
                              size: sp.iconSm,
                              color: colors.muted,
                            ),
                            child:
                                widget.caretIcon ??
                                const Icon(Icons.keyboard_arrow_down),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox(width: double.infinity, height: 0),
          secondChild: widget.child,
          crossFadeState: widget.open
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: motion.trans,
          sizeCurve: motion.ease,
          firstCurve: motion.ease,
          secondCurve: motion.ease,
        ),
      ],
    );
  }
}
