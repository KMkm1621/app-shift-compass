// heroes/motifs/food.js `food-latte` and heroes/motifs/food-2.js (`food-oven`,
// `food-dough`, `food-board`, `food-bubbletea`) as CustomPainters, one for one
// (PORTING.md, "A vector scene"). `food-bowl` lives in ../food_bowl.dart.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// `stroke-dasharray` [on] [off] with `stroke-dashoffset` 0, as SVG draws it
/// along each contour.
Path _dash(Path p, double on, double off) {
  final out = Path();
  for (final m in p.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      out.addPath(m.extractPath(d, math.min(d + on, m.length)), Offset.zero);
      d += on + off;
    }
  }
  return out;
}

/// The first [len] units of [p] (a dasharray L with offset L − len).
Path _head(Path p, double len) {
  final out = Path();
  var left = len;
  for (final m in p.computeMetrics()) {
    if (left <= 0) break;
    out.addPath(m.extractPath(0, math.min(left, m.length)), Offset.zero);
    left -= m.length;
  }
  return out;
}

void _ellipse(Canvas c, double cx, double cy, double rx, double ry, Paint p) =>
    c.drawOval(ell(cx, cy, rx, ry), p);

/// JS `toFixed(n)` on a number written into an attribute.
double _fx(double v, int n) {
  final m = math.pow(10, n);
  return (v * m).round() / m;
}

// =====================================================================================
// food-latte (heroes/motifs/food.js)
// =====================================================================================

/// `food-latte`: a cup in the brand glaze on its saucer; a steel jug tips and
/// pours as you fill the form, the cup turns from espresso to caramel, a thin
/// thread runs while it sends, and a heart blooms on top when you are in.
class FoodLatteHero extends AuVectorHero {
  const FoodLatteHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _heart = 'M0 13C-24 0-20-22 0-9C20-22 24 0 0 13Z';

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = sceneStill(f);
    final fill = sp(q, .14, .9), L = .12 + .88 * fill, done = sp(q, .93, 1);
    final cy = _fx(127 - 15 * L, 2),
        rx = _fx(49 + 8 * L, 2),
        ry = _fx(11.5 + 3 * L, 2);
    final milk = (72 * sp(q, .18, .9)).round();

    // fl-glow
    final ge = ell(150, 130, 140, 90);
    if (bad == null && done > 0) {
      canvas.drawOval(
        ge,
        shaderP(
          rad(ge, .5, .5, .5, [(0, so(C.accent, .2)), (1, so(C.accent, 0))]),
          done,
        ),
      );
    }
    // fl-steam: two blurred waves (opacity heat × .3)
    final heat = bad != null && bad != 'offline'
        ? .1
        : bad != null
        ? 0.0
        : .25 + .2 * fill + .55 * done;
    if (heat > 0) {
      final p = blurred(
        strokeP(C.ink, 4, cap: StrokeCap.round, a: heat * .3),
        2.2,
      );
      const waves = [
        'M134 88c-8-12 8-18 0-30s6-18 2-28',
        'M162 86c-8-12 8-18 0-30s6-18 2-28',
      ];
      for (final (i, d) in waves.indexed) {
        canvas.save();
        canvas.translate(
          _fx(math.sin(t * 1.2 + i * 2) * 3, 2),
          _fx(-((t * 12 + i * 8) % 14), 2),
        );
        canvas.drawPath(svgPath(d), p);
        canvas.restore();
      }
    }

