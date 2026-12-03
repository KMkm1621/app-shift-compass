import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'kit.dart';
import 'util.dart';

/// heroes/motifs/auto.js `auto-ignition`: an instrument dial on a night stage. Welcome: the
/// warning lamps glow amber (the self-test). As the form fills the needle sweeps up, the ticks
/// behind it light in the brand colour and the lamps go out one by one. Sending, the needle holds
/// at the top, trembling. You're in: the needle settles back, the ring closes and a "Ready" tag
/// lights. An error drops the needle and lights the engine lamp in the error colour; offline the
/// whole dial goes dark.
class AutoIgnitionHero extends AuVectorHero {
  const AutoIgnitionHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The dial's jolt (420 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 420;

  static const double cx = 150, cy = 124, a0 = 135, sw = 270;
  static const amber = Color(0xFFF5A524), offC = Color(0xFF323844);

  static double _rad(double d) => d * math.pi / 180;
  static (double, double) _pt(double a, double r) =>
      (cx + r * math.cos(_rad(a)), cy + r * math.sin(_rad(a)));

  // the 28 ticks: (f, x1, y1, x2, y2, width), each number as the JS prints it (toFixed)
  static final List<(double, double, double, double, double, double)> _ticks = [
    for (var i = 0; i < 28; i++)
      () {
        final a = a0 + i * 10, big = i % 3 == 0;
        final (x1, y1) = _pt(a, 80);
        final (x2, y2) = _pt(a, big ? 67 : 73);
        return (
          fx(i / 27, 3),
          fx(x1, 1),
          fx(y1, 1),
          fx(x2, 1),
          fx(y2, 1),
          big ? 2.6 : 1.3,
        );
      }(),
  ];

  static final String _arc = () {
    final (ax, ay) = _pt(a0, 86);
    final (bx, by) = _pt(a0 + sw, 86);
    return 'M${ax.toStringAsFixed(1)} ${ay.toStringAsFixed(1)}A86 86 0 1 1 ${bx.toStringAsFixed(1)} ${by.toStringAsFixed(1)}';
  }();

  static const _needle =
      'M150 120.4L228 123.3L230 124L228 124.7L150 127.6L134 126L134 122Z';
  static const _lampOff = [.3, .44, .58, .72];

