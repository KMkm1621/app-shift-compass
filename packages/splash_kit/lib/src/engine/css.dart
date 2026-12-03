import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'paint.dart';
import 'timeline.dart';

// CSS look-alikes the HTML splashes use often: box shadows, gradients,
// background layers, inset shadows, filters and static clip-paths — written
// once so every port draws them the way Chrome does.

/// JS `n.toFixed(digits)` read back as a number: the HTML writes many
/// positions, offsets and path numbers that way, and the port uses the same.
double toFixed(double v, [int digits = 1]) => double.parse(v.toStringAsFixed(digits));

/// JS `Math.round(x)`: halves round up, also below zero (−2.5 → −2), unlike
/// Dart's `round()` (−2.5 → −3).
int jsRound(num x) => (x + .5).floor();

/// The variant files' hex `mix(a, b, t)`: two `#rrggbb` colours mixed per
/// 8-bit channel, [a] → [b] by [t], each channel JS-rounded
/// (`Math.round(v + (w − v) * t)`) and clamped to 0–255 — a fixed colour
/// written into the HTML, not a `color-mix()` (that is [cmix]). The result
/// is opaque. `mixHex(a, b, k)` (k of the first) = `hexMix(b, a, k)`.
Color hexMix(Color a, Color b, double t) {
  int ch(double x, double y) {
    final v = (x * 255).round(), w = (y * 255).round();
    return jsRound(v + (w - v) * t).clamp(0, 255);
  }

  return Color.fromARGB(255, ch(a.r, b.r), ch(a.g, b.g), ch(a.b, b.b));
}

/// The variant files' `fitTo(el, max)`: text that must stay inside its own
/// art (a page, a band, a lens) is set smaller until it fits. [width] is
/// the text's measured width at [size] (`SplashFonts.measure`); like
/// `scrollWidth` it is rounded to whole px, and when it is over [max] the
/// font size becomes `(size × max / w).toFixed(2)`, else [size] is kept.
double fitTo(double width, double size, double max) {
  final w = width.roundToDouble();
  return w > max ? toFixed(size * max / w, 2) : size;
}

/// Where the dashes of a CSS `border: <width>px dashed` side of length [len]
/// start, as Chrome lays them out (SelectBestDashGap): dashes of 3 × width
/// aiming at gaps of 2 × width, as many as fit, the gap stretched (or
/// squeezed, whichever is closer to 2 × width) so the side starts and ends on
/// a dash. Measured: a 180 px, 2 px top border = 18 dashes of 6 px.
List<double> cssDashStarts(double len, double width) {
  final dash = width * 3, aim = width * 2;
  final nMin = ((len + aim) / (dash + aim)).floorToDouble();
  final gMin = nMin > 1 ? (len - nMin * dash) / (nMin - 1) : 0.0;
  final gMax = (len - (nMin + 1) * dash) / nMin;
  final useMin = gMax <= 0 || (gMin - aim).abs() < (gMax - aim).abs();
  final n = (useMin ? nMin : nMin + 1).toInt();
  final gap = useMin ? gMin : gMax;
  return [for (var i = 0; i < n; i++) i * (dash + gap)];
}

/// CSS `border: <width>px dashed <color>` (with `border-radius: radius`) over
/// its box: each chosen side's dashes laid out as Chrome does
/// ([cssDashStarts]), clipped to the rounded ring when [radius] > 0. For a
/// one-sided rule (`border-top: 2px dashed`) pick that side only; the box is
/// then usually [width] thick (`SizedBox(height: 2, child: DashedBorder(…,
/// left: false, right: false, bottom: false))`).
class DashedBorder extends StatelessWidget {
  const DashedBorder({super.key, required this.color, this.width = 1, this.radius = 0, this.top = true, this.right = true, this.bottom = true, this.left = true});
  final Color color;
  final double width, radius;
  final bool top, right, bottom, left;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DashedPainter(this), size: Size.infinite);
}

