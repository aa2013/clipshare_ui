import 'package:clipshare_ui/clipshare_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: brightness == Brightness.light ? CTheme.light() : CTheme.dark(),
    home: Scaffold(body: Stack(children: [child])),
  );
}

Widget _host(CToastController controller) {
  return CToastHost(controller: controller, alignment: Alignment.bottomCenter);
}

void main() {
  testWidgets('plain toast auto dismisses after the default lifetime', (
    tester,
  ) async {
    final controller = CToastController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(_host(controller)));
    controller.show('已复制到剪贴板', type: CToastType.ok);
    await tester.pump();
    expect(find.text('已复制到剪贴板'), findsOneWidget);
    expect(find.byType(CRingProgress), findsNothing);

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pumpAndSettle();
    expect(find.text('已复制到剪贴板'), findsNothing);
  });

  testWidgets('timed action toast shows the countdown ring and seconds', (
    tester,
  ) async {
    final controller = CToastController();
    addTearDown(controller.dispose);
    var tapped = false;

    await tester.pumpWidget(_wrap(_host(controller)));
    controller.show(
      '已删除 3 条记录',
      type: CToastType.warn,
      duration: const Duration(seconds: 15),
      actions: [
        CToastAction(
          label: '撤销',
          onTap: (ctx) {
            tapped = true;
            ctx.dismiss();
          },
        ),
      ],
    );
    await tester.pump();

    expect(find.byType(CRingProgress), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('撤销'), findsOneWidget);

    // 回归：Material 文本继承 even 行距会把秒数压低约 1px，样式必须显式比例行距；
    // 主题字距也不该带进秒数。
    final clockStyle = tester.widget<Text>(find.text('15')).style!;
    expect(
      clockStyle.leadingDistribution,
      TextLeadingDistribution.proportional,
    );
    expect(clockStyle.letterSpacing, 0);

    // 倒计时逐帧递减：3s 后环内数字同步到 12。
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('12'), findsOneWidget);

    await tester.tap(find.text('撤销'));
    expect(tapped, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('已删除 3 条记录'), findsNothing);
  });

  testWidgets('sticky action toast keeps the icon and never auto dismisses', (
    tester,
  ) async {
    final controller = CToastController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(_host(controller)));
    controller.show(
      '保留这条提示',
      duration: Duration.zero,
      actions: [CToastAction(label: '关闭', onTap: (ctx) => ctx.dismiss())],
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));

    // 常驻：不出空环，图标退语义；30s 后仍在。
    expect(find.byType(CRingProgress), findsNothing);
    expect(find.text('保留这条提示'), findsOneWidget);
  });

  testWidgets('same-key toast supersedes instead of stacking', (tester) async {
    final controller = CToastController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(_host(controller)));
    void fire() => controller.show(
      '已删除 3 条记录',
      key: 'undo-demo',
      duration: const Duration(seconds: 15),
      actions: [CToastAction(label: '撤销', onTap: (ctx) => ctx.dismiss())],
    );

    fire();
    // 让首条走完入场再顶替，模拟真实连点节奏。
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    fire();
    await tester.pump();

    // 旧条立刻进退场，新条顶上，两条短暂共存但不叠着读秒。
    expect(controller.items.length, 2);
    expect(controller.isExiting(controller.items.first.id), isTrue);
    expect(controller.items.last.seconds, 15);

    // 退场 200ms 播完后再来一帧完成移除。
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(controller.items.length, 1);
    expect(find.byType(CRingProgress), findsOneWidget);
  });

  testWidgets('hovering an action toast pauses the countdown', (tester) async {
    final controller = CToastController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(_host(controller)));
    controller.show(
      '已删除 3 条记录',
      duration: const Duration(seconds: 15),
      actions: [CToastAction(label: '撤销', onTap: (ctx) => ctx.dismiss())],
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('13'), findsOneWidget);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: tester.getCenter(find.text('撤销')));
    addTearDown(gesture.removePointer);
    await tester.pump();

    // 悬停期间时间照走但倒计时不扣。
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('13'), findsOneWidget);

    // 移出后恢复递减。
    await gesture.moveTo(const Offset(4, 4));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('action count is capped at two', (tester) async {
    final controller = CToastController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(_host(controller)));
    controller.show(
      '多动作',
      actions: [
        for (var i = 0; i < 3; i++)
          CToastAction(label: '动作$i', onTap: (ctx) {}),
      ],
    );
    await tester.pump();

    expect(controller.items.single.actions.length, CToastController.actionsMax);
    expect(find.text('动作2'), findsNothing);
  });

  testWidgets('plain toasts stay click-through', (tester) async {
    final controller = CToastController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(_host(controller)));
    controller.show('普通提示');
    await tester.pump();

    // 无动作时整块 IgnorePointer，悬停不会打到胶囊上。
    final bubble = find.ancestor(
      of: find.text('普通提示'),
      matching: find.byType(IgnorePointer),
    );
    expect(bubble, findsWidgets);

    // 带动作的同一位置则是可悬停的鼠标区域。
    controller.show(
      '可撤销',
      actions: [CToastAction(label: '撤销', onTap: (ctx) {})],
    );
    await tester.pump();
    final hoverArea = find.ancestor(
      of: find.text('撤销'),
      matching: find.byType(MouseRegion),
    );
    expect(hoverArea, findsWidgets);
  });

  // 回归：条目按位置重建时会把已退场的 State 交给前移的邻居，
  // 导致后者收不到 onExited 而永久卡在退场态（不消失、间距也错）。
  testWidgets('plains still leave when a neighbour is removed first', (
    tester,
  ) async {
    final controller = CToastController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(_host(controller)));
    controller.show('A');
    await tester.pump();
    controller.show('B');
    await tester.pump();
    controller.show(
      '已删除',
      duration: const Duration(seconds: 15),
      actions: [CToastAction(label: '撤销', onTap: (ctx) {})],
    );
    await tester.pump();

    // 逐帧推进 6s：A、B 先后到期退场，期间 B 会前移占 A 的槽位。
    for (var i = 0; i < 375; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    expect(controller.items.length, 1, reason: '两条普通 toast 必须都已移除');
    expect(controller.items.single.message, '已删除');
    expect(controller.isExiting(controller.items.single.id), isFalse);
    expect(find.byType(CRingProgress), findsOneWidget);
  });

  testWidgets('toast keeps counting after the host remounts with a new key', (
    tester,
  ) async {
    // 旧宿主 dispose 不得解绑新宿主刚接管的 ticker。
    // An old host's dispose must not unbind the ticker a new host already took over.
    final controller = CToastController();
    addTearDown(controller.dispose);
    Widget build(String key) =>
        _wrap(KeyedSubtree(key: ValueKey(key), child: _host(controller)));

    await tester.pumpWidget(build('a'));
    controller.show('msg', duration: const Duration(seconds: 4));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(controller.items.length, 1);

    await tester.pumpWidget(build('b'));
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    expect(controller.items, isEmpty);
    expect(find.text('msg'), findsNothing);
  });

  testWidgets('toast countdown follows a swapped controller', (tester) async {
    // ticker 回调必须转发给当前的 controller，而不是创建时绑定的旧 controller。
    // Ticker callbacks must reach the current controller instead of the one bound at creation.
    final first = CToastController();
    final second = CToastController();
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    await tester.pumpWidget(_wrap(_host(first)));
    await tester.pumpWidget(_wrap(_host(second)));
    second.show('msg', duration: const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(second.items, isEmpty);
    expect(find.text('msg'), findsNothing);
  });
}
