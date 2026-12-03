import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'jkit.dart';

/// heroes/motifs/jobs-2.js `jobs-orgchart`: a team's org chart. Only the lead is there on the
/// welcome; the lines draw down and the team appears card by card, leaving one dashed seat open.
/// Sending, a candidate hovers over the seat. You're in: they drop in, the seat rings green, the
/// line to it lights in the brand colour and "Hired" pops. An error lifts them away and the seat
/// flashes red; offline the chart greys.
class JobsOrgchartHero extends AuVectorHero {
  const JobsOrgchartHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The seat's jolt (360 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 360;

  static const _n = [
    (150.0, 48.0, 28.0),
    (58.0, 120.0, 23.0),
    (150.0, 120.0, 23.0),
    (242.0, 120.0, 23.0),
    (104.0, 192.0, 21.0),
  ];
  static const double sx = 196, sy = 192, sr = 21;
  static const _links = [(0, 1), (0, 2), (0, 3), (2, 4)];
  static const _at = [0.0, .3, .425, .6, .8];
  static const _tints = [
    Color(0xFF9EC5FF),
    Color(0xFFFFD59E),
    Color(0xFFC7B5FF),
    Color(0xFFA8E6CF),
    Color(0xFFFFB3A7),
    Color(0xFFCFE3FF),
  ];

  static Color _tint(int k) => cmix(_tints[k], .7, kWhite);

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
  static String _link((double, double, double) a, (double, double, double) b) =>
      'M${_num(a.$1)} ${_num(a.$2 + a.$3)}V${_num((a.$2 + b.$2) / 2)}H${_num(b.$1)}V${_num(b.$2 - b.$3)}';

  static Paint _sh(Rect b) => Paint()
    ..shader = svgRadial(
      b,
      const Offset(.5, .5),
      .5,
      [op(kBlack, .35), op(kBlack, 0)],
      const [0, 1],
    );

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = isStill(f);
    final pp = brandPaint(c);
    final done = sp(q, .93, 1), fail = bad != null && bad != 'offline';
    final shirts = [
      pp,
      const Color(0xFF3A4A63),
      const Color(0xFF6B4F8F),
      const Color(0xFF2F7D6B),
      const Color(0xFFB5653D),
      cmix(pp, .6, kWhite),
    ];
    final lineC = op(c.ink, .3);
    final jolt = joltOf(f, errorMs, 360);
    final js = jolt == null
        ? 1.0
        : waapi(
            jolt,
            const [0, .35, 1],
            const [
              [1],
              [1.18],
              [1],
            ],
          )[0];

