import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/entertainment-2.js `entertainment-lanterns`: a cherry branch across a cloudy night
/// sky with paper lanterns in the brand colour. Each step lights the next lantern; sending, the
/// clouds begin to part; you're in: the full moon comes out, the lanterns sway and petals drift
/// ("Now airing"). An error blows the lanterns out.
class EntertainmentLanternsHero extends AuVectorHero {
  const EntertainmentLanternsHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _l = [
    (78.0, 92.0, .9),
    (124.0, 112.0, 1.0),
    (172.0, 116.0, 1.05),
    (218.0, 100.0, .95),
  ];
  static const _at = [.15, .38, .6, .82];
  static const _blossoms = [
    (40.0, 56.0),
    (62.0, 46.0),
    (92.0, 26.0),
    (100.0, 50.0),
    (140.0, 66.0),
    (158.0, 74.0),
    (236.0, 104.0),
    (262.0, 82.0),
    (214.0, 88.0),
    (84.0, 44.0),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, e = f.err;
    final V = AuHex.color(entVivid(C));
    final stop = bad != null && bad != 'offline';
    final erring = stop && e < 1;
    final moving = f.t > 0, t = f.t;
    final done = stop ? 0.0 : esp(q, .93, 1);
    if (bad == 'offline') greyLayer(canvas, .7);

    blurEllipse(canvas, 150, 214, 116, 8, op(kBlack, .3), 5);

    const win = Rect.fromLTWH(20, 14, 260, 196);
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(win, const Radius.circular(26)));
    canvas.drawRect(
      win,
      Paint()
        ..shader = svgLinear(
          win,
          Offset.zero,
          const Offset(0, 1),
          [hx(0x0f1030), cmix(V, .22, hx(0x241a48))],
          const [0, 1],
        ),
    );
    for (var i = 0; i < 22; i++) {
      final o = moving ? .35 + .35 * math.sin(t * 2 + i) : .6;
      canvas.drawCircle(
        Offset(28.0 + ((i * 61) % 248), 20.0 + ((i * 37) % 120)),
        .6 + (i % 3) * .4,
        fillP(op(kWhite, o)),
      );
    }
    final mg = .15 + .85 * esp(done, .3, .8);
    canvas.drawCircle(
      const Offset(196, 62),
      60,
      Paint()
        ..shader = svgRadial(
          ell(196, 62, 60, 60),
          const Offset(.5, .5),
          .5,
          [
            op(hx(0xfff3c8), .5 * mg),
            op(hx(0xfff3c8), .5 * mg),
            op(hx(0xfff3c8), 0),
          ],
          const [0, .4, 1],
        ),
    );
    canvas.drawCircle(
      const Offset(196, 62),
      26,
      Paint()
        ..shader = svgRadial(
          ell(196, 62, 26, 26),
          const Offset(.4, .35),
          .7,
          [hx(0xfffbea), hx(0xf6e7b8), hx(0xe9d394)],
          const [0, .8, 1],
        ),
    );
    final cr = fillP(op(hx(0xe2cf98), .5));
    canvas.drawCircle(const Offset(188, 56), 4, cr);
    canvas.drawCircle(const Offset(204, 70), 3, cr);
    canvas.drawCircle(const Offset(200, 52), 2, cr);

    // the clouds part: a little while it sends, wide when you're in
    final part = .25 * esp(q, .86, .92) + .75 * eio(esp(done, 0, .6));
    void cloud(
      double tx,
      double ty,
      double s,
      double dx,
      double dy,
      String body,
      String rim,
      int fc,
      int sc,
    ) {
      canvas.save();
      canvas.translate(tx, ty);
      canvas.scale(s);
      canvas.translate(dx, dy);
      alphaLayer(canvas, 1 - .5 * part);
      const blur = MaskFilter.blur(BlurStyle.normal, 1.6);
      canvas.drawPath(svgPath(body), fillP(hx(fc))..maskFilter = blur);
      canvas.drawPath(svgPath(rim), strokeP(hx(sc), 3)..maskFilter = blur);
      canvas.restore();
      canvas.restore();
    }

    cloud(
      46,
      -18,
      1.15,
      -90 * part,
      6 * part,
      'M100 84q-6-18 14-20 6-14 24-8 12-10 26 0 18-2 18 14 14 6 4 16H104q-12 0-4-2z',
      'M120 70q10-6 20 0',
      0x3c3766,
      0x6a64a0,
    );
    cloud(
      -8,
      -26,
      1.1,
      110 * part,
      -4 * part,
      'M176 92q-8-16 10-20 4-14 22-10 10-10 24 2 18 0 16 14 12 8 0 16H180q-10 0-4-2z',
      'M196 74q12-6 22 0',
      0x453f72,
      0x736da8,
    );