class _DashedPainter extends CustomPainter {
  _DashedPainter(this.w);
  final DashedBorder w;
  @override
  void paint(Canvas canvas, Size s) {
    if (s.width <= 0 || s.height <= 0) return;
    final bw = w.width, dash = bw * 3;
    canvas.save();
    if (w.radius > 0) {
      final outer = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(w.radius));
      final inner = RRect.fromRectAndRadius(Rect.fromLTWH(bw, bw, s.width - 2 * bw, s.height - 2 * bw), Radius.circular(math.max(0, w.radius - bw)));
      canvas.clipPath(Path()
        ..fillType = PathFillType.evenOdd
        ..addRRect(outer)
        ..addRRect(inner));
    }
    final p = Paint()..color = w.color;
    if (w.top || w.bottom) {
      for (final x in cssDashStarts(s.width, bw)) {
        if (w.top) canvas.drawRect(Rect.fromLTWH(x, 0, dash, bw), p);
        if (w.bottom) canvas.drawRect(Rect.fromLTWH(x, s.height - bw, dash, bw), p);
      }
    }
    if (w.left || w.right) {
      for (final y in cssDashStarts(s.height, bw)) {
        if (w.left) canvas.drawRect(Rect.fromLTWH(0, y, bw, dash), p);
        if (w.right) canvas.drawRect(Rect.fromLTWH(s.width - bw, y, bw, dash), p);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DashedPainter o) =>
      o.w.color != w.color || o.w.width != w.width || o.w.radius != w.radius || o.w.top != w.top || o.w.right != w.right || o.w.bottom != w.bottom || o.w.left != w.left;
}

/// CSS `backface-visibility: hidden` for a face turned in 3D: shows [child]
/// while the face points at the viewer (the turned normal's z, cos rotX ·
/// cos rotY ≥ 0) and [back] — by default nothing, the box still laid out —
/// once it turns away. Read [t] from the part that turns:
/// `Part.builder('flap', builder: (_, v) => Backface(t: v.t, child: face))`.
/// For a two-faced object (a coin) give the far face as [back], already
/// turned `rotateY(180deg)` as in the HTML.
class Backface extends StatelessWidget {
  const Backface({super.key, required this.t, required this.child, this.back});
  final Tf t;
  final Widget child;
  final Widget? back;

  /// Whether a face turned by [t] faces the viewer.
  static bool facing(Tf t) => math.cos(t.rotX * math.pi / 180) * math.cos(t.rotY * math.pi / 180) >= 0;

  @override
  Widget build(BuildContext context) => facing(t) ? child : (back ?? Opacity(opacity: 0, child: child));
}

/// Flutter's [BoxShadow.blurRadius] for a CSS blur length: Chrome's shadow
/// is a Gaussian of σ = blur / 2; Flutter turns its radius r into σ =
/// r·0.57735 + .5.
double cssBlurRadius(double blur) => blur <= 1 ? 0 : (blur / 2 - .5) / .57735;

/// CSS `box-shadow: x y blur spread color`.
BoxShadow cssShadow(double x, double y, double blur, Color color, {double spread = 0}) =>
    BoxShadow(offset: Offset(x, y), blurRadius: cssBlurRadius(blur), spreadRadius: spread, color: color);

/// CSS `text-shadow: x y blur color, …` as Flutter [Shadow]s. CSS paints the
/// first shadow on top and Flutter paints its list in order, so the list is
/// reversed; each blur is a Gaussian of σ = blur / 2 (as box-shadow).
List<Shadow> cssTextShadows(List<(double, double, double, Color)> shadows) => [
      for (final (x, y, b, c) in shadows.reversed) Shadow(offset: Offset(x, y), blurRadius: cssBlurRadius(b), color: c),
    ];

/// CSS `object-position: x y` (fractions, 50 % 50 % = (.5, .5)) as an
/// [Alignment] for an image's `alignment`.
Alignment objectPosition(double x, double y) => Alignment(x * 2 - 1, y * 2 - 1);

/// CSS `filter: drop-shadow(x y blur color)`: the child's own shape (its
/// alpha), tinted [color], blurred and offset, under the child.
///
/// Chrome's drop-shadow blur is a Gaussian of **σ = blur** (measured: a
/// 20 px drop-shadow falls off as σ 20, a 20 px box-shadow as σ 10), unlike
/// box- and text-shadow. A list `drop-shadow(a) drop-shadow(b)` applies b
/// to the result of a: `DropShadow(b…, child: DropShadow(a…, child: x))`.
/// The child is built twice (shadow and paint), so it must not hold a
/// `GlobalKey`.
class DropShadow extends StatelessWidget {
  const DropShadow({super.key, this.x = 0, this.y = 0, this.blur = 0, required this.color, required this.child});
  final double x, y, blur;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget shadow = ColorFiltered(colorFilter: ColorFilter.mode(color, BlendMode.srcIn), child: child);
    if (blur > 0) shadow = ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.decal), child: shadow);
    if (x != 0 || y != 0) shadow = Transform.translate(offset: Offset(x, y), child: shadow);
    return Stack(clipBehavior: Clip.none, fit: StackFit.passthrough, children: [shadow, child]);
  }
}

