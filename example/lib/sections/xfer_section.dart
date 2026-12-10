import 'dart:async';

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

class XferSection extends StatefulWidget {
  const XferSection({super.key});

  @override
  State<XferSection> createState() => _XferSectionState();
}

class _XferSectionState extends State<XferSection> {
  double _xferA = 62;
  double _xferB = 14;
  Timer? _xferTimer;
  int _xferDirA = -1;
  int _xferDirB = 1;

  @override
  void initState() {
    super.initState();
    _xferTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      if (!mounted) return;
      setState(() {
        _xferA += _xferDirA * 2;
        if (_xferA >= 100) _xferDirA = -1;
        if (_xferA <= 12) _xferDirA = 1;
        _xferB += _xferDirB * 1;
        if (_xferB >= 86) _xferDirB = -1;
        if (_xferB <= 8) _xferDirB = 1;
      });
    });
  }

  @override
  void dispose() {
    _xferTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.cSpacings;
    final colors = context.appColors;

    Widget bar({
      required String name,
      required String from,
      required double value,
      required String left,
      required String right,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(name, style: TextStyle(fontSize: 13, color: colors.ink)),
              Text(from, style: TextStyle(fontSize: 13, color: colors.muted)),
            ],
          ),
          SizedBox(height: sp.sp1),
          CXferBar(value: value, left: left, right: right),
        ],
      );
    }

    return DemoSection(
      title: '传输进度',
      desc: '双层进度条自动演示：品牌色填充层以 clip-path 反色文本，两层文本位置一致',
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bar(
              name: '季度汇报.pptx',
              from: '来自 Kite 的 MacBook',
              value: _xferA,
              left: '18.4 MB',
              right: '剩余 9s',
            ),
            SizedBox(height: sp.sp3),
            bar(
              name: '素材包-图标.zip',
              from: '来自 工作台主机',
              value: _xferB,
              left: '64.1 MB',
              right: '剩余 48s',
            ),
          ],
        ),
      ),
    );
  }
}
