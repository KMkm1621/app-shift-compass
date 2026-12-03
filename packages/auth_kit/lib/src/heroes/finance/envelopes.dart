import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'util.dart';

/// heroes/motifs/finance.js `finance-envelopes`: three cash envelopes (home,
/// food, trips) tinted from the brand colour. A note slides into each as the
/// form fills (left .36, middle .58, right .78); while it sends the flaps start
/// to close; when you are in they fold shut one after another and a seal lands
/// ("On track"). An error lifts the notes back out; offline desaturates.
class FinanceEnvelopesHero extends AuVectorHero {
  const FinanceEnvelopesHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _icons = [
    'M-7 1V-6L0-12L7-6V1ZM-2 1V-4H2V1', // home
    'M-9-9H-6L-3 2H6L8-5H-5M-2 6a1.4 1.4 0 1 0 .1 0M5 6a1.4 1.4 0 1 0 .1 0', // basket
    'M-9 2L9-6M-3-1L-6-9L-2-9L4-4M0 0L-1 6L2 6L5-2', // trips
  ];

  // in draw order: left, right, middle (tint / icon index, x, rotation); they fill left → middle → right
  static const _envs = [(0, 90.0, -12.0), (2, 210.0, 12.0), (1, 150.0, 0.0)];
  static const _order = [0, 2, 1];
  static const _at = [.36, .78, .58];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, bad = f.state, t = f.t;
    final still = sceneStill(f);
    const base = Color(0xFFF4ECE0);
    final tint = [
      for (final a in const [92, 66, 42]) mix(P, a / 100, base),
    ];
    final s = bad != null ? 0.0 : sp(q, .97, 1);

    // fe-glow
    if (s > 0) {
      final r = ell(150, 130, 150, 100);
      canvas.drawOval(
        r,
        shaderP(
          rad(r, .5, .5, .5, [(0, so(C.accent, .2)), (1, so(C.accent, 0))]),
          s,
        ),
      );
    }