/// CSS `linear-gradient(<deg>, …)` on a box of [size] (stops as fractions of
/// the gradient line, which spans the box's corners as in CSS). 180 = top →
/// bottom, 90 = left → right. For stops of different alpha and hue, pass
/// them through [premulStops] first (CSS mixes them premultiplied).
LinearGradient cssLinear(double deg, Size size, List<Color> colors, [List<double>? stops]) {
  final a = deg * math.pi / 180, dx = math.sin(a), dy = -math.cos(a);
  final len = (size.width * dx).abs() + (size.height * dy).abs();
  final hx = dx * len / size.width, hy = dy * len / size.height;
  return LinearGradient(begin: Alignment(-hx, -hy), end: Alignment(hx, hy), colors: colors, stops: stops);
}

/// One CSS background layer for [CssBackground].
@immutable
abstract class CssLayer {
  const CssLayer();
  Shader shader(Size size);
}

/// `linear-gradient(deg, …)` (stops as fractions), or with [period]
/// `repeating-linear-gradient(deg, …)` (stops in px within one period).
class CssLinearLayer extends CssLayer {
  const CssLinearLayer(this.deg, this.colors, this.stops, {this.period, this.premul = false});
  final double deg;
  final List<Color> colors;
  final List<double> stops;
  final double? period;

  /// Mix the stops premultiplied, as CSS does ([premulStops]).
  final bool premul;
  @override
  Shader shader(Size s) {
    final (colors, stops) = premul ? premulStops(this.colors, this.stops) : (this.colors, this.stops);
    final a = deg * math.pi / 180;
    final dir = Offset(math.sin(a), -math.cos(a));
    final len = (s.width * math.sin(a)).abs() + (s.height * math.cos(a)).abs();
    final c = s.center(Offset.zero);
    final start = c - dir * (len / 2);
    final p = period;
    if (p == null) return ui.Gradient.linear(start, c + dir * (len / 2), colors, stops);
    return ui.Gradient.linear(start, start + dir * p, colors, [for (final x in stops) x / p], TileMode.repeated);
  }
}

/// `radial-gradient([W% H%] at X% Y%, …)` (see `RadialGlow`: [size] gives
/// the radii as fractions of the box, else `closest-side`, or
/// `farthest-corner` with [far]).
class CssRadialLayer extends CssLayer {
  const CssRadialLayer(this.colors, this.stops, {this.at = const Offset(.5, .5), this.size, this.far = false, this.premul = false});
  final List<Color> colors;
  final List<double>? stops;
  final Offset at;
  final Size? size;
  final bool far;

  /// Mix the stops premultiplied, as CSS does ([premulStops]).
  final bool premul;
  @override
  Shader shader(Size s) {
    final (cs, st) = premul ? premulStops(colors, stops) : (colors, stops);
    return cssRadialShader(s, cs, st, at: at, size: size, far: far) ?? ui.Gradient.linear(Offset.zero, const Offset(1, 0), const [Color(0x00000000), Color(0x00000000)]);
  }
}

/// Paints CSS background layers over its box; the first layer is on top,
/// as in CSS.
class CssBackground extends StatelessWidget {
  const CssBackground(this.layers, {super.key});
  final List<CssLayer> layers;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _BgPainter(layers), size: Size.infinite);
}

class _BgPainter extends CustomPainter {
  _BgPainter(this.layers);
  final List<CssLayer> layers;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    for (final l in layers.reversed) {
      canvas.drawRect(Offset.zero & size, Paint()..shader = l.shader(size));
    }
  }

  @override
  bool shouldRepaint(_BgPainter o) => o.layers != layers;
}

