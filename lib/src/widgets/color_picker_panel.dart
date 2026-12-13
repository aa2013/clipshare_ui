import 'package:material_ui/material_ui.dart';

import '../theme/theme_context.dart';
import 'button.dart';
import 'dialog_panel.dart';
import 'input.dart';

/// 饱和度/明度面板边长。
/// Side length of the saturation/value square.
const double _squareSize = 180;

/// 面板与色相条之间的间距。
/// Gap between the square and the hue bar.
const double _hueBarGap = 12;

/// 色相条宽度。
/// Hue bar width.
const double _hueBarWidth = 14;

/// 画布四周留白，给指示点越界留出绘制空间。
/// Canvas padding so indicators can overhang without clipping.
const double _canvasPadding = 8;

/// 方形指示点半径。
/// Square thumb radius.
const double _squareThumbRadius = 7;

/// 色相条指示点高度。
/// Hue thumb height.
const double _hueThumbHeight = 8;

/// 色相条指示点比色相条每侧外扩的宽度。
/// How far the hue thumb overhangs the bar on each side.
const double _hueThumbBleed = 3;

/// 色相渐变分段数量，每 60° 一档。
/// Hue gradient stops, one every 60 degrees.
const int _hueStops = 6;

/// 取色对话框面板宽度。
/// Color dialog panel width.
const double _dialogWidth = 280;

/// 数值输入行的行内间距。
/// Gap between numeric fields in a row.
const double _inputGap = 6;

/// 数值输入行左侧标签宽度。
/// Label column width in a numeric row.
const double _inputLabelWidth = 34;

/// 透明度色带高度。
/// Alpha bar height.
const double _alphaBarHeight = 14;

/// 透明度色带指示条宽度。
/// Alpha bar thumb width.
const double _alphaThumbWidth = 8;

/// 透明度色带棋盘格边长。
/// Checkerboard cell size inside the alpha bar.
const double _alphaCheckerCell = 6;

/// 拖拽命中的目标区域。
/// Region captured by a drag gesture.
enum CColorPickerRegion {
  /// 饱和度/明度面板。
  /// The saturation/value square.
  square,

  /// 色相条。
  /// The hue bar.
  hue,
}

/// 取色器几何：饱和度/明度面板、色相条与各自的换算。
/// Picker geometry: the S/V square, the hue bar, and their conversions.
///
/// 坐标系原点在画布左上角，色相 0° 位于色相条顶端并向下递增。
/// The origin is the canvas top-left; hue 0° sits at the hue bar's top and grows downward.
class CColorPickerGeometry {
  const CColorPickerGeometry({required this.square, required this.hueBar});

  factory CColorPickerGeometry.resolve() {
    final square = Rect.fromLTWH(
      _canvasPadding,
      _canvasPadding,
      _squareSize,
      _squareSize,
    );
    final hueBar = Rect.fromLTWH(
      square.right + _hueBarGap,
      _canvasPadding,
      _hueBarWidth,
      _squareSize,
    );
    return CColorPickerGeometry(square: square, hueBar: hueBar);
  }

  /// 饱和度/明度面板。
  /// The saturation/value square.
  final Rect square;

  /// 色相条。
  /// The hue bar.
  final Rect hueBar;

  /// 画布整体尺寸。
  /// Overall canvas size.
  Size get size => Size(
        hueBar.right + _canvasPadding,
        square.bottom + _canvasPadding,
      );

  /// 面板内的横坐标换算为饱和度，超出边界时收敛到 [0, 1]。
  /// Map an x inside the square to saturation, clamped to [0, 1].
  double saturationAt(Offset point) {
    return ((point.dx - square.left) / square.width).clamp(0.0, 1.0);
  }

  /// 面板内的纵坐标换算为明度，纵向自下而上递增。
  /// Map a y inside the square to value; it grows from bottom to top.
  double valueAt(Offset point) {
    return (1 - (point.dy - square.top) / square.height).clamp(0.0, 1.0);
  }

