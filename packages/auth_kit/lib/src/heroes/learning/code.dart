import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import 'kit.dart';

/// heroes/motifs/learning.js `learning-code`: the first program. A code editor
/// floating over a terminal; each field you fill types one more line of a small
/// sign-in function (a caret leading). Sending, the run bar fills; you're in:
/// every line gets a green tick in the gutter and the terminal reports the pass
/// ("Tests pass"). An error draws a red squiggle under the password line and
/// stops the caret; offline, the editor greys.
class LearningCodeHero extends AuVectorHero {
  const LearningCodeHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _word = {
    'invalid': 'Syntax error',
    'wrong': 'Not quite',
    'code': 'Wrong code',
    'locked': 'Locked',
    'failed': 'Build failed',
    'offline': 'Offline',
  };

  // [indent, [(width, colour key)], at]
  static const _lines = <(double, List<(double, String)>, double)>[
    (0, [(26, 'kw'), (46, 'fn'), (8, 'p'), (30, 'v'), (8, 'p')], .12),
    (14, [(30, 'v'), (8, 'p'), (62, 'st')], .3),
    (14, [(40, 'v'), (8, 'p'), (44, 'st')], .46),
    (14, [(26, 'kw'), (38, 'fn'), (8, 'p'), (34, 'v'), (8, 'p')], .62),
    (28, [(22, 'kw'), (48, 'v')], .76),
    (0, [(8, 'p')], .85),
  ];
  static const double x0 = 70, y0 = 74, lh = 19;

  static double _lineW(int i) {
    var x = x0 + _lines[i].$1;
    for (final (w, _) in _lines[i].$2) {
      x += w + 5;
    }
    return x - x0 - 5;
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, t = f.t;
    final off = bad == 'offline';
    group(
      canvas,
      () => _scene(canvas, f, C, q, t, bad),
      filter: off ? CssFx.of([CssFx.grayscale(1), CssFx.brightness(.9)]) : null,
    );
  }

