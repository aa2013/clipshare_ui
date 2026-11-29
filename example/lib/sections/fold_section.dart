import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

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
      title: '折叠面板',
      desc:
          '标题行整行可点，尾部可放附加动作；内容区用 grid 0fr ↔ 1fr 过渡高度，'
          '箭头 90° 旋转表示展开态，水波纹与全站一致',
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
                title: '快捷栏',
                icon: const Icon(Icons.bolt),
                action: CIconButton(
                  size: CIconButtonSize.sm,
                  icon: const Icon(Icons.tune),
                  tooltip: '管理快捷栏',
                  onPressed: () =>
                      widget.toast.show('管理快捷栏', type: CToastType.ok),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 4),
                  child: Column(
                    children: [
                      // Web demo 不接 active，选中态仅在 Rows 节演示
                      CSwatchRow(
                        label: '全部',
                        color: colors.brandFill,
                        ripple: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 2),
                      CSwatchRow(
                        label: '工作',
                        color: colors.info,
                        ripple: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 2),
                      CSwatchRow(
                        label: '链接',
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
                title: '筛选条件',
                icon: const Icon(Icons.filter_alt),
                child: Column(
                  children: [
                    for (final pair in const [
                      ('时间范围', '近 7 天'),
                      ('来源设备', '3 台在线'),
                      ('标签', '工作 · 链接'),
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