    // fe-all: desaturated offline; an error rocks it about (150, 206)
    canvas.save();
    if (erring(f)) {
      final rot = kf(f.err, const [(0, 0), (.3, -1.6), (.65, 1), (1, 0)]);
      rotateAbout(canvas, rot, 150, 206);
    }
    group(
      canvas,
      filter: bad == 'offline' ? CssFx.of([CssFx.saturate(.2)]) : null,
      () {
        canvas.drawOval(
          ell(150, 206, 118, 9),
          fillP(const Color(0xFF000000), .14),
        );
        for (final (k, (ti, x, rot)) in _envs.indexed) {
          final tn = tint[ti];
          final n = sp(q, _at[k] - .12, _at[k]);
          final bob = still ? 0.0 : math.sin(t * 1.6 + k * 1.3) * .8;
          final i = _order.indexOf(k);
          final close = bad != null
              ? 0.0
              : .35 * sp(q, .86, .9) +
                    .65 * io(sp(q, .92 + i * .02, .96 + i * .02));
          final lift = bad != null ? -16.0 : 22 * close;
          final ny = (1 - back(n)) * -80 + lift + bob * n * (1 - close);
          final na = (n * 3).clamp(0.0, 1.0) * (1 - sp(close, .55, .8));
          final sy = 1 - 2 * close;
          canvas.save();
          canvas.translate(x, 200);
          rotateAbout(canvas, rot, 0, 0);
          canvas.drawRRect(
            rrect(-37, -92, 74, 92, 4),
            fillP(mix(tn, .78, const Color(0xFF000000))),
          );
          // the flap: scaled about y −92 (open up → folded)
          final fsy = sy.clamp(0.0, double.infinity);
          if (fsy > 0) {
            canvas.save();
            scaleAbout(canvas, 1, fsy, 0, -92);
            canvas.drawPath(
              svgPath('M-37 -92L0 -128L37 -92Z'),
              fillP(mix(tn, .7, const Color(0xFFFFFFFF))),
            );
            canvas.restore();
          }
          // the note
          if (na > 0) {
            canvas.save();
            canvas.translate(0, ny);
            group(canvas, opacity: na, () => _note(canvas));
            canvas.restore();
          }
          canvas.drawPath(
            svgPath('M-37 -84L0 -60L37 -84V-4Q37 0 33 0H-33Q-37 0 -37 -4Z'),
            fillP(tn),
          );
          canvas.drawPath(
            svgPath('M-37 -84L0 -60L37 -84'),
            strokeP(const Color(0xFFFFFFFF), 1.2, a: .45),
          );
          canvas.drawPath(
            svgPath('M-37 -4L-6 -34M37 -4L6 -34'),
            strokeP(const Color(0xFF000000), 1.2, a: .06),
          );
          canvas.drawCircle(
            const Offset(0, -28),
            13,
            fillP(const Color(0xFFFFFFFF), .9),
          );
          canvas.save();
          canvas.translate(0, -27);
          canvas.drawPath(
            svgPath(_icons[ti]),
            strokeP(
              mix(tn, .55, const Color(0xFF000000)),
              1.8,
              cap: StrokeCap.round,
              join: StrokeJoin.round,
            ),
          );
          canvas.restore();
          // fe-shut: the closed flap (opacity 1 once folded past flat)
          if (sy < 0) {
            canvas.save();
            scaleAbout(canvas, 1, (-sy).clamp(.01, double.infinity), 0, -92);
            canvas.drawPath(
              svgPath('M-37 -92L0 -56L37 -92Z'),
              fillP(mix(tn, .88, const Color(0xFF000000))),
            );
            canvas.drawPath(
              svgPath('M-37 -92L0 -56L37 -92'),
              strokeP(const Color(0xFFFFFFFF), 1, a: .35),
            );
            canvas.restore();
          }
          canvas.restore();
        }
        // fe-seal
        final sa = (s * 3).clamp(0.0, 1.0);
        if (sa > 0) {
          canvas.save();
          canvas.translate(150, 146);
          final sc = .4 + .6 * back(s);
          canvas.scale(sc);
          rotateAbout(canvas, -30 * (1 - s), 0, 0);
          group(canvas, opacity: sa, () {
            canvas.drawCircle(Offset.zero, 12, fillP(C.ok));
            canvas.drawPath(
              svgDash(svgCircle(0, 0, 12), const [2, 2.4]),
              strokeP(const Color(0xFFFFFFFF), 1.4, a: .5),
            );
            canvas.drawPath(
              svgPath('M-5 0l3.5 3.5 7-7'),
              strokeP(
                const Color(0xFFFFFFFF),
                2.6,
                cap: StrokeCap.round,
                join: StrokeJoin.round,
              ),
            );
          });
          canvas.restore();
        }
      },
    );
    canvas.restore();

    // fe-ok
    final ko = bad != null ? 0.0 : sp(q, .96, 1);
    if (ko > 0) {
      canvas.save();
      canvas.translate(150, 36 + 8 * (1 - back(sp(q, .96, 1))));
      scenePill(canvas, 'On track', fill: C.ok, check: true, alpha: ko);
      canvas.restore();
    }
    // fe-err
    if (bad != null) {
      var a = 1.0, y = 36.0;
      if (erring(f)) {
        final e = sub(f, 260, errorMs);
        a = kf(e, const [(0, 0), (1, 1)]);
        y = kf(e, const [(0, 28), (1, 36)]);
      }
      canvas.save();
      canvas.translate(150, y);
      scenePill(
        canvas,
        sceneWord(bad),
        fill: bad == 'offline' ? C.muted : C.error,
        alpha: a,
      );
      canvas.restore();
    }
  }

  static void _note(Canvas canvas) {
    canvas.save();
    canvas.translate(0, -88);
    canvas.drawRRect(
      rrect(-30, -17, 60, 34, 2),
      fillP(const Color(0xFFDCEBD3)),
    );
    canvas.drawRRect(
      rrect(-27, -14, 54, 28, 1.5),
      strokeP(const Color(0xFF9CBF8F), 1),
    );
    canvas.drawOval(ell(0, 0, 9, 10), fillP(const Color(0xFFC3DCB6)));
    canvas.drawOval(ell(0, -2, 4, 4.5), fillP(const Color(0xFFA6C897)));
    canvas.drawPath(
      svgPath('M-22 -8h7M15 8h7'),
      strokeP(const Color(0xFF8FB582), 2, cap: StrokeCap.round),
    );
    canvas.restore();
  }
}
