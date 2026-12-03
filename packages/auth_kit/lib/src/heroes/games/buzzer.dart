import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/games-2.js `games-buzzer`: a quiz-show podium with a big glossy buzzer and an arc of
/// marquee bulbs. Each field lights the next bulbs (from both ends to the top) and scores 100; sending,
/// the buzzer is pressed and held; when you are in it springs back lit, every bulb flashes, the score
/// reads 500 and confetti bursts once. An error: the bulbs go out and a red cross lights. Offline: grey.
class GamesBuzzerHero extends AuVectorHero {
  const GamesBuzzerHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _nb = 16;
  static final _bulbs = [
    for (var i = 0; i < _nb; i++)
      () {
        final a = math.pi * (1 + i / (_nb - 1));
        return Offset(
          double.parse((150 + math.cos(a) * 58).toStringAsFixed(1)),
          double.parse((146 + math.sin(a) * 34).toStringAsFixed(1)),
        );
      }(),
  ];
  static const _words = {
    'wrong': 'Wrong answer',
    'invalid': 'Check that',
    'code': 'Wrong code',
    'locked': 'Locked',
    'failed': 'Try again',
    'offline': 'Offline',
  };

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final confCols = [
      C.accent,
      const Color(0xFFFF5D73),
      const Color(0xFF4CC9F0),
      const Color(0xFFFFD23F),
      const Color(0xFF7AE582),
    ];

