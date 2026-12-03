import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/music-2.js `music-decks`: a two-deck controller from above. The crossfader
/// slides from the left deck to the right as the form fills, the left ring dims as the right one
/// lights and the meters climb; both SYNC buttons blink while it sends; when you are in the two
/// waveforms lock together and both rings light ("In sync"). An error kicks the fader back to
/// the left in red; offline, grey.
class MusicDecksHero extends AuVectorHero {
  const MusicDecksHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 360;

  static double _f1(double x) => (x * 10).roundToDouble() / 10;

  static Path _wave(double amp, double ph) {
    final p = Path();
    for (var x = 0; x <= 72; x += 2) {
      final y =
          57 + amp * math.sin((x + ph) * .45) * math.sin((x + ph) * .11 + 1);
      if (x == 0) {
        p.moveTo(114.0 + x, _f1(y));
      } else {
        p.lineTo(114.0 + x, _f1(y));
      }
    }
    return p;
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state, e = f.err;
    final moving = t > 0;
    final V = hx(vividHex(C));
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final erring = stop && e < 1;
    final done = stop ? 0.0 : sp(q, .93, 1);
    final x = stop ? 0.0 : io(sp(q, .05, .86));

    if (off) canvas.saveLayer(null, cssFilter(grayscale: 1, opacity: .7));

    final sh = ell(150, 206, 132, 9);
    blurred(
      canvas,
      sh,
      5,
      (m) => canvas.drawOval(sh, fill(a(kBlack, .35))..maskFilter = m),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.6,
    );
    canvas.drawRRect(rr(14, 40, 272, 160, 18), fill(hx('#101116')));
    canvas.drawRRect(
      rr(14, 34, 272, 160, 18),
      shade(
        lin(
          const Rect.fromLTWH(14, 34, 272, 160),
          0,
          0,
          0,
          1,
          [hx('#3a3c45'), hx('#1d1e24')],
          const [0, 1],
        ),
      ),
    );
    canvas.drawLine(
      const Offset(30, 36),
      const Offset(270, 36),
      stroke(a(kWhite, .2), 2, cap: StrokeCap.round),
    );
    canvas.drawRRect(rr(112, 42, 76, 30, 5), fill(hx('#07080b')));

    // the waveforms: out of phase until you're in, then locked together
    final ph = 18 * (1 - io(sp(done, 0, .6))) + (stop ? 9 : 0);
    final base = moving ? t * 20 : 0.0;
    canvas.drawPath(
      _wave(9, base),
      stroke(a(hx('#ff9f43'), .4 + .6 * (1 - x) + done), 1.6),
    );
    canvas.drawPath(_wave(9, base + ph), stroke(a(V, .4 + .6 * x), 1.6));

    // the decks
    final spin = (moving ? t * 120 : 0) + q * 540;
    final blink = !stop && q > .86 && done < .4
        ? (moving ? (math.sin(t * 10) > 0 ? 1 : 0) : 1)
        : done > .4
        ? 1
        : 0;
    _deck(
      canvas,
      66,
      -1,
      V,
      off ? .1 : .25 + .75 * (1 - x) * (1 - done) + done,
      off ? 0 : spin,
      blink == 1,
    );
    _deck(
      canvas,
      234,
      1,
      V,
      off ? .1 : .25 + .75 * x,
      off ? 0 : spin * (done > .5 ? 1 : 1.04),
      blink == 1,
    );

    // the mixer
    canvas.save();
    canvas.translate(150, 0);
    for (final (i, cx) in const [-14.0, 14.0].indexed) {
      canvas.drawRRect(rr(cx - 2, 84, 4, 62, 2), fill(hx('#0b0c10')));
      final lv =
          (i == 1 ? sp(q, .4, .86) : sp(q, .05, .45)) *
          8 *
          (moving ? .8 + .2 * math.sin(t * 11 + i) : 1);
      for (var k = 0; k < 8; k++) {
        final c = k > 5
            ? hx('#ff6b5e')
            : k > 3
            ? hx('#ffd166')
            : V;
        canvas.drawRRect(
          rr(cx + (i == 1 ? 6 : -10), 140 - k * 7.4, 4, 5, 1),
          fill(
            a(
              c,
              off
                  ? .1
                  : k < lv
                  ? 1
                  : .15,
            ),
          ),
        );
      }
      final cy = 140 - 46 * (i == 1 ? sp(q, .4, .86) : sp(q, .05, .45));
      canvas.drawRRect(rr(cx - 7, cy - 6, 14, 12, 2.5), fill(hx('#d9dbe2')));
      canvas.drawRect(
        Rect.fromLTWH(cx - 7, cy - 1, 14, 2),
        fill(hx('#555555')),
      );
    }
    canvas.drawRRect(rr(-34, 170, 68, 4, 2), fill(hx('#0b0c10')));
    var xf = -26 + 52 * x;
    if (erring) {
      final p = run(e, errorMs, 360);
      if (p != null) {
        xf = keys(p, const [0, .4, .7, 1], const [10, -30, -24, -26]);
      }
    }
    canvas.drawRRect(rr(xf - 8, 163, 16, 18, 3), fill(hx('#e9eaee')));
    canvas.drawRRect(rr(xf - 1.4, 164, 2.8, 16, 1.4), fill(stop ? C.error : V));
    canvas.restore();

    tagOk(canvas, C, 'In sync', 150, 16, sp(done, .5, 1));
    tagErr(canvas, C, bad, 150, 16, e, errorMs);
    if (off) canvas.restore();
  }

  void _deck(
    Canvas canvas,
    double x,
    double side,
    Color V,
    double ring,
    double spin,
    bool sync,
  ) {
    canvas.save();
    canvas.translate(x, 122);
    canvas.drawCircle(Offset.zero, 47, fill(hx('#121318')));
    canvas.drawCircle(Offset.zero, 46, stroke(hx('#2a2c34'), 2));
    canvas.drawCircle(Offset.zero, 43, stroke(a(V, ring), 3));
    canvas.save();
    canvas.rotate(spin * math.pi / 180);
    final vy = ell(0, 0, 39, 39);
    canvas.drawOval(
      vy,
      shade(
        svgRadial(
          vy,
          const Offset(.4, .35),
          .7,
          [hx('#2c2e36'), hx('#0d0e12')],
          const [0, 1],
        ),
      ),
    );
    for (final r in const [34.0, 29.0, 24.0, 19.0]) {
      canvas.drawCircle(Offset.zero, r, stroke(a(kWhite, .06), 1));
    }
    canvas.drawPath(
      svgPath('M-30 -18A35 35 0 0 1 -6 -34'),
      stroke(a(kWhite, .22), 5, cap: StrokeCap.round),
    );
    canvas.drawCircle(Offset.zero, 12, fill(V));
    final lb = ell(0, 0, 12, 12);
    canvas.drawOval(
      lb,
      shade(
        svgRadial(
          lb,
          const Offset(.35, .3),
          .8,
          [a(kWhite, .45), a(kBlack, .25)],
          const [0, 1],
        ),
      ),
    );
    canvas.drawRRect(rr(-1.5, -11, 3, 8, 1.5), fill(a(kWhite, .85)));
    canvas.drawCircle(Offset.zero, 2.4, fill(hx('#121318')));
    canvas.restore();
    canvas.drawRRect(
      rr(side < 0 ? -44 : 26, 54, 18, 10, 3),
      fill(sync ? V : hx('#2a2c34')),
    );
    canvas.drawRRect(
      rr(side < 0 ? -20 : 2, 54, 18, 10, 3),
      fill(hx('#2a2c34')),
    );
    canvas.restore();
  }
}
