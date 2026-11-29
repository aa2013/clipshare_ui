import 'package:flutter/material.dart';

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
    this.backgroundColor,
  });

  final bool collapsed;
  final Widget body;
  final Widget? brand;
  final Widget? footer;
  final double expandedWidth;
  final double collapsedWidth;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final motion = context.cMotion;
    final width = collapsed ? collapsedWidth : expandedWidth;

    return AnimatedContainer(
      duration: motion.transLg,
      curve: motion.ease,
      width: width,
      color: backgroundColor,
      child: ClipRect(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?brand,
            Expanded(child: SingleChildScrollView(child: body)),
            ?footer,
          ],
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
