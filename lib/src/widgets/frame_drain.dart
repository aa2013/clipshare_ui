import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// 过渡结束后额外调度的帧数。
///
/// 须大于引擎离屏渲染目标的保活帧数（Impeller 为 4 帧），留出余量。
/// Extra frames scheduled after a transition ends.
///
/// Must exceed the engine's keep-alive frame count for offscreen render
/// targets (4 on Impeller), with some margin.
const int frameDrainCount = 8;

/// 连续调度 [frames] 个空帧，让引擎按帧计数的离屏渲染目标缓存到期。
///
/// 缓存只在出帧时递减保活计数；浮层退场、窗口缩放等过程结束后应用通常立即
/// 空闲、不再出帧，期间为模糊、透明度分配的整页离屏纹理会一直滞留到下一次交互。
/// 库内浮层自行排水；宿主自建的路由弹窗、抽屉在进出场过渡结束后调用。
/// Schedules [frames] empty frames so frame-counted offscreen targets expire.
///
/// The keep-alive count only advances on rendered frames. Once an overlay closes
/// or a window resize ends the app usually goes idle, so window-sized offscreen
/// textures allocated for blur and opacity stay resident until the next
/// interaction. Library overlays drain themselves; hosts call this after their
/// own route or drawer transitions.
void drainFrames([int frames = frameDrainCount]) {
  if (frames <= 0) {
    return;
  }
  final binding = SchedulerBinding.instance;
  binding.addPostFrameCallback((_) => drainFrames(frames - 1));
  binding.ensureVisualUpdate();
}

/// 从 Overlay 移除浮层条目并排水，让浮层模糊读背景用的整页离屏纹理到期。
///
/// 移除时机仍由调用方决定：含鼠标区域的浮层须延后到事件分发结束后再移除。
/// Removes an overlay entry and drains frames so the window-sized offscreen
/// texture read by the overlay's blur expires.
///
/// Callers keep control of when the removal happens: overlays containing mouse
/// regions must be removed after pointer dispatch has ended.
void removeOverlayEntry(OverlayEntry entry) {
  entry.remove();
  drainFrames();
}