/// CSS `box-shadow: inset x y blur spread color` on a rounded box (or an
/// oval with [oval]); the shadow is drawn inside the box only. Put it in a
/// `Stack` over the box's fill (`Positioned.fill`).
class InsetShadow extends StatelessWidget {
  const InsetShadow({super.key, required this.color, this.x = 0, this.y = 0, this.blur = 0, this.spread = 0, this.radius = 0, this.oval = false, this.radii});
  final Color color;
  final double x, y, blur, spread, radius;
  final bool oval;

  /// Per-corner (and elliptical) radii — `border-radius: 50% 50% 47% 47% /
  /// 54% 54% 46% 46%` in px, e.g. from [cssRadii] / [cssEllipticalRadii];
  /// they replace [radius]. The shadow's inner edge follows them less
  /// [spread], as Chrome does.
  final BorderRadius? radii;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _InsetPainter(this), size: Size.infinite);
}

class _InsetPainter extends CustomPainter {
  _InsetPainter(this.w);
  final InsetShadow w;
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final hole = box.deflate(w.spread).shift(Offset(w.x, w.y));
    canvas.save();
    final clip = Path();
    final rr = w.radii;
    if (w.oval) {
      clip.addOval(box);
    } else if (rr != null) {
      clip.addRRect(rr.toRRect(box));
    } else {
      clip.addRRect(RRect.fromRectAndRadius(box, Radius.circular(w.radius)));
    }
    canvas.clipPath(clip);
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(box.inflate(w.blur * 2 + w.spread.abs() + w.x.abs() + w.y.abs() + 10));
    if (hole.width > 0 && hole.height > 0) {
      if (w.oval) {
        p.addOval(hole);
      } else if (rr != null) {
        Radius less(Radius r) => Radius.elliptical(math.max(0, r.x - w.spread), math.max(0, r.y - w.spread));
        p.addRRect(RRect.fromRectAndCorners(hole, topLeft: less(rr.topLeft), topRight: less(rr.topRight), bottomRight: less(rr.bottomRight), bottomLeft: less(rr.bottomLeft)));
      } else {
        p.addRRect(RRect.fromRectAndRadius(hole, Radius.circular(math.max(0, w.radius - w.spread))));
      }
    }
    final paint = Paint()..color = w.color;
    if (w.blur > 0) paint.maskFilter = MaskFilter.blur(BlurStyle.normal, w.blur / 2);
    canvas.drawPath(p, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_InsetPainter o) =>
      o.w.color != w.color || o.w.x != w.x || o.w.y != w.y || o.w.blur != w.blur || o.w.spread != w.spread || o.w.radius != w.radius || o.w.oval != w.oval || o.w.radii != w.radii;
}

/// CSS filters as colour matrices (sRGB, as Chrome applies them).
abstract final class CssFilter {
  /// `grayscale(a)`.
  static ColorFilter grayscale(double a) {
    final s = 1 - a.clamp(0.0, 1.0);
    return ColorFilter.matrix([
      .2126 + .7874 * s, .7152 - .7152 * s, .0722 - .0722 * s, 0, 0, //
      .2126 - .2126 * s, .7152 + .2848 * s, .0722 - .0722 * s, 0, 0,
      .2126 - .2126 * s, .7152 - .7152 * s, .0722 + .9278 * s, 0, 0,
      0, 0, 0, 1, 0,
    ]);
  }

  /// `brightness(b) saturate(s)` (either can be 1 for none).
  static ColorFilter brightnessSaturate(double b, double s) => ColorFilter.matrix([
        (.213 + .787 * s) * b, (.715 - .715 * s) * b, (.072 - .072 * s) * b, 0, 0, //
        (.213 - .213 * s) * b, (.715 + .285 * s) * b, (.072 - .072 * s) * b, 0, 0,
        (.213 - .213 * s) * b, (.715 - .715 * s) * b, (.072 + .928 * s) * b, 0, 0,
        0, 0, 0, 1, 0,
      ]);
}

/// A static CSS `clip-path` ([ClipShape]) for a box that is not animated.
class ShapeClip extends StatelessWidget {
  const ShapeClip(this.shape, {super.key, required this.child});
  final ClipShape shape;
  final Widget child;
  @override
  Widget build(BuildContext context) => ClipPath(clipper: _Clipper(shape), child: child);
}

