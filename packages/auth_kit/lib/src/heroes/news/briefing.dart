import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/news-2.js `news-briefing`: a window at first light, rooftops outside, a brass
/// hourglass and a cup on the sill. Each field brings the morning on (the sky warms, the sun climbs,
/// the night windows go out); sending, the hourglass tips over; when you are in it lands, the sand runs
/// and the sun clears the roofs. An error: the sky greys and the glass stops on its side.
class NewsBriefingHero extends AuVectorHero {
  const NewsBriefingHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _win = [
    (86.0, 132.0),
    (102.0, 124.0),
    (176.0, 128.0),
    (194.0, 136.0),
    (212.0, 122.0),
  ];
  static const _stars = [
    (80.0, 40.0),
    (120.0, 52.0),
    (200.0, 38.0),
    (226.0, 60.0),
    (150.0, 34.0),
    (96.0, 70.0),
  ];

  static Paint _brass(Rect b) => Paint()
    ..shader = boxLinear(
      b,
      Offset.zero,
      const Offset(1, 0),
      const [Color(0xFFF6DD8C), Color(0xFFC99A3E), Color(0xFF7D5A1E)],
      const [0, .5, 1],
    );

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    var m = sp(q, .12, .85);
    if (bad != null) m = math.min(m, .25);
    final dawn = .15 + .65 * m + .2 * sp(q, .95, 1) * (bad != null ? 0 : 1);
    final frame = [
      mx(P, 25, const Color(0xFFF3ECE0)),
      mx(P, 25, const Color(0xFFCFC4B2)),
    ];
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .95)])
          : bad != null
          ? cssFilter(const [('saturate', .45)])
          : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          final p = kEase.transform(f.err);
          canvas.translate(
            kf(p, const [0, -5, 4, 0], const [0, .25, .55, 1]),
            0,
          );
        }
        canvas.drawOval(ell(150, 206, 120, 8), fillP(al(kBlack, .22)));
        // the view
        canvas.save();
        canvas.clipRRect(rrect(62, 26, 176, 140, 6));
        const sky = Rect.fromLTWH(60, 20, 180, 150);
        canvas.drawRect(
          sky,
          Paint()
            ..shader = boxLinear(sky, Offset.zero, const Offset(0, 1), const [
              Color(0xFF1B2048),
              Color(0xFF4B4A78),
            ]),
        );
        canvas.drawRect(
          sky,
          Paint()
            ..shader = boxLinear(
              sky,
              Offset.zero,
              const Offset(0, 1),
              [
                al(const Color(0xFF7FB3E8), dawn),
                al(const Color(0xFFFFC9A0), dawn),
                al(mx(P, 50, const Color(0xFFFF9A6A)), dawn),
              ],
              const [0, .55, 1],
            ),
        );
        final so = 1 - sp(dawn, .2, .7);
        for (final (x, y) in _stars) {
          canvas.drawCircle(Offset(x, y), 1.1, fillP(al(kWhite, so)));
        }
        final sy = double.parse(
          (178 - 50 * m - 34 * (bad != null ? 0 : eo(sp(q, .95, 1))))
              .toStringAsFixed(2),
        );
        final sr = double.parse((30 + 12 * sp(q, .95, 1)).toStringAsFixed(2));
        final sun = ell(150, sy, sr, sr);
        final suo = bad != null && bad != 'offline' ? .35 : 1.0;
        canvas.drawOval(
          sun,
          Paint()
            ..shader = boxRadial(
              sun,
              const Offset(.5, .5),
              .5,
              [
                al(const Color(0xFFFFFBE9), suo),
                al(const Color(0xFFFFE2A3), suo),
                al(const Color(0xFFFFB86B), 0),
              ],
              const [0, .6, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M60 170V138L74 126L88 138V120H112V136L124 128L136 136V170Z'),
          fillP(mx(P, 15, const Color(0xFF2A2F52))),
        );
        canvas.drawPath(
          svgPath('M164 170V132H188V118L204 106L220 118V130H240V170Z'),
          fillP(mx(P, 15, const Color(0xFF252A4A))),
        );
        canvas.drawPath(
          svgPath('M136 170V146L150 138L164 146V170Z'),
          fillP(mx(P, 15, const Color(0xFF323863))),
        );
        canvas.drawRect(
          const Rect.fromLTWH(96, 110, 6, 12),
          fillP(mx(P, 15, const Color(0xFF252A4A))),
        );
        canvas.drawRect(
          const Rect.fromLTWH(208, 96, 6, 12),
          fillP(mx(P, 15, const Color(0xFF2A2F52))),
        );
        final off = bad != null ? 0.0 : along(steps(q), const [0, 1, 3, 4, 5]);
        for (var i = 0; i < 5; i++) {
          final (x, y) = _win[i];
          canvas.drawRRect(
            rrect(x, y, 7, 8, 1),
            fillP(
              al(const Color(0xFFFFD27A), 1 - sp(off, i.toDouble(), i + 1.0)),
            ),
          );
        }
        canvas.restore();
        // the frame and the sill
        const fb = Rect.fromLTWH(62, 26, 176, 140);
        Paint fr(double w) =>
            strokeP(kWhite, w)
              ..shader = boxLinear(fb, Offset.zero, const Offset(0, 1), frame);
        canvas.drawRRect(rrect(62, 26, 176, 140, 6), fr(10));
        canvas.drawPath(svgPath('M150 26V166M62 96H238'), fr(6));
        canvas.drawRRect(
          rrect(58, 22, 184, 148, 9),
          strokeP(al(kBlack, .18), 2),
        );
        canvas.drawPath(svgPath('M68 32H232'), strokeP(al(kWhite, .35), 1.4));
        canvas.drawPath(
          svgPath('M44 168H256L262 180H38Z'),
          Paint()
            ..shader = boxLinear(
              const Rect.fromLTRB(38, 168, 262, 180),
              Offset.zero,
              const Offset(0, 1),
              frame,
            ),
        );
        canvas.drawPath(
          svgPath('M38 180H262V188H38Z'),
          fillP(mx(P, 25, const Color(0xFFA89A84))),
        );
        canvas.drawPath(svgPath('M44 168H256'), strokeP(al(kWhite, .55), 1.2));
        // the cup
        canvas.save();
        canvas.translate(204, 166);
        canvas.scale(1.15);
        canvas.drawPath(
          svgPath('M-14-18H14L11 2Q10 6 6 6H-6Q-10 6 -11 2Z'),
          fillP(const Color(0xFFF4F1EA)),
        );
        canvas.drawPath(
          svgPath('M6-18H14L11 2Q10 6 6 6Z'),
          fillP(const Color(0xFFD6D0C4)),
        );
        canvas.drawPath(
          svgPath('M14-13Q22-12 20-4Q18 1 12-1'),
          strokeP(const Color(0xFFF4F1EA), 3),
        );
        canvas.drawOval(ell(0, -18, 14, 3.4), fillP(const Color(0xFF6B4630)));
        if (bad == null) {
          canvas.save();
          canvas.translate(
            still
                ? 0
                : double.parse((math.sin(t * 1.3) * 1.5).toStringAsFixed(2)),
            still ? 0 : double.parse((-((t * 6) % 6)).toStringAsFixed(2)),
          );
          canvas.drawPath(
            svgPath('M-4-24Q-8-32 -3-38Q1-44 -3-50M4-26Q0-32 5-38'),
            roundP(al(kWhite, .5), 2),
          );
          canvas.restore();
        }
        canvas.restore();
        canvas.drawOval(ell(106, 174, 30, 4.5), fillP(al(kBlack, .25)));
        // the hourglass: tips onto its side while sending, lands turned over when you are in
        final tip = bad != null
            ? (q >= .86 ? .5 : 0.0)
            : .5 * eo(sp(q, .86, .9)) + .5 * io(sp(q, .93, .975));
        final lift = math.sin(math.pi * tip) * 10;
        canvas.save();
        canvas.translate(106, double.parse((135 - lift).toStringAsFixed(2)));
        canvas.rotate(
          double.parse((180 * tip).toStringAsFixed(2)) * math.pi / 180,
        );
        canvas.scale(1.3);
        for (final (x, y, w, h) in const [
          (-17.0, -29.0, 34.0, 6.0),
          (-17.0, 23.0, 34.0, 6.0),
        ]) {
          canvas.drawRRect(
            rrect(x, y, w, h, 2),
            _brass(Rect.fromLTWH(x, y, w, h)),
          );
        }
        canvas.drawRect(
          const Rect.fromLTWH(-15, -23, 3, 46),
          _brass(const Rect.fromLTWH(-15, -23, 3, 46)),
        );
        canvas.drawRect(
          const Rect.fromLTWH(12, -23, 3, 46),
          _brass(const Rect.fromLTWH(12, -23, 3, 46)),
        );
        final bulbs = svgPath(
          'M-11-21H11Q11-6 1.6-1H-1.6Q-11-6 -11-21Z M-11 21H11Q11 6 1.6 1H-1.6Q-11 6 -11 21Z',
        );
        canvas.drawPath(bulbs, fillP(al(const Color(0xFFDFF1FF), .22)));
        canvas.drawPath(bulbs, strokeP(al(const Color(0xFFE9F6FF), .7), 1.2));
        final run = bad != null ? 0.0 : sp(q, .975, 1);
        const full = 14.0;
        if (run > 0) {
          canvas.save();
          canvas.clipPath(svgPath('M-11-20H11Q11-6 1.6-1H-1.6Q-11-6 -11-20Z'));
          canvas.drawPath(
            svgPath('M-10 -20Q0 ${(-20 + 9 * run).toStringAsFixed(2)} 10 -20Z'),
            fillP(const Color(0xFFF0C36E)),
          );
          canvas.restore();
        }
        canvas.save();
        canvas.clipPath(svgPath('M-11 20H11Q11 6 1.6 1H-1.6Q-11 6 -11 20Z'));
        if (tip < .5) {
          canvas.drawRect(
            const Rect.fromLTWH(-12, 20 - full, 24, full),
            fillP(const Color(0xFFE8B45A)),
          );
        } else {
          final h = double.parse((full * (1 - .2 * run)).toStringAsFixed(2));
          canvas.drawRect(
            Rect.fromLTWH(-12, .5, 24, h),
            fillP(const Color(0xFFE8B45A)),
          );
        }
        canvas.restore();
        if (run > 0) {
          canvas.drawRect(
            const Rect.fromLTWH(-.7, -18, 1.4, 18),
            fillP(const Color(0xFFE8B45A)),
          );
        }
        canvas.drawPath(
          svgPath('M-8-18Q-9-10 -4-4'),
          roundP(al(kWhite, .7), 1.6),
        );
        canvas.restore();
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Good morning', bad != null ? 0 : sp(q, .97, 1), 12);
    errTag2(
      canvas,
      f,
      kErr2,
      12,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
