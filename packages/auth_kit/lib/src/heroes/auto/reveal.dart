import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'kit.dart';
import 'util.dart';

/// heroes/motifs/auto-2.js `auto-reveal`: a showroom turntable under two spotlights, a car under
/// a silver dust sheet. The sheet is drawn back bonnet to boot as the form fills and the
/// spotlights come on one after the other; sending, the sheet slips away and the turntable
/// turns. You're in: the headlights flash and a "Yours" tag lights. An error lets the sheet fall
/// back over the car and the lights go out; offline the showroom greys.
class AutoRevealHero extends AuVectorHero {
  const AutoRevealHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The sheet's jolt (380 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 380;

  static const _top = [
    [40.0, 142.0], [56.0, 132.0], [102.0, 121.0], [142.0, 98.0], //
    [206.0, 97.0], [244.0, 119.0], [258.0, 128.0], [262.0, 150.0],
  ];
  static double _topAt(double x) {
    for (var i = 1; i < _top.length; i++) {
      if (x <= _top[i][0]) {
        return lerp(
          _top[i - 1][1],
          _top[i][1],
          (x - _top[i - 1][0]) / (_top[i][0] - _top[i - 1][0]),
        );
      }
    }
    return 150;
  }

  static const _cones = [
    'M58 -6L76 -6L120 172L10 172Z',
    'M224 -6L242 -6L292 172L182 172Z',
  ];
  static const _body =
      'M44 156C40 146 44 138 54 135L104 125C116 117 128 108 142 104C162 99 190 99 204 102C218 106 230 115 240 123L252 128C258 132 258 146 256 156Z';
  static const _glass1 = 'M112 125C122 117 132 110 144 107L171 105L171 124Z';
  static const _glass2 = 'M177 105L202 106C212 110 221 116 228 123L177 124Z';
  static const _silk =
      'M38 160C34 146 40 134 52 130L100 119C114 110 128 100 142 96C164 90 192 91 208 95C222 100 234 110 246 118L258 125C264 131 264 150 262 162Q200 168 150 166Q90 168 38 160Z';
  static const _beam = 'M50 134L-30 116L-30 168L50 144Z';

  static const _cream = Color(0xFFFFF6DC);

