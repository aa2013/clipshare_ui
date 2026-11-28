import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/c_theme_context.dart';
import 'c_glass_surface.dart';

/// Toast severity levels.
enum CToastType { info, ok, warn, err }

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

/// Controller for managing active toast items in CToastHost.
class CToastController extends ChangeNotifier {
  final List<CToastItem> _items = [];
  int _seq = 0;

  List<CToastItem> get items => List.unmodifiable(_items);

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

  void dismiss(String id) {
    final before = _items.length;
    _items.removeWhere((e) => e.id == id);
    if (_items.length != before) notifyListeners();
  }
}

/// Glass toast stack host positioned at top or bottom of its parent Stack.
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
                    _ToastBubble(
                      item: items[i],
                      colors: colors,
                      radii: radii,
                      sp: sp,
                      shadows: shadows,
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
