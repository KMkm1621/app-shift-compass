import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'kit.dart';

/// heroes/motifs/learning.js `learning-blocks`: wooden toy blocks with shapes
/// cut in their faces. One block waits on the welcome; each field you fill drops
/// the next onto the pile with a bounce until a pyramid stands. Sending, a gold
/// star hovers over the top; you're in when it lands and sparkles ("Well done").
/// An error knocks the top block off (it lies on its side); offline, grey.
class LearningBlocksHero extends AuVectorHero {
  const LearningBlocksHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double S = 56, D = 17, sx = 150, sy = 13;
  static const _word = {
    'invalid': 'Try again',
    'wrong': 'Oops',
    'code': 'Wrong code',
    'locked': 'Locked',
    'failed': 'Try again',
    'offline': 'Offline',
  };
  // the pyramid: three, two, one (front faces), the first already waiting
  static const _pos = <(double, double, double)>[
    (58, 152, 0),
    (114, 152, .25),
    (170, 152, .38),
    (86, 96, .52),
    (142, 96, .66),
    (114, 40, .8),
  ];
  static const _sparks = <(double, double)>[
    (-44, -20),
    (40, -30),
    (-30, 18),
    (46, 10),
    (0, -46),
    (-56, -4),
  ];
  static const _star =
      'M0 -21 L6.2 -7.6 L20.8 -6.5 L9.8 3.3 L13.2 17.6 L0 10 L-13.2 17.6 L-9.8 3.3 L-20.8 -6.5 L-6.2 -7.6 Z';

  static double bounce(double t) {
    const n = 7.5625, d = 2.75;
    if (t < 1 / d) return n * t * t;
    if (t < 2 / d) {
      t -= 1.5 / d;
      return n * t * t + .75;
    }
    if (t < 2.5 / d) {
      t -= 2.25 / d;
      return n * t * t + .9375;
    }
    t -= 2.625 / d;
    return n * t * t + .984375;
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final off = f.state == 'offline';
    group(
      canvas,
      () => _scene(canvas, f),
      filter: off ? CssFx.of([CssFx.grayscale(1)]) : null,
      opacity: off ? .8 : 1,
    );
  }

  void _shape(Canvas canvas, int k, double x, double y, Color col) {
    final cx = x + S / 2, cy = y + S / 2;
    final dk = mix(col, .62, const Color(0xFF000000)),
        lt = mix(col, .5, const Color(0xFFFFFFFF));
    void draw(Color c) {
      final fp = fillP(c), st = strokeP(c, 1);
      switch (k) {
        case 0:
          canvas.drawCircle(Offset(cx, cy), 12, fp);
          canvas.drawCircle(Offset(cx, cy), 12, st);
        case 1:
          final p = svgPath(
            'M$cx ${cy - 13} L${cx + 13} ${cy + 10} H${cx - 13} Z',
          );
          canvas.drawPath(p, fp);
          canvas.drawPath(p, st..strokeJoin = StrokeJoin.round);
        case 2:
          canvas.drawRRect(rrect(cx - 11, cy - 11, 22, 22, 3), fp);
          canvas.drawRRect(rrect(cx - 11, cy - 11, 22, 22, 3), st);
        case 3:
          final p = svgPath(
            'M$cx ${cy + 12} C${cx - 18} $cy ${cx - 10} ${cy - 15} $cx ${cy - 6} C${cx + 10} ${cy - 15} ${cx + 18} $cy $cx ${cy + 12} Z',
          );
          canvas.drawPath(p, fp);
          canvas.drawPath(p, st);
        case 4:
          canvas.save();
          rotateAbout(canvas, 180, cx, cy);
          final p = svgPath('M${cx - 12} ${cy - 8} h24 l-12 20 z');
          canvas.drawPath(p, fp);
          canvas.drawPath(p, st);
          canvas.restore();
        default:
          canvas.drawPath(
            svgPath('M${cx - 12} $cy h24 M$cx ${cy - 12} v24'),
            strokeP(c, 7, cap: StrokeCap.round),
          );
      }
    }

    canvas.save();
    canvas.translate(.8, 1);
    draw(lt);
    canvas.restore();
    group(canvas, opacity: .75, () => draw(dk));
  }

  void _cube(Canvas canvas, int k, double x, double y, List<Color> cols) {
    final col = cols[k];
    canvas.drawPath(
      svgPath('M$x $y l$D ${-D * .7} h$S l${-D} ${D * .7} z'),
      fillP(mix(col, .58, const Color(0xFFFFFFFF))),
    );
    canvas.drawPath(
      svgPath('M${x + S} $y l$D ${-D * .7} v$S l${-D} ${D * .7} z'),
      fillP(mix(col, .74, const Color(0xFF000000))),
    );
    canvas.drawRect(Rect.fromLTWH(x, y, S, S), fillP(col));
    canvas.drawRRect(
      rrect(x + 4, y + 4, S - 8, S - 8, 4),
      strokeP(mix(col, .78, const Color(0xFF000000)), 1.5, a: .5),
    );
    canvas.drawPath(
      svgPath('M${x + 1} ${y + S - 1} V${y + 1} H${x + S - 1}'),
      strokeP(const Color(0xFFFFFFFF), 2, a: .45),
    );
    _shape(canvas, k, x, y, col);
  }

