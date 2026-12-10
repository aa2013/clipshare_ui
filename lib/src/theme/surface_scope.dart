import 'package:material_ui/material_ui.dart';

/// 底材作用域：向子树声明当前所在表面的配色约定。
///
/// 蓝紫渐变面板（弹窗、抽屉、底部弹层）上，中性灰的 hover 填充会压出
/// 一块脏灰，需要换成与面板同色系的低透明度着色。面板在这里声明一次，
/// 内部按钮等中性交互元素据此取色，无需每个调用点各自覆盖。
/// Surface scope declaring color conventions for a subtree.
///
/// On blue-violet gradient panels (dialogs, drawers, sheets) a neutral grey
/// hover fill reads as a dirty patch and needs a low-alpha tint from the
/// panel's own hue family. The panel declares it once here and neutral
/// interactive elements inside resolve to it, so call sites stay unaware.
class CSurfaceScope extends InheritedWidget {
  const CSurfaceScope({
    super.key,
    required this.neutralHoverColor,
    required super.child,
  });

  /// 当前表面上中性交互元素（plain 按钮、图标按钮）的 hover 底色。
  /// Hover fill for neutral interactive elements on this surface.
  final Color neutralHoverColor;

  /// 读取最近的底材声明；不在任何声明内时返回 null，调用方回退到默认色。
  /// Reads the nearest surface declaration; null when absent.
  static CSurfaceScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CSurfaceScope>();
  }

  @override
  bool updateShouldNotify(CSurfaceScope oldWidget) {
    return oldWidget.neutralHoverColor != neutralHoverColor;
  }
}