  void _scene(
    Canvas canvas,
    AuHeroFrame f,
    AuColors C,
    double q,
    double t,
    String? bad,
  ) {
    final Color primary = C.primary, ok = C.ok, error = C.error;
    final ed = mix(primary, .09, hx('#12161d')),
        bar = mix(primary, .07, hx('#1b2029'));
    final k = <String, Color>{
      'kw': mix(primary, .75, hx('#ffffff')),
      'fn': mix(C.hl, .85, hx('#ffffff')),
      'st': hx('#a5d6a7'),
      'p': hx('#7d8796'),
      'v': hx('#d5dce6'),
      'cm': hx('#5b6472'),
    };
    final done = sp(q, .94, 1);

    // lc-glow
    if (done > 0) {
      final r = ell(150, 120, 150, 100);
      canvas.drawOval(
        r,
        shaderP(
          rad(r, .5, .5, .5, [(0, so(ok, .45)), (1, so(ok, 0))]),
          .5 * done,
        ),
      );
    }
    // the shadow (blur 7, clipped to the filter region)
    canvas.save();
    canvas.clipRect(
      const Rect.fromLTWH(30 - 48, 205 - 5.4, 240 * 1.4, 18 * 1.6),
    );
    canvas.drawOval(
      ell(150, 214, 120, 9),
      blurred(fillP(const Color(0xFF000000), .28), 7),
    );
    canvas.restore();

    // the terminal
    canvas.save();
    canvas.translate(240, 128);
    canvas.rotate(4 * math.pi / 180);
    canvas.drawRRect(rrect(-52, -62, 104, 118, 12), fillP(hx('#0b0e13')));
    canvas.drawRRect(
      rrect(-52, -62, 104, 118, 12),
      strokeP(const Color(0xFFFFFFFF), 1, a: .1),
    );
    final g = fillP(hx('#5b6472'));
    canvas.drawRRect(rrect(-6, -46, 8, 5, 2.5), fillP(primary));
    canvas.drawRRect(rrect(6, -46, 34, 5, 2.5), g);
    canvas.drawRRect(rrect(-6, -32, 40, 5, 2.5), g);
    canvas.drawRRect(rrect(-6, -18, 28, 5, 2.5), g);
    canvas.drawRRect(rrect(-6, -4, 36, 5, 2.5), g);
    if (done > 0) {
      group(canvas, opacity: done, () {
        canvas.drawCircle(const Offset(-1, 16), 6.5, fillP(ok));
        canvas.drawPath(
          svgPath('M-4.2 16l2.2 2.2 4.4-4.4'),
          strokeP(
            const Color(0xFFFFFFFF),
            1.8,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        canvas.drawRRect(rrect(10, 13.5, 30, 5, 2.5), fillP(ok));
        canvas.drawRRect(rrect(-6, 30, 44, 5, 2.5), fillP(ok, .6));
      });
    }
    canvas.restore();

    // the window (an error shakes it)
    canvas.save();
    if (erring(f)) {
      canvas.translate(
        kf(f.err, const [(0, 0), (.2, -7), (.4, 6), (.6, -3), (.8, 1), (1, 0)]),
        0,
      );
    }
    final win = const Rect.fromLTWH(22, 28, 204, 176);
    canvas.drawRRect(
      RRect.fromRectAndRadius(win, const Radius.circular(14)),
      fillP(ed),
    );
    canvas.drawPath(
      svgPath('M36 28h176a14 14 0 0 1 14 14v8H22v-8a14 14 0 0 1 14-14z'),
      fillP(bar),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(win, const Radius.circular(14)),
      shaderP(
        lin(win, 0, 0, 0, 1, [
          (0, so(const Color(0xFFFFFFFF), .1)),
          (.3, so(const Color(0xFFFFFFFF), 0)),
        ]),
      ),
    );
    canvas.drawRRect(
      rrect(22.5, 28.5, 203, 175, 13.5),
      strokeP(const Color(0xFFFFFFFF), 1, a: .12),
    );
    canvas.drawCircle(const Offset(38, 39), 3.6, fillP(hx('#ff6159')));
    canvas.drawCircle(const Offset(50, 39), 3.6, fillP(hx('#ffbd2e')));
    canvas.drawCircle(const Offset(62, 39), 3.6, fillP(hx('#28c941')));
    canvas.drawRRect(rrect(80, 32, 70, 18, 6), fillP(ed));
    canvas.drawCircle(const Offset(90, 41), 3, fillP(primary));
    canvas.drawRRect(rrect(98, 39, 40, 4, 2), fillP(hx('#7d8796')));
    canvas.drawRect(
      const Rect.fromLTWH(22, 50, 34, 138),
      fillP(const Color(0xFF000000), .16),
    );
    // the gutter: line numbers, ticks rippling down when you are in
    for (var i = 0; i < _lines.length; i++) {
      final s = back(sp(q, .95 + i * .008, .97 + i * .008));
      canvas.save();
      canvas.translate(40, y0 + i * lh);
      canvas.drawRRect(
        rrect(-3, -2, 6, 4, 2),
        fillP(hx('#4a5361'), 1 - math.min(1, s)),
      );
      final a = math.min(1.0, s);
      if (a > 0) {
        canvas.save();
        canvas.scale(s);
        group(canvas, opacity: a, () {
          canvas.drawCircle(Offset.zero, 6, fillP(ok));
          canvas.drawPath(
            svgPath('M-2.8 0l1.9 1.9 3.6-3.6'),
            strokeP(
              const Color(0xFFFFFFFF),
              1.7,
              cap: StrokeCap.round,
              join: StrokeJoin.round,
            ),
          );
        });
        canvas.restore();
      }
      canvas.restore();
    }
    // typing: each line at its moment; the caret leads the line being typed
    var cur = 0;
    for (var i = 0; i < _lines.length; i++) {
      if (sp(q, _lines[i].$3 - .08, _lines[i].$3) > 0) cur = i;
    }
    final kc = sp(q, _lines[cur].$3 - .08, _lines[cur].$3);
    final cx = x0 + _lines[cur].$1 + _lineW(cur) * kc + 3,
        cy = y0 + cur * lh - 6.5;
    canvas.drawRect(
      Rect.fromLTWH(56, cy - 2, 170, 16),
      fillP(const Color(0xFFFFFFFF), .05),
    );
    for (var i = 0; i < _lines.length; i++) {
      final kk = sp(q, _lines[i].$3 - .08, _lines[i].$3);
      if (kk <= 0) continue;
      canvas.save();
      canvas.clipRect(
        Rect.fromLTWH(x0 - 2, y0 + i * lh - 8, _lineW(i) * kk + 4, 16),
      );
      var x = x0 + _lines[i].$1;
      for (final (w, key) in _lines[i].$2) {
        canvas.drawRRect(
          rrect(x, y0 + i * lh - 4.5, w, 9, 4.5),
          fillP(k[key]!),
        );
        x += w + 5;
      }
      canvas.restore();
    }
    final blink = math.sin(t * 6) > -.2 ? 1.0 : 0.0;
    final caretA = bad != null
        ? .35
        : q > .86
        ? 0.0
        : blink;
    canvas.drawRRect(rrect(cx, cy, 7, 13, 1.5), fillP(primary, caretA));
    if (bad != null && bad != 'offline') {
      var sq = svgPath(
        'M84 ${y0 + 2 * lh + 8} q3 -3 6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0 t6 0',
      );
      if (erring(f)) {
        final e = sub(f, 300, errorMs);
        final dash = kf(e, const [(0, 0), (1, 200)]);
        final len = sq.computeMetrics().fold(0.0, (a, m) => a + m.length);
        sq = svgTrim(sq, dash / len);
      }
      canvas.drawPath(sq, strokeP(error, 2));
    }
    canvas.drawPath(
      svgPath('M22 188h204v2a14 14 0 0 1-14 14H36a14 14 0 0 1-14-14z'),
      fillP(bar),
    );
    canvas.drawRRect(
      rrect(34, 193, 140, 5, 2.5),
      fillP(const Color(0xFF000000), .3),
    );
    final runC = bad != null && bad != 'offline'
        ? error
        : done > 0
        ? ok
        : primary;
    final rw = 140 * sp(q, .86, .97);
    if (rw > 0) {
      canvas.drawRRect(
        rrect(34, 193, rw, 5, math.min(2.5, rw / 2)),
        fillP(runC),
      );
    }
    final dotC = bad != null && bad != 'offline'
        ? error
        : done > 0
        ? ok
        : q > .86
        ? primary
        : hx('#4a5361');
    canvas.drawCircle(const Offset(212, 195.5), 3.5, fillP(dotC));
    canvas.restore();

    // the pills
    final okA = bad != null ? 0.0 : done;
    if (okA > 0) {
      final b = back(done);
      canvas.save();
      canvas.translate(150, 16);
      canvas.translate(0, 8 - 8 * b);
      canvas.scale(.8 + .2 * b);
      group(canvas, opacity: okA, () {
        canvas.drawRRect(rrect(-63, -16, 126, 32, 16), fillP(ok));
        _tick(canvas, -48);
        svgText(canvas, 'Tests pass', 10, 5.5, size: 14, anchor: 'middle');
      });
      canvas.restore();
    }
    if (bad != null) {
      var a = 1.0, dy = 0.0, s = 1.0;
      if (erring(f)) {
        final e = sub(f, 260, errorMs);
        a = kf(e, const [(0, 0), (1, 1)]);
        dy = kf(e, const [(0, -8), (1, 0)]);
        s = kf(e, const [(0, .8), (1, 1)]);
      }
      canvas.save();
      canvas.translate(150, 16 + dy);
      canvas.scale(s);
      group(canvas, opacity: a, () {
        canvas.drawRRect(
          rrect(-59, -16, 118, 32, 16),
          fillP(off(bad) ? C.muted : error),
        );
        svgText(
          canvas,
          _word[bad] ?? 'Not quite',
          0,
          5.5,
          size: 13.5,
          anchor: 'middle',
        );
      });
      canvas.restore();
    }
  }

  static bool off(String? b) => b == 'offline';

  static void _tick(Canvas canvas, double x) => canvas.drawPath(
    svgPath('M$x 0l5.5 5.5 10-10'),
    strokeP(
      const Color(0xFFFFFFFF),
      3.4,
      cap: StrokeCap.round,
      join: StrokeJoin.round,
    ),
  );
}
