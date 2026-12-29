import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class FoldSection extends StatefulWidget {
  const FoldSection({super.key, required this.toast});

  final CToastController toast;

  @override
  State<FoldSection> createState() => _FoldSectionState();
}

class _FoldSectionState extends State<FoldSection> {
  bool _quickOpen = true;
  bool _filterOpen = false;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget shell(Widget child) => Container(
      padding: EdgeInsets.all(sp.sp2),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: radii.borderMd,
      ),
      child: child,
    );

    return DemoSection(
      title: l10n.foldTitle,
      desc: l10n.foldDesc,
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          SizedBox(
            width: 260,
            child: shell(
              CFold(
                open: _quickOpen,
                onChanged: (v) => setState(() => _quickOpen = v),
                title: Text(
                  l10n.foldQuickBar,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                icon: const Icon(Icons.bolt),
                action: CIconButton(
                  size: CIconButtonSize.sm,
                  icon: const Icon(Icons.tune),
                  tooltip: l10n.foldManageQuickBar,
                  onPressed: () =>
                      widget.toast.show(l10n.foldManageQuickBar, type: CToastType.ok),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 4),
                  child: Column(
                    children: [
                      CSwatchRow(
                        label: l10n.commonAll,
                        color: colors.brandFill,
                        ripple: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 2),
                      CSwatchRow(
                        label: l10n.commonWork,
                        color: colors.info,
                        ripple: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 2),
                      CSwatchRow(
                        label: l10n.commonLink,
                        color: colors.success,
                        ripple: true,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 260,
            child: shell(
              CFold(
                open: _filterOpen,
                onChanged: (v) => setState(() => _filterOpen = v),
                title: Text(
                  l10n.foldFilters,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                icon: const Icon(Icons.filter_alt),
                child: Column(
                  children: [
                    for (final pair in [
                      (l10n.foldTimeRange, l10n.foldLast7Days),
                      (l10n.foldSourceDevice, l10n.foldOnline3),
                      (l10n.foldTags, l10n.foldWorkLink),
                    ])
                      Container(
                        height: 32,
                        padding: EdgeInsets.symmetric(horizontal: sp.sp2),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                pair.$1,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colors.muted,
                                ),
                              ),
                            ),
                            Text(
                              pair.$2,
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.ink2,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
