import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// The tight box of a path's geometry (SVG objectBoundingBox), not its control points.
Rect tightBounds(Path p) {
  var l = double.infinity, t = double.infinity;
  var r = -double.infinity, b = -double.infinity;
  for (final m in p.computeMetrics()) {
    final n = math.max(8, (m.length / 1.5).ceil());
    for (var i = 0; i <= n; i++) {
      final o = m.getTangentForOffset(m.length * i / n)!.position;
      l = math.min(l, o.dx);
      t = math.min(t, o.dy);
      r = math.max(r, o.dx);
      b = math.max(b, o.dy);
    }
  }
  return Rect.fromLTRB(l, t, r, b);
}

/// heroes/motifs/entertainment.js `entertainment-curtain`: a proscenium stage with velvet curtains
/// in the brand colour. Each field lights the next footlight; sending, the house lights go down;
/// you're in: the curtains draw back, the screen glows and a projector beam reaches over the seats
/// ("Showtime"). An error blows the footlights and the curtains shudder; offline greys everything.
class EntertainmentCurtainHero extends AuVectorHero {
  const EntertainmentCurtainHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _bulbs = 9;
  static const _pel =
      'M30 30 H270 V44 Q250 64 228 46 Q208 64 189 46 Q170 64 150 46 Q130 64 111 46 Q92 64 72 46 Q50 64 30 44 Z';
  static const _swag =
      'M30 44 Q50 64 72 46 Q92 64 111 46 Q130 64 150 46 Q170 64 189 46 Q208 64 228 46 Q250 64 270 44';
  static const _frame = 'M18 196 V30 Q18 10 38 10 H262 Q282 10 282 30 V196 Z';

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, e = f.err;
    final moving = f.t > 0;
    Color vel(double a) => cmix(C.primary, a / 100, kBlack);
    final gold = [hx(0xfbe7a8), hx(0xd7a644), hx(0x8c6420)];
    const goldStops = [0.0, .5, 1.0];
    final vShade = [
      op(kBlack, .45),
      op(kBlack, 0),
      op(kBlack, .05),
      op(kBlack, .35),
    ];
    const vStops = [0.0, .25, .85, 1.0];

    final stop = bad != null && bad != 'offline';
    final erring = stop && e < 1;
    if (bad == 'offline') greyLayer(canvas, .75);

    blurEllipse(
      canvas,
      150,
      222,
      128,
      8,
      op(kBlack, .22),
      5,
      fx: -.2,
      fy: -.2,
      fw: 1.4,
      fh: 1.6,
    );

    // ec-all
    canvas.drawPath(svgPath(_frame), fillP(vel(30)));
    final fr = svgPath('M24 194 V32 Q24 16 40 16 H260 Q276 16 276 32 V194');
    canvas.drawPath(
      fr,
      strokeP(kBlack, 3)
        ..shader = svgLinear(
          tightBounds(fr),
          Offset.zero,
          const Offset(0, 1),
          gold,
          goldStops,
        ),
    );
    canvas.drawRect(const Rect.fromLTWH(34, 34, 232, 146), fillP(hx(0x120d0b)));

