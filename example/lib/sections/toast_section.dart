import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/material.dart';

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

    return DemoSection(
      title: 'Toast',
      desc:
          '浮于内容之上的毛玻璃胶囊，2.6s 自动消失；成功 / 失败 / 警告 / 信息'
          '四种语义同构，落点由宿主 position 决定（底部默认 / 顶部）',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const DemoCaption('落点'),
              SizedBox(width: sp.sp3),
              CSeg(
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
            ],
          ),
        ],
      ),
    );
  }
}
