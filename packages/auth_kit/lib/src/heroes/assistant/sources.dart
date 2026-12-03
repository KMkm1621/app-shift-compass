import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/assistant.js `assistant-sources`: an answer engine. Four sources float round an
/// empty answer card; each one is cited in turn as the form fills (it lights, a thread draws to the
/// card, a line of the answer writes itself with its number). While it sends the card thinks
/// (three dots); when you are in it lifts, rimmed in the brand colour, with an "Answered" pill.
/// An error snaps the threads into dashes and shakes the card.
class AssistantSourcesHero extends AuVectorHero {
  const AssistantSourcesHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  // x, y, r, at, end
  static const _src = [
    (30.0, 40.0, -9.0, .3, Offset(196, 129)),
    (222.0, 30.0, 8.0, .45, Offset(196, 143)),
    (18.0, 142.0, 6.0, .6, Offset(196, 157)),
    (232.0, 146.0, -7.0, .75, Offset(176, 171)),
  ];
  static const _lines = [
    (104.0, 126.0, 80.0),
    (104.0, 140.0, 84.0),
    (104.0, 154.0, 70.0),
    (104.0, 168.0, 60.0),
  ];

  static Path _thread(int i) {
    final (x, y, _, _, end) = _src[i];
    final sx = x + 26 + (x < 150 ? 24 : -24), sy = y + 22;
    final ex = end.dx, ey = end.dy, m = (sx + ex) / 2;
    return svgPath(
      'M$sx ${sy}C$m $sy ${x < 150 ? m - 10 : m + 10} $ey $ex $ey',
    );
  }

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final ink = paperInk(C).c, P = paperBrand(C).c;
    const white = Color(0xFFFFFFFF), onP = white, card = white;
    final paper = mixc(P, 5, white);
    final muted = C.muted;
    final favs = [
      P,
      mixc(P, 55, const Color(0xFFF2B134)),
      mixc(P, 45, const Color(0xFF2F9E6E)),
      mixc(P, 50, const Color(0xFFE5577A)),
    ];
    final off = bad == 'offline';
    if (off) filterLayer(cv, grayscaleM(1), .65);

    final done = sp(q, .94, 1), err = bad != null && !off;
    var last = -1;
    final ks = <double>[];
    for (final (i, s) in _src.indexed) {
      final k = sp(q, s.$4 - .07, s.$4);
      ks.add(k);
      if (k > .5) last = i;
    }

