import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';
import 'util.dart';

/// heroes/motifs/pets.js `pets-cat`: a pet-care app. A grey tabby asleep in a round bed in the
/// brand colour, Zs drifting up. It wakes with the form (an ear twitches, the head lifts, the eyes
/// open, the far ear comes up); while it sends its pupils go wide; when you are in its eyes smile
/// and a heart pops with "Hi there". An error flattens its ears and narrows its eyes; offline it
/// goes back to sleep.
class PetsCatHero extends AuVectorHero {
  const PetsCatHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const fur = Color(0xFF737885),
      furD = Color(0xFF4F535E),
      furL = Color(0xFF9CA1AD),
      white = Color(0xFFF5F2EC),
      pink = Color(0xFFE89AA6),
      iris = Color(0xFFB9D66A);
  static const _bodyD =
      'M108 160C104 128 140 112 172 116c34 4 52 22 50 44-2 12-22 18-54 18-32 0-56-4-60-18z';
  static const _tailD = 'M218 162c16 16-2 30-38 30-30 0-50-2-62-8';

  static (double, double) _jolt(double e) => (
    kf(const [0, 4, -2, 0], e, offs: const [0, .25, .6, 1]),
    kf(const [0, -3, 1, 0], e, offs: const [0, .25, .6, 1]),
  );

  void _rot(Canvas cv, double deg, double cx, double cy) {
    cv.translate(cx, cy);
    cv.rotate(rad(deg));
    cv.translate(-cx, -cy);
  }

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final C = f.colors, t = f.t, bad = f.state, P = C.primary;
    const black = Color(0xFF000000), wh = Color(0xFFFFFFFF);
    final q = f.q, done = sp(q, .93, 1), err = bad != null && bad != 'offline';
    final asleep = bad == 'offline', moving = t > 0;
    if (asleep) filterLayer(cv, grayscaleM(1), .65);
    final qq = asleep ? .05 : q;
    final k1 = sp(qq, .22, .3),
        k2 = sp(qq, .37, .45),
        k3 = sp(qq, .52, .6),
        k4 = sp(qq, .67, .75),
        send = sp(qq, .86, .9);

