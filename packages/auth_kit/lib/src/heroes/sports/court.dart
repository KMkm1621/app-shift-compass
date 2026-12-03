import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import 'common.dart';

/// heroes/motifs/sports-2.js `sports-court`: a padel court at night seen from the stands, its
/// surface in the brand colour and four floodlights at the corners, all dark on the welcome. Each
/// field you fill switches on one more light and its pool spreads on the court; sending, a ball
/// bounces on the service line. You're in: the lines glow, the court is lit end to end and a "Court
/// booked" tag lights. An error trips the lights; offline the court greys.
class SportsCourtHero extends AuVectorHero {
  const SportsCourtHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The lights' trip (380 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 380;

  static const double near = 198, far = 92, net = 140;
  static double _l(double y) => lerp(92, 40, (y - far) / (near - far));
  static double _r(double y) => 300 - _l(y);
  static String _ln(double y) =>
      'M${_l(y).toStringAsFixed(1)} ${_n(y)}H${_r(y).toStringAsFixed(1)}';
  static String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  static const _poles = [
    (34.0, 204.0, 32.0),
    (266.0, 204.0, 32.0),
    (86.0, 94.0, 15.0),
    (214.0, 94.0, 15.0),
  ];
  static const _at = [.2, .425, .62, .85];
  static const _cream = Color(0xFFFFFBE6);

