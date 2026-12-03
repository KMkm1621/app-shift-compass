import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'kit.dart';
import 'tags.dart';

/// heroes/motifs/learning-2.js `learning-sheet`: a practice answer sheet with six
/// numbered questions and a pencil. Each step shades the next bubble in
/// graphite, the pencil riding to it; sending, the pencil lifts away; you're in
/// when ticks run down the margin and a seal in the brand colour stamps the
/// corner ("Passed"). An error crosses the last answer out in red; offline, grey.
class LearningSheetHero extends AuVectorHero {
  const LearningSheetHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _ans = [1, 3, 0, 2, 1, 3];
  static const _at = [.1, .24, .38, .52, .66, .8];
  static double bx(int j) => 120.0 + j * 26;
  static double ry(int i) => 74.0 + i * 20;

  static (double, double) _onSheet(double px, double py) {
    const a = -3 * math.pi / 180;
    final dx = px - 150, dy = py - 120;
    return (
      150 + dx * math.cos(a) - dy * math.sin(a),
      120 + dx * math.sin(a) + dy * math.cos(a),
    );
  }

  static final String _seal = () {
    final b = StringBuffer();
    for (var i = 0; i < 24; i++) {
      final r = i.isOdd ? 21 : 25, a = i * math.pi / 12;
      b.write(
        '${i > 0 ? 'L' : 'M'}${(math.cos(a) * r).toStringAsFixed(1)} ${(math.sin(a) * r).toStringAsFixed(1)}',
      );
    }
    return '${b}Z';
  }();

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final V = l2Vivid(C), D = l2Deep(C);
    final stop = bad != null && bad != 'offline';
    final done = stop ? 0.0 : sp(q, .93, 1);
    const black = Color(0xFF000000), white = Color(0xFFFFFFFF);