  /// 饱和度与明度换算为面板内的点。
  /// Map saturation and value to a point inside the square.
  Offset valuePoint(double saturation, double value) {
    return Offset(
      square.left + saturation.clamp(0.0, 1.0) * square.width,
      square.top + (1 - value.clamp(0.0, 1.0)) * square.height,
    );
  }

  /// 色相条内的纵坐标换算为色相，结果落在 [0, 360)。
  /// Map a y inside the hue bar to a hue in [0, 360).
  double hueAt(Offset point) {
    final ratio = ((point.dy - hueBar.top) / hueBar.height).clamp(0.0, 1.0);
    return (ratio * 360) % 360;
  }

  /// 色相换算为色相条上的点。
  /// Map a hue to a point on the hue bar.
  Offset huePoint(double hue) {
    final ratio = (hue % 360) / 360;
    return Offset(hueBar.center.dx, hueBar.top + ratio * hueBar.height);
  }

  /// 按落点判断拖拽目标：色相条改色相，面板改饱和度与明度。
  /// Resolve the drag region from the pointer: the bar edits hue, the square edits S/V.
  CColorPickerRegion regionAt(Offset point) {
    final split = (square.right + hueBar.left) / 2;
    return point.dx >= split ? CColorPickerRegion.hue : CColorPickerRegion.square;
  }
}

/// 取色面板：饱和度/明度方块 + 竖向色相条 + 数值输入。
/// Picker panel: S/V square, vertical hue bar, and numeric inputs.
///
/// 布局对齐 Web `<input type="color">`：方块是取色主力，色相条收窄到一侧；
/// 数值区提供 HEX、RGB/A、HSL 三种精确输入。
/// Layout follows the web color input: the square dominates, the hue bar is a
/// narrow strip on the side, and HEX/RGB(A)/HSL give exact entry.
///
/// 开启 [showAlpha] 时额外展示透明度色带，十六进制按 `#AARRGGBB` 处理；
/// 关闭时回传颜色恒为不透明。
/// With [showAlpha] an alpha bar is shown and hex uses `#AARRGGBB`; without it
/// every emitted color stays opaque.
class CColorPickerPanel extends StatefulWidget {
  const CColorPickerPanel({
    super.key,
    required this.color,
    required this.onChanged,
    this.showInputs = true,
    this.showAlpha = false,
  });

  final Color color;
  final ValueChanged<Color> onChanged;

  /// 是否在面板下方展示数值输入区。
  /// Whether to show the numeric input area below the picker.
  final bool showInputs;

  /// 是否启用透明度编辑；关闭时回传颜色恒为不透明。
  /// Whether alpha editing is enabled; disabled keeps every emitted color opaque.
  final bool showAlpha;

  @override
  State<CColorPickerPanel> createState() => _CColorPickerPanelState();
}

class _CColorPickerPanelState extends State<CColorPickerPanel> {
  final CColorPickerGeometry _geometry = CColorPickerGeometry.resolve();

  /// 取色画布自身节点：命中换算必须相对画布，而非含输入区的整个列。
  /// Node of the picker canvas; hit testing maps against the canvas, not the whole column.
  final GlobalKey _canvasKey = GlobalKey();

  late HSVColor _hsv;
  late final TextEditingController _hexCtrl;
  final FocusNode _hexFocus = FocusNode(debugLabel: 'CColorPickerHex');
  CColorPickerRegion _dragRegion = CColorPickerRegion.square;

  @override
  void initState() {
    super.initState();
    _hsv = _hsvOf(widget.color);
    _hexCtrl = TextEditingController(text: _hexText());
    _hexFocus.addListener(_onHexFocusChanged);
  }

