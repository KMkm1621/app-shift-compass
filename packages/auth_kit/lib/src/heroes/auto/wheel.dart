import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'kit.dart';
import 'util.dart';

/// heroes/motifs/auto-2.js `auto-wheel`: a close-up of the front wheel under the arch of a car in
/// the brand colour, the brake caliper bright behind the spokes. Five wheel nuts sit loose. As the
/// form fills a socket wrench torques them in a star pattern, one click at a time, while the
/// tyre-pressure arc fills; sending, the wrench steps back. You're in: the wheel spins once and a
/// "Road ready" tag lights. An error leaves a nut loose and the arc red; offline the bay greys.
class AutoWheelHero extends AuVectorHero {
  const AutoWheelHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The nuts' jolt (340 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 340;

  static const double cx = 150, cy = 124;
  static const _order = [0, 2, 4, 1, 3];
  static const _at = [.2, .32, .425, .62, .85];

  static (double, double) _nutAt(int i) {
    final a = (-90 + 72 * i) * math.pi / 180;
    return (cx + 15 * math.cos(a), cy + 15 * math.sin(a));
  }

  static final List<String> _segs = [
    for (var i = 0; i < 14; i++)
      () {
        const r = 95.0;
        final a0 = (-200 + i * 15.7) * math.pi / 180,
            a1 = a0 + 12 * math.pi / 180;
        String f(double v) => v.toStringAsFixed(1);
        return 'M${f(cx + r * math.cos(a0))} ${f(cy + r * math.sin(a0))}A95 95 0 0 1 ${f(cx + r * math.cos(a1))} ${f(cy + r * math.sin(a1))}';
      }(),
  ];

  static final List<Offset> _bolts = [
    for (var i = 0; i < 16; i++)
      () {
        final a = i * 22.5 * math.pi / 180, r = 36.0 + (i % 2) * 7;
        return Offset(fx(cx + r * math.cos(a), 1), fx(cy + r * math.sin(a), 1));
      }(),
  ];

