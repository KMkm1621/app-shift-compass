import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'jkit.dart';

/// heroes/motifs/jobs-2.js `jobs-panel`: an interview panel of three behind a long table, your
/// chair in the brand colour facing them. Each has a question bubble; as the form fills each "?"
/// turns to a tick. Sending, the panel leans in. You're in: they nod, a gold star rises and
/// "Nailed it" pops. An error turns the open question red ("!"); offline the room greys.
class JobsPanelHero extends AuVectorHero {
  const JobsPanelHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The chair's jolt (340 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 340;

  static const _x = [78.0, 150.0, 222.0];
  static const _shirt = [
    Color(0xFF3C4658),
    Color(0xFF5B4A6E),
    Color(0xFF2E5A55),
  ];
  static const _at = [(.14, .425), (.44, .64), (.64, .85)];
  static const _bubble =
      'M-17 -15H17Q22 -15 22 -10V8Q22 13 17 13H5L0 20L-5 13H-17Q-22 13 -22 8V-10Q-22 -15 -17 -15Z';
  static const _chairBack =
      'M-26 -82Q-28 -40 -22 -32H22Q28 -40 26 -82Q0 -90 -26 -82Z';
  static const _brown = Color(0xFF2B1D14);

  static Paint _sh(Rect b) => Paint()
    ..shader = svgRadial(
      b,
      const Offset(.5, .5),
      .5,
      [op(kBlack, .45), op(kBlack, 0)],
      const [0, 1],
    );

