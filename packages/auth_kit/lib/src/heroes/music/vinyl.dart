import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/music-2.js `music-vinyl`: a walnut turntable from above, a record in its sleeve
/// beside it. The record slides out onto the platter, the platter spins up and the tonearm
/// swings across as the form fills; the needle hovers over the groove while it sends; when you
/// are in it drops, the label glows in the brand colour and notes rise ("Now playing"). An
/// error lifts the arm back to its rest; offline, grey.
class MusicVinylHero extends AuVectorHero {
  const MusicVinylHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const px = 136.0, py = 118.0; // the platter's centre

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state, e = f.err;
    final moving = t > 0;
    final V = hx(vividHex(C));
    final sh = shadeOf(V);
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final erring = stop && e < 1;
    final done = stop ? 0.0 : sp(q, .93, 1);
    final out1 = io(sp(q, .05, .4));
    final rx = lerp(282, px, out1),
        ry = lerp(118, py, out1),
        lift = 10 * math.sin(math.pi * out1);
    final spinUp = sp(q, .4, .7);
    final sp1 = off
        ? 0.0
        : q * 900 * spinUp + (moving && spinUp > .5 && !stop ? t * 200 : 0);
    final swing = stop ? 0.0 : io(sp(q, .55, .86));
    final drop = sp(done, 0, .35);
    final glow = sp(done, .3, .7) * (moving ? .8 + .2 * math.sin(t * 2.4) : 1);

    if (off) canvas.saveLayer(null, cssFilter(grayscale: 1, opacity: .7));

    final shd = ell(150, 210, 128, 9);
    blurred(
      canvas,
      shd,
      5,
      (m) => canvas.drawOval(shd, fill(a(kBlack, .22))..maskFilter = m),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.6,
    );