  void _scene(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, t = f.t;
    final wood = hx('#e9b97c');
    final cols = [
      C.primary,
      C.band,
      wood,
      C.hl,
      mix(C.primary, .55, C.band),
      wood,
    ];
    final stop = bad != null && bad != 'offline';
    final hover = sp(q, .86, .9), land = sp(q, .94, 1);

    // the shadow (blur 4, clipped to its filter region)
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(46 - 41.6, 202 - 8, 208 * 1.4, 32));
    canvas.drawOval(
      ell(150, 210, 104, 8),
      blurred(fillP(const Color(0xFF000000), .16), 4),
    );
    canvas.restore();
    // the glow
    if (land > 0) {
      final r = Rect.fromCircle(center: const Offset(150, 50), radius: 84);
      canvas.drawCircle(
        const Offset(150, 50),
        84,
        shaderP(
          rad(r, .5, .5, .5, [
            (0, so(hx('#ffd54a'), .55)),
            (1, so(hx('#ffd54a'), 0)),
          ]),
          land,
        ),
      );
    }

    // lb-all (an error rocks it about 150 208)
    canvas.save();
    if (erring(f)) {
      rotateAbout(
        canvas,
        kf(f.err, const [(0, 0), (.3, -2), (.65, 1.2), (1, 0)]),
        150,
        208,
      );
    }
    for (final (i, (x, y, at)) in _pos.indexed) {
      final k = at != 0 ? sp(q, at - .1, at) : 1.0;
      final a = math.min(1.0, k * 3);
      if (stop && i == 5 && k > 0) {
        // knocked off, on its side: translate(−58, 52) rotate(−28°) about the fill-box centre
        final ox = x + (S + D) / 2, oy = y - D * .7 + (S + D * .7) / 2;
        canvas.save();
        canvas.translate(ox, oy);
        canvas.translate(-58, 52);
        canvas.rotate(-28 * math.pi / 180);
        canvas.translate(-ox, -oy);
        group(canvas, opacity: a, () => _cube(canvas, i, x, y, cols));
        canvas.restore();
        continue;
      }
      if (k > 0) {
        canvas.drawOval(
          ell(x + S / 2 + 6, y + S + 1, S / 2 + 6, 3),
          fillP(const Color(0xFF000000), .18 * k),
        );
      }
      if (a <= 0) continue;
      canvas.save();
      canvas.translate(0, -(1 - bounce(k)) * 70);
      group(canvas, opacity: a, () => _cube(canvas, i, x, y, cols));
      canvas.restore();
    }
    // the star: hovers while it sends, lands when you are in
    final bob = math.sin(t * 3) * 3;
    final y = sy - 24 * (1 - bounce(land)) + (land > 0 ? 0 : bob);
    final sa = stop ? 0.0 : math.max(hover, land);
    if (sa > 0) {
      canvas.save();
      canvas.translate(sx, y);
      canvas.rotate((1 - land) * -16 * math.pi / 180);
      canvas.scale(.8 + .2 * hover);
      group(canvas, opacity: sa, () {
        final p = svgPath(_star);
        canvas.drawPath(
          p,
          shaderP(
            lin(svgBox(_star), 0, 0, 1, 1, [
              (0, hx('#ffe680')),
              (.6, hx('#ffc21a')),
              (1, hx('#e79a00')),
            ]),
          ),
        );
        canvas.drawPath(p, strokeP(hx('#d48a00'), 1.5, join: StrokeJoin.round));
        canvas.drawPath(
          svgPath('M-3 -12 L-1 -16'),
          strokeP(const Color(0xFFFFFFFF), 2.4, cap: StrokeCap.round, a: .8),
        );
      });
      canvas.restore();
    }
    for (final (i, (x, y)) in _sparks.indexed) {
      final s = sp(q, .97 + i * .004, 1);
      if (s <= 0) continue;
      canvas.save();
      canvas.translate(sx, sy);
      canvas.scale(s);
      canvas.drawPath(
        svgPath(
          'M$x ${y - 6} L${x + 1.6} ${y - 1.6} L${x + 6} $y L${x + 1.6} ${y + 1.6} L$x ${y + 6} L${x - 1.6} ${y + 1.6} L${x - 6} $y L${x - 1.6} ${y - 1.6} Z',
        ),
        fillP(hx('#ffc21a'), s),
      );
      canvas.restore();
    }
    canvas.restore();

    // the pills
    final okA = bad != null ? 0.0 : land;
    if (okA > 0) {
      final b = back(land);
      canvas.save();
      canvas.translate(56, 40 + 8 - 8 * b);
      canvas.scale(.8 + .2 * b);
      group(canvas, opacity: okA, () {
        canvas.drawRRect(rrect(-56, -16, 112, 32, 16), fillP(C.ok));
        canvas.drawPath(
          svgPath('M-43 0l5.5 5.5 10-10'),
          strokeP(
            const Color(0xFFFFFFFF),
            3.4,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        svgText(canvas, 'Well done', 10, 5.5, size: 13.5, anchor: 'middle');
      });
      canvas.restore();
    }
    if (bad != null) {
      var a = 1.0, dy = 0.0, s = 1.0;
      if (erring(f)) {
        final e = sub(f, 260, errorMs);
        a = kf(e, const [(0, 0), (1, 1)]);
        dy = kf(e, const [(0, -8), (1, 0)]);
        s = kf(e, const [(0, .8), (1, 1)]);
      }
      canvas.save();
      canvas.translate(56, 40 + dy);
      canvas.scale(s);
      group(canvas, opacity: a, () {
        canvas.drawRRect(
          rrect(-54, -16, 108, 32, 16),
          fillP(bad == 'offline' ? C.muted : C.error),
        );
        svgText(
          canvas,
          _word[bad] ?? 'Oops',
          0,
          5.5,
          size: 13.5,
          anchor: 'middle',
        );
      });
      canvas.restore();
    }
  }
}