    // glow
    if (done > 0) {
      final g = ell(150, 130, 150, 100);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(P, .35), a(P, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, done),
      );
    }
    // the shadow (its filter region clips the blur: x −20 % w 140 %, y −20 % h 160 %)
    cv.save();
    cv.clipRect(const Rect.fromLTWH(44 - 43.2, 198 - 4, 216 * 1.4, 20 * 1.6));
    cv.drawOval(
      ell(152, 208, 108, 10),
      fillP(a(black, .18))..maskFilter = blur(5),
    );
    cv.restore();
    // the bed
    final rim = ell(152, 168, 108, 38);
    cv.drawOval(
      rim,
      Paint()
        ..shader = svgLinear(
          rim,
          Offset.zero,
          const Offset(0, 1),
          [mixc(P, 70, wh), P, mixc(P, 70, black)],
          const [0, .5, 1],
        ),
    );
    final cu = ell(152, 164, 88, 25);
    cv.drawOval(
      cu,
      Paint()
        ..shader = svgRadial(
          cu,
          const Offset(.45, .35),
          .7,
          [mixc(P, 25, wh), mixc(P, 45, wh)],
          const [0, 1],
        ),
    );
    cv.drawOval(ell(152, 168, 88, 22), fillP(a(black, .06)));

    // Zs while it sleeps
    final sleepy = 1 - k1;
    for (var i = 0; i < 3; i++) {
      final fz = moving ? (t * .28 + i / 3) % 1 : const [.15, .5, .85][i];
      final o = sleepy * math.sin(math.pi * fz);
      if (o <= 0) continue;
      cv.save();
      cv.translate(122 + fz * 22 + math.sin(fz * 6 + i) * 3, 112 - fz * 46);
      cv.scale(.8 + fz * .5);
      final w = 7 - i, h = 8 - i;
      cv.drawPath(
        svgPath('M0 0h${w}l-$w ${h}h$w'),
        roundP(a(C.muted, o), 2, joinRound: true),
      );
      cv.restore();
    }

    // the cat (an error jolts it)
    cv.save();
    if (jolting(f)) {
      final (jx, jy) = _jolt(f.err);
      cv.translate(jx, jy);
    }
    // body, breathing (scaleY about its bottom centre)
    cv.save();
    if (moving) {
      final s = 1 + .018 * math.sin(t * (sleepy > .5 ? 1.8 : 2.6));
      cv.translate(0, 178);
      cv.scale(1, s);
      cv.translate(0, -178);
    }
    final body = svgPath(_bodyD);
    cv.drawPath(
      body,
      Paint()
        ..shader = svgRadial(
          tightBounds(body),
          const Offset(.4, .25),
          .85,
          const [furL, fur, furD],
          const [0, .55, 1],
        ),
    );
    svgLite(
      cv,
      '<path d="M176 124c26 2 42 16 42 34" fill="none" stroke="#9ca1ad" stroke-width="3" stroke-linecap="round" opacity=".5"/>'
      '<g fill="none" stroke="#4f535e" stroke-width="3.4" stroke-linecap="round" opacity=".55"><path d="M150 118c4 8 4 14 2 20"/><path d="M166 116c5 8 6 15 4 22"/><path d="M182 119c5 7 7 14 6 21"/><path d="M198 126c4 6 6 12 6 18"/></g>'
      '<ellipse cx="198" cy="156" rx="24" ry="18" fill="#4f535e" opacity=".22"/>'
      '<ellipse cx="128" cy="166" rx="16" ry="11" fill="#f5f2ec"/>',
    );
    cv.restore();
    // the tail
    cv.drawPath(svgPath(_tailD), roundP(fur, 13));
    cv.save();
    cv.translate(0, -3);
    cv.drawPath(svgPath(_tailD), roundP(a(furL, .45), 3));
    cv.restore();
    final sway = moving && k4 > 0 ? math.sin(t * 2.4) * 8 : 0.0;
    cv.save();
    _rot(cv, -24 * k4 - 20 * done + sway, 134, 188);
    cv.drawPath(svgPath('M134 188c-6-1-12-2-16-4'), roundP(furD, 13));
    cv.restore();
    cv.drawOval(ell(104, 176, 11, 6.5), fillP(white));
    cv.drawOval(ell(124, 179, 11, 6.5), fillP(white));

    // the head
    cv.save();
    cv.translate(0, -7 * back(k2) - 2 * done);
    _rot(cv, 10 - 10 * eo(k2) - 5 * send * (1 - done), 116, 156);
    final twitch = moving && k1 > 0 && k4 < 1
        ? math.max(0.0, math.sin(t * 5)) * 4
        : 0.0;
    cv.save();
    _rot(cv, err ? -30 : -14 + 14 * back(k4), 88, 126);
    cv.drawPath(svgPath('M80 130l4-28 18 20z'), fillP(fur));
    cv.drawPath(svgPath('M84 126l2-16 10 11z'), fillP(pink));
    cv.restore();
    cv.save();
    _rot(cv, err ? 34 : 16 - 16 * back(k1) - twitch, 112, 126);
    cv.drawPath(svgPath('M104 122l14-22 6 30z'), fillP(fur));
    cv.drawPath(svgPath('M108 120l9-13 4 18z'), fillP(pink));
    cv.restore();
    final hd = ell(97, 146, 28, 24);
    cv.drawOval(
      hd,
      Paint()
        ..shader = svgRadial(
          hd,
          const Offset(.4, .3),
          .75,
          const [furL, fur, furD],
          const [0, .7, 1],
        ),
    );
    cv.drawPath(
      svgPath('M82 126c4 2 6 6 6 10M96 124v10M110 127c-3 3-4 6-4 10'),
      roundP(a(furD, .55), 2.4),
    );
    cv.drawOval(ell(96, 158, 13, 9), fillP(white));
    // the eyes
    final blink = moving && k4 >= 1 && done == 0 && (t % 4.2) < .14 ? .1 : 1.0;
    final open = err ? .35 : (.45 * k3 + .55 * k4) * blink * (1 - done);
    final joy = sp(done, .2, .5);
    for (final x in const [85.0, 107.0]) {
      cv.save();
      cv.translate(x, 144);
      if (open > .04) {
        cv.save();
        cv.scale(1, math.max(.02, open));
        cv.drawOval(ell(0, 0, 6, 5.2), fillP(iris));
        cv.drawOval(
          ell(0, 0, err ? 1 : 1.7 + 2.4 * send, 4.6),
          fillP(const Color(0xFF1D1F24)),
        );
        cv.drawCircle(const Offset(-2, -2), 1.3, fillP(wh));
        cv.drawOval(ell(0, 0, 6, 5.2), strokeP(furD, 1.2));
        cv.restore();
      }
      if (!(open > .04 || done > .2)) {
        cv.drawPath(
          svgPath('M-6 0q6 4.5 12 0'),
          roundP(const Color(0xFF2A2C33), 2),
        );
      }
      if (joy > 0) {
        cv.drawPath(
          svgPath('M-6 2q6-7 12 0'),
          roundP(a(const Color(0xFF2A2C33), joy), 2.2),
        );
      }
      cv.restore();
    }
    cv.drawPath(svgPath('M93 152.5h6l-3 3.5z'), fillP(pink));
    cv.drawPath(
      svgPath('M96 156v2.4M96 158.4q-3 3-5.6 1M96 158.4q3 3 5.6 1'),
      roundP(const Color(0xFF5A4A4C), 1.2),
    );
    cv.drawPath(
      svgPath('M84 157l-22-3M84 160l-21 3M108 157l22-4M108 160l21 2'),
      roundP(a(wh, .75), .9),
    );
    cv.restore(); // head
    cv.restore(); // cat

    // the heart
    final ho = sp(done, .3, .6);
    if (ho > 0) {
      cv.save();
      cv.translate(68, 104 - 18 * eo(sp(done, .3, 1)));
      cv.scale(.6 + .5 * back(sp(done, .3, .8)));
      groupAlpha(cv, ho);
      cv.drawPath(
        svgPath('M0 6C-10-1-12-8-7-12c3-2 6-1 7 2 1-3 4-4 7-2 5 4 3 11-7 18z'),
        fillP(mixc(P, 35, const Color(0xFFFF5A7A))),
      );
      cv.drawPath(svgPath('M-6-8c-2 1-2 3-1 4'), roundP(a(wh, .6), 1.6));
      cv.restore();
      cv.restore();
    }
    // the bed's front lip
    cv.drawPath(
      svgPath(
        'M44 170c4 22 50 36 108 36s104-14 108-36c-6 14-50 24-108 24S50 184 44 170z',
      ),
      fillP(a(mixc(P, 80, black), .35)),
    );
    okPill(cv, C, 'Hi there', 150, 22, done);
    errPill(cv, f, 150, 22, errorMs);
    if (asleep) cv.restore();
  }
}
