import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/assistant-2.js `assistant-merge`: an AI coding app. A branch graph on a dark
/// editor card: main runs across and your branch, in the brand colour, leaves it. Each step of the
/// form lands a commit with its little diff; while it sends the checks run beside the last commit;
/// when you are in they pass, the branch curves back into main with a glowing merge commit and
/// "Merged" pops. An error fails a check with a red cross and the branch stays out, dashed.
class AssistantMergeHero extends Rig2Hero {
  const AssistantMergeHero();

  @override
  String get word => 'Merged';
  @override
  Offset get tagAt => const Offset(150, 20);
  @override
  int get errorMs => 380;

  static const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);
  static const _dark = Color(0xFF0F131B);
  static const _commits = [Offset(128, 98), Offset(168, 98), Offset(208, 98)];
  static const _add = [12.0, 8.0, 16.0], _del = [6.0, 10.0, 4.0];

  /// A brand line drawn to [k] of its length (`stroke-dasharray: k 2` on pathLength 1).
  static void _line(Canvas cv, String d, double k, Color c) {
    final p = svgPath(d);
    final paint = strokeP(c, 6, cap: StrokeCap.round);
    if (k <= 0) {
      // a zero-length dash still draws its round cap
      final m = p.computeMetrics().first;
      final s = m.getTangentForOffset(0)!.position;
      cv.drawCircle(s, 3, fillP(c));
      return;
    }
    cv.drawPath(svgTrim(p, k), paint);
  }

  static Paint _node(Rect b, Color br) => Paint()
    ..shader = svgRadial(
      b,
      const Offset(.35, .3),
      .75,
      [mixc(br, 45, _white), br, mixc(br, 65, _black)],
      const [0, .6, 1],
    );

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final pj = role(C, 'primary');
    final vj = pj.lum < .08 ? role(C, 'hl') : pj;
    final br = vj.lum < .12 ? mx(vj, 50, JC.hex('#ffffff')).c : vj.c;
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final lv = sp(q, .06, .2), rn = sp(q, .2, .84);

    // the editor card
    final panel = rectPath(20, 36, 260, 164, 18);
    dropShadow(cv, panel, 0, 10, 10, _black, .35);
    cv.drawPath(
      panel,
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(20, 36, 260, 164),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF1C2230), _dark],
          const [0, 1],
        ),
    );
    cv.drawRRect(rr(20.5, 36.5, 259, 163, 17.5), strokeP(a(_white, .09), 1));
    cv.drawCircle(const Offset(38, 52), 3.6, fillP(const Color(0xFFFF5F57)));
    cv.drawCircle(const Offset(50, 52), 3.6, fillP(const Color(0xFFFEBC2E)));
    cv.drawCircle(const Offset(62, 52), 3.6, fillP(const Color(0xFF28C840)));
    rect(cv, 80, 49, 70, 6, 3, fillP(a(_white, .1)));
    cv.drawPath(
      svgPath('M38 156H262'),
      strokeP(const Color(0xFF4B5566), 7, cap: StrokeCap.round),
    );
    cv.drawPath(
      svgPath('M38 154H262'),
      strokeP(a(_white, .12), 1.5, cap: StrokeCap.round),
    );

    // your branch: out, along, and home again when you are in
    _line(cv, 'M88 156C88 122 98 98 128 98', f2(eo(lv)), br);
    if (rn > 0) _line(cv, 'M128 98H208', f2(rn), br);
    if (fin > .2) {
      _line(cv, 'M208 98C238 98 246 122 246 156', f2(eo(sp(fin, .2, .7))), br);
    }
    final dashO = err ? 1.0 : f2(send * (1 - fin) * .8);
    if (dashO > 0) {
      cv.drawPath(
        dashPath(
          svgPath('M208 98C238 98 246 122 246 156'),
          const [3, 5],
          0,
          unit: null,
        ),
        strokeP(a(const Color(0xFF6B7586), dashO), 2.4, cap: StrokeCap.round),
      );
    }
    for (final x in const [56.0, 88.0]) {
      cv.drawCircle(Offset(x, 156), 9, fillP(_dark));
      final b = ell(x, 156, 7, 7);
      cv.drawOval(
        b,
        Paint()
          ..shader = svgRadial(
            b,
            const Offset(.35, .3),
            .75,
            const [Color(0xFFE6EBF2), Color(0xFF9AA4B4), Color(0xFF5C6677)],
            const [0, .6, 1],
          ),
      );
    }

    // the commits, each with its diff
    for (var i = 0; i < 3; i++) {
      final k = sp(q, .12 + i * .25, .24 + i * .25);
      final o = f2(math.min(1, k * 3));
      if (o <= 0) continue;
      final c = _commits[i];
      cv.save();
      cv.translate(c.dx, c.dy);
      cv.scale(f2(.5 + .5 * back(k)));
      cv.translate(-c.dx, -c.dy);
      groupAlpha(cv, o);
      cv.drawCircle(c, 10, fillP(_dark));
      final b = Rect.fromCircle(center: c, radius: 7.5);
      cv.drawOval(b, _node(b, br));
      cv.drawCircle(c.translate(-2.4, -2.6), 2, fillP(a(_white, .5)));
      final dO = f2(sp(k, .4, 1) * (1 - fin));
      if (dO > 0) {
        cv.save();
        cv.translate(c.dx, c.dy - 22);
        groupAlpha(cv, dO);
        cv.drawRRect(rr(-17, -7, 34, 14, 7), fillP(const Color(0xFF232A36)));
        cv.drawRRect(
          rr(-17, -7, 34, 14, 7),
          strokeP(const Color(0xFF3A4352), 1),
        );
        rect(cv, -12, -2, _add[i], 4, 2, fillP(const Color(0xFF3FB950)));
        rect(
          cv,
          -12 + _add[i] + 2,
          -2,
          _del[i],
          4,
          2,
          fillP(const Color(0xFFF85149)),
        );
        cv.restore();
        cv.restore();
      }
      cv.restore();
      cv.restore();
    }

    // the checks: grey and pulsing while it sends, green when you are in, one red cross on an error
    final run = sp(q, .84, .88);
    final ciO = f2(err ? 1 : run * (1 - sp(fin, .6, 1)));
    if (ciO > 0) {
      var jx = 0.0;
      if (jolting(f)) {
        jx = kf(
          const [0, -5, 4, -2, 0],
          f.err,
          offs: const [0, .25, .55, .8, 1],
        );
      }
      cv.save();
      cv.translate(208 + jx, 128);
      groupAlpha(cv, ciO);
      for (var i = 0; i < 3; i++) {
        final pass = sp(fin, i * .12, i * .12 + .2) > .5, fail = err && i == 2;
        final fill = fail
            ? C.error
            : pass
            ? const Color(0xFF3FB950)
            : const Color(0xFF2A3240);
        final pulse = !fail && !pass && t > 0
            ? .55 + .45 * math.sin(t * 7 - i)
            : 1.0;
        final x = -14.0 + 14 * i;
        cv.save();
        cv.translate(x, 0);
        groupAlpha(cv, f2(pulse));
        cv.drawCircle(Offset.zero, 5.4, fillP(fill));
        cv.drawCircle(Offset.zero, 5.4, strokeP(const Color(0xFF3A4352), 1));
        cv.restore();
        if (pass && !fail) {
          cv.drawPath(
            svgPath('M-2.4 0l1.6 1.6 3.2-3.4'),
            roundP(_dark, 1.8, joinRound: true),
          );
        }
        if (fail) {
          cv.drawPath(
            svgPath('M-2 -2l4 4M2 -2l-4 4'),
            strokeP(_white, 1.8, cap: StrokeCap.round),
          );
        }
        cv.restore();
      }
      cv.restore();
      cv.restore();
    }

    // the merge commit and its glow
    final m = sp(fin, .55, 1);
    if (m > 0) {
      final g = ell(246, 156, 34, 34);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(br, .7), a(br, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, f2(m)),
      );
      cv.save();
      cv.translate(246, 156);
      cv.scale(f2(.4 + .6 * back(m)));
      groupAlpha(cv, f2(math.min(1, m * 2)));
      cv.drawCircle(Offset.zero, 13, fillP(_dark));
      final b = ell(0, 0, 10.5, 10.5);
      cv.drawOval(b, _node(b, br));
      cv.drawCircle(Offset.zero, 4, fillP(_dark));
      cv.drawCircle(const Offset(-3, -3.5), 2.4, fillP(a(_white, .5)));
      cv.restore();
      cv.restore();
    }

    // the prompt: what you type grows along the line
    cv.drawPath(svgPath('M38 178l5 4-5 4'), roundP(br, 2, joinRound: true));
    final tw = f2(8 + 150 * (fin > 0 ? 1 : rn));
    rect(cv, 50, 179, tw, 6, 3, fillP(a(const Color(0xFF8B95A7), .55)));
    final curO = fin > 0
        ? 0.0
        : t > 0
        ? (math.sin(t * 6) > 0 ? 1.0 : 0.0)
        : 1.0;
    if (curO > 0) rect(cv, f2(54 + tw), 177, 2.4, 10, 1, fillP(br));
  }
}
