import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class ColorPickerSection extends StatefulWidget {
  const ColorPickerSection({super.key});

  @override
  State<ColorPickerSection> createState() => _ColorPickerSectionState();
}

class _ColorPickerSectionState extends State<ColorPickerSection> {
  String _colorTone = 'success';
  Color? _customColor;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    Widget pickRow({bool alignEnd = false}) {
      final toneLabel = switch (_colorTone) {
        'info' => l10n.colorBlue,
        'success' => l10n.colorGreen,
        'warning' => l10n.colorYellow,
        'danger' => l10n.colorRed,
        _ => l10n.colorBrand,
      };
      final current = _customColor != null ? l10n.colorCustom : toneLabel;

      final picker = CColorPicker(
        value: _colorTone,
        customColor: _customColor,
        customLabel: l10n.colorCustom,
        customFallback: colors.brandFill,
        alignEnd: alignEnd,
        options: [
          CColorOption(value: 'info', color: colors.info, label: l10n.colorBlue),
          CColorOption(value: 'success', color: colors.success, label: l10n.colorGreen),
          CColorOption(value: 'warning', color: colors.warning, label: l10n.colorYellow),
          CColorOption(value: 'danger', color: colors.danger, label: l10n.colorRed),
          CColorOption(value: 'brand', color: colors.brandFill, label: l10n.colorBrand),
        ],
        onChanged: (v) => setState(() {
          _colorTone = v;
          _customColor = null;
        }),
        onCustomChanged: (c) => setState(() => _customColor = c),
      );

      return Container(
        width: alignEnd ? 236 : null,
        padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp2),
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: radii.borderSm,
        ),
        child: alignEnd
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.colorWork,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 13, color: colors.ink),
                    ),
                  ),
                  SizedBox(width: sp.sp2),
                  picker,
                ],
              )
            : Row(
                children: [
                  picker,
                  SizedBox(width: sp.sp2),
                  Text(l10n.colorWork, style: TextStyle(fontSize: 13, color: colors.ink)),
                  const Spacer(),
                  Text(
                    l10n.commonCurrent(current),
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ],
              ),
      );
    }

    return DemoSection(
      title: l10n.colorTitle,
      desc: l10n.colorDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: sp.sp6,
            runSpacing: sp.sp4,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DemoCaption(l10n.colorInlineCaption),
                  SizedBox(height: sp.sp2),
                  SizedBox(width: 300, child: pickRow()),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DemoCaption(l10n.colorEdgeCaption),
                  SizedBox(height: sp.sp2),
                  pickRow(alignEnd: true),
                ],
              ),
            ],
          ),
          SizedBox(height: sp.sp3),
          Text(
            l10n.colorNote,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