    canvas.drawPath(
      svgPath('M14 170Q70 150 120 168T230 160T300 166V214H14Z'),
      fillP(cmix(V, .14, hx(0x1a1638))),
    );
    final dk = fillP(hx(0x0b0a1e));
    canvas.drawPath(
      svgPath('M196 214V176H206L192 166H252L238 176H248V214Z'),
      dk,
    );
    canvas.drawPath(
      svgPath('M186 166Q222 150 258 166L250 160Q222 148 194 160Z'),
      dk,
    );
    canvas.drawPath(svgPath('M206 160H238L228 150H216Z'), dk);
    canvas.drawRect(const Rect.fromLTWH(220, 138, 4, 12), dk);
    final lit = fillP(op(hx(0xffd98a), .85));
    canvas.drawRRect(rrect(210, 184, 6, 9, 1), lit);
    canvas.drawRRect(rrect(228, 184, 6, 9, 1), lit);
    canvas.drawPath(
      svgPath('M14 196Q60 186 108 196T214 192T300 198V214H14Z'),
      dk,
    );
    canvas.drawPath(
      svgPath('M20 60Q90 40 150 70Q200 92 290 80'),
      strokeP(hx(0x2b1a16), 6, cap: StrokeCap.round),
    );
    canvas.drawPath(
      svgPath('M60 52Q70 30 92 26M200 84Q212 102 240 104'),
      strokeP(hx(0x2b1a16), 3.4, cap: StrokeCap.round),
    );
    for (final (i, (x, y)) in _blossoms.indexed) {
      canvas.save();
      canvas.translate(x, y);
      final pf = fillP(hx(i % 3 != 0 ? 0xffc8d8 : 0xffb3c8));
      for (final a in const [0, 72, 144, 216, 288]) {
        canvas.save();
        canvas.rotate((a + i * 9) * math.pi / 180);
        canvas.drawOval(ell(0, -4, 3, 4.4), pf);
        canvas.restore();
      }
      canvas.drawCircle(Offset.zero, 1.6, fillP(hx(0xe8668a)));
      canvas.restore();
    }
    canvas.drawPath(
      svgPath('M30 72Q100 108 150 112T278 96'),
      strokeP(op(hx(0x1a1420), .8), 1.2),
    );

    // the lanterns
    final lo = [
      cmix(V, .35, hx(0x2a1630)),
      cmix(V, .45, hx(0x4a3050)),
      cmix(V, .3, hx(0x2a1630)),
    ];
    final lp = [
      cmix(V, .6, hx(0x3a1020)),
      cmix(V, .8, kWhite),
      cmix(V, .55, hx(0x3a1020)),
    ];
    final lg = cmix(V, .4, hx(0xffe2a8));
    final dark = fillP(hx(0x2a1d1a));
    for (final (i, (x, y, s)) in _l.indexed) {
      final k = stop ? 0.0 : esp(q, _at[i], _at[i] + .05);
      final flick = moving && k > 0 ? .9 + .1 * math.sin(t * 9 + i * 2) : 1.0;
      final sway = erring
          ? keyframes(
              subP(e, 420, 420),
              const [0, .3, .65, 1],
              const [0, 18, -7, 0],
            )
          : (moving ? 3 * math.sin(t * 1.3 + i) : 0) +
                9 *
                    math.sin(math.pi * 2 * esp(done, i * .05, .6 + i * .05)) *
                    (1 - esp(done, .4, 1));
      canvas.save();
      canvas.translate(x, y - 14);
      canvas.rotate(sway * math.pi / 180);
      canvas.translate(-x, -(y - 14));
      canvas.translate(x, y);
      canvas.scale(s * 1.2);
      final go = k * flick * (.8 + .2 * done);
      if (go > 0) {
        canvas.drawCircle(
          Offset.zero,
          34,
          Paint()
            ..shader = svgRadial(
              ell(0, 0, 34, 34),
              const Offset(.5, .5),
              .5,
              [op(lg, .9 * go), op(lg, 0)],
              const [0, 1],
            ),
        );
      }
      canvas.drawPath(svgPath('M0 -14V-8'), strokeP(hx(0x1a1420), 1.2));
      canvas.drawRRect(rrect(-7, -10, 14, 5, 1.5), dark);
      final lb = ell(0, 8, 15, 14);
      canvas.drawOval(
        lb,
        Paint()
          ..shader = svgLinear(
            lb,
            Offset.zero,
            const Offset(1, 0),
            k > .5 ? lp : lo,
            const [0, .45, 1],
          ),
      );
      canvas.drawPath(
        svgPath('M-7 -4Q-11 8 -7 21M7 -4Q11 8 7 21M0 -6V22'),
        strokeP(op(kBlack, .18), 1),
      );
      canvas.drawRRect(rrect(-7, 20, 14, 5, 1.5), dark);
      canvas.drawPath(
        svgPath('M-3 25v8M0 25v10M3 25v8'),
        strokeP(hx(0xe8b04b), 1.2),
      );
      canvas.restore();
    }
    // the petals
    final pa = esp(done, .3, .7);
    if (pa > 0) {
      for (var i = 0; i < 9; i++) {
        final k = ((moving ? t * .12 : 0) + i / 9 + done * .3) % 1;
        final o = pa * math.sin(math.pi * k);
        if (o <= 0) continue;
        canvas.save();
        canvas.translate(40 + i * 27 + 16 * math.sin(k * 7 + i), 30 + 170 * k);
        canvas.rotate((k * 360 + i * 40) * math.pi / 180);
        canvas.drawOval(ell(0, 0, 3, 1.8), fillP(op(hx(0xffc8d8), o)));
        canvas.restore();
      }
    }
    canvas.restore();
    canvas.drawRRect(
      RRect.fromRectAndRadius(win, const Radius.circular(26)),
      strokeP(op(kWhite, .12), 2),
    );

    tagOk(canvas, C, 'Now airing', 150, 14, esp(done, .4, 1));
    tagErr(canvas, C, bad, 150, 14, e, 420);
    if (bad == 'offline') canvas.restore();
  }
}
