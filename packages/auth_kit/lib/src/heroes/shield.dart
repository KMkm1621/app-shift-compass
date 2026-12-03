import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/color.dart';
import '../engine/controller.dart';
import '../engine/css.dart';
import '../engine/fam_vecparts.dart';
import '../engine/hero.dart';
import '../engine/motion.dart';
import '../engine/svg.dart';

/// heroes/shield.js: the shield (two-step verification). Clock q: .1 intro (the edge draws in) ·
/// .3 scanning (a light sweeps) · .38 → .86 the code fills it from the bottom · .86 → .96 a check
/// draws · 1 protected (a soft glow). An error turns the rim red, the key gives way to a warning
/// mark and a ring of alarm goes out; offline greys it.
class ShieldHero extends AuVectorHero {
  const ShieldHero(this.c);
  final AuthController c;

  static const _p = 'M60 8 104 24v34c0 30-19 52-44 62C35 110 16 88 16 58V24z';

  @override
  Size get viewBox => const Size(120, 132);

  /// `.au-shield { height: 100%; max-width: 70% }`.
  @override
  double boxWidth(double w) => w * .7;

  @override
  int get errorMs => 620;

  @override
  bool get idle => true;

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final deep = c.design.stageTone == 'deep';
    final s = canvas.getTransform()[0];
    // the shake of an error (0 −8 6 −3 1 0 px, 420 ms)
    if (f.errKind != null && f.errKind != 'offline' && f.err < 1) {
      final t = f.err * errorMs;
      if (t < 420) {
        final p = kAuEase.transform(t / 420);
        final x = _lin(p, const [0, -8, 6, -3, 1, 0]);
        canvas.translate(x / s, 0);
      }
    }
    final offline = f.state == 'offline';
    if (offline) {
      canvas.saveLayer(
        null,
        Paint()
          ..colorFilter = vxSaturate(.3)
          ..color = const Color.fromRGBO(0, 0, 0, .7),
      );
    }
    if (deep) {
      final k = f.colors;
      vxDropShadows(canvas, (cv) => _draw(cv, f), [
        (0, 10, 24, const Color.fromRGBO(22, 8, 44, .45)),
        (0, 0, 22, cmix(k.glow, .3, kTransparent)),
      ]);
    } else {
      _draw(canvas, f);
    }
    if (offline) canvas.restore();
  }

  void _draw(Canvas canvas, AuHeroFrame f) {
    final AuColors k = f.colors;
    final q = f.q, t = f.t;
    final still = f.still || f.reduced;
    final err = f.state != null && f.state != 'offline';
    final shape = svgPath(_p);
    final bounds = shape.getBounds();
    // the soft glow once protected
    final glow =
        .08 * heroSp(q, .95, 1) * (still ? 1 : .8 + .2 * math.sin(t * 2));
    if (glow > 0) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(60, 68), width: 100, height: 108),
        Paint()..color = k.accent.withValues(alpha: glow),
      );
    }
    canvas.drawPath(shape, Paint()..color = k.bg);
    canvas.drawPath(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..color = k.line,
    );
    canvas.drawPath(
      shape,
      Paint()
        ..shader = svgLinear(
          bounds,
          Offset.zero,
          const Offset(.4, 1),
          [
            k.primary.withValues(alpha: .26),
            k.primary.withValues(alpha: .07),
            k.primary.withValues(alpha: .16),
          ],
          const [0, .6, 1],
        ),
    );
    canvas.save();
    canvas.clipPath(shape);
    final fill = heroSp(q, .38, .86);
    final fy = 132 - 132 * fill;
    if (fill > 0) {
      final r = Rect.fromLTWH(0, fy, 120, 132);
      canvas.drawRect(
        r,
        Paint()
          ..shader = svgLinear(
            r,
            Offset.zero,
            const Offset(0, 1),
            [k.primary.withValues(alpha: .85), k.primary],
            const [0, 1],
          ),
      );
    }
    final scanning = q > .2 && q < .38 ? 1 : 0;
    if (scanning > 0) {
      canvas.drawRect(
        Rect.fromLTWH(0, 10 + ((t * 70) % 110), 120, 10),
        Paint()..color = k.primary.withValues(alpha: .35),
      );
    }
    canvas.save();
    canvas.translate(18, -6);
    final sheen = svgPath('M8 0h34L0 74V40z');
    canvas.drawPath(
      sheen,
      Paint()
        ..shader = svgLinear(
          sheen.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          const [
            Color.fromRGBO(255, 255, 255, 0),
            Color.fromRGBO(255, 255, 255, .22),
            Color.fromRGBO(255, 255, 255, 0),
          ],
          const [0, .5, 1],
        ),
    );
    canvas.restore();
    canvas.drawPath(
      svgPath('M60 8 104 24v6L60 14 16 30v-6z'),
      Paint()..color = const Color.fromRGBO(255, 255, 255, .18),
    );
    canvas.restore();
    // the rim draws in (red with an error)
    final rim = heroSp(q, 0, .2);
    if (rim > 0) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeJoin = StrokeJoin.round;
      if (err) {
        p.color = k.error;
      } else {
        p.shader = svgLinear(
          bounds,
          Offset.zero,
          const Offset(1, 1),
          [
            const Color.fromRGBO(255, 255, 255, .95),
            k.primary,
            k.primary.withValues(alpha: .7),
          ],
          const [0, .45, 1],
        );
      }
      canvas.drawPath(svgTrim(shape, rim), p);
    }
    // the check seals it
    final chk = heroSp(q, .86, .96);
    if (chk > 0) {
      canvas.drawPath(
        svgTrim(svgPath('M40 62l14 14 28-30'), chk),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = k.onPrimary,
      );
    }
    // the alarm ring (one-off) and the warning mark
    final live = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    if (live) {
      final ms = f.err * errorMs;
      final p = kAuEase.transform((ms / 620).clamp(0, 1));
      final sc = .8 + .45 * p, op = .7 * (1 - p);
      if (op > 0) {
        canvas.drawCircle(
          const Offset(60, 66),
          52 * sc,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2 * sc
            ..color = k.error.withValues(alpha: op),
        );
      }
    }
    if (err) {
      var dy = 0.0, op = 1.0;
      if (live) {
        final p = kAuEase.transform((f.err * errorMs / 260).clamp(0, 1));
        dy = -6 * (1 - p);
        op = p;
      }
      canvas.save();
      canvas.translate(0, dy);
      final w = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = k.error.withValues(alpha: op);
      canvas.drawLine(const Offset(60, 46), const Offset(60, 70), w);
      canvas.drawCircle(
        const Offset(60, 84),
        1.5,
        Paint()..color = k.error.withValues(alpha: op),
      );
      canvas.drawCircle(const Offset(60, 84), 1.5, w);
      canvas.restore();
    } else {
      final ko = 1 - heroSp(q, .5, .8);
      if (ko > 0) {
        canvas.saveLayer(null, Paint()..color = ui.Color.fromRGBO(0, 0, 0, ko));
        final kp = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..color = k.accent;
        canvas.drawCircle(const Offset(52, 58), 10, kp);
        canvas.drawPath(svgPath('M60 64l18 18M70 74l6-6M74 78l6-6'), kp);
        canvas.restore();
      }
    }
  }

  static double _lin(double p, List<double> v) {
    final x = p * (v.length - 1);
    final i = x.floor().clamp(0, v.length - 2);
    return v[i] + (v[i + 1] - v[i]) * (x - i);
  }
}
