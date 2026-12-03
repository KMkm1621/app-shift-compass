import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/productivity.js `productivity-pen`: an open notebook and a fountain pen in the
/// brand colour. Each field you fill writes one more line of handwriting on the right page, the nib
/// riding the end of the stroke. While it sends the pen lifts away; when you are in, a ribbon
/// marker drops across the page ("Saved"). An error scribbles out the last line in red; offline,
/// the ink fades to grey.
class ProductivityPenHero extends AuVectorHero {
  const ProductivityPenHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _right = [
    (166.0, 74.0, 86.0, .22),
    (166.0, 92.0, 92.0, .38),
    (166.0, 110.0, 70.0, .54),
    (166.0, 128.0, 88.0, .7),
    (166.0, 146.0, 54.0, .84),
  ];
  static const _left = [
    (46.0, 66.0, 84.0),
    (46.0, 84.0, 90.0),
    (46.0, 102.0, 60.0),
    (46.0, 156.0, 76.0),
    (46.0, 174.0, 52.0),
  ];
  static const _paper = Color(0xFFFFFDF8), _paper2 = Color(0xFFF4EFE4);
  static const _rule = Color(0xFFDFE3EA), _ink = Color(0xFF283246);

  /// The handwriting (seeded: the left page's lines first, then the right's, as the template runs).
  static final (List<Path>, List<Path>) _hands = () {
    var seed = 11;
    double rnd() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    double r1(double v) => (v * 10).round() / 10;
    Path hand(double x0, double y, double len) {
      final p = Path();
      var x = x0;
      while (x < x0 + len - 10) {
        final wl = math.min(x0 + len - x, 14 + rnd() * 26);
        final n = math.max(2, (wl / 5.2 + .5).floor());
        var first = true;
        for (var j = 0; j < n; j++) {
          final tall = rnd() < .22, b = tall ? 3.2 : 1.7, cx = x + j * 5.2;
          const a = .78;
          for (var s = 0; s <= 10; s++) {
            final t = (s / 10) * math.pi * 2;
            final px = r1(cx + a * t - b * .8 * math.sin(t));
            final py = r1(y - (b - b * math.cos(t)) * (tall ? 1.6 : 1.15));
            if (first) {
              p.moveTo(px, py);
            } else {
              p.lineTo(px, py);
            }
            first = false;
          }
        }
        x += n * 5.2 + 7;
      }
      return p;
    }

    final left = [for (final (x, y, l) in _left) hand(x, y - 2, l)];
    final right = [for (final (x, y, l, _) in _right) hand(x, y - 2, l)];
    return (left, right);
  }();

  static Offset _pointAt(Path p, double len) {
    var left = len;
    ui.Tangent? last;
    for (final m in p.computeMetrics()) {
      if (left <= m.length) return m.getTangentForOffset(left)!.position;
      left -= m.length;
      last = m.getTangentForOffset(m.length);
    }
    return last?.position ?? Offset.zero;
  }

  static double _len(Path p) =>
      p.computeMetrics().fold(0.0, (a, m) => a + m.length);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final stop = bad != null && bad != 'offline';
    final e = stop ? f.err : 1.0;
    if (bad == 'offline') {
      canvas.saveLayer(
        null,
        Paint()..colorFilter = cssFilter(gray: 1, opacity: .7),
      );
    }
    // the desk shadow (ppB: blur 6, region −20 % / 140 % × −30 % / 160 %)
    blurred(
      canvas,
      ell(150, 206, 132, 10),
      6,
      (p) => canvas.drawOval(ell(150, 206, 132, 10), p(al(kBlack, .18))),
      fx: -.2,
      fy: -.3,
      fw: 1.4,
      fh: 1.6,
    );

