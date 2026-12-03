// Helpers the homeservices scenes need beyond scene_kit.dart: objectBoundingBox gradients
// (any angle, as SVG maps them through the box), skewX, and SVG's feTurbulence (the spec's
// reference code) baked into a vertex mesh.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// An SVG `<linearGradient x1 y1 x2 y2>` in objectBoundingBox units: built in the unit square and
/// mapped through [b], so a diagonal on a tall box keeps SVG's skewed isolines.
ui.Gradient bboxLinear(
  Rect b,
  double x1,
  double y1,
  double x2,
  double y2,
  List<Color> colors,
  List<double> stops,
) {
  final m = Matrix4.identity()
    ..translateByDouble(b.left, b.top, 0, 1)
    ..scaleByDouble(b.width, b.height, 1, 1);
  return ui.Gradient.linear(
    Offset(x1, y1),
    Offset(x2, y2),
    colors,
    stops,
    TileMode.clamp,
    m.storage,
  );
}

/// `transform="skewX(deg)"`.
void skewX(Canvas cv, double deg) => cv.skew(math.tan(deg * math.pi / 180), 0);

/// SVG feTurbulence (filter effects spec reference implementation, no stitching).
class Turbulence {
  Turbulence(int seed) {
    const bSize = 0x100;
    var s = seed;
    const m = 2147483647, aa = 16807, qq = 127773, rr = 2836;
    if (s <= 0) s = -(s % (m - 1)) + 1;
    if (s > m - 1) s = m - 1;
    int rnd(int x) {
      var r = aa * (x % qq) - rr * (x ~/ qq);
      if (r <= 0) r += m;
      return r;
    }

    for (var k = 0; k < 4; k++) {
      for (var i = 0; i < bSize; i++) {
        _lat[i] = i;
        for (var j = 0; j < 2; j++) {
          s = rnd(s);
          _g[k][i * 2 + j] = ((s % (bSize + bSize)) - bSize) / bSize;
        }
        final gx = _g[k][i * 2], gy = _g[k][i * 2 + 1];
        final l = math.sqrt(gx * gx + gy * gy);
        _g[k][i * 2] = gx / l;
        _g[k][i * 2 + 1] = gy / l;
      }
    }
    var i = bSize;
    while (--i > 0) {
      final k = _lat[i];
      s = rnd(s);
      final j = s % bSize;
      _lat[i] = _lat[j];
      _lat[j] = k;
    }
    for (i = 0; i < bSize + 2; i++) {
      _lat[bSize + i] = _lat[i];
      for (var k = 0; k < 4; k++) {
        _g[k][(bSize + i) * 2] = _g[k][i * 2];
        _g[k][(bSize + i) * 2 + 1] = _g[k][i * 2 + 1];
      }
    }
  }

  final _lat = Int32List(0x100 + 0x100 + 2);
  final _g = List.generate(4, (_) => Float64List((0x100 + 0x100 + 2) * 2));

  double _noise2(int ch, double vx, double vy) {
    const bm = 0xff, pn = 0x1000;
    var t = vx + pn;
    final bx0 = t.toInt() & bm, bx1 = (bx0 + 1) & bm;
    final rx0 = t - t.toInt(), rx1 = rx0 - 1;
    t = vy + pn;
    final by0 = t.toInt() & bm, by1 = (by0 + 1) & bm;
    final ry0 = t - t.toInt(), ry1 = ry0 - 1;
    final i = _lat[bx0], j = _lat[bx1];
    final b00 = _lat[i + by0], b10 = _lat[j + by0];
    final b01 = _lat[i + by1], b11 = _lat[j + by1];
    final sx = rx0 * rx0 * (3 - 2 * rx0), sy = ry0 * ry0 * (3 - 2 * ry0);
    final g = _g[ch];
    var u = rx0 * g[b00 * 2] + ry0 * g[b00 * 2 + 1];
    var v = rx1 * g[b10 * 2] + ry0 * g[b10 * 2 + 1];
    final a = u + sx * (v - u);
    u = rx0 * g[b01 * 2] + ry1 * g[b01 * 2 + 1];
    v = rx1 * g[b11 * 2] + ry1 * g[b11 * 2 + 1];
    final b = u + sx * (v - u);
    return a + sy * (b - a);
  }

  /// The raw turbulence sum of channel [ch] at user point (x, y).
  double sum(
    int ch,
    double x,
    double y,
    double fx,
    double fy,
    int octaves, {
    bool fractal = true,
  }) {
    var vx = x * fx, vy = y * fy, ratio = 1.0, s = 0.0;
    for (var o = 0; o < octaves; o++) {
      final n = _noise2(ch, vx, vy);
      s += (fractal ? n : n.abs()) / ratio;
      vx *= 2;
      vy *= 2;
      ratio *= 2;
    }
    return s;
  }

  /// fractalNoise's channel value: (sum + 1) / 2, clamped.
  double fractal(int ch, double x, double y, double fx, double fy, int oct) =>
      ((sum(ch, x, y, fx, fy, oct) + 1) / 2).clamp(0.0, 1.0);
}

/// A linear-light channel (filters run in linearRGB) back to sRGB.
double linToSrgb(double v) =>
    v <= .0031308 ? v * 12.92 : 1.055 * math.pow(v, 1 / 2.4).toDouble() - .055;

/// A rect of [rect] filled by a noise field: [alphaAt] gives each vertex's alpha (grid [step]
/// units), [rgb] the colour. Drawn as one triangle mesh.
ui.Vertices noiseMesh(
  Rect rect,
  double step,
  Color rgb,
  double Function(double x, double y) alphaAt,
) {
  final nx = (rect.width / step).ceil() + 1,
      ny = (rect.height / step).ceil() + 1;
  final pos = Float32List(nx * ny * 2);
  final cols = Int32List(nx * ny);
  for (var j = 0; j < ny; j++) {
    for (var i = 0; i < nx; i++) {
      final x = math.min(rect.right, rect.left + i * step);
      final y = math.min(rect.bottom, rect.top + j * step);
      final k = j * nx + i;
      pos[k * 2] = x;
      pos[k * 2 + 1] = y;
      final al = alphaAt(x, y).clamp(0.0, 1.0);
      cols[k] = rgb.withValues(alpha: al).toARGB32();
    }
  }
  final idx = Uint16List((nx - 1) * (ny - 1) * 6);
  var n = 0;
  for (var j = 0; j < ny - 1; j++) {
    for (var i = 0; i < nx - 1; i++) {
      final k = j * nx + i;
      idx[n++] = k;
      idx[n++] = k + 1;
      idx[n++] = k + nx;
      idx[n++] = k + 1;
      idx[n++] = k + nx + 1;
      idx[n++] = k + nx;
    }
  }
  return ui.Vertices.raw(VertexMode.triangles, pos, colors: cols, indices: idx);
}
