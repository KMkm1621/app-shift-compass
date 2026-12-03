import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/sports-2.js `sports-col`: a mountain pass at morning, a switchback road climbing
/// the front peak to a flag at the top. A rider sets off from the valley on the welcome and climbs
/// bend by bend as you fill the form, the road behind turning the brand colour; sending, they dance
/// on the pedals on the last ramp. You're in: they crest the col, the sun comes up behind it, the
/// flag flies and a "Summit" tag lights. An error stops the rider on the bend; offline the hills
/// grey.
class SportsColHero extends AuVectorHero {
  const SportsColHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The rider's jolt (320 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 320;

  static const _road =
      'M40 206C90 206 150 200 196 192C232 186 236 176 196 172C150 166 104 164 104 154C104 144 150 146 190 138C222 132 222 122 186 120C156 118 130 116 132 106C134 96 162 92 166 74';
  static const _m1 =
      'M-6 206L50 112L86 140L128 84L156 110L196 62L236 108L270 86L306 140V206Z';
  static const _m2 = 'M0 210L66 160L104 168L166 72L238 158L264 146L304 210Z';
  static const _m2s = 'M166 72L238 158L264 146L304 210H190Z';
  static const _trees = [
    (60.0, 190.0),
    (252.0, 186.0),
    (84.0, 172.0),
    (244.0, 170.0),
    (78.0, 150.0),
  ];

  static ui.PathMetric? _metric;
  static ui.PathMetric get _rm =>
      _metric ??= svgPath(_road).computeMetrics().first;