  static void _wheel(Canvas canvas, double x) {
    canvas.save();
    canvas.translate(x, 156);
    canvas.drawCircle(Offset.zero, 18, fillP(const Color(0xFF17181C)));
    canvas.drawCircle(Offset.zero, 17, strokeP(const Color(0xFF2C2E35), 2));
    canvas.drawCircle(
      Offset.zero,
      11.5,
      Paint()
        ..shader = bbRadial(
          Rect.fromCircle(center: Offset.zero, radius: 11.5),
          .38,
          .32,
          .8,
          const [Color(0xFFF2F4F7), Color(0xFFA9B0BA), Color(0xFF6D737D)],
          const [0, .7, 1],
        ),
    );
    for (final a in const [0, 72, 144, 216, 288]) {
      canvas.save();
      canvas.rotate((a - 90) * math.pi / 180);
      canvas.drawPath(
        svgPath('M0 -2.4L10 -1.2L10 1.2L0 2.4Z'),
        fillP(const Color(0xFF7D838D)),
      );
      canvas.restore();
    }
    canvas.drawCircle(Offset.zero, 3.2, fillP(const Color(0xFFC9CED6)));
    canvas.drawPath(
      svgPath('M-7 -8a11 11 0 0 1 9 -3'),
      strokeP(op(kWhite, .7), 1.4, cap: StrokeCap.round),
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, still = f.t == 0;
    // idle life only repaints while it sends and after (idleWhen q > .85)
    final t = q > .85 ? f.t : 0.0;
    final done = sp(q, .93, 1), off = bad == 'offline', p = brandPaint(c);
    var pull = .9 * io(sp(q, .14, .86)) + .1 * sp(q, .86, .9);
    if (bad != null && !off) pull = math.min(pull, .22);
    final x = lerp(30, 266, pull);
    final gone = bad != null && !off ? 0.0 : sp(q, .86, .9);
    final top = _topAt(x) - 6, w = 14 + 10 * pull;
    double lit(double k) => bad != null ? 0 : k;
    final ls = [lit(sp(q, .24, .425)), lit(sp(q, .6, .85))];
    final turn = sp(q, .86, 1) + (still || bad != null ? 0 : t * .03);
    final a = (turn * 2.4) % 1,
        sx = 150 + 120 * math.cos(math.pi * (a * 2)),
        sy = 172 + 20 * math.sin(math.pi * (a * 2));
    final flash = bad != null ? 0.0 : done;
    final silkJ = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 380),
            const [0, .6, 1],
            const [
              [-10],
              [2],
              [0],
            ],
          )[0]
        : 0.0;

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : 1,
      () {
        for (var i = 0; i < 2; i++) {
          if (ls[i] <= 0) continue;
          canvas.drawPath(
            svgPath(_cones[i]),
            Paint()
              ..shader = bbLinear(
                dBounds(_cones[i]),
                0,
                0,
                0,
                1,
                [
                  _cream.withValues(alpha: 0),
                  _cream.withValues(alpha: .22 * ls[i]),
                  _cream.withValues(alpha: .05 * ls[i]),
                ],
                const [0, .3, 1],
              ),
          );
        }
        canvas.drawOval(
          ell(150, 186, 146, 30),
          Paint()
            ..shader = bbRadial(
              ell(150, 186, 146, 30),
              .5,
              .5,
              .5,
              [op(kBlack, .55 * .7), op(kBlack, 0)],
              const [0, 1],
            ),
        );
        canvas.drawOval(ell(150, 176, 138, 25), fillP(const Color(0xFF1D1F24)));
        canvas.drawOval(
          ell(150, 172, 136, 23),
          Paint()
            ..shader = bbRadial(
              ell(150, 172, 136, 23),
              .5,
              .35,
              .7,
              const [Color(0xFF5A5F69), Color(0xFF25272D)],
              const [0, 1],
            ),
        );
        canvas.drawOval(ell(150, 172, 136, 23), strokeP(op(kWhite, .22), 1.2));
        if (a <= .5) {
          double r1(double v) => fx(v, 1);
          canvas.drawPath(
            Path()
              ..moveTo(r1(sx - 18), r1(sy + 2))
              ..quadraticBezierTo(r1(sx), r1(sy + 5), r1(sx + 18), r1(sy + 2)),
            strokeP(op(kWhite, .28), 5, cap: StrokeCap.round),
          );
        }
        for (var i = 0; i < 2; i++) {
          if (ls[i] <= 0) continue;
          final r = ell(i == 0 ? 80 : 222, 172, 62, 12);
          canvas.drawOval(
            r,
            Paint()
              ..shader = bbRadial(
                r,
                .5,
                .5,
                .5,
                [
                  _cream.withValues(alpha: .55 * ls[i]),
                  _cream.withValues(alpha: 0),
                ],
                const [0, 1],
              ),
          );
        }
        canvas.drawOval(ell(152, 172, 112, 7), fillP(op(kBlack, .5)));
        final beamO = flash * (.75 + (still ? 0 : .1 * math.sin(t * 3)));
        if (beamO > 0) {
          canvas.drawPath(
            svgPath(_beam),
            Paint()
              ..shader = bbLinear(
                dBounds(_beam),
                1,
                0,
                0,
                0,
                [
                  const Color(
                    0xFFFFFBE8,
                  ).withValues(alpha: .9 * clamp01(beamO)),
                  const Color(0x00FFFBE8),
                ],
                const [0, 1],
              ),
          );
        }
        // the car
        canvas.save();
        canvas.translate(0, fx(-3 * math.sin(math.pi * done), 2));
        canvas.drawPath(
          svgPath(_body),
          Paint()
            ..shader = bbLinear(
              dBounds(_body),
              0,
              0,
              0,
              1,
              [
                cmix(p, .7, kWhite),
                p,
                cmix(p, .78, kBlack),
                cmix(p, .55, kBlack),
              ],
              const [0, .42, .7, 1],
            ),
        );
        for (final g in const [_glass1, _glass2]) {
          canvas.drawPath(
            svgPath(g),
            Paint()
              ..shader = bbLinear(
                dBounds(g),
                0,
                0,
                1,
                1,
                const [Color(0xFFCFD9E6), Color(0xFF5D6B7E), Color(0xFF2B323D)],
                const [0, .5, 1],
              ),
          );
        }
        canvas.drawPath(
          svgPath('M120 120C128 113 136 109 146 107'),
          strokeP(op(kWhite, .6), 1.6, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M56 136L104 128L238 126'),
          strokeP(op(kWhite, .45), 1.4),
        );
        canvas.drawPath(svgPath('M60 146H250'), strokeP(op(kBlack, .18), 1.2));
        canvas.drawPath(
          svgPath('M172 126V150M120 128V150'),
          strokeP(op(kBlack, .2), 1),
        );
        canvas.drawRRect(rrect(128, 133, 10, 2.4, 1.2), fillP(op(kWhite, .55)));
        canvas.drawRRect(rrect(180, 133, 10, 2.4, 1.2), fillP(op(kWhite, .55)));
        canvas.drawPath(
          svgPath('M64 156a24 24 0 0 1 48 0Z M190 156a24 24 0 0 1 48 0Z'),
          fillP(const Color(0xFF101114)),
        );
        _wheel(canvas, 88);
        _wheel(canvas, 214);
        canvas.drawPath(
          svgPath('M46 138C50 134 58 133 64 134L62 140C56 141 50 141 46 140Z'),
          fillP(flash > .3 ? const Color(0xFFFFFBE8) : const Color(0xFFDFE6EE)),
        );
        canvas.drawPath(
          svgPath('M250 130L256 132L256 140L251 139Z'),
          fillP(const Color(0xFFB3261E)),
        );
        canvas.drawPath(
          svgPath('M100 116L108 114L110 120L102 121Z'),
          fillP(cmix(p, .7, kBlack)),
        );
        canvas.restore();
        // the dust sheet, drawn back from x
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(fx(x, 1), 0, 320, 240));
        layer(canvas, 1 - gone, () {
          canvas.translate(0, silkJ);
          canvas.drawPath(
            svgPath(_silk),
            Paint()
              ..shader = bbLinear(
                dBounds(_silk),
                0,
                0,
                0,
                1,
                const [Color(0xFFF4F5F8), Color(0xFFCDD2DA), Color(0xFF9AA1AD)],
                const [0, .5, 1],
              ),
          );
          canvas.drawPath(
            svgPath(
              'M70 158C76 146 78 136 74 130M118 162C124 140 128 120 136 104M168 164C170 140 168 116 172 96M214 164C210 140 214 118 218 104M246 162C246 148 250 134 252 124',
            ),
            strokeP(
              op(const Color(0xFF7E8592), .45),
              2.2,
              cap: StrokeCap.round,
            ),
          );
          canvas.drawPath(
            svgPath(
              'M80 152C84 142 86 134 82 128M132 150C134 132 138 116 146 100M188 152C188 130 188 110 190 96',
            ),
            strokeP(op(kWhite, .7), 1.6, cap: StrokeCap.round),
          );
          canvas.drawOval(ell(88, 162, 22, 3), fillP(op(kBlack, .2)));
          canvas.drawOval(ell(214, 164, 22, 3), fillP(op(kBlack, .2)));
        });
        canvas.restore();
        // the roll of sheet at the edge
        final rollO = pull > .02 ? 1 - gone : 0.0;
        if (rollO > 0) {
          canvas.save();
          canvas.translate(fx(x, 1), 0);
          layer(canvas, rollO, () {
            final ty = fx(top, 1), rh = fx(166 - top, 1);
            final rr = rrect(-w / 2, ty, w, rh, w / 2);
            canvas.drawRRect(
              rr,
              Paint()
                ..shader = bbLinear(
                  rr.outerRect,
                  0,
                  0,
                  1,
                  0,
                  const [
                    Color(0xFFA3AAB5),
                    Color(0xFFF6F7F9),
                    Color(0xFF8E95A1),
                  ],
                  const [0, .45, 1],
                ),
            );
            canvas.drawPath(
              Path()
                ..moveTo(-w * .2, top + 8)
                ..cubicTo(-w * .3, top + 40, w * .1, top + 50, -w * .1, 160)
                ..moveTo(w * .22, top + 14)
                ..cubicTo(w * .3, top + 30, w * .05, top + 44, w * .2, 158),
              strokeP(
                op(const Color(0xFF7E8592), .5),
                1.4,
                cap: StrokeCap.round,
              ),
            );
          });
          canvas.restore();
        }
        // the spotlights
        for (var i = 0; i < 2; i++) {
          canvas.save();
          canvas.translate(i == 0 ? 67 : 233, -4);
          canvas.drawRRect(
            rrect(-10, -6, 20, 10, 3),
            fillP(const Color(0xFF2A2C32)),
          );
          canvas.drawOval(
            ell(0, 4, 8, 2.4),
            fillP(
              ls[i] > .5 ? const Color(0xFFFFF4C8) : const Color(0xFF4A4D55),
            ),
          );
          canvas.restore();
        }
        final sparkO = flash > 0
            ? math.sin(math.pi * math.min(1, flash * 1.4)) * .95 +
                  (flash >= 1 ? .5 : 0)
            : 0.0;
        if (sparkO > 0) {
          canvas.save();
          canvas.translate(46, 137);
          canvas.scale(fx(.4 + .8 * outC(flash), 3));
          canvas.rotate(fx(45 * flash, 1) * math.pi / 180);
          canvas.drawPath(
            svgPath('M0 -12L2 -2L12 0L2 2L0 12L-2 2L-12 0L-2 -2Z'),
            fillP(op(const Color(0xFFFFFBE8), sparkO)),
          );
          canvas.restore();
        }
      },
    );
    popPill(canvas, 150, 22, 'Yours', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(
        canvas,
        150,
        22,
        bad,
        c,
        e: f.errKind == null ? 1 : runOf(f.err, errorMs, 260),
      );
    }
  }
}
