import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class SkeletonSection extends StatelessWidget {
  const SkeletonSection({super.key});

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget demo(String title, Widget child, {bool wide = false}) => SizedBox(
      width: wide ? 480 : 280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.muted,
            ),
          ),
          SizedBox(height: sp.sp4),
          child,
        ],
      ),
    );

    Widget shape(String label, Widget block) => Column(
      children: [
        block,
        SizedBox(height: sp.sp2),
        Text(label, style: TextStyle(fontSize: 12, color: colors.muted)),
      ],
    );

    return DemoSection(
      title: '骨架屏',
      desc: '加载占位块：宽高、圆角、圆形由 props 控制；任意轮廓可用 class / style 覆盖',
      child: Wrap(
        spacing: sp.sp6,
        runSpacing: sp.sp4,
        children: [
          demo(
            '基础形状',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CSkeleton(height: 12),
                SizedBox(height: sp.sp2),
                FractionallySizedBox(
                  widthFactor: 0.72,
                  child: const CSkeleton(height: 12),
                ),
                SizedBox(height: sp.sp2),
                FractionallySizedBox(
                  widthFactor: 0.45,
                  child: const CSkeleton(height: 12),
                ),
                SizedBox(height: sp.sp3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    shape(
                      '圆形',
                      const CSkeleton(width: 40, height: 40, circle: true),
                    ),
                    SizedBox(width: sp.sp5),
                    shape(
                      '圆角方块',
                      const CSkeleton(
                        width: 40,
                        height: 40,
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                    SizedBox(width: sp.sp5),
                    shape(
                      '胶囊',
                      const CSkeleton(
                        width: 72,
                        height: 24,
                        borderRadius: BorderRadius.all(Radius.circular(999)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          demo(
            '自定义轮廓',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(4),
                        bottomLeft: Radius.circular(4),
                        bottomRight: Radius.circular(12),
                      ),
                      child: const CSkeleton(width: 96, height: 64),
                    ),
                    SizedBox(width: sp.sp5),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: 0.82,
                            child: const CSkeleton(height: 11),
                          ),
                          SizedBox(height: sp.sp2),
                          FractionallySizedBox(
                            widthFactor: 0.56,
                            child: const CSkeleton(height: 11),
                          ),
                          SizedBox(height: sp.sp2),
                          FractionallySizedBox(
                            widthFactor: 0.68,
                            child: const CSkeleton(height: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sp.sp2),
                Text(
                  '宽高、非对称圆角与 clip-path 全部由 class 定义，扫光自动跟随轮廓裁切',
                  style: TextStyle(fontSize: 12, color: colors.muted),
                ),
              ],
            ),
          ),
          demo(
            '组合骨架',
            wide: true,
            Row(
              children: [
                const CSkeleton(width: 36, height: 36),
                SizedBox(width: sp.sp3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FractionallySizedBox(
                        widthFactor: 0.62,
                        child: const CSkeleton(height: 11),
                      ),
                      SizedBox(height: sp.sp2),
                      FractionallySizedBox(
                        widthFactor: 0.38,
                        child: const CSkeleton(height: 9),
                      ),
                    ],
                  ),
                ),
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(6),
                    bottomLeft: Radius.circular(6),
                    bottomRight: Radius.circular(2),
                  ),
                  child: const CSkeleton(width: 64, height: 40),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