  /// `at(k)`: the point k of the way along the road and the heading (degrees) 2 units on.
  static (double, double, double) _at(double k) {
    final m = _rm, len = m.length;
    final a = m.getTangentForOffset(k * len)!.position;
    final b = m.getTangentForOffset(math.min(len, k * len + 2))!.position;
    return (a.dx, a.dy, math.atan2(b.dy - a.dy, b.dx - a.dx) * 180 / math.pi);
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = brandPaint(c);
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        fail = bad != null && !off;
    var k = .02 + .86 * io(sp(q, .12, .86)) + .04 * sp(q, .86, .9);
    k = math.min(1, k + .08 * (fail ? 0 : io(done)));
    final (x, y, a) = _at(k);
    final dance = still || fail
        ? 0.0
        : math.sin(t * 9) * 1.2 * sp(q, .84, .9) * (1 - done);
    final back = a > 90 || a < -90;
    final ang = (back ? 180 + a : a).clamp(-40.0, 40.0);
    final flip = back ? -1.0 : 1.0;
    final sunO = fail ? .2 : .35 + .65 * done;
    final sunY = tf(86 - 26 * outC(fail ? 0 : done), 1);
    final w = still ? 0.0 : math.sin(t * 4), fly = fail ? .3 : .4 + .6 * done;
    final jo = joltOf(f, errorMs, 320);
    final jx = jo == null
        ? null
        : waapi(
            jo,
            const [0, .3, .65, 1],
            const [
              [0],
              [-3],
              [2],
              [0],
            ],
          )[0];

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : 1,
      () {
        final sh = ell(150, 212, 146, 10);
        canvas.drawOval(sh, Paint()..shader = fade(sh, kBlack, .4));
        final sun = Rect.fromCircle(center: Offset(166, sunY), radius: 40);
        canvas.drawOval(
          sun,
          Paint()
            ..shader = svgRadial(
              sun,
              const Offset(.5, .5),
              .5,
              [
                const Color(0xFFFFF3C4).withValues(alpha: sunO),
                const Color(0xFFFFD36A).withValues(alpha: sunO),
                const Color(0xFFFFB347).withValues(alpha: 0),
              ],
              const [0, .5, 1],
            ),
        );
        canvas.drawPath(
          svgPath(_m1),
          Paint()
            ..shader = bbLinear(
              dBounds(_m1),
              0,
              0,
              0,
              1,
              const [Color(0xFFC9D6E6), Color(0xFF93A7BE)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M196 62L184 78L192 76L200 84L206 74L214 82Z'),
          fillP(op(kWhite, .9)),
        );
        canvas.drawPath(
          svgPath('M128 84L120 96L128 94L134 100Z'),
          fillP(op(kWhite, .85)),
        );
        canvas.drawPath(
          svgPath(_m2),
          Paint()
            ..shader = bbLinear(
              dBounds(_m2),
              0,
              0,
              1,
              1,
              const [Color(0xFF8FBF73), Color(0xFF5D9A4F), Color(0xFF3F7840)],
              const [0, .6, 1],
            ),
        );
        canvas.drawPath(
          svgPath(_m2s),
          Paint()
            ..shader = bbLinear(
              dBounds(_m2s),
              1,
              0,
              0,
              1,
              const [Color(0x40000000), Color(0x00000000)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M166 72L152 92L160 90L166 98L172 88L180 94Z'),
          fillP(op(kWhite, .85)),
        );
        // the road, its centre dashes and the part already ridden
        final road = svgPath(_road);
        canvas.drawPath(
          road,
          strokeP(
            const Color(0xFFE9E2D2),
            7,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        canvas.drawPath(
          dashPath(road, const [3, 4]),
          strokeP(op(kWhite, .7), 1),
        );
        canvas.drawPath(
          svgTrim(road, tf(k, 4)),
          strokeP(
            fail ? c.error : p,
            4.2,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        for (final (tx, ty) in _trees) {
          canvas.save();
          canvas.translate(tx, ty);
          canvas.drawPath(
            svgPath('M0 -14L6 0H-6Z'),
            fillP(const Color(0xFF2F6A3A)),
          );
          canvas.drawPath(
            svgPath('M0 -10L4.6 2H-4.6Z'),
            fillP(const Color(0xFF3F7C45)),
          );
          canvas.drawRect(
            const Rect.fromLTWH(-.8, 1, 1.6, 3),
            fillP(const Color(0xFF5B4632)),
          );
          canvas.restore();
        }
        // the flag at the col
        canvas.save();
        canvas.translate(166, 74);
        canvas.drawLine(
          Offset.zero,
          const Offset(0, -22),
          strokeP(const Color(0xFF3B3540), 1.6),
        );
        final fl = Path()
          ..moveTo(0, -22)
          ..quadraticBezierTo(
            tf(7 * fly, 1),
            tf(-24 + w, 1),
            tf(15 * fly, 1),
            tf(-20 + w * fly, 1),
          )
          ..quadraticBezierTo(tf(7 * fly, 1), tf(-16 - w, 1), 0, -14)
          ..close();
        canvas.drawPath(fl, fillP(p));
        canvas.restore();
        // the rider
        canvas.save();
        canvas.translate(tf(x, 1), tf(y - 6, 1));
        canvas.rotate(tf(ang * flip * .6, 1) * math.pi / 180);
        canvas.scale(tf(flip * 1.6, 2), 1.6);
        if (jx != null) {
          canvas.translate(jx, 0);
        } else {
          canvas.rotate(tf(dance, 1) * math.pi / 180);
        }
        const ink = Color(0xFF24252B);
        canvas.drawCircle(const Offset(-6, 0), 4.4, strokeP(ink, 1.5));
        canvas.drawCircle(const Offset(6, 0), 4.4, strokeP(ink, 1.5));
        canvas.drawPath(
          svgPath('M-6 0L-1 0L3 -6L-3 -6Z M3 -6L6 0M-3 -6L-4 -8'),
          strokeP(p, 1.5, join: StrokeJoin.round),
        );
        canvas.drawPath(
          svgPath('M-1 -10L2 -6L-1 0'),
          strokeP(ink, 1.6, cap: StrokeCap.round),
        );
        canvas.drawLine(
          const Offset(-2, -11),
          const Offset(3, -8),
          strokeP(p, 3.4, cap: StrokeCap.round),
        );
        canvas.drawCircle(
          const Offset(4.6, -10),
          2,
          fillP(const Color(0xFFF1C7A5)),
        );
        final helmet = svgPath('M3 -12a2.6 2.6 0 0 1 4 0');
        canvas.drawPath(helmet, fillP(kWhite));
        canvas.drawPath(helmet, strokeP(ink, .6));
        canvas.restore();
      },
    );
    popPill(canvas, 150, 12, 'Summit', c.ok, bad != null ? 0 : done);
    if (bad != null) errPill(canvas, 150, 12, bad, c, e: errIn(f, errorMs));
  }
}
