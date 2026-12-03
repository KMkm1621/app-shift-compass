import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'kit.dart';
import 'util.dart';

/// heroes/motifs/auto-2.js `auto-totem`: a forecourt price sign at dusk, its header in the brand
/// colour with the pin, three LED rows (petrol, diesel, charging) all dashes on the welcome. As the
/// form fills the rows roll their digits in, one after another; sending, a pin hovers over the
/// board. You're in: the cheapest row turns green, its arrow drops and the pin lands ("Best
/// price"). An error blanks the board to dashes in the error colour; offline it goes dark.
class AutoTotemHero extends AuVectorHero {
  const AutoTotemHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The board's jolt (360 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 360;

  static const _rows = [
    [1, 4, 8],
    [1, 3, 9],
    [0, 5, 2],
  ];
  static const _best = 1;
  static const _seg = [
    'M1.5 0H7.5L6.4 1.6H2.6Z',
    'M8 .6V7.3L6.6 6.4V2.2Z',
    'M8 8.7V15.4L6.6 13.8V9.6Z',
    'M1.5 16H7.5L6.4 14.4H2.6Z',
    'M1 8.7V15.4L2.4 13.8V9.6Z',
    'M1 .6V7.3L2.4 6.4V2.2Z',
    'M1.6 8L2.8 7H6.2L7.4 8L6.2 9H2.8Z',
  ];
  static const _dig = [
    'abcdef',
    'bc',
    'abdeg',
    'abcdg',
    'bcfg',
    'acdfg',
    'acdefg',
    'abc',
    'abcdefg',
    'abcdfg',
  ];
  static const _chips = [
    Color(0xFF2F9E44),
    Color(0xFF24262D),
    Color(0xFF2B7DE9),
  ];
  static const _at = [
    [.16, .42],
    [.44, .66],
    [.62, .85],
  ];
  static const _pinD =
      'M0 0C-9 -10 -12 -15 -12 -20A12 12 0 0 1 12 -20C12 -15 9 -10 0 0Z';
  static const _headD = 'M94 38Q94 28 104 28H196Q206 28 206 38V73H94Z';

  static const _offC = Color(0x12FFFFFF); // rgba(255,255,255,.07)
  static const _amber = Color(0xFFFFB53A), _green = Color(0xFF59E08A);

  static void _digit(Canvas canvas, double x, double y, int? n, Color col) {
    final on = n == null ? 'g' : _dig[n];
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(1.4);
    canvas.skew(math.tan(-6 * math.pi / 180), 0);
    for (var k = 0; k < 7; k++) {
      canvas.drawPath(
        svgPath(_seg[k]),
        fillP(on.contains('abcdefg'[k]) ? col : _offC),
      );
    }
    canvas.restore();
  }

