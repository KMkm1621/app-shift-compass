import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/music.js `music-radio`: a tabletop radio in the brand colour. Each field sweeps
/// the needle along the band, warms the dial, raises the aerial and calms the static; it
/// fine-tunes while it sends and locks onto the station when you are in (the lamp lights, sound
/// rings out, "On air"). An error drops it back into static; offline the set is cold and grey.
class MusicRadioHero extends AuVectorHero {
  const MusicRadioHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const nx0 = 170.0, st = 224.0;

  // the static: fixed noise, so stills are exact (the JS Park–Miller generator, seed 5)
  static final List<double> _noise = () {
    var seed = 5;
    return List<double>.generate(64, (_) {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647 * 2 - 1;
    });
  }();

  static double _f1(double x) => (x * 10).roundToDouble() / 10;

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final moving = t > 0;
    final P = C.primary;
    Color body(double p) => cmix(P, p / 100, kBlack);
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final e = f.err;
    final erring = stop && e < 1;

    // paint(): the clock
    final fill0 = io(sp(q, .08, .85)), lock = sp(q, .94, 1);
    final fine = q > .86 && q < .94
        ? math.sin((q - .86) * 160) * 3 * (1 - sp(q, .86, .94))
        : 0.0;
    var nx = nx0 + (st - 6 - nx0) * fill0 + 6 * lock + fine;
    if (stop) nx = nx0 + (st - nx0) * .55;
    final light = off
        ? 0.0
        : stop
        ? .45
        : .25 + .75 * math.max(fill0, lock);
    final clean = stop || off
        ? 0.0
        : math.min(1.0, .15 + .65 * fill0 + .35 * lock);
    final ph = t * 6;
    final up = off ? 0.0 : sp(q, .1, .85);
    final lampO = stop ? 0.0 : lock;
    final lamphO = stop
        ? 0.0
        : lock * (moving ? .85 + .15 * math.sin(t * 4) : 1);
    final beat = !moving || stop
        ? 0.0
        : lock * math.max(0, math.sin(t * 8)) * .02;

    if (off) canvas.saveLayer(null, cssFilter(grayscale: 1, opacity: .75));

    // the shadow under the set
    final sh = ell(150, 212, 118, 9);
    blurred(
      canvas,
      sh,
      6,
      (m) => canvas.drawOval(sh, fill(a(kBlack, .22))..maskFilter = m),
      fx: -.2,
      fy: -.3,
      fw: 1.4,
      fh: 1.6,
    );

    // sound rings out of the speaker
    for (var i = 0; i < 3; i++) {
      final k = sp(q, .95 + i * .015, .98 + i * .015);
      final o = stop ? 0.0 : k * (.8 - i * .18);
      if (o <= 0) continue;
      canvas.drawPath(
        svgPath(
          'M${40 - i * 14} ${104 - i * 10} Q${22 - i * 18} 138 ${40 - i * 14} ${172 + i * 10}',
        ),
        stroke(a(P, o), 4.0 - i, cap: StrokeCap.round),
      );
    }

