import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'hs_util.dart';

/// heroes/motifs/homeservices-2.js `homeservices-line`: a washing line between two posts and a
/// basket underneath. Each step of the form pegs out the next thing (a T-shirt in the brand colour,
/// socks, a striped towel, a shirt); while it sends a breeze lifts them; when you are in the sun
/// comes out, sparkles catch the washing and a "Fresh" tag pops. An error rolls in a rain cloud
/// and the shirt slips off one peg.
class HomeservicesLineHero extends Rig2Hero {
  const HomeservicesLineHero();

  @override
  String get word => 'Fresh';

  @override
  Offset get tagAt => const Offset(150, 20);

  @override
  int get errorMs => 360;

  static double _ry(double x) {
    final s = (x - 40) / 220;
    return 62 + 144 * s * (1 - s);
  }

  static const _g = [
    (80.0, -15.0, 15.0),
    (126.0, -8.0, 8.0),
    (174.0, -15.0, 15.0),
    (222.0, -14.0, 14.0),
  ];

  void _peg(Canvas cv, double x) {
    cv.save();
    cv.translate(x, f2(_ry(x) - 2));
    rect(cv, -2, -5, 4, 12, 1.2, fillP(const Color(0xFFC9A272)));
    cv.drawRect(
      const Rect.fromLTWH(-2, -5, 1.4, 12),
      fillP(const Color(0x59FFFFFF)),
    );
    cv.restore();
  }

  void _garment(Canvas cv, int i, Color P, Color dk) {
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    switch (i) {
      case 0:
        final tee = svgPath(
          'M-22 0l-14 9 6 11 8-4v32h44V16l8 4 6-11-14-9h-9q-6 7-12 0z',
        );
        cv.drawPath(
          tee,
          Paint()
            ..shader = bboxLinear(
              tee.getBounds(),
              0,
              0,
              1,
              1,
              [mixc(P, 75, white), P, mixc(P, 70, black)],
              const [0, .6, 1],
            ),
        );
        cv.drawPath(svgPath('M-9 0q9 9 18 0'), strokeP(a(black, .15), 2));
        cv.drawPath(svgPath('M-22 16v32'), strokeP(a(white, .25), 3));
      case 1:
        const sock = Color(0xFFF2EFE9);
        cv.drawPath(
          svgPath('M-12 0h8v24q0 4 3 6l5 3q3 3 0 6t-7 0l-9-7V0z'),
          fillP(sock),
        );
        cv.drawPath(svgPath('M-12 6h8M-12 13h8M-12 20h8'), strokeP(P, 3));
        cv.drawPath(
          svgPath('M4 0h8v26q0 4 3 6l5 3q3 3 0 6t-7 0l-9-7V0z'),
          fillP(sock),
        );
        cv.drawPath(svgPath('M4 6h8M4 13h8M4 20h8'), strokeP(P, 3));
      case 2:
        rect(cv, -20, 0, 40, 54, 2, fillP(const Color(0xFFFBFAF6)));
        cv.drawPath(svgPath('M-20 40h40M-20 45h40'), strokeP(a(dk, .8), 3));
        cv.drawPath(svgPath('M-20 4h40'), strokeP(a(black, .06), 4));
        cv.drawPath(svgPath('M14 0v54'), strokeP(a(black, .06), 6));
        cv.drawPath(
          dashPath(svgPath('M-20 54h40'), const [2, 2], 0, unit: null),
          strokeP(const Color(0xFFE2DED4), 2),
        );
      default:
        const line = Color(0xFF9DB8D4);
        cv.drawPath(
          svgPath(
            'M-18 0l-10 6 4 30 7-1v24h34V35l7 1 4-30-10-6h-8l-10 10-10-10z',
          ),
          fillP(const Color(0xFFCFE1F3)),
        );
        cv.drawPath(svgPath('M0 10v48'), strokeP(line, 1.4));
        for (final y in const <double>[18.0, 28, 38, 48]) {
          cv.drawCircle(Offset(2.6, y), 1.1, fillP(const Color(0xFF7A95B2)));
        }
        final collar = svgPath('M-8 0l8 10 8-10');
        cv.drawPath(collar, fillP(white));
        cv.drawPath(collar, strokeP(line, 1));
        cv.drawPath(svgPath('M-17 24h10'), strokeP(line, 1.4));
    }
  }

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = solid(C), dk = deepen(P).c, pc = P.c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline';
    final send = sp(q, .86, .9), fin = bad != null ? 0.0 : sp(q, .92, 1);
    final n = _g.length * sp(q, .12, .84);
    final last = math.max(0, math.min(_g.length - 1, n.ceil() - 1));