    // fl-cup: saturate on an error, a little rock on error(kind) about 150 196
    group(
      canvas,
      filter: bad == 'offline'
          ? CssFx.of([CssFx.saturate(.2)])
          : bad != null
          ? CssFx.of([CssFx.saturate(.7)])
          : null,
      () {
        canvas.save();
        if (erring(f)) {
          final r = kf(f.err, const [(0, 0), (.3, -2), (.65, 1.2), (1, 0)]);
          rotateAbout(canvas, r, 150, 196);
        }
        _ellipse(canvas, 150, 208, 100, 9, fillP(_black, .15));
        _ellipse(canvas, 150, 196, 98, 21, fillP(mix(P, .18, hx('#cbbfae'))));
        final sau = ell(150, 193, 98, 20);
        canvas.drawOval(
          sau,
          shaderP(
            lin(sau, 0, 0, 0, 1, [(0, hx('#fffdf9')), (1, hx('#e9dfd2'))]),
          ),
        );
        _ellipse(canvas, 150, 192, 56, 10, fillP(_black, .08));
        canvas.drawPath(
          svgPath('M60 190c30 12 150 12 180 0'),
          strokeP(_white, 2, a: .8),
        );
        canvas.drawPath(
          svgPath('M204 122C238 114 244 160 198 164'),
          strokeP(mix(P, .7, _black), 11, cap: StrokeCap.round),
        );
        canvas.drawPath(
          svgPath('M204 122C234 116 238 156 198 161'),
          strokeP(P, 7, cap: StrokeCap.round),
        );
        const body = 'M88 110C88 158 112 190 150 190C188 190 212 158 212 110Z';
        canvas.drawPath(
          svgPath(body),
          shaderP(
            lin(svgBox(body), 0, 0, 1, 0, [
              (0, mix(P, .78, _white)),
              (.45, P),
              (1, mix(P, .62, _black)),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M96 124C100 156 118 176 140 182'),
          strokeP(_white, 5, cap: StrokeCap.round, a: .3),
        );
        _ellipse(canvas, 150, 110, 62, 17, fillP(mix(P, .45, _white)));
        final inn = ell(150, 110, 58.5, 15);
        canvas.drawOval(
          inn,
          shaderP(
            lin(inn, 0, 0, 0, 1, [(0, hx('#d9cfc3')), (.6, hx('#fbf8f3'))]),
          ),
        );
        canvas.save();
        canvas.clipPath(Path()..addOval(ell(150, 110, 57, 14.5)));
        _ellipse(
          canvas,
          150,
          cy,
          rx,
          ry,
          fillP(mix(hx('#d2a47a'), milk / 100, hx('#5a301a'))),
        );
        _ellipse(canvas, 150, cy, rx, ry, strokeP(hx('#c48a55'), 3, a: .6));
        // fl-art: the heart
        final aa = bad != null ? 0.0 : math.min(1.0, done * 2);
        if (aa > 0) {
          group(canvas, opacity: aa, () {
            canvas.save();
            final k = .3 + .7 * back(done);
            canvas.translate(150, cy);
            canvas.scale(_fx(1.45 * k, 3), _fx(.6 * k, 3));
            final h = svgPath(_heart);
            canvas.drawPath(h, fillP(hx('#fffaf0')));
            canvas.save();
            canvas.scale(.7);
            canvas.translate(0, -2);
            canvas.drawPath(h, fillP(hx('#d9a777')));
            canvas.restore();
            canvas.save();
            canvas.scale(.45);
            canvas.translate(0, -3);
            canvas.drawPath(h, fillP(hx('#fffaf0')));
            canvas.restore();
            canvas.drawPath(svgPath('M0 13V-12'), strokeP(hx('#d9a777'), 1.6));
            canvas.restore();
          });
        }
        _ellipse(
          canvas,
          _fx(132 + (still ? 0 : math.sin(t * .8) * 3), 2),
          _fx(cy - 5, 2),
          14,
          2.4,
          fillP(_white, .18),
        );
        canvas.restore();
        canvas.restore();
      },
    );

    // the jug: poised, tipped while the form fills, a thread while it sends, lifted away when you are in
    final pour = bad != null
        ? 0.0
        : sp(q, .14, .24) * (1 - sp(q, .86, .9) * .75) * (1 - sp(q, .92, .96));
    final ang = bad != null
        ? -6.0
        : -6 -
              44 * eo(sp(q, .12, .24)) +
              18 * sp(q, .86, .9) +
              26 * eo(sp(q, .92, 1));
    final lift = bad != null ? 0.0 : eo(sp(q, .92, 1));
    final tilt = bad != null ? 0.0 : eo(sp(q, .12, .24));
    final px = _fx(198 - 14 * tilt + 26 * lift, 2);
    final py = _fx(
      44 + 10 * tilt - 22 * lift - (still ? 0 : math.sin(t * 1.5) * .8),
      2,
    );
    final angR = _fx(ang, 2);
    final a = ang * math.pi / 180;
    final tx = _fx(px + (-10 * math.cos(a) + 18 * math.sin(a)), 1);
    final ty = _fx(py + (-10 * math.sin(a) - 18 * math.cos(a)), 1);
    final so0 = math.min(1.0, pour * 1.6);
    if (so0 > 0) {
      final sp1 = Path()
        ..moveTo(tx, ty)
        ..cubicTo(
          _fx(tx - 6, 1),
          _fx(ty + 14, 1),
          156,
          _fx(cy - 24, 1),
          154,
          _fx(cy + 1, 1),
        );
      canvas.drawPath(
        sp1,
        strokeP(
          hx('#f8f1e6'),
          _fx(1.4 + 3.8 * pour * (1 - .6 * sp(q, .86, .9)), 2),
          cap: StrokeCap.round,
          a: so0,
        ),
      );
    }
    canvas.save();
    canvas.translate(px, py);
    canvas.rotate(angR * math.pi / 180);
    canvas.translate(-2, 2);
    canvas.drawPath(
      svgPath('M46 2C66 2 68 32 50 36'),
      strokeP(hx('#8a94a1'), 5, cap: StrokeCap.round),
    );
    const jug =
        'M4 -10L40 -14C44 -14 46 -12 46 -8L50 40C50 45 47 48 42 48L16 48C11 48 9 45 9 40L7 -2Z';
    canvas.drawPath(
      svgPath(jug),
      shaderP(
        lin(svgBox(jug), 0, 0, 1, 0, [
          (0, hx('#7d8794')),
          (.3, hx('#eef1f5')),
          (.55, hx('#b3bcc7')),
          (1, hx('#6f7986')),
        ]),
      ),
    );
    canvas.drawPath(svgPath('M4 -10L-8 -16L7 -2Z'), fillP(hx('#c9d0d9')));
    canvas.drawPath(
      svgPath('M-8 -16L4 -10L40 -14'),
      strokeP(_white, 1.4, a: .8),
    );
    canvas.drawPath(
      svgPath('M14 0L17 42'),
      strokeP(_white, 3, cap: StrokeCap.round, a: .55),
    );
    canvas.restore();

    // the Ready tag
    final ok = bad != null ? 0.0 : sp(q, .96, 1);
    if (ok > 0) {
      canvas.save();
      canvas.translate(84, _fx(46 + 8 * (1 - back(sp(q, .96, 1))), 2));
      scenePill(canvas, 'Ready', fill: C.ok, check: true, alpha: ok);
      canvas.restore();
    }
    // the error tag: drops in over 260 ms
    if (bad != null) {
      var o = 1.0, y = 46.0;
      if (erring(f)) {
        final e = sub(f, 260, errorMs);
        o = kf(e, const [(0, 0), (1, 1)]);
        y = kf(e, const [(0, 38), (1, 46)]);
      }
      canvas.save();
      canvas.translate(84, y);
      scenePill(
        canvas,
        sceneWord(bad),
        fill: bad == 'offline' ? C.muted : C.error,
        alpha: o,
      );
      canvas.restore();
    }
  }
}

// =====================================================================================
// food-oven (heroes/motifs/food-2.js)
// =====================================================================================

/// `food-oven`: a dome oven tiled in the brand colour; the fire catches and
/// climbs as you fill the form, the peel slides the pizza in, it bakes while it
/// sends, and when you are in it comes out blistered and steaming ("Fresh out").
class FoodOvenHero extends AuVectorHero {
  const FoodOvenHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _flame =
      'M0 0C-9 0-11-9-6-17C-4-12-1-12-1-16C-1-24 4-30 6-34C6-24 13-20 11-10C10-4 6 0 0 0Z';
  static const _mouth = 'M110 171V150Q110 120 150 118Q190 120 190 150V171Z';
  static const _arch = 'M104 172V150Q104 113 150 111Q196 113 196 150V172';
  static const _dome = 'M68 172Q68 64 150 62Q232 64 232 172Z';
  static final List<String> _tiles = [
    for (var i = 0; i < 5; i++)
      () {
        final y = 84 + i * 17;
        final w = math.sqrt(math.max(0, 1 - math.pow((170 - y) / 108, 2))) * 80;
        return 'M${(150 - w).toStringAsFixed(1)} $y'
            'Q150 ${y - 8} ${(150 + w).toStringAsFixed(1)} $y';
      }(),
  ];
  static const _fs = [1.0, 1.25, .95];
  static const _fx0 = [128.0, 146.0, 166.0];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    sceneRig(
      canvas,
      f,
      ok: 'Fresh out',
      y: 26,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final F = bad != null
            ? 0.0
            : .25 + .4 * sp(q, .15, .43) + .35 * sp(q, .43, .6);
        final w0 = ell(150, 176, 110, 34);
        Paint warmP(Rect r, double a) => shaderP(
          rad(r, .5, .5, .5, [
            (0, so(hx('#ffb347'), .45)),
            (1, so(hx('#ffb347'), 0)),
          ]),
          a,
        );
        // fo-warm
        final warm = bad != null ? 0.0 : F * .9;
        if (warm > 0) canvas.drawOval(w0, warmP(w0, warm));
        _ellipse(canvas, 150, 208, 104, 6, fillP(_black, .25));
        canvas.drawRRect(
          rrect(184, 44, 16, 40, 2),
          fillP(mix(P, .35, hx('#6b5a50'))),
        );
        canvas.drawRRect(
          rrect(181, 40, 22, 6, 2),
          fillP(mix(P, .30, hx('#4d403a'))),
        );
        // fo-smoke
        final sm = bad != null ? .7 : .25 * F;
        canvas.save();
        canvas.translate(t != 0 ? math.sin(t) * 2 : 0, 0);
        canvas.drawPath(
          svgPath('M192 38Q186 28 194 20Q202 12 196 2'),
          strokeP(hx('#c9c2bb'), 5, cap: StrokeCap.round, a: sm),
        );
        canvas.restore();
        canvas.drawPath(
          svgPath(_dome),
          shaderP(
            lin(svgBox(_dome), 0, 0, 1, 1, [
              (0, mix(P, .7, _white)),
              (.55, P),
              (1, mix(P, .55, _black)),
            ]),
          ),
        );
        final tp = strokeP(_white, 1.6, a: .16);
        for (final d in _tiles) {
          canvas.drawPath(_dash(svgPath(d), 5, 3), tp);
        }
        canvas.drawPath(
          svgPath('M86 128Q96 82 140 70'),
          strokeP(_white, 5, cap: StrokeCap.round, a: .3),
        );
        canvas.drawPath(svgPath(_mouth), fillP(hx('#160b07')));
        canvas.save();
        canvas.clipPath(svgPath(_mouth));
        // fo-glow
        const gr = Rect.fromLTWH(104, 112, 92, 64);
        canvas.drawRect(
          gr,
          shaderP(
            rad(gr, .5, .85, .8, [
              (0, so(hx('#ffb347'), .95)),
              (.5, so(hx('#e2541c'), .55)),
              (1, so(hx('#3a1208'), 0)),
            ]),
            bad != null ? .25 : .3 + .7 * F,
          ),
        );
        // the logs (stroked only)
        final l1 = svgPath('M120 162L150 156L172 162');
        canvas.drawPath(l1, strokeP(hx('#4a2c1a'), 7, cap: StrokeCap.round));
        canvas.drawPath(
          svgPath('M124 166L168 158'),
          strokeP(hx('#5b3a22'), 6, cap: StrokeCap.round),
        );
        // fo-fire (opacity F > 0 ? 1 : 0; the jolt flickers it out)
        var fo = F > 0 ? 1.0 : 0.0;
        if (erring(f)) {
          fo = kf(f.err, const [(0, 1), (.3, .2), (.55, .7), (1, 0)]);
        }
        if (fo > 0) {
          final fl = svgPath(_flame);
          final fb = svgBox(_flame);
          final fp = shaderP(
            lin(fb, 0, 1, 0, 0, [
              (0, hx('#ffe08a')),
              (.5, hx('#ff9a2e')),
              (1, hx('#e4431b')),
            ]),
          );
          group(canvas, opacity: fo, () {
            for (var i = 0; i < 3; i++) {
              final fk = t != 0 ? 1 + math.sin(t * 9 + i * 2) * .08 : 1.0;
              final sx = _fx(_fs[i] * (.25 + .85 * F) * fk, 3);
              final sy = _fx(
                _fs[i] *
                    (.2 + .95 * F) *
                    (t != 0 ? 1 + math.sin(t * 7 + i) * .1 : 1),
                3,
              );
              canvas.save();
              canvas.translate(_fx0[i], 160);
              canvas.scale(sx, sy);
              canvas.drawPath(fl, fp);
              canvas.restore();
            }
          });
        }
        // fo-emb
        final ea = bad != null ? 1.0 : .5 + .5 * F;
        group(canvas, opacity: ea, () {
          final ep = fillP(hx('#ff7a2a'));
          for (final (i, x) in const [
            124.0,
            134.0,
            148.0,
            160.0,
            170.0,
          ].indexed) {
            canvas.drawCircle(Offset(x, 163.0 - (i % 2) * 2), 1.6, ep);
          }
        });
        canvas.restore();
        canvas.drawPath(svgPath(_arch), strokeP(hx('#b9653f'), 10));
        canvas.drawPath(
          _dash(svgPath(_arch), 1.4, 8.6),
          strokeP(hx('#7a3a22'), 10),
        );
        canvas.drawPath(
          svgPath('M58 172H242L236 178H64Z'),
          fillP(hx('#cfc4b8')),
        );
        canvas.drawRect(
          const Rect.fromLTWH(64, 178, 172, 30),
          fillP(hx('#9b8e82')),
        );
        final lip = bad != null ? 0.0 : .6 * F;
        if (lip > 0) {
          const lr = Rect.fromLTWH(64, 178, 172, 30);
          canvas.drawRect(lr, warmP(lr, lip));
        }
        canvas.drawPath(svgPath('M64 192H236'), strokeP(_black, 1, a: .08));
        canvas.drawPath(
          svgPath('M110 178V208M170 178V208'),
          strokeP(_black, 1, a: .07),
        );

        // fo-pz: waits on the peel, slides in, bakes, comes out on the ledge
        final kin = io(sp(q, .6, .85)), out = io(sp(q, .95, 1));
        final bake = bad != null ? 0.0 : math.min(1.0, sp(q, .86, .97) + out);
        var x = lerp(232, 150, kin),
            y = lerp(192, 163, kin),
            s = lerp(1.08, .64, kin);
        x = lerp(x, 150, out);
        y = lerp(y, 190, out);
        s = lerp(s, 1.12, out);
        canvas.save();
        canvas.translate(_fx(x, 2), _fx(y, 2));
        canvas.scale(_fx(s, 3));
        final peel = math.max(1 - sp(q, .8, .86), sp(q, .95, .97));
        group(canvas, opacity: peel, () {
          canvas.drawPath(
            svgPath('M24 2L66 16'),
            strokeP(hx('#9a6d43'), 5, cap: StrokeCap.round),
          );
          canvas.drawPath(
            svgPath('M24 2L66 16'),
            strokeP(_white, 1.2, cap: StrokeCap.round, a: .25),
          );
          _ellipse(canvas, 0, 2, 36, 10, fillP(hx('#c4935c')));
          _ellipse(canvas, 0, 1, 34, 9, fillP(hx('#d9ab72')));
        });
        _ellipse(
          canvas,
          0,
          0,
          30,
          8.6,
          fillP(mix(hx('#c98a45'), (bake * 100).round() / 100, hx('#f0dcb4'))),
        );
        _ellipse(canvas, 0, -.8, 24.5, 6.6, fillP(hx('#c7321f')));
        final ch = fillP(
          mix(hx('#f3c66a'), (bake * 70).round() / 100, hx('#fff6df')),
        );
        for (final (cx, cy, r) in const [
          (-12.0, -1.0, 6.0),
          (3.0, -3.0, 5.5),
          (13.0, 0.0, 5.0),
          (-2.0, 2.0, 6.0),
          (-17.0, 2.5, 4.0),
        ]) {
          _ellipse(canvas, cx, cy, r, _fx(r * .42, 1), ch);
        }
        if (bake > 0) {
          group(canvas, opacity: bake, () {
            final cp = fillP(hx('#3b2316'));
            for (final (cx, cy) in const [
              (-24.0, 2.0),
              (-14.0, -6.5),
              (8.0, -7.2),
              (22.0, -3.0),
              (18.0, 5.5),
              (-6.0, 7.6),
            ]) {
              _ellipse(canvas, cx, cy, 2.2, 1.1, cp);
            }
          });
        }
        final basil = bad != null ? 0.0 : out;
        if (basil > 0) {
          group(canvas, opacity: basil, () {
            final bp = fillP(hx('#3f8f3a'));
            for (final (bx, by, r) in const [
              (-8.0, -2.0, -20.0),
              (8.0, 1.0, 30.0),
              (0.0, -4.0, 80.0),
            ]) {
              canvas.save();
              canvas.translate(bx, by);
              canvas.rotate(r * math.pi / 180);
              canvas.drawPath(svgPath('M0 0C3-3 8-2 9 0C6 3 2 3 0 0Z'), bp);
              canvas.restore();
            }
          });
        }
        final st = bad != null ? 0.0 : out * .8;
        if (st > 0) {
          group(canvas, opacity: st, () {
            canvas.save();
            canvas.translate(0, t != 0 ? -((t * 6) % 6) : 0);
            final p = strokeP(_white, 2.4, cap: StrokeCap.round);
            for (final x in const [-12, 2, 15]) {
              canvas.drawPath(svgPath('M$x -10q-4 -7 0 -13t0 -13'), p);
            }
            canvas.restore();
          });
        }
        canvas.restore();
      },
    );
  }
}

