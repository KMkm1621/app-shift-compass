import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'kit.dart';
import 'util.dart';

/// heroes/motifs/auto-2.js `auto-wash`: a car seen head-on in a wash arch, its windscreen and
/// bonnet splashed with mud. As the form fills the side brushes swing in and spin, foam rises and
/// the mud goes patch by patch; sending, the rinse curtain falls. You're in: the water stops, a
/// glint runs across the glass, the paint sparkles and a "Spotless" tag lights. An error shuts the
/// water off and leaves the last of the mud; offline the bay greys.
class AutoWashHero extends AuVectorHero {
  const AutoWashHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The car's jolt (360 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 360;

  static const _mud = [
    [
      [118.0, 96.0, 9.0],
      [104.0, 110.0, 6.0],
      [176.0, 104.0, 7.0],
      [96.0, 140.0, 8.0],
    ],
    [
      [150.0, 92.0, 7.0],
      [196.0, 116.0, 9.0],
      [130.0, 118.0, 5.0],
      [204.0, 142.0, 7.0],
    ],
    [
      [166.0, 120.0, 6.0],
      [112.0, 150.0, 6.0],
      [186.0, 152.0, 6.0],
      [146.0, 104.0, 4.0],
    ],
  ];
  static const _spk = [
    [86.0, 82.0],
    [214.0, 96.0],
    [150.0, 150.0],
    [238.0, 140.0],
  ];
  static const _mudAt = [
    [.24, .425],
    [.5, .7],
    [.7, .86],
  ];

  static const _upper = 'M98 92Q100 80 112 78H188Q200 80 202 92L222 128H78Z';
  static const _glass = 'M104 92L196 92L214 124L86 124Z';
  static const _lower =
      'M60 130Q62 124 78 122H222Q238 124 240 130L246 170Q246 182 234 182H66Q54 182 54 170Z';
  static const _arch = 'M16 204V34Q16 22 28 22H272Q284 22 284 34V204';
  static const _lamps = [
    'M66 138Q70 134 92 136L94 148Q74 150 66 146Z',
    'M234 138Q230 134 208 136L206 148Q226 150 234 146Z',
  ];

