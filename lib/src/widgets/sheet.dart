import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/surface_scope.dart';
import '../theme/theme_context.dart';
import 'frame_drain.dart';
import 'overlay.dart';

/// 移动端底部面板，带顶部握把。
///
/// 传入 [onClose] 时握把条可拖动关闭：拖动双向跟手，回拖可恢复，全开时不再
/// 扩增；松手进度低于一半或向下甩动速度超过阈值即回调 [onClose]，否则回弹
/// 到全开。
/// Mobile bottom sheet with a top grip.
///
/// With [onClose] set, the grip band can be dragged to close: the panel
/// follows the pointer both ways, dragging back restores it and it never
/// expands past fully open. Releasing below half progress or above the
/// downward fling velocity threshold calls [onClose], otherwise it springs
/// back open.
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

  /// 顶部拖拽条高度：覆盖握把及其上下留白。
  /// Height of the top drag band covering the grip and its padding.
  static const double _dragBandHeight = 32;

  /// 松手后进度低于该值判定为关闭。
  /// Release below this progress dismisses the sheet.
  static const double _dismissProgress = 0.5;

  /// 松手时向下速度超过该值判定为关闭，单位为逻辑像素每秒。
  /// Downward release velocity above this value dismisses the sheet, in
  /// logical pixels per second.
  static const double _dismissVelocity = 700;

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

class _CSheetState extends State<CSheet> with SingleTickerProviderStateMixin {
  /// 开合进度：1 完全展开，0 完全滑出宿主。
  /// Opening progress: 1 fully expanded, 0 fully off the host.
  late final AnimationController _controller;

  /// 面板渲染盒，用于读取实际高度折算拖动距离。
  /// Panel render box; its actual height maps drag distance to progress.
  final _panelKey = GlobalKey();

  /// 本次拖动对应的滑出距离，在拖动开始时测量。
  /// Slide extent of the current drag, measured at drag start.
  double _dragExtent = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, value: 0);
    _controller.addStatusListener(_onSettled);
    // 首帧保持收起，挂载后再播放打开动画。
    // Keeps the first frame hidden and starts opening after mounting.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (widget.open) {
        _animateTo(1);
      }
    });
  }

  @override
  void didUpdateWidget(covariant CSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.open != widget.open) {
      _animateTo(widget.open ? 1 : 0);
    }
  }

  @override
  void dispose() {
    if (_controller.value > 0) {
      // 面板仍可见时被直接卸载，没有机会等到动画归位，在这里排水。
      // The sheet was unmounted while still visible and will never settle; drain here.
      drainFrames();
    }
    _controller.dispose();
    super.dispose();
  }

  /// 开合动画到位时排水，让遮罩模糊与进场图层占用的整页离屏纹理到期。
  /// Drains once the open/close animation settles so the window-sized offscreen
  /// textures used by the scrim blur and the entering layers expire.
  void _onSettled(AnimationStatus status) {
    if (status != AnimationStatus.completed && status != AnimationStatus.dismissed) {
      return;
    }
    drainFrames();
  }

  /// 播放到目标进度；打开、回弹与关闭共用同一时长与缓动。
  /// Animates to the target progress, sharing the open/close motion.
  void _animateTo(double target) {
    final motion = context.cMotion;
    _controller.animateTo(
      target,
      duration: motion.overlay,
      curve: motion.ease,
    );
  }

  /// 面板底部留白：设计内缩加上系统手势区、导航栏或键盘占用的高度。
  /// Bottom inset: the design inset plus the system gesture area, nav bar
  /// or keyboard.
  double _bottomInset(BuildContext context) {
    final media = MediaQuery.of(context);
    final system = math.max(media.padding.bottom, media.viewInsets.bottom);
    return context.cSpacings.sp2 + system;
  }

  /// 折算拖动用的滑出距离：面板实际高度加底部留白。
  /// Slide extent used by drags: the actual panel height plus bottom inset.
  double _slideExtent() {
    final panelBox = _panelKey.currentContext?.findRenderObject() as RenderBox?;
    final panelHeight = panelBox?.size.height ?? 0;
    return panelHeight + _bottomInset(context);
  }

  /// 拖动开始：停下进行中的动画并记录滑出距离。
  /// Drag start: stops the running animation and records the slide extent.
  void _onDragStart(DragStartDetails details) {
    _controller.stop();
    _dragExtent = _slideExtent();
  }

  /// 双向跟手：向下拉降低进度，向上拖回提升进度，上限为全开。
  /// Follows the pointer both ways: downward drags lower the progress,
  /// dragging back up raises it, capped at fully open.
  void _onDragUpdate(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    if (delta == 0 || _dragExtent <= 0) {
      return;
    }
    final next = _controller.value - delta / _dragExtent;
    _controller.value = next.clamp(0.0, 1.0).toDouble();
  }

  /// 松手：越阈值回调 onClose，否则回弹到全开。
  /// Drag end: calls onClose past the threshold, otherwise bounces back open.
  void _onDragEnd(DragEndDetails details) {
    final progress = _controller.value;
    final velocity = details.primaryVelocity ?? 0;
    final underProgress = progress < CSheet._dismissProgress;
    final overVelocity = velocity > CSheet._dismissVelocity;
    if (!underProgress && !overVelocity) {
      _animateTo(1);
      return;
    }
    widget.onClose?.call();
    // 宿主未随之收起时补回全开，避免面板停在半途。
    // Restores the sheet when the host does not actually close, so the panel
    // never rests half open.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      if (widget.open && _controller.value < 1) {
        _animateTo(1);
      }
    });
  }

  /// 拖动被取消：回弹到全开。
  /// Drag cancelled: bounces back open.
  void _onDragCancel() {
    _animateTo(1);
  }

  /// 握把拖拽条；无 onClose 时禁用手势，与点击遮罩关闭的语义一致。
  /// Grip drag band; the gesture is disabled without onClose, matching the
  /// scrim tap semantics.
  Widget? _buildDragBand() {
    if (widget.onClose == null) {
      return null;
    }
    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: CSheet._dragBandHeight,
      child: GestureDetector(
        // 半透明命中：拖动参与手势竞争，空白处点击仍可落到正文。
        // Translucent hit test: the band competes for drags while taps still
        // reach the body.
        behavior: HitTestBehavior.translucent,
        onVerticalDragStart: _onDragStart,
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        onVerticalDragCancel: _onDragCancel,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final shadows = context.cShadows;
    final material = context.cMaterial;
    final gradientEnabled = material.resolveGradient(widget.useGradient);
    final bodyPadding = EdgeInsets.fromLTRB(sp.sp5, sp.sp4, sp.sp5, sp.sp5);
    final dragBand = _buildDragBand();

    // 位移、遮罩与模糊共用同一开合进度。
    // Translation, scrim and blur share one opening progress.
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final progress = _controller.value;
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
                              key: _panelKey,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: colors.resolveOverlayGradient(
                                  useGradient: gradientEnabled,
                                ),
                                borderRadius: radii.borderOverlay,
                                boxShadow: shadows.overlay,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                children: [
                                  SizedBox(
                                    width: double.infinity,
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
                                  ?dragBand,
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
