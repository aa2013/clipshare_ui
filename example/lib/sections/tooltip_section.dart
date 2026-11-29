import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

import 'common.dart';

class TooltipSection extends StatelessWidget {
  const TooltipSection({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    Widget cell(String label, CTooltipPlacement placement) => Center(
      child: CTooltip(
        message: label,
        placement: placement,
        child: CButton(label: label, tone: CButtonTone.plain, onPressed: () {}),
      ),
    );

    return DemoSection(
      title: '文字提示',
      desc:
          'hover / 聚焦显示，内容只读（pointer-events: none）；'
          '支持上下左右四个方向，空间不足自动翻转，背景为毛玻璃',
      child: Column(
        children: [
          // 2x2 centered grid like the web .tip-grid, with headroom for the
          // upward tooltips so they don't cover the description.
          Padding(
            padding: EdgeInsets.only(top: sp.sp10),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    cell('上方提示', CTooltipPlacement.above),
                    cell('右侧提示', CTooltipPlacement.right),
                  ],
                ),
                SizedBox(height: sp.sp8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    cell('下方提示', CTooltipPlacement.below),
                    cell('左侧提示', CTooltipPlacement.left),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: sp.sp12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CTooltip(
                rich: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 14,
                      color: context.appColors.ink2,
                    ),
                    SizedBox(width: context.cSpacings.sp1),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '毛玻璃提示',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: context.appColors.ink,
                          ),
                        ),
                        Text(
                          '支持插槽自定义内容，但不接收交互',
                          style: TextStyle(
                            fontSize: 12,
                            color: context.appColors.ink2,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                message: '毛玻璃提示',
                child: CButton(
                  label: '富内容',
                  tone: CButtonTone.plain,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