  static final Path _surf = Path()
    ..moveTo(_l(far), far)
    ..lineTo(_r(far), far)
    ..lineTo(_r(near), near)
    ..lineTo(_l(near), near)
    ..close();

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = brandPaint(c);
    final done = sp(q, .93, 1), fail = bad != null, off = bad == 'offline';
    final on = List.filled(4, 0.0);
    var n = 0.0;
    const order = [2, 3, 0, 1];
    for (var k = 0; k < 4; k++) {
      final o = fail ? 0.0 : sp(q, _at[k] - .1, _at[k]);
      n += o;
      on[order[k]] = o;
    }
    final darkO = .62 - .12 * n - (fail ? 0 : .14 * done);
    final lineO = .45 + .12 * n;
    final glow = !fail && done > .2;
    // the ball: bounces on the near service line while it sends, then sits by the net
    final hold = sp(q, .84, .9), b = still ? .5 : math.sin(t * 4.2).abs();
    final x = lerp(196, 120, done), y0 = lerp(176, 150, done);
    final y = y0 - (fail ? 0 : 22 * b * hold * (1 - done));
    final ballO = math.max(hold, done) * (fail ? .6 : 1);
    final jo = joltOf(f, errorMs, 380);
    final allO = jo == null
        ? 1.0
        : waapi(
            jo,
            const [0, .25, .5, 1],
            const [
              [1],
              [.5],
              [.9],
              [1],
            ],
          )[0];

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : allO,
      () {
        final sh = ell(150, 210, 146, 14);
        canvas.drawOval(sh, Paint()..shader = fade(sh, kBlack, .45));
        final apron = Path()
          ..moveTo(_l(far) - 16, far - 8)
          ..lineTo(_r(far) + 16, far - 8)
          ..lineTo(_r(near) + 26, near + 10)
          ..lineTo(_l(near) - 26, near + 10)
          ..close();
        canvas.drawPath(
          apron,
          Paint()
            ..shader = svgLinear(
              apron.getBounds(),
              Offset.zero,
              const Offset(0, 1),
              const [Color(0xFF2B3440), Color(0xFF3D4856)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          _surf,
          Paint()
            ..shader = svgLinear(
              _surf.getBounds(),
              Offset.zero,
              const Offset(0, 1),
              [cmix(p, .7, const Color(0xFF0B2A4A)), cmix(p, .85, kWhite)],
              const [0, 1],
            ),
        );
        canvas.drawPath(_surf, fillP(op(const Color(0xFF06101C), darkO)));
        // the pools of light, inside the court
        canvas.save();
        canvas.clipPath(_surf);
        for (var i = 0; i < 4; i++) {
          if (on[i] <= 0) continue;
          final (px, py, _) = _poles[i];
          final e = ell(
            tf(px + (150 - px) * .3, 1),
            tf(py + (145 - py) * .45, 1),
            96,
            42,
          );
          canvas.drawOval(e, Paint()..shader = fade(e, _cream, .55 * on[i]));
        }
        canvas.restore();
        // the lines (they glow when you are in)
        void lines() {
          final lp = strokeP(op(kWhite, lineO), 1.8, cap: StrokeCap.round);
          canvas.drawPath(_surf, lp);
          canvas.drawPath(svgPath('${_ln(112)}${_ln(176)}'), lp);
          canvas.drawPath(svgPath('M150 112V176'), lp);
        }

        if (glow) {
          dropShadow(canvas, lines, color: kWhite, sigma: tf(3 * done, 1));
        } else {
          lines();
        }
        // the back fence and the net
        canvas.drawPath(
          svgPath(
            'M${_n(_l(far) - 4)} ${_n(far)}V${_n(far - 26)}H${_n(_r(far) + 4)}V${_n(far)}',
          ),
          strokeP(op(const Color(0xFF9FB0C2), .35), 1.6),
        );
        canvas.drawPath(
          svgPath(
            'M${_n(_l(far) - 4)} ${_n(far - 26)}L${_n(_l(far) - 4)} ${_n(far)}M${_n(_r(far) + 4)} ${_n(far - 26)}V${_n(far)}',
          ),
          strokeP(op(const Color(0xFF9FB0C2), .5), 2),
        );
        final nl = _l(net) - 6, nw = _r(net) - _l(net) + 12;
        canvas.drawRect(
          Rect.fromLTWH(nl, net - 16, nw, 14),
          fillP(op(const Color(0xFFF4F6F8), .14)),
        );
        canvas.drawLine(
          Offset(nl, net - 2),
          Offset(nl, net - 18),
          strokeP(const Color(0xFFD6DDE5), 3, cap: StrokeCap.round),
        );
        canvas.drawLine(
          Offset(_r(net) + 6, net - 2),
          Offset(_r(net) + 6, net - 18),
          strokeP(const Color(0xFFD6DDE5), 3, cap: StrokeCap.round),
        );
        final mesh = strokeP(op(const Color(0xFFE9EEF3), .55), .6);
        for (var i = 0; i < 30; i++) {
          final mx = tf(nl + i * nw / 29, 1);
          canvas.drawLine(Offset(mx, net - 16), Offset(mx, net - 2), mesh);
        }
        canvas.drawLine(
          Offset(nl, net - 16),
          Offset(_r(net) + 6, net - 16),
          strokeP(kWhite, 2.6, cap: StrokeCap.round),
        );
        // the ball and its shadow
        final bo = .35 * math.max(hold, done);
        if (bo > 0) {
          canvas.drawOval(
            ell(tf(x, 1), tf(y0 + 4, 1), 5, 1.8),
            fillP(op(kBlack, bo)),
          );
        }
        layer(canvas, ballO, () {
          canvas.save();
          canvas.translate(tf(x, 1), tf(y, 1));
          canvas.drawCircle(
            Offset.zero,
            5,
            Paint()
              ..shader = svgRadial(
                const Rect.fromLTRB(-5, -5, 5, 5),
                const Offset(.35, .3),
                .8,
                const [Color(0xFFF4FF9A), Color(0xFFD4E73A), Color(0xFF9FAE1E)],
                const [0, .7, 1],
              ),
          );
          canvas.drawPath(
            svgPath('M-3.6 -3.2Q0 0 -3.4 3.4M3.6 -3.2Q0 0 3.4 3.4'),
            strokeP(op(kWhite, .8), .9),
          );
          canvas.restore();
        });
        // the floodlights
        for (var i = 0; i < 4; i++) {
          final (px, py, h) = _poles[i];
          final big = i < 2, top = py - h * 4.2;
          canvas.drawLine(
            Offset(px, py),
            Offset(px, top),
            strokeP(
              const Color(0xFF5D6774),
              big ? 3.4 : 2.4,
              cap: StrokeCap.round,
            ),
          );
          if (on[i] > 0) {
            final cone = Path()
              ..moveTo(px - 9, top + 4)
              ..lineTo(px + 9, top + 4)
              ..lineTo(px + (150 - px) * .5 + 40, py + (140 - py) * .5)
              ..lineTo(px + (150 - px) * .5 - 40, py + (140 - py) * .5)
              ..close();
            final o = on[i] * .9;
            canvas.drawPath(
              cone,
              Paint()
                ..shader = svgLinear(
                  cone.getBounds(),
                  Offset.zero,
                  const Offset(0, 1),
                  [
                    _cream.withValues(alpha: .45 * o),
                    _cream.withValues(alpha: 0),
                  ],
                  const [0, 1],
                ),
            );
          }
          final hw = big ? 11.0 : 8.0;
          canvas.drawRRect(
            rrect(px - hw, top - 5, big ? 22 : 16, big ? 9 : 7, 2),
            fillP(const Color(0xFF39414C)),
          );
          final lw = big ? 9.0 : 6.5;
          canvas.drawRRect(
            rrect(
              px - lw,
              top + (big ? 1 : .6),
              big ? 18 : 13,
              big ? 3 : 2.4,
              1,
            ),
            fillP(on[i] > .5 ? _cream : const Color(0xFF59626E)),
          );
        }
      },
    );
    popPill(canvas, 150, 12, 'Court booked', c.ok, bad != null ? 0 : done);
    if (bad != null) errPill(canvas, 150, 12, bad, c, e: errIn(f, errorMs));
  }
}
