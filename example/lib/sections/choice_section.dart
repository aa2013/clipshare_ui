import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class ChoiceSection extends StatefulWidget {
  const ChoiceSection({super.key});

  @override
  State<ChoiceSection> createState() => _ChoiceSectionState();
}

class _ChoiceSectionState extends State<ChoiceSection> {
  String _radioTrigger = 'after_copy';
  List<String> _content = ['text', 'image'];

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final allChecked = _content.length == 3;
    final indeterminate = _content.isNotEmpty && !allChecked;

    return DemoSection(
      title: l10n.choiceTitle,
      desc: l10n.choiceDesc,
      child: DemoCols(
        children: [
          DemoCol(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              DemoCaption(l10n.choiceTriggerCaption),
              SizedBox(height: sp.sp1),
              CRadioGroup<String>(
                value: _radioTrigger,
                onChanged: (v) => setState(() => _radioTrigger = v),
                children: [
                  CRadio<String>(value: 'after_copy', label: l10n.choiceAfterCopy),
                  CRadio<String>(value: 'notify', label: l10n.choiceNotify),
                  CRadio<String>(value: 'manual', label: l10n.choiceManual),
                  CRadio<String>(
                    value: 'off',
                    label: l10n.choiceDisabledOption,
                    disabled: true,
                  ),
                ],
              ),
            ],
          ),
          DemoCol(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              DemoCaption(l10n.choiceContentCaption),
              SizedBox(height: sp.sp1),
              CCheckbox(
                checked: allChecked,
                indeterminate: indeterminate,
                label: l10n.choiceSelectAll,
                onChanged: (v) => setState(() {
                  _content = v ? ['text', 'image', 'file'] : [];
                }),
              ),
              CCheckboxGroup<String>(
                values: _content,
                onChanged: (v) => setState(() => _content = v),
                children: [
                  CCheckbox<String>(value: 'text', label: l10n.commonText),
                  CCheckbox<String>(value: 'image', label: l10n.commonImage),
                  CCheckbox<String>(value: 'file', label: l10n.commonFile),
                ],
              ),
            ],
          ),
          DemoCol(
            maxWidth: 280,
            gap: sp.sp1,
            children: [
              DemoCaption(l10n.choiceIndependentCaption),
              SizedBox(height: sp.sp1),
              CCheckbox(checked: true, label: l10n.choiceDefaultChecked),
              CCheckbox(checked: false, label: l10n.choiceDisabledUnchecked, disabled: true),
              CCheckbox(checked: true, label: l10n.choiceDisabledChecked, disabled: true),
              CCheckbox(
                checked: false,
                indeterminate: true,
                label: l10n.choiceIndeterminate,
              ),
              SizedBox(height: sp.sp2),
              Text(
                l10n.choiceNote,
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
