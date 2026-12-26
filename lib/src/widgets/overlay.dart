import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'frame_drain.dart';
import 'scrim_backdrop.dart';

/// 浮层遮罩与面板宿主。
/// Overlay scrim and panel host.
class COverlay extends StatelessWidget {
  const COverlay({
    super.key,
    required this.open,
    required this.child,
    this.onClose,
    this.useBlur,
    this.progress,
    this.scrim = true,
  });

  final bool open;
  final Widget child;
  final VoidCallback? onClose;
  final bool? useBlur;

  /// 外部面板动画进度；为空时沿用浮层默认进出场动画。
  /// External sheet progress; null keeps the default overlay animation.
  final double? progress;

  /// 是否绘制遮罩；关闭时遮罩交给外层绘制，仅保留空白处点击。
  /// Whether to draw the scrim; when off the host draws it and only blank-area taps remain.
  final bool scrim;

  @override
  Widget build(BuildContext context) {
    if (!scrim) {
      return _buildHost(context);
    }
    final external = progress;
    if (external != null) {
      return _buildHost(context, scrimProgress: external);
    }
    final motion = context.cMotion;
    // 无外部进度时自播进出场：遮罩模糊与面板透明度共用同一插值。
    // Without external progress the overlay animates itself; scrim blur and panel opacity share one value.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: open ? 1.0 : 0.0),
      duration: motion.overlay,
      curve: motion.ease,
      // 进出场动画结束后排水，让透明度图层占用的整页离屏纹理到期。
      // Drains once the animation ends so the window-sized offscreen texture of the opacity layer expires.
      onEnd: drainFrames,
      builder: (context, value, child) => _buildHost(
        context,
        scrimProgress: value,
        panel: Opacity(opacity: value, child: child!),
      ),
      child: child,
    );
  }

  /// 组装遮罩点击区与面板：[scrimProgress] 为空时不绘制遮罩，空白处点击仍交给 [onClose]。
  /// Assembles the scrim tap area and the panel; a null [scrimProgress] draws no
  /// scrim while blank-area taps still reach [onClose].
  Widget _buildHost(
    BuildContext context, {
    double? scrimProgress,
    Widget? panel,
  }) {
    final material = context.cMaterial;
    final blurEnabled = material.resolveBlur(useBlur);
    return IgnorePointer(
      ignoring: !open,
      child: Stack(
        fit: StackFit.expand,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onClose,
            child: scrimProgress == null
                ? null
                : CScrimBackdrop(
                    progress: scrimProgress,
                    sigma: blurEnabled ? material.scrimSigma : 0,
                    tint: context.appColors.resolveScrim(blurEnabled),
                  ),
          ),
          panel ?? child,
        ],
      ),
    );
  }
}