    final n = stop ? 0.0 : esp(q, .12, .85) * _bulbs;
    final down = stop ? 0.0 : esp(q, .86, .92);
    final open = stop ? 0.0 : eio(esp(q, .92, 1));
    final sway = stop || !moving ? 0.0 : math.sin(f.t * 1.1) * .6;

    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(34, 34, 232, 146));
    final so = esp(q, .9, 1);
    if (so > 0) {
      const sr = Rect.fromLTWH(56, 48, 188, 110);
      canvas.drawRRect(
        RRect.fromRectAndRadius(sr, const Radius.circular(3)),
        Paint()
          ..shader = svgRadial(
            sr,
            const Offset(.5, .45),
            .7,
            [
              op(hx(0xfffdf6), so),
              op(cmix(C.hl, .45, hx(0xfff6e0)), so),
              op(cmix(C.primary, .35, hx(0x2a2018)), so),
            ],
            const [0, .55, 1],
          ),
      );
    }
    final sc = .9 * open;
    if (sc > 0) {
      canvas.drawPath(
        svgPath('M56 158 L104 118 L130 136 L170 98 L244 158 Z'),
        fillP(op(cmix(C.primary, .4, hx(0x3a2a20)), .35 * sc)),
      );
      canvas.drawCircle(const Offset(196, 80), 11, fillP(op(kWhite, .7 * sc)));
    }
    for (final (x0, w, s, ox) in [
      (34.0, 118.0, 1.0, 34.0),
      (148.0, 118.0, -1.0, 266.0),
    ]) {
      canvas.save();
      canvas.translate(ox, 100);
      if (erring) {
        final k = keyframes(
          subP(e, 420, 420),
          const [0, .3, .65, 1],
          [0, 3 * s, -1.5 * s, 0],
        );
        canvas.skew(math.tan(k * math.pi / 180), 0);
      } else {
        canvas.scale(1 - .74 * open, 1);
        canvas.skew(math.tan(s * sway * (1 - open) * math.pi / 180), 0);
      }
      canvas.translate(-ox, -100);
      final d = svgPath(
        'M$x0 36 H${x0 + w} V178 Q${x0 + w * .5} 186 $x0 178 Z',
      );
      canvas.drawPath(
        d,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            const Offset(20, 0),
            [vel(45), vel(92), cmix(C.primary, .82, kWhite), vel(88), vel(45)],
            const [0, .3, .5, .72, 1],
            TileMode.repeated,
          ),
      );
      canvas.drawPath(
        d,
        Paint()
          ..shader = svgLinear(
            tightBounds(d),
            Offset.zero,
            const Offset(0, 1),
            vShade,
            vStops,
          ),
      );
      canvas.restore();
    }
    canvas.restore();

    // the pelmet
    final pel = svgPath(_pel);
    canvas.drawPath(pel, fillP(vel(70)));
    final pb = tightBounds(pel);
    canvas.drawPath(
      pel,
      Paint()
        ..shader = svgLinear(pb, Offset.zero, const Offset(0, 1), [
          for (final c in vShade) op(c, .6),
        ], vStops),
    );
    final sw = svgPath(_swag);
    canvas.drawPath(
      sw,
      strokeP(kBlack, 2.4)
        ..shader = svgLinear(
          tightBounds(sw),
          Offset.zero,
          const Offset(0, 1),
          gold,
          goldStops,
        ),
    );
    canvas.drawPath(svgPath('M30 32 H270'), strokeP(op(kWhite, .16), 2));

    const wood = Rect.fromLTWH(28, 178, 244, 14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(wood, const Radius.circular(3)),
      Paint()
        ..shader = svgLinear(
          wood,
          Offset.zero,
          const Offset(0, 1),
          [hx(0x9a6a3c), hx(0x5a3a1e)],
          const [0, 1],
        ),
    );
    canvas.drawPath(svgPath('M30 179.5 H270'), strokeP(op(kWhite, .25), 1));

    // the footlights
    final haloAnim = erring && e * 420 < 220
        ? 1 - kEase.transform(subP(e, 420, 220))
        : null;
    for (var i = 0; i < _bulbs; i++) {
      final k = clamp01(n - i);
      final ho = haloAnim ?? .9 * k;
      canvas.save();
      canvas.translate(46 + i * 26.0, 185);
      if (ho > 0) {
        canvas.drawCircle(
          Offset.zero,
          13,
          Paint()
            ..shader = svgRadial(
              ell(0, 0, 13, 13),
              const Offset(.5, .5),
              .5,
              [
                op(hx(0xfff7d6), ho),
                op(hx(0xffd27a), .9 * ho),
                op(hx(0xffb347), 0),
              ],
              const [0, .35, 1],
            ),
        );
      }
      canvas.drawCircle(Offset.zero, 3, fillP(hx(0x3a2a1a)));
      if (k > 0) canvas.drawCircle(Offset.zero, 3, fillP(op(hx(0xfff3c8), k)));
      canvas.restore();
    }

    // the projector beam
    final bo = open * (moving ? .9 + .1 * math.sin(f.t * 7) : 1);
    if (bo > 0) {
      final beam = svgPath('M146 230 L60 52 H240 L154 230 Z');
      canvas.drawPath(
        beam,
        Paint()
          ..shader = svgLinear(
            beam.getBounds(),
            const Offset(0, 1),
            Offset.zero,
            [
              op(hx(0xfff6dc), 0),
              op(hx(0xfff6dc), .4 * bo),
              op(hx(0xfff6dc), .08 * bo),
            ],
            const [0, .25, 1],
          ),
      );
    }
    final dim = .38 * down * (1 - .55 * open);
    if (dim > 0) canvas.drawPath(svgPath(_frame), fillP(op(hx(0x05040a), dim)));

    // the seats
    void seat(double x, double y, double w, double h, double k) {
      canvas.drawPath(
        svgPath(
          'M$x ${y + h} V${y + 6} Q$x $y ${x + 6} $y H${x + w - 6} Q${x + w} $y ${x + w} ${y + 6} V${y + h} Z',
        ),
        fillP(cmix(C.primary, k / 100, hx(0x0b0b10))),
      );
      canvas.drawPath(
        svgPath('M${x + 4} ${y + 2.5} H${x + w - 4}'),
        strokeP(op(kWhite, .14), 1.5, cap: StrokeCap.round),
      );
    }

    for (var i = 0; i < 10; i++) {
      seat(14 + i * 28.0, 196, 24, 22, 16);
    }
    for (var i = 0; i < 9; i++) {
      seat(20 + i * 30.0, 208, 28, 26, 26);
    }

    // the pills
    final k = esp(q, .95, 1);
    if (bad == null && k > 0) {
      final b = eback(k);
      canvas.save();
      canvas.translate(150, 14 + 8 - 8 * b);
      canvas.scale(.8 + .2 * b);
      alphaLayer(canvas, k);
      canvas.drawRRect(rrect(-61, -16, 122, 32, 16), fillP(C.ok));
      canvas.drawPath(
        svgPath('M-46 0l5.5 5.5 10-10'),
        strokeP(kWhite, 3.4, cap: StrokeCap.round, join: StrokeJoin.round),
      );
      svgText(
        canvas,
        'Showtime',
        10,
        5.5,
        size: 14,
        weight: 800,
        color: kWhite,
      );
      canvas.restore();
      canvas.restore();
    }
    if (bad != null) {
      var dy = 0.0, s = 1.0, o = 1.0;
      if (erring) {
        final p = kEase.transform(subP(e, 420, 260));
        dy = -8 * (1 - p);
        s = .8 + .2 * p;
        o = p;
      }
      canvas.save();
      canvas.translate(150, 14 + dy);
      canvas.scale(s);
      alphaLayer(canvas, o);
      canvas.drawRRect(
        rrect(-59, -16, 118, 32, 16),
        fillP(bad == 'offline' ? C.muted : C.error),
      );
      svgText(
        canvas,
        kEntWord[bad] ?? 'Not quite',
        0,
        5.5,
        size: 13.5,
        weight: 800,
        color: kWhite,
      );
      canvas.restore();
      canvas.restore();
    }
    if (bad == 'offline') canvas.restore();
  }
}