    final gl = bad != null ? 0.0 : sp(q, .955, 1);
    final glow = ell(150, 80, 120, 80);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(const Color(0xFFFFD76A), .6 * gl),
          al(const Color(0xFFFFD76A), 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .12), ('brightness', .95)])
          : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          final p = kEase.transform(f.err);
          canvas.translate(
            kf(p, const [0, -7, 6, -3, 0], const [0, .2, .45, .7, 1]),
            0,
          );
        }
        canvas.drawOval(ell(150, 208, 96, 9), fillP(al(kBlack, .2)));
        final body = svgPath(
          'M78 104H222L234 200Q234 206 228 206H72Q66 206 66 200Z',
        );
        canvas.drawPath(
          body,
          Paint()
            ..shader = boxLinear(
              tightBounds([body]),
              Offset.zero,
              const Offset(1, 0),
              [mx(P, 80, kWhite), P, mx(P, 70, kBlack)],
              const [0, .55, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M78 104H222L223 112H77Z'),
          fillP(al(kWhite, .22)),
        );
        canvas.drawPath(
          svgPath('M70 196H230V200Q230 206 224 206H76Q70 206 70 200Z'),
          fillP(al(kBlack, .2)),
        );
        canvas.drawPath(
          svgPath('M100 150a50 30 0 0 1 100 0'),
          strokeP(al(kWhite, .14), 22),
        );

        // the bulbs: they light from both ends towards the top, as if filling a gauge
        final n = bad != null ? 0.0 : _nb / 4 * steps(q);
        final flash = bad != null ? 0.0 : sp(q, .955, .99);
        final chase = still ? 0 : (t * 6).floor() % _nb;
        for (var i = 0; i < _nb; i++) {
          final k = i < _nb / 2 ? i * 2 : (_nb - 1 - i) * 2 + 1;
          final on = clamp01(n - k);
          final v = math.max(on, flash);
          final tw = !still && q > .12 && q < .86 && on >= 1 && i == chase
              ? .7
              : 1.0;
          final b = _bulbs[i];
          canvas.drawCircle(b, 6.5, fillP(al(kBlack, .25)));
          canvas.drawCircle(b, 4.6, fillP(mx(P, 40, const Color(0xFF5A5A5A))));
          final o = double.parse((v * tw).toStringAsFixed(3));
          if (o > 0) {
            final r = ell(b.dx, b.dy, 4.6, 4.6);
            canvas.drawOval(
              r,
              Paint()
                ..shader = boxRadial(
                  r,
                  const Offset(.4, .35),
                  .5,
                  [
                    al(const Color(0xFFFFFBE6), o),
                    al(const Color(0xFFFFD76A), o),
                    al(const Color(0xFFF0A92A), o),
                  ],
                  const [0, .6, 1],
                ),
            );
          }
          canvas.drawCircle(
            b,
            10,
            fillP(al(const Color(0xFFFFD76A), .28 * flash + .1 * on)),
          );
        }
        // the score window
        canvas.drawRRect(
          rrect(118, 160, 64, 26, 6),
          fillP(const Color(0xFF121419)),
        );
        canvas.drawRRect(
          rrect(118.5, 160.5, 63, 25, 5.5),
          strokeP(al(kWhite, .18), 1),
        );
        final cross = bad != null && bad != 'offline';
        if (!cross) {
          final pts = bad != null
              ? 0
              : q >= .97
              ? 500
              : steps(q).round() * 100;
          svgText(
            canvas,
            '$pts',
            x: 150,
            y: 178.5,
            anchor: 'middle',
            color: const Color(0xFFFFCF5A),
            letterSpacing: 1.5,
            style: AuFonts.text(
              size: 15,
              weight: 800,
              color: const Color(0xFFFFCF5A),
            ),
          );
        } else {
          canvas.drawPath(
            svgPath('M143 166l14 14M157 166l-14 14'),
            roundP(const Color(0xFFFF5A4F), 4),
          );
        }
        // the buzzer's base
        final top = svgPath('M70 92Q70 84 78 84H222Q230 84 230 92V104H70Z');
        canvas.drawPath(
          top,
          Paint()
            ..shader = boxLinear(
              tightBounds([top]),
              Offset.zero,
              const Offset(0, 1),
              const [Color(0xFF3B3F4A), Color(0xFF1C1F26)],
            ),
        );
        canvas.drawPath(svgPath('M74 86H226'), strokeP(al(kWhite, .18), 1.4));
        canvas.drawOval(ell(150, 84, 54, 13), fillP(const Color(0xFF15171C)));
        canvas.drawOval(ell(150, 82, 48, 10.5), fillP(const Color(0xFFCFD3DA)));
        canvas.drawOval(ell(150, 83, 44, 8.5), fillP(const Color(0xFF9AA0AA)));
        // the rays when you are in
        final rq = gl, rb = math.sin(math.pi * math.min(1, rq * 1.2));
        if (rq > 0) {
          final ro = math.max(rb, .55 * rq);
          for (var i = 0; i < 9; i++) {
            final a = math.pi * (1.08 + i * .105),
                r0 = 52 + 8 * rq,
                r1 = r0 + 4 + 14 * rq;
            String g(double x) => x.toStringAsFixed(1);
            canvas.drawPath(
              svgPath(
                'M${g(150 + math.cos(a) * r0)} ${g(76 + math.sin(a) * r0 * .8)}L${g(150 + math.cos(a) * r1)} ${g(76 + math.sin(a) * r1 * .8)}',
              ),
              roundP(al(const Color(0xFFFFD76A), ro), 3),
            );
          }
        }
        // the dome: pressed and held while sending, springs up lit when you are in
        final press = bad != null
            ? 0.0
            : eo(sp(q, .86, .9)) * (1 - back(sp(q, .95, .99)) * 1);
        final h = 34 - 18 * math.max(-.15, press);
        String g(double x) => x.toStringAsFixed(1);
        final dome = svgPath(
          'M104 82C104 ${g(82 - h * 1.15)} 196 ${g(82 - h * 1.15)} 196 82Q150 92 104 82Z',
        );
        final db = tightBounds([dome]);
        canvas.drawPath(
          dome,
          Paint()
            ..shader = boxRadial(
              db,
              const Offset(.38, .28),
              .75,
              const [Color(0xFFFF9A8F), Color(0xFFEF3B3B), Color(0xFF9C1414)],
              const [0, .45, 1],
            ),
        );
        canvas.drawPath(
          svgPath(
            'M118 ${g(78 - h * .55)}C122 ${g(76 - h * .85)} 146 ${g(76 - h * .95)} 158 ${g(78 - h * .9)}C146 ${g(79 - h * .78)} 128 ${g(80 - h * .62)} 118 ${g(78 - h * .55)}Z',
          ),
          fillP(al(kWhite, .5)),
        );
        final lo = .9 * gl;
        if (lo > 0) {
          canvas.drawPath(
            dome,
            Paint()
              ..shader = boxRadial(
                db,
                const Offset(.5, .7),
                .7,
                [
                  al(kWhite, .95 * lo),
                  al(const Color(0xFFFFB0A0), .55 * lo),
                  al(const Color(0xFFFF6A5A), 0),
                ],
                const [0, .5, 1],
              ),
          );
        }
        // the confetti
        final cf = bad != null ? 0.0 : sp(q, .96, 1);
        if (cf > 0) {
          final co = math.min(1, cf * 5) * (1 - .35 * sp(cf, .8, 1));
          for (var i = 0; i < 12; i++) {
            final a = -math.pi / 2 + (i - 5.5) * .27,
                r = 70.0 + (i % 3) * 18,
                s = i % 2 == 1;
            final d = r * eo(cf);
            canvas.save();
            canvas.translate(
              double.parse((150 + math.cos(a) * d * 1.3).toStringAsFixed(1)),
              double.parse(
                (64 + math.sin(a) * d * .8 + 26 * cf * cf).toStringAsFixed(1),
              ),
            );
            canvas.rotate((i * 47 + 220 * cf).roundToDouble() * math.pi / 180);
            canvas.drawRRect(
              rrect(-4, s ? -3 : -5.5, 8, s ? 6 : 11, 1.4),
              fillP(al(confCols[i % 5], co)),
            );
            canvas.restore();
          }
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Correct', bad != null ? 0 : sp(q, .97, 1), 18);
    errTag2(
      canvas,
      f,
      _words,
      18,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
