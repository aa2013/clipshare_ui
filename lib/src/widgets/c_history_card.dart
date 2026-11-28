import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_card.dart';
import 'c_chip.dart';
import 'c_icon_button.dart';

/// Content kind for CHistoryCard.
enum CHistoryKind { text, image, file, sms }

/// Fixed-height (92px) glass clipboard history card.
class CHistoryCard extends StatelessWidget {
  const CHistoryCard({
    super.key,
    required this.kind,
    required this.text,
    required this.device,
    required this.time,
    required this.size,
    this.rawText,
    this.showRaw = false,
    this.sourceIcon,
    this.tags = const [],
    this.pinned = false,
    this.unsynced = false,
    this.selectable = false,
    this.selected = false,
    this.onTap,
    this.onLongPress,
    this.onCopy,
    this.onToggleRaw,
    this.onSecondaryTapDown,
    this.imagePreview,
  });

  final CHistoryKind kind;
  final String text;
  final String? rawText;
  final bool showRaw;
  final String device;
  final String time;
  final String size;
  final Widget? sourceIcon;
  final List<String> tags;
  final bool pinned;
  final bool unsynced;
  final bool selectable;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onCopy;
  final VoidCallback? onToggleRaw;
  final GestureTapDownCallback? onSecondaryTapDown;
  final Widget? imagePreview;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final material = context.cMaterial;

    final display = (showRaw && rawText != null) ? rawText! : text;
    final cardColor = (selectable && selected)
        ? colors.brandSoft.withValues(alpha: 0.55)
        : null;

    return SizedBox(
      height: 92,
      child: CCard(
        padding: CCardPadding.sm,
        tone: CCardTone.glass,
        color: cardColor,
        ripple: true,
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTapDown: onSecondaryTapDown,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconTheme(
                  data: IconThemeData(
                    size: 14,
                    color: sourceIcon != null ? colors.ink : colors.faint,
                  ),
                  child: sourceIcon ?? const Icon(Icons.content_paste),
                ),
                if (pinned) ...[
                  SizedBox(width: sp.sp2),
                  Icon(Icons.push_pin, size: 12, color: colors.brand),
                ],
                if (tags.isNotEmpty) ...[
                  SizedBox(width: sp.sp2),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < tags.length; i++) ...[
                            if (i > 0) SizedBox(width: sp.sp1),
                            CChip(
                              label: '#${tags[i]}',
                              backgroundColor: colors.brandSoftNav,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ] else
                  const Spacer(),
                if (selectable)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: selected
                          ? colors.brandFill
                          : colors.ink.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: selected
                        ? Icon(Icons.check, size: 14, color: colors.onBrand)
                        : null,
                  )
                else ...[
                  if (onToggleRaw != null)
                    CIconButton(
                      size: CIconButtonSize.sm,
                      icon: Icon(showRaw ? Icons.notes : Icons.code),
                      onPressed: onToggleRaw,
                    ),
                  if (onCopy != null)
                    CIconButton(
                      size: CIconButtonSize.sm,
                      icon: const Icon(Icons.content_copy),
                      onPressed: onCopy,
                    ),
                ],
              ],
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: switch (kind) {
                  CHistoryKind.image =>
                    imagePreview ??
                        Container(
                          width: 72,
                          height: 34,
                          decoration: BoxDecoration(
                            gradient: colors.resolveBrandGradient(
                              useGradient: material.useGradient,
                            ),
                            borderRadius: radii.borderSm,
                          ),
                        ),
                  CHistoryKind.file => Row(
                    children: [
                      Icon(
                        Icons.folder_outlined,
                        size: 14,
                        color: colors.muted,
                      ),
                      SizedBox(width: sp.sp2),
                      Expanded(
                        child: Text(
                          display,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 13, color: colors.ink),
                        ),
                      ),
                    ],
                  ),
                  _ => Text(
                    display,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: colors.ink,
                    ),
                  ),
                },
              ),
            ),
            Row(
              children: [
                if (unsynced) ...[
                  Icon(Icons.cloud_off, size: 12, color: colors.warning),
                  SizedBox(width: sp.sp2),
                ],
                Expanded(
                  child: Text(
                    '$device · $time · $size',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
