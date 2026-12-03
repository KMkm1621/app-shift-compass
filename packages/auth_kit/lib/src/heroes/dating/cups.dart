import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/dating.js `dating-cups`: a café table at night, a candle in a glass between two
/// cups, one in the brand colour. Filling the form the candle lights, the cups slide towards each
/// other one at a time and the coffee steams; sending, the steam rises. You're in: the two wisps
/// curl into one heart above the flame and a "Date set" tag pops. An error blows the candle out
/// and pulls the cups apart; offline the table goes grey.
class DatingCupsHero extends AuVectorHero {
  const DatingCupsHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The smoke's puff (420 ms); the cups' jolt is 380 ms, the error pill's 260 ms.
  @override
  int get errorMs => 420;

  static const double ty = 164;

  static const _hl =
      'M104 128C104 122 118 124 130 121C140 118 146 118 150 114C138 103 112 92 112 73C112 59 121 51 131 51C141 51 148 58 150 66';
  static final String _hr = _hl.replaceAllMapped(
    RegExp(r'(\d+(?:\.\d+)?) (\d+(?:\.\d+)?)'),
    (m) => '${_num(300 - double.parse(m[1]!))} ${m[2]}',
  );
  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  static const _cupBody = 'M-17 -32H17C17 -13 10 -3 0 -3S-17 -13 -17 -32Z';

  /// An SVG filter region (x −fx%, y −fy%, width 100 + 2fx %, height 100 + 2fy %) of box [b].
  static Rect _region(Rect b, double fx, double fy) => Rect.fromLTRB(
    b.left - b.width * fx,
    b.top - b.height * fy,
    b.right + b.width * fx,
    b.bottom + b.height * fy,
  );

