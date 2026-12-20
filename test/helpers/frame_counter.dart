import 'package:flutter_test/flutter_test.dart';

/// 帧计数器：只统计排水期间跑掉的帧。
/// Frame counter: counts only the frames run while flushing a drain.
class FrameCounter {
  var _counting = false;
  var frames = 0;

  /// 持久帧回调无法移除，注册后常驻，靠 [_counting] 控制是否计数。
  /// Persistent frame callbacks cannot be removed; [_counting] gates the counting.
  FrameCounter(WidgetTester tester) {
    tester.binding.addPersistentFrameCallback((_) {
      if (_counting) {
        frames++;
      }
    });
  }

  /// 逐帧推进 [times] 次并返回帧数，用于动画持续排帧、pumpAndSettle 无法收敛的场景。
  /// Pumps [times] frames one by one and returns the count, for animations that
  /// never let pumpAndSettle settle.
  Future<int> step(WidgetTester tester, int times, Duration duration) async {
    final before = frames;
    _counting = true;
    for (var i = 0; i < times; i++) {
      await tester.pump(duration);
    }
    _counting = false;
    return frames - before;
  }

  /// 把排队中的帧全部跑完，返回本次跑掉的帧数。
  /// Runs every queued frame and returns how many frames ran.
  Future<int> flush(WidgetTester tester) async {
    final before = frames;
    _counting = true;
    await tester.pumpAndSettle();
    _counting = false;
    return frames - before;
  }
}