  @override
  void didUpdateWidget(covariant CColorPickerPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showAlpha != oldWidget.showAlpha) {
      _hsv = _hsvOf(widget.color);
      _syncHexText();
      return;
    }
    if (widget.color == oldWidget.color) {
      return;
    }
    _adopt(widget.color);
    _syncHexText();
  }

  @override
  void dispose() {
    _hexFocus.removeListener(_onHexFocusChanged);
    _hexFocus.dispose();
    _hexCtrl.dispose();
    super.dispose();
  }

  /// 去掉 alpha 的 HSV 值。
  /// HSV of the color with alpha dropped.
  HSVColor _hsvOf(Color color) {
    final hsv = HSVColor.fromColor(color);
    return widget.showAlpha ? hsv : hsv.withAlpha(1);
  }

  /// 采用外部颜色，同时保住当前色相：纯黑、纯白与灰阶没有色相信息，
  /// 直接采用会让色相指示点跳回 0°，与用户刚选的色相不符。
  /// Adopt an external color while keeping the current hue: black, white, and
  /// grays carry no hue, so taking theirs would snap the indicator back to 0°.
  void _adopt(Color color) {
    final incoming = _hsvOf(color);
    _hsv = (incoming.saturation == 0 || incoming.value == 0)
        ? incoming.withHue(_hsv.hue)
        : incoming;
  }

  void _onHexFocusChanged() {
    if (!_hexFocus.hasFocus) {
      _syncHexText();
    }
  }

  /// 把当前色写回输入框；输入框聚焦时跳过，避免打断用户输入。
  /// Mirror the current color into the hex field unless the user is typing.
  void _syncHexText() {
    if (_hexFocus.hasFocus) {
      return;
    }
    final text = _hexText();
    if (_hexCtrl.text != text) {
      _hexCtrl.text = text;
    }
  }

  /// 透明度关闭时十六进制只含 RGB，开启时含 ARGB。
  /// Hex text carries RGB only when alpha is off, ARGB when it is on.
  String _hexText() {
    final color = _hsv.toColor();
    return widget.showAlpha ? colorToArgbHex(color) : colorToHex(color);
  }

  /// 统一回传：透明度关闭时强制为不透明。
  /// Single emit point; colors stay opaque when alpha editing is off.
  void _emit() {
    final color = _hsv.toColor();
    widget.onChanged(widget.showAlpha ? color : color.withAlpha(255));
  }

  /// 统一出口：更新本地色相并回传，保住灰阶下的色相。
  /// Single exit point: store the color and report it, preserving hue on grays.
  void _commit(Color color) {
    setState(() => _adopt(color));
    _syncHexText();
    _emit();
  }

  void _setHsv(HSVColor next) {
    setState(() => _hsv = next);
    _syncHexText();
    _emit();
  }

  void _applyHex(String raw) {
    final parsed = colorFromHex(raw);
    if (parsed == null) {
      return;
    }
    _commit(parsed);
  }

  /// 按通道改写 RGBA，未指定的通道保持当前值。
  /// Rewrite RGBA channels; unspecified channels keep their current value.
  void _applyRgb({int? red, int? green, int? blue, int? alpha}) {
    final argb = _hsv.toColor().toARGB32();
    final resolvedAlpha = widget.showAlpha ? alpha ?? (argb >> 24) & 0xFF : 255;
    _commit(
      Color.fromARGB(
        resolvedAlpha,
        red ?? (argb >> 16) & 0xFF,
        green ?? (argb >> 8) & 0xFF,
        blue ?? argb & 0xFF,
      ),
    );
  }

  /// 按分量改写 HSL；色相默认取当前 HSV 色相，避免灰阶下丢色相。
  /// Rewrite HSL components; hue defaults to the current HSV hue so grays keep it.
  void _applyHsl({double? hue, double? saturation, double? lightness}) {
    final hsl = HSLColor.fromColor(_hsv.toColor());
    final next = HSLColor.fromAHSL(
      widget.showAlpha ? _hsv.alpha : 1,
      hue ?? _hsv.hue,
      saturation ?? hsl.saturation,
      lightness ?? hsl.lightness,
    );
    _commit(next.toColor());
  }

  void _handleDrag(Offset local) {
    if (_dragRegion == CColorPickerRegion.hue) {
      _setHsv(_hsv.withHue(_geometry.hueAt(local)));
      return;
    }
    _setHsv(
      HSVColor.fromAHSV(
        1,
        _hsv.hue,
        _geometry.saturationAt(local),
        _geometry.valueAt(local),
      ),
    );
  }

  Offset _localOf(Offset globalPosition) {
    final box = _canvasKey.currentContext!.findRenderObject() as RenderBox;
    return box.globalToLocal(globalPosition);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;
    final sp = context.cSpacings;
    final color = _hsv.toColor();
    final argb = color.toARGB32();
    final hsl = HSLColor.fromColor(color);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
              final local = _localOf(details.globalPosition);
              _dragRegion = _geometry.regionAt(local);
              _handleDrag(local);
            },
            onPanStart: (details) {
              _dragRegion = _geometry.regionAt(
                _localOf(details.globalPosition),
              );
            },
            onPanUpdate: (details) {
              _handleDrag(_localOf(details.globalPosition));
            },
            child: SizedBox(
              key: _canvasKey,
              width: _geometry.size.width,
              height: _geometry.size.height,
              child: CustomPaint(
                painter: _ColorPickerPainter(
                  hsv: _hsv,
                  geometry: _geometry,
                  squareRadius: radii.sm,
                  hueBarRadius: _hueBarWidth / 2,
                ),
              ),
            ),
          ),
        ),
        if (widget.showAlpha) ...[
          SizedBox(height: sp.sp2),
          Center(
            child: _AlphaBar(
              width: _geometry.size.width,
              alpha: _hsv.alpha,
              color: color,
              onChanged: (value) => _setHsv(_hsv.withAlpha(value)),
            ),
          ),
        ],
        if (widget.showInputs) ...[
          SizedBox(height: sp.sp3),
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: radii.borderSm,
                  border: Border.all(color: colors.line),
                ),
                child: CustomPaint(
                  painter: const _CheckerPainter(),
                  child: ColoredBox(color: color),
                ),
              ),
              SizedBox(width: sp.sp2),
              Expanded(
                child: CInput(
                  controller: _hexCtrl,
                  focusNode: _hexFocus,
                  mono: true,
                  placeholder: widget.showAlpha ? '#AARRGGBB' : '#RRGGBB',
                  onChanged: _applyHex,
                  onSubmitted: _applyHex,
                ),
              ),
            ],
          ),
          SizedBox(height: sp.sp2),
          _NumberRow(
            label: widget.showAlpha ? 'RGBA' : 'RGB',
            fields: [
              _NumberField(
                value: (argb >> 16) & 0xFF,
                max: 255,
                onChanged: (value) => _applyRgb(red: value),
              ),
              _NumberField(
                value: (argb >> 8) & 0xFF,
                max: 255,
                onChanged: (value) => _applyRgb(green: value),
              ),
              _NumberField(
                value: argb & 0xFF,
                max: 255,
                onChanged: (value) => _applyRgb(blue: value),
              ),
              if (widget.showAlpha)
                _NumberField(
                  value: (argb >> 24) & 0xFF,
                  max: 255,
                  onChanged: (value) => _applyRgb(alpha: value),
                ),
            ],
          ),
          SizedBox(height: _inputGap),
          _NumberRow(
            label: 'HSL',
            fields: [
              _NumberField(
                value: _hsv.hue.round() % 360,
                max: 359,
                onChanged: (value) => _applyHsl(hue: value.toDouble()),
              ),
              _NumberField(
                value: (hsl.saturation * 100).round(),
                max: 100,
                onChanged: (value) =>
                    _applyHsl(saturation: value / 100),
              ),
              _NumberField(
                value: (hsl.lightness * 100).round(),
                max: 100,
                onChanged: (value) => _applyHsl(lightness: value / 100),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// 透明度色带：棋盘格底 + 透明到当前色的渐变 + 可拖动指示条。
/// Alpha bar with a checkerboard base, a transparent-to-color gradient,
/// and a draggable thumb.
class _AlphaBar extends StatelessWidget {
  const _AlphaBar({
    required this.width,
    required this.alpha,
    required this.color,
    required this.onChanged,
  });

  final double width;
  final double alpha;
  final Color color;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final radii = context.cRadii;

    return SizedBox(
      width: width,
      height: _alphaBarHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          /// 把指针位置换算为 0..1 的透明度。
          /// Map the pointer position to a 0..1 alpha value.
          void update(Offset local) {
            final barWidth = constraints.maxWidth;
            if (barWidth <= 0) {
              return;
            }
            onChanged((local.dx / barWidth).clamp(0.0, 1.0));
          }

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) => update(details.localPosition),
            onHorizontalDragStart: (details) => update(details.localPosition),
            onHorizontalDragUpdate: (details) =>
                update(details.localPosition),
            child: CustomPaint(
              painter: _AlphaBarPainter(
                alpha: alpha,
                color: color,
                radius: radii.sm,
                borderColor: colors.line,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 透明度色带绘制：棋盘格、渐变与指示条。
/// Alpha bar painter: checkerboard, gradient, and thumb.
class _AlphaBarPainter extends CustomPainter {
  const _AlphaBarPainter({
    required this.alpha,
    required this.color,
    required this.radius,
    required this.borderColor,
  });

  final double alpha;
  final Color color;
  final double radius;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    canvas.save();
    canvas.clipRRect(rrect);
    _paintCheckerboard(canvas, rect, _alphaCheckerCell);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withAlpha(0), color.withAlpha(255)],
        ).createShader(rect),
    );
    canvas.restore();
    canvas.drawRRect(
      rrect.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = borderColor,
    );

    final position = alpha.clamp(0.0, 1.0) * size.width;
    final center = Offset(
      position.clamp(_alphaThumbWidth / 2, size.width - _alphaThumbWidth / 2),
      size.height / 2,
    );
    final thumb = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: _alphaThumbWidth,
        height: size.height + 6,
      ),
      const Radius.circular(_alphaThumbWidth / 2),
    );
    canvas.drawRRect(
      thumb.inflate(1),
      Paint()
        ..color = const Color(0x33000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRRect(thumb, Paint()..color = Colors.white);
    canvas.drawRRect(
      thumb.deflate(0.5),
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _AlphaBarPainter oldDelegate) {
    return oldDelegate.alpha != alpha ||
        oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.borderColor != borderColor;
  }
}

/// 棋盘格底色，用于展示半透明颜色。
/// Checkerboard base used behind translucent colors.
class _CheckerPainter extends CustomPainter {
  const _CheckerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    _paintCheckerboard(canvas, Offset.zero & size, _alphaCheckerCell);
  }

  @override
  bool shouldRepaint(covariant _CheckerPainter oldDelegate) => false;
}

/// 铺满棋盘格：先画浅色底，再按行列奇偶补深色格。
/// Fill a checkerboard: light base first, then dark cells on odd rows/columns.
void _paintCheckerboard(Canvas canvas, Rect rect, double cell) {
  canvas.drawRect(rect, Paint()..color = const Color(0xFFFFFFFF));
  final dark = Paint()..color = const Color(0xFFD9D9D9);
  final columns = (rect.width / cell).ceil();
  final rows = (rect.height / cell).ceil();
  for (var row = 0; row < rows; row++) {
    for (var column = 0; column < columns; column++) {
      if ((row + column).isEven) {
        continue;
      }
      canvas.drawRect(
        Rect.fromLTWH(
          rect.left + column * cell,
          rect.top + row * cell,
          cell,
          cell,
        ),
        dark,
      );
    }
  }
}

/// 一行数值输入：左侧标签加等宽字段。
/// A numeric row: a label plus evenly sized fields.
class _NumberRow extends StatelessWidget {
  const _NumberRow({required this.label, required this.fields});

  final String label;
  final List<Widget> fields;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        SizedBox(
          width: _inputLabelWidth,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: colors.muted),
          ),
        ),
        for (var i = 0; i < fields.length; i++) ...[
          if (i > 0) SizedBox(width: _inputGap),
          Expanded(child: fields[i]),
        ],
      ],
    );
  }
}

