import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/productivity.js `productivity-board`: three lanes (to do, doing, done) and your
/// card in the brand colour. Its progress bar fills as you fill the form; halfway it is carried to
/// Doing; while it sends it is lifted over the line; when you are in it drops into Done and a tick
/// seals it ("Shipped"). An error sends it back to Doing, flagged red; offline, the board greys.
class ProductivityBoardHero extends AuVectorHero {
  const ProductivityBoardHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  @override
  bool get idle => false;

  static const double _w = 78, _h = 42;
  static const _lx = [16.0, 111.0, 206.0], _sy = [50.0, 98.0, 146.0];
  static const _amber = Color(0xFFF0A020);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final dark = plainLum(C.hex['bg']!) < .4;
    final lane = cmix(C.ink, dark ? .08 : .05, C.bg);
    final card = dark ? cmix(C.ink, .15, C.bg) : kWhite;
    final bar = cmix(C.ink, dark ? .30 : .16, card);
    final edge = cmix(C.ink, dark ? .14 : .10, card);

    if (bad == 'offline') {
      canvas.saveLayer(
        null,
        Paint()..colorFilter = cssFilter(gray: 1, opacity: .75),
      );
    }
    // the shadow under the board (pbS: blur 5, region −30 % / 160 % × 190 %)
    blurred(
      canvas,
      ell(150, 214, 130, 7),
      5,
      (p) =>
          canvas.drawOval(ell(150, 214, 130, 7), p(al(kBlack, dark ? .3 : .1))),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.9,
    );

    for (final x in _lx) {
      canvas.drawRRect(rr(x - 4, 22, _w + 8, 186, 13), fillP(lane));
    }
    canvas.drawRRect(
      rr(_lx[2] - 4, 22, _w + 8, 186, 13),
      fillP(al(C.ok, .14 * sp(q, .95, 1))),
    );
    for (final (i, col) in [C.muted, _amber, C.ok].indexed) {
      canvas.save();
      canvas.translate(_lx[i] + 2, 34);
      canvas.drawCircle(const Offset(8, 0), 4, fillP(col));
      canvas.drawRRect(
        rr(17, -2.5, const [30.0, 26.0, 24.0][i], 5, 2.5),
        fillP(bar),
      );
      canvas.restore();
    }

    void cardAt(double x, double y, Color chip, double a, double b, Color av) {
      canvas.save();
      canvas.translate(x, y);
      canvas.drawRRect(rr(1, 3, _w, _h, 9), fillP(al(kBlack, dark ? .3 : .07)));
      canvas.drawRRect(rr(0, 0, _w, _h, 9), fillP(card));
      canvas.drawRRect(rr(0, 0, _w, _h, 9), strokeP(edge, 1));
      canvas.drawRRect(rr(9, 9, 20, 5, 2.5), fillP(chip));
      canvas.drawRRect(rr(9, 19, a, 5, 2.5), fillP(bar));
      canvas.drawRRect(rr(9, 29, b, 5, 2.5), fillP(al(bar, .6)));
      canvas.drawCircle(const Offset(_w - 13, _h - 12), 6, fillP(av));
      canvas.drawCircle(
        const Offset(_w - 13, _h - 14),
        2.2,
        fillP(al(kWhite, .7)),
      );
      canvas.restore();
    }

    cardAt(
      _lx[0],
      lerp(_sy[1], _sy[0], io(sp(q, .48, .6))),
      C.hl,
      52,
      34,
      cmix(C.hl, .6, const Color(0xFF6B7280)),
    );
    cardAt(
      _lx[0],
      lerp(_sy[2], _sy[1], io(sp(q, .5, .62))),
      cmix(C.ink, .3, card),
      40,
      46,
      const Color(0xFF8A94A6),
    );
    cardAt(
      _lx[1],
      lerp(_sy[0], _sy[1], io(sp(q, .36, .48))),
      _amber,
      46,
      30,
      const Color(0xFFC58B5A),
    );
    cardAt(
      _lx[2],
      lerp(_sy[0], _sy[1], io(sp(q, .9, .96))),
      C.ok,
      50,
      28,
      const Color(0xFF7C8AA0),
    );
    cardAt(
      _lx[2],
      lerp(_sy[1], _sy[2], io(sp(q, .91, .97))),
      C.ok,
      38,
      44,
      const Color(0xFFB28A7A),
    );

    // your card: To do → Doing (carried in an arc), lifted over the line while it sends, into Done
    final stop = bad != null && bad != 'offline';
    final move = io(sp(q, .4, .54));
    final lift = stop ? 0.0 : sp(q, .86, .9),
        land = stop ? 0.0 : sp(q, .93, 1),
        drop = io(land);
    var x = lerp(_lx[0], _lx[1], move),
        y = _sy[0] - math.sin(math.pi * move) * 16;
    x = lerp(x, (_lx[1] + _lx[2]) / 2, lift * (1 - drop));
    y -= 12 * lift * (1 - drop);
    x = lerp(x, _lx[2], drop);
    y = lerp(y, _sy[0], drop) - math.sin(math.pi * drop) * 10 * (1 - lift);
    final air = math.max(math.sin(math.pi * move), lift * (1 - drop));
    final s = back(sp(q, .97, 1));
    final shY = 4 + 8 * air;

