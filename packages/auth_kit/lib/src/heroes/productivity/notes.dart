import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/productivity-2.js `productivity-notes` (Clear the wall): three sticky notes on a
/// cork board above a wire tray. Each step of the form ticks the next note with a marker in the
/// brand colour and strikes it through. Sending, the marker caps itself; you're in when the notes
/// peel off and flutter into the tray, it bounces, and a check sticker lands ("All done"). An error
/// un-ticks the last note and flags it red.
class ProductivityNotesHero extends AuVectorHero {
  const ProductivityNotesHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  @override
  bool get idle => false;

  static const _at = [.12, .38, .68];
  static const _tray = (236.0, 182.0);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final vh = vividHex(C), V = hexColor(vh), D = deepOf(C);
    final notes = [
      (84.0, 82.0, -5.0, const Color(0xFFFFE27A), const Color(0xFFF2C94C)),
      (
        152.0,
        74.0,
        3.0,
        cmix(V, .26, const Color(0xFFFFF6EA)),
        cmix(V, .40, const Color(0xFFF1E2CF)),
      ),
      (218.0, 86.0, -2.0, const Color(0xFFFFC4CF), const Color(0xFFF4A3B3)),
    ];
    final stop = bad != null && bad != 'offline';
    final done = stop ? 0.0 : sp(q, .93, 1);
    final nFell = [
      for (var i = 0; i < 3; i++)
        if (q >= _at[i] + .05) i,
    ].length;

    if (bad == 'offline') {
      canvas.saveLayer(
        null,
        Paint()..colorFilter = cssFilter(gray: 1, opacity: .7),
      );
    }
    void blurB(Rect bb, double sigma, void Function(Paint Function(Color)) d) =>
        blurred(canvas, bb, sigma, d, fx: -.3, fy: -.3, fw: 1.6, fh: 1.6);

    blurB(
      ell(150, 210, 120, 8),
      5,
      (p) => canvas.drawOval(ell(150, 210, 120, 8), p(al(kBlack, .18))),
    );
    // the frame and the cork
    canvas.save();
    canvas.translate(0, 4);
    blurB(
      const Rect.fromLTWH(26, 20, 248, 152),
      2.4,
      (p) => canvas.drawRRect(rr(26, 20, 248, 152, 12), p(al(kBlack, .18))),
    );
    canvas.restore();
    final fr = rr(26, 16, 248, 152, 12);
    canvas.drawRRect(
      fr,
      Paint()
        ..shader = bbLinear(
          fr.outerRect,
          Offset.zero,
          const Offset(1, 1),
          const [Color(0xFFC58F58), Color(0xFF8A5A32)],
          const [0, 1],
        ),
    );
    final ck = rr(36, 26, 228, 132, 5);
    canvas.drawRRect(
      ck,
      Paint()
        ..shader = svgRadial(
          ck.outerRect,
          const Offset(.4, .3),
          .9,
          const [Color(0xFFD9B07C), Color(0xFFB8875A)],
          const [0, 1],
        ),
    );
    group(canvas, .28, () {
      final dot = fillP(const Color(0xFF7A5530));
      for (var i = 0; i < 90; i++) {
        canvas.drawCircle(
          Offset(40.0 + ((i * 47) % 220), 30.0 + ((i * 29) % 124)),
          .7 + (i % 3) * .45,
          dot,
        );
      }
    });
    canvas.drawRRect(ck, strokeP(al(kBlack, .25), 2));
    canvas.drawPath(
      svgPath('M30 20h240'),
      strokeP(al(kWhite, .35), 2, cap: StrokeCap.round),
    );

