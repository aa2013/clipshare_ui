import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class SelectionMenuSection extends StatelessWidget {
  const SelectionMenuSection({super.key, required this.toast});

  final CToastController toast;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;
    final radii = context.cRadii;

    return DemoSection(
      title: '文本选择菜单',
      desc:
          '选中文字松开鼠标后在选区上方浮出菜单：毛玻璃菜单档、图标+文字横排；'
          '点空白处、Esc 或选区塌陷关闭',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 460),
            padding: EdgeInsets.all(sp.sp4),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: radii.borderMd,
            ),
            child: CSelectionMenu(
              actions: [
                CSelectionAction(
                  icon: Icons.content_copy,
                  label: '复制',
                  onPressed: () => toast.show('已复制到剪贴板', type: CToastType.ok),
                ),
                CSelectionAction(
                  icon: Icons.select_all,
                  label: '全选',
                  selectAll: true,
                  onPressed: () {},
                ),
                CSelectionAction(
                  icon: Icons.spellcheck,
                  label: '分词',
                  onPressed: () => toast.show('已触发分词（演示）', type: CToastType.ok),
                ),
                CSelectionAction(
                  icon: Icons.share,
                  label: '分享',
                  onPressed: () => toast.show('已触发分享（演示）', type: CToastType.ok),
                ),
              ],
              child: Text(
                '选中这段文字的任意部分试试：ClipShare 监听每一次复制，把文本、图片'
                '与文件同步到同一账号下的所有设备；传输经 Diffie–Hellman 密钥交换与 '
                'AES 加密，中转服务器也只见到密文。',
                style: TextStyle(fontSize: 13, height: 1.55, color: colors.ink),
              ),
            ),
          ),
          SizedBox(height: sp.sp3),
          Text(
            '选区高亮走全局 ::selection（brand-soft）；选择手柄与放大镜是原生选区 UI，'
            '网页无法自绘，Flutter 侧用 TextSelectionControls 实现。',
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ],
      ),
    );
  }
}