// =====================================================================================
// food-dough (heroes/motifs/food-2.js)
// =====================================================================================

/// `food-dough`: a ball of dough in a wicker proving basket under a linen cloth
/// in the brand colour; it rises in two breaths and a blade scores it as you
/// fill the form, the oven glow comes up while it sends, and when you are in it
/// is a golden loaf with steam ("Fresh"). An error lets the dough sag.
class FoodDoughHero extends AuVectorHero {
  const FoodDoughHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static final List<String> _wick = [
    for (var i = 0; i < 4; i++)
      () {
        final y = 160 + i * 10, w = 62 - i * 2.4;
        return 'M${150 - w} ${y}Q150 ${y + 15} ${150 + w} $y';
      }(),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final P = f.colors.primary;
    sceneRig(
      canvas,
      f,
      ok: 'Fresh',
      y: 24,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final r1 = sp(q, .15, .43),
            r2 = sp(q, .43, .6),
            cut = sp(q, .6, .85),
            s = sp(q, .95, 1);
        final breathe = t != 0 && bad == null
            ? math.sin(t * 1.6) * 1.2 * (1 - s)
            : 0.0;
        var h = 16 + 22 * eo(r1) + 18 * eo(r2) + 6 * back(s) + breathe;
        var w = 58 + 4 * r1 + 4 * r2;
        if (bad != null) {
          h = 14 + 10 * (r1 + r2) / 2;
          w = 64;
        }
        final top = 150 - h;
        final dough = Path()
          ..moveTo(150 - w, 152)
          ..cubicTo(150 - w, top + 4, 150 - w * .55, top, 150, top)
          ..cubicTo(150 + w * .55, top, 150 + w, top + 4, 150 + w, 152)
          ..close();
        final db = Rect.fromLTRB(150 - w, top, 150 + w, 152);
        final bake = bad != null ? 0.0 : .35 * sp(q, .86, .92) + .65 * s;

        canvas.save();
        // the inner group's scale about its foot; the jolt squashes it in place
        final squash = erring(f)
            ? kf(f.err, const [(0, 1), (.3, .94), (.65, 1.02), (1, 1)])
            : 1.0;
        scaleAbout(canvas, 1.24, 1.24 * squash, 150, 204);
        final ov = bad != null ? 0.0 : .7 * sp(q, .86, .9) + .3 * s;
        if (ov > 0) {
          final oe = ell(150, 140, 140, 90);
          canvas.drawOval(
            oe,
            shaderP(
              rad(oe, .5, .6, .5, [
                (0, so(hx('#ffb35a'), .5)),
                (1, so(hx('#ffb35a'), 0)),
              ]),
              ov,
            ),
          );
        }
        canvas.drawPath(
          svgPath('M40 200L260 200L272 210H28Z'),
          fillP(hx('#c69c6d')),
        );
        canvas.drawPath(svgPath('M28 210H272V216H28Z'), fillP(hx('#9c7448')));
        _ellipse(canvas, 150, 202, 70, 5, fillP(_black, .2));
        const bk = 'M86 152Q88 196 150 200Q212 196 214 152Z';
        canvas.drawPath(
          svgPath(bk),
          shaderP(
            lin(svgBox(bk), 0, 0, 0, 1, [
              (0, hx('#d8a868')),
              (1, hx('#a87640')),
            ]),
          ),
        );
        final wp = strokeP(hx('#8a5f34'), 1.6, a: .5);
        for (final d in _wick) {
          canvas.drawPath(svgPath(d), wp);
        }
        canvas.drawPath(
          dough,
          shaderP(
            rad(db, .38, .25, .85, [
              (0, hx('#fffaf0')),
              (.6, hx('#f2dfbf')),
              (1, hx('#d9bd92')),
            ]),
          ),
        );
        final ca = _fx(bake, 3);
        if (ca > 0) {
          canvas.drawPath(
            dough,
            shaderP(
              rad(db, .38, .25, .85, [
                (0, hx('#e9b46a')),
                (.6, hx('#c7843d')),
                (1, hx('#8c5222')),
              ]),
              ca,
            ),
          );
        }
        canvas.drawPath(
          Path()
            ..moveTo(150 - w * .62, top + h * .5)
            ..quadraticBezierTo(150 - w * .5, top + 3, 150 - w * .12, top + 2),
          strokeP(_white, 3, cap: StrokeCap.round, a: .6),
        );
        // fd-score: drawn along its first 120 × cut units
        final so0 = bad != null ? .4 : (cut > 0 ? 1.0 : 0.0);
        if (so0 > 0 && cut > 0) {
          final sc = Path()
            ..moveTo(150 - w * .42, top + h * .45)
            ..quadraticBezierTo(
              150,
              top + h * .05,
              150 + w * .38,
              top + h * .22,
            );
          canvas.drawPath(
            _head(sc, 120 * cut),
            strokeP(
              bake > .3 ? hx('#f6dfaa') : hx('#b48d5c'),
              _fx(1.6 + 3.4 * bake, 2),
              cap: StrokeCap.round,
              a: so0,
            ),
          );
        }
        final fa = .3 * cut + .6 * s;
        if (fa > 0) {
          group(canvas, opacity: fa, () {
            canvas.save();
            canvas.translate(150, top + h * .3);
            final fp = fillP(_white);
            for (final (x, y) in const [
              (-20.0, -6.0),
              (-8.0, -10.0),
              (6.0, -8.0),
              (18.0, -4.0),
              (-14.0, -2.0),
              (12.0, -12.0),
              (0.0, -4.0),
            ]) {
              canvas.drawCircle(Offset(x, y), 1.3, fp);
            }
            canvas.restore();
          });
        }
        _ellipse(canvas, 150, 152, 64, 9, strokeP(hx('#b98a52'), 5));
        const cl =
            'M84 148Q96 144 110 150L106 186Q100 190 94 186Q88 192 82 186Z';
        canvas.drawPath(
          svgPath(cl),
          shaderP(
            lin(svgBox(cl), 0, 0, 1, 0, [
              (0, mix(P, .8, _white)),
              (1, mix(P, .85, _black)),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M85 160Q96 158 108 163M84 168Q95 166 107 171'),
          strokeP(_white, 2, a: .7),
        );
        canvas.drawPath(
          svgPath('M84 148Q96 144 110 150'),
          strokeP(_white, 1.4, a: .45),
        );
        final sa = bad != null ? 0.0 : s * .85;
        if (sa > 0) {
          group(canvas, opacity: sa, () {
            canvas.save();
            canvas.translate(0, _fx(top - 8 - (t != 0 ? (t * 7) % 8 : 0), 2));
            final p = strokeP(_white, 3, cap: StrokeCap.round);
            for (final x in const [132, 152, 170]) {
              canvas.drawPath(svgPath('M$x 0q-6-9 0-17t0-17'), p);
            }
            canvas.restore();
          });
        }
        // the wheat stalk
        canvas.save();
        canvas.translate(232, 196);
        canvas.rotate(-18 * math.pi / 180);
        canvas.drawPath(svgPath('M0 0V-46'), strokeP(hx('#c99a4e'), 2));
        for (var i = 0; i < 4; i++) {
          final cx = i.isOdd ? 4.0 : -4.0, cy = -22.0 - i * 7;
          canvas.save();
          rotateAbout(canvas, i.isOdd ? 24 : -24, cx, cy);
          _ellipse(canvas, cx, cy, 3, 6, fillP(hx('#d9aa55')));
          canvas.restore();
        }
        canvas.restore();
        canvas.restore();
      },
    );
  }
}

// =====================================================================================
// food-board (heroes/motifs/food-2.js)
// =====================================================================================

/// `food-board`: a carrot on a wooden board, a knife with a handle in the brand
/// colour and a cast-iron pan; each step of the form is a few more cuts, the
/// knife sweeps the coins over while it sends, and when you are in they tip into
/// the pan and sizzle ("Dinner's on"). An error lifts the knife off at an angle.
class FoodBoardHero extends AuVectorHero {
  const FoodBoardHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _n = 6, _x0 = 60.0, _step = 12.0;

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final P = f.colors.primary;
    sceneRig(
      canvas,
      f,
      ok: "Dinner's on",
      y: 30,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final cuts = math.min(
          _n,
          ((_n * math.min(q, .85) / .85) + 1e-6).floor(),
        );
        final sweep = io(sp(q, .86, .93)), s = sp(q, .95, 1);
        final cx = _x0 + cuts * _step;

        canvas.save();
        canvas.translate(150, 190);
        canvas.scale(1.1);
        canvas.translate(-158, -190);
        _ellipse(canvas, 104, 196, 92, 6, fillP(_black, .16));
        const top = 'M22 176L172 176L190 150L40 150Z';
        canvas.drawPath(
          svgPath(top),
          shaderP(
            lin(svgBox(top), 0, 0, 0, 1, [
              (0, hx('#e7c48f')),
              (1, hx('#cf9f62')),
            ]),
          ),
        );
        canvas.drawPath(svgPath('M22 176H172V186H22Z'), fillP(hx('#b88449')));
        canvas.drawPath(
          svgPath('M172 176L190 150V160L172 186Z'),
          fillP(hx('#9c6c36')),
        );
        canvas.drawPath(svgPath('M44 152L186 152'), strokeP(_white, 1, a: .5));
        _ellipse(canvas, 40, 164, 6, 2.6, fillP(hx('#a8763d')));
        canvas.drawPath(
          svgPath('M70 172L160 168M54 160L150 156'),
          strokeP(hx('#b5874f'), 1, a: .35),
        );
        final hp = fillP(hx('#4f9b3f'));
        for (final (x, y, r) in const [
          (166.0, 160.0, -30.0),
          (174.0, 164.0, 20.0),
          (160.0, 166.0, 70.0),
        ]) {
          canvas.save();
          canvas.translate(x, y);
          canvas.rotate(r * math.pi / 180);
          canvas.drawPath(svgPath('M0 0C3-4 9-3 10 0C7 3 2 4 0 0Z'), hp);
          canvas.restore();
        }
        // the carrot, cut back to the newest slice (clip x = cx + 1)
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(cx + 1, 120, 200, 60));
        _ellipse(canvas, 104, 168, 46, 3, fillP(_black, .15));
        const car =
            'M60 162Q54 160 60 158L140 152Q150 152 150 160Q150 168 140 168Z';
        canvas.drawPath(
          svgPath(car),
          shaderP(
            lin(svgBox(car), 0, 0, 0, 1, [
              (0, hx('#ffa64d')),
              (.6, hx('#f07a1f')),
              (1, hx('#c85a12')),
            ]),
          ),
        );
        canvas.drawPath(
          svgPath('M66 159L138 154'),
          strokeP(_white, 1.6, cap: StrokeCap.round, a: .45),
        );
        final tk = strokeP(hx('#c4560f'), 1, a: .5);
        for (final x in const [78, 96, 114, 130]) {
          final y = 160 - (x - 60) * .07;
          canvas.drawLine(
            Offset(x.toDouble(), y),
            Offset(x.toDouble(), y + 5),
            tk,
          );
        }
        canvas.restore();
        canvas.drawPath(
          svgPath(
            'M148 158Q160 146 172 136M150 160Q166 154 178 150M149 156Q156 142 158 128',
          ),
          strokeP(hx('#4f9b3f'), 2.6, cap: StrokeCap.round),
        );
        _ellipse(canvas, 238, 198, 50, 6, fillP(_black, .2));
        canvas.drawPath(
          svgPath('M276 176L292 170'),
          strokeP(hx('#2a2c31'), 7, cap: StrokeCap.round),
        );
        const pan = 'M194 176Q194 196 238 198Q282 196 282 176Z';
        canvas.drawPath(
          svgPath(pan),
          shaderP(
            lin(svgBox(pan), 0, 0, 0, 1, [
              (0, mix(P, .8, _white)),
              (1, mix(P, .7, _black)),
            ]),
          ),
        );
        _ellipse(canvas, 238, 176, 44, 13, fillP(hx('#2b2d33')));
        final ir = ell(238, 177, 39, 10.5);
        canvas.drawOval(
          ir,
          shaderP(
            rad(ir, .45, .4, .6, [(0, hx('#4a4d54')), (1, hx('#1d1f24'))]),
          ),
        );
        canvas.drawPath(
          svgPath('M206 172Q222 166 244 166'),
          strokeP(_white, 2, cap: StrokeCap.round, a: .22),
        );
        final sz = bad != null ? 0.0 : sp(s, .4, 1) * .9;
        if (sz > 0) {
          group(canvas, opacity: sz, () {
            canvas.save();
            canvas.translate(0, t != 0 ? -((t * 8) % 8) : 0);
            final p = strokeP(_white, 2.2, cap: StrokeCap.round);
            for (final x in const [218, 238, 258]) {
              canvas.drawPath(svgPath('M$x 160q-5-8 0-15t0-15'), p);
            }
            canvas.restore();
          });
        }
        // the coins
        for (var i = 0; i < _n; i++) {
          if (i >= cuts) continue;
          final bx = 48.0 + (i % 3) * 12 + (i > 2 ? 5 : 0);
          final by = 166.0 - (i ~/ 3) * 4 + (i % 2) * 2;
          final sx = 160.0 + (i % 3) * 7, sy = 164.0 - (i ~/ 3) * 3;
          final k = io(sp(s, i * .08, .6 + i * .08));
          final px = 222.0 + (i % 3) * 12 + (i > 2 ? 6 : 0);
          final py = 176.0 + (i % 2) * 3 - (i ~/ 3) * 2;
          final x = lerp(bx, sx, sweep), y = lerp(by, sy, sweep);
          final ax = lerp(x, px, k),
              ay = lerp(y, py, k) - math.sin(math.pi * k) * 26;
          canvas.save();
          canvas.translate(_fx(ax, 2), _fx(ay, 2));
          canvas.rotate(_fx(k * 200 + i * 15, 1) * math.pi / 180);
          canvas.scale(1.35, _fx(1.35 * (1 - .45 * math.sin(math.pi * k)), 3));
          _ellipse(canvas, 0, 0, 5.4, 3.2, fillP(hx('#d4631a')));
          _ellipse(canvas, 0, 0, 4.4, 2.5, fillP(hx('#ff9c42')));
          _ellipse(canvas, 0, 0, 1.8, 1, fillP(hx('#ffc27a')));
          canvas.restore();
        }
        // the knife: rests after the newest cut; sweeps right while sending; steps out when you are in
        final lift = bad != null ? 1.0 : 0.0;
        final kx = lerp(lerp(cuts > 0 ? cx : _x0 - 8, 150, sweep), 196, s);
        final ky = 172 - 10 * lift - 40 * s;
        final tick = t != 0 && bad == null && q < .86
            ? math.max(0.0, math.sin(t * 3)) * 3
            : 0.0;
        final ko = 1 - sp(q, .97, 1);
        if (ko > 0) {
          group(canvas, opacity: ko, () {
            canvas.save();
            canvas.translate(_fx(kx, 2), _fx(ky - tick, 2));
            if (erring(f)) {
              // the jolt replaces kin's rotate: rotate(−36) → rotate(−14) translateY(−6) → rotate(−36)
              final r = kf(f.err, const [(0, -36), (.3, -14), (1, -36)]);
              final dy = kf(f.err, const [(0, 0), (.3, -6), (1, 0)]);
              canvas.rotate(r * math.pi / 180);
              canvas.translate(0, dy);
            } else {
              final r = -8 - 28 * lift + 70 * sweep * (1 - s) + 60 * s;
              canvas.rotate(_fx(r, 2) * math.pi / 180);
            }
            const blade = 'M0 0L-6 -44Q-6 -50 0 -52L4 -50L6 -4Z';
            canvas.drawPath(
              svgPath(blade),
              shaderP(
                lin(svgBox(blade), 0, 0, 0, 1, [
                  (0, hx('#f4f6f8')),
                  (.5, hx('#c3c9d1')),
                  (1, hx('#8c95a1')),
                ]),
              ),
            );
            canvas.drawPath(
              svgPath('M-4 -40L-1 -48'),
              strokeP(_white, 1.2, cap: StrokeCap.round, a: .8),
            );
            canvas.drawPath(
              svgPath('M-1 -52L5 -50L6 -58L0 -60Z'),
              fillP(hx('#5c6068')),
            );
            canvas.save();
            rotateAbout(canvas, 4, 2, -58);
            canvas.drawRRect(rrect(-3, -90, 10, 32, 4), fillP(P));
            canvas.restore();
            canvas.drawCircle(const Offset(2, -80), 1.3, fillP(_white, .7));
            canvas.drawCircle(const Offset(2.6, -70), 1.3, fillP(_white, .7));
            canvas.restore();
          });
        }
        canvas.restore();
      },
    );
  }
}

