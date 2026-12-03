import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/assistant.js `assistant-draft`: an AI writing assistant. A page of rough,
/// crossed-out handwriting; as the form fills a highlighter sweeps each line and the scrawl turns
/// into clean set type, one line per step. While it sends the pen's sparkle hovers at the end;
/// when you are in the page straightens, lifts and gets a "Polished" pill. An error underlines a
/// line with a red squiggle, like a spell check, and nudges the page.
class AssistantDraftHero extends AuVectorHero {
  const AssistantDraftHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _ink = Color(0xFF2B2A33), _paper = Color(0xFFFFFDF8);
  static const _rows = [
    (82.0, 150.0, .3),
    (104.0, 168.0, .45),
    (126.0, 138.0, .6),
    (148.0, 112.0, .75),
  ];

  // the scrawls, seeded as the JS seeds them (seed 11, ×16807 mod 2³¹−1), so every still is the same
  static final List<(Path, Path, double, double)> _scrawl = () {
    var seed = 11;
    double r() {
      seed = (seed * 16807) % 2147483647;
      return seed / 2147483647;
    }

    String n(double v) {
      // JS Number → string (shortest round trip; integers without ".0")
      if (v == v.roundToDouble() && v.abs() < 1e15) return v.toInt().toString();
      return v.toString();
    }

    final out = <(Path, Path, double, double)>[];
    for (final (i, (y, w, _)) in _rows.indexed) {
      var d = 'M70 ${n(y)}';
      var x = 70.0;
      while (x < 70 + w) {
        final s = 5 + r() * 6, h = 3 + r() * 4;
        d +=
            ' q${n(s / 2)} ${n(-h)} ${n(s)} 0 q${n(s / 2)} ${n(h * .8)} ${n(s)} 0';
        x += s * 2;
        if (r() > .8) {
          d += ' m${n(4 + r() * 4)} 0';
          x += 6;
        }
      }
      final cx = 70.0 + 30 + i * 22, cw = 26 + r() * 14;
      final cross =
          'M${n(cx)} ${n(y - 1)}l${n(cw)} -2M${n(cx + 2)} ${n(y + 2)}l${n(cw - 2)} -3';
      final p1 = svgPath(d), p2 = svgPath(cross);
      // the group's stroke box (horizontal extent; stroke-width 1.7 with round caps)
      final b = p1.getBounds().expandToInclude(p2.getBounds());
      out.add((p1, p2, b.left - .85, b.right + .85));
    }
    return out;
  }();

  static final List<List<(double, double)>> _clean = [
    for (final (y, w, _) in _rows)
      () {
        const ws = [28.0, 18.0, 36.0, 22.0, 30.0, 16.0, 26.0];
        final o = <(double, double)>[];
        var x = 70.0, k = 0;
        while (x < 70 + w - 10) {
          final ww = math.min(ws[(k + y.toInt()) % ws.length], 70 + w - x);
          o.add((x, ww));
          x += ww + 5;
          k++;
        }
        return o;
      }(),
  ];

  static final String _sq =
      'M70 112${List.filled(14, ' q3 4 6 0 q3 -4 6 0').join()}';

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = paperBrand(C).c, ink = paperInk(C).c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    const onP = white;
    final hl = C.hl;
    final off = bad == 'offline';
    if (off) filterLayer(cv, grayscaleM(1), .65);
    final done = sp(q, .94, 1), err = bad != null && !off;

