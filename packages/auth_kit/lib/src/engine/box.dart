import 'package:flutter/widgets.dart';

import 'css.dart';

/// An inset shadow without blur (`box-shadow: inset x y 0 spread color`): the
/// box minus itself shifted by (x, y) and shrunk by spread — the kit's top
/// lights (`inset 0 1px 0 …`) and hairline rings (`inset 0 0 0 1px …`).
class AuInset {
  const AuInset(this.color, {this.dx = 0, this.dy = 0, this.spread = 0});
  final Color color;
  final double dx, dy, spread;
}

/// A CSS box: outer shadows (blur and spread), a fill or gradient, a border
/// (uniform, or a bottom border only) and inset shadows, on any radii — what
/// `BoxDecoration` cannot do in one go (insets, a bottom-only border on a
/// rounded box). Paints behind [child]; sizes to it.
class AuBox extends StatelessWidget {
  const AuBox({
    super.key,
    this.radius = BorderRadius.zero,
    this.color,
    this.gradient,
    this.shadows = const [],
    this.insets = const [],
    this.border = 0,
    this.borderColor,
    this.bottom = 0,
    this.bottomColor,
    this.child,
    this.clip = false,
    this.clipShadows = false,
    this.insetEdge,
    this.insetsOver = false,
  });

  final BorderRadius radius;
  final Color? color;
  final Gradient? gradient;
  final List<BoxShadow> shadows;
  final List<AuInset> insets;

  /// A uniform border width (inside the box, as CSS `box-sizing: border-box`).
  final double border;
  final Color? borderColor;

  /// A bottom border only (the filled field's indicator).
  final double bottom;
  final Color? bottomColor;
  final Widget? child;

  /// Clip the child to the box (`overflow: hidden`).
  final bool clip;

  /// Outer shadows only outside the box, as CSS draws them (for a see-through fill).
  final bool clipShadows;

  /// Inset shadows start inside the border (CSS's padding box): the border's
  /// width, or this when the border is transparent (a filled field's sides).
  final double? insetEdge;

  /// Paint the inset shadows over [child] (a child that is the box's background, e.g. a gradient).
  final bool insetsOver;

  @override
  Widget build(BuildContext context) {
    Widget? ch = child;
    if (clip && ch != null) ch = ClipRRect(borderRadius: radius, child: ch);
    if (insetsOver) {
      return CustomPaint(
        painter: AuBoxPainter(this, part: 1),
        foregroundPainter: AuBoxPainter(this, part: 2),
        child: ch,
      );
    }
    return CustomPaint(painter: AuBoxPainter(this), child: ch);
  }
}

class AuBoxPainter extends CustomPainter {
  AuBoxPainter(this.b, {this.part = 0});
  final AuBox b;

  /// 0 everything · 1 all but the inset shadows · 2 the inset shadows only.
  final int part;

  @override
  void paint(Canvas canvas, Size size) {
    // Chrome paints boxes on whole device pixels (a pixel-snapped rect): snap ours the same way
    // when the canvas is only translated, so 1 px borders stay crisp where the HTML's are.
    var rect = Offset.zero & size;
    final m = canvas.getTransform();
    if (m[0] == m[5] && m[1] == 0 && m[4] == 0 && m[0] > 0) {
      final s = m[0], tx = m[12], ty = m[13];
      final l = tx.roundToDouble(), t = ty.roundToDouble();
      final r = (tx + size.width * s).roundToDouble(),
          bt = (ty + size.height * s).roundToDouble();
      rect = Rect.fromLTRB(
        (l - tx) / s,
        (t - ty) / s,
        (r - tx) / s,
        (bt - ty) / s,
      );
    }
    final rr = b.radius.toRRect(rect);
    canvas.save();
    _paint(canvas, rect, rr);
    canvas.restore();
  }

  void _paint(Canvas canvas, Rect rect, RRect rr) {
    if (part == 2) return _insets(canvas, rect, rr);
    if (b.clipShadows && b.shadows.isNotEmpty) {
      canvas.save();
      canvas.clipPath(_outside(rect.inflate(400), rr));
    }
    for (final s in b.shadows) {
      canvas.drawRRect(rr.shift(s.offset).inflate(s.spreadRadius), s.toPaint());
    }
    if (b.clipShadows && b.shadows.isNotEmpty) canvas.restore();
    if (b.color != null || b.gradient != null) {
      final p = Paint();
      if (b.gradient != null) {
        p.shader = b.gradient!.createShader(rect);
        if (b.color != null) canvas.drawRRect(rr, Paint()..color = b.color!);
      } else {
        p.color = b.color!;
      }
      canvas.drawRRect(rr, p);
    }
    if (b.border > 0 && b.borderColor != null && b.borderColor!.a > 0) {
      canvas.drawDRRect(
        rr,
        rr.deflate(b.border),
        Paint()..color = b.borderColor!,
      );
    }
    if (b.bottom > 0 && b.bottomColor != null) {
      // the bottom border's band, following the bottom corners
      canvas.save();
      canvas.clipRRect(rr);
      final inner = RRect.fromLTRBAndCorners(
        rect.left - 1,
        rect.top - 1,
        rect.right + 1,
        rect.bottom - b.bottom,
        bottomLeft: Radius.circular((rr.blRadiusX - b.bottom).clamp(0, 999)),
        bottomRight: Radius.circular((rr.brRadiusX - b.bottom).clamp(0, 999)),
      );
      canvas.drawPath(
        _outside(rect.inflate(2), inner),
        Paint()..color = b.bottomColor!,
      );
      canvas.restore();
    }
    if (part == 0) _insets(canvas, rect, rr);
  }

  void _insets(Canvas canvas, Rect rect, RRect rr) {
    final edge = b.insetEdge ?? 0;
    final pr = edge > 0 ? rr.deflate(edge) : rr;
    for (final s in b.insets) {
      if (s.color.a == 0) continue;
      canvas.save();
      canvas.clipRRect(pr);
      canvas.drawPath(
        _outside(
          rect.inflate(2),
          pr.shift(Offset(s.dx, s.dy)).deflate(s.spread),
        ),
        Paint()..color = s.color,
      );
      canvas.restore();
    }
  }

  /// [big] minus [hole] (an even-odd path).
  static Path _outside(Rect big, RRect hole) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(big)
    ..addRRect(hole);

  @override
  bool shouldRepaint(AuBoxPainter o) => true;
}

/// `box-shadow: 0 0 0 Npx color` (a ring outside the box) as a [BoxShadow].
BoxShadow auRing(double n, Color c) => BoxShadow(color: c, spreadRadius: n);

/// The CSS shadow helper, re-exported for blocks.
BoxShadow auShadow(
  double x,
  double y,
  double blur,
  Color c, {
  double spread = 0,
}) => cssShadow(x, y, blur, c, spread: spread);