    // the sun
    final so = f2(fin);
    if (so > 0) {
      cv.save();
      cv.translate(252, f2(44 - 14 * eo(fin)));
      cv.scale(f2(.7 + .3 * eo(fin)));
      groupAlpha(cv, so);
      final r = ell(0, 0, 44, 44);
      cv.drawOval(
        r,
        Paint()
          ..shader = svgRadial(
            r,
            const Offset(.5, .5),
            .5,
            const [
              Color(0xFFFFF7D1),
              Color(0xFFFFE07A),
              Color(0x80FFD25A),
              Color(0x00FFD25A),
            ],
            const [0, .3, .55, 1],
          ),
      );
      cv.drawCircle(Offset.zero, 15, fillP(const Color(0xFFFFE27A)));
      cv.drawCircle(Offset.zero, 15, strokeP(a(white, .6), 2));
      cv.restore();
      cv.restore();
    }
    // the grass
    final gr = svgPath('M8 196q70-14 142-6t142 4v20H8z');
    cv.drawPath(
      gr,
      Paint()
        ..shader = svgLinear(
          gr.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF8CC66A), Color(0xFF5D9C45)],
          const [0, 1],
        ),
    );
    cv.drawPath(
      svgPath('M8 196q70-14 142-6t142 4'),
      strokeP(const Color(0xFFB7E09A), 1.5),
    );
    // the posts
    const wd = [Color(0xFF9A6B43), Color(0xFFC4936A), Color(0xFF7D5434)];
    const wds = <double>[0.0, .4, 1];
    for (final (x, y) in const [(40.0, 194.0), (260.0, 193.0)]) {
      cv.drawOval(
        ell(x + 3, y + 2, 12, 3),
        fillP(a(black, .2))..maskFilter = blur(3),
      );
      final post = Rect.fromLTWH(x - 3.5, 52, 7, y - 52);
      cv.drawRRect(
        rr(x - 3.5, 52, 7, y - 52, 2),
        Paint()
          ..shader = svgLinear(post, Offset.zero, const Offset(1, 0), wd, wds),
      );
      final bar = Rect.fromLTWH(x - 14, 52, 28, 7);
      cv.drawRRect(
        rr(x - 14, 52, 28, 7, 2),
        Paint()
          ..shader = svgLinear(bar, Offset.zero, const Offset(1, 0), wd, wds),
      );
    }
    // the line
    final ln = svgPath('M40 62Q150 134 260 62');
    cv.drawPath(ln, strokeP(const Color(0xFFE9E4DA), 2));
    cv.drawPath(ln.shift(const Offset(0, 1.2)), strokeP(a(black, .15), 1));
    // the washing
    for (final (i, (x, p0, p1)) in _g.indexed) {
      final k = sp(n, i.toDouble(), i + .75), y = _ry(x);
      final breeze =
          (t != 0 && !err
              ? math.sin(t * 1.8 + i) * (1.5 + 3 * send)
              : 3 * send) *
          (1 - .6 * fin);
      final o = f2(math.min(1, k * 2.5));
      final slip = err && i == last && k > .5;
      if (o > 0) {
        cv.save();
        cv.translate(x, f2(y - 26 * (1 - back(k))));
        final cx = slip ? p0 : 0.0;
        cv.translate(cx, 0);
        cv.rotate(rad(f2(slip ? 22 : breeze)));
        cv.translate(-cx, 0);
        cv.scale(1.12);
        groupAlpha(cv, o);
        if (jolting(f)) {
          cv.translate(
            0,
            kf(const [0, 4, -1, 0], f.err, offs: const [0, .3, .7, 1]),
          );
        }
        skewX(cv, f2(-breeze * .6));
        _garment(cv, i, pc, dk);
        cv.restore();
        cv.restore();
      }
      if (k > .7) {
        _peg(cv, x + p0);
        if (!slip) _peg(cv, x + p1);
      }
    }
    // the sparkles
    for (final (i, (x, y)) in const [
      (86.0, 84.0),
      (176.0, 104.0),
      (224.0, 96.0),
    ].indexed) {
      final k = sp(fin, .35 + i * .15, .6 + i * .15);
      final o = f2(k * (t != 0 ? .6 + .4 * math.sin(t * 4 + i * 2) : 1));
      if (o <= 0) continue;
      cv.drawPath(
        svgPath(
          'M$x ${y - 7}l1.6 5.4 5.4 1.6-5.4 1.6-1.6 5.4-1.6-5.4-5.4-1.6 5.4-1.6z',
        ),
        fillP(a(white, o)),
      );
    }
    // the basket
    cv.save();
    cv.translate(150, 196);
    cv.drawOval(ell(0, 2, 34, 5), fillP(a(black, .2))..maskFilter = blur(3));
    cv.drawPath(
      svgPath('M-30-22h60l-6 22h-48z'),
      fillP(const Color(0xFFD3AE7C)),
    );
    const wick = Color(0xFFA57F50);
    cv.drawPath(svgPath('M-30-22h60'), roundP(wick, 3));
    for (final x in const <double>[-20.0, -10, 0, 10, 20]) {
      cv.drawPath(svgPath('M$x -20l${x / 10} 20'), strokeP(a(wick, .7), 1.2));
    }
    cv.drawPath(svgPath('M-26-11h52'), strokeP(a(wick, .7), 1.2));
    cv.drawPath(
      svgPath('M-18-22q4-8 14-6t16-2'),
      roundP(const Color(0xFFF3EFE8), 7),
    );
    cv.restore();
    // the rain cloud (an error)
    if (err) {
      cv.save();
      cv.translate(78, 26);
      cv.drawOval(ell(0, 6, 34, 12), fillP(const Color(0xFF8B929C)));
      cv.drawCircle(const Offset(-12, 0), 13, fillP(const Color(0xFF9AA1AB)));
      cv.drawCircle(const Offset(8, -4), 16, fillP(const Color(0xFFA3AAB4)));
      cv.translate(0, f2(t != 0 ? (t * 18) % 6 : 0));
      cv.drawPath(
        svgPath('M-20 22l-3 8M-6 24l-3 8M8 22l-3 8M20 24l-3 8'),
        roundP(const Color(0xFF8FB6D9), 2),
      );
      cv.restore();
    }
  }
}