    // the set (an error shakes it)
    canvas.save();
    if (erring) {
      final p = run(e, errorMs, 380);
      if (p != null) {
        canvas.translate(
          keys(p, const [0, .25, .5, .75, 1], const [0, -5, 4, -2, 0]),
          0,
        );
      }
    }
    // the aerial
    Paint rod(Rect r) => shade(
      lin(
        r,
        0,
        0,
        1,
        0,
        [hx('#8d939c'), hx('#f4f6f8'), hx('#7d838c')],
        const [0, .45, 1],
      ),
    );
    canvas.save();
    canvas.translate(236, 74);
    canvas.rotate(-28 * math.pi / 180);
    for (final (x, y, w, h, r) in [
      (-1.2, -40 - 62 * up, 2.4, 40.0, 1.2),
      (-1.8, -40 - 30 * up, 3.6, 40.0, 1.8),
      (-2.6, -34.0, 5.2, 36.0, 2.6),
    ]) {
      final rect = Rect.fromLTWH(x, y, w, h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(r)),
        rod(rect),
      );
    }
    final tip = Rect.fromCircle(center: Offset(0, -34 - 66 * up), radius: 3.6);
    canvas.drawOval(tip, rod(tip));
    canvas.restore();
    // the handle
    canvas.drawPath(
      svgPath('M84 76 Q84 40 120 40 H180 Q216 40 216 76'),
      stroke(body(55), 9, cap: StrokeCap.round),
    );
    canvas.drawPath(
      svgPath('M86 74 Q87 45 120 44 H180'),
      stroke(a(kWhite, .2), 2.4, cap: StrokeCap.round),
    );
    canvas.drawRRect(rr(56, 198, 22, 8, 3), fill(body(45)));
    canvas.drawRRect(rr(222, 198, 22, 8, 3), fill(body(45)));
    // the body
    final bodyR = rr(38, 70, 224, 134, 28);
    canvas.drawRRect(
      bodyR,
      shade(
        lin(
          bodyR.outerRect,
          0,
          0,
          .4,
          1,
          [cmix(P, .78, kWhite), P, body(72)],
          const [0, .35, 1],
        ),
      ),
    );
    canvas.drawRRect(
      bodyR,
      shade(
        lin(
          bodyR.outerRect,
          0,
          0,
          0,
          1,
          [a(kWhite, .45), a(kWhite, 0)],
          const [0, .12],
        ),
      ),
    );
    canvas.drawRRect(rr(46, 78, 208, 118, 22), stroke(a(kBlack, .14), 1.5));
    canvas.drawRRect(rr(46, 79, 208, 118, 22), stroke(a(kWhite, .16), 1));
    // the speaker
    canvas.drawCircle(const Offset(102, 138), 50, fill(body(55)));
    canvas.drawCircle(
      const Offset(102, 138),
      47,
      fill(cmix(P, .3, hx('#c9b48f'))),
    );
    canvas.save();
    canvas.translate(102, 138);
    canvas.scale(1 + beat);
    canvas.translate(-102, -138);
    canvas.clipPath(Path()..addOval(ell(102, 138, 44, 44)));
    final cone = ell(102, 138, 44, 44);
    canvas.drawOval(
      cone,
      shade(
        svgRadial(
          cone,
          const Offset(.42, .38),
          .7,
          [hx('#f7efe0'), hx('#d9ccb4')],
          const [0, 1],
        ),
      ),
    );
    dots(canvas, cone, 7, 1.7, fill(a(hx('#3a2f22'), .55)));
    canvas.drawCircle(const Offset(86, 122), 30, fill(a(kWhite, .12)));
    canvas.restore();
    canvas.drawCircle(const Offset(102, 138), 44, stroke(a(kBlack, .18), 2));
    // the dial window
    canvas.drawRRect(rr(160, 88, 90, 56, 11), fill(body(50)));
    canvas.save();
    canvas.clipRRect(rr(164, 92, 82, 48, 8));
    const win = Rect.fromLTWH(164, 92, 82, 48);
    canvas.drawRect(win, fill(hx('#241a12')));
    if (light > 0) {
      canvas.drawRect(
        win,
        shade(
          lin(
            win,
            0,
            0,
            0,
            1,
            [a(hx('#fff3cf'), light), a(hx('#ffc56b'), light)],
            const [0, 1],
          ),
        ),
      );
    }
    final tk = stroke(hx('#3b2a18'), 1);
    for (var i = 0; i < 15; i++) {
      canvas.drawLine(
        Offset(170.0 + i * 5, 96),
        Offset(170.0 + i * 5, 96.0 + (i % 5 != 0 ? 4 : 8)),
        tk,
      );
    }
    canvas.drawPath(svgPath('M${st - 4} 112 h8 l-4 -5 z'), fill(P));
    final wave = Path();
    for (var i = 0; i <= 64; i++) {
      final x = 166 + i * 1.22, n = _noise[(i + (t * 20).floor()) % 64];
      final y =
          126 +
          (1 - clean) * n * (off ? 1 : 7) +
          clean * math.sin(i * .38 + ph) * 6 * (off ? 0 : 1);
      if (i == 0) {
        wave.moveTo(_f1(x), _f1(y));
      } else {
        wave.lineTo(_f1(x), _f1(y));
      }
    }
    canvas.drawPath(
      wave,
      stroke(hx('#3b2a18'), 1.6, cap: StrokeCap.round, join: StrokeJoin.round),
    );
    var ndx = 0.0;
    if (erring) {
      final p = run(e, errorMs, 420);
      if (p != null) ndx = keys(p, const [0, .6, 1], const [24, -4, 0]);
    }
    canvas.drawRRect(rr(nx - 1.1 + ndx, 94, 2.2, 44, 1), fill(C.error));
    canvas.drawRect(const Rect.fromLTWH(164, 92, 82, 16), fill(a(kWhite, .12)));
    canvas.restore();
    // the knobs
    _knob(canvas, 184, 170, (nx - nx0) * 4, body(60));
    _knob(canvas, 226, 170, 40, body(60));
    // the on-air lamp
    canvas.save();
    canvas.translate(244, 80);
    if (lamphO > 0) {
      final lr = ell(0, 0, 12, 12);
      canvas.drawOval(
        lr,
        shade(
          svgRadial(
            lr,
            const Offset(.5, .5),
            .5,
            [
              a(hx('#fff2c2'), lamphO),
              a(hx('#ffb23e'), lamphO),
              a(hx('#ffb23e'), 0),
            ],
            const [0, .4, 1],
          ),
        ),
      );
    }
    canvas.drawCircle(Offset.zero, 4.2, fill(body(40)));
    if (lampO > 0) {
      canvas.drawCircle(Offset.zero, 3.2, fill(a(hx('#ffd27a'), lampO)));
    }
    canvas.restore();
    canvas.restore(); // the set

    // On air
    final okO = bad != null ? 0.0 : lock;
    if (okO > 0) {
      canvas.save();
      canvas.translate(150, 16);
      canvas.translate(0, 8 - 8 * back(lock));
      canvas.scale(.8 + .2 * back(lock));
      group(canvas, okO, () {
        pill(canvas, 108, C.ok);
        tick(canvas, -40, kWhite);
        svgText(canvas, 'On air', 10, 5.5, 14, kWhite);
      });
      canvas.restore();
    }
    // the error pill
    if (bad != null) {
      canvas.save();
      canvas.translate(150, 16);
      var o = 1.0;
      final p = erring ? run(e, errorMs, 260) : null;
      if (p != null) {
        canvas.translate(0, lerp(-8, 0, p));
        canvas.scale(lerp(.8, 1, p));
        o = p;
      }
      group(canvas, o, () {
        pill(canvas, 118, off ? C.muted : C.error);
        svgText(canvas, kWord[bad] ?? 'Not quite', 0, 5.5, 13.5, kWhite);
      });
      canvas.restore();
    }
    if (off) canvas.restore();
  }

  void _knob(Canvas canvas, double x, double y, double rot, Color mark) {
    canvas.save();
    canvas.translate(x, y);
    canvas.drawCircle(const Offset(1.5, 3), 15, fill(a(kBlack, .2)));
    final k = ell(0, 0, 14, 14);
    canvas.drawOval(
      k,
      shade(
        lin(
          k,
          0,
          0,
          .6,
          1,
          [hx('#fbf7ef'), hx('#d9d0c0'), hx('#a99d88')],
          const [0, .6, 1],
        ),
      ),
    );
    canvas.save();
    canvas.rotate(rot * math.pi / 180);
    canvas.drawLine(
      const Offset(0, -12),
      const Offset(0, -5),
      stroke(mark, 3, cap: StrokeCap.round),
    );
    canvas.restore();
    canvas.drawPath(
      dashed(ellPath(0, 0, 14, 14), const [2, 3]),
      stroke(a(kWhite, .6), 1),
    );
    canvas.restore();
  }
}
