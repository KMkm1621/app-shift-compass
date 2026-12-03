import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';

/// heroes/motifs/finance-2.js `finance-lighthouse`: a striped lighthouse on the
/// rocks at dusk, a boat on the water. Its windows light floor by floor as the
/// form fills, then the lamp room; sending, the beam flashes; when you are in it
/// reaches the boat, the lantern answers and light lies on the sea ("Safe
/// harbour"). An error puts the lamp out (it flickers once); offline, grey.
class FinanceLighthouseHero extends AuVectorHero {
  const FinanceLighthouseHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _tx = 120;
  static const _tower = 'M102 168L110 68L130 68L138 168Z';
  static const _stars = [
    (40.0, 40.0), (70.0, 22.0), (210.0, 30.0), (250.0, 58.0), //
    (180.0, 16.0), (276.0, 26.0), (30.0, 90.0),
  ];
  static const _waves = [
    (20.0, 178.0, 30.0), (150.0, 188.0, 40.0), (230.0, 198.0, 34.0), //
    (70.0, 200.0, 26.0), (180.0, 174.0, 22.0),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    sceneRig(
      canvas,
      f,
      ok: 'Safe harbour',
      x: 222,
      y: 64,
      errorMs: errorMs,
      scene: (q, t, bad) => _scene(canvas, f, q, t, bad),
    );
  }

