import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'backdrop_snapshot.dart';

/// 浮层遮罩背景：按同一进度绘制背景模糊与遮罩色，只绘制、不参与命中测试。
/// Overlay scrim backdrop: draws the backdrop blur and tint from one progress; draw-only.
///
/// 传入已烘焙模糊的 [snapshot] 时绘制冻结快照，运行时不做滤镜；为空时回退实时
/// 模糊，强度随 [progress] 从 0 增长到 [sigma]。遮罩色透明度按 [progress]
/// 调制，不用不透明度层包住模糊。须放在尺寸有界的宿主内。
/// With a blur-baked [snapshot] it draws the frozen frame and runs no runtime
/// filter; otherwise it falls back to a live blur that grows from 0 to [sigma]
/// with [progress]. The tint alpha follows [progress] directly instead of an
/// opacity layer around the blur. Requires a bounded host.
class CScrimBackdrop extends StatelessWidget {
  const CScrimBackdrop({
    super.key,
    required this.progress,
    required this.sigma,
    required this.tint,
    this.snapshot,
  });

  /// 进场进度，取值 0~1，同时调制模糊强度与遮罩色透明度。
  /// Enter progress in 0~1; drives both blur strength and tint alpha.
  final double progress;

  /// 进度满时的模糊半径；不大于 0 时只绘制遮罩色。
  /// Blur radius at full progress; values not above 0 draw the tint only.
  final double sigma;

  /// 进度满时的遮罩色。
  /// Scrim tint at full progress.
  final Color tint;

  /// 已烘焙模糊的背景快照，由调用方负责释放；为空时回退实时模糊。
  /// Blur-baked backdrop snapshot owned by the caller; null selects the live blur.
  final CBackdropSnapshotData? snapshot;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0);
    final frameTint = ColoredBox(color: tint.withValues(alpha: tint.a * value));
    final snapshot = this.snapshot;
    final Widget backdrop;
    if (snapshot != null) {
      backdrop = Stack(
        fit: StackFit.expand,
        children: [
          CBackdropSnapshot(
            image: snapshot.image,
            pixelRatio: snapshot.pixelRatio,
            opacity: value,
          ),
          frameTint,
        ],
      );
    } else if (sigma > 0 && value > 0) {
      backdrop = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma * value, sigmaY: sigma * value),
        child: frameTint,
      );
    } else {
      backdrop = frameTint;
    }
    return IgnorePointer(
      child: ClipRect(
        // 约束宽松时也铺满父级，实时模糊需要非零尺寸确定滤镜范围。
        // Fill the parent under loose constraints; the live blur needs non-zero bounds.
        child: SizedBox.expand(
          child: backdrop,
        ),
      ),
    );
  }
}