/// 整数输入框：聚焦期间不覆盖用户输入，失焦时归一到当前值。
/// Integer field that leaves the text alone while focused and normalizes on blur.
class _NumberField extends StatefulWidget {
  const _NumberField({
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final int value;

  /// 允许的上限，超出的输入被钳制。
  /// Upper bound; larger input is clamped.
  final int max;
  final ValueChanged<int> onChanged;

  @override
  State<_NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<_NumberField> {
  late final TextEditingController _ctrl;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value.toString());
    _focus = FocusNode()..addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant _NumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus) {
      _write(widget.value);
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChanged);
    _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_focus.hasFocus) {
      _write(widget.value);
    }
  }

  void _write(int value) {
    final text = value.toString();
    if (_ctrl.text != text) {
      _ctrl.text = text;
    }
  }

  void _onChanged(String raw) {
    final parsed = int.tryParse(raw.trim());
    if (parsed == null) {
      return;
    }
    widget.onChanged(parsed.clamp(0, widget.max));
  }

  @override
  Widget build(BuildContext context) {
    return CInput(
      controller: _ctrl,
      focusNode: _focus,
      mono: true,
      onChanged: _onChanged,
    );
  }
}

/// 取色器绘制：饱和度/明度方块、色相条与两个指示点。
/// Paints the S/V square, the hue bar, and both indicators.
class _ColorPickerPainter extends CustomPainter {
  const _ColorPickerPainter({
    required this.hsv,
    required this.geometry,
    required this.squareRadius,
    required this.hueBarRadius,
  });

