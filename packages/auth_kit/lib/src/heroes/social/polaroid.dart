import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/social.js `social-polaroid`: an instant camera in the brand
/// colour. The print slides out of its slot, still blank, as the form fills;
/// the flash LED charges while it sends; when you are in the flash fires and
/// the picture develops (a sunset over hills), "Nice shot" under the print.
/// An error stops the print part-way and dark, and the camera jolts.
class SocialPolaroidHero extends AuVectorHero {
  const SocialPolaroidHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = sceneStill(f);
    final e = bad != null
        ? math.min(.55, .82 * sp(q, .15, .85))
        : .82 * eo(sp(q, .15, .85)) + .18 * eo(sp(q, .86, .92));
    final dev = bad != null ? 0.0 : sp(q, .94, 1);
    final charge = sp(q, .86, .9) * (1 - sp(q, .93, .95));
    final off = bad == 'offline';

    group(
      canvas,
      filter: off
          ? CssFx.of([CssFx.saturate(.15), CssFx.brightness(.97)])
          : null,
      () {
        canvas.drawOval(ell(150, 222, 56, 5), fillP(_black, .12 * e));
        // the print, clipped by the slot
        canvas.save();
        canvas.clipRect(const Rect.fromLTWH(0, 114, 300, 130));
        canvas.translate(150, fx(2 + 112 * e, 2));
        canvas.drawRRect(rrect(-48, 0, 96, 112, 2), fillP(hx('#fbfaf6')));
        canvas.drawRRect(rrect(-48, 0, 96, 112, 2), strokeP(_black, 1, a: .08));
        canvas.drawRect(
          const Rect.fromLTWH(-40, 8, 80, 80),
          fillP(hx('#2f2b29')),
        );
        if (dev > 0) {
          group(canvas, opacity: dev, () {
            canvas.save();
            const img = Rect.fromLTWH(-40, 8, 80, 80);
            canvas.clipRect(img);
            canvas.drawRect(
              img,
              shaderP(
                lin(img, 0, 0, 0, 1, [
                  (0, mix(P, .45, hx('#6b7fd6'))),
                  (.6, hx('#f6a66b')),
                  (1, hx('#ffd59a')),
                ]),
              ),
            );
            canvas.drawCircle(const Offset(10, 56), 14, fillP(hx('#fff4d6')));
            canvas.drawPath(
              svgPath('M-40 64L-20 48L-4 60L14 42L40 62V88H-40Z'),
              fillP(mix(P, .55, hx('#3a2c4a'))),
            );
            canvas.drawPath(
              svgPath('M-40 74Q-10 60 20 70T40 70V88H-40Z'),
              fillP(mix(P, .75, hx('#1d1626'))),
            );
            canvas.drawPath(
              svgPath('M-22 30q3-3 6 0q3-3 6 0M2 24q2-2 4 0q2-2 4 0'),
              strokeP(hx('#3a2c4a'), 1.2, cap: StrokeCap.round),
            );
            canvas.restore();
          });
        }
        final fog = .55 * math.sin(math.pi * dev);
        if (fog > 0) {
          canvas.drawRect(
            const Rect.fromLTWH(-40, 8, 80, 80),
            fillP(hx('#e9e4dc'), fog),
          );
        }
        canvas.drawPath(svgPath('M-40 8h30l-30 30z'), fillP(_white, .08));
        canvas.restore();

        // the camera (an error jolts it about 150 75)
        canvas.save();
        if (erring(f)) {
          final p = sub(f, 380, 380);
          final tx = kf(p, const [(0, 0), (.3, -5), (.6, 4), (1, 0)]);
          final rot = kf(p, const [(0, 0), (.3, -1), (.6, 0), (1, 0)]);
          canvas.translate(150, 75);
          canvas.translate(tx, 0);
          canvas.rotate(rot * math.pi / 180);
          canvas.translate(-150, -75);
        }
        const body = Rect.fromLTWH(66, 30, 168, 90);
        canvas.drawRRect(
          rrectXY(66, 30, 168, 90, 18, 18),
          shaderP(
            lin(body, 0, 0, 0, 1, [
              (0, mix(P, .8, _white)),
              (.25, P),
              (1, mix(P, .72, _black)),
            ]),
          ),
        );
        canvas.drawRRect(rrectXY(66, 30, 168, 18, 16, 16), fillP(_white, .14));
        canvas.drawRRect(rrect(94, 110, 112, 6, 3), fillP(hx('#15161a')));
        canvas.drawRRect(rrect(84, 40, 34, 18, 4), fillP(hx('#e8ecf1')));
        canvas.drawPath(
          svgPath('M89 42v14M94 42v14M99 42v14M104 42v14M109 42v14M114 42v14'),
          strokeP(hx('#c3cad4'), 1.4),
        );
        canvas.drawRRect(rrect(198, 40, 20, 14, 3), fillP(hx('#15161a')));
        canvas.drawRRect(rrect(201, 42, 7, 5, 1), fillP(hx('#4a5a7a')));
        canvas.drawRRect(rrect(196, 22, 22, 10, 4), fillP(hx('#ece8e1')));
        canvas.drawRRect(rrect(196, 22, 22, 4, 2), fillP(_white));
        final led = bad != null
            ? C.error
            : charge > .2
            ? (still || math.sin(t * 10) > 0 ? hx('#ff5a4f') : hx('#7a2a2a'))
            : hx('#5a2a2a');
        canvas.drawCircle(const Offset(226, 64), 2.4, fillP(led));
        canvas.drawCircle(
          const Offset(150, 76),
          36,
          fillP(mix(P, .55, hx('#111111'))),
        );
        canvas.drawCircle(const Offset(150, 76), 31, fillP(hx('#23252b')));
        canvas.drawCircle(const Offset(150, 76), 26, strokeP(hx('#3d4048'), 3));
        final lens = Rect.fromCircle(center: const Offset(150, 76), radius: 21);
        canvas.drawCircle(
          const Offset(150, 76),
          21,
          shaderP(
            rad(lens, .38, .34, .7, [
              (0, hx('#4a5a7a')),
              (.45, hx('#1a2030')),
              (1, hx('#07090e')),
            ]),
          ),
        );
        canvas.drawCircle(
          Offset(fx(142 + (still ? 0 : math.sin(t * .7) * 2.5), 2), 68),
          5,
          fillP(_white, .55),
        );
        canvas.drawCircle(const Offset(158, 85), 2.2, fillP(hx('#9fb3ff'), .5));
        canvas.drawPath(
          svgPath('M72 50C70 70 72 96 82 112'),
          strokeP(_white, 3, cap: StrokeCap.round, a: .2),
        );
        canvas.restore();

        // the flash
        final fl = bad != null ? 0.0 : math.sin(math.pi * sp(q, .92, .97));
        if (fl > 0) {
          final r = ell(101, 49, 60, 50);
          canvas.drawOval(
            r,
            shaderP(
              rad(r, .5, .5, .5, [(0, so(_white, .95)), (1, so(_white, 0))]),
              fl,
            ),
          );
        }
      },
    );

    final okk = bad != null ? 0.0 : sp(q, .97, 1);
    if (okk > 0) {
      canvas.save();
      canvas.translate(150, fx(213 + 6 * (1 - back(okk)), 2));
      scenePill(canvas, 'Nice shot', fill: C.ok, check: true, alpha: okk);
      canvas.restore();
    }
    if (bad != null) {
      canvas.save();
      canvas.translate(150, fx(2 + 112 * e + 99, 2));
      scenePill(canvas, sceneWord(bad), fill: off ? C.muted : C.error);
      canvas.restore();
    }
  }
}