  void _scene(Canvas canvas, AuHeroFrame f, double q, double t, String? bad) {
    final C = f.colors, P = C.primary;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    const night = Color(0xFF2B3340);
    final ang0 = math.atan2(178 - 57, 238 - _tx) * 180 / math.pi;
    final L = bad != null ? 0.0 : sp(q, .6, .85);
    final send = sp(q, .86, .9), s = sp(q, .95, 1);
    Color lightOr(bool on, String off) => hx(on ? '#ffd877' : off);

    canvas.save();
    canvas.translate(150, 196);
    canvas.scale(1.14);
    canvas.translate(-162, -196);

    // stars
    for (final (i, (x, y)) in _stars.indexed) {
      final o = .35 + .4 * (t != 0 ? (math.sin(t * 1.5 + i * 2) + 1) / 2 : .5);
      canvas.drawCircle(Offset(x, y), i.isOdd ? 1 : 1.4, fillP(white, o));
    }
    // the beam
    final ba = bad != null ? 0.0 : math.max(.5 * send, s) * .9;
    if (ba > 0) {
      final sweep = t != 0 ? math.sin(t * .7) * 3 : 0.0;
      final a = lerp(-35, ang0 + sweep * s, eo(s));
      canvas.save();
      canvas.translate(_tx, 57);
      canvas.rotate(a * math.pi / 180);
      canvas.scale(.15 + .85 * math.max(.25 * send, s), 1);
      canvas.translate(-_tx, -57);
      const bd = 'M120 57L330 20L330 94Z';
      canvas.drawPath(
        svgPath(bd),
        shaderP(
          lin(svgBox(bd), 0, 0, 1, 0, [
            (0, so(hx('#fff1c2'), .85)),
            (1, so(hx('#fff1c2'), 0)),
          ]),
          ba,
        ),
      );
      canvas.restore();
    }
    // the water, masked to fade at both sides
    const wd = 'M0 168H300V212Q150 222 0 212Z';
    canvas.saveLayer(null, Paint());
    canvas.drawPath(
      svgPath(wd),
      shaderP(
        lin(svgBox(wd), 0, 0, 0, 1, [
          (0, mix(P, .30, hx('#16304d'))),
          (1, mix(P, .15, hx('#06111e'))),
        ]),
      ),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 300, 230),
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = lin(const Rect.fromLTWH(0, 0, 300, 230), 0, 0, 1, 0, const [
          (0, Color(0x00FFFFFF)),
          (.18, Color(0xFFFFFFFF)),
          (.82, Color(0xFFFFFFFF)),
          (1, Color(0x00FFFFFF)),
        ]),
    );
    canvas.restore();
    // fl-refl: the light on the water, a gold line fading at both ends (user-space gradient 150 → 290)
    if (bad == null && s > 0) {
      canvas.drawLine(
        const Offset(150, 182),
        const Offset(290, 182),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(
            const Offset(150, 0),
            const Offset(290, 0),
            [
              const Color.fromRGBO(0xff, 0xe9, 0xa8, 0),
              Color.fromRGBO(0xff, 0xe9, 0xa8, .7 * s),
              const Color.fromRGBO(0xff, 0xe9, 0xa8, 0),
            ],
            const [0, .5, 1],
          ),
      );
    }
    // waves
    canvas.save();
    canvas.translate(t != 0 ? math.sin(t * .6) * 4 : 0, 0);
    final wp = strokeP(white, 1.4, cap: StrokeCap.round, a: .18);
    for (final (x, y, w) in _waves) {
      canvas.drawPath(
        svgPath('M$x ${y}q${w / 4} -3 ${w / 2} 0t${w / 2} 0'),
        wp,
      );
    }
    canvas.restore();
    canvas.drawOval(ell(_tx, 176, 64, 7), fillP(black, .3));
    canvas.drawPath(
      svgPath(
        'M58 176Q66 156 88 160Q98 150 112 156Q134 148 150 160Q172 158 182 176Z',
      ),
      fillP(night),
    );
    canvas.drawPath(
      svgPath('M66 166Q76 156 90 162M114 156Q130 152 142 160'),
      strokeP(white, 2, cap: StrokeCap.round, a: .18),
    );
    canvas.drawPath(svgPath(_tower), fillP(hx('#eef2f6')));
    canvas.save();
    canvas.clipPath(svgPath(_tower));
    for (var i = 0; i < 3; i++) {
      canvas.drawRect(Rect.fromLTWH(_tx - 20, 80 + i * 30.0, 40, 15), fillP(P));
    }
    const sr = Rect.fromLTWH(_tx - 20, 60, 40, 110);
    canvas.drawRect(
      sr,
      shaderP(
        lin(sr, 0, 0, 1, 0, const [
          (0, Color(0x59FFFFFF)),
          (.55, Color(0x00FFFFFF)),
          (1, Color(0x4D000000)),
        ]),
      ),
    );
    canvas.restore();
    // the windows, lit floor by floor
    final ks = [sp(q, .15, .28), sp(q, .3, .425), sp(q, .45, .567)];
    for (final (i, y) in const [150.0, 124.0, 98.0].indexed) {
      canvas.drawRRect(
        rrect(_tx - 3, y, 6, 9, 3),
        fillP(lightOr(bad == null && ks[i] > .5, '#33404f')),
      );
    }
    canvas.drawRRect(rrect(_tx - 15, 65, 30, 5, 1.5), fillP(night));
    canvas.drawPath(
      svgPath('M106 65V58M134 65V58M106 59H134'),
      strokeP(night, 1.4),
    );
    // the halo
    final ho = bad != null ? 0.0 : .6 * L + .4 * math.max(send, s);
    if (ho > 0) {
      final r = Rect.fromCircle(center: const Offset(_tx, 57), radius: 30);
      canvas.drawOval(r, shaderP(_lamp(r), ho));
    }
    canvas.drawRect(
      const Rect.fromLTWH(_tx - 9, 47, 18, 18),
      fillP(hx('#3a4757')),
    );
    var lo = math.min(1.0, .2 * sp(q, .3, .6) + .8 * L);
    if (erring(f)) {
      lo = kf(f.err, const [(0, 1), (.25, 0), (.45, .7), (1, 0)]);
    }
    if (lo > 0) {
      canvas.drawRect(
        const Rect.fromLTWH(_tx - 9, 47, 18, 18),
        fillP(hx('#ffe7a0'), lo),
      );
    }
    canvas.drawPath(svgPath('M117 47V65M123 47V65'), strokeP(night, 1));
    canvas.drawPath(svgPath('M108 48Q120 30 132 48Z'), fillP(P));
    canvas.drawPath(
      svgPath('M112 44Q116 36 120 35'),
      strokeP(white, 1.4, a: .45),
    );
    canvas.drawPath(svgPath('M120 34V28'), strokeP(night, 1.6));
    // the boat
    canvas.save();
    canvas.translate(238, 178 + (t != 0 ? math.sin(t * 1.4) * 1.2 : 0));
    if (t != 0) canvas.rotate(math.sin(t * 1.1) * 2 * math.pi / 180);
    canvas.drawPath(svgPath('M-18 0H18L12 8H-12Z'), fillP(hx('#3a2f2a')));
    canvas.drawPath(svgPath('M-1 -2V-30L-16 -3Z'), fillP(hx('#f3efe6')));
    canvas.drawPath(svgPath('M2 -4V-24L13 -5Z'), fillP(hx('#dcd6ca')));
    canvas.drawPath(svgPath('M-1 -30V0'), strokeP(hx('#3a2f2a'), 1.2));
    canvas.drawCircle(
      const Offset(13, -2),
      2,
      fillP(lightOr(bad == null && s > .6, '#4a4f57')),
    );
    final lh = bad != null ? 0.0 : sp(s, .5, 1);
    if (lh > 0) {
      final r = Rect.fromCircle(center: const Offset(13, -2), radius: 9);
      canvas.drawOval(r, shaderP(_lamp(r), lh));
    }
    canvas.restore();
    canvas.restore();
  }

  static Shader _lamp(Rect r) => rad(r, .5, .5, .5, [
    (0, so(hx('#ffe9a8'), .9)),
    (1, so(hx('#ffe9a8'), 0)),
  ]);
}
