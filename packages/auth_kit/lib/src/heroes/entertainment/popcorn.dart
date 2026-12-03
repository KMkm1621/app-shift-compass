import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/entertainment-2.js `entertainment-popcorn`: a striped popcorn bucket in the brand
/// colour. Each step pops another handful in; sending, one kernel hangs in the air; you're in: it
/// overflows, pieces jump out and five stars light in an arc ("Movie night"). An error knocks the
/// top off the pile.
class EntertainmentPopcornHero extends AuVectorHero {
  const EntertainmentPopcornHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  /// The kernels, lowest first: (x, y, its rotation).
  static final List<(double, double, double)> _k = () {
    final k = <(double, double, double)>[];
    for (var r = 0; r < 6; r++) {
      final n = 9 - r, w = 112.0 - r * 13;
      for (var j = 0; j < n; j++) {
        final i = k.length;
        k.add((
          150 - w / 2 + (j + .5) * (w / n) + ((r * 7 + j * 13) % 7) - 3,
          112.0 - r * 10 + ((j * 5) % 4),
          ((i * 47) % 360).toDouble(),
        ));
      }
    }
    return k;
  }();

  static void _kernel(Canvas canvas) {
    for (final (x, y, r, c) in const [
      (-3.0, -1.0, 6.6, 0xe6c98c),
      (3.0, -2.0, 6.0, 0xe6c98c),
      (0.0, 3.0, 6.2, 0xdcb975),
      (-3.0, -1.0, 6.0, 0xfff8e6),
      (3.0, -2.0, 5.4, 0xfffdf4),
      (0.0, 3.0, 5.6, 0xfbecc5),
      (-1.0, 0.0, 1.8, 0xe9b85a),
      (-2.5, -3.0, 1.6, 0xffffff),
    ]) {
      canvas.drawCircle(Offset(x, y), r, fillP(hx(c)));
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, e = f.err;
    final V = AuHex.color(entVivid(C));
    final stop = bad != null && bad != 'offline';
    final erring = stop && e < 1;
    final moving = f.t > 0, t = f.t;
    final done = stop ? 0.0 : esp(q, .93, 1);
    final fill = stop
        ? math.min(.45, .1 + .85 * esp(q, .05, .85))
        : .1 + .9 * esp(q, .05, .86);
    final n = jsRound(_k.length * fill);
    if (bad == 'offline') greyLayer(canvas, .7);

    // the error rocks the whole svg about its centre
    canvas.save();
    if (erring) {
      canvas.translate(150, 115);
      canvas.rotate(
        keyframes(
              subP(e, 400, 400),
              const [0, .25, .55, 1],
              const [0, -2.5, 2, 0],
            ) *
            math.pi /
            180,
      );
      canvas.translate(-150, -115);
    }

    blurEllipse(canvas, 150, 208, 74, 8, op(kBlack, .25), 5);

    // the stars
    final so = stop ? .35 : .5 + .5 * math.min(1, fill * 1.1);
    final star = svgPath(
      'M0 -10L2.9 -3.6 9.8 -3.1 4.6 1.4 6.1 8.1 0 4.6-6.1 8.1-4.6 1.4-9.8-3.1-2.9-3.6Z',
    );
    for (var i = 0; i < 5; i++) {
      final a = math.pi * (1.15 + i * .175);
      final k = esp(done, .3 + i * .1, .5 + i * .1);
      canvas.save();
      canvas.translate(150 + math.cos(a) * 100, 134 + math.sin(a) * 94);
      canvas.scale(1 + .4 * math.sin(math.pi * k));
      alphaLayer(canvas, so);
      canvas.drawPath(star, fillP(k > .5 ? hx(0xffc83d) : hx(0xd7dbe2)));
      canvas.drawPath(star, strokeP(hx(0x9ea4ae), 1.2, join: StrokeJoin.round));
      canvas.restore();
      canvas.restore();
    }
    // the pile (the HTML shows n + 1: its ".3" opacity is written as "1")
    for (final (i, (x, y, r)) in _k.indexed) {
      if (i >= n + 1) break;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(r * math.pi / 180);
      _kernel(canvas);
      canvas.restore();
    }
    // the kernels in the air
    for (var i = 0; i < 3; i++) {
      double x, y, o;
      if (i == 0 && q > .86 && done <= 0) {
        x = 160;
        y = 30 + (moving ? 3 * math.sin(t * 5) : 0);
        o = 1;
      } else {
        final k2 = esp(done, i * .08, .6 + i * .08), dir = const [-1, 1, .3][i];
        x = 150 + dir * 70 * k2;
        y = 48 - 60 * k2 + 120 * k2 * k2;
        o = k2 > 0 && k2 < 1 ? 1 : 0;
      }
      if (o <= 0) continue;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate((i * 60 + 200 * done) * math.pi / 180);
      _kernel(canvas);
      canvas.restore();
    }
    // the bucket
    final bk = svgPath('M94 104H206L192 204H108Z');
    final cream = fillP(hx(0xfbf7ef));
    canvas.drawPath(bk, cream);
    canvas.save();
    canvas.clipPath(bk);
    for (var i = 0; i < 6; i++) {
      canvas.drawPath(
        svgPath(
          'M${98 + i * 20} 100L${110 + i * 15} 210H${120 + i * 15}L${110 + i * 20} 100Z',
        ),
        fillP(V),
      );
    }
    canvas.drawPath(
      bk,
      Paint()
        ..shader = svgLinear(
          bk.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          [op(kBlack, .22), op(kWhite, .12), op(kBlack, 0), op(kBlack, .3)],
          const [0, .35, .6, 1],
        ),
    );
    canvas.restore();
    canvas.drawPath(
      svgPath('M90 100H210Q212 100 211 104L209 110H91L89 104Q88 100 90 100Z'),
      cream,
    );
    canvas.drawPath(svgPath('M91 110H209'), strokeP(op(kBlack, .12), 1.5));
    canvas.drawPath(svgPath('M92 102H208'), strokeP(kWhite, 1.5));
    canvas.save();
    canvas.translate(150, 158);
    canvas.drawCircle(Offset.zero, 17, cream);
    canvas.drawCircle(Offset.zero, 17, strokeP(V, 2.4));
    canvas.drawPath(svgPath('M-6 -8L9 0-6 8Z'), fillP(V));
    canvas.restore();

    tagOk(canvas, C, 'Movie night', 150, 16, esp(done, .5, 1));
    tagErr(canvas, C, bad, 150, 16, e, 400);
    canvas.restore();
    if (bad == 'offline') canvas.restore();
  }
}
