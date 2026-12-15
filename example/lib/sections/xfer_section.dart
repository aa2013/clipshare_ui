import 'dart:async';

import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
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
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: colors.ink),
                ),
              ),
              SizedBox(width: sp.sp2),
              Expanded(
                child: Text(
                  from,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, color: colors.muted),
                ),
              ),
            ],
          ),
          SizedBox(height: sp.sp1),
          CXferBar(value: value, left: left, right: right),
        ],
      );
    }

    return DemoSection(
      title: l10n.xferTitle,
      desc: l10n.xferDesc,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            bar(
              name: l10n.xferFileA,
              from: l10n.xferFromKite,
              value: _xferA,
              left: '18.4 MB',
              right: l10n.xferRemainSeconds('9'),
            ),
            SizedBox(height: sp.sp3),
            bar(
              name: l10n.xferFileB,
              from: l10n.xferFromWorkstation,
              value: _xferB,
              left: '64.1 MB',
              right: l10n.xferRemainSeconds('48'),
            ),
          ],
        ),
      ),
    );
  }
}