    // the turntable
    canvas.save();
    canvas.translate(-20, 0);
    canvas.drawRRect(rr(40, 38, 220, 168, 14), fill(hx('#4a2e18')));
    canvas.drawRRect(
      rr(40, 32, 220, 168, 14),
      shade(
        lin(
          const Rect.fromLTWH(40, 32, 220, 168),
          0,
          0,
          1,
          1,
          [hx('#b07c4c'), hx('#8a5a32'), hx('#6a4224')],
          const [0, .5, 1],
        ),
      ),
    );
    canvas.drawLine(
      const Offset(52, 34),
      const Offset(248, 34),
      stroke(a(kWhite, .25), 2, cap: StrokeCap.round),
    );
    canvas.drawPath(
      svgPath('M44 70q100-8 212 4M44 150q110 10 212-2M44 186q90-6 212 2'),
      stroke(a(hx('#5a381c'), .25), 1.2),
    );
    canvas.drawCircle(const Offset(px, py), 70, fill(hx('#1b1c21')));
    canvas.drawCircle(const Offset(px, py), 70, stroke(hx('#c9ccd3'), 2.4));
    for (var i = 0; i < 36; i++) {
      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(i * 10 * math.pi / 180);
      canvas.translate(-px, -py);
      canvas.drawRect(
        const Rect.fromLTWH(px - .8, py - 69, 1.6, 3),
        fill(hx('#c9ccd3')),
      );
      canvas.restore();
    }
    if (glow > 0) {
      final g = ell(px, py, 64, 64);
      canvas.drawOval(
        g,
        shade(
          svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(V, .7 * glow), a(V, 0)],
            const [0, 1],
          ),
        ),
      );
    }
    // the record
    final ro = math.min(1.0, out1 * 6);
    if (ro > 0) {
      canvas.save();
      canvas.translate(rx, ry - lift);
      canvas.scale(1 + .04 * math.sin(math.pi * out1));
      group(canvas, ro, () {
        canvas.save();
        canvas.translate(2, 4);
        final s = ell(0, 0, 64, 64);
        blurred(
          canvas,
          s,
          2.6,
          (m) => canvas.drawOval(s, fill(a(kBlack, .35))..maskFilter = m),
          fx: -.3,
          fy: -.3,
          fw: 1.6,
          fh: 1.6,
        );
        canvas.restore();
        canvas.save();
        canvas.rotate(sp1 * math.pi / 180);
        final vy = ell(0, 0, 64, 64);
        canvas.drawOval(
          vy,
          shade(
            svgRadial(
              vy,
              const Offset(.4, .35),
              .7,
              [hx('#2e3038'), hx('#0b0c10')],
              const [0, 1],
            ),
          ),
        );
        for (final r in const [58.0, 52.0, 46.0, 40.0, 34.0]) {
          canvas.drawCircle(Offset.zero, r, stroke(a(kWhite, .06), 1));
        }
        canvas.drawPath(
          svgPath('M-50 -30A58 58 0 0 1 -18 -56'),
          stroke(a(kWhite, .2), 7, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M50 30A58 58 0 0 1 18 56'),
          stroke(a(kWhite, .1), 7, cap: StrokeCap.round),
        );
        canvas.drawCircle(Offset.zero, 21, fill(V));
        final lb = ell(0, 0, 21, 21);
        canvas.drawOval(
          lb,
          shade(
            lin(lb, 0, 0, 1, 1, [a(sh.$1, .5), a(sh.$2, .5)], const [0, 1]),
          ),
        );
        canvas.drawRRect(rr(-10, -12, 20, 3.4, 1.7), fill(a(kWhite, .8)));
        canvas.drawRRect(rr(-7, 8, 14, 2.6, 1.3), fill(a(kWhite, .55)));
        canvas.restore();
        canvas.drawCircle(Offset.zero, 2.8, fill(hx('#d9dbe2')));
      });
      canvas.restore();
    }
    canvas.restore();

    // the sleeve
    canvas.save();
    canvas.translate(18 * out1, 0);
    canvas.translate(262, 118);
    canvas.rotate(10 * math.pi / 180);
    canvas.save();
    canvas.translate(3, 4);
    const sr = Rect.fromLTWH(-36, -66, 72, 132);
    blurred(
      canvas,
      sr,
      2.6,
      (m) => canvas.drawRRect(
        rr(-36, -66, 72, 132, 4),
        fill(a(kBlack, .3))..maskFilter = m,
      ),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.6,
    );
    canvas.restore();
    canvas.drawRRect(
      rr(-36, -66, 72, 132, 4),
      shade(lin(sr, 0, 0, 1, 1, [sh.$1, sh.$2], const [0, 1])),
    );
    canvas.drawCircle(const Offset(0, -14), 20, stroke(a(kWhite, .5), 2));
    canvas.drawCircle(const Offset(0, -14), 6, fill(a(kWhite, .7)));
    canvas.drawRRect(rr(-24, 30, 34, 5, 2.5), fill(a(kWhite, .8)));
    canvas.drawRRect(rr(-24, 40, 22, 4, 2), fill(a(kWhite, .5)));
    canvas.restore();

    // the tonearm
    Paint armP(Rect r) => shade(
      lin(
        r,
        0,
        0,
        1,
        0,
        [hx('#9aa0aa'), hx('#f1f2f5'), hx('#7d838e')],
        const [0, .5, 1],
      ),
    );
    canvas.save();
    canvas.translate(-20 + 226, 58);
    canvas.drawCircle(Offset.zero, 13, fill(hx('#2a2c33')));
    canvas.drawOval(ell(0, 0, 9, 9), armP(ell(0, 0, 9, 9)));
    canvas.drawRRect(rr(-4, 24, 8, 10, 2), fill(hx('#2a2c33')));
    var rot = 28 * swing + 4 * done;
    if (erring) {
      final p = run(e, errorMs, 380);
      if (p != null) rot = keys(p, const [0, .5, .75, 1], const [22, -6, 2, 0]);
    }
    canvas.rotate(rot * math.pi / 180);
    canvas.drawRRect(rr(-5, -20, 10, 14, 3), fill(hx('#2a2c33')));
    final tube = svgPath('M0 0L-4 96');
    canvas.drawPath(
      tube,
      stroke(kWhite, 4.6, cap: StrokeCap.round)
        ..shader = armP(tube.getBounds()).shader,
    );
    canvas.translate(-4, 96);
    canvas.rotate(24 * math.pi / 180);
    canvas.scale(1 + .12 * (1 - drop) * swing);
    canvas.drawRRect(rr(-6, -2, 12, 20, 2.5), fill(hx('#d9dbe2')));
    canvas.drawRRect(rr(-6, -2, 12, 5, 2), fill(V));
    canvas.restore();

    // the notes
    final on = sp(done, .4, .8);
    if (on > 0) {
      canvas.save();
      canvas.translate(-20, 0);
      for (var i = 0; i < 3; i++) {
        final k = ((moving ? t * .35 : 0) + i / 3 + done * .4) % 1;
        final o = on * math.sin(math.pi * k);
        if (o <= 0) continue;
        canvas.save();
        canvas.translate(
          px - 40 + i * 34 + 10 * math.sin(k * 6 + i),
          70 - 50 * k,
        );
        canvas.scale(.8 + .3 * k);
        group(canvas, o, () {
          canvas.drawPath(
            svgPath('M0 0v-16l10-3v14'),
            stroke(V, 2.6, cap: StrokeCap.round, join: StrokeJoin.round),
          );
          canvas.drawOval(ell(-3, 1, 4, 3), fill(V));
          canvas.drawOval(ell(7, -2, 4, 3), fill(V));
        });
        canvas.restore();
      }
      canvas.restore();
    }

    tagOk(canvas, C, 'Now playing', 150, 14, sp(done, .45, 1));
    tagErr(canvas, C, bad, 150, 14, e, errorMs);
    if (off) canvas.restore();
  }

  /// `#Sh`: the sleeve's and the label's sheen (V 80 % with white → V 70 % with black).
  static (Color, Color) shadeOf(Color v) =>
      (cmix(v, .8, kWhite), cmix(v, .7, kBlack));
}
