import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// Fully transparent (CSS `transparent`).
const Color kTransparent = Color(0x00000000);

/// CSS `clamp(lo, x, hi)` (default 0..1).
double clamp01(double x, [double lo = 0, double hi = 1]) =>
    x < lo ? lo : (x > hi ? hi : x);

/// JS `Math.round` (halves up, also below zero).
int jsRound(num x) => (x + .5).floor();

/// CSS `color-mix(in srgb, a p, b)` — [p] is a's share (0..1). Mixed
/// premultiplied, as CSS: `cmix(c, .8, kTransparent)` is c at alpha .8.
Color cmix(Color a, double p, Color b) {
  final q = 1 - p;
  final al = a.a * p + b.a * q;
  // Fully transparent: keep a hue (the opaque side's), so a Flutter gradient
  // through it does not pass through black.
  if (al <= 0) return (a.a > 0 || b.a == 0 ? a : b).withValues(alpha: 0);
  double ch(double x, double y) => (x * a.a * p + y * b.a * q) / al;
  return Color.from(
    alpha: al,
    red: ch(a.r, b.r),
    green: ch(a.g, b.g),
    blue: ch(a.b, b.b),
  );
}

/// `#rrggbb` → [Color].
Color hexColor(String hex) =>
    Color(0xFF000000 | int.parse(hex.replaceFirst('#', ''), radix: 16));

/// Flutter's [BoxShadow.blurRadius] for a CSS blur length (Chrome's shadow is
/// a Gaussian of σ = blur / 2; Flutter's radius r is σ = r·0.57735 + .5).
double cssBlurRadius(double blur) => blur <= 1 ? 0 : (blur / 2 - .5) / .57735;

/// CSS `box-shadow: x y blur [spread] color`.
BoxShadow cssShadow(
  double x,
  double y,
  double blur,
  Color color, {
  double spread = 0,
}) => BoxShadow(
  offset: Offset(x, y),
  blurRadius: cssBlurRadius(blur),
  spreadRadius: spread,
  color: color,
);

/// The kit's chip shadow: `0 10px 26px rgb(20 20 30 / .1)`.
final BoxShadow kChipShadow = cssShadow(0, 10, 26, const Color(0x1A14141E));

/// CSS `radial-gradient(W% H% at X% Y%, c0 s0, c1 s1, …)` filling its box:
/// an ellipse of radii [size] (fractions of the box) at [at] (fractions).
/// Stops are mixed premultiplied as CSS does (a fade to `transparent` keeps
/// its hue). With [size] null the radii are `closest-side`.
class AuRadial extends StatelessWidget {
  const AuRadial({
    super.key,
    required this.colors,
    this.stops,
    this.at = const Offset(.5, .5),
    this.size,
  });
  final List<Color> colors;
  final List<double>? stops;
  final Offset at;
  final Size? size;

  /// The kit's colour wash: `radial-gradient(W% H% at X% Y%, color-mix(in srgb, c k%, transparent), transparent stop%)`.
  factory AuRadial.wash(
    Color c, {
    double mix = .85,
    required Size size,
    Offset at = const Offset(.5, .5),
    double stop = .72,
  }) => AuRadial(
    colors: [cmix(c, mix, kTransparent), kTransparent],
    stops: [0, stop],
    at: at,
    size: size,
  );

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RadialPainter(colors, stops, at, size),
    size: Size.infinite,
  );
}

class _RadialPainter extends CustomPainter {
  _RadialPainter(this.colors, this.stops, this.at, this.sz);
  final List<Color> colors;
  final List<double>? stops;
  final Offset at;
  final Size? sz;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cx = at.dx * size.width, cy = at.dy * size.height;
    final rx = sz != null
        ? sz!.width * size.width
        : math.min(cx, size.width - cx);
    final ry = sz != null
        ? sz!.height * size.height
        : math.min(cy, size.height - cy);
    if (rx <= 0 || ry <= 0) return;
    final (cs, st) = premulStops(colors, stops);
    final m = Matrix4.identity()
      ..translateByDouble(cx, cy, 0, 1)
      ..scaleByDouble(rx, ry, 1, 1);
    final shader = ui.Gradient.radial(
      Offset.zero,
      1,
      cs,
      st,
      TileMode.clamp,
      m.storage,
    );
    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_RadialPainter o) =>
      o.colors != colors || o.at != at || o.sz != sz || o.stops != stops;
}

