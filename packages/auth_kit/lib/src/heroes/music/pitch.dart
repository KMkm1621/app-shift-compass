import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/music-2.js `music-pitch`: a karaoke screen of pitch bars and your voice as a
/// glowing comet, a stage mic in the brand colour beside it. The comet sings along the bars as
/// the form fills and every bar it hits fills gold; it holds the long last note while it sends;
/// when you are in the last bar fills, the score meter tops out and stars burst ("Perfect"). An
/// error sends the comet off key in red and the bar it misses stays empty; offline, grey.
class MusicPitchHero extends AuVectorHero {
  const MusicPitchHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  // the song: (x, width, pitch row)
  static const _bars = [
    (44.0, 26.0, 4),
    (74.0, 20.0, 3),
    (98.0, 30.0, 2),
    (132.0, 18.0, 3),
    (154.0, 26.0, 1),
    (184.0, 22.0, 2),
    (210.0, 48.0, 0),
  ];
  static double _ry(int r) => 52.0 + r * 18;

  // the voice line: through every bar's centre, gliding between them
  static final List<(double, double)> _pts = [
    for (final (x, w, r) in _bars) ...[(x, _ry(r)), (x + w, _ry(r))],
  ];

  static double _yAt(double x) {
    for (var i = 0; i < _pts.length - 1; i++) {
      if (x <= _pts[i + 1].$1) {
        final a0 = _pts[i], b = _pts[i + 1], f = sp(x, a0.$1, b.$1);
        return lerp(a0.$2, b.$2, i.isOdd ? io(f) : f);
      }
    }
    return _pts.last.$2;
  }

  static const _star = 'M0 -5L1.4 -1.4 5 0 1.4 1.4 0 5-1.4 1.4-5 0-1.4-1.4Z';

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state, e = f.err;
    final moving = t > 0;
    final V = hx(vividHex(C));
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final erring = stop && e < 1;
    final done = stop ? 0.0 : sp(q, .93, 1);
    final k =
        .82 * sp(q, .05, .86) + .04 * sp(q, .86, .92) + .14 * sp(done, 0, .5);
    final x = lerp(40, 258, k);
    final wob = stop
        ? 10 * math.sin(x * .3)
        : moving
        ? 1.2 * math.sin(t * 9)
        : 0.0;
    final y = _yAt(x) + (stop ? -14 : 0) + wob;

    if (off) canvas.saveLayer(null, cssFilter(grayscale: 1, opacity: .7));
    canvas.save();
    // the whole drawing shakes on an error (the svg itself is animated)
    if (erring) {
      final p = run(e, errorMs, 380);
      if (p != null) {
        canvas.translate(
          keys(p, const [0, .25, .55, 1], const [0, -5, 4, 0]),
          0,
        );
      }
    }

