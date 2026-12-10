import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class ToastSection extends StatefulWidget {
  const ToastSection({super.key, required this.bottom, required this.top});

  final CToastController bottom;
  final CToastController top;

  @override
  State<ToastSection> createState() => _ToastSectionState();
}

class _ToastSectionState extends State<ToastSection> {
  int _toastPosition = 0;

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;

    void fire(CToastType type, String message) {
      final host = _toastPosition == 1 ? widget.top : widget.bottom;
      host.show(message, type: type);
    }

    // 撤销条：15s 倒计时环 + 尾部撤销钮；连点同 key 顶替，旧条立即退场不叠条。
    // Undo bar: 15s countdown ring with a trailing undo; repeat taps supersede.
    void fireUndo() {
      final host = _toastPosition == 1 ? widget.top : widget.bottom;
      host.show(
        '已删除 3 条记录',
        type: CToastType.warn,
        duration: const Duration(seconds: 15),
        key: 'toast-undo-demo',
        actions: [CToastAction(label: '撤销',icon: Icon(Icons.add), onTap: (ctx) => ctx.dismiss())],
      );
    }

    return DemoSection(
      title: 'Toast',
      desc:
          '浮于内容之上的毛玻璃胶囊，2.6s 自动消失；成功 / 失败 / 警告 / 信息'
          '四种语义同构，落点由宿主 position 决定（底部默认 / 顶部）。'
          '带动作的交互 toast：头部倒计时环（环内秒数，悬停暂停），'
          '尾部挂撤销类动作，倒计时归零前点击即生效',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DemoCaption('落点'),
              SizedBox(width: sp.sp3),
              CSeg.fromStrings(
                selectedIndex: _toastPosition,
                options: const ['底部', '顶部'],
                onChanged: (i) => setState(() => _toastPosition = i),
              ),
            ],
          ),
          SizedBox(height: sp.sp3),
          Wrap(
            spacing: sp.sp2,
            runSpacing: sp.sp2,
            children: [
              CButton(
                label: '成功',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.ok, '已同步到 3 台设备'),
              ),
              CButton(
                label: '失败',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.err, '同步失败，请检查网络'),
              ),
              CButton(
                label: '警告',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.warn, '存储空间仅剩 8%'),
              ),
              CButton(
                label: '信息',
                tone: CButtonTone.plain,
                onPressed: () => fire(CToastType.info, '已复制到剪贴板'),
              ),
              CButton(
                label: '撤销条',
                tone: CButtonTone.plain,
                onPressed: fireUndo,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
