import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 折叠区块测试宿主，需提供 CTheme 的 token 扩展。
/// Fold test host providing the CTheme token extensions.
Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CTheme.light(),
    home: Scaffold(body: child),
  );
}

/// 可切换展开状态的折叠区块宿主。
/// Host that toggles the fold's open state.
class _FoldHost extends StatefulWidget {
  const _FoldHost({required this.title});

  final Widget title;

  @override
  State<_FoldHost> createState() => _FoldHostState();
}

class _FoldHostState extends State<_FoldHost> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return CFold(
      open: _open,
      onChanged: (open) => setState(() => _open = open),
      title: widget.title,
      child: const Text('body'),
    );
  }
}

void main() {
  testWidgets('title accepts a composite widget and inherits the header style', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const _FoldHost(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Text segmentation'),
              Text('Installed'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Text segmentation'), findsOneWidget);
    expect(find.text('Installed'), findsOneWidget);
    final nameText = tester.widget<Text>(find.text('Text segmentation'));
    expect(nameText.style?.fontSize, isNull);
    final style = DefaultTextStyle.of(tester.element(find.text('Text segmentation'))).style;
    expect(style.fontWeight, FontWeight.w600);
    expect(style.color, AppColors.light.ink2);
  });

  testWidgets('tapping the header toggles the child', (tester) async {
    await tester.pumpWidget(_wrap(const _FoldHost(title: Text('Title'))));

    expect(tester.widget<CFold>(find.byType(CFold)).open, isFalse);
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();

    expect(tester.widget<CFold>(find.byType(CFold)).open, isTrue);
    // 展开后内容区拿到实际高度，收起态经 AnimatedCrossFade 压到 0。
    expect(tester.getSize(find.text('body')).height, greaterThan(0));
  });

  testWidgets('a long single-line title clips instead of overflowing', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 160,
          child: _FoldHost(
            title: Text('A very long title that cannot fit in the header width', maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