  final HSVColor hsv;
  final CColorPickerGeometry geometry;
  final double squareRadius;
  final double hueBarRadius;

  @override
  void paint(Canvas canvas, Size size) {
    _paintSquare(canvas);
    _paintHueBar(canvas);
    _paintSquareThumb(
      canvas,
      geometry.valuePoint(hsv.saturation, hsv.value),
      // 指示点始终用不透明色，避免半透明时与面板背景叠色看不清。
      // Keep the thumb opaque so a translucent color stays readable.
      hsv.toColor().withAlpha(255),
    );
    _paintHueThumb(canvas, geometry.huePoint(hsv.hue));
  }

  void _paintSquare(Canvas canvas) {
    final rect = geometry.square;
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(squareRadius),
    );
    canvas.save();
    canvas.clipRRect(rrect);
    // 底色为当前色相的纯色，横向叠白降饱和，纵向叠黑降明度。
    // Base is the pure hue; white overlay lowers saturation and black overlay lowers value.
    canvas.drawRect(
      rect,
      Paint()..color = HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor(),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.white, Color(0x00FFFFFF)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00000000), Colors.black],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
    canvas.restore();
  }

  void _paintHueBar(Canvas canvas) {
    final rect = geometry.hueBar;
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(hueBarRadius),
    );
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            for (var i = 0; i <= _hueStops; i++)
              HSVColor.fromAHSV(
                1,
                (i * 360 / _hueStops) % 360,
                1,
                1,
              ).toColor(),
          ],
        ).createShader(rect),
    );
    canvas.restore();
  }

  void _paintSquareThumb(Canvas canvas, Offset center, Color fill) {
    canvas.drawCircle(
      center,
      _squareThumbRadius + 1,
      Paint()
        ..color = const Color(0x33000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawCircle(center, _squareThumbRadius, Paint()..color = fill);
    canvas.drawCircle(
      center,
      _squareThumbRadius,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _paintHueThumb(Canvas canvas, Offset center) {
    final rect = Rect.fromCenter(
      center: center,
      width: geometry.hueBar.width + _hueThumbBleed * 2,
      height: _hueThumbHeight,
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(_hueThumbHeight / 2),
    );
    canvas.drawRRect(
      rrect.inflate(1),
      Paint()
        ..color = const Color(0x33000000)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _ColorPickerPainter oldDelegate) {
    return oldDelegate.hsv != hsv ||
        oldDelegate.geometry.square != geometry.square ||
        oldDelegate.geometry.hueBar != geometry.hueBar;
  }
}

/// 把颜色格式化为 `#RRGGBB`（丢弃 alpha）。
/// Formats a color as `#RRGGBB`, dropping alpha.
String colorToHex(Color color) {
  final rgb = color.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// 把颜色格式化为 `#AARRGGBB`（保留 alpha）。
/// Formats a color as `#AARRGGBB`, keeping alpha.
String colorToArgbHex(Color color) {
  final argb = color.toARGB32();
  return '#${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';
}

/// 解析 `#RGB`、`#RRGGBB` 或 `#AARRGGBB` 形式的十六进制颜色。
/// Parses hex colors in `#RGB`, `#RRGGBB`, or `#AARRGGBB` form.
///
/// 井号可省略；格式非法时返回 null。
/// The leading `#` is optional; returns null for invalid input.
Color? colorFromHex(String input) {
  final raw = input.trim().replaceFirst('#', '');
  if (!RegExp(r'^[0-9a-fA-F]+$').hasMatch(raw)) {
    return null;
  }
  final expanded = raw.length == 3
      ? raw.split('').map((char) => '$char$char').join()
      : raw;
  if (expanded.length != 6 && expanded.length != 8) {
    return null;
  }
  final value = int.parse(expanded, radix: 16);
  return Color(expanded.length == 6 ? 0xFF000000 | value : value);
}

/// 打开取色对话框，确认时返回所选颜色，取消返回 null。
/// Opens the picker dialog; returns the picked color, or null when cancelled.
///
/// 遮罩与进出场沿用主题 token；按钮文案取 [MaterialLocalizations]，
/// 随应用语言自动本地化。
/// The scrim and transitions use theme tokens; button labels come from
/// [MaterialLocalizations] and follow the app locale.
Future<Color?> showCColorPickerDialog(
  BuildContext context, {
  required Color initialColor,
  String title = 'Custom color',
  bool showAlpha = false,
}) {
  final colors = context.appColors;
  final material = context.cMaterial;
  final motion = context.cMotion;
  final localizations = MaterialLocalizations.of(context);
  return showGeneralDialog<Color>(
    context: context,
    barrierDismissible: true,
    barrierLabel: localizations.modalBarrierDismissLabel,
    barrierColor: colors.resolveScrim(material.resolveBlur(null)),
    transitionDuration: motion.overlay,
    pageBuilder: (dialogContext, animation, secondaryAnimation) {
      return _ColorPickerDialog(
        initialColor: initialColor,
        title: title,
        cancelText: localizations.cancelButtonLabel,
        confirmText: localizations.okButtonLabel,
        showAlpha: showAlpha,
      );
    },
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: motion.easeInOut,
        reverseCurve: motion.easeInOut,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// 取色对话框内容：持有草稿色，确认时回传，取消回传 null。
/// Dialog body that owns the draft color and reports it on confirm.
class _ColorPickerDialog extends StatefulWidget {
  const _ColorPickerDialog({
    required this.initialColor,
    required this.title,
    required this.cancelText,
    required this.confirmText,
    required this.showAlpha,
  });

  final Color initialColor;
  final String title;
  final String cancelText;
  final String confirmText;
  final bool showAlpha;

  @override
  State<_ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends State<_ColorPickerDialog> {
  late Color _draft = widget.initialColor;

  @override
  Widget build(BuildContext context) {
    return CDialogPanel(
      title: widget.title,
      maxWidth: _dialogWidth,
      body: CColorPickerPanel(
        color: _draft,
        showAlpha: widget.showAlpha,
        onChanged: (color) => setState(() => _draft = color),
      ),
      actions: [
        CButton(
          label: widget.cancelText,
          tone: CButtonTone.plain,
          onPressed: () => Navigator.of(context).pop(),
        ),
        CButton(
          label: widget.confirmText,
          onPressed: () => Navigator.of(context).pop(_draft),
        ),
      ],
    );
  }
}