    // the sticker on the clear wall
    final s = sp(done, .6, .9);
    if (s > 0) {
      canvas.save();
      canvas.translate(150, 92);
      canvas.scale(1.5 - .5 * back(s));
      canvas.rotate(-14 * (1 - s) * math.pi / 180);
      group(canvas, s, () {
        canvas.save();
        canvas.translate(2, 4);
        blurB(
          ell(0, 0, 30, 30),
          2.4,
          (p) => canvas.drawCircle(Offset.zero, 30, p(al(kBlack, .15))),
        );
        canvas.restore();
        canvas.drawCircle(Offset.zero, 30, fillP(V));
        canvas.drawCircle(Offset.zero, 30, strokeP(al(kWhite, .9), 3));
        canvas.drawPath(
          svgPath('M-13 1l9 9 17-19'),
          strokeP(
            hexColor(onHex(vh)),
            6,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        canvas.drawPath(
          svgPath('M-20 -14a26 26 0 0 1 22-12'),
          strokeP(al(kWhite, .45), 3, cap: StrokeCap.round),
        );
      });
      canvas.restore();
    }

    // the tray (bounces when the notes land)
    final b = math.sin(math.pi * sp(done, .3, .75));
    canvas.save();
    canvas.translate(0, 3 * b);
    final trayD = svgPath('M198 166h76l-7 32h-62z');
    canvas.save();
    canvas.translate(0, 6);
    final trayS = svgPath('M200 168h74l-6 30h-62z');
    blurB(
      trayS.getBounds(),
      2.4,
      (p) => canvas.drawPath(trayS, p(al(kBlack, .12))),
    );
    canvas.restore();
    canvas.drawPath(
      trayD,
      Paint()
        ..shader = svgLinear(
          trayD.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFC7CCD4), Color(0xFF8F96A1)],
          const [0, 1],
        ),
    );
    for (final x in [210, 222, 234, 246, 258]) {
      canvas.drawPath(svgPath('M$x 168l-1 28'), strokeP(al(kWhite, .35), 1.4));
    }
    canvas.drawPath(
      svgPath('M196 166h80'),
      strokeP(const Color(0xFFE4E7EC), 4, cap: StrokeCap.round),
    );
    canvas.restore();

    final falls = [for (var i = 0; i < 3; i++) sp(done, i * .12, i * .12 + .4)];
    // the notes in the tray
    canvas.save();
    canvas.translate(0, -5 * b);
    for (var i = 0; i < 3; i++) {
      if (falls[i] < 1) continue;
      canvas.save();
      canvas.translate(_tray.$1 - 2 + (i - 1) * 9, 172.0 - i * 3);
      canvas.rotate((i - 1) * 9 * math.pi / 180);
      canvas.drawRRect(rr(-16, -5, 32, 10, 2), fillP(notes[i].$4));
      canvas.restore();
    }
    canvas.restore();

    // the notes on the wall
    final errI = math.max(0, nFell - 1);
    for (var i = 0; i < 3; i++) {
      final (nx, ny, nr, fill, dk) = notes[i];
      final fall = falls[i];
      if (fall >= 1) continue;
      final flagged = stop && i == errI;
      final tick = flagged ? 0.0 : sp(q, _at[i], _at[i] + .05);
      final fi = io(fall);
      final x =
          lerp(nx, _tray.$1 + (i - 1) * 6, fi) +
          14 * math.sin(fall * math.pi * 2) * (1 - fi);
      final y = lerp(ny, _tray.$2 - 8, fi);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(
        (nr + 70 * math.sin(fall * math.pi) * (i % 2 == 1 ? -1 : 1) + 80 * fi) *
            math.pi /
            180,
      );
      canvas.scale(1.3 - .85 * fi);
      if (stop && i == errI && f.err < 1) {
        // slapped back on the wall: a quick wobble
        final v = waapi(
          f.err,
          const [0, .3, .65, 1],
          const [
            [0, 1],
            [-7, 1.06],
            [3, 1],
            [0, 1],
          ],
        );
        canvas.rotate(v[0] * math.pi / 180);
        canvas.scale(v[1]);
      }
      canvas.save();
      canvas.translate(2, 4);
      final sh = svgPath('M-28 -26h56v50q0 4-4 4h-48q-4 0-4-4z');
      blurB(
        sh.getBounds(),
        2.4,
        (p) => canvas.drawPath(sh, p(al(kBlack, .14))),
      );
      canvas.restore();
      canvas.drawPath(svgPath('M-28 -26h56v52h-50q-6 0-6-6z'), fillP(fill));
      canvas.drawPath(svgPath('M-28 -26h56v9h-56z'), fillP(al(dk, .6)));
      canvas.drawCircle(const Offset(0, -21), 4.5, fillP(V));
      canvas.drawCircle(const Offset(-1.4, -22.4), 1.5, fillP(al(kWhite, .6)));
      canvas.drawOval(ell(2, -17, 4, 1.6), fillP(al(kBlack, .18)));
      canvas.save();
      final cs = 1 + 1.6 * sp(fall, 0, .3);
      canvas.translate(28, 26);
      canvas.scale(cs);
      canvas.translate(-28, -26);
      canvas.drawPath(svgPath('M28 26h-14q8-2 14-12z'), fillP(dk));
      canvas.restore();
      canvas.drawRRect(rr(-20, -6, 12, 12, 3), strokeP(D, 2));
      if (tick > 0) {
        canvas.drawPath(
          svgTrim(svgPath('M-18 0l3 3.5 6.5-7.5'), tick),
          strokeP(D, 2.8, cap: StrokeCap.round, join: StrokeJoin.round),
        );
      }
      canvas.drawPath(
        svgPath('M-2 -2q8-3 16 0t10 0M-2 10q8-2 14 1'),
        strokeP(al(const Color(0xFF4A4550), .55), 2, cap: StrokeCap.round),
      );
      final st = sp(tick, .4, 1);
      if (st > 0) {
        canvas.drawPath(
          svgTrim(svgPath('M-4 1h30'), st),
          strokeP(D, 2.6, cap: StrokeCap.round),
        );
      }
      if (flagged) canvas.drawCircle(const Offset(22, -20), 4, fillP(C.error));
      canvas.restore();
    }

