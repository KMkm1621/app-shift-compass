import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import 'kit.dart';
import 'tags.dart';

/// heroes/motifs/learning-2.js `learning-page`: an open book on a reading stand
/// at night, a gold ribbon between its pages and a soft lamp glow. Each step
/// turns a page over the spine; sending, the next page stands on its edge;
/// you're in when it falls open on the first chapter, light rises off the pages
/// and the ribbon settles ("Chapter one"). An error drops the page back and the
/// glow goes out; offline, grey.
class LearningPageHero extends AuVectorHero {
  const LearningPageHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _at = [.12, .3, .5, .7];
  static const _paper = Color(0xFF7D7464);

  static String _page(double f) {
    final X = 150 + 122 * math.cos(math.pi * f),
        lift = 34 * math.sin(math.pi * f);
    final bend = 26 * math.sin(math.pi * f) * (f < .5 ? 1 : -1);
    final mx = (150 + X) / 2 + bend * .3;
    return 'M150 56Q$mx ${50 - lift} $X ${58 - lift * .9 + 2}L$X ${180 - lift * .9}Q$mx ${172 - lift} 150 180Z';
  }

  static String _inset(double f) {
    final X = 150 + 108 * math.cos(math.pi * f),
        xs = 150 + 14 * math.cos(math.pi * f);
    final lift = 34 * math.sin(math.pi * f);
    return 'M$xs ${64 - lift * .5}L$X ${66 - lift * .9}L$X ${164 - lift * .9}L$xs ${160 - lift * .5}Z';
  }