/// CSS gradients mix their stops premultiplied; Flutter's straight. Splits
/// each segment into [n] premultiplied steps (opaque stops look unchanged).
(List<Color>, List<double>) premulStops(
  List<Color> colors,
  List<double>? stops, {
  int n = 8,
}) {
  final st =
      stops ??
      [
        for (var i = 0; i < colors.length; i++)
          colors.length == 1 ? 0.0 : i / (colors.length - 1),
      ];
  if (colors.length < 2) return (colors, st);
  final cs = <Color>[], ss = <double>[];
  for (var i = 0; i < colors.length - 1; i++) {
    for (var k = 0; k < n; k++) {
      final t = k / n;
      cs.add(cmix(colors[i + 1], t, colors[i]));
      ss.add(st[i] + (st[i + 1] - st[i]) * t);
    }
  }
  cs.add(
    colors.last.a == 0
        ? colors[colors.length - 2].withValues(alpha: 0)
        : colors.last,
  );
  ss.add(st.last);
  return (cs, ss);
}

/// CSS `mask-image: linear-gradient(…)` — one or more layers; several are
/// intersected (`mask-composite: intersect`). Each layer is (angle in CSS
/// degrees, alphas, stops as fractions of the gradient line). The mask
/// reaches [kAuMaskBleed] px past the box, so its edge pixels are masked too
/// (a `ShaderMask` alone leaves a hairline of the child there).
class AuMask extends StatelessWidget {
  const AuMask({super.key, required this.layers, required this.child});
  final List<(double deg, List<double> alphas, List<double> stops)> layers;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    var w = child;
    for (final (deg, alphas, stops) in layers) {
      w = AuShaderMask(
        shader: (r) => cssLinear(deg, r.size, [
          for (final a in alphas)
            Color.from(alpha: a, red: 0, green: 0, blue: 0),
        ], stops).createShader(r),
        child: w,
      );
    }
    return w;
  }
}

/// How far past its box an [AuShaderMask] reaches (px).
const double kAuMaskBleed = 2;

/// A `ShaderMask` (`dstIn`) whose [shader] is given the child's own rect but
/// covers [kAuMaskBleed] px around it, so the antialiased edge pixels are
/// masked as CSS masks them. Under loose constraints it is a plain
/// `ShaderMask`.
class AuShaderMask extends StatelessWidget {
  const AuShaderMask({super.key, required this.shader, required this.child});
  final Shader Function(Rect box) shader;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      if (!c.hasTightWidth || !c.hasTightHeight) {
        return ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: shader,
          child: child,
        );
      }
      const e = kAuMaskBleed;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: -e,
            top: -e,
            width: c.maxWidth + 2 * e,
            height: c.maxHeight + 2 * e,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (b) => shader(
                Rect.fromLTWH(e, e, b.width - 2 * e, b.height - 2 * e),
              ),
              child: Padding(padding: const EdgeInsets.all(e), child: child),
            ),
          ),
        ],
      );
    },
  );
}

/// CSS `mask-image: radial-gradient(W% H% at X% Y%, …)`: an ellipse of radii
/// [size] (fractions of the box; null = `closest-side`) at [at] (fractions),
/// the mask's [alphas] at [stops] (fractions of the radius).
class AuRadialMask extends StatelessWidget {
  const AuRadialMask({
    super.key,
    required this.alphas,
    required this.stops,
    this.size,
    this.at = const Offset(.5, .5),
    required this.child,
  });
  final List<double> alphas, stops;
  final Size? size;
  final Offset at;
  final Widget child;

