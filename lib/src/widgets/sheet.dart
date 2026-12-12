import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/surface_scope.dart';
import '../theme/theme_context.dart';
import 'overlay.dart';

/// 移动端底部面板，带顶部握把。
/// Mobile bottom sheet with a top grip handle.
class CSheet extends StatefulWidget {
  const CSheet({
    super.key,
    required this.open,
    required this.child,
    this.onClose,
    this.maxHeightRatio = defaultMaxHeightRatio,
    this.maxWidth = double.infinity,
    this.scrollable = true,
    this.useBlur,
    this.useGradient,
  });

  /// 面板最大高度占宿主高度比例的默认值。
  /// Default max sheet height as a fraction of the host height.
  static const double defaultMaxHeightRatio = 0.76;

  final bool open;
  final Widget child;
  final VoidCallback? onClose;

  /// 面板最大高度占宿主高度的比例。
  /// Max sheet height as a fraction of the host height.
  final double maxHeightRatio;

  /// 面板最大宽度，超出后在宿主内水平居中；宽屏宿主下用它避免面板通栏。
  /// Max sheet width, centered in the host once exceeded; keeps the sheet
  /// from spanning wide hosts.
  final double maxWidth;

  /// 是否由面板滚动正文。
  ///
  /// 正文含需要自行滚动的区域（列表、编辑器等）时关闭，由正文在剩余高度内滚动。
  /// Whether the sheet scrolls its body.
  ///
  /// Turn off when the body has areas that scroll themselves (lists,
  /// editors); the body then scrolls within the remaining height.
  final bool scrollable;

  final bool? useBlur;
  final bool? useGradient;

  @override
  State<CSheet> createState() => _CSheetState();
}

class _CSheetState extends State<CSheet> {
  /// 首帧保持收起，挂载后再播放打开动画。
  /// Keeps the first frame hidden and starts opening after mounting.
  var _firstFrameShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() => _firstFrameShown = true);
      }
    });
  }

  /// 面板底部留白：设计内缩加上系统手势区、导航栏或键盘占用的高度。
  /// Bottom inset: the design inset plus the system gesture area, nav bar
  /// or keyboard.
  double _bottomInset(BuildContext context) {
    final media = MediaQuery.of(context);
    final system = math.max(media.padding.bottom, media.viewInsets.bottom);
    return context.cSpacings.sp2 + system;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final motion = context.cMotion;
    final material = context.cMaterial;
    final gradientEnabled = material.resolveGradient(widget.useGradient);
    final bodyPadding = EdgeInsets.fromLTRB(sp.sp5, sp.sp4, sp.sp5, sp.sp5);

    // 位移与背景共用开合进度。
    // Translation and backdrop share the opening and closing progress.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: widget.open && _firstFrameShown ? 1 : 0),
      duration: motion.overlay,
      curve: motion.ease,
      builder: (context, progress, child) {
        return COverlay(
          open: widget.open,
          progress: progress,
          variant: COverlayVariant.sheet,
          onClose: widget.onClose,
          useBlur: widget.useBlur,
          child: ClipRect(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bottomInset = _bottomInset(context);
                final maxH = constraints.maxHeight * widget.maxHeightRatio;
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: sp.sp2),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedSlide(
                      offset: Offset(0, 1 - progress),
                      duration: Duration.zero,
                      curve: Curves.linear,
                      // 滑动盒 = 面板 + 底部留白：面板停靠在留白之上，收起时位移一个
                      // 盒高后面板顶边恰好落在宿主底边之外。
                      // The sliding box is the panel plus the bottom inset: the
                      // panel docks above the inset, and one full-height slide
                      // puts its top edge right outside the host.
                      child: Padding(
                        padding: EdgeInsets.only(bottom: bottomInset),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: maxH,
                            maxWidth: widget.maxWidth,
                          ),
                          // 底部弹层与弹窗同为渐变底，中性 hover 需用同族着色。
                          // The sheet shares the dialog's gradient surface.
                          child: CSurfaceScope(
                            neutralHoverColor: colors.brandHoverBg,
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: colors.resolveOverlayGradient(
                                  useGradient: gradientEnabled,
                                ),
                                borderRadius: radii.borderOverlay,
                                boxShadow: shadows.overlay,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SizedBox(height: sp.sp2),
                                  Container(
                                    width: 36,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: colors.line2,
                                      borderRadius: radii.borderFull,
                                    ),
                                  ),
                                  Flexible(
                                    child: widget.scrollable
                                        ? SingleChildScrollView(
                                            padding: bodyPadding,
                                            child: widget.child,
                                          )
                                        : Padding(
                                            padding: bodyPadding,
                                            child: widget.child,
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
