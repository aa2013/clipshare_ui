import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class ButtonsSection extends StatelessWidget {
  const ButtonsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    Widget row(CButtonSize size, IconData trailingIcon, String trailingLabel) {
      return Wrap(
        spacing: sp.sp2,
        runSpacing: sp.sp2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          CButton(label: l10n.buttonsPrimary, size: size, onPressed: () {}),
          CButton(
            label: l10n.buttonsPlain,
            size: size,
            tone: CButtonTone.plain,
            onPressed: () {},
          ),
          CButton(
            label: l10n.buttonsDanger,
            size: size,
            tone: CButtonTone.danger,
            onPressed: () {},
          ),
          CButton(label: l10n.buttonsDisabled, size: size, onPressed: null),
          CButton(
            label: trailingLabel,
            size: size,
            leading: Icon(trailingIcon),
            onPressed: () {},
          ),
        ],
      );
    }

    return DemoSection(
      title: l10n.buttonsTitle,
      desc: l10n.buttonsDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DemoCaption(l10n.buttonsCaptionLarge),
          SizedBox(height: sp.sp1),
          row(CButtonSize.lg, Icons.add, l10n.buttonsNewRule),
          SizedBox(height: sp.sp3),
          DemoCaption(l10n.buttonsCaptionMedium),
          SizedBox(height: sp.sp1),
          row(CButtonSize.md, Icons.sync, l10n.buttonsResync),
          SizedBox(height: sp.sp3),
          DemoCaption(l10n.buttonsCaptionSmall),
          SizedBox(height: sp.sp1),
          row(CButtonSize.sm, Icons.content_copy, l10n.commonCopy),
          SizedBox(height: sp.sp3),
          DemoCaption(l10n.buttonsCaptionIcons),
          SizedBox(height: sp.sp1),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CIconButton(
                icon: const Icon(Icons.more_vert),
                tooltip: l10n.buttonsMore,
                onPressed: () {},
              ),
              CIconButton(
                icon: const Icon(Icons.content_copy),
                tooltip: l10n.commonCopy,
                onPressed: () {},
              ),
              CIconButton(
                icon: const Icon(Icons.push_pin),
                selected: true,
                tooltip: l10n.buttonsPinned,
                onPressed: () {},
              ),
              CIconButton(
                size: CIconButtonSize.sm,
                icon: const Icon(Icons.more_horiz),
                tooltip: l10n.buttonsMore,
                onPressed: () {},
              ),
              CIconButton(
                size: CIconButtonSize.xs,
                icon: const Icon(Icons.info_outline),
                tooltip: l10n.buttonsMore,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
