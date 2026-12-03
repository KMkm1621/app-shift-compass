import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../engine/fam_vecparts.dart';

/// heroes/constellation.js: 260 particles in the brand colour (seed 5) drift loosely, then gather
/// into the app's own logo — its mark rendered at 160 px and sampled on a 4 px grid (alpha > 100) —
/// and lock solid when you are in. Clock q: 0 loose · .35 a returning user · .7 Face ID · 1 formed.
/// An error bursts the points apart and blushes them red; offline dims and stalls them.
class ConstellationField {
  ConstellationField() {
    var seed = 5;
    double rnd() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    _rnd = rnd;
    for (var i = 0; i < n; i++) {
      p.add(
        ConstellationPoint(
          x: rnd() * w,
          y: rnd() * h,
          ph: rnd() * 6.28,
          sp: .4 + rnd() * .8,
          r: .8 + rnd() * 1.4,
        ),
      );
    }
    for (final q in p) {
      q.bx = (rnd() - .5) * 2;
      q.by = (rnd() - .5) * 2;
    }
  }

  static const double w = 300, h = 230;
  static const int n = 260;
  final List<ConstellationPoint> p = [];
  late final double Function() _rnd;
  bool ready = false;

  /// Takes the mark's sample points (engine.js `img.onload`).
  void target(List<(int, int)> pts) {
    for (final (i, q) in p.indexed) {
      final k = pts.isEmpty ? (80, 80) : pts[(i * 7919) % pts.length];
      q.tx = w / 2 - 80 + k.$1 + (_rnd() - .5) * 2;
      q.ty = h / 2 - 80 + k.$2 + (_rnd() - .5) * 2;
    }
    ready = true;
  }

  /// The mark at 160 px in black → its points (every 4 px where alpha > 100).
  static Future<List<(int, int)>> sample(String mark, String letter) async {
    final rec = ui.PictureRecorder();
    final cv = Canvas(rec);
    vxMark(cv, mark, const Color(0xFF000000), 160, letter: letter);
    final img = await rec.endRecording().toImage(160, 160);
    final data = await img.toByteData();
    img.dispose();
    final out = <(int, int)>[];
    if (data == null) return out;
    final b = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    for (var y = 0; y < 160; y += 4) {
      for (var x = 0; x < 160; x += 4) {
        if (b[(y * 160 + x) * 4 + 3] > 100) out.add((x, y));
      }
    }
    return out;
  }

  static double _io(double x) =>
      x < .5 ? 4 * x * x * x : 1 - math.pow(-2 * x + 2, 3) / 2;

  /// Paints in the 300 × 230 box.
  void paint(
    Canvas canvas, {
    required double q,
    required double t,
    required double burst,
    required String? err,
    required Color col,
    required Color error,
  }) {
    if (!ready) return;
    final gather =
        _io(((q - .05) / .95).clamp(0.0, 1.0)) *
        (1 - .55 * burst) *
        (err != null && err != 'offline' ? .7 : 1);
    final dim = err == 'offline' ? .4 : 1.0;
    final c = burst > .15 ? error : col;
    final paint = Paint();
    for (final o in p) {
      final wob = (1 - gather) * 10 + 1.2;
      final fx = o.x + math.cos(t * o.sp + o.ph) * wob,
          fy = o.y + math.sin(t * o.sp * .9 + o.ph) * wob;
      final x = fx + (o.tx - fx) * gather + o.bx * 46 * burst,
          y = fy + (o.ty - fy) * gather + o.by * 34 * burst;
      paint.color = c.withValues(alpha: c.a * (.28 + .62 * gather) * dim);
      canvas.drawCircle(Offset(x, y), o.r * (1 - .25 * gather), paint);
    }
  }
}

class ConstellationPoint {
  ConstellationPoint({
    required this.x,
    required this.y,
    required this.ph,
    required this.sp,
    required this.r,
  });
  final double x, y, ph, sp, r;
  double tx = ConstellationField.w / 2, ty = ConstellationField.h / 2;
  double bx = 0, by = 0;
}
