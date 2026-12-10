import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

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
          CButton(label: '主操作', size: size, onPressed: () {}),
          CButton(
            label: '常规',
            size: size,
            tone: CButtonTone.plain,
            onPressed: () {},
          ),
          CButton(
            label: '删除',
            size: size,
            tone: CButtonTone.danger,
            onPressed: () {},
          ),
          CButton(label: '禁用', size: size, onPressed: null),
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
      title: '按钮',
      desc:
          '三档尺寸（L36 / M32 默认 / S28）· 语义色 tone：brand / plain / '
          'danger · 全员文本式圆角，按下有水波纹',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DemoCaption('Large · 36'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.lg, Icons.add, '新建规则'),
          SizedBox(height: sp.sp3),
          const DemoCaption('Medium · 32（默认）'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.md, Icons.sync, '重新同步'),
          SizedBox(height: sp.sp3),
          const DemoCaption('Small · 28'),
          SizedBox(height: sp.sp1),
          row(CButtonSize.sm, Icons.content_copy, '复制'),
          SizedBox(height: sp.sp3),
          const DemoCaption('图标按钮 · 32 / 28'),
          SizedBox(height: sp.sp1),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CIconButton(
                icon: const Icon(Icons.more_vert),
                tooltip: '更多',
                onPressed: () {},
              ),
              CIconButton(
                icon: const Icon(Icons.content_copy),
                tooltip: '复制',
                onPressed: () {},
              ),
              CIconButton(
                icon: const Icon(Icons.push_pin),
                selected: true,
                tooltip: '已置顶',
                onPressed: () {},
              ),
              CIconButton(
                size: CIconButtonSize.sm,
                icon: const Icon(Icons.more_horiz),
                tooltip: '更多',
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}