  @override
  Widget build(BuildContext context) => AuShaderMask(
    shader: (r) {
      final cx = r.left + at.dx * r.width, cy = r.top + at.dy * r.height;
      final rx = size != null
          ? size!.width * r.width
          : math.min(at.dx, 1 - at.dx) * r.width;
      final ry = size != null
          ? size!.height * r.height
          : math.min(at.dy, 1 - at.dy) * r.height;
      final m = Matrix4.identity()
        ..translateByDouble(cx, cy, 0, 1)
        ..scaleByDouble(math.max(rx, 1e-6), math.max(ry, 1e-6), 1, 1);
      return ui.Gradient.radial(
        Offset.zero,
        1,
        [
          for (final a in alphas)
            Color.from(alpha: a, red: 0, green: 0, blue: 0),
        ],
        stops,
        TileMode.clamp,
        m.storage,
      );
    },
    child: child,
  );
}

/// CSS `box-shadow: 0 0 0 [width]px [color]` (a spread-only ring) on a box
/// of [radius]: painted outside the box only — a Flutter [BoxShadow] also
/// fills under the box, which shows through an unfilled one.
class CssSpreadRing extends StatelessWidget {
  const CssSpreadRing({
    super.key,
    required this.width,
    required this.color,
    this.radius = BorderRadius.zero,
    this.child,
  });
  final double width;
  final Color color;
  final BorderRadius radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _SpreadRing(width, color, radius), child: child);
}

class _SpreadRing extends CustomPainter {
  _SpreadRing(this.width, this.color, this.radius);
  final double width;
  final Color color;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (width <= 0) return;
    final inner = radius.toRRect(Offset.zero & size);
    // CSS: the spread grows each corner radius by the spread (a 0 radius stays sharp).
    Radius grow(Radius r) => r == Radius.zero
        ? Radius.zero
        : Radius.elliptical(r.x + width, r.y + width);
    final outer = RRect.fromRectAndCorners(
      inner.outerRect.inflate(width),
      topLeft: grow(inner.tlRadius),
      topRight: grow(inner.trRadius),
      bottomLeft: grow(inner.blRadius),
      bottomRight: grow(inner.brRadius),
    );
    canvas.drawDRRect(outer, inner, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SpreadRing o) =>
      o.width != width || o.color != color || o.radius != radius;
}

/// CSS `linear-gradient(<deg>, …)` on a box of [size] (the gradient line
/// spans the box's corners as in CSS). 180 = top → bottom, 90 = left → right.
LinearGradient cssLinear(
  double deg,
  Size size,
  List<Color> colors, [
  List<double>? stops,
]) {
  final a = deg * math.pi / 180, dx = math.sin(a), dy = -math.cos(a);
  final len = (size.width * dx).abs() + (size.height * dy).abs();
  final hx = size.width == 0 ? 0.0 : dx * len / size.width,
      hy = size.height == 0 ? 0.0 : dy * len / size.height;
  return LinearGradient(
    begin: Alignment(-hx, -hy),
    end: Alignment(hx, hy),
    colors: colors,
    stops: stops,
  );
}

/// A line of text exactly `fontSize × height` tall, as CSS lays out a line
/// box (Flutter rounds line boxes to whole px). Takes the width it is given.
class CssLine extends StatelessWidget {
  const CssLine(
    this.text,
    this.style, {
    super.key,
    this.alignment = AlignmentDirectional.centerStart,
  });
  final String text;
  final TextStyle style;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => SizedBox(
    height:
        (style.fontSize ?? 14) *
        (style.height ?? 1.2) *
        MediaQuery.textScalerOf(context).scale(1),
    child: OverflowBox(
      minHeight: 0,
      maxHeight: double.infinity,
      minWidth: 0,
      maxWidth: double.infinity,
      alignment: alignment,
      child: Text(
        text,
        style: style,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
      ),
    ),
  );
}

/// A CSS border width as Chrome lays it out: whole device pixels, floored,
/// at least one (1.5 px → 1 px at 1×, 1.5 at 2×).
double cssBorderWidth(BuildContext context, double w) {
  final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;
  return math.max(1, (w * dpr).floorToDouble()) / dpr;
}