  static void _icon(Canvas canvas, int i) {
    if (i == 2) {
      canvas.drawPath(svgPath('M1 -7L-4 1H0L-1 7L4 -1H0Z'), fillP(kWhite));
      return;
    }
    canvas.drawPath(svgPath('M-4 -6H3V7H-4Z'), strokeP(kWhite, 1.6));
    canvas.drawPath(svgPath('M-2 -3H1'), strokeP(kWhite, 1.6));
    canvas.drawPath(svgPath('M3 -3L6 0V5'), strokeP(kWhite, 1.4));
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, still = f.t == 0;
    final t = q > .85 && q < .99 && bad == null ? f.t : 0.0; // idleWhen
    final done = sp(q, .93, 1), off = bad == 'offline', p = brandPaint(c);
    final red = cmix(c.error, .7, const Color(0xFFFF6B6B));
    final jx = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 360),
            const [0, .25, .55, 1],
            const [
              [0],
              [-4],
              [3],
              [0],
            ],
          )[0]
        : 0.0;
    final pump = [
      const Color(0xFFE4E8EE),
      const Color(0xFFFBFCFD),
      const Color(0xFFB8BFC9),
    ];
    const pumpStops = [0.0, .5, 1.0];

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : 1,
      () {
        canvas.save();
        canvas.translate(jx, 0);
        final glowR = ell(150, 120, 120, 110);
        final glowO = bad != null ? .1 : .25 + .5 * done;
        canvas.drawOval(
          glowR,
          Paint()
            ..shader = bbRadial(
              glowR,
              .5,
              .5,
              .5,
              [c.hl.withValues(alpha: .45 * glowO), c.hl.withValues(alpha: 0)],
              const [0, 1],
            ),
        );
        final shR = ell(150, 212, 130, 12);
        canvas.drawOval(
          shR,
          Paint()
            ..shader = bbRadial(
              shR,
              .5,
              .5,
              .5,
              const [Color(0x80000000), Color(0x00000000)],
              const [0, 1],
            ),
        );
        canvas.drawLine(
          const Offset(10, 210),
          const Offset(290, 210),
          strokeP(op(kBlack, .12), 2),
        );
        // the pumps
        canvas.save();
        canvas.translate(236, 0);
        canvas.drawRRect(
          rrect(-4, 198, 44, 10, 3),
          fillP(const Color(0xFF9AA2AD)),
        );
        final pr = rrect(0, 120, 34, 80, 6);
        canvas.drawRRect(
          pr,
          Paint()..shader = bbLinear(pr.outerRect, 0, 0, 1, 0, pump, pumpStops),
        );
        canvas.drawRRect(rrect(0, 120, 34, 18, 6), fillP(p));
        canvas.drawRRect(
          rrect(6, 144, 22, 12, 2),
          fillP(const Color(0xFF20232A)),
        );
        canvas.drawRect(
          const Rect.fromLTWH(8, 147, 10, 2),
          fillP(op(const Color(0xFF7DE08F), .7)),
        );
        canvas.drawPath(
          svgPath('M34 160Q48 166 44 190'),
          strokeP(const Color(0xFF23252B), 3, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M28 162H38V172H28Z'),
          fillP(const Color(0xFF23252B)),
        );
        canvas.restore();
        canvas.save();
        canvas.translate(26, 0);
        layer(canvas, .85, () {
          final r = rrect(0, 150, 30, 50, 5);
          canvas.drawRRect(
            r,
            Paint()
              ..shader = bbLinear(r.outerRect, 0, 0, 1, 0, pump, pumpStops),
          );
          canvas.drawRRect(rrect(0, 150, 30, 14, 5), fillP(p));
          canvas.drawRRect(
            rrect(-4, 198, 38, 10, 3),
            fillP(const Color(0xFF9AA2AD)),
          );
        });
        canvas.restore();
        // the sign
        const post = Rect.fromLTWH(134, 186, 32, 20);
        canvas.drawRect(
          post,
          Paint()
            ..shader = bbLinear(
              post,
              0,
              0,
              1,
              0,
              const [Color(0xFF3A3E47), Color(0xFF5C616C), Color(0xFF262930)],
              const [0, .35, 1],
            ),
        );
        canvas.drawRRect(
          rrect(118, 200, 64, 10, 3),
          fillP(const Color(0xFFA7AEB8)),
        );
        canvas.drawRRect(rrect(118, 200, 64, 3, 1.5), fillP(op(kWhite, .5)));
        canvas.drawRRect(
          rrect(92, 26, 116, 170, 11),
          fillP(const Color(0xFF2B2E35)),
        );
        canvas.drawRRect(
          rrect(92, 26, 116, 170, 11),
          strokeP(op(kWhite, .14), 1),
        );
        canvas.drawPath(
          svgPath(_headD),
          Paint()
            ..shader = bbLinear(
              dBounds(_headD),
              0,
              0,
              1,
              1,
              [cmix(p, .75, kWhite), p, cmix(p, .7, kBlack)],
              const [0, .5, 1],
            ),
        );
        canvas.drawLine(
          const Offset(100, 32),
          const Offset(160, 32),
          strokeP(op(kWhite, .5), 1.4, cap: StrokeCap.round),
        );
        canvas.save();
        canvas.translate(150, 52);
        canvas.drawPath(
          svgPath('M0 14C-9 4 -11 -1 -11 -5A11 11 0 0 1 11 -5C11 -1 9 4 0 14Z'),
          fillP(kWhite),
        );
        canvas.drawCircle(const Offset(0, -5), 4.4, fillP(p));
        canvas.restore();
        // the rows
        for (var i = 0; i < 3; i++) {
          final y = 80.0 + i * 38;
          final k = sp(q, _at[i][0], _at[i][1]);
          canvas.drawRRect(
            rrect(98, y, 104, 33, 6),
            fillP(const Color(0xFF121418)),
          );
          final ar = i == _best && bad == null ? done : 0.0;
          if (ar > 0) {
            canvas.drawRRect(
              rrect(98, y, 104, 33, 6),
              strokeP(op(_green, ar), 2),
            );
          }
          canvas.drawRRect(rrect(102, y + 4, 24, 25, 5), fillP(_chips[i]));
          canvas.save();
          canvas.translate(114, y + 16.5);
          canvas.scale(1.15);
          _icon(canvas, i);
          canvas.restore();
          const xs = [132.0, 152.0, 167.0];
          for (var j = 0; j < 3; j++) {
            final n = _rows[i][j];
            int? shown;
            Color col;
            if (bad != null && !off) {
              col = red;
            } else if (off) {
              col = const Color(0x2EFFFFFF);
            } else if (k <= 0) {
              col = _amber;
            } else {
              final settle = sp(k, .3 + j * .2, .5 + j * .2);
              shown = settle >= 1
                  ? n
                  : (n + ((1 - settle) * 23 + j * 3).floor()) % 10;
              col = i == _best && done > .4 && bad == null ? _green : _amber;
            }
            _digit(canvas, xs[j], y + 5, shown, col);
          }
          canvas.drawCircle(
            Offset(149, y + 27),
            1.7,
            fillP(k > .3 && bad == null ? _amber : _offC),
          );
          if (ar > 0) {
            canvas.save();
            canvas.translate(0, fx(-6 * (1 - outC(ar)), 2));
            canvas.drawPath(
              svgPath(
                'M190 ${_n(y + 9)}V${_n(y + 23)}M185 ${_n(y + 18)}L190 ${_n(y + 24)}L195 ${_n(y + 18)}',
              ),
              strokeP(
                op(_green, ar),
                2.6,
                cap: StrokeCap.round,
                join: StrokeJoin.round,
              ),
            );
            canvas.restore();
          }
        }
        canvas.drawLine(
          const Offset(98, 192),
          const Offset(202, 192),
          strokeP(op(kWhite, .08), 1),
        );
        // the pin: hovers while it sends, lands on the cheapest row when you are in
        final hover = bad != null ? 0.0 : sp(q, .86, .9),
            land = bad != null ? 0.0 : outC(done);
        final py =
            lerp(64, 128, land) -
            6 * (1 - land) * (still ? 0 : math.sin(t * 3) * .5 + .5);
        final pinO = math.max(hover, land);
        if (pinO > 0) {
          layer(canvas, pinO, () {
            canvas.drawOval(ell(218, 130, 7, 2), fillP(op(kBlack, .3 * land)));
            canvas.save();
            canvas.translate(218, fx(py - 16 * (1 - hover), 1));
            canvas.scale(fx(.8 + .2 * back(pinO), 3));
            canvas.drawPath(
              svgPath(_pinD),
              Paint()
                ..shader = bbRadial(
                  dBounds(_pinD),
                  .35,
                  .3,
                  .8,
                  [cmix(p, .55, kWhite), cmix(p, .8, kBlack)],
                  const [0, 1],
                ),
            );
            canvas.drawPath(svgPath(_pinD), strokeP(kWhite, 2));
            canvas.drawCircle(const Offset(0, -20), 4.4, fillP(kWhite));
            canvas.restore();
          });
        }
        canvas.restore();
      },
    );
    popPill(canvas, 150, 12, 'Best price', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(
        canvas,
        150,
        12,
        bad,
        c,
        e: f.errKind == null ? 1 : runOf(f.err, errorMs, 260),
      );
    }
  }

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}
