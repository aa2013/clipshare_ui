import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'tooltip.dart';

/// 可折叠侧栏外壳。
/// Collapsible sidebar shell.
class CSidebar extends StatelessWidget {
  const CSidebar({
    super.key,
    required this.collapsed,
    required this.body,
    this.brand,
    this.footer,
    this.expandedWidth = 240,
    this.collapsedWidth = 64,
    this.padding = EdgeInsets.zero,
    this.backgroundColor,
    this.bodyScrollable = true,
  });

  final bool collapsed;
  final Widget body;
  final Widget? brand;
  final Widget? footer;
  final double expandedWidth;
  final double collapsedWidth;

  /// 中段是否由侧栏整体滚动；关闭时 body 占满中段高度，自行安排滚动区域。
  /// Whether the middle section scrolls as a whole; when disabled the body
  /// fills the middle height and owns its own scrolling.
  final bool bodyScrollable;

  /// 内容内边距。
  /// Content padding.
  final EdgeInsetsGeometry padding;

  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final motion = context.cMotion;
    final width = collapsed ? collapsedWidth : expandedWidth;
    final targetContentWidth = (width - padding.horizontal).clamp(0.0, width);

    return AnimatedContainer(
      duration: motion.transLg,
      curve: motion.ease,
      width: width,
      color: backgroundColor,
      child: Padding(
        padding: padding,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // 展开时按目标宽度布局，避免内容被过渡中的窄宽度挤压；
            // 收起时跟随当前动画宽度，让收起过程可见。
            // Expanding lays out at the target width so the narrow transition
            // cannot squeeze the content; collapsing follows the current width
            // so the shrink stays visible.
            final currentWidth = constraints.maxWidth;
            final contentWidth = targetContentWidth >= currentWidth
                ? targetContentWidth
                : currentWidth;
            return ClipRect(
              child: OverflowBox(
                alignment: Alignment.centerLeft,
                minWidth: contentWidth,
                maxWidth: contentWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ?brand,
                    // 整体滚动时 body 随内容伸展；关闭后 body 直接占满中段，
                    // 由内容自己决定哪一块滚动（如快捷栏标题固定、条目区滚）。
                    // When scrolling as a whole the body grows with its content;
                    // otherwise it fills the middle and decides its own scroll
                    // regions (e.g. a pinned header with a scrolling list).
                    Expanded(
                      child: bodyScrollable
                          ? SingleChildScrollView(child: body)
                          : body,
                    ),
                    ?footer,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 侧栏项，折叠时切换为收起态插槽。
/// Sidebar item switching between expanded and collapsed slots.
class CSidebarItem extends StatelessWidget {
  const CSidebarItem({
    super.key,
    required this.collapsed,
    required this.label,
    required this.expanded,
    required this.collapsedChild,
  });

  final bool collapsed;
  final String label;
  final Widget expanded;
  final Widget collapsedChild;

  @override
  Widget build(BuildContext context) {
    if (!collapsed) return expanded;
    return CTooltip(
      message: label,
      placement: CTooltipPlacement.right,
      child: collapsedChild,
    );
  }
}
