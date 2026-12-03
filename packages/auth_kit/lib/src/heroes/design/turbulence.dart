import 'dart:math' as math;

/// SVG `<feTurbulence>` (the Filter Effects reference code, as Chrome's Skia runs it): Perlin noise
/// from a seed, sampled per channel (0 R · 1 G · 2 B · 3 A) at a point in the filter's user space.
class SvgTurbulence {
  SvgTurbulence(int seed) {
    var s = _setupSeed(seed);
    int rnd() => s = _random(s);
    var i = 0;
    for (var k = 0; k < 4; k++) {
      for (i = 0; i < _b; i++) {
        _lattice[i] = i;
        for (var j = 0; j < 2; j++) {
          _grad[k][i][j] = ((rnd() % (_b + _b)) - _b) / _b;
        }
        final g = _grad[k][i];
        final n = math.sqrt(g[0] * g[0] + g[1] * g[1]);
        g[0] /= n;
        g[1] /= n;
      }
    }
    while (--i > 0) {
      final k = _lattice[i];
      final j = rnd() % _b;
      _lattice[i] = _lattice[j];
      _lattice[j] = k;
    }
    for (i = 0; i < _b + 2; i++) {
      _lattice[_b + i] = _lattice[i];
      for (var k = 0; k < 4; k++) {
        for (var j = 0; j < 2; j++) {
          _grad[k][_b + i][j] = _grad[k][i][j];
        }
      }
    }
  }

  static const _b = 0x100, _bm = 0xff, _perlinN = 0x1000;
  static const _m = 2147483647, _a = 16807, _q = 127773, _r = 2836;
  final _lattice = List<int>.filled(_b + _b + 2, 0);
  final _grad = [
    for (var k = 0; k < 4; k++)
      [for (var i = 0; i < _b + _b + 2; i++) List<double>.filled(2, 0)],
  ];

  static int _setupSeed(int s) {
    if (s <= 0) s = -(s % (_m - 1)) + 1;
    if (s > _m - 1) s = _m - 1;
    return s;
  }

  static int _random(int s) {
    var r = _a * (s % _q) - _r * (s ~/ _q);
    if (r <= 0) r += _m;
    return r;
  }

  double _noise2(int ch, double vx, double vy) {
    var t = vx + _perlinN;
    final bx0 = t.toInt() & _bm, bx1 = (bx0 + 1) & _bm;
    final rx0 = t - t.toInt(), rx1 = rx0 - 1;
    t = vy + _perlinN;
    final by0 = t.toInt() & _bm, by1 = (by0 + 1) & _bm;
    final ry0 = t - t.toInt(), ry1 = ry0 - 1;
    final i = _lattice[bx0], j = _lattice[bx1];
    final b00 = _lattice[i + by0], b10 = _lattice[j + by0];
    final b01 = _lattice[i + by1], b11 = _lattice[j + by1];
    final sx = rx0 * rx0 * (3 - 2 * rx0), sy = ry0 * ry0 * (3 - 2 * ry0);
    final g = _grad[ch];
    var q = g[b00];
    var u = rx0 * q[0] + ry0 * q[1];
    q = g[b10];
    var v = rx1 * q[0] + ry0 * q[1];
    final a = u + sx * (v - u);
    q = g[b01];
    u = rx0 * q[0] + ry1 * q[1];
    q = g[b11];
    v = rx1 * q[0] + ry1 * q[1];
    final b = u + sx * (v - u);
    return a + sy * (b - a);
  }

  /// `type="fractalNoise"`: the channel's value 0..1 at (x, y).
  double fractal(int ch, double x, double y, double freq, int octaves) {
    var vx = x * freq, vy = y * freq, sum = 0.0, ratio = 1.0;
    for (var o = 0; o < octaves; o++) {
      sum += _noise2(ch, vx, vy) / ratio;
      vx *= 2;
      vy *= 2;
      ratio *= 2;
    }
    return ((sum + 1) / 2).clamp(0.0, 1.0);
  }
}