  static void _lamp(Canvas canvas, int i, Color col) {
    switch (i) {
      case 0:
        canvas.drawRRect(rrect(-7, -4, 14, 9, 1.6), strokeP(col, 1.8));
        canvas.drawPath(
          svgPath('M-4.5 -6h2.6M2 -6h2.6M-4.6 .5h3M3.2 -1v3M1.7 .5h3'),
          strokeP(col, 1.5, cap: StrokeCap.round),
        );
      case 1:
        canvas.drawCircle(const Offset(0, -5.5), 2.2, fillP(col));
        canvas.drawPath(
          svgPath(
            'M-4.6 6.5c0-5 2-8.2 4.6-8.2s4.6 3.2 4.6 8.2M-3.4 -1.6l7 7.4',
          ),
          strokeP(col, 1.8, cap: StrokeCap.round),
        );
      case 2:
        canvas.drawPath(
          svgPath('M-6.4 -4.6c-2.4 3-2.4 8 0 10.4h12.8c2.4-2.4 2.4-7.4 0-10.4'),
          strokeP(col, 1.8, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M0 -3.4v4.4'),
          strokeP(col, 1.9, cap: StrokeCap.round),
        );
        canvas.drawCircle(const Offset(0, 3.6), 1.1, fillP(col));
      default:
        canvas.drawPath(
          svgPath(
            'M-8 -1.5h2.4v-2.6h3.2v-1.6h5.4v1.6h2.6l2 2.4h1.4v5h-1.4l-2 2.2h-8.6l-2.6-2.4h-2.4z',
          ),
          strokeP(col, 1.7, join: StrokeJoin.round),
        );
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final done = sp(q, .93, 1), off = bad == 'offline';
    // the needle: rest → sweep with the form → full at sending → settles back when you are in
    var fl = q <= .1 ? .02 * sp(q, 0, .1) : .02 + .8 * io(sp(q, .14, .85));
    fl = lerp(fl, 1, sp(q, .85, .92));
    fl = lerp(fl, .3, io(done));
    if (bad != null) fl = 0;
    final tremble = !still && bad == null && q > .86 && q < .97
        ? math.sin(t * 38) * .5 + math.sin(t * 23) * .4
        : 0.0;
    final lit = bad != null ? 0.0 : math.max(fl, done);
    final arcCol = off
        ? c.muted
        : bad != null
        ? c.error
        : c.primary;
    final n = bad != null ? 0 : jsRound(8 * math.max(sp(q, .14, .85), done));
    final double haloO =
        (bad != null ? 0 : .22 * done) +
        (still ? 0 : .02 * math.sin(t * 2) * done);
    final jolt = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            f.err,
            const [0, .3, .65, 1],
            const [
              [0, 0, 0],
              [-5, 2, -1.2],
              [3, 0, .6],
              [0, 0, 0],
            ],
          )
        : const [0.0, 0.0, 0.0];

    filtered(canvas, sat: off ? .15 : null, bright: off ? .8 : 1, () {
      // the halo and the shadow under the dial
      if (haloO > 0) {
        canvas.drawCircle(
          const Offset(cx, cy),
          104,
          fillP(op(c.primary, haloO))..maskFilter = blurM(9),
        );
      }
      clipped(canvas, filterRegion(ell(cx, 219, 84, 8), .3), () {
        canvas.drawOval(
          ell(cx, 219, 84, 8),
          fillP(op(kBlack, .28))..maskFilter = blurM(3.2),
        );
      });
      // the dial
      canvas.save();
      canvas.translate(jolt[0], jolt[1]);
      canvas.rotate(jolt[2] * math.pi / 180);
      canvas.drawCircle(
        const Offset(cx, cy + 3),
        97,
        fillP(op(kBlack, .35))..maskFilter = blurM(3.2),
      );
      final bz = Rect.fromCircle(center: const Offset(cx, cy), radius: 97);
      canvas.drawCircle(
        const Offset(cx, cy),
        97,
        Paint()
          ..shader = bbLinear(
            bz,
            0,
            0,
            1,
            1,
            const [
              Color(0xFFF7F9FB),
              Color(0xFFA9B1BC),
              Color(0xFFEEF1F4),
              Color(0xFF5D6572),
            ],
            const [0, .35, .6, 1],
          ),
      );
      canvas.drawCircle(
        const Offset(cx, cy),
        91,
        fillP(const Color(0xFF2B313A)),
      );
      canvas.drawCircle(
        const Offset(cx, cy),
        89,
        Paint()
          ..shader = bbRadial(
            Rect.fromCircle(center: const Offset(cx, cy), radius: 89),
            .42,
            .36,
            .75,
            const [Color(0xFF2A303B), Color(0xFF151920), Color(0xFF0A0C10)],
            const [0, .7, 1],
          ),
      );
      for (final (tf, x1, y1, x2, y2, w) in _ticks) {
        final on = bad == null && tf <= lit + .001;
        canvas.drawLine(
          Offset(x1, y1),
          Offset(x2, y2),
          strokeP(
            on ? c.primary : op(const Color(0xFF8A93A1), .75),
            w,
            cap: StrokeCap.round,
          ),
        );
      }
      final arc = svgPath(_arc), shown = svgTrim(arc, lit);
      clipped(canvas, filterRegion(dBounds(_arc), .3), () {
        canvas.drawPath(
          shown,
          strokeP(op(arcCol, .8), 7, cap: StrokeCap.round)
            ..maskFilter = blurM(3.2),
        );
      });
      canvas.drawPath(shown, strokeP(arcCol, 3, cap: StrokeCap.round));
      // the self-test: lamps on at the welcome, out one by one as the form fills
      for (var i = 0; i < 4; i++) {
        final isEngine = i == 3, warn = bad != null && !off && isEngine;
        final on = warn
            ? 1.0
            : off
            ? 0.0
            : (q < .02 ? 0.0 : 1 - sp(q, _lampOff[i] - .05, _lampOff[i]));
        final col = warn
            ? c.error
            : i == 1
            ? const Color(0xFFE5484D)
            : amber;
        final lc = on > .5 ? col : offC;
        canvas.save();
        canvas.translate(117 + i * 22, 160);
        canvas.scale(1.25);
        layer(canvas, .45 + .55 * on, () {
          if (on > .5) {
            dropShadow(canvas, () => _lamp(canvas, i, lc), color: col, r: 3);
          } else {
            _lamp(canvas, i, lc);
          }
        });
        canvas.restore();
      }
      canvas.drawRRect(
        rrect(120, 176, 60, 16, 4),
        fillP(const Color(0xFF07090C)),
      );
      canvas.drawRRect(
        rrect(120, 176, 60, 16, 4),
        strokeP(const Color(0xFF2C323C), 1),
      );
      // the range readout fills with the form
      for (var i = 0; i < 8; i++) {
        canvas.drawRRect(
          rrect(125 + i * 6.4, 180, 4.6, 8, 1.2),
          fillP(
            i < n ? (done > .5 ? c.ok : c.primary) : const Color(0xFF1C2129),
          ),
        );
      }
      // the needle
      canvas.save();
      rotateAbout(canvas, a0 + sw * fl + tremble, cx, cy);
      final np = svgPath(_needle);
      clipped(canvas, filterRegion(dBounds(_needle), .3), () {
        canvas.drawPath(np, fillP(op(c.primary, .7))..maskFilter = blurM(3.2));
      });
      canvas.drawPath(np, fillP(c.primary));
      canvas.drawLine(
        const Offset(cx + 4, cy - 1),
        const Offset(cx + 76, cy - .3),
        strokeP(op(kWhite, .55), .9, cap: StrokeCap.round),
      );
      canvas.restore();
      canvas.drawCircle(
        const Offset(cx, cy),
        11,
        Paint()
          ..shader = bbRadial(
            Rect.fromCircle(center: const Offset(cx, cy), radius: 11),
            .35,
            .3,
            .8,
            const [Color(0xFFFFFFFF), Color(0xFF9AA3AE), Color(0xFF4A515C)],
            const [0, .6, 1],
          ),
      );
      canvas.drawCircle(
        const Offset(cx, cy),
        6,
        fillP(const Color(0xFF1A1E25)),
      );
      canvas.drawCircle(
        const Offset(cx - 1.6, cy - 1.8),
        1.6,
        fillP(op(kWhite, .5)),
      );
      const gl = 'M66 114A84 84 0 0 1 190 50A96 96 0 0 0 66 114Z';
      canvas.drawPath(
        svgPath(gl),
        Paint()
          ..shader = bbLinear(
            dBounds(gl),
            0,
            0,
            0,
            1,
            const [Color(0x29FFFFFF), Color(0x00FFFFFF)],
            const [0, 1],
          ),
      );
      canvas.drawPath(
        svgPath('M80 74a88 88 0 0 1 60-36'),
        strokeP(op(kWhite, .22), 2.4, cap: StrokeCap.round),
      );
      canvas.restore();
      // the tags
      if (bad == null && done > 0) {
        final b = back(done);
        pillAt(
          canvas,
          cx,
          8,
          'Ready',
          c.ok,
          check: true,
          o: done,
          dy: (1 - b) * 8,
          s: .8 + .2 * b,
        );
      }
      if (bad != null) {
        errPill(
          canvas,
          cx,
          8,
          bad,
          c,
          e: f.errKind == null ? 1 : runOf(f.err, errorMs, 260),
        );
      }
    });
  }
}
