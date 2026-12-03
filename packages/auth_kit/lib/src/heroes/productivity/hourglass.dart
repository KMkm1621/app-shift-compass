import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/productivity-2.js `productivity-hourglass`: a glass hourglass in a turned wooden
/// frame, sand in the brand colour. The sand runs as you fill the form; sending, the last grains
/// fall; you're in when the glass turns over in its frame and a ring of calm light opens behind it
/// ("Focus on"). An error stops the stream and the glass goes cold; offline, grey.
class ProductivityHourglassHero extends AuVectorHero {
  const ProductivityHourglassHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _wood = [
    Color(0xFF6B4325),
    Color(0xFFB07A48),
    Color(0xFF8D5A32),
    Color(0xFF4E2F18),
  ];
  static const _woodStops = [0.0, .35, .6, 1.0];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final V = hexColor(vividHex(C));
    final sand = cmix(V, .7, const Color(0xFFE9D7A6)),
        sandD = cmix(V, .55, const Color(0xFF8A6A35));
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final done = stop ? 0.0 : sp(q, .92, 1);
    final calm =
        f.t == 0; // a still / Reduce Motion: the idle clock does not run

    if (off) {
      canvas.saveLayer(
        null,
        Paint()..colorFilter = cssFilter(gray: 1, opacity: .7),
      );
    } else if (stop) {
      canvas.saveLayer(null, Paint()..colorFilter = cssFilter(sat: .5));
    }

    // the calm ring of light behind the glass
    final ho = sp(done, .5, 1) * (calm ? 1 : .85 + .15 * math.sin(f.t * 1.4));
    if (ho > 0) {
      final r = 70 + 30 * out(sp(done, .5, 1));
      final b = ell(150, 114, r, r);
      canvas.drawCircle(
        const Offset(150, 114),
        r,
        Paint()
          ..shader = svgRadial(
            b,
            const Offset(.5, .5),
            .5,
            [al(V, 0), al(V, .45), al(V, 0)],
            const [.55, .75, 1],
          )
          ..color = al(kBlack, ho),
      );
    }
    blurred(
      canvas,
      ell(150, 212, 78, 8),
      5,
      (p) => canvas.drawOval(ell(150, 212, 78, 8), p(al(kBlack, .3))),
      fx: -.3,
      fy: -.3,
      fw: 1.6,
      fh: 1.6,
    );

    // how much has run: a little on the welcome, steps as you type, the last grains while it sends
    final ran = math.min(
      1.0,
      .06 + .78 * sp(q, .1, .85) + .16 * sp(q, .85, .92),
    );
    final yTop = 60 + 50 * ran, dip = 6 + 6 * ran;
    final h = 6 + 46 * ran, peak = 176 - h;
    final flowing = !stop && !off && ran < .995 && done < .05;

    canvas.save();
    canvas.translate(150, 114);
    canvas.scale(1.16);
    canvas.translate(-150, -112);
    if (stop && f.err < 1) {
      final v = waapi(
        f.err,
        const [0, .2, .45, .7, 1],
        const [
          [0],
          [-5],
          [5],
          [-2],
          [0],
        ],
      );
      canvas.translate(v[0], 0);
    }
    final tk = io(sp(done, 0, .7));
    canvas.translate(150, 114);
    canvas.rotate(180 * tk * math.pi / 180);
    canvas.translate(-150, -114);

    Paint sd(Rect b) => Paint()
      ..shader = svgLinear(
        b,
        Offset.zero,
        const Offset(0, 1),
        [cmix(sand, .8, kWhite), sandD],
        const [0, 1],
      );
    canvas.save();
    canvas.clipPath(svgPath('M126 52H174Q174 92 152 112H148Q126 92 126 52Z'));
    final st = Rect.fromLTWH(120, yTop, 60, 62);
    canvas.drawRect(st, sd(st));
    if (ran < .98) {
      canvas.drawPath(
        svgPath(
          'M120 ${yTop}Q150 ${yTop + dip * 2} 180 ${yTop}V${yTop - 1}H120Z',
        ),
        fillP(cmix(sand, .7, kWhite)),
      );
    }
    canvas.restore();
    canvas.save();
    canvas.clipPath(
      svgPath('M148 116H152Q174 136 174 176H126Q126 136 148 116Z'),
    );
    final pile = svgPath(
      'M120 178V${176 - h * .45}Q138 ${176 - h * .6} 150 ${peak}Q162 ${176 - h * .6} 180 ${176 - h * .45}V178Z',
    );
    canvas.drawPath(pile, sd(pile.getBounds()));
    canvas.restore();
    if (flowing) {
      final sw = !calm ? 1.6 + .6 * math.sin(f.t * 30) : 2.0;
      final sh = math.max(0.0, peak - 112);
      if (sh > 0 && sw > 0) {
        canvas.drawRRect(rr(149, 110, sw, sh, 1), fillP(sand));
      }
    }
    final glass = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = al(kWhite, .5);
    for (final d in [
      'M126 50H174Q174 92 153 113Q150 115 147 113Q126 92 126 50Z',
      'M126 178H174Q174 136 153 117Q150 115 147 117Q126 136 126 178Z',
    ]) {
      final p = svgPath(d);
      canvas.drawPath(
        p,
        Paint()
          ..shader = svgLinear(
            p.getBounds(),
            Offset.zero,
            const Offset(1, 0),
            const [
              Color(0x1AFFFFFF),
              Color(0x73FFFFFF),
              Color(0x14FFFFFF),
              Color(0x0DFFFFFF),
              Color(0x40FFFFFF),
            ],
            const [0, .2, .3, .85, 1],
          ),
      );
      canvas.drawPath(p, glass);
    }
    canvas.drawPath(
      svgPath('M132 58Q132 86 144 102'),
      strokeP(al(kWhite, .6), 2.4, cap: StrokeCap.round),
    );
    canvas.drawPath(
      svgPath('M132 172Q132 146 144 130'),
      strokeP(al(kWhite, .4), 2.4, cap: StrokeCap.round),
    );
    Paint wood(Rect b) => Paint()
      ..shader = svgLinear(
        b,
        Offset.zero,
        const Offset(1, 0),
        _wood,
        _woodStops,
      );
    for (final (y, o) in [(34.0, .22), (178.0, .18)]) {
      final r = rr(104, y, 92, 16, 5);
      canvas.drawRRect(r, wood(r.outerRect));
      canvas.drawRRect(rr(104, y, 92, 4, 2), fillP(al(kWhite, o)));
    }
    for (final x in [112.0, 188.0]) {
      final r = rr(x - 3.5, 50, 7, 128, 3.5);
      canvas.drawRRect(r, wood(r.outerRect));
      canvas.drawPath(
        svgPath('M${x - 1} 56v116'),
        strokeP(al(kWhite, .2), 1.4),
      );
    }
    canvas.drawCircle(const Offset(150, 42), 3, fillP(V));
    canvas.drawCircle(const Offset(150, 186), 3, fillP(V));
    canvas.restore();

    if (stop) {
      canvas.drawPath(
        svgPath('M130 64l8 8M168 140l-8 6M136 156l6-4M164 68l-5 6'),
        strokeP(al(kWhite, .8), 1.4, cap: StrokeCap.round),
      );
    }
    tagOk(canvas, C, 'Focus on', 150, 14, sp(done, .55, 1));
    tagErr(canvas, C, bad, 150, 14, f.err, errorMs);
    if (off || stop) canvas.restore();
  }
}