/// CSS `clip-path: inset(t r b l)` with % values: [top], [right], [bottom],
/// [left] as fractions of the box (`inset(0 0 0 40%)` → `left: .4`). An
/// inset that meets or crosses itself clips everything.
class CssInsetClipper extends CustomClipper<Rect> {
  const CssInsetClipper({
    this.top = 0,
    this.right = 0,
    this.bottom = 0,
    this.left = 0,
  });
  final double top, right, bottom, left;

  @override
  Rect getClip(Size size) {
    final l = left * size.width, t = top * size.height;
    final r = math.max(l, size.width - right * size.width),
        b = math.max(t, size.height - bottom * size.height);
    return Rect.fromLTRB(l, t, r, b);
  }

  @override
  bool shouldReclip(CssInsetClipper o) =>
      o.top != top || o.right != right || o.bottom != bottom || o.left != left;
}

/// [child] clipped by `clip-path: inset(t r b l)` ([CssInsetClipper];
/// fractions of the box). [directional]: [left] / [right] are the start /
/// end sides (mirrored in right-to-left), as a flow that mirrors its clip.
class AuClipInset extends StatelessWidget {
  const AuClipInset({
    super.key,
    this.top = 0,
    this.right = 0,
    this.bottom = 0,
    this.left = 0,
    this.directional = false,
    required this.child,
  });
  final double top, right, bottom, left;
  final bool directional;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final rtl =
        directional && Directionality.maybeOf(context) == TextDirection.rtl;
    return ClipRect(
      clipper: CssInsetClipper(
        top: top,
        bottom: bottom,
        left: rtl ? right : left,
        right: rtl ? left : right,
      ),
      child: child,
    );
  }
}

/// CSS `1ch` in [style]: the advance of '0' (letter-spacing included).
double cssCh(TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: '0', style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final w = tp.width;
  tp.dispose();
  return w;
}

/// CSS `min-width: [n]ch` around [child] (its `ch` from [style], usually the
/// child's own text style). [alignment]: where a narrower child sits
/// (`text-align: center` → [Alignment.center]; start by default).
class AuMinCh extends StatelessWidget {
  const AuMinCh(
    this.n, {
    super.key,
    required this.style,
    required this.child,
    this.alignment = AlignmentDirectional.centerStart,
  });
  final double n;
  final TextStyle style;
  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: n * cssCh(style)),
    child: Align(
      widthFactor: 1,
      heightFactor: 1,
      alignment: alignment,
      child: child,
    ),
  );
}

/// Text in a box exactly `lines × fontSize × height` tall, as CSS lays out
/// line boxes (Flutter rounds each line to whole px, so a stack of labels,
/// messages and hints drifts a pixel per block from the HTML). Wraps like
/// [Text]; [span] for rich text.
class CssText extends StatelessWidget {
  const CssText(
    this.text,
    this.style, {
    super.key,
    this.align = TextAlign.start,
    this.span,
    this.maxLines,
  });
  const CssText.rich(
    InlineSpan this.span,
    this.style, {
    super.key,
    this.align = TextAlign.start,
    this.maxLines,
  }) : text = '';
  final String text;
  final InlineSpan? span;
  final TextStyle style;
  final TextAlign align;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final dir = Directionality.of(context);
      final sp = span ?? TextSpan(text: text, style: style);
      final tp = TextPainter(
        text: TextSpan(style: style, children: [sp]),
        textDirection: dir,
        textAlign: align,
        maxLines: maxLines,
      )..layout(maxWidth: box.maxWidth);
      final n = tp.computeLineMetrics().length;
      final w = tp.width;
      tp.dispose();
      final lh = (style.fontSize ?? 14) * (style.height ?? 1.2);
      return SizedBox(
        height: n * lh,
        width: box.maxWidth.isFinite && align != TextAlign.start
            ? box.maxWidth
            : w,
        child: OverflowBox(
          alignment: AlignmentDirectional.topStart,
          minHeight: 0,
          maxHeight: double.infinity,
          maxWidth: box.maxWidth,
          child: Text.rich(
            TextSpan(style: style, children: [sp]),
            textAlign: align,
            maxLines: maxLines,
          ),
        ),
      );
    },
  );
}
