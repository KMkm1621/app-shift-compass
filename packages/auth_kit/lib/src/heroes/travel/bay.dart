import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/travel-2.js `travel-bay`: your rental car from above in bay 12. Your number traces
/// a ring round the bay and lights its number; the code wakes the car (two indicator flashes, the
/// mirrors fold out, the cabin light, the headlights); you're in, it rolls out on its beams ("Drive
/// off"). A wrong code sets the hazards on and folds the mirrors; offline the car goes grey.
class TravelBayHero extends AuVectorHero {
  const TravelBayHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, bad = f.state;
    final off = bad == 'offline', stop = bad != null && !off;
    group(
      canvas,
      opacity: off ? .7 : 1,
      filter: off ? CssFx.of([CssFx.grayscale(1)]) : null,
      () {
        _scene(canvas, f, C, stop, off);
        tagOk2(canvas, C, 'Drive off', 150, 6, stop ? 0 : sp(f.q, .9, 1));
        tagErr2(canvas, f, 150, 6, errorMs);
      },
    );
  }

  void _scene(Canvas canvas, AuHeroFrame f, AuColors C, bool stop, bool off) {
    final q = f.q, t = f.t, still = f.t == 0;
    final vh = [
      C.hex['band']!,
      C.hex['primary']!,
      C.hex['hl']!,
    ].firstWhere((x) => chromaHex(x) > .28, orElse: () => vividHex(C));
    final V = hx(vh), bodyD = cmix(V, .7, hx('#1b1b1f'));
    final done = stop ? 0.0 : sp(q, .9, 1);
    final find = sp(q, .02, .45);
    final k = sp(q, .5, .85);

    canvas.drawOval(ell(150, 214, 112, 9), blurred(fillP(_k, .25), 5));
    canvas.drawRRect(rrect(40, 28, 220, 182, 22), fillP(hx('#1f2125')));
    final slab = const Rect.fromLTWH(40, 18, 220, 182);
    final slabR = RRect.fromRectAndRadius(slab, const Radius.circular(22));
    canvas.drawRRect(
      slabR,
      shaderP(lin(slab, 0, 0, 1, 1, [(0, hx('#4a4d54')), (1, hx('#2d3036'))])),
    );
    canvas.save();
    canvas.clipRRect(slabR);
    group(canvas, opacity: .05, () {
      final p = fillP(_w);
      for (var i = 0; i < 60; i++) {
        canvas.drawCircle(
          Offset(44.0 + ((i * 53) % 214), 22.0 + ((i * 37) % 176)),
          .8 + (i % 3) * .5,
          p,
        );
      }
    });
    canvas.drawPath(
      svgPath('M88 200V44M212 200V44'),
      strokeP(hx('#f4f1e8'), 4, cap: StrokeCap.round, a: .85),
    );
    dashStroke(canvas, svgPath('M92 26h116'), const [
      7,
      7,
    ], strokeP(hx('#f4f1e8'), 2.5, a: .5));
    svgText(
      canvas,
      '12',
      150,
      48,
      size: 17,
      weight: 800,
      color: op(find >= 1 && !off ? V : hx('#f4f1e8'), .55 + .45 * find),
      anchor: 'middle',
    );
    final ringA = off ? .3 : 1 - .6 * done;
    canvas.drawPath(
      svgTrim(rectPath(96, 60, 108, 134, 14), eo(find)),
      strokeP(V, 3, a: ringA),
    );

    // the car
    final flash = stop
        ? (math.sin(t * 9) > 0 || still ? 1.0 : .25)
        : (k > .04 && k < .14) || (k > .2 && k < .3)
        ? 1.0
        : 0.0;
    final m = stop ? 0.0 : eo(sp(k, .3, .55));
    final lit = stop || off ? 0.0 : sp(k, .8, 1);
    final idleBob = stop || lit == 0 ? 0.0 : .6 * math.sin(t * 14) * (1 - done);
    canvas.save();
    if (erring(f)) {
      // the WAAPI translateX replaces the car's transform attribute while it runs (as in Chrome)
      canvas.translate(
        kf(sub(f, 420, 420), const [
          (0, 0),
          (.2, -4),
          (.45, 4),
          (.7, -2),
          (1, 0),
        ]),
        0,
      );
    } else {
      canvas.translate(0, 16 - 40 * io(done) + idleBob);
    }
    const beams = 'M124 54L92 -6H146L134 54ZM176 54L154 -6H208L166 54Z';
    final ba = lit * (.55 + .45 * done);
    if (ba > 0) {
      canvas.drawPath(
        svgPath(beams),
        shaderP(
          lin(svgBox(beams), 0, 1, 0, 0, [
            (0, so(hx('#fff5cf'), .75)),
            (1, so(hx('#fff5cf'), 0)),
          ]),
          ba,
        ),
      );
    }
    canvas.drawRRect(rrect(114, 60, 72, 118, 20), blurred(fillP(_k, .4), 2.4));
    final wh = fillP(hx('#17181b'));
    for (final (x, y) in const [
      (114.0, 70.0),
      (178.0, 70.0),
      (114.0, 140.0),
      (178.0, 140.0),
    ]) {
      canvas.drawRRect(rrect(x, y, 8, 20, 3), wh);
    }
    const body =
        'M126 50Q150 42 174 50Q184 54 184 72V152Q184 170 174 172Q150 178 126 172Q116 170 116 152V72Q116 54 126 50Z';
    canvas.drawPath(
      svgPath(body),
      shaderP(
        lin(svgBox(body), 0, 0, 1, 0, [
          (0, bodyD),
          (.22, V),
          (.55, cmix(V, .75, _w)),
          (.8, V),
          (1, bodyD),
        ]),
      ),
    );
    canvas.drawPath(
      svgPath('M128 52Q150 46 172 52'),
      strokeP(_w, 2, cap: StrokeCap.round, a: .55),
    );
    final glS = [(0.0, hx('#2b3340')), (1.0, hx('#151a22'))];
    const ws = 'M124 78Q150 70 176 78L172 98Q150 94 128 98Z';
    canvas.drawPath(svgPath(ws), shaderP(lin(svgBox(ws), 0, 0, 0, 1, glS)));
    canvas.drawPath(
      svgPath('M130 81Q140 77 152 76L146 94Q138 95 131 96Z'),
      fillP(_w, .18),
    );
    final roof = rrect(128, 98, 44, 46, 8);
    canvas.drawRRect(roof, fillP(cmix(V, .82, _w)));
    canvas.drawRRect(roof, strokeP(_k, 1, a: .12));
    final cabA = stop || off ? 0.0 : sp(k, .55, .75);
    if (cabA > 0) {
      final cb = ell(150, 121, 22, 22);
      canvas.drawOval(
        cb,
        shaderP(
          rad(cb, .5, .5, .5, [
            (0, so(hx('#ffe7ae'), .9)),
            (1, so(hx('#ffe7ae'), 0)),
          ]),
          cabA,
        ),
      );
    }
    const rw = 'M128 146Q150 150 172 146L170 160Q150 164 130 160Z';
    canvas.drawPath(svgPath(rw), shaderP(lin(svgBox(rw), 0, 0, 0, 1, glS)));
    canvas.drawPath(svgPath('M120 98v42M180 98v42'), strokeP(_k, 1.2, a: .18));
    canvas.save();
    rotateAbout(canvas, -70 + 70 * m, 118, 92);
    canvas.drawPath(svgPath('M118 90q-9 -1-11 4q2 4 11 3z'), fillP(bodyD));
    canvas.restore();
    canvas.save();
    rotateAbout(canvas, 70 - 70 * m, 182, 92);
    canvas.drawPath(svgPath('M182 90q9 -1 11 4q-2 4-11 3z'), fillP(bodyD));
    canvas.restore();
    final hd = fillP(hx(lit > .5 ? '#fff8dc' : '#cfd3da'));
    canvas.drawPath(svgPath('M122 56q6-3 12-3l-2 6q-6 0-10 1z'), hd);
    canvas.drawPath(svgPath('M178 56q-6-3-12-3l2 6q6 0 10 1z'), hd);
    final tl = fillP(hx('#7a1513'));
    canvas.drawPath(svgPath('M120 167q6 3 12 3v4q-7 0-12-3z'), tl);
    canvas.drawPath(svgPath('M180 167q-6 3-12 3v4q7 0 12-3z'), tl);
    final ia = off ? 0.0 : flash;
    if (ia > 0) {
      group(canvas, opacity: ia, () {
        final ic = stop ? C.error : hx('#ffb020');
        const pts = [
          (121.0, 58.0),
          (179.0, 58.0),
          (121.0, 168.0),
          (179.0, 168.0),
        ];
        for (final (x, y) in pts) {
          canvas.drawCircle(Offset(x, y), 3, fillP(ic));
        }
        for (final (x, y) in pts) {
          canvas.drawCircle(Offset(x, y), 6, blurred(fillP(ic), 2.4));
        }
      });
    }
    canvas.restore();
    canvas.restore();
    canvas.drawRRect(slabR, strokeP(_w, 2, a: .08));
  }
}
