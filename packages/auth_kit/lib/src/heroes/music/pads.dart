import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import 'common.dart';

/// heroes/motifs/music.js `music-pads`: a graphite beat box with a 4 × 4 grid of pads. Each field
/// lays down one part of the beat (kick, snare, hats, percussion); while it sends the playhead
/// runs across the columns; when you are in the pattern flashes, the screen draws the loop and
/// the lamp turns green ("Loop saved"). An error flashes the pads red and flatlines the screen;
/// offline, all dark.
class MusicPadsHero extends AuVectorHero {
  const MusicPadsHero();

  @override
  Size get viewBox => const Size(300, 230);

  // the pads' red flash: 420 ms after up to 60 ms of delay
  @override
  int get errorMs => 480;

  static const _pat = [
    [1, 0, 1, 0],
    [0, 1, 0, 1],
    [1, 1, 1, 1],
    [0, 0, 1, 1],
  ]; // kick, snare, hats, perc
  static const _at = [.26, .44, .6, .76];
  static const px = 48.0, py = 54.0, ps = 30.0, pg = 6.0;
  static const _loop = [
    .5,
    .9,
    .35,
    .7,
    .95,
    .45,
    .8,
    .3,
    .6,
    1.0,
    .4,
    .75,
    .55,
    .85,
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state, e = f.err;
    final still = t <= 0;
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final erring = stop && e < 1;
    final done = sp(q, .94, 1);
    final run0 = sp(q, .86, .94);
    final running = run0 > 0 && run0 < 1;
    var colk = -1;
    if (running) {
      colk = (run0 * 8).floor() % 4;
    } else if (!still && !stop && !off) {
      colk = (t * 4).floor() % 4;
    }

    if (off) canvas.saveLayer(null, cssFilter(grayscale: 1, brightness: .8));

    final sh = ell(150, 214, 126, 9);
    blurred(
      canvas,
      sh,
      6,
      (m) => canvas.drawOval(sh, fill(a(kBlack, .28))..maskFilter = m),
      fx: -.2,
      fy: -.3,
      fw: 1.4,
      fh: 1.6,
    );

    canvas.save();
    if (erring) {
      final p = run(e, errorMs, 360);
      if (p != null) {
        canvas.translate(0, keys(p, const [0, .3, .7, 1], const [0, 3, -1, 0]));
      }
    }
    canvas.drawRRect(rr(28, 40, 248, 168, 20), fill(hx('#121316')));
    final bodyR = rr(28, 34, 248, 166, 20);
    canvas.drawRRect(
      bodyR,
      shade(
        lin(
          bodyR.outerRect,
          0,
          0,
          .3,
          1,
          [hx('#3b3d44'), hx('#2a2b31'), hx('#1c1d21')],
          const [0, .5, 1],
        ),
      ),
    );
    canvas.drawRRect(rr(28.5, 34.5, 247, 165, 19.5), stroke(a(kWhite, .12), 1));
    canvas.drawLine(
      const Offset(48, 36),
      const Offset(256, 36),
      stroke(a(kWhite, .18), 1.4),
    );
    // the playhead's column
    if (colk >= 0) {
      canvas.drawRRect(
        rr(px - 4 + colk * (ps + pg), py - 4, ps + 8, 4 * ps + 3 * pg + 10, 9),
        fill(a(kWhite, running ? .12 : .05)),
      );
    }
    // the pads
    for (var r = 0; r < 4; r++) {
      for (var k = 0; k < 4; k++) {
        final i = r * 4 + k;
        canvas.save();
        canvas.translate(px + k * (ps + pg), py + r * (ps + pg));
        canvas.drawRRect(rr(0, 2.5, ps, ps, 6), fill(hx('#0c0c0e')));
        const pad = Rect.fromLTWH(0, 0, ps, ps);
        canvas.drawRRect(
          rr(0, 0, ps, ps, 6),
          shade(
            lin(pad, 0, 0, 0, 1, [hx('#4a4c54'), hx('#34363c')], const [0, 1]),
          ),
        );
        if (_pat[r][k] == 1) {
          final tone = r == 2 ? C.hl : C.primary;
          final at = _at[r];
          final on = stop || off
              ? 0.0
              : r == 0 && k == 0
              ? 1.0
              : sp(q, at - .08 + k * .015, at - .04 + k * .015);
          final hit = colk == k ? 1.0 : 0.0;
          final go = on * (hit > 0 && !running ? 1 : .92);
          final core =
              on *
              math.max(
                hit * (running ? .5 : .18),
                done * (1 - sp(q, .985, 1)) * .8,
              );
          group(canvas, go, () {
            const gl = Rect.fromLTWH(-5, -5, ps + 10, ps + 10);
            blurred(
              canvas,
              gl,
              4,
              (m) => canvas.drawRRect(
                rr(-5, -5, ps + 10, ps + 10, 10),
                fill(a(tone, .35))..maskFilter = m,
              ),
              fx: -.5,
              fy: -.5,
              fw: 2,
              fh: 2,
            );
            canvas.drawRRect(rr(0, 0, ps, ps, 6), fill(tone));
            canvas.drawRRect(
              rr(0, 0, ps, ps, 6),
              shade(
                lin(
                  pad,
                  0,
                  0,
                  0,
                  1,
                  [a(kWhite, .35), a(kWhite, 0), a(kBlack, .15)],
                  const [0, .5, 1],
                ),
              ),
            );
            if (core > 0) {
              canvas.drawRRect(
                rr(6, 6, ps - 12, ps - 12, 4),
                fill(a(kWhite, core)),
              );
            }
          });
        }
        if (erring) {
          final p = run(e, errorMs, 420, delay: (i % 4) * 20);
          if (p != null) {
            final o = keys(p, const [0, .25, 1], const [0, .9, 0]);
            canvas.drawRRect(rr(0, 0, ps, ps, 6), fill(a(C.error, o)));
          }
        }
        canvas.drawRRect(rr(1, 1, ps - 2, ps / 2, 5), fill(a(kWhite, .07)));
        canvas.restore();
      }
    }
    // the screen
    canvas.drawRRect(rr(196, 52, 70, 52, 9), fill(hx('#0a0b0d')));
    canvas.save();
    canvas.clipRRect(rr(200, 56, 62, 44, 6));
    canvas.drawRect(
      const Rect.fromLTWH(200, 56, 62, 44),
      fill(cmix(C.primary, .14, hx('#101216'))),
    );
    canvas.drawLine(
      const Offset(200, 78),
      const Offset(262, 78),
      stroke(a(kWhite, .08), 1),
    );
    for (var i = 0; i < 14; i++) {
      final h = stop || off
          ? 0.0
          : 3 + 16 * _loop[i] * math.max(sp(q, .2, .85) * .5, done);
      if (h > 0) {
        canvas.drawRRect(
          rr(203 + i * 4.2, 78 - h, 2.6, h * 2, 1.3),
          fill(C.primary),
        );
      }
    }
    if (stop) {
      canvas.drawLine(
        const Offset(202, 78),
        const Offset(260, 78),
        stroke(C.error, 2),
      );
    }
    if (running) {
      canvas.drawRect(
        Rect.fromLTWH(200 + 62 * run0, 56, 2, 44),
        fill(a(kWhite, .8)),
      );
    }
    canvas.restore();
    // the knobs
    for (final (i, (x, y)) in const [(214.0, 130.0), (248.0, 130.0)].indexed) {
      canvas.save();
      canvas.translate(x, y);
      canvas.drawCircle(const Offset(1, 3), 14, fill(a(kBlack, .35)));
      final kr = ell(0, 0, 13, 13);
      canvas.drawOval(
        kr,
        shade(
          lin(
            kr,
            0,
            0,
            .6,
            1,
            [hx('#d8dade'), hx('#8e9198'), hx('#55585f')],
            const [0, .5, 1],
          ),
        ),
      );
      canvas.drawCircle(Offset.zero, 9, fill(hx('#2c2e33')));
      canvas.rotate((i == 1 ? 50 : -40) * math.pi / 180);
      canvas.drawLine(
        const Offset(0, -8),
        const Offset(0, -3),
        stroke(kWhite, 2.2, cap: StrokeCap.round),
      );
      canvas.restore();
    }
    // play and the lamp
    canvas.save();
    canvas.translate(202, 166);
    canvas.drawRRect(rr(0, 0, 26, 18, 5), fill(hx('#3a3c43')));
    canvas.drawPath(
      Path()
        ..moveTo(10, 5)
        ..relativeLineTo(8, 4)
        ..relativeLineTo(-8, 4)
        ..close(),
      fill(hx('#d7d9de')),
    );
    canvas.drawRRect(rr(34, 0, 26, 18, 5), fill(hx('#3a3c43')));
    final led = stop
        ? C.error
        : done > 0
        ? C.ok
        : run0 > 0
        ? hx('#ff5a4a')
        : hx('#5a2a2a');
    canvas.drawCircle(const Offset(47, 9), 4, fill(led));
    canvas.restore();
    for (var k = 0; k < 4; k++) {
      canvas.drawCircle(
        Offset(px + k * (ps + pg) + ps / 2, py + 4 * (ps + pg) + 2),
        1.6,
        fill(hx('#5b5e66')),
      );
    }
    canvas.restore(); // dev

    // Loop saved
    final okO = bad != null ? 0.0 : done;
    if (okO > 0) {
      canvas.save();
      canvas.translate(150, 16);
      canvas.translate(0, 8 - 8 * back(done));
      canvas.scale(.8 + .2 * back(done));
      group(canvas, okO, () {
        pill(canvas, 132, C.ok);
        tick(canvas, -50, kWhite);
        svgText(canvas, 'Loop saved', 12, 5.5, 14, kWhite);
      });
      canvas.restore();
    }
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
}