    canvas.save();
    canvas.translate(x, y);
    // .pb-me-in: rotate + scale about the centre of its fill-box (the shadow rect and the tick count)
    final bb = Rect.fromLTRB(
      0,
      s > 0 ? math.min(0, 2 - 9 * s) : 0,
      s > 0 ? math.max(_w, _w - 4 + 9 * s) : _w,
      math.max(_h, shY + _h),
    );
    var rot = air * 4, sc = 1 + .06 * air, tx = 0.0;
    if (stop && f.err < 1) {
      // pushed back: the card snaps into Doing and shakes once (the WAAPI run replaces the style)
      final v = waapi(
        f.err,
        const [0, .55, .8, 1],
        const [
          [40, 4],
          [-5, -1.5],
          [2, 0],
          [0, 0],
        ],
      );
      tx = v[0];
      rot = v[1];
      sc = 1;
    }
    canvas.translate(bb.center.dx, bb.center.dy);
    canvas.translate(tx, 0);
    canvas.rotate(rot * math.pi / 180);
    canvas.scale(sc);
    canvas.translate(-bb.center.dx, -bb.center.dy);

    final shR = rr(0, shY, _w, _h, 9);
    blurred(
      canvas,
      shR.outerRect,
      5,
      (p) => canvas.drawRRect(shR, p(al(kBlack, .12 + .3 * air))),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.9,
    );
    final me = rr(0, 0, _w, _h, 9);
    canvas.drawRRect(me, fillP(C.primary));
    canvas.drawRRect(
      me,
      Paint()
        ..shader = svgLinear(
          me.outerRect,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0x38FFFFFF), Color(0x00FFFFFF)],
          const [0, .5],
        ),
    );
    if (stop) canvas.drawRRect(me, strokeP(C.error, 2.5));
    final on = C.onPrimary;
    canvas.drawRRect(rr(9, 9, 22, 5, 2.5), fillP(al(on, .9)));
    canvas.drawRRect(rr(9, 19, 48, 5, 2.5), fillP(al(on, .5)));
    canvas.drawRRect(rr(9, 31, 44, 4, 2), fillP(al(on, .22)));
    final pw = 44 * sp(q, .12, .85);
    if (pw > 0) canvas.drawRRect(rr(9, 31, pw, 4, 2), fillP(on));
    canvas.drawCircle(const Offset(_w - 13, _h - 12), 7, fillP(al(on, .95)));
    canvas.drawCircle(
      const Offset(_w - 13, _h - 14),
      2.6,
      fillP(al(C.primary, .7)),
    );
    canvas.drawPath(
      svgPath('M${_w - 18} ${_h - 7.5} a5 3.6 0 0 1 10 0'),
      fillP(al(C.primary, .7)),
    );
    if (s > 0) {
      canvas.save();
      canvas.translate(_w - 4, 2);
      canvas.scale(s);
      group(canvas, math.min(1, s), () {
        canvas.drawCircle(Offset.zero, 9, fillP(C.ok));
        canvas.drawCircle(Offset.zero, 9, strokeP(card, 2));
        canvas.drawPath(
          svgPath('M-4 0l2.6 2.6 5-5'),
          strokeP(kWhite, 2, cap: StrokeCap.round, join: StrokeJoin.round),
        );
      });
      canvas.restore();
    }
    canvas.restore();

    // the cursor that carries it
    final co = math.min(1.0, air * 3);
    if (co > 0) {
      canvas.save();
      canvas.translate(x + _w - 22, y + _h - 14);
      final cur = svgPath(
        'M0 0 L0 17 L4.6 12.6 L7.8 19.6 L10.6 18.4 L7.4 11.6 L13.6 11.4 Z',
      );
      group(canvas, co, () {
        canvas.drawPath(cur, fillP(kWhite));
        canvas.drawPath(
          cur,
          strokeP(const Color(0xFF111111), 1.3, join: StrokeJoin.round),
        );
      });
      canvas.restore();
    }

    // the tags
    final k = sp(q, .96, 1);
    final okO = bad != null
        ? 0.0
        : land >= .9
        ? k
        : 0.0;
    if (okO > 0) {
      final b = back(k);
      canvas.save();
      canvas.translate(150, 12 + 8 - 8 * b);
      canvas.scale(.8 + .2 * b);
      group(canvas, okO, () {
        canvas.drawRRect(rr(-58, -16, 116, 32, 16), fillP(C.ok));
        canvas.drawPath(
          svgPath('M-44 0l5.5 5.5 10-10'),
          strokeP(kWhite, 3.4, cap: StrokeCap.round, join: StrokeJoin.round),
        );
        svgText(
          canvas,
          'Shipped',
          10,
          5.5,
          size: 14,
          color: kWhite,
          middle: true,
        );
      });
      canvas.restore();
    }
    if (bad != null) {
      var dy = 0.0, sc2 = 1.0, o = 1.0;
      if (bad != 'offline' && f.err < 1) {
        final v = waapi(
          clamp01(f.err * 420 / 260),
          const [0, 1],
          const [
            [-8, .8, 0],
            [0, 1, 1],
          ],
        );
        dy = v[0];
        sc2 = v[1];
        o = v[2];
      }
      canvas.save();
      canvas.translate(150, 12 + dy);
      canvas.scale(sc2);
      group(canvas, o, () {
        canvas.drawRRect(
          rr(-59, -16, 118, 32, 16),
          fillP(bad == 'offline' ? C.muted : C.error),
        );
        svgText(
          canvas,
          kProdWord[bad] ?? 'Not quite',
          0,
          5.5,
          size: 13.5,
          color: kWhite,
          middle: true,
        );
      });
      canvas.restore();
    }
    if (bad == 'offline') canvas.restore();
  }
}