  void _lines(Canvas canvas, double x, double w, int n, [double y0 = 66]) {
    final p = fillP(_paper, .45);
    for (var i = 0; i < n; i++) {
      canvas.drawRRect(
        rrect(x, y0 + i * 10, i == n - 1 ? w * .55 : w - (i % 3) * 4, 3.4, 1.7),
        p,
      );
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, t = f.t;
    final still = f.t == 0;
    final V = l2Vivid(C);
    final cover = [
      C.band,
      C.primary,
    ].firstWhere((x) => l2Lum(x) < .2, orElse: () => mix(V, .4, hx('#14161a')));
    final stop = bad != null && bad != 'offline', off = bad == 'offline';
    final done = stop ? 0.0 : sp(q, .92, 1);
    const black = Color(0xFF000000);

    canvas.save();
    if (erring(f)) {
      canvas.translate(
        0,
        kf(f.err, const [(0, 0), (.3, 4), (.65, -1), (1, 0)]),
      );
    }
    l2Offline(canvas, f, () {
      l2Blur(canvas, ell(150, 210, 120, 8), () {
        canvas.drawOval(ell(150, 210, 120, 8), blurred(fillP(black, .28), 5));
      });
      final g =
          (off
              ? 0.0
              : stop
              ? .08
              : .2 + .25 * sp(q, .1, .85) + .55 * sp(done, .3, .8)) *
          (still ? 1 : .94 + .06 * math.sin(t * 2.3));
      if (g > 0) {
        final r = ell(150, 112, 150, 104);
        canvas.drawOval(
          r,
          shaderP(
            rad(r, .5, .55, .55, [
              (0, so(hx('#ffe3a3'), .95)),
              (.6, so(hx('#ffcf73'), .3)),
              (1, so(hx('#ffcf73'), 0)),
            ]),
            g,
          ),
        );
      }
      const st = 'M70 196L96 176H204L230 196Z';
      canvas.drawPath(
        svgPath(st),
        shaderP(
          lin(svgBox(st), 0, 0, 0, 1, [(0, hx('#8a5f3a')), (1, hx('#5a3c22'))]),
        ),
      );
      canvas.drawRRect(rrect(68, 196, 164, 7, 3), fillP(hx('#4a311b')));
      canvas.drawPath(
        svgPath(
          'M22 66Q86 50 150 62Q214 50 278 66V188Q214 174 150 186Q86 174 22 188Z',
        ),
        fillP(cover),
      );
      canvas.drawPath(
        svgPath('M24 64Q86 50 150 60V182Q86 170 24 184Z'),
        fillP(hx('#d9ceb6')),
      );
      canvas.drawPath(
        svgPath('M276 64Q214 50 150 60V182Q214 170 276 184Z'),
        fillP(hx('#d9ceb6')),
      );
      const lp = 'M28 60Q88 46 150 56V180Q88 167 28 180Z',
          rp = 'M272 60Q212 46 150 56V180Q212 167 272 180Z';
      final pageStops = [
        (0.0, hx('#efe7d6')),
        (.85, hx('#fbf6ea')),
        (1.0, hx('#ddd2bc')),
      ];
      canvas.drawPath(
        svgPath(lp),
        shaderP(lin(svgBox(lp), 0, 0, 1, 0, pageStops)),
      );
      canvas.drawPath(
        svgPath(rp),
        shaderP(lin(svgBox(rp), 1, 0, 0, 0, pageStops)),
      );
      _lines(canvas, 44, 88, 10);
      final chA = sp(done, .3, .55);
      group(canvas, opacity: 1 - chA, () => _lines(canvas, 168, 88, 10));
      if (chA > 0) {
        group(canvas, opacity: chA, () {
          canvas.drawRRect(
            rrect(168, 62, 88, 44, 3),
            fillP(mix(V, .3, hx('#f2e6cc'))),
          );
          canvas.drawPath(
            svgPath('M168 106l22-22 14 12 20-24 32 34z'),
            fillP(mix(V, .6, hx('#6b5a3a'))),
          );
          canvas.drawCircle(const Offset(238, 76), 6, fillP(hx('#f6d98a')));
          svgText(
            canvas,
            '1',
            168,
            130,
            size: 22,
            weight: 700,
            color: hx('#3b3226'),
            family: 'serif',
          );
          _lines(canvas, 186, 70, 4, 116);
        });
      }
      canvas.drawPath(svgPath('M150 56V182'), strokeP(black, 2, a: .18));
      // the turning pages
      for (var i = 0; i < 4; i++) {
        var fr = io(sp(q, _at[i], _at[i] + .14));
        if (i == 3) {
          fr = stop
              ? 0
              : q < .86
              ? io(sp(q, _at[3], .84)) * .38
              : q < .92
              ? .38 + .1 * sp(q, .86, .9)
              : lerp(.48, 1, eo(sp(done, 0, .45)));
        }
        if (fr <= .001 || fr >= .999) continue;
        final d = _page(fr), p = svgPath(d);
        canvas.drawPath(
          p,
          fr < .5
              ? shaderP(
                  lin(svgBox(d), 0, 0, 1, 0, [
                    (0, hx('#e6dcc8')),
                    (1, hx('#f6efe0')),
                  ]),
                )
              : fillP(hx('#efe6d2')),
        );
        canvas.drawPath(p, strokeP(hx('#cdbf9f'), .8));
        // the text block: a pattern of 3.4-high lines every 10 from y 66, clipped to the inset
        final ta = math.cos(math.pi * fr).abs();
        if (ta > 0) {
          final ins = svgPath(_inset(fr));
          canvas.save();
          canvas.clipPath(ins);
          final b = ins.getBounds();
          final lpnt = fillP(_paper, .4 * ta);
          var y = 66 + ((b.top - 66) / 10).floorToDouble() * 10;
          for (; y < b.bottom; y += 10) {
            canvas.drawRRect(rrect(0, y, 300, 3.4, 1.7), lpnt);
          }
          canvas.restore();
        }
      }
      // the ribbon
      canvas.save();
      canvas.translate(0, -6 * math.sin(math.pi * sp(done, .35, .75)));
      const rib =
          'M156 58C158 110 150 160 160 214l6-8 6 8C164 160 168 110 164 58Z';
      canvas.drawPath(
        svgPath(rib),
        shaderP(
          lin(svgBox(rib), 0, 0, 1, 0, [
            (0, hx('#b8872a')),
            (.5, hx('#f0c75e')),
            (1, hx('#a87a22')),
          ]),
        ),
      );
      canvas.restore();
      // the motes
      final ma = sp(done, .4, .6);
      if (ma > 0) {
        group(canvas, opacity: ma, () {
          for (var i = 0; i < 7; i++) {
            final k =
                (sp(done, .4, 1) * .7 + (still ? 0 : t * .08) + i / 7) % 1;
            canvas.drawCircle(
              Offset(80 + i * 23 + 6 * math.sin(k * 6 + i), 150 - 110 * k),
              1.2 + (i % 3) * .6,
              fillP(hx('#ffe7a8'), math.sin(math.pi * k)),
            );
          }
        });
      }
      l2Tags(
        canvas,
        f,
        'Chapter one',
        150,
        16,
        sp(done, .35, 1),
        errorMs: errorMs,
      );
    });
    canvas.restore();
  }
}
