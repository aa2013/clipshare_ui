import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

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
        'info' => '蓝色',
        'success' => '绿色',
        'warning' => '黄色',
        'danger' => '红色',
        _ => '品牌色',
      };
      final current = _customColor != null ? '自定义' : toneLabel;

      final picker = CColorPicker(
        value: _colorTone,
        customColor: _customColor,
        customLabel: '自定义',
        customFallback: colors.brandFill,
        alignEnd: alignEnd,
        options: [
          CColorOption(value: 'info', color: colors.info, label: '蓝色'),
          CColorOption(value: 'success', color: colors.success, label: '绿色'),
          CColorOption(value: 'warning', color: colors.warning, label: '黄色'),
          CColorOption(value: 'danger', color: colors.danger, label: '红色'),
          CColorOption(value: 'brand', color: colors.brandFill, label: '品牌色'),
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
        // End-aligned row mirrors the web demo: the name takes the row and
        // right-aligns so the swatch trigger sits at the far end — the
        // end-anchored popover then opens inside the card, not off its edge.
        child: alignEnd
            ? Row(
                children: [
                  Expanded(
                    child: Text(
                      '工作',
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
                  Text('工作', style: TextStyle(fontSize: 13, color: colors.ink)),
                  const Spacer(),
                  Text(
                    '当前：$current',
                    style: TextStyle(fontSize: 12, color: colors.muted),
                  ),
                ],
              ),
      );
    }

    return DemoSection(
      title: '色块选择',
      desc:
          '色块触发，点开为预置色 + 自定义取色；选色即时回传，'
          '点击外部、Esc 或滚动收起，面板可对齐触发器起点或终点',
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
                  const DemoCaption('行内触发'),
                  SizedBox(height: sp.sp2),
                  SizedBox(width: 300, child: pickRow()),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DemoCaption('贴右边界'),
                  SizedBox(height: sp.sp2),
                  pickRow(alignEnd: true),
                ],
              ),
            ],
          ),
          SizedBox(height: sp.sp3),
          Text(
            '两个触发器共享同一选中值：任一处改色另一处立即同步；'
            '自定义色非空时优先于预置色。',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