  static void _bust(Canvas canvas, int k, double lean, double nodY) {
    canvas.save();
    canvas.translate(_x[k], 104);
    canvas.translate(0, fx(3 * lean, 2));
    if (k == 0) {
      dp(canvas, 'M-14 14Q-16 -6 -10 -14H10Q16 -6 14 14Z', fillP(kHair[0]));
    }
    dp(
      canvas,
      'M-24 40C-24 16 -14 10 0 10C14 10 24 16 24 40Z',
      fillP(_shirt[k]),
    );
    dp(canvas, 'M-5 10L0 18L5 10', fillP(op(kWhite, .8)));
    final skin = kSkin[(k * 2 + 1) % 6];
    canvas.drawRect(const Rect.fromLTWH(-4, 2, 8, 10), fillP(skin));
    canvas.translate(0, fx(nodY, 2));
    canvas.drawOval(ell(0, -6, 10, 12), fillP(skin));
    dp(
      canvas,
      'M-10 -8C-12 -22 12 -22 10 -8C8 -14 -6 -16 -10 -8Z',
      fillP(kHair[const [0, 2, 3][k]]),
    );
    if (k == 2) canvas.drawCircle(const Offset(0, -20), 6, fillP(kHair[3]));
    if (k == 1) {
      dp(canvas, 'M-4 3Q0 7 4 3', strokeP(_brown, 1.2, cap: StrokeCap.round));
    }
    dp(
      canvas,
      'M-4 -6h1.6M2.4 -6h1.6',
      strokeP(_brown, 1.6, cap: StrokeCap.round),
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = isStill(f);
    final pp = brandPaint(c);
    final done = sp(q, .93, 1), fail = bad != null && bad != 'offline';
    final lean = fail ? 0.0 : sp(q, .85, .9) * (1 - done);
    final nod = fail ? 0.0 : math.sin(math.pi * 2 * sp(done, .2, .8));
    final jolt = joltOf(f, errorMs, 340);
    final jx = jolt == null
        ? 150.0
        : waapi(
            jolt,
            const [0, .3, .65, 1],
            const [
              [150],
              [146],
              [153],
              [150],
            ],
          )[0];

    wire2(canvas, f, errorMs, 10, 'Nailed it', () {
      canvas.drawOval(ell(150, 212, 140, 12), _sh(ell(150, 212, 140, 12)));
      for (var k = 0; k < 3; k++) {
        _bust(canvas, k, lean, 2.4 * math.max(0, nod) * (k == 1 ? 1 : .8));
      }
      dp(
        canvas,
        'M30 138L270 138L286 156L14 156Z',
        Paint()
          ..shader = svgLinearV(
            const Rect.fromLTRB(14, 138, 286, 156),
            const [Color(0xFFD9B48A), Color(0xFFB48A5E)],
            const [0, 1],
          ),
      );
      dp(canvas, 'M30 138L270 138', strokeP(op(kWhite, .35), 1.4));
      dp(
        canvas,
        'M14 156H286V174H14Z',
        Paint()
          ..shader = svgLinearV(
            const Rect.fromLTRB(14, 156, 286, 174),
            const [Color(0xFF8D6A46), Color(0xFF5F4630)],
            const [0, 1],
          ),
      );
      dp(
        canvas,
        'M24 174V204M276 174V204',
        strokeP(const Color(0xFF4D3826), 5, cap: StrokeCap.round),
      );
      for (final x in _x) {
        canvas.save();
        canvas.translate(x + 18, 136);
        dp(
          canvas,
          'M-4 -14L-3 2H3L4 -14Z',
          Paint()
            ..shader = svgLinearH(
              const Rect.fromLTRB(-4, -14, 4, 2),
              [op(kWhite, .9), op(const Color(0xFFCFE6F5), .6), op(kWhite, .9)],
              const [0, .5, 1],
            ),
        );
        dp(
          canvas,
          'M-3.4 -7L-3 2H3L3.4 -7Z',
          fillP(op(const Color(0xFFA9D4F0), .6)),
        );
        canvas.drawOval(ell(0, 2.6, 4, 1.2), fillP(op(kBlack, .15)));
        canvas.restore();
        canvas.save();
        canvas.translate(x - 14, 142);
        dp(canvas, 'M-12 0L12 0L10 -8L-10 -8Z', fillP(const Color(0xFFF4F1EA)));
        canvas.drawRRect(
          rrect(-7, -5.6, 14, 2.2, 1.1),
          fillP(const Color(0xFF6B6F7A)),
        );
        canvas.restore();
      }
      // your chair
      canvas.save();
      canvas.translate(jx, 208);
      canvas.drawOval(ell(0, 4, 40, 5), _sh(ell(0, 4, 40, 5)));
      dp(
        canvas,
        'M-4 -24V-2M-22 2L-4 -4M22 2L4 -4M0 -4V4',
        strokeP(const Color(0xFF2A2B30), 3.4, cap: StrokeCap.round),
      );
      dp(
        canvas,
        'M-30 -30Q-30 -36 -24 -36H24Q30 -36 30 -30V-24Q30 -20 24 -20H-24Q-30 -20 -30 -24Z',
        fillP(cmix(pp, .65, kBlack)),
      );
      dp(
        canvas,
        _chairBack,
        Paint()
          ..shader = svgLinearD(
            dBounds(_chairBack),
            [cmix(pp, .7, kWhite), pp, cmix(pp, .6, kBlack)],
            const [0, .55, 1],
          ),
      );
      dp(
        canvas,
        'M-20 -80Q-22 -50 -18 -38',
        strokeP(op(kWhite, .35), 2.4, cap: StrokeCap.round),
      );
      canvas.restore();
      // the questions
      var open = -1;
      for (var i = 0; i < 3; i++) {
        final k = sp(q, _at[i].$1, _at[i].$2), d = sp(k, .55, 1);
        if (d < 1 && open < 0) open = i;
        final bob = still || d >= 1 ? 0.0 : math.sin(t * 2.4 + i) * 1.6;
        final gone = sp(q, .87, .93) * (fail ? 0 : 1);
        final red = fail && open == i;
        canvas.save();
        canvas.translate(_x[i], 48);
        layer(canvas, 1 - gone, () {
          canvas.translate(0, fx(bob - 6 * gone, 2));
          canvas.scale(fx(1 + .16 * math.sin(math.pi * d) - .3 * gone, 3));
          dp(canvas, _bubble, fillP(kWhite));
          dp(canvas, _bubble, strokeP(op(kBlack, .08), 1));
          final qo = 1 - sp(d, 0, .4);
          if (qo > 0) {
            svgText(
              canvas,
              red ? '!' : '?',
              0,
              5.5,
              size: 17,
              weight: 800,
              color: op(red ? c.error : const Color(0xFF7B7F8C), qo),
              anchor: 'middle',
            );
          }
          final to = sp(d, .4, .8);
          if (to > 0) {
            dp(
              canvas,
              'M-7 -1l5 5 10-10',
              strokeP(
                op(c.ok, to),
                3.4,
                cap: StrokeCap.round,
                join: StrokeJoin.round,
              ),
            );
          }
        });
        canvas.restore();
      }
      // the star
      final st = fail ? 0.0 : done;
      if (st > 0) {
        canvas.drawOval(
          ell(150, 48, 46, 40),
          Paint()
            ..shader = svgRadial(
              ell(150, 48, 46, 40),
              const Offset(.5, .5),
              .5,
              [
                op(const Color(0xFFFFD35A), .6 * st),
                op(const Color(0xFFFFD35A), 0),
              ],
              const [0, 1],
            ),
        );
        canvas.save();
        canvas.translate(150, fx(76 - 30 * outC(st), 1));
        canvas.scale(fx(.5 + .6 * back(st), 3));
        canvas.rotate(fx(-72 * (1 - st), 1) * math.pi / 180);
        layer(canvas, math.min(1, st * 2.4), () {
          const d =
              'M0 -15l4.4 9 9.9 1.4-7.2 7 1.7 9.8L0 17.6l-8.8 4.6 1.7-9.8-7.2-7 9.9-1.4z';
          dp(canvas, d, fillP(const Color(0xFFFFC83D)));
          dp(canvas, d, strokeP(kWhite, 2, join: StrokeJoin.round));
        });
        canvas.restore();
      }
    });
  }
}