  static void _brush(Canvas canvas, AuHeroFrame f, double spin) {
    final hl = f.colors.hl;
    final r = rrect(-17, 34, 34, 164, 12);
    final edge = cmix(hl, .5, const Color(0xFF2F6FD6));
    canvas.drawRRect(
      r,
      Paint()
        ..shader = bbLinear(
          r.outerRect,
          0,
          0,
          1,
          0,
          [edge, cmix(hl, .3, const Color(0xFF8FC0FF)), edge],
          const [0, .5, 1],
        ),
    );
    canvas.save();
    canvas.clipRRect(r);
    canvas.translate(0, spin);
    final sp = strokeP(op(kWhite, .35), 2.6);
    for (var i = 0; i < 22; i++) {
      final y = 24.0 + i * 9;
      canvas.drawPath(
        Path()
          ..moveTo(-17, y)
          ..quadraticBezierTo(0, 30.0 + i * 9, 17, y),
        sp,
      );
    }
    canvas.restore();
    canvas.drawRRect(
      r,
      Paint()
        ..shader = bbLinear(
          r.outerRect,
          0,
          0,
          1,
          0,
          const [
            Color(0x4D000000),
            Color(0x1FFFFFFF),
            Color(0x00000000),
            Color(0x59000000),
          ],
          const [0, .35, .7, 1],
        ),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-3, 22, 6, 16),
      fillP(const Color(0xFF8B93A0)),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, still = f.t == 0;
    final t = q > .15 && q < .97 && bad == null ? f.t : 0.0; // idleWhen
    final done = sp(q, .93, 1),
        stop = bad != null,
        off = bad == 'offline',
        p = brandPaint(c);
    final body = [cmix(p, .62, kWhite), p, cmix(p, .6, kBlack)];
    const bodyStops = [0.0, .45, 1.0];
    // the brushes swing in with the form, spin while it washes, and part when it is done
    final inn = outC(sp(q, .14, .3)) * (1 - outC(sp(q, .86, .94)));
    final spin = fx((q * 260 + (still || stop ? 0 : t * 60 * inn)) % 9, 2);
    final foam = sp(q, .2, .4) * (1 - sp(q, .84, .92));
    final rinse = stop ? 0.0 : sp(q, .8, .88) * (1 - sp(q, .93, .97));
    final shine = stop ? 0.0 : done;
    final carJ = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 360),
            const [0, .3, .7, 1],
            const [
              [0],
              [3],
              [-1],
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
        canvas.drawOval(
          ell(150, 204, 140, 14),
          Paint()
            ..shader = bbRadial(
              ell(150, 204, 140, 14),
              .5,
              .5,
              .5,
              const [Color(0x80000000), Color(0x00000000)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath(_arch),
          strokeP(kBlack, 12, join: StrokeJoin.round)
            ..shader = bbLinear(
              dBounds(_arch),
              0,
              0,
              0,
              1,
              const [Color(0xFFE9EDF2), Color(0xFFA8B0BB)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M22 204V36Q22 28 30 28H270Q278 28 278 36V204'),
          strokeP(op(kWhite, .5), 1.4),
        );
        canvas.drawRRect(
          rrect(40, 16, 220, 10, 5),
          fillP(c.primary == p ? cmix(p, .8, kWhite) : p),
        );
        for (var i = 0; i < 9; i++) {
          canvas.drawRRect(
            rrect(62.0 + i * 22, 28, 6, 7, 2),
            fillP(const Color(0xFF6F7885)),
          );
        }
        // the rinse curtain
        if (rinse > 0) {
          canvas.save();
          canvas.translate(0, fx(((q * 300) + (still ? 0 : t * 40)) % 18, 1));
          layer(canvas, rinse, () {
            final rp = strokeP(
              cmix(c.hl, .4, const Color(0xFFBFE0FF)),
              1.6,
              cap: StrokeCap.round,
            );
            for (var i = 0; i < 16; i++) {
              final x = 74.0 + i * 10;
              canvas.drawPath(
                dashPath(
                  Path()
                    ..moveTo(x, 44)
                    ..lineTo(x, 200),
                  const [10, 8],
                ),
                rp,
              );
            }
          });
          canvas.restore();
        }
        canvas.drawOval(ell(150, 200, 104, 8), fillP(op(kBlack, .4)));
        // the car
        canvas.save();
        canvas.translate(0, carJ);
        canvas.drawRRect(
          rrect(62, 168, 28, 32, 7),
          fillP(const Color(0xFF1A1B1F)),
        );
        canvas.drawRRect(
          rrect(210, 168, 28, 32, 7),
          fillP(const Color(0xFF1A1B1F)),
        );
        canvas.drawPath(
          svgPath(_upper),
          Paint()
            ..shader = bbLinear(dBounds(_upper), 0, 0, 0, 1, body, bodyStops),
        );
        canvas.drawPath(
          svgPath(_glass),
          Paint()
            ..shader = bbLinear(
              dBounds(_glass),
              0,
              0,
              1,
              1,
              const [Color(0xFFDBE7F3), Color(0xFF7D8EA3), Color(0xFF36404D)],
              const [0, .55, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M112 94L132 94L108 122L92 122Z'),
          fillP(op(kWhite, .22)),
        );
        canvas.drawPath(
          svgPath(_lower),
          Paint()
            ..shader = bbLinear(dBounds(_lower), 0, 0, 0, 1, body, bodyStops),
        );
        canvas.drawPath(
          svgPath('M70 128H230'),
          strokeP(op(kWhite, .55), 1.6, cap: StrokeCap.round),
        );
        final mirror = fillP(cmix(p, .7, kBlack));
        canvas.drawPath(svgPath('M58 116L76 118L76 128L58 126Z'), mirror);
        canvas.drawPath(svgPath('M242 116L224 118L224 128L242 126Z'), mirror);
        for (final l in _lamps) {
          canvas.drawPath(
            svgPath(l),
            fillP(
              shine > .5 ? const Color(0xFFFFFBE8) : const Color(0xFFE8EEF5),
            ),
          );
        }
        canvas.drawRRect(
          rrect(108, 146, 84, 20, 6),
          fillP(const Color(0xFF23252C)),
        );
        for (var i = 0; i < 6; i++) {
          canvas.drawRRect(
            rrect(113.0 + i * 13, 150, 9, 12, 2),
            fillP(const Color(0xFF3A3D46)),
          );
        }
        canvas.drawRRect(
          rrect(128, 168, 44, 10, 2),
          fillP(const Color(0xFFF4F5F7)),
        );
        canvas.drawPath(svgPath('M60 176H240'), strokeP(op(kBlack, .25), 2));
        // the mud goes patch by patch
        for (var i = 0; i < 3; i++) {
          layer(canvas, 1 - sp(q, _mudAt[i][0], _mudAt[i][1]), () {
            for (final m in _mud[i]) {
              final x = m[0], y = m[1], r = m[2];
              canvas.drawOval(
                ell(x, y, r, r * .8),
                fillP(const Color(0xFF6E5236)),
              );
              canvas.drawCircle(
                Offset(x + r * .9, y - r * .5),
                r * .3,
                fillP(const Color(0xFF6E5236)),
              );
              canvas.drawCircle(
                Offset(x - r * .8, y + r * .6),
                r * .25,
                fillP(const Color(0xFF7B5D3E)),
              );
              canvas.drawOval(
                ell(x - r * .3, y - r * .3, r * .35, r * .2),
                fillP(op(const Color(0xFFA07E58), .7)),
              );
            }
          });
        }
        // foam
        if (foam > 0) {
          canvas.save();
          canvas.translate(0, fx(8 * (1 - foam), 1));
          layer(canvas, foam * .95, () {
            final ring = strokeP(
              op(cmix(c.hl, .6, const Color(0xFF9EC6FF)), .7),
              .8,
            );
            for (var i = 0; i < 40; i++) {
              final x = 80.0 + ((i * 53) % 142),
                  y = 86.0 + ((i * 37) % 86),
                  r = 3 + (i % 5) * 1.3;
              canvas.drawCircle(Offset(x, y), r, fillP(op(kWhite, .8)));
              canvas.drawCircle(Offset(x, y), r, ring);
              canvas.drawCircle(
                Offset(x - r * .35, y - r * .35),
                r * .25,
                fillP(kWhite),
              );
            }
          });
          canvas.restore();
        }
        // the glint across the glass
        canvas.save();
        canvas.clipPath(svgPath(_glass));
        canvas.skew(math.tan(-24 * math.pi / 180), 0);
        final gr = Rect.fromLTWH(lerp(-40, 300, outC(shine)), 80, 40, 60);
        canvas.drawRect(
          gr,
          Paint()
            ..shader = bbLinear(
              gr,
              0,
              0,
              1,
              0,
              const [Color(0x00FFFFFF), Color(0xF2FFFFFF), Color(0x00FFFFFF)],
              const [0, .5, 1],
            ),
        );
        canvas.restore();
        canvas.save();
        rotateAbout(
          canvas,
          fx(stop ? 0 : -150 * math.sin(math.pi * sp(q, .88, .96)), 1),
          150,
          124,
        );
        canvas.drawLine(
          const Offset(150, 124),
          const Offset(112, 116),
          strokeP(const Color(0xFF1C1D22), 2.6, cap: StrokeCap.round),
        );
        canvas.restore();
        canvas.restore(); // the car
        // the brushes
        canvas.save();
        canvas.translate(fx(lerp(30, 64, inn), 1), 0);
        _brush(canvas, f, spin);
        canvas.restore();
        canvas.save();
        canvas.translate(fx(lerp(270, 236, inn), 1), 0);
        _brush(canvas, f, -spin);
        canvas.restore();
        // the sparkles
        for (var i = 0; i < 4; i++) {
          final k = sp(shine, .2 + i * .15, .6 + i * .1);
          final o = k > 0 ? (k < 1 ? math.sin(math.pi * k) : .9) : 0.0;
          if (o <= 0) continue;
          canvas.save();
          canvas.translate(_spk[i][0], _spk[i][1]);
          canvas.scale(fx(.4 + .8 * outC(k), 2));
          canvas.drawPath(
            svgPath('M0 -9L1.6 -1.6L9 0L1.6 1.6L0 9L-1.6 1.6L-9 0L-1.6 -1.6Z'),
            fillP(op(kWhite, o)),
          );
          canvas.restore();
        }
      },
    );
    popPill(canvas, 150, 6, 'Spotless', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(
        canvas,
        150,
        6,
        bad,
        c,
        e: f.errKind == null ? 1 : runOf(f.err, errorMs, 260),
      );
    }
  }
}