  static const _body =
      'M-6 120Q-6 98 14 92L48 84Q60 22 150 20Q240 22 252 84L286 92Q306 98 306 120V150H262Q262 50 150 48Q38 50 38 150H-6Z';
  static const _cal = 'M180 78Q212 94 212 124L196 124Q196 102 172 90Z';
  static const _spoke = 'M-5 -20L-9 -60Q0 -64 9 -60L5 -20Z';
  static const _spk = [Color(0xFFEEF1F4), Color(0xFFB8BEC7), Color(0xFF7C838D)];
  static const _spkStops = [0.0, .5, 1.0];
  static const _wr = [Color(0xFFF0F2F5), Color(0xFF9EA5AF), Color(0xFF5F656E)];
  static const _dim = Color(0x21FFFFFF); // rgba(255,255,255,.13)

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, still = f.t == 0;
    final t = q > .15 && q < .92 && bad == null ? f.t : 0.0; // idleWhen
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        fail = bad != null && !off,
        p = brandPaint(c);
    final jx = f.errKind != null && f.errKind != 'offline' && f.err < 1
        ? waapi(
            runOf(f.err, errorMs, 340),
            const [0, .3, .65, 1],
            const [
              [0],
              [3],
              [-2],
              [0],
            ],
          )[0]
        : null;
    final turn = fail ? 0.0 : fx(360 * io(done), 1);

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : 1,
      () {
        final shR = ell(cx, 212, 120, 12);
        canvas.drawOval(
          shR,
          Paint()
            ..shader = bbRadial(
              shR,
              .5,
              .5,
              .5,
              const [Color(0x8C000000), Color(0x00000000)],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath(_body),
          Paint()
            ..shader = bbLinear(
              dBounds(_body),
              0,
              0,
              0,
              1,
              [cmix(p, .65, kWhite), p, cmix(p, .62, kBlack)],
              const [0, .5, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M44 150Q46 56 150 54Q254 56 256 150Z'),
          fillP(const Color(0xFF121317)),
        );
        canvas.drawPath(
          svgPath('M44 150Q46 56 150 54Q254 56 256 150'),
          strokeP(op(kBlack, .4), 4),
        );
        canvas.drawPath(
          svgPath('M54 82Q76 30 150 26Q224 30 246 82'),
          strokeP(op(kWhite, .45), 2, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M-6 132H38M262 132H306'),
          strokeP(op(kBlack, .2), 1.4),
        );
        // the tyre-pressure arc
        final fill = jsRound(14 * sp(q, .12, .86));
        for (var i = 0; i < 14; i++) {
          final col = fail
              ? (i < fill ? c.error : _dim)
              : i < fill
              ? (done > .3 ? c.ok : c.hl)
              : _dim;
          canvas.drawPath(
            svgPath(_segs[i]),
            strokeP(col, 4.4, cap: StrokeCap.round),
          );
        }
        final ty = Rect.fromCircle(center: const Offset(cx, cy), radius: 86);
        canvas.drawCircle(
          const Offset(cx, cy),
          86,
          Paint()
            ..shader = bbRadial(
              ty,
              .5,
              .5,
              .5,
              const [Color(0xFF2A2B30), Color(0xFF1A1B1F), Color(0xFF101114)],
              const [.7, .9, 1],
            ),
        );
        canvas.drawPath(
          dashPath(circlePath(cx, cy, 84), const [3, 5]),
          strokeP(const Color(0xFF3A3C43), 1.2),
        );
        canvas.drawPath(
          svgPath('M80 78A84 84 0 0 1 140 41'),
          strokeP(op(kWhite, .14), 5, cap: StrokeCap.round),
        );
        canvas.drawCircle(
          const Offset(cx, cy),
          62,
          fillP(const Color(0xFF1D1E23)),
        );
        canvas.drawCircle(
          const Offset(cx, cy),
          50,
          Paint()
            ..shader = bbRadial(
              Rect.fromCircle(center: const Offset(cx, cy), radius: 50),
              .4,
              .35,
              .7,
              const [Color(0xFFD5D9DF), Color(0xFF8D939C), Color(0xFF7A6A62)],
              const [0, .7, 1],
            ),
        );
        for (final b in _bolts) {
          canvas.drawCircle(b, 1.8, fillP(const Color(0xFF5A5F67)));
        }
        canvas.drawPath(
          svgPath(_cal),
          Paint()
            ..shader = bbLinear(
              dBounds(_cal),
              0,
              0,
              1,
              1,
              [
                cmix(c.hl, .4, const Color(0xFFE2531F)),
                cmix(c.hl, .2, const Color(0xFF8F2A0B)),
              ],
              const [0, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M184 84Q204 96 206 114'),
          strokeP(op(kWhite, .45), 1.6, cap: StrokeCap.round),
        );
        // the rim turns once when you are in
        canvas.save();
        canvas.translate(cx, cy);
        canvas.rotate(turn * math.pi / 180);
        canvas.drawCircle(
          Offset.zero,
          62,
          strokeP(kBlack, 6)
            ..shader = bbLinear(
              Rect.fromCircle(center: Offset.zero, radius: 62),
              0,
              0,
              1,
              0,
              _spk,
              _spkStops,
            ),
        );
        for (final a in const [0, 72, 144, 216, 288]) {
          canvas.save();
          canvas.rotate(a * math.pi / 180);
          canvas.drawPath(
            svgPath(_spoke),
            Paint()
              ..shader = bbLinear(dBounds(_spoke), 0, 0, 1, 0, _spk, _spkStops),
          );
          canvas.drawLine(
            const Offset(-5, -20),
            const Offset(-9, -60),
            strokeP(op(kWhite, .55), 1),
          );
          canvas.restore();
        }
        canvas.drawCircle(
          Offset.zero,
          22,
          Paint()
            ..shader = bbRadial(
              Rect.fromCircle(center: Offset.zero, radius: 22),
              .38,
              .32,
              .8,
              const [Color(0xFFFFFFFF), Color(0xFFB9BFC8), Color(0xFF6F7680)],
              const [0, .6, 1],
            ),
        );
        canvas.drawCircle(Offset.zero, 22, strokeP(const Color(0xFF5F656E), 1));
        canvas.drawCircle(Offset.zero, 7, fillP(p));
        canvas.drawCircle(Offset.zero, 7, strokeP(op(kWhite, .6), 1));
        canvas.restore();
        // the nuts, torqued in a star pattern
        var cur = -1;
        canvas.save();
        if (jx != null) {
          canvas.translate(
            jx,
            0,
          ); // the CSS jolt replaces the group's rotate attribute while it runs
        } else {
          rotateAbout(canvas, turn, cx, cy);
        }
        for (var k = 0; k < 5; k++) {
          final n = _order[k];
          final tight = sp(q, _at[k] - .08, _at[k]),
              loose = fail && k == 4 ? 1.0 : 0.0;
          if (tight < 1 && cur < 0) cur = n;
          final (nx, ny) = _nutAt(n);
          canvas.save();
          canvas.translate(fx(nx, 1), fx(ny, 1));
          canvas.save();
          canvas.translate(loose * 3, loose * -2);
          canvas.rotate(fx(-60 * (1 - tight) + loose * 25, 1) * math.pi / 180);
          canvas.scale(fx(1.12 - .12 * tight, 3));
          final hex = svgPath('M-4.6 -2.6L0 -5.3L4.6 -2.6V2.6L0 5.3L-4.6 2.6Z');
          canvas.drawPath(hex, fillP(const Color(0xFFC9CED5)));
          canvas.drawPath(hex, strokeP(const Color(0xFF5F656E), .8));
          canvas.drawCircle(Offset.zero, 2, fillP(const Color(0xFF8D939C)));
          canvas.restore();
          final ck = sp(tight, .85, 1) * (1 - sp(q, _at[k] + .02, _at[k] + .1));
          final co = fail ? 0.0 : ck * .9;
          if (co > 0) {
            canvas.drawCircle(
              Offset.zero,
              6 + 6 * ck,
              strokeP(op(c.ok, co), 1.6),
            );
          }
          canvas.restore();
        }
        canvas.restore();
        // the wrench: on the nut being torqued, out of the way while it sends
        final away = sp(q, .86, .92), tgt = cur < 0 ? 4 : cur;
        final (nx, ny) = _nutAt(tgt);
        final wob = still || bad != null
            ? 0.0
            : math.sin(t * 10) * 1.5 * (1 - away);
        if (away < 1) {
          canvas.save();
          canvas.translate(fx(nx + 70 * away, 1), fx(ny + 70 * away, 1));
          canvas.rotate(fx(wob, 1) * math.pi / 180);
          layer(canvas, 1 - away, () {
            canvas.rotate(-38 * math.pi / 180);
            for (final r in [
              rrect(-6, -6, 12, 12, 3),
              rrect(-3.5, 4, 7, 52, 3),
            ]) {
              canvas.drawRRect(
                r,
                Paint()
                  ..shader = bbLinear(r.outerRect, 0, 0, 0, 1, _wr, _spkStops),
              );
            }
            canvas.drawRRect(rrect(-4.5, 40, 9, 40, 4.5), fillP(p));
            canvas.drawRRect(
              rrect(-4.5, 40, 3, 40, 1.5),
              fillP(op(kWhite, .35)),
            );
          });
          canvas.restore();
        }
      },
    );
    popPill(canvas, cx, 8, 'Road ready', c.ok, bad != null ? 0 : done);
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
  }
}