    canvas.save();
    if (erring(f)) {
      canvas.translate(
        kf(f.err, const [(0, 0), (.25, -6), (.55, 4), (1, 0)]),
        0,
      );
    }
    l2Offline(canvas, f, () {
      l2Blur(canvas, ell(150, 208, 112, 8), () {
        canvas.drawOval(ell(150, 208, 112, 8), blurred(fillP(black, .2), 5));
      });
      // the sheet
      canvas.save();
      rotateAbout(canvas, -3, 150, 120);
      canvas.save();
      canvas.translate(3, 4);
      canvas.drawRRect(
        rrect(64, 30, 176, 178, 6),
        blurred(fillP(black, .16), 2),
      );
      canvas.restore();
      final paper = rrect(64, 30, 176, 178, 6);
      canvas.drawRRect(
        paper,
        shaderP(
          lin(paper.outerRect, 0, 0, 1, 1, [(0, white), (1, hx('#eeebe4'))]),
        ),
      );
      canvas.drawRRect(rrect(64, 30, 176, 26, 6), fillP(V));
      canvas.drawRect(const Rect.fromLTWH(64, 50, 176, 6), fillP(V));
      canvas.drawRRect(rrect(76, 39, 46, 5, 2.5), fillP(l2On(V), .85));
      canvas.drawRRect(rrect(76, 47, 28, 3.4, 1.7), fillP(l2On(V), .5));
      final okC = l2Lum(C.ok) < .3 ? C.ok : hx('#1f8a4c');
      for (var i = 0; i < 6; i++) {
        svgText(
          canvas,
          '${i + 1}',
          88,
          ry(i) + 4.5,
          size: 11,
          weight: 700,
          color: hx('#4a4d57'),
          anchor: 'end',
        );
        for (var j = 0; j < 4; j++) {
          canvas.drawCircle(Offset(bx(j), ry(i)), 7.5, fillP(white));
          canvas.drawCircle(
            Offset(bx(j), ry(i)),
            7.5,
            strokeP(hx('#9aa0ab'), 1.3),
          );
        }
        final fa = stop && i == 5 ? 1.0 : sp(q, _at[i], _at[i] + .05);
        if (fa > 0) {
          group(canvas, opacity: fa, () {
            canvas.drawCircle(
              Offset(bx(_ans[i]), ry(i)),
              6.6,
              fillP(hx('#33363d')),
            );
            canvas.drawPath(
              svgPath(
                'M${bx(_ans[i]) - 5} ${ry(i) - 2}l9-3M${bx(_ans[i]) - 5} ${ry(i) + 2}l10-4',
              ),
              strokeP(hx('#6a6e78'), 1.2, a: .6),
            );
          });
        }
        final tk = sp(done, i * .07, i * .07 + .2);
        if (tk > 0) {
          canvas.drawPath(
            svgTrim(svgPath('M${bx(3) + 16} ${ry(i)}l4 4 8-8'), tk),
            strokeP(okC, 2.6, cap: StrokeCap.round, join: StrokeJoin.round),
          );
        }
      }
      if (stop) {
        canvas.drawPath(
          svgPath(
            'M${bx(_ans[5]) - 9} ${ry(5) - 9}l18 18M${bx(_ans[5]) + 9} ${ry(5) - 9}l-18 18',
          ),
          strokeP(C.error, 3, cap: StrokeCap.round),
        );
      }
      final sk = sp(done, .5, .8);
      if (sk > 0) {
        canvas.save();
        canvas.translate(222, 50);
        canvas.scale(1.4 - .4 * back(sk));
        canvas.rotate(-12 * (1 - sk) * math.pi / 180);
        group(canvas, opacity: sk, () {
          final p = svgPath(_seal);
          canvas.drawPath(
            p,
            shaderP(
              rad(svgBox(_seal), .4, .35, .7, [(0, mix(V, .7, white)), (1, D)]),
            ),
          );
          canvas.drawCircle(Offset.zero, 16, strokeP(white, 1.2, a: .55));
          canvas.drawPath(
            svgPath('M-7 0l5 5 10-11'),
            strokeP(white, 3.2, cap: StrokeCap.round, join: StrokeJoin.round),
          );
        });
        canvas.restore();
      }
      canvas.restore();

      // the pencil
      var n = _at.indexWhere((a) => q < a + .05);
      if (n < 0) n = 6;
      final cur = math.min(5, n), prevI = math.max(0, cur - 1);
      final k = sp(q, cur > 0 ? _at[cur - 1] + .05 : 0, _at[cur]);
      final (ax, ay) = _onSheet(bx(_ans[prevI]), ry(prevI));
      final (bbx, bby) = _onSheet(bx(_ans[cur]), ry(cur));
      var px = lerp(ax, bbx, eo(k)),
          py = lerp(ay, bby, eo(k)),
          lift = 10 * math.sin(math.pi * k);
      final scrib = q >= _at[cur] && q < _at[cur] + .05
          ? 3 * math.sin(q * 900)
          : 0.0;
      if (n >= 6 || q >= .86) {
        final a = sp(q, .86, .95);
        px = lerp(bbx, 262, eo(a));
        py = lerp(bby, 150, eo(a));
        lift = 18 * a;
      }
      if (stop) {
        px = 262;
        py = 150;
        lift = 18;
      }
      canvas.save();
      canvas.translate(px + scrib, py - lift);
      canvas.rotate(38 * math.pi / 180);
      canvas.drawPath(svgPath('M0 0l-5 -14h10z'), fillP(hx('#e9c9a0')));
      canvas.drawPath(svgPath('M0 0l-1.8 -5h3.6z'), fillP(hx('#3a3a40')));
      const body = Rect.fromLTWH(-5, -84, 10, 70);
      canvas.drawRect(
        body,
        shaderP(
          lin(body, 0, 0, 0, 1, [
            (0, hx('#ffd85a')),
            (.5, hx('#f6b92b')),
            (1, hx('#d9941a')),
          ]),
        ),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-1.2, -84, 2.4, 70),
        fillP(white, .3),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-5.5, -94, 11, 10),
        fillP(hx('#b8bcc4')),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-5.5, -91, 11, 1.4),
        fillP(hx('#8d929c')),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-5.5, -87, 11, 1.4),
        fillP(hx('#8d929c')),
      );
      canvas.drawRRect(rrect(-5, -106, 10, 12, 3), fillP(hx('#ef8f9c')));
      canvas.restore();

      l2Tags(canvas, f, 'Passed', 150, 14, sp(done, .5, 1), errorMs: errorMs);
    });
    canvas.restore();
  }
}
