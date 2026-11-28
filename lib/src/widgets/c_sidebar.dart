import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';

/// Collapsible sidebar shell (240px expanded / 64px collapsed).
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

/// Sidebar item switching between expanded and collapsed slots with tooltip support.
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
    return Tooltip(message: label, child: collapsedChild);
  }
}
