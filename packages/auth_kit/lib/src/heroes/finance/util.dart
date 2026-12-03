// Helpers of the finance scenes: SVG dashes, a circle that starts where SVG's
// does, and feTurbulence (fractalNoise) for the PAID stamp's ink.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// An SVG `<circle>` as a path that starts at (cx + r, cy) and runs clockwise,
/// so its dashes fall where SVG's do.
Path svgCircle(double cx, double cy, double r) {
  final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
  return Path()
    ..moveTo(cx + r, cy)
    ..arcTo(rect, 0, math.pi, false)
    ..arcTo(rect, math.pi, math.pi, false)
    ..close();
}

/// SVG `stroke-dasharray` (+ `stroke-dashoffset`) over every contour of [p],
/// the pattern restarting on each subpath as SVG does.
Path svgDash(Path p, List<double> pattern, {double offset = 0}) {
  final total = pattern.fold(0.0, (a, b) => a + b);
  final out = Path();
  if (total <= 0) return p;
  for (final m in p.computeMetrics()) {
    var d = -(offset % total);
    var i = 0;
    while (d < m.length) {
      final len = pattern[i % pattern.length];
      if (i.isEven) {
        final a = math.max(0.0, d), b = math.min(m.length, d + len);
        if (b > a) out.addPath(m.extractPath(a, b), Offset.zero);
      }
      d += len;
      i++;
    }
  }
  return out;
}

/// `pathLength="1"` with `stroke-dasharray: d 1`: the first [d] of the path.
/// (A zero-length dash with a round cap still draws a dot, as SVG does.)
Path svgDashStart(Path p, double d) {
  final ms = p.computeMetrics().toList();
  final total = ms.fold(0.0, (a, m) => a + m.length);
  final out = Path();
  var left = total * d;
  for (final m in ms) {
    if (left < 0) break;
    out.addPath(m.extractPath(0, math.min(left, m.length)), Offset.zero);
    left -= m.length;
  }
  return out;
}

// ---- feTurbulence (SVG 1.1 reference implementation) ----------------------------

class _Perlin {
  _Perlin(int seed) {
    const bs = 256;
    const m = 2147483647, a = 16807, q = 127773, r = 2836;
    if (seed <= 0) seed = -(seed % (m - 1)) + 1;
    if (seed > m - 1) seed = m - 1;
    int rnd(int s) {
      var res = a * (s % q) - r * (s ~/ q);
      if (res <= 0) res += m;
      return res;
    }

    for (var k = 0; k < 4; k++) {
      for (var i = 0; i < bs; i++) {
        lattice[i] = i;
        for (var j = 0; j < 2; j++) {
          seed = rnd(seed);
          grad[k][i][j] = ((seed % (bs + bs)) - bs) / bs;
        }
        final s = math.sqrt(
          grad[k][i][0] * grad[k][i][0] + grad[k][i][1] * grad[k][i][1],
        );
        grad[k][i][0] /= s;
        grad[k][i][1] /= s;
      }
    }
    var i = bs - 1;
    while (i > 0) {
      final k = lattice[i];
      seed = rnd(seed);
      final j = seed % bs;
      lattice[i] = lattice[j];
      lattice[j] = k;
      i--;
    }
    for (var i = 0; i < bs + 2; i++) {
      lattice[bs + i] = lattice[i];
      for (var k = 0; k < 4; k++) {
        for (var j = 0; j < 2; j++) {
          grad[k][bs + i][j] = grad[k][i][j];
        }
      }
    }
  }

  final lattice = List<int>.filled(514, 0);
  final grad = List.generate(
    4,
    (_) => List.generate(514, (_) => List<double>.filled(2, 0)),
  );

  double noise2(int ch, double x, double y) {
    double sc(double t) => t * t * (3 - 2 * t);
    var t = x + 4096;
    final bx0 = t.toInt() & 255, bx1 = (bx0 + 1) & 255;
    final rx0 = t - t.toInt(), rx1 = rx0 - 1;
    t = y + 4096;
    final by0 = t.toInt() & 255, by1 = (by0 + 1) & 255;
    final ry0 = t - t.toInt(), ry1 = ry0 - 1;
    final i = lattice[bx0], j = lattice[bx1];
    final b00 = lattice[i + by0], b10 = lattice[j + by0];
    final b01 = lattice[i + by1], b11 = lattice[j + by1];
    final sx = sc(rx0), sy = sc(ry0);
    final g = grad[ch];
    var u = rx0 * g[b00][0] + ry0 * g[b00][1];
    var v = rx1 * g[b10][0] + ry0 * g[b10][1];
    final a = u + sx * (v - u);
    u = rx0 * g[b01][0] + ry1 * g[b01][1];
    v = rx1 * g[b11][0] + ry1 * g[b11][1];
    final b = u + sx * (v - u);
    return a + sy * (b - a);
  }

  /// fractalNoise, one channel: (Σ noise / 2^o + 1) / 2, clamped.
  double fractal(int ch, double x, double y, double freq, int octaves) {
    var sum = 0.0, ratio = 1.0, vx = x * freq, vy = y * freq;
    for (var o = 0; o < octaves; o++) {
      sum += noise2(ch, vx, vy) / ratio;
      vx *= 2;
      vy *= 2;
      ratio *= 2;
    }
    return ((sum + 1) / 2).clamp(0.0, 1.0);
  }
}

/// A mask of quads over [area] (user units, [res] cells per unit) whose alpha is
/// `clamp(m · A + b)` of the fractalNoise alpha A (feTurbulence →
/// feColorMatrix alpha row `0 0 0 m b`). Drawn with BlendMode.dstIn over a
/// layer, it is feComposite `in` with the SourceGraphic. Cached by its inputs.
ui.Vertices turbulenceMask({
  required Rect area,
  double res = 2,
  double freq = .9,
  int octaves = 1,
  int seed = 3,
  double m = -.9,
  double b = 1.25,
}) {
  final key = '$area $res $freq $octaves $seed $m $b';
  return _masks.putIfAbsent(key, () {
    final pn = _Perlin(seed);
    final nx = (area.width * res).ceil(), ny = (area.height * res).ceil();
    final pos = Float32List(nx * ny * 8);
    final col = Int32List(nx * ny * 4);
    final idx = Uint16List(nx * ny * 6);
    var p = 0, c = 0, ix = 0;
    for (var y = 0; y < ny; y++) {
      for (var x = 0; x < nx; x++) {
        final x0 = area.left + x / res, y0 = area.top + y / res;
        final x1 = x0 + 1 / res, y1 = y0 + 1 / res;
        // sampled at the cell's centre
        final A = pn.fractal(3, x0 + .5 / res, y0 + .5 / res, freq, octaves);
        final al = (m * A + b).clamp(0.0, 1.0);
        final argb = ((al * 255).round() << 24) | 0x000000;
        final v0 = c;
        pos.setAll(p, [x0, y0, x1, y0, x1, y1, x0, y1]);
        p += 8;
        for (var k = 0; k < 4; k++) {
          col[c++] = argb;
        }
        idx.setAll(ix, [v0, v0 + 1, v0 + 2, v0, v0 + 2, v0 + 3]);
        ix += 6;
      }
    }
    return ui.Vertices.raw(
      ui.VertexMode.triangles,
      pos,
      colors: col,
      indices: idx,
    );
  });
}

final Map<String, ui.Vertices> _masks = {};
