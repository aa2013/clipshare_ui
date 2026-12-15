import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'common.dart';

class InputsSection extends StatefulWidget {
  const InputsSection({super.key});

  @override
  State<InputsSection> createState() => _InputsSectionState();
}

class _InputsSectionState extends State<InputsSection> {
  bool _autoSync = true;
  bool _cloudBackup = false;
  bool _expChannel = false;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget switchLine(String label, bool value, VoidCallback toggle) {
      return Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
          ),
          SizedBox(width: sp.sp3),
          CSwitch(
            value: value,
            onChanged: (_) {
              toggle();
              return true;
            },
          ),
        ],
      );
    }

    Widget asyncSwitchLine(
      String label,
      bool value,
      ValueChanged<bool> set,
      Duration delay,
      bool succeed,
    ) {
      return Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
          ),
          SizedBox(width: sp.sp3),
          CSwitch(
            value: value,
            onChanged: (v) async {
              await Future<void>.delayed(delay);
              if (succeed) {
                set(v);
              }
              return succeed;
            },
          ),
        ],
      );
    }

    return DemoSection(
      title: l10n.inputsTitle,
      desc: l10n.inputsDesc,
      child: DemoCols(
        children: [
          DemoCol(
            maxWidth: 280,
            gap: sp.sp3,
            children: [
              CInput(
                placeholder: l10n.inputsSearchHint,
                prefixIcon: const Icon(Icons.search),
              ),
              CInput(
                label: l10n.inputsRuleName,
                initialValue: l10n.inputsRuleValue,
              ),
              switchLine(
                l10n.inputsAutoSync,
                _autoSync,
                () => setState(() => _autoSync = !_autoSync),
              ),
            ],
          ),
          DemoCol(
            maxWidth: 280,
            gap: sp.sp3,
            children: [
              CInput(
                label: l10n.inputsRegex,
                initialValue: r'(https?://[^\s]+)',
                mono: true,
              ),
              asyncSwitchLine(
                l10n.inputsCloudBackup,
                _cloudBackup,
                (v) => setState(() => _cloudBackup = v),
                const Duration(milliseconds: 5000),
                true,
              ),
              asyncSwitchLine(
                l10n.inputsExpChannel,
                _expChannel,
                (v) => setState(() => _expChannel = v),
                const Duration(milliseconds: 1200),
                false,
              ),
              Text(
                l10n.inputsSwitchDesc,
                style: TextStyle(fontSize: 12, color: colors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
