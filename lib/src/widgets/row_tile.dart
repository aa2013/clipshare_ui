import 'package:flutter/material.dart';

import '../theme/theme_context.dart';

/// 可按压行瓦片：Material + InkWell 按压宿主 + hover/选中底色。
/// 菜单、列表行用即时 tint（animated: false）；swatch 行、弹窗选项行用
/// micro 动画 tint（animated: true）——动画模式下 hover 与选中是两个不同
/// 色相，各拆一层做纯 alpha ramp：单容器 Color.lerp 交叉渐变的中帧会把
/// 两色 RGB 对半混出深灰（CSS 预乘插值无此问题）。
class CRowTile extends StatefulWidget {
  const CRowTile({
    super.key,
    required this.child,
    this.onTap,
    this.radius,
    this.height,
    this.minHeight,
    this.padding,
    this.hoverTint,
    this.selected = false,
    this.selectedTint,
    this.splashColor,
    this.animated = false,
    this.onHoverChanged,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// InkWell.borderRadius 只收严格 BorderRadius，装饰层直接复用同值
  final BorderRadius? radius;
  final double? height;
  final double? minHeight;
  final EdgeInsetsGeometry? padding;

  /// hover 底色；null = 无 hover 底（hover 状态仍经 [onHoverChanged] 上抛）
  final Color? hoverTint;
  final bool selected;

  /// 选中底色；null = 无选中底
  final Color? selectedTint;

  /// 按压水波纹色；null = 无水波纹
  final Color? splashColor;
  final bool animated;
  final ValueChanged<bool>? onHoverChanged;

  @override
  State<CRowTile> createState() => _CRowTileState();
}

class _CRowTileState extends State<CRowTile> {
  bool _hovered = false;

  void _handleHover(bool value) {
    if (_hovered == value) return;
    setState(() => _hovered = value);
    widget.onHoverChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final motion = context.cMotion;
    final radius = widget.radius;

    Widget content = widget.child;
    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }

    // 底色层（外 hover、内选中）
    if (widget.animated) {
      final hoverTint = widget.hoverTint;
      final selectedTint = widget.selectedTint;
      if (hoverTint != null) {
        content = AnimatedContainer(
          duration: motion.micro,
          curve: motion.ease,
          decoration: BoxDecoration(
            color: _hovered && !widget.selected
                ? hoverTint
                : hoverTint.withValues(alpha: 0),
            borderRadius: radius,
          ),
          child: content,
        );
      }
      if (selectedTint != null) {
        content = AnimatedContainer(
          duration: motion.micro,
          curve: motion.ease,
          decoration: BoxDecoration(
            color: widget.selected
                ? selectedTint
                : selectedTint.withValues(alpha: 0),
            borderRadius: radius,
          ),
          child: content,
        );
      }
    } else {
      // 即时档：选中优先，其次 hover
      final tint = widget.selected && widget.selectedTint != null
          ? widget.selectedTint!
          : _hovered && widget.hoverTint != null
          ? widget.hoverTint!
          : Colors.transparent;
      content = Container(
        decoration: BoxDecoration(color: tint, borderRadius: radius),
        child: content,
      );
    }

    if (widget.minHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(minHeight: widget.minHeight!),
        child: content,
      );
    }
    if (widget.height != null) {
      content = SizedBox(height: widget.height, child: content);
    }

    final trackHover =
        widget.hoverTint != null || widget.onHoverChanged != null;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: radius,
        splashFactory: widget.splashColor != null
            ? InkRipple.splashFactory
            : NoSplash.splashFactory,
        splashColor: widget.splashColor ?? Colors.transparent,
        highlightColor: Colors.transparent,
        // hover 底一律由外层底色层负责，InkWell 自身不出 hover 底
        hoverColor: Colors.transparent,
        onHover: trackHover ? _handleHover : null,
        onTap: widget.onTap,
        child: content,
      ),
    );
  }
}