  void _cup(Canvas canvas, Color body, Color? band, bool flip) {
    canvas.save();
    canvas.scale(flip ? -1 : 1, 1);
    canvas.drawOval(
      ell(2, 2.4, 30, 6.4),
      fillP(op(kBlack, .3))..maskFilter = blurM(2),
    );
    canvas.drawOval(ell(0, 0, 28, 6.6), fillP(const Color(0xFFE9E1D6)));
    canvas.drawOval(ell(0, -1, 22, 4.6), fillP(const Color(0xFFF7F2EA)));
    canvas.drawOval(ell(0, -.4, 12, 2.4), fillP(const Color(0xFFD8CFC2)));
    canvas.drawPath(
      svgPath('M16 -24c10-2 13 6 10 11-2 4-7 6-12 6'),
      strokeP(body, 4.4, cap: StrokeCap.round),
    );
    final bp = svgPath(_cupBody);
    canvas.drawPath(bp, fillP(body));
    canvas.drawPath(
      bp,
      Paint()
        ..shader = svgLinear(
          dBounds(_cupBody),
          Offset.zero,
          const Offset(1, 0),
          const [Color(0x2EFFFFFF), Color(0x00FFFFFF), Color(0x4D000000)],
          const [0, .45, 1],
        ),
    );
    if (band != null) {
      canvas.drawPath(svgPath('M-16.8 -27H16.8l-.3 3.2H-16.5z'), fillP(band));
    }
    canvas.drawPath(
      svgPath('M-12 -27c0 10 3 17 8 20'),
      strokeP(op(kWhite, .5), 2.2, cap: StrokeCap.round),
    );
    canvas.drawOval(ell(0, -32, 17, 4.4), fillP(const Color(0xFFFBF7F1)));
    canvas.drawOval(ell(0, -31.6, 14.6, 3.4), fillP(const Color(0xFF4A2C1A)));
    canvas.drawOval(
      ell(-1, -32, 9, 1.8),
      fillP(op(const Color(0xFF8A5A34), .8)),
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = c.primary;
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        out = bad != null && !off;
    final lit0 = out || off
        ? 0.0
        : .45 * sp(q, .02, .1) + .55 * sp(q, .24, .32);
    final fl = still
        ? 1.0
        : 1 + .06 * math.sin(t * 11) + .04 * math.sin(t * 17);
    final a = io(sp(q, .38, .52)), b = io(sp(q, .56, .7));
    final xl = lerp(56, 101, a) - (out ? 12 : 0),
        xr = lerp(244, 199, b) + (out ? 12 : 0);
    final jolting = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    final eSmoke = runOf(f.err, errorMs, 420),
        eCups = runOf(f.err, errorMs, 380);
    final cupJ = jolting ? 12 * (1 - kEase.transform(eCups)) : 0.0;

    filtered(canvas, sat: off ? .1 : null, bright: off ? .85 : 1, () {
      canvas.save();
      scaleAbout(canvas, 1.12, 1.12, 150, 226);
      // the candle's pool of light, the table
      final pool = ell(150, 150, 150, 96);
      canvas.drawOval(
        pool,
        softEll(
          pool,
          const Color(0xFFFFCC73),
          .55,
          lit0 * (.6 + .4 * done) * (still ? 1 : .92 + .08 * fl),
        ),
      );
      canvas.drawOval(
        ell(150, 224, 60, 6),
        fillP(op(kBlack, .35))..maskFilter = blurM(2),
      );
      canvas.drawPath(
        svgPath('M142 186h16l6 34h-28z'),
        fillP(const Color(0xFF2A1A10)),
      );
      canvas.drawPath(svgPath('M146 186h3l-1 34h-4z'), fillP(op(kWhite, .08)));
      canvas.drawOval(ell(150, 221, 30, 5), fillP(const Color(0xFF24160D)));
      canvas.drawOval(
        ell(150, ty + 7, 130, 25),
        fillP(const Color(0xFF3B2414)),
      );
      final top = ell(150, ty, 130, 25);
      canvas.drawOval(
        top,
        Paint()
          ..shader = bbLinear(
            top,
            0,
            0,
            1,
            1,
            const [Color(0xFF9A6A45), Color(0xFF7A4D2E), Color(0xFF5A371F)],
            const [0, .6, 1],
          ),
      );
      canvas.drawPath(
        svgPath('M40 ${ty - 6}C80 ${ty - 18} 150 ${ty - 20} 200 ${ty - 16}'),
        strokeP(op(const Color(0xFFFFD9A8), .18), 3, cap: StrokeCap.round),
      );
      canvas.drawOval(
        ell(150, ty, 90, 17),
        fillP(op(const Color(0xFFFFC46B), .12 * lit0 + .12 * done)),
      );
      // the steam over each cup
      final s = bad != null ? 0.0 : sp(q, .72, .84) * (1 - done),
          rise = sp(q, .86, .93);
      for (var i = 0; i < 2; i++) {
        final x = i == 0 ? 104.0 : 196.0;
        final dx = i == 1 ? xr - 196 : xl - 104;
        final dy = still ? 0.0 : -((t * 9 + i * 7) % 10) - 4 * rise;
        final o =
            (.28 + .2 * rise) * s * (still ? 1 : .8 + .2 * math.sin(t * 2 + i));
        if (o <= 0) continue;
        canvas.save();
        canvas.translate(fx(dx, 2), fx(dy, 2));
        blurred(canvas, 1.8, opacity: o, () {
          final sp0 = strokeP(kWhite, 3.2, cap: StrokeCap.round);
          canvas.drawPath(
            svgPath('M${_num(x - 4)} 128c-6-9 6-14 0-23s6-13 0-21'),
            sp0,
          );
          canvas.drawPath(
            svgPath('M${_num(x + 5)} 130c-5-8 5-12 0-20s5-11 0-18'),
            sp0,
          );
        });
        canvas.restore();
      }
      // the heart of steam, drawn from the cups up
      final h = bad != null ? 0.0 : io(done);
      if (h > 0) {
        final soft = cmix(p, .6, kWhite), core = cmix(p, .4, kWhite);
        for (final d in [_hl, _hr]) {
          canvas.drawPath(
            svgTrim(svgPath(d), h),
            strokeP(
              op(soft, .7),
              6,
              cap: StrokeCap.round,
              join: StrokeJoin.round,
            )..maskFilter = blurM(3.5),
          );
        }
        for (final d in [_hl, _hr]) {
          canvas.drawPath(
            svgTrim(svgPath(d), h),
            strokeP(core, 2.6, cap: StrokeCap.round, join: StrokeJoin.round),
          );
        }
      }
      // the candle
      canvas.drawOval(
        ell(150, ty + 1, 14, 3.6),
        fillP(op(kBlack, .3))..maskFilter = blurM(2),
      );
      canvas.drawRRect(
        rrect(142, 146, 16, 18, 2),
        fillP(const Color(0xFFF1E5CF)),
      );
      canvas.drawOval(ell(150, 146, 8, 2), fillP(const Color(0xFFFBF3E2)));
      canvas.drawPath(
        svgPath('M150 146v-5'),
        strokeP(const Color(0xFF2A2018), 1.4, cap: StrokeCap.round),
      );
      final flO = math.min(1.0, lit0 * 1.8);
      if (flO > 0) {
        canvas.save();
        scaleAbout(
          canvas,
          (.6 + .4 * lit0) * (2 - fl),
          fx((.6 + .4 * lit0) * fl, 3),
          150,
          141,
        );
        layer(canvas, flO, () {
          clipped(canvas, _region(ell(150, 134, 12, 14), .3, .3), () {
            canvas.drawOval(
              ell(150, 134, 12, 14),
              fillP(op(const Color(0xFFFFCF73), .35))..maskFilter = blurM(3.5),
            );
          });
          const fd = 'M150 122c4 6 6 9 6 13a6 6 0 0 1-12 0c0-4 2-7 6-13z';
          canvas.drawPath(
            svgPath(fd),
            Paint()
              ..shader = bbRadial(
                dBounds(fd),
                .5,
                .7,
                .6,
                const [Color(0xFFFFFBE6), Color(0xFFFFD36B), Color(0xFFFF8A2A)],
                const [0, .45, 1],
              ),
          );
          canvas.drawPath(
            svgPath(
              'M150 130c1.6 2.4 2.4 4 2.4 5.4a2.4 2.4 0 0 1-4.8 0c0-1.4.8-3 2.4-5.4z',
            ),
            fillP(op(kWhite, .85)),
          );
        });
        canvas.restore();
      }
      // the smoke of a blown-out candle (and its puff on the error)
      var smO = out ? .6 : 0.0, smY = 0.0;
      if (jolting) {
        final k = kEase.transform(eSmoke);
        if (eSmoke < 1) {
          smO = .7 * k;
          smY = 6 * (1 - k);
        }
      }
      if (smO > 0) {
        canvas.save();
        canvas.translate(0, smY);
        const sd = 'M150 140c-4-6 4-10 0-16s4-9 0-14';
        clipped(canvas, _region(dBounds(sd), .3, .6), () {
          canvas.drawPath(
            svgPath(sd),
            strokeP(op(const Color(0xFFC9C2BB), smO), 2, cap: StrokeCap.round)
              ..maskFilter = blurM(2),
          );
        });
        canvas.restore();
      }
      final glass = rrect(138, 136, 24, 30, 5);
      canvas.drawRRect(
        glass,
        Paint()
          ..shader = svgLinear(
            glass.outerRect,
            Offset.zero,
            const Offset(1, 0),
            const [Color(0x47FFFFFF), Color(0x0FFFFFFF), Color(0x38FFFFFF)],
            const [0, .5, 1],
          ),
      );
      canvas.drawRRect(glass, strokeP(op(kWhite, .3), 1));
      canvas.drawPath(
        svgPath('M141 140v20'),
        strokeP(op(kWhite, .45), 1.6, cap: StrokeCap.round),
      );
      // the cups
      canvas.save();
      canvas.translate(cupJ, 0);
      canvas.translate(fx(xl, 2), ty + 4);
      canvas.scale(1.2);
      _cup(canvas, p, null, false);
      canvas.restore();
      canvas.save();
      canvas.translate(-cupJ, 0);
      canvas.translate(fx(xr, 2), ty + 4);
      canvas.scale(1.2);
      _cup(canvas, const Color(0xFFF4EDE3), p, true);
      canvas.restore();
      canvas.restore();
      // the tags (round 1: the tag's opacity is done itself)
      popPill(
        canvas,
        150,
        12,
        'Date set',
        c.ok,
        bad != null ? 0 : done,
        opacity: bad != null ? 0 : done,
      );
      if (bad != null) {
        errPill(
          canvas,
          150,
          12,
          bad,
          c,
          e: jolting ? runOf(f.err, errorMs, 260) : 1,
        );
      }
    });
  }
}