    // the glow and the shadow
    if (done > 0) {
      final g = ell(150, 120, 150, 100);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(hl, .9), a(hl, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, .7 * done),
      );
    }
    cv.drawOval(
      ell(152, 208, 104 - 8 * done, 10),
      fillP(a(black, .16 - .05 * done))..maskFilter = blur(6),
    );

    // the rows: where the pen rides
    var px = 74.0, py = 74.0, k0 = 0.0;
    final ks = <double>[];
    for (final (y, w, at) in _rows) {
      final k = sp(q, at - .08, at);
      ks.add(k);
      if (k > 0) {
        px = 70 + w * eo(k) + 4;
        py = y - 2;
        k0 = k;
      }
    }

    // the page
    cv.save();
    if (jolting(f)) {
      cv.translate(
        kf(const [0, -6, 5, -2, 0], f.err, offs: const [0, .25, .55, .8, 1]),
        0,
      );
    }
    final dk = back(done);
    cv.translate(150, 122);
    cv.rotate(rad(-3 * (1 - eo(done))));
    cv.translate(0, -6 * dk);
    cv.translate(-150, -122);

    cv.save();
    cv.translate(150, 128);
    cv.rotate(rad(3));
    cv.translate(-150, -128);
    rect(cv, 52, 48, 204, 160, 6, fillP(a(black, .06)));
    cv.restore();
    const pr = Rect.fromLTWH(44, 40, 212, 164);
    cv.drawRRect(
      rr(44, 40, 212, 164, 6),
      Paint()
        ..shader = svgLinear(
          pr,
          Offset.zero,
          const Offset(.3, 1),
          const [white, _paper],
          const [0, 1],
        ),
    );
    cv.drawRRect(rr(44, 40, 212, 164, 6), strokeP(a(black, .08), 1));
    cv.drawLine(
      const Offset(60, 40),
      const Offset(60, 204),
      strokeP(a(P, .28), 1),
    );

    cv.save();
    cv.clipRRect(rr(44, 40, 212, 160, 6));
    for (final y in const [82.0, 104.0, 126.0, 148.0, 170.0, 192.0]) {
      cv.drawLine(Offset(44, y + 8), Offset(256, y + 8), strokeP(a(P, .1), 1));
    }
    // the scrawl gives way from the left
    for (final (i, (p1, p2, l, r)) in _scrawl.indexed) {
      final k = ks[i];
      final cut = l + (r - l) * eo(k);
      if (cut >= r) continue;
      cv.save();
      cv.clipRect(Rect.fromLTRB(cut, 0, 400, 300));
      groupAlpha(cv, 1 - .5 * k);
      cv.drawPath(
        p1,
        strokeP(
          a(_ink, .72),
          1.7,
          cap: StrokeCap.round,
          join: StrokeJoin.round,
        ),
      );
      cv.drawPath(p2, strokeP(a(_ink, .7), 1.6, cap: StrokeCap.round));
      cv.restore();
      cv.restore();
    }
    // the highlighter sweeps left to right; set type remains
    for (final (i, (y, w, _)) in _rows.indexed) {
      final k = ks[i];
      final ek = eo(k);
      if (ek <= 0) continue;
      final h = math.sin(math.pi * math.min(1, k * 1.05));
      final nx = i < _rows.length - 1
          ? sp(q, _rows[i + 1].$3 - .08, _rows[i + 1].$3)
          : sp(q, .86, .94);
      final ho = math.max(.85 * h, .45 * (k >= 1 ? 1 - nx : 0)) * (1 - done);
      cv.save();
      cv.clipRect(Rect.fromLTRB(0, 0, 66 + (w + 8) * ek, 300));
      if (ho > 0) rect(cv, 66, y - 8, w + 8, 16, 4, fillP(a(hl, ho)));
      for (final (x, ww) in _clean[i]) {
        rect(cv, x, y - 3.5, ww, 7, 2, fillP(a(ink, .78)));
      }
      cv.restore();
    }
    if (err) {
      var p = svgPath(_sq);
      if (jolting(f)) {
        p = dashPath(
          p,
          [
            200 * kEase.transform(sub(f.err, 320, errorMs)),
            200 - 200 * kEase.transform(sub(f.err, 320, errorMs)),
          ],
          0,
          unit: null,
        );
      }
      cv.drawPath(p, strokeP(C.error, 1.8, cap: StrokeCap.round));
    }
    cv.drawPath(
      svgPath('M44 40h212v30c-70 10-140 6-212-6z'),
      fillP(a(white, .35)),
    );
    cv.restore();

    // the assistant's chip glows once the draft is clean
    cv.save();
    cv.translate(70, 168);
    groupAlpha(cv, .35 + .65 * sp(q, .75, .85));
    rect(cv, 0, -12, 70, 24, 12, fillP(P));
    cv.drawPath(
      svgPath(
        'M14 -6C15 -2 16 -1 20 0 16 1 15 2 14 6 13 2 12 1 8 0 12 -1 13 -2 14 -6z',
      ),
      fillP(onP),
    );
    rect(cv, 26, -2.5, 34, 5, 2.5, fillP(a(onP, .85)));
    cv.restore();
    cv.restore();
    cv.restore(); // the page

    // the pen rests at the top right, rides each line as it is rewritten, then sets down
    final rest = q < .22 || q > .86, sendK = sp(q, .86, .9);
    final bob = math.sin(t * 1.6) * 2;
    final x = rest ? 236 - 30 * sendK : px;
    final y = rest
        ? 64 + bob - 20 * sendK
        : py + math.sin(t * 18) * (k0 < 1 ? 1.2 : 0);
    if (1 - done > 0) {
      cv.save();
      cv.translate(x + 18 * done, y - 40 * eo(done));
      cv.rotate(rad(-8 * done));
      groupAlpha(cv, 1 - done);
      cv.save();
      cv.rotate(rad(-38));
      const pb = Rect.fromLTWH(-4, -5, 96, 10);
      cv.drawRRect(
        rr(-4, -5, 96, 10, 5),
        Paint()
          ..shader = svgLinear(
            pb,
            Offset.zero,
            const Offset(1, 0),
            [mixc(P, 70, black), P, mixc(P, 60, white), mixc(P, 80, black)],
            const [0, .45, .6, 1],
          ),
      );
      cv.drawPath(svgPath('M-4 -5L-18 0-4 5z'), fillP(const Color(0xFFF1D7B0)));
      cv.drawPath(svgPath('M-14 -1.4L-18 0-14 1.4z'), fillP(_ink));
      rect(cv, 66, -5.6, 8, 11.2, 1.5, fillP(const Color(0xFFD8D8DE)));
      cv.drawRect(
        const Rect.fromLTWH(72, -6.4, 3, 12.8),
        fillP(const Color(0xFFBABAC4)),
      );
      cv.restore();
      final so = bad != null
          ? 0.0
          : math.max(sendK, q > .22 ? .55 : 0.0) * (1 - done);
      if (so > 0) {
        // fill-box centre of the sparkle (x −17..4, y −30..−10)
        cv.save();
        cv.translate(-6.5, -20);
        cv.rotate(rad(t * 90));
        cv.scale(.9 + .15 * math.sin(t * 6));
        cv.translate(6.5, 20);
        cv.drawPath(
          svgPath(
            'M-10 -24C-9 -19 -8 -18 -3 -17-8 -16-9 -15-10 -10-11 -15-12 -16-17 -17-12 -18-11 -19-10 -24z',
          ),
          fillP(a(P, so)),
        );
        cv.drawCircle(const Offset(2, -28), 2, fillP(a(P, .7 * so)));
        cv.restore();
      }
      cv.restore();
      cv.restore();
    }

    okPill(cv, C, 'Polished', 150, 22, done);
    errPill(cv, f, 150, 22, errorMs);
    if (off) cv.restore();
  }
}