    // the glow and the shadow under the card
    if (done > 0) {
      final g = ell(150, 146, 120, 80);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(P, .35), a(P, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, .5 * done),
      );
    }
    cv.drawOval(
      ell(150, 212, 70, 7),
      fillP(a(const Color(0xFF000000), .12))..maskFilter = blur(3),
    );

    // the threads
    for (final (i, s) in _src.indexed) {
      final k = ks[i];
      final o = err ? .5 * k : .75 * k;
      if (o <= 0) continue;
      final p = _thread(i);
      final path = err
          ? dashPath(p, const [.03, .03], 0)
          : svgTrim(p, eo(sp(q, s.$4 - .06, s.$4 + .02)));
      cv.drawPath(
        path,
        strokeP(a(err || off ? muted : P, o), 1.8, cap: StrokeCap.round),
      );
    }
    // a spark runs along the newest thread (idle life only)
    if (last >= 0 && bad == null && done == 0 && t > 0) {
      final fr = (t * .7) % 1;
      final pt = pointAt(_thread(last), fr);
      cv.drawCircle(pt, 3, fillP(a(P, math.sin(math.pi * fr) * .9)));
    }

    // the sources
    for (final (i, s) in _src.indexed) {
      final (x, y, r, _, _) = s;
      final k = ks[i], kb = back(k);
      cv.save();
      cv.translate(x + 26 + (150 - x - 26) * .08 * done, y + 20 + 6 * done);
      cv.rotate(rad(r * (1 - .5 * done)));
      final bob = math.sin(t * 1.1 + i * 1.7) * 2.2 * (1 - done);
      cv.translate(0, bob);
      cv.scale(.92 + .08 * kb);
      groupAlpha(cv, .58 + .42 * k);
      cv.drawRRect(
        rr(-27 + 1, -17 + 4, 54, 38, 8),
        fillP(a(const Color(0xFF000000), .12))..maskFilter = blur(3),
      );
      cv.drawRRect(rr(-27, -20, 54, 40, 8), fillP(card));
      cv.drawRRect(rr(-27, -20, 54, 40, 8), strokeP(a(ink, .08), 1));
      cv.drawCircle(const Offset(-16, -8), 5.5, fillP(favs[i]));
      cv.drawCircle(const Offset(-17.5, -9.5), 1.8, fillP(a(white, .55)));
      rect(cv, -7, -10, 26, 4, 2, fillP(a(ink, .55)));
      rect(cv, -19, 2, 38, 3.4, 1.7, fillP(a(ink, .16)));
      rect(cv, -19, 9, 28, 3.4, 1.7, fillP(a(ink, .16)));
      if (k > 0) {
        groupAlpha(cv, k);
        cv.drawCircle(const Offset(24, -18), 7.5, fillP(P));
        cv.drawCircle(const Offset(24, -18), 7.5, strokeP(white, 2));
        text(cv, '${i + 1}', 24, -14.6, 9, 800, onP, anchor: 'middle');
        cv.restore();
      }
      cv.restore();
      cv.restore();
    }

    // the answer card
    final dk = back(done);
    cv.save();
    var jx = 0.0;
    if (jolting(f)) jx = kf(const [0, -7, 6, -3, 1, 0], f.err);
    cv.translate(jx, -6 * dk);
    final body = rectPath(90, 92, 120, 110, 16);
    dropShadow(cv, body, 0, 2, 1.5, const Color(0xFF000000), .10);
    dropShadow(cv, body, 0, 14, 12, const Color(0xFF000000), .16);
    cv.drawPath(body, fillP(paper));
    const head = Rect.fromLTWH(90, 92, 120, 40);
    cv.drawRRect(
      rr(90, 92, 120, 40, 16),
      Paint()
        ..shader = svgLinear(
          head,
          Offset.zero,
          const Offset(0, 1),
          [a(P, .16), a(P, 0)],
          const [0, 1],
        ),
    );
    if (done > 0) cv.drawPath(body, strokeP(a(P, done), 2.4));
    cv.drawPath(body, strokeP(a(ink, .08), 1));
    cv.save();
    cv.translate(108, 108);
    cv.rotate(rad(90 * eo(done)));
    final ss = 1 + .25 * math.sin(math.pi * done);
    cv.scale(ss);
    cv.drawPath(
      svgPath('M0-7C1 -2 2 -1 7 0 2 1 1 2 0 7-1 2-2 1-7 0-2-1-1-2 0-7z'),
      fillP(P),
    );
    cv.drawCircle(const Offset(8, -6), 1.6, fillP(a(P, .6)));
    cv.restore();
    rect(cv, 122, 104.5, 46, 7, 3.5, fillP(a(ink, .7)));
    for (final (i, (x, y, w)) in _lines.indexed) {
      final at = _src[i].$4;
      final lk = eo(sp(q, at - .03, at + .05));
      final lo = math.min(1.0, lk * 2);
      if (lo <= 0 || lk <= 0) continue;
      cv.save();
      cv.translate(x, y);
      cv.scale(lk, 1);
      cv.translate(-x, -y);
      groupAlpha(cv, lo);
      rect(cv, x, y - 3, w, 6, 3, fillP(a(ink, .2)));
      final co = sp(q, at + .02, at + .06);
      if (co > 0) {
        groupAlpha(cv, co);
        rect(cv, x + w + 4, y - 5.5, 13, 11, 4, fillP(err || off ? muted : P));
        text(
          cv,
          '${i + 1}',
          x + w + 10.5,
          y + 3,
          8,
          800,
          onP,
          anchor: 'middle',
        );
        cv.restore();
      }
      cv.restore();
      cv.restore();
    }
    // the caret writes at the end of the latest line
    final li = math.max(0, last + (last < 3 ? 1 : 0));
    final (lx, ly, lw) = _lines[math.min(3, li)];
    final atEnd = last >= 0 && li == last;
    final blink = math.sin(t * 6.5) > -.2 ? 1.0 : 0.0;
    final co = bad != null ? 0.0 : (1 - sp(q, .86, .9)) * blink;
    if (co > 0) {
      rect(
        cv,
        last < 0
            ? lx
            : atEnd
            ? lx + lw + 20
            : lx,
        ly - 6,
        2,
        12,
        1,
        fillP(a(P, co)),
      );
    }
    // thinking while it sends
    final think = sp(q, .86, .9) * (1 - done);
    if (bad == null && think > 0) {
      for (var i = 0; i < 3; i++) {
        final double dy = -3 * math.max(0.0, math.sin(t * 7 - i * .7));
        cv.drawCircle(Offset(138.0 + 12 * i, 186 + dy), 3, fillP(a(P, think)));
      }
    }
    cv.restore();

    okPill(cv, C, 'Answered', 150, 64, done);
    errPill(cv, f, 150, 64, errorMs);
    if (off) cv.restore();
  }
}