class _Clipper extends CustomClipper<Path> {
  const _Clipper(this.shape);
  final ClipShape shape;
  @override
  Path getClip(Size size) => shape.path(size);
  @override
  bool shouldReclip(_Clipper old) => old.shape != shape;
}

/// The HTML phone (390 × 844) for a design placed with absolute stage
/// coordinates: a 390 × 844 [Stack], centred whatever the box around it.
class StageBox extends StatelessWidget {
  const StageBox({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Center(
        child: OverflowBox(minWidth: 390, maxWidth: 390, minHeight: 844, maxHeight: 844, child: Stack(clipBehavior: Clip.none, children: children)),
      );
}

/// Content that may be wider than its room (an app's long name spelt out
/// letter by letter, a name beside a mark): left exactly as it is when it
/// fits, scaled down as one piece when it does not — to the width it is given,
/// at most the 390 stage less 16px a side. Designs are laid out around their
/// sample name; this keeps a longer app name on the screen instead of
/// overflowing. See also `SplashName`, which sets a plain name line smaller.
class FitWidth extends SingleChildRenderObjectWidget {
  const FitWidth({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFitWidth();
}

/// engine.js `fitName`'s width limit for the name (`NAME_MAX`): the stage
/// less 16 px a side.
const double kNameMax = 358;

/// The CSS `zoom` engine.js `fitName` gives a name spelt in pieces (tiles,
/// letter spans, a `data-role="name"` row) whose laid-out [extent] (the
/// piece and all it draws, spills included) is known: 1 when the app's
/// [brand] is the design's [sample] or the piece fits in [kNameMax], else
/// [kNameMax] / [extent]. Apply it with [CssZoom]. A name centred on the
/// stage; for one that sits off-centre see [NameZoom].
double nameZoom(String brand, String sample, double extent) => brand == sample || extent <= kNameMax + .5 ? 1 : kNameMax / extent;

/// engine.js `fitName`'s `fit(box)` for a box spanning [left] … [right] in
/// stage px: 1 when it is at most `hi − lo` wide and inside [lo] … [hi]
/// (½ px slack each), else the smaller of "as wide as the room" and "what
/// is left once the parts past each limit are cut off".
double fitNameFactor(double left, double right, {double lo = (390 - kNameMax) / 2, double hi = 390 - (390 - kNameMax) / 2}) {
  final w = right - left, max = hi - lo;
  if (w <= max + .5 && left >= lo - .5 && right <= hi + .5) return 1;
  return math.min(max / w, w > 0 ? (w - math.max(0, lo - left) - math.max(0, right - hi)) / w : 1);
}

/// engine.js `fitName`'s rounds (up to four: measure where it landed, ×
/// `max(.2, f)`, stop at f ≥ .995) on a value [v] — a zoom starting at 1,
/// or a font size / measured width that the fit scales — whose box is
/// [extent] (`(left, right)` in stage px for that value). Returns [v] after
/// the rounds. [nameZoom] / [NameZoom] make one round on a centred box;
/// use this when the box is off-centre, padded or spilt unevenly, or a
/// row's position moves with it (jobs_d Caret, events_c's padded bubble
/// and frame, events_a Pass Rise). [lo] / [hi]: a `data-fit-box`'s inner
/// edges (default the stage's 16 px margins).
double fitNameRounds(double v, (double, double) Function(double v) extent, {double lo = (390 - kNameMax) / 2, double hi = 390 - (390 - kNameMax) / 2}) {
  for (var round = 0; round < 4; round++) {
    final (l, r) = extent(v);
    final f = fitNameFactor(l, r, lo: lo, hi: hi);
    if (f >= .995) break;
    v *= math.max(.2, f);
  }
  return v;
}

/// CSS `margin` on [child], negative sides included (Flutter's `Padding`
/// takes none): the child is laid out at its own size — the room it is
/// given grows by a negative margin, shrinks by a positive one — and takes
/// its size plus [margin] in its parent (never below 0), drawn [margin]
/// .left / .top from its slot, so a negative side pulls it over what lies
/// before it. `margin-top: -8px` on a column item (sports_c's grid gap):
/// `EdgeInsets.only(top: -8)`; `margin: -6px -4px -10px` round a box padded
/// by as much (events_a Pass Rise's wipe): `EdgeInsets.fromLTRB(-4, -6, -4,
/// -10)`.
class CssMargin extends SingleChildRenderObjectWidget {
  const CssMargin({super.key, required this.margin, super.child});
  final EdgeInsets margin;
  @override
  RenderObject createRenderObject(BuildContext context) => RenderCssMargin(margin);
  @override
  void updateRenderObject(BuildContext context, RenderCssMargin renderObject) => renderObject.margin = margin;
}

class RenderCssMargin extends RenderShiftedBox {
  RenderCssMargin(this._margin) : super(null);
  EdgeInsets _margin;
  set margin(EdgeInsets m) {
    if (m == _margin) return;
    _margin = m;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final c = constraints, ch = child;
    if (ch == null) {
      size = c.smallest;
      return;
    }
    final h = _margin.left + _margin.right, v = _margin.top + _margin.bottom;
    ch.layout(BoxConstraints(maxWidth: math.max(0, c.maxWidth - h), maxHeight: math.max(0, c.maxHeight - v)), parentUsesSize: true);
    size = c.constrain(Size(math.max(0, ch.size.width + h), math.max(0, ch.size.height + v)));
    (ch.parentData! as BoxParentData).offset = Offset(_margin.left, _margin.top);
  }
}

/// CSS `zoom: k` on [child] laid out at [width] × [height]: it takes k ×
/// that room and everything in it — margins, gaps, spills — is scaled by
/// k (a transform would leave the room as it was).
class CssZoom extends StatelessWidget {
  const CssZoom({super.key, required this.k, required this.width, required this.height, required this.child});
  final double k, width, height;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      k == 1 ? child : SizedBox(width: width * k, height: height * k, child: FittedBox(fit: BoxFit.fill, child: SizedBox(width: width, height: height, child: child)));
}

/// A name spelt in pieces (`data-role="name"`: tiles, letter spans) fitted
/// as engine.js `fitName` does: measured at its own width and, when that is
/// wider than [kNameMax] (358), zoomed down as one piece to it (also to
/// the room it is given, if that is narrower). [FitWidth] only shrinks
/// what is wider than its room (390 on the stage); this matches the HTML
/// for names between 358 and 390 too. Centred when the parent makes it
/// wider.
class NameZoom extends SingleChildRenderObjectWidget {
  const NameZoom({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFitWidth(name: true);
}

class _RenderFitWidth extends RenderProxyBox {
  _RenderFitWidth({this.name = false});

  /// [NameZoom]'s rule (358 whatever the room) instead of [FitWidth]'s.
  final bool name;
  double _k = 1, _dx = 0;

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(constraints.copyWith(minWidth: 0, maxWidth: double.infinity), parentUsesSize: true);
    final w = c.size.width, room = constraints.maxWidth;
    _k = name ? math.min(1.0, math.min(w > kNameMax + .5 ? kNameMax / w : 1.0, w > room ? room / w : 1.0)) : (w <= room ? 1 : math.min(room, 358) / w);
    size = constraints.constrain(Size(w * _k, c.size.height * _k));
    _dx = (size.width - w * _k) / 2; // centred when the parent makes it wider
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    if (_k == 1) return context.paintChild(c, offset + Offset(_dx, 0));
    layer = context.pushTransform(needsCompositing, offset + Offset(_dx, 0), Matrix4.diagonal3Values(_k, _k, 1), (ctx, o) => ctx.paintChild(c, o), oldLayer: layer is TransformLayer ? layer as TransformLayer : null);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform
    ..translateByDouble(_dx, 0, 0, 1)
    ..scaleByDouble(_k, _k, 1, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(transform: Matrix4.translationValues(_dx, 0, 0)..scaleByDouble(_k, _k, 1, 1), position: position, hitTest: (r, p) => child?.hitTest(r, position: p) ?? false);
}

/// Where the dots of a CSS `border: <width>px dotted` side of length [len]
/// start, as Chrome lays them out: round dots of diameter [width], one at
/// each end, the gap stretched or squeezed (whichever is closer) round
/// [width] — the same best-gap rule as [cssDashStarts], with dash = gap
/// aim = width.
List<double> cssDotStarts(double len, double width) {
  final w = width;
  final nMin = ((len + w) / (2 * w)).floor();
  final gMin = nMin > 1 ? (len - nMin * w) / (nMin - 1) : 0.0;
  final gMax = (len - (nMin + 1) * w) / nMin;
  final useMin = gMax <= 0 || (gMin - w).abs() < (gMax - w).abs();
  final n = useMin ? nMin : nMin + 1;
  final gap = useMin ? gMin : gMax;
  return [for (var i = 0; i < n; i++) i * (w + gap)];
}

/// CSS `border: <width>px dotted <color>` over its box ([cssDotStarts] on
/// each chosen side). A one-sided rule (`border-top: 2px dotted c` on a
/// 16 px `<i>`): `SizedBox(width: 16, height: 2, child: DottedBorder(color:
/// c, width: 2, right: false, bottom: false, left: false))`.
class DottedBorder extends StatelessWidget {
  const DottedBorder({super.key, required this.color, this.width = 1, this.top = true, this.right = true, this.bottom = true, this.left = true});
  final Color color;
  final double width;
  final bool top, right, bottom, left;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _DottedPainter(this), size: Size.infinite);
}

class _DottedPainter extends CustomPainter {
  _DottedPainter(this.w);
  final DottedBorder w;
  @override
  void paint(Canvas canvas, Size s) {
    if (s.width <= 0 || s.height <= 0) return;
    final bw = w.width, r = bw / 2;
    final p = Paint()..color = w.color;
    if (w.top || w.bottom) {
      for (final x in cssDotStarts(s.width, bw)) {
        if (w.top) canvas.drawCircle(Offset(x + r, r), r, p);
        if (w.bottom) canvas.drawCircle(Offset(x + r, s.height - r), r, p);
      }
    }
    if (w.left || w.right) {
      for (final y in cssDotStarts(s.height, bw)) {
        if (w.left) canvas.drawCircle(Offset(r, y + r), r, p);
        if (w.right) canvas.drawCircle(Offset(s.width - r, y + r), r, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DottedPainter o) => o.w.color != w.color || o.w.width != w.width || o.w.top != w.top || o.w.right != w.right || o.w.bottom != w.bottom || o.w.left != w.left;
}

/// A CSS `border: Npx` width as Chrome lays it out: whole device pixels,
/// floored, at least one device pixel — `1.5px` is 1 px at 1×, 1.5 at 2×,
/// 1.33 at 3×; `2.5px` is 2 px at 1× (measured: Chip Cascade's chips are 34
/// px tall in Chrome, 14 + 18 + 2 × 1). Whole-px widths come back unchanged.
/// Use for the border of a box whose layout follows it (`Border.all(width:)`
/// in a `Container` / `DecoratedBox`, a ring's inset) when the HTML gives a
/// fractional width; [context] supplies the device pixel ratio (1 if none).
double cssBorderWidth(BuildContext context, double w) {
  if (w <= 0) return 0;
  final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
  return (w * dpr).floorToDouble().clamp(1.0, double.infinity) / dpr;
}

/// [cssBorderWidth] where there is no `BuildContext` (an intro measuring a
/// chip's box, jobs_d Skill Chips): the device pixel ratio [dpr] given, or
/// the view's own (`PlatformDispatcher.implicitView`, 1 if none) — the same
/// ratio `MediaQuery` reports for the app's one view.
double cssBorderWidthAt(double w, [double? dpr]) {
  if (w <= 0) return 0;
  final r = dpr ?? ui.PlatformDispatcher.instance.implicitView?.devicePixelRatio ?? 1;
  return (w * r).floorToDouble().clamp(1.0, double.infinity) / r;
}

/// CSS `border-radius: tl tr br bl` (px) on a [w] × [h] box: radii that
/// overflow the box are scaled down together, as CSS does (Backgrounds §5.5
/// — `border-radius: 6px 20px 12px 18px` on a 62 × 20 pill).
BorderRadius cssRadii(double w, double h, double tl, double tr, double br, double bl) {
  final f = [1.0, w / (tl + tr), w / (bl + br), h / (tl + bl), h / (tr + br)].reduce(math.min);
  return BorderRadius.only(topLeft: Radius.circular(tl * f), topRight: Radius.circular(tr * f), bottomRight: Radius.circular(br * f), bottomLeft: Radius.circular(bl * f));
}

/// CSS `border-radius: x1 x2 x3 x4 / y1 y2 y3 y4` (px, corners tl tr br bl;
/// a `%` is of the box: x of [w], y of [h]) on a [w] × [h] box, scaled down
/// together when they overflow (as [cssRadii]). `50% 50% 47% 47% / 54% 54%
/// 46% 46%` on 58 × 66 → `cssEllipticalRadii(58, 66, [29, 29, 27.26, 27.26],
/// [35.64, 35.64, 30.36, 30.36])`. Use with `BoxDecoration(borderRadius:)`,
/// `ClipRRect` and `InsetShadow(radii:)`.
BorderRadius cssEllipticalRadii(double w, double h, List<double> xs, List<double> ys) {
  double q(double len, double a, double b) => a + b <= 0 ? 1.0 : len / (a + b);
  final f = [1.0, q(w, xs[0], xs[1]), q(w, xs[3], xs[2]), q(h, ys[0], ys[3]), q(h, ys[1], ys[2])].reduce(math.min);
  Radius r(int i) => Radius.elliptical(xs[i] * f, ys[i] * f);
  return BorderRadius.only(topLeft: r(0), topRight: r(1), bottomRight: r(2), bottomLeft: r(3));
}

/// A window of fixed [height] over a taller [child] laid out from its top
/// at its own height — rolling digits (`overflow: hidden` over a strip of
/// 0–9 that a part moves up), a ticker. [overflowX] keeps that much
/// painted to each side (`clip-path: inset(0 -12px)`: clips top and bottom
/// only); [width] fixes the window's width (null = the child's).
class RollWindow extends StatelessWidget {
  const RollWindow({super.key, required this.height, required this.child, this.overflowX = 0, this.width});
  final double height, overflowX;
  final double? width;
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: height,
        child: ClipRect(
          clipper: overflowX != 0 ? _SideOverflow(overflowX) : null,
          child: OverflowBox(alignment: Alignment.topCenter, minHeight: 0, maxHeight: double.infinity, fit: OverflowBoxFit.deferToChild, child: child),
        ),
      );
}

class _SideOverflow extends CustomClipper<Rect> {
  const _SideOverflow(this.out);
  final double out;
  @override
  Rect getClip(Size s) => Rect.fromLTRB(-out, 0, s.width + out, s.height);
  @override
  bool shouldReclip(_SideOverflow o) => o.out != out;
}

/// CSS `mask-image: <gradient>` (and `-webkit-mask-image`): [child] shown
/// through the gradient's alpha — `linear-gradient(to right, transparent,
/// #000 44px, #000 calc(100% − 44px), transparent)` fades both ends. Give
/// the gradient in the box's terms (stops as fractions of its size; a
/// `cssLinear(deg, size, …)` for an angle).
class GradientMask extends StatelessWidget {
  const GradientMask({super.key, required this.gradient, required this.child});
  final Gradient gradient;
  final Widget child;
  @override
  Widget build(BuildContext context) => ShaderMask(blendMode: BlendMode.dstIn, shaderCallback: (r) => gradient.createShader(r), child: child);
}

/// [color] over its box and far beyond it ([extent] px a side), with
/// [hole] (in the box's px) cut out — the HTML's SVG `<mask>` (a huge rect
/// with a shape in black) that an exit scales up until the hole passes the
/// screen and shows the app: a keyhole, a chat bubble. Usually in a
/// `Positioned.fill` over the stage, in a `Part(hiddenUntilAnimated: true)`
/// with the hole's centre as its origin.
class HoleMask extends StatelessWidget {
  const HoleMask({super.key, required this.color, required this.hole, this.extent = 8000});
  final Color color;
  final Path hole;
  final double extent;
  @override
  Widget build(BuildContext context) => CustomPaint(painter: _HolePainter(color, hole, extent), size: Size.infinite);
}

class _HolePainter extends CustomPainter {
  _HolePainter(this.color, this.hole, this.extent);
  final Color color;
  final Path hole;
  final double extent;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTRB(-extent, -extent, size.width + extent, size.height + extent))
      ..addPath(hole, Offset.zero);
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HolePainter o) => o.color != color || o.hole != hole || o.extent != extent;
}
