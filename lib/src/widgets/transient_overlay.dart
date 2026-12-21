import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// 瞬态浮层登记句柄：浮层插入 Overlay 时创建，实际移除时调用 [markRemoved]。
/// Registration handle for a transient overlay: created when the overlay entry
/// is inserted and marked removed when the entry is actually detached.
class CTransientOverlayHandle {
  CTransientOverlayHandle._(this._overlay, this._dismissNow);

  final OverlayState _overlay;
  final VoidCallback _dismissNow;
  var _active = true;
  var _dismissRequested = false;

  /// 是否仍登记在浮层表中。
  /// Whether the overlay is still registered.
  bool get active => _active;

  /// 立即收起所属浮层并跳过退场动画；重复请求只生效一次。
  /// Dismisses the owning overlay immediately without its exit animation;
  /// repeated requests take effect only once.
  void dismissNow() {
    if (!_active || _dismissRequested) {
      return;
    }
    _dismissRequested = true;
    _dismissNow();
  }

  /// 浮层条目实际从 Overlay 移除后调用；清除登记并标记该 Overlay 需要重绘干净帧。
  /// Called after the overlay entry is actually detached from the Overlay; clears
  /// the registration and marks the Overlay as needing a clean repaint.
  void markRemoved() {
    if (!_active) {
      return;
    }
    _active = false;
    CTransientOverlay._handles.remove(this);
    CTransientOverlay._markRemoved(_overlay);
  }
}

/// 瞬态浮层（菜单、弹层、下拉、提示）登记与干净帧协调。
/// Registry and clean-frame coordination for transient overlays (menus,
/// popovers, dropdowns, tooltips).
///
/// 背景快照捕获会冻结当前画面；瞬态浮层仍在画面或刚移除尚未重绘时会被烘焙进
/// 快照。宿主在捕获快照前先询问 [needsCleanFrame]，必要时调用
/// [dismissAndWait]，即可在下一帧拿到不含浮层的背景。
/// Backdrop snapshots freeze the current frame; transient overlays still painted
/// or just removed before the next paint would be baked into the snapshot. Hosts
/// check [needsCleanFrame] before capturing and call [dismissAndWait] when
/// needed so the next frame renders a backdrop without those overlays.
class CTransientOverlay {
  CTransientOverlay._();

  static final Set<CTransientOverlayHandle> _handles = {};

  /// 已移除浮层但尚未绘制出干净帧的 Overlay。
  /// Overlays whose transient overlay was removed but not yet repainted clean.
  static final Map<OverlayState, int> _dirtyEpochs = {};
  static var _epoch = 0;
  static var _clearScheduled = false;

  /// 登记一个瞬态浮层；[dismissNow] 须立即移除浮层并跳过退场动画。
  /// Registers a transient overlay; [dismissNow] must remove it immediately
  /// without playing the exit animation.
  static CTransientOverlayHandle register({
    required OverlayState overlay,
    required VoidCallback dismissNow,
  }) {
    _pruneDetached();
    final handle = CTransientOverlayHandle._(overlay, dismissNow);
    _handles.add(handle);
    return handle;
  }

  /// 当前窗口是否存在仍显示或刚移除尚未重绘干净的瞬态浮层。
  /// Whether the window still shows a transient overlay or removed one that has
  /// not been repainted away yet.
  static bool needsCleanFrame(BuildContext context) {
    _pruneDetached();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) {
      return false;
    }
    if (_dirtyEpochs.containsKey(overlay)) {
      return true;
    }
    for (final handle in _handles) {
      if (handle._active && identical(handle._overlay, overlay)) {
        return true;
      }
    }
    return false;
  }

  /// 立即收起当前窗口的瞬态浮层并等待下一帧绘制出干净背景。
  /// 无浮层且画面已干净时直接完成。
  /// Dismisses the window's transient overlays immediately and waits for the
  /// next frame to paint a clean backdrop. Completes immediately when clean.
  static Future<void> dismissAndWait(BuildContext context) async {
    _pruneDetached();
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) {
      return;
    }
    final handles = _handles
        .where((handle) => handle._active && identical(handle._overlay, overlay))
        .toList(growable: false);
    for (final handle in handles) {
      handle.dismissNow();
    }
    if (handles.isNotEmpty) {
      // 浮层的实际移除在微任务里完成，先让这些移除登记到脏表。
      // Actual detach happens in microtasks; let them mark the overlay dirty first.
      await Future<void>.microtask(() {});
    }
    var attempts = 0;
    while (_dirtyEpochs.containsKey(overlay) && attempts < 3) {
      attempts++;
      WidgetsBinding.instance.scheduleFrame();
      await WidgetsBinding.instance.endOfFrame;
    }
  }

  /// 清理所属 Overlay 已卸载的登记，避免窗口销毁后残留引用。
  /// Prunes registrations whose Overlay has been unmounted so destroyed windows
  /// do not leave stale references behind.
  static void _pruneDetached() {
    _handles.removeWhere((handle) {
      if (handle._overlay.mounted) {
        return false;
      }
      handle._active = false;
      return true;
    });
    _dirtyEpochs.removeWhere((overlay, _) => !overlay.mounted);
  }

  /// 标记 [overlay] 需要一帧干净重绘，并在该帧结束后清除标记。
  /// Marks [overlay] as needing a clean repaint and clears the mark after that frame.
  static void _markRemoved(OverlayState overlay) {
    _dirtyEpochs[overlay] = ++_epoch;
    if (_clearScheduled) {
      return;
    }
    _clearScheduled = true;
    final binding = SchedulerBinding.instance;
    // 绘制阶段移除的浮层本帧未必消失，延后一帧再登记清除。
    // An overlay removed during the paint pipeline may survive the current frame;
    // defer registering the clear by one frame.
    if (binding.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      binding.addPostFrameCallback((_) => _scheduleDirtyClear(binding));
    } else {
      _scheduleDirtyClear(binding);
    }
    binding.scheduleFrame();
  }

  /// 在下一帧结束后清除本轮移除产生的脏标记；期间新增的移除保持脏态。
  /// Clears dirty marks produced by this round after the next frame; removals
  /// added in the meantime stay dirty.
  static void _scheduleDirtyClear(SchedulerBinding binding) {
    final epochs = Map<OverlayState, int>.of(_dirtyEpochs);
    binding.addPostFrameCallback((_) {
      epochs.forEach((overlay, epoch) {
        if (_dirtyEpochs[overlay] == epoch) {
          _dirtyEpochs.remove(overlay);
        }
      });
      _clearScheduled = false;
      if (_dirtyEpochs.isNotEmpty) {
        _scheduleDirtyClear(binding);
        binding.scheduleFrame();
      }
    });
    binding.scheduleFrame();
  }
}