    wire2(canvas, f, errorMs, 10, 'Hired', () {
      // the lines
      for (var i = 0; i < _links.length; i++) {
        final (a, b) = _links[i];
        final k = sp(q, _at[b] - .2, _at[b] - .06);
        if (k > 0) {
          canvas.drawPath(
            svgTrim(svgPath(_link(_n[a], _n[b])), k),
            strokeP(lineC, 2.4, cap: StrokeCap.round, join: StrokeJoin.round),
          );
        }
      }
      final seatD = _link(_n[2], (sx, sy, sr));
      final sl = sp(q, .7, .82);
      if (sl > 0) {
        canvas.drawPath(
          svgTrim(svgPath(seatD), sl),
          strokeP(lineC, 2.4, cap: StrokeCap.round, join: StrokeJoin.round),
        );
      }
      if (!fail && done > 0) {
        final x = fx(io(done), 3);
        final lit = svgTrim(svgPath(seatD), x);
        final paint = strokeP(
          pp,
          3,
          cap: StrokeCap.round,
          join: StrokeJoin.round,
        );
        if (x > 0) {
          canvas.drawPath(lit, paint);
        } else {
          canvas.drawCircle(const Offset(150, 143), 1.5, fillP(pp));
        }
      }
      // the glow
      final gl = fail ? 0.0 : done;
      if (gl > 0) {
        canvas.drawOval(
          ell(sx, sy, 40, 40),
          Paint()
            ..shader = svgRadial(
              ell(sx, sy, 40, 40),
              const Offset(.5, .5),
              .5,
              [op(c.ok, .45 * gl), op(c.ok, 0)],
              const [0, 1],
            ),
        );
      }
      // the open seat
      final seatO = sp(q, .74, .84);
      if (seatO > 0) {
        canvas.save();
        canvas.translate(sx, sy);
        canvas.scale(js);
        layer(canvas, seatO, () {
          canvas.drawCircle(Offset.zero, sr, fillP(op(c.ink, .06)));
          canvas.drawPath(
            dashPath(circlePath(0, 0, sr), const [4, 3.4]),
            strokeP(op(c.ink, .45), 2),
          );
          dp(
            canvas,
            'M-6 0H6M0 -6V6',
            strokeP(op(c.ink, .5), 2.4, cap: StrokeCap.round),
          );
        });
        canvas.restore();
      }
      final ringO = fail ? (q > .7 ? 1.0 : 0.0) : sp(done, .5, 1);
      if (ringO > 0) {
        canvas.drawCircle(
          const Offset(sx, sy),
          sr + 5,
          strokeP(op(fail ? c.error : c.ok, ringO), 3),
        );
      }
      // the placeholders
      for (var i = 0; i < 4; i++) {
        final n = _n[i + 1];
        final o = .9 * (1 - sp(q, _at[i + 1] - .12, _at[i + 1] - .06));
        if (o <= 0) continue;
        canvas.drawPath(
          dashPath(circlePath(n.$1, n.$2, n.$3), const [3, 3.4]),
          strokeP(op(op(c.ink, .28), o), 1.6),
        );
      }
      // the team
      for (var k = 0; k < _n.length; k++) {
        final (x, y, r) = _n[k];
        final p = k == 0 ? 1.0 : sp(q, _at[k] - .12, _at[k]);
        final o = math.min(1.0, p * 2);
        if (o <= 0) continue;
        canvas.save();
        canvas.translate(x, y);
        layer(canvas, o, () {
          canvas.scale(fx(.5 + .5 * back(p), 3));
          canvas.drawOval(
            ell(0, r + 4, r * .9, 4),
            _sh(ell(0, r + 4, r * .9, 4)),
          );
          face(canvas, k, r, shirts[k], _tint(k));
        });
        canvas.restore();
      }
      // the lead's star
      canvas.save();
      canvas.translate(_n[0].$1 + 18, _n[0].$2 - 18);
      canvas.drawCircle(Offset.zero, 7, fillP(const Color(0xFFFFC83D)));
      canvas.drawCircle(Offset.zero, 7, strokeP(kWhite, 1.6));
      dp(
        canvas,
        'M0 -3.6l1.1 2.2 2.4.3-1.8 1.7.5 2.4L0 1.9l-2.2 1.1.5-2.4-1.8-1.7 2.4-.3z',
        fillP(kWhite),
      );
      canvas.restore();
      // the candidate: hovers over the seat while it sends, drops in when you are in
      final hover = fail ? 0.0 : sp(q, .85, .9), land = fail ? 0.0 : outC(done);
      final bob = still ? 0.0 : math.sin(t * 2.6) * 2 * (1 - land);
      final yo = math.max(hover, land);
      if (yo > 0) {
        canvas.save();
        canvas.translate(sx, fx(sy - 48 * (1 - land) + bob, 1));
        layer(canvas, yo, () {
          if (land > 0) {
            canvas.drawOval(
              ell(0, sr + 7, 16, 3.4),
              _sh(ell(0, sr + 7, 16, 3.4))..color = op(kBlack, land),
            );
          }
          face(canvas, 5, sr, cmix(pp, .75, kBlack), _tint(5));
          final ck = sp(done, .6, 1);
          if (ck > 0) {
            canvas.save();
            canvas.translate(16, -16);
            canvas.scale(fx(.4 + .6 * back(ck), 3));
            layer(canvas, ck, () {
              canvas.drawCircle(Offset.zero, 7, fillP(c.ok));
              canvas.drawCircle(Offset.zero, 7, strokeP(kWhite, 1.6));
              dp(
                canvas,
                'M-3.2 0l2.2 2.2 4.2-4.4',
                strokeP(
                  onOf(c.ok),
                  1.8,
                  cap: StrokeCap.round,
                  join: StrokeJoin.round,
                ),
              );
            });
            canvas.restore();
          }
        });
        canvas.restore();
      }
    });
  }
}
