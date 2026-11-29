import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import 'glass_surface.dart';
import 'pop_transition.dart';

/// 通知严重级别。
/// Toast severity levels.
enum CToastType { info, ok, warn, err }

/// 通知数据模型。
/// Toast notification model.
class CToastItem {
  const CToastItem({
    required this.id,
    required this.message,
    this.type = CToastType.info,
  });

  final String id;
  final String message;
  final CToastType type;
}

/// 管理活动通知的控制器。
/// Controller managing active toast items.
class CToastController extends ChangeNotifier {
  final List<CToastItem> _items = [];
  final Set<String> _exiting = {};
  int _seq = 0;

  List<CToastItem> get items => List.unmodifiable(_items);

  bool isExiting(String id) => _exiting.contains(id);

  void show(
    String message, {
    CToastType type = CToastType.info,
    Duration duration = const Duration(milliseconds: 2600),
  }) {
    final id = 'toast_${_seq++}';
    _items.add(CToastItem(id: id, message: message, type: type));
    notifyListeners();
    Timer(duration, () => dismiss(id));
  }

  /// 标记退场动画，动画完由宿主回调 [finalizeDismiss] 移除。
  /// Marks the exit animation; the host removes via [finalizeDismiss].
  void dismiss(String id) {
    if (_exiting.contains(id)) return;
    if (!_items.any((e) => e.id == id)) return;
    _exiting.add(id);
    notifyListeners();
  }

  void finalizeDismiss(String id) {
    final before = _items.length;
    _items.removeWhere((e) => e.id == id);
    _exiting.remove(id);
    if (_items.length != before) notifyListeners();
  }
}

/// 毛玻璃通知堆叠宿主。
/// Glass toast stack host.
class CToastHost extends StatelessWidget {
  const CToastHost({
    super.key,
    required this.controller,
    this.alignment = Alignment.bottomCenter,
    this.padding,
  });

  final CToastController controller;
  final Alignment alignment;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final motion = context.cMotion;
    final fromTop = alignment.y < 0;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.items;
        if (items.isEmpty) return const SizedBox.shrink();

        return IgnorePointer(
          child: Align(
            alignment: alignment,
            child: Padding(
              padding: padding ?? EdgeInsets.all(sp.sp4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) SizedBox(height: sp.sp2),
                    CPopTransition(
                      open: !controller.isExiting(items[i].id),
                      enter: CPopSpec(
                        duration: motion.microLg,
                        curve: motion.easePop,
                        offset: Offset(0, fromTop ? -10 : 10),
                      ),
                      exit: CPopSpec(
                        duration: motion.microLg,
                        curve: motion.ease,
                        offset: Offset(0, fromTop ? -8 : 8),
                      ),
                      onExited: () => controller.finalizeDismiss(items[i].id),
                      child: _ToastBubble(
                        item: items[i],
                        colors: colors,
                        radii: radii,
                        sp: sp,
                        shadows: shadows,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ToastBubble extends StatelessWidget {
  const _ToastBubble({
    required this.item,
    required this.colors,
    required this.radii,
    required this.sp,
    required this.shadows,
  });

  final CToastItem item;
  final dynamic colors;
  final dynamic radii;
  final dynamic sp;
  final dynamic shadows;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color iconColor) = switch (item.type) {
      CToastType.ok => (Icons.check_circle, colors.success as Color),
      CToastType.err => (Icons.error, colors.danger as Color),
      CToastType.warn => (Icons.warning, colors.warning as Color),
      CToastType.info => (Icons.info, colors.info as Color),
    };

    return CGlassSurface(
      borderRadius: radii.borderFull,
      boxShadow: shadows.pop,
      padding: EdgeInsets.symmetric(horizontal: sp.sp3, vertical: sp.sp2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: sp.iconSm, color: iconColor),
          SizedBox(width: sp.sp2),
          Flexible(
            child: Text(
              item.message,
              style: TextStyle(fontSize: 13, color: colors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