    // the book (knocked once on an error: translateY 3 / rotate −.8° at 35 %, −1 / .4° at 70 %)
    canvas.save();
    if (e < 1) {
      final v = waapi(
        e,
        const [0, .35, .7, 1],
        const [
          [0, 0],
          [3, -.8],
          [-1, .4],
          [0, 0],
        ],
      );
      canvas.translate(0, v[0]);
      canvas.rotate(v[1] * math.pi / 180);
    }
    canvas.drawPath(
      svgPath(
        'M30 42 Q90 30 150 42 Q210 30 270 42 L272 202 Q210 192 150 204 Q90 192 28 202 Z',
      ),
      fillP(cmix(C.primary, .8, kBlack)),
    );
    final lp = svgPath('M34 38 Q92 26 150 40 V198 Q92 186 34 196 Z');
    canvas.drawPath(
      lp,
      Paint()
        ..shader = svgLinear(
          lp.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          const [_paper2, _paper, _paper, Color(0xFFE9E2D3)],
          const [0, .14, .86, 1],
        ),
    );
    final rp = svgPath('M150 40 Q208 26 266 38 V196 Q208 186 150 198 Z');
    canvas.drawPath(
      rp,
      Paint()
        ..shader = svgLinear(
          rp.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          const [Color(0xFFE6DFCF), _paper, _paper, _paper2],
          const [0, .12, .9, 1],
        ),
    );
    final rule = strokeP(_rule, 1);
    for (var i = 0; i < 8; i++) {
      canvas.drawPath(
        svgPath('M42 ${66 + i * 18} Q92 ${60 + i * 18} 144 ${68 + i * 18}'),
        rule,
      );
      canvas.drawPath(
        svgPath('M156 ${68 + i * 18} Q208 ${60 + i * 18} 258 ${66 + i * 18}'),
        rule,
      );
    }
    canvas.drawPath(svgPath('M150 40 V198'), strokeP(al(kBlack, .12), 1.5));
    final old = strokeP(
      al(_ink, .55),
      1.2,
      cap: StrokeCap.round,
      join: StrokeJoin.round,
    );
    for (final p in _hands.$1) {
      canvas.drawPath(p, old);
    }
    final brand = strokeP(
      al(C.primary, .8),
      1.6,
      cap: StrokeCap.round,
      join: StrokeJoin.round,
    );
    canvas.drawPath(svgPath('M58 136 l10 -14 l8 9 l7 -6 l12 11'), brand);
    canvas.drawCircle(const Offset(94, 122), 4, brand..strokeWidth = 1.2);

    // the right page (clipped): the lines write themselves, the nib rides the end of the line
    var tip = const Offset(166, 72);
    var cur = -1;
    canvas.save();
    canvas.clipPath(svgPath('M150 40 Q200 30 262 38 V196 Q200 190 150 198 Z'));
    final lineP = strokeP(
      _ink,
      1.4,
      cap: StrokeCap.round,
      join: StrokeJoin.round,
    );
    for (final (i, (_, _, _, atq)) in _right.indexed) {
      final k = sp(q, atq - .12, atq);
      final p = _hands.$2[i];
      if (k > 0) {
        cur = i;
        tip = _pointAt(p, _len(p) * k);
        canvas.drawPath(svgTrim(p, k), lineP);
      }
    }
    if (stop) {
      final x = svgPath(
        'M164 148 l6 -10 l6 10 l6 -10 l6 10 l6 -10 l6 10 l6 -10 l6 10 l6 -10 l6 10 l6 -10',
      );
      final xp = strokeP(
        C.error,
        2,
        cap: StrokeCap.round,
        join: StrokeJoin.round,
      );
      if (e < 1) {
        // dasharray 0 200 → 200 0 over 320 ms
        final d = 200 * kEase.transform(clamp01(e * 400 / 320));
        final l = _len(x);
        canvas.drawPath(svgTrim(x, math.min(1, d / l)), xp);
      } else {
        canvas.drawPath(x, xp);
      }
    }
    canvas.restore();
    if (cur < 0) tip = const Offset(160, 72);

    // the ribbon drops across the page when you are in
    final r = sp(q, .93, 1);
    final ro = math.min(1.0, r * 4);
    if (ro > 0) {
      canvas.save();
      canvas.translate(0, -190 * (1 - back(r)));
      group(canvas, ro, () {
        final rib = svgPath('M218 24 h10 v196 l-5 -6 l-5 6 z');
        canvas.drawPath(
          rib,
          Paint()
            ..shader = svgLinear(
              rib.getBounds(),
              Offset.zero,
              const Offset(1, 0),
              [cmix(C.hl, .7, kBlack), C.hl, cmix(C.hl, .8, kBlack)],
              const [0, .4, 1],
            ),
        );
        canvas.drawPath(svgPath('M220 24 v190'), strokeP(al(kWhite, .35), 1));
      });
      canvas.restore();
    }
    canvas.restore(); // the book

