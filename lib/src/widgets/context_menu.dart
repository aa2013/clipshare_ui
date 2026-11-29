import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'glass_surface.dart';
import 'row_tile.dart';

/// Entry in a CContextMenu (action item or divider).
class CMenuEntry {
  const CMenuEntry.item({
    required this.label,
    this.icon,
    this.danger = false,
    this.onTap,
  }) : isSeparator = false;

  const CMenuEntry.separator()
    : isSeparator = true,
      label = '',
      icon = null,
      danger = false,
      onTap = null;

  final bool isSeparator;
  final String label;
  final Widget? icon;
  final bool danger;
  final VoidCallback? onTap;
}

/// Glass context menu helper & panel widget.
class CContextMenuPanel extends StatelessWidget {
  const CContextMenuPanel({
    super.key,
    required this.entries,
    required this.onDismiss,
    this.minWidth = 180,
  });

  final List<CMenuEntry> entries;
  final VoidCallback onDismiss;
  final double minWidth;

  static Future<void> show(
    BuildContext context, {
    required Offset globalPosition,
    required List<CMenuEntry> entries,
  }) async {
    final overlay = Overlay.of(context);
    final panelKey = GlobalKey();
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (ctx) {
        final size = MediaQuery.sizeOf(ctx);
        final panelBox =
            panelKey.currentContext?.findRenderObject() as RenderBox?;
        final panelSize = panelBox != null && panelBox.hasSize
            ? panelBox.size
            : const Size(180, 240);
        final left = globalPosition.dx.clamp(
          4.0,
          (size.width - panelSize.width - 4).clamp(4.0, size.width),
        );
        final top = globalPosition.dy.clamp(
          4.0,
          (size.height - panelSize.height - 4).clamp(4.0, size.height),
        );
        return Stack(
          // Menu shadow may extend past the overlay bounds near screen edges.
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => entry.remove(),
              ),
            ),
            Positioned(
              left: left,
              top: top,
              child: Material(
                type: MaterialType.transparency,
                child: CContextMenuPanel(
                  key: panelKey,
                  entries: entries,
                  onDismiss: () => entry.remove(),
                ),
              ),
            ),
          ],
        );
      },
    );
    overlay.insert(entry);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (entry.mounted) entry.markNeedsBuild();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;

    final maxWidth = (MediaQuery.sizeOf(context).width - 8).clamp(
      0.0,
      double.infinity,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth.clamp(0.0, maxWidth),
        maxWidth: maxWidth,
      ),
      child: IntrinsicWidth(
        child: CGlassSurface(
          borderRadius: radii.borderMd,
          boxShadow: shadows.pop,
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entry in entries)
                if (entry.isSeparator)
                  Container(
                    height: 1,
                    margin: EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: sp.sp2,
                    ),
                    color: colors.line,
                  )
                else
                  _MenuItemTile(
                    entry: entry,
                    onTap: () {
                      onDismiss();
                      entry.onTap?.call();
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItemTile extends StatelessWidget {
  const _MenuItemTile({required this.entry, required this.onTap});

  final CMenuEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final danger = entry.danger;

    final fg = danger ? colors.danger : colors.ink;
    final iconColor = danger ? colors.danger : colors.ink2;

    return CRowTile(
      height: 32,
      radius: radii.borderSm,
      hoverTint: danger ? colors.dangerSoft : colors.stateHover,
      splashColor: fg.withValues(alpha: 0.14),
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: sp.sp2),
      child: Row(
        children: [
          if (entry.icon != null) ...[
            IconTheme(
              data: IconThemeData(size: sp.iconSm, color: iconColor),
              child: entry.icon!,
            ),
            SizedBox(width: sp.sp3),
          ],
          Expanded(
            child: Text(
              entry.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