    // the marker: over the next note while you type, capped and set aside to send
    var idx = -1;
    for (var i = 0; i < 3; i++) {
      if (q < _at[i] + .05) {
        idx = i;
        break;
      }
    }
    final nxt = math.min(2, idx < 0 ? 2 : idx);
    final tgt = notes[nxt], prev = notes[math.max(0, nxt - 1)];
    final k = sp(q, nxt > 0 ? _at[nxt - 1] + .05 : 0, _at[nxt]);
    var mx = lerp(prev.$1 - 14, tgt.$1 - 14, out(k));
    var my = lerp(prev.$2 + 2, tgt.$2 + 2, out(k)) - 12 * math.sin(math.pi * k);
    final away = stop ? 1.0 : sp(q, .78, .9);
    mx = lerp(mx, 72, out(away));
    my = lerp(my, 150, out(away));
    final wig = q >= _at[nxt] && q < _at[nxt] + .05
        ? 2 * math.sin(q * 800)
        : 0.0;
    canvas.save();
    canvas.translate(mx + wig, my);
    canvas.rotate(-50 * away * math.pi / 180);
    canvas.rotate(32 * math.pi / 180);
    final barrel = rr(-6, -70, 12, 54, 4);
    canvas.drawRRect(
      barrel,
      Paint()
        ..shader = svgLinear(
          barrel.outerRect,
          Offset.zero,
          const Offset(1, 0),
          [cmix(V, .75, kBlack), cmix(V, .85, kWhite), cmix(V, .7, kBlack)],
          const [0, .45, 1],
        ),
    );
    canvas.drawPath(
      svgPath('M-5 -16h10l-2 9h-6z'),
      fillP(const Color(0xFFE9E9EC)),
    );
    canvas.drawPath(svgPath('M-3 -7h6l-2 7h-2z'), fillP(D));
    final co = sp(q, .78, .86);
    if (co > 0) {
      canvas.save();
      canvas.translate(0, -44 * (1 - sp(q, .86, .92)));
      group(canvas, co, () {
        canvas.drawRRect(rr(-7, -30, 14, 22, 4), fillP(D));
        canvas.drawRRect(rr(5, -28, 3, 16, 1.5), fillP(D));
      });
      canvas.restore();
    }
    canvas.drawRRect(rr(-3, -66, 2.4, 44, 1.2), fillP(al(kWhite, .35)));
    canvas.restore();

    tagOk(canvas, C, 'All done', 150, 14, sp(done, .65, 1));
    tagErr(canvas, C, bad, 150, 14, f.err, errorMs);
    if (bad == 'offline') canvas.restore();
  }
}
