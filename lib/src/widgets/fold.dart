import 'package:material_ui/material_ui.dart';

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
    this.fill = false,
  });

  final bool open;
  final ValueChanged<bool> onChanged;
  /// 标题内容：默认继承折叠头文字样式，可传入多行或带状态的组合组件。
  /// Title content: inherits the fold header text style by default, so multi-line
  /// or status-bearing composite widgets can be passed in.
  final Widget title;
  final Widget child;
  final Widget? icon;
  final Widget? action;
  final Widget? caretIcon;

  /// 填充父级可用高度：标题固定，内容占满剩余高度并自行滚动。
  /// 需要父级提供有界高度。
  /// Fills the parent's available height with a pinned header and a content
  /// area that owns the remaining space and scrolls itself. The parent must
  /// provide a bounded height.
  final bool fill;

  @override
  State<CFold> createState() => _CFoldState();
}

class _CFoldState extends State<CFold> with SingleTickerProviderStateMixin {
  bool _hovered = false;

  /// 填充模式的展开进度：1 为完全展开，0 为只留标题。
  /// Expansion progress in fill mode: 1 fully open, 0 header only.
  late final AnimationController _fillController;
  late Animation<double> _fillFactor;

  @override
  void initState() {
    super.initState();
    _fillController = AnimationController(
      vsync: this,
      value: widget.open ? 1 : 0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.cMotion;
    _fillController.duration = motion.trans;
    _fillFactor = _fillController.drive(CurveTween(curve: motion.ease));
  }

  @override
  void didUpdateWidget(CFold oldWidget) {
    super.didUpdateWidget(oldWidget);
    final open = widget.open;
    if (open == oldWidget.open) {
      return;
    }
    if (!widget.fill) {
      _fillController.value = open ? 1 : 0;
      return;
    }
    if (open) {
      _fillController.forward();
    } else {
      _fillController.reverse();
    }
  }

  @override
  void dispose() {
    _fillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final motion = context.cMotion;

    // 填充模式内容区保持挂载，只收缩高度，滚动位置与列表状态不丢失。
    // In fill mode the content stays mounted and only shrinks, so the scroll
    // position and list state survive collapse.
    final Widget body = widget.fill
        ? Flexible(
            child: SizeTransition(
              alignment: AlignmentDirectional.topStart,
              sizeFactor: _fillFactor,
              child: widget.child,
            ),
          )
        : AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: widget.child,
            crossFadeState: widget.open
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: motion.trans,
            sizeCurve: motion.ease,
            firstCurve: motion.ease,
            secondCurve: motion.ease,
          );

    return Column(
      mainAxisSize: widget.fill ? MainAxisSize.max : MainAxisSize.min,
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
                      child: DefaultTextStyle(
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.ink2,
                        ),
                        child: widget.title,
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
        body,
      ],
    );
  }
}