    // the pen: lifts away to the margin while it sends; a small writing wobble while you type
    final lift = sp(q, .86, .94);
    final wob = f.t == 0 || bad != null || q > .86
        ? 0.0
        : math.sin(f.t * 9) * .8;
    final px = tip.dx + 12 * io(lift), py = tip.dy + wob - 24 * io(lift);
    canvas.save();
    canvas.translate(px, py);
    canvas.save();
    canvas.translate(4 + 10 * lift, 4 + 22 * lift);
    canvas.rotate(-38 * math.pi / 180);
    blurred(
      canvas,
      ell(58, 0, 58, 5),
      2.4,
      (p) => canvas.drawOval(ell(58, 0, 58, 5), p(al(kBlack, .18 - .1 * lift))),
      fx: -.5,
      fy: -.5,
      fw: 2,
      fh: 2,
    );
    canvas.restore();
    canvas.rotate(-38 * math.pi / 180);
    canvas.scale(1.3);
    Paint gold(Rect b) => Paint()
      ..shader = svgLinear(
        b,
        Offset.zero,
        const Offset(0, 1),
        const [Color(0xFFFBE6A6), Color(0xFFD4A541), Color(0xFF9A7020)],
        const [0, .5, 1],
      );
    final nib = svgPath('M0 0 L12 -3.6 L18 -3.6 L18 3.6 L12 3.6 Z');
    canvas.drawPath(nib, gold(nib.getBounds()));
    canvas.drawPath(
      svgPath('M1 0 L11 0'),
      strokeP(const Color(0xFF7A5A18), .7),
    );
    canvas.drawRRect(rr(18, -5, 12, 10, 2), fillP(const Color(0xFF2A2D33)));
    final body = rr(30, -6, 58, 12, 5.5);
    canvas.drawRRect(
      body,
      Paint()
        ..shader = svgLinear(
          body.outerRect,
          Offset.zero,
          const Offset(0, 1),
          [
            cmix(C.primary, .55, kWhite),
            C.primary,
            cmix(C.primary, .6, kBlack),
          ],
          const [0, .45, 1],
        ),
    );
    const band = Rect.fromLTWH(44, -6, 4, 12);
    canvas.drawRect(band, gold(band));
    final clip = svgPath('M52 -7.6 h30 a2 2 0 0 1 0 4 h-30 z');
    canvas.drawPath(clip, gold(clip.getBounds()));
    canvas.drawRRect(rr(34, -4.6, 50, 2.2, 1.1), fillP(al(kWhite, .35)));
    canvas.restore();

    // the tags
    final k = sp(q, .95, 1);
    final okO = bad != null ? 0.0 : k;
    if (okO > 0) {
      final b = back(k);
      canvas.save();
      canvas.translate(150, 14 + 8 - 8 * b);
      canvas.scale(.8 + .2 * b);
      group(canvas, okO, () {
        canvas.drawRRect(rr(-52, -16, 104, 32, 16), fillP(C.ok));
        canvas.drawPath(
          svgPath('M-38 0l5.5 5.5 10-10'),
          strokeP(kWhite, 3.4, cap: StrokeCap.round, join: StrokeJoin.round),
        );
        svgText(
          canvas,
          'Saved',
          10,
          5.5,
          size: 14,
          color: kWhite,
          middle: true,
        );
      });
      canvas.restore();
    }
    if (bad != null) {
      var dy = 0.0, sc = 1.0, o = 1.0;
      if (e < 1) {
        final v = waapi(
          clamp01(e * 400 / 260),
          const [0, 1],
          const [
            [-8, .8, 0],
            [0, 1, 1],
          ],
        );
        dy = v[0];
        sc = v[1];
        o = v[2];
      }
      canvas.save();
      canvas.translate(150, 14 + dy);
      canvas.scale(sc);
      group(canvas, o, () {
        canvas.drawRRect(
          rr(-59, -16, 118, 32, 16),
          fillP(bad == 'offline' ? C.muted : C.error),
        );
        svgText(
          canvas,
          kProdWord[bad] ?? 'Not quite',
          0,
          5.5,
          size: 13.5,
          color: kWhite,
          middle: true,
        );
      });
      canvas.restore();
    }
    if (bad == 'offline') canvas.restore();
  }
}