    final sh = ell(150, 208, 120, 8);
    blurred(
      canvas,
      sh,
      5,
      (m) => canvas.drawOval(sh, fill(a(kBlack, .3))..maskFilter = m),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.6,
    );
    canvas.drawRRect(rr(24, 24, 252, 134, 18), fill(hx('#2a2733')));
    const scr = Rect.fromLTWH(30, 30, 240, 122);
    canvas.drawRRect(
      rr(30, 30, 240, 122, 14),
      shade(
        lin(
          scr,
          0,
          0,
          0,
          1,
          [hx('#16102e'), cmix(V, .18, hx('#0c0a1c'))],
          const [0, 1],
        ),
      ),
    );
    canvas.save();
    canvas.clipRRect(rr(30, 30, 240, 122, 14));
    final grid = stroke(a(kWhite, .06), 1);
    for (var r = 0; r < 5; r++) {
      canvas.drawLine(Offset(30, _ry(r)), Offset(270, _ry(r)), grid);
    }
    for (final (bx, bw, r) in _bars) {
      canvas.drawRRect(rr(bx, _ry(r) - 6, bw, 12, 6), fill(a(kWhite, .14)));
      final last = stop && x >= bx && x <= bx + bw + 30;
      final hw = last ? 0.0 : math.max(0.0, math.min(bw, x - bx));
      if (hw > 0) {
        final hr = Rect.fromLTWH(bx, _ry(r) - 6, hw, 12);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            hr,
            Radius.elliptical(math.min(6.0, hw / 2), 6),
          ),
          shade(
            lin(hr, 0, 0, 1, 0, [hx('#ffd76a'), hx('#ffb23d')], const [0, 1]),
          ),
        );
      }
    }
    // the trail
    final trail = Path();
    var n = 0;
    for (var xx = math.max(40.0, x - 60); xx <= x; xx += 4) {
      final yy = _yAt(xx) + (stop ? -14 * sp(xx, x - 40, x) : 0);
      if (n++ == 0) {
        trail.moveTo(xx, yy);
      } else {
        trail.lineTo(xx, yy);
      }
    }
    if (n > 1) {
      final tb = trail.getBounds();
      final tp = stroke(C.error, 3, cap: StrokeCap.round);
      // url(#Tr) in objectBoundingBox units: a flat trail has no box, so SVG skips it
      if (!stop) {
        tp.shader = tb.width > 0 && tb.height > 0
            ? lin(tb, 1, 0, 0, 0, [a(V, .9), a(V, 0)], const [0, 1])
            : null;
      }
      if (stop || tp.shader != null) canvas.drawPath(trail, tp);
    }
    // the comet
    canvas.save();
    canvas.translate(x, y);
    final cm = ell(0, 0, 13, 13);
    canvas.drawOval(
      cm,
      stop
          ? fill(C.error)
          : shade(
              svgRadial(
                cm,
                const Offset(.5, .5),
                .5,
                [kWhite, cmix(V, .6, kWhite), a(V, 0)],
                const [0, .35, 1],
              ),
            ),
    );
    canvas.drawCircle(Offset.zero, 3.4, fill(kWhite));
    canvas.restore();
    // the stars
    final bk = sp(done, .5, 1);
    if (bk > 0) {
      for (var i = 0; i < 10; i++) {
        final an = (i / 10) * math.pi * 2, r = 6 + 40 * outC(bk);
        canvas.save();
        canvas.translate(
          234 + math.cos(an) * r,
          _ry(0) + math.sin(an) * r * .8,
        );
        canvas.scale(.8 + .7 * math.sin(math.pi * bk));
        canvas.drawPath(svgPath(_star), fill(i.isOdd ? hx('#ffd76a') : kWhite));
        canvas.restore();
      }
    }
    canvas.restore(); // clip
    // the score
    canvas.drawRRect(rr(40, 140, 150, 6, 3), fill(a(kWhite, .1)));
    final sw = 150 * math.min<double>(1, k * (stop ? .6 : 1));
    if (sw > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(40, 140, sw, 6),
          Radius.elliptical(math.min(3.0, sw / 2), 3),
        ),
        fill(V),
      );
    }
    // the mic
    canvas.save();
    canvas.translate(238, 150);
    canvas.rotate(18 * math.pi / 180);
    const mb = Rect.fromLTWH(-8, 10, 16, 64);
    canvas.drawRRect(
      rr(-8, 10, 16, 64, 7),
      shade(
        lin(
          mb,
          0,
          0,
          1,
          0,
          [cmix(V, .6, kBlack), cmix(V, .85, kWhite), cmix(V, .55, kBlack)],
          const [0, .45, 1],
        ),
      ),
    );
    canvas.drawRRect(rr(-5, 14, 3, 54, 1.5), fill(a(kWhite, .35)));
    canvas.drawRRect(rr(-10, 4, 20, 10, 3), fill(hx('#3a3c44')));
    final head = ell(0, -10, 17, 17);
    canvas.drawOval(
      head,
      shade(
        lin(
          head,
          0,
          0,
          1,
          1,
          [hx('#d9dbe2'), hx('#8d919c'), hx('#4a4d56')],
          const [0, .5, 1],
        ),
      ),
    );
    canvas.save();
    canvas.clipPath(Path()..addOval(head));
    dots(canvas, head, 3.4, .9, fill(a(hx('#2a2c33'), .6)));
    canvas.restore();
    canvas.drawPath(
      svgPath('M-12 -16a14 14 0 0 1 10-9'),
      stroke(a(kWhite, .7), 2.4, cap: StrokeCap.round),
    );
    canvas.drawCircle(
      const Offset(0, 22),
      2.4,
      fill(
        stop
            ? C.error
            : q > .02
            ? hx('#4cd964')
            : hx('#666666'),
      ),
    );
    canvas.restore();

    tagOk(canvas, C, 'Perfect', 150, 12, sp(done, .5, 1));
    tagErr(canvas, C, bad, 150, 12, e, errorMs);
    canvas.restore();
    if (off) canvas.restore();
  }
}