// =====================================================================================
// food-bubbletea (heroes/motifs/food-2.js)
// =====================================================================================

/// `food-bubbletea`: a tall clear cup under a sealing press; pearls drop in and
/// the milk tea pours as you type your number, each digit of the code brings the
/// press down, it seals while it sends, and when you are in a straw in the brand
/// colour punches through ("All yours"). An error jams the press, its lamp red.
class FoodBubbleteaHero extends AuVectorHero {
  const FoodBubbleteaHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _cup =
      'M108 70L192 70L182 198Q181 202 176 202L124 202Q119 202 118 198Z';
  static final List<(double, double)> _pearls = [
    for (var i = 0; i < 16; i++)
      (124.0 + ((i * 37) % 52), 194.0 - (i ~/ 6) * 8 - ((i * 13) % 5)),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary;
    sceneRig(
      canvas,
      f,
      ok: 'All yours',
      y: 30,
      x: 112,
      errorMs: errorMs,
      scene: (q, t, bad) {
        final num = sp(q, 0, .45), s = sp(q, .95, 1);
        _ellipse(canvas, 150, 205, 44, 5, fillP(_black, .28));
        // ft-press: steps down with the code, seals while sending, lifts when you are in
        final code = sp(q, .5, .85), seal = sp(q, .85, .9);
        var py = bad != null
            ? 14.0
            : 8 * (code * 4).round() + 20 * seal - 150 * io(s);
        if (bad == null && q < .5) py = -4 * sp(q, .45, .5);
        final po = 1 - sp(q, .95, .98);
        if (po > 0) {
          group(canvas, opacity: po, () {
            canvas.save();
            if (erring(f)) {
              // the jam: translate(x, 12) at x 0 −3 3 −2 1 0, replacing the press's transform
              canvas.translate(
                kf(f.err, const [
                  (0, 0),
                  (.2, -3),
                  (.4, 3),
                  (.6, -2),
                  (.8, 1),
                  (1, 0),
                ]),
                12,
              );
            } else {
              canvas.translate(0, _fx(py - 2, 2));
            }
            const sr = Rect.fromLTWH(146, -14, 8, 26);
            Paint steel(Rect b) => shaderP(
              lin(b, 0, 0, 1, 0, [
                (0, hx('#e7eaee')),
                (.5, hx('#b9c0c9')),
                (1, hx('#7d8692')),
              ]),
            );
            canvas.drawRect(sr, steel(sr));
            const hd = 'M104 10H196V30Q196 36 190 36H110Q104 36 104 30Z';
            canvas.drawPath(svgPath(hd), steel(svgBox(hd)));
            canvas.drawRect(const Rect.fromLTWH(104, 18, 92, 7), fillP(P));
            canvas.drawPath(svgPath('M108 12H192'), strokeP(_white, 1, a: .7));
            canvas.drawCircle(
              const Offset(186, 30),
              2.6,
              fillP(
                bad != null
                    ? C.error
                    : seal > .5 && s < 1
                    ? hx('#ffcf4a')
                    : hx('#7ee08f'),
              ),
            );
            canvas.drawRRect(rrect(110, 36, 80, 4, 1), fillP(hx('#8a929d')));
            canvas.restore();
          });
        }
        // inside the cup
        canvas.save();
        canvas.clipPath(svgPath(_cup));
        canvas.drawRect(
          const Rect.fromLTWH(100, 60, 100, 150),
          fillP(_white, .1),
        );
        final lvl = sp(num, .3, 1);
        final top = _fx(
          lerp(202, 84, eo(lvl)) + (t != 0 ? math.sin(t * 2) * .6 : 0),
          2,
        );
        if (lvl > 0) {
          final tr = Rect.fromLTWH(100, top, 100, 160);
          canvas.drawRect(
            tr,
            shaderP(
              lin(tr, 0, 0, 1, 0, [
                (0, mix(P, .28, hx('#f2d2ad'))),
                (.6, mix(P, .3, hx('#dcae80'))),
                (1, mix(P, .3, hx('#b88458'))),
              ]),
              .94,
            ),
          );
        }
        if (lvl > 0) {
          canvas.drawPath(
            Path()
              ..moveTo(122, top + 30)
              ..quadraticBezierTo(150, top + 14, 176, top + 34)
              ..quadraticBezierTo(150, top + 54, 128, top + 70),
            strokeP(_white, 3, cap: StrokeCap.round, a: .35 * lvl),
          );
        }
        for (final (i, (x, y)) in _pearls.indexed) {
          final k = sp(num, i / 22, i / 22 + .2);
          if (k <= 0) continue;
          final dy = _fx(
            lerp(40, y, eo(k)) + (t != 0 ? math.sin(t * 1.3 + i) * .5 : 0),
            2,
          );
          canvas.save();
          canvas.translate(0, dy);
          final pr = ell(x, 0, 5, 5);
          canvas.drawOval(
            pr,
            shaderP(
              rad(pr, .35, .3, .7, [(0, hx('#7a5236')), (1, hx('#25140b'))]),
            ),
          );
          canvas.drawCircle(Offset(x - 1.6, -1.6), 1.2, fillP(_white, .55));
          canvas.restore();
        }
        final ia = .28 * lvl;
        if (ia > 0) {
          canvas.save();
          rotateAbout(canvas, 14, 136, 111);
          canvas.drawRRect(rrect(128, 104, 16, 15, 3), fillP(_white, ia));
          canvas.restore();
          canvas.save();
          rotateAbout(canvas, -10, 163, 103);
          canvas.drawRRect(rrect(156, 96, 15, 14, 3), fillP(_white, ia));
          canvas.restore();
        }
        canvas.restore();
        canvas.drawPath(svgPath(_cup), strokeP(_white, 1.6, a: .65));
        canvas.drawPath(
          svgPath('M114 78L124 196'),
          strokeP(_white, 3.4, cap: StrokeCap.round, a: .55),
        );
        canvas.drawPath(
          svgPath('M180 84L174 190'),
          strokeP(_white, 2, cap: StrokeCap.round, a: .2),
        );
        _ellipse(canvas, 150, 70, 42, 5, strokeP(_white, 2, a: .8));
        // ft-film
        final fa = bad != null ? 0.0 : math.max(seal, s);
        if (fa > 0) {
          group(canvas, opacity: fa, () {
            _ellipse(canvas, 150, 70, 41, 4.6, fillP(mix(P, .3, _white), .92));
            canvas.drawPath(
              _dash(svgPath('M118 70H182M126 67.5H174M126 72.5H174'), 4, 3),
              strokeP(P, 1.4, a: .55),
            );
          });
        }
        // ft-pop
        final pk = sp(q, .985, 1);
        final pa = bad != null
            ? 0.0
            : math.sin(math.pi * math.min(1, pk * 1.4));
        if (pa > 1e-9) {
          canvas.save();
          canvas.translate(158, 66);
          canvas.scale(_fx(.5 + .9 * pk, 3));
          final p = strokeP(mix(P, .6, _white), 2, cap: StrokeCap.round, a: pa);
          for (final a in const [-50, -20, 20, 50]) {
            canvas.save();
            canvas.rotate(a * math.pi / 180);
            canvas.drawLine(Offset.zero, const Offset(0, -8), p);
            canvas.restore();
          }
          canvas.restore();
        }
        // ft-straw
        final sa = bad != null ? 0.0 : sp(q, .96, .975);
        if (sa > 0) {
          final st = io(sp(q, .965, 1));
          group(canvas, opacity: sa, () {
            canvas.save();
            canvas.translate(
              _fx(lerp(196, 162, st), 2),
              _fx(lerp(-40, 116, st), 2),
            );
            canvas.rotate(_fx(lerp(30, 10, st), 2) * math.pi / 180);
            final sr = rrect(-6, -84, 12, 94, 6);
            canvas.drawRRect(
              sr,
              shaderP(
                lin(sr.outerRect, 0, 0, 1, 0, [
                  (0, mix(P, .7, _white)),
                  (1, mix(P, .8, _black)),
                ]),
              ),
            );
            canvas.drawRRect(
              rrect(-3.6, -80, 2.6, 84, 1.3),
              fillP(_white, .45),
            );
            canvas.drawPath(
              svgPath('M-6 10L6 4'),
              strokeP(mix(P, .6, _black), 1.4),
            );
            canvas.restore();
          });
        }
      },
    );
  }
}

/// Registers the food scenes ported here (called from registerFoodScenes()).
void registerFoodScenes2(Map<String, AuVectorHero> motifs) {
  motifs['food-latte'] = const FoodLatteHero();
  motifs['food-oven'] = const FoodOvenHero();
  motifs['food-dough'] = const FoodDoughHero();
  motifs['food-board'] = const FoodBoardHero();
  motifs['food-bubbletea'] = const FoodBubbleteaHero();
}
