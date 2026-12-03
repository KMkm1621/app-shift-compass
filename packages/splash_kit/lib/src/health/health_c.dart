// Health splashes C (variants/hlt-c.js) — meditation and sleep, the calmest
// category. One slow move each, ease-out only, no bounce, no shake. Sleep
// apps sit on dark night backgrounds and never flash; any twinkle is soft and
// rare (≤ 2 per second across the whole screen). The name lands last and
// holds.
import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the hlt-c.js helpers) -------------------------------------

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// `CALM`: a slow, calm ease-out (gentler than [Ease.out] at the start).
const Curve _calm = Cubic(.25, .6, .3, 1);

/// The file's `fadeUp` (default 320 ms, 8 px), `fadeIn` (300 ms) and
/// `blurIn` (420 ms, 8 px, blur 6).
Tk _fadeUp(String p, num delay, [int dur = 320, double dy = 8]) => Moves.fadeUp(p, delay, dur, dy);
Tk _fadeIn(String p, num delay, [int dur = 300]) => Moves.fadeIn(p, delay, dur);
Tk _blurIn(String p, num delay, [int dur = 420, double dy = 8, double blur = 6]) => Moves.blurIn(p, delay, dur, dy, blur);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

Widget _circle(Color color) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle));

/// `title(c, top, size)`: the name over the tagline (gap 14), centred
/// left–right, its top at [top].
Widget _title(SplashCtx c, double top, [double size = 48]) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('t-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 14),
        Part('t-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// Sleep wave's guide lines: `<line x1=0 x2=310 y=…>` dashed `2 6`, 1 px,
/// butt caps, ink at .12.
class _Guides extends CustomPainter {
  _Guides(this.color);
  final Color color;
  static const ys = [12.0, 44.0, 76.0, 108.0];
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.butt;
    for (final y in ys) {
      for (double x = 0; x < 310; x += 8) {
        canvas.drawLine(Offset(x, y), Offset(x + 2 > 310 ? 310 : x + 2, y), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Guides o) => o.color != color;
}

/// Star field's stars: the HTML's own seeded generator (s = 7, × 16807 mod
/// 2³¹ − 1), a jittered 4 × 5 grid above the name and 6 low stars below the
/// tagline — the same numbers in the same order.
final List<({double x, double y, double s, double o})> _stars = () {
  var seed = 7;
  double r() {
    seed = (seed * 16807) % 2147483647;
    return seed / 2147483647;
  }

  const sizes = [2.0, 3.0, 3.0, 4.0];
  return [
    for (var i = 0; i < 26; i++)
      () {
        final low = i >= 20, col = low ? i - 20 : i % 5, row = low ? 0 : i ~/ 5;
        final cw = low ? 310 / 6 : 310 / 5, ch = low ? 110.0 : 52.0;
        final x = 40 + cw * (col + .2 + r() * .6);
        final y = (low ? 560 : 168) + ch * (row + .15 + r() * .7);
        final s = sizes[(r() * 4).floor()];
        final o = .55 + r() * .45;
        return (x: x, y: y, s: s, o: o);
      }(),
  ];
}();

const _swPath = 'M2 12H22V76H46V108H96V76H116V44H140V76H160V108H188V76H212V44H244V76H262V44H290V12H308';

final List<SplashDef> healthC = [
  // ===================== MEDITATE =============================================

  // 1 — Breathing circle
  SplashDef(
    id: 'hlt-breathing-circle',
    cat: 'health',
    sub: 'meditate',
    name: 'Breathing circle',
    line: 'A soft circle swells like an inhale, exhales down to logo size, and keeps breathing quietly while the app starts.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inhale', 'tagline': 'Four breaths to calm', 'mark': 'knot', 'bg': '#13263a', 'ink': '#eef5f8', 'accent': '#8fd3c7', 'muted': '#a9c3cc'},
    build: (c) => StageBox(children: [
      _at(
          135,
          268,
          120,
          120,
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('bc-c',
                  child: Stack(fit: StackFit.expand, children: [
                    _circle(cmix(c.accent, .2, transparent)),
                    InsetShadow(color: cmix(c.accent, .6, transparent), spread: 1.5, oval: true),
                  ])),
            ),
            Positioned(left: 30, top: 30, child: Part('bc-m', child: c.mark(size: 60, color: c.accent))),
          ])),
      _title(c, 420),
    ]),
    intro: (c) => [
      // Inhale (grow), then exhale to rest — ease-out both ways, no overshoot.
      Tk(
          'bc-c',
          const [
            Kf(o: 0, t: Tf(s: .8), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1.9), off: .5, ease: _calm),
            Kf(o: 1, t: Tf(s: 1), off: 1),
          ],
          dur: 900,
          ease: Ease.linear),
      _fadeIn('bc-m', 560, 340),
      _blurIn('t-word', 520, 420),
      _fadeUp('t-tag', 660, 300, 6),
    ],
    wait: (c) => [
      Tk('bc-c', const [Kf(t: Tf(s: 1)), Kf(t: Tf(s: 1.1))], dur: 2200, ease: Ease.inOut, iterations: double.infinity, alternate: true),
    ],
  ),

  // 2 — Imperfect dot
  SplashDef(
    id: 'hlt-imperfect-dot',
    cat: 'health',
    sub: 'meditate',
    name: 'Imperfect dot',
    line: 'A wobbly, hand-made blob turns slowly and smooths itself into the round brand dot above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Pebble',
      'tagline': 'Come back to now',
      'mark': 'knot',
      'bg': '#f2ece3',
      'ink': '#2e2823',
      'accent': '#c07a58',
      'muted': '#6e6259',
      'homeBg': '#faf7f2',
      'homeInk': '#2e2823',
    },
    build: (c) {
      Widget blob(String name, String d) => Positioned.fill(
            child: Part(name, child: SvgPaint(shapes: [SvgShape.path(d, fill: c.accent)], viewBox: const Rect.fromLTWH(0, 0, 64, 64), width: 64, height: 64)),
          );
      return StageBox(children: [
        _at(
            163,
            298,
            64,
            64,
            Stack(clipBehavior: Clip.none, children: [
              blob('id-a', 'M34 1C50 0 62 10 61 26C60 36 66 46 56 56C46 66 28 62 18 58C6 53 0 42 3 30C6 18 16 2 34 1Z'),
              blob('id-b', 'M28 3C42 -1 58 6 62 22C65 36 58 52 46 59C34 65 16 62 8 50C1 40 2 26 9 16C14 9 20 5 28 3Z'),
              Positioned.fill(child: Part('id-dot', child: _circle(c.accent))),
            ])),
        _title(c, 404),
      ]);
    },
    intro: (c) => [
      // Blob A arrives large and loose, turning; blob B takes over; the dot settles.
      Tk(
          'id-a',
          const [
            Kf(o: 0, t: Tf(s: 1.5, rot: -40), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1.3, rot: -24), off: .3, ease: _calm),
            Kf(o: 0, t: Tf(s: 1.1, rot: -8), off: 1),
          ],
          dur: 560,
          ease: Ease.linear),
      Tk(
          'id-b',
          const [
            Kf(o: 0, t: Tf(s: 1.25, rot: -20), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1.1, rot: -8), off: .45, ease: _calm),
            Kf(o: 0, t: Tf(s: 1, rot: 0), off: 1),
          ],
          dur: 520,
          ease: Ease.linear,
          delay: 220),
      Tk('id-dot', const [Kf(o: 0, t: Tf(s: 1.06)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 470),
      _blurIn('t-word', 500, 420),
      _fadeUp('t-tag', 640, 300, 6),
    ],
  ),

  // 3 — Ripple pond
  SplashDef(
    id: 'hlt-ripple-pond',
    cat: 'health',
    sub: 'meditate',
    name: 'Ripple pond',
    line: 'A drop touches still water; one slow ring spreads out and rests faintly around the name in the centre.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tarn', 'tagline': 'Settle the surface', 'mark': 'wave', 'bg': '#0f2830', 'ink': '#eaf6f4', 'accent': '#86cfc6', 'muted': '#a3c4c2'},
    build: (c) => StageBox(children: [
      _at(45, 281, 300, 300, Part('rp-ring', child: InsetShadow(color: c.accent, spread: 1.5, oval: true))),
      _at(189, 425, 12, 12, Part('rp-drop', child: _circle(c.accent))),
      _title(c, 399),
    ]),
    intro: (c) => [
      Tk(
          'rp-drop',
          const [
            Kf(o: 0, t: Tf(s: .5), off: 0, ease: Ease.out),
            Kf(o: .9, t: Tf(s: 1), off: .4, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.6), off: 1),
          ],
          dur: 420,
          ease: Ease.linear),
      Tk(
          'rp-ring',
          const [
            Kf(o: 0, t: Tf(s: .12), off: 0, ease: Ease.out),
            Kf(o: .6, t: Tf(s: .4), off: .25, ease: _calm),
            Kf(o: .3, t: Tf(s: 1), off: 1),
          ],
          dur: 940,
          ease: Ease.linear,
          delay: 60),
      _blurIn('t-word', 440, 480),
      _fadeUp('t-tag', 620, 320, 6),
    ],
  ),

  // 4 — Sky drift
  SplashDef(
    id: 'hlt-sky-drift',
    cat: 'health',
    sub: 'meditate',
    name: 'Sky drift',
    line: 'A dusk sky of two hues slowly drifts upward while the wordmark fades in out of a soft blur.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Aurelle', 'tagline': 'Let the day go quiet', 'mark': 'spark', 'bg': '#1a2148', 'ink': '#f5f2ff', 'accent': '#e7a9c0', 'muted': '#c4bfe0'},
    build: (c) => StageBox(children: [
      Positioned.fill(
        child: ClipRect(
          child: Stack(clipBehavior: Clip.none, children: [
            _at(
                0,
                -300,
                390,
                1500,
                Part('sd-sky',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [c.bg, const Color(0xFF262C63), const Color(0xFF463A78), const Color(0xFF7D5486), const Color(0xFFA86F8E)],
                          stops: const [0, .38, .62, .82, 1],
                        ),
                      ),
                    ))),
          ]),
        ),
      ),
      _title(c, 398, 54),
    ]),
    intro: (c) => [
      Tk('sd-sky', const [Kf(o: 0, t: Tf(y: 0)), Kf(o: 1, t: Tf(y: -260))], dur: 980, ease: _calm),
      _blurIn('t-word', 300, 560, 6, 8),
      _fadeUp('t-tag', 560, 380, 6),
    ],
  ),

  // 5 — Singing bowl
  SplashDef(
    id: 'hlt-singing-bowl',
    cat: 'health',
    sub: 'meditate',
    name: 'Singing bowl',
    line: 'A brass bowl rests on its cushion and gives one soft shimmer ring that fades into the dark.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Resona', 'tagline': 'One sound, then silence', 'mark': 'bowl', 'bg': '#211b17', 'ink': '#f7ecdc', 'accent': '#d6a25e', 'muted': '#c1ae95'},
    build: (c) {
      final rim = cmix(c.accent, .7, _black), inner = cmix(c.accent, .35, c.bg);
      return StageBox(children: [
        _at(125, 290, 140, 28, Part('sb-ring', child: OuterShadow(oval: true, shadows: [BoxShadow(color: c.accent, spreadRadius: 1.5)]))),
        _at(
            125,
            290,
            140,
            100,
            Part('sb-bowl',
                child: SvgPaint(
                  width: 140,
                  height: 100,
                  viewBox: const Rect.fromLTWH(0, 0, 140, 100),
                  shapes: [
                    SvgShape.ellipse(70, 92, 52, 7, fill: cmix(c.ink, .1, transparent)),
                    SvgShape.path('M8 14C8 58 36 84 70 84S132 58 132 14Z', fill: c.accent),
                    const SvgShape.path('M24 30C28 52 42 68 58 74', stroke: _white, width: 5, opacity: .22),
                    SvgShape.ellipse(70, 14, 62, 12, fill: rim),
                    SvgShape.ellipse(70, 14, 55, 8, fill: inner),
                  ],
                ))),
        _title(c, 424),
      ]);
    },
    intro: (c) => [
      _fadeUp('sb-bowl', 0, 460, 10),
      // The one shimmer: a thin ring leaves the rim and dissolves.
      Tk(
          'sb-ring',
          const [
            Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
            Kf(o: .7, t: Tf(s: 1.15), off: .15, ease: _calm),
            Kf(o: 0, t: Tf(sx: 2.2, sy: 2.6), off: 1),
          ],
          dur: 640,
          ease: Ease.linear,
          delay: 300),
      _blurIn('t-word', 480, 440),
      _fadeUp('t-tag', 640, 320, 6),
    ],
  ),

  // 6 — Mist clear
  SplashDef(
    id: 'hlt-mist-clear',
    cat: 'health',
    sub: 'meditate',
    name: 'Mist clear',
    line: 'The leaf logo and the name resolve from a soft morning mist to sharp, one after the other.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Clearmind',
      'tagline': 'See things as they are',
      'mark': 'leaf',
      'bg': '#e6ecee',
      'ink': '#1f3239',
      'accent': '#4f8291',
      'muted': '#56676d',
      'homeBg': '#f6f9fa',
      'homeInk': '#1f3239',
    },
    build: (c) => StageBox(children: [
      Positioned(
        left: 0,
        right: 0,
        top: 298,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('mc-mark', child: c.mark(size: 72, color: c.accent)),
          const SizedBox(height: 24),
          Part('t-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          const SizedBox(height: 14),
          Part('t-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      ),
    ]),
    intro: (c) {
      Tk clear(String p, num delay, int dur) => Tk(p, const [Kf(o: 0, blur: 8), Kf(o: 1, blur: 0)], dur: dur, ease: _calm, delay: delay);
      return [
        clear('mc-mark', 0, 620),
        clear('t-word', 220, 660),
        clear('t-tag', 460, 480),
      ];
    },
  ),

  // ===================== SLEEP ================================================

  // 7 — Moon phase
  SplashDef(
    id: 'hlt-moon-phase',
    cat: 'health',
    sub: 'sleep',
    name: 'Moon phase',
    line: 'A thin crescent appears; its shadow slides slowly across until the moon is full and softly glowing.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Nocturne', 'tagline': 'Rest that restores', 'mark': 'globe', 'bg': '#0a0e24', 'ink': '#eef0ff', 'accent': '#f3e4b5', 'muted': '#b4b8d6'},
    build: (c) {
      const crater = Color(0xFF8A7A55);
      return StageBox(children: [
        _at(75, 212, 240, 240,
            Part('mp-glow', child: RadialGlow(colors: [cmix(c.accent, .26, transparent), cmix(c.accent, .08, transparent), transparent], stops: const [0, .6, 1], premul: true))),
        _at(
            131,
            268,
            128,
            128,
            Part('mp-moon',
                child: ClipOval(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: ColoredBox(color: c.accent)),
                    _at(30, 26, 22, 22, _circle(cmix(c.accent, .88, crater))),
                    _at(74, 70, 30, 30, _circle(cmix(c.accent, .9, crater))),
                    _at(-1, -1, 130, 130, Part('mp-shadow', child: _circle(cmix(c.bg, .9, c.accent)))),
                  ]),
                ))),
        _title(c, 432),
      ]);
    },
    intro: (c) => [
      _fadeIn('mp-moon', 0, 360),
      Tk('mp-shadow', const [Kf(t: Tf(x: -22)), Kf(t: Tf(x: -136))], dur: 760, ease: _calm, delay: 120),
      _fadeIn('mp-glow', 460, 480),
      _blurIn('t-word', 500, 440),
      _fadeUp('t-tag', 640, 320, 6),
    ],
  ),

  // 8 — Star field
  SplashDef(
    id: 'hlt-star-field',
    cat: 'health',
    sub: 'sleep',
    name: 'Star field',
    line: 'Stars fade in one by one across a night sky, a brighter one last above the name; a few breathe softly while you wait.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hush', 'tagline': 'Sleep comes easier here', 'mark': 'spark', 'bg': '#0a0f2c', 'ink': '#edf0ff', 'accent': '#c8d1ff', 'muted': '#b0b6d8'},
    build: (c) => StageBox(children: [
      for (var i = 0; i < _stars.length; i++)
        _at(toFixed(_stars[i].x - _stars[i].s / 2), toFixed(_stars[i].y - _stars[i].s / 2), _stars[i].s, _stars[i].s, Part('sf-s$i', child: _circle(c.accent))),
      Positioned(left: 181, top: 376, child: Part('sf-big', child: c.mark(size: 28, color: c.accent))),
      _title(c, 426, 56),
    ]),
    intro: (c) => [
      for (var i = 0; i < _stars.length; i++)
        Tk('sf-s$i', [const Kf(o: 0, t: Tf(s: .5)), Kf(o: _stars[i].o, t: const Tf())], dur: 420, ease: Ease.out, delay: (i * 7) % 26 * 20),
      Tk('sf-big', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 440),
      _blurIn('t-word', 480, 460),
      _fadeUp('t-tag', 640, 300, 6),
    ],
    // Four stars, each a slow 3–4 s breath: about one soft twinkle per second.
    wait: (c) => [
      for (final (k, i) in const [3, 9, 14, 22].indexed)
        Tk('sf-s$i', [Kf(o: _stars[i].o), Kf(o: _stars[i].o * .3)], dur: 1600 + k * 300, ease: Ease.inOut, delay: k * 500, iterations: double.infinity, alternate: true),
    ],
  ),

  // 9 — Sleep wave
  SplashDef(
    id: 'hlt-sleep-wave',
    cat: 'health',
    sub: 'sleep',
    name: 'Sleep wave',
    line: 'Last night\'s sleep stages draw themselves as one stepped line, from falling asleep to waking at dawn.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Somna', 'tagline': 'Understand your nights', 'mark': 'wave', 'bg': '#0f1330', 'ink': '#eef0ff', 'accent': '#9aa8ff', 'muted': '#b0b5d6'},
    build: (c) => StageBox(children: [
      _at(
          40,
          282,
          310,
          120,
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('sw-g', child: CustomPaint(painter: _Guides(c.ink.withValues(alpha: .12)), size: Size.infinite))),
            Positioned.fill(
              child: Part.builder('sw-line',
                  builder: (_, v) => SvgPaint(
                        shapes: [SvgShape.path(_swPath, stroke: c.accent, width: 3.5)],
                        viewBox: const Rect.fromLTWH(0, 0, 310, 120),
                        width: 310,
                        height: 120,
                        draw: v.draw,
                      )),
            ),
            _at(302, 6, 12, 12, Part('sw-dot', child: _circle(c.accent))),
          ])),
      _title(c, 436),
    ]),
    intro: (c) => [
      _fadeIn('sw-g', 0, 400),
      Moves.draw('sw-line', 40, 760, Ease.drawer),
      Tk('sw-dot', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out, delay: 640),
      _blurIn('t-word', 480, 440),
      _fadeUp('t-tag', 640, 320, 6),
    ],
  ),

  // 10 — Sunrise
  SplashDef(
    id: 'hlt-sunrise',
    cat: 'health',
    sub: 'sleep',
    name: 'Sunrise',
    line: 'Over deep night blue a warm glow slowly brightens on the horizon as half a sun rises; the name sits in the calm sky above.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Firstlight', 'tagline': 'Wake up gently', 'mark': 'globe', 'bg': '#0c1433', 'ink': '#f3f0ff', 'accent': '#ffb36b', 'muted': '#b9b8d8'},
    build: (c) {
      final (warmC, warmS) = premulStops(const [
        Color.fromRGBO(12, 20, 51, 0),
        Color.fromRGBO(40, 36, 92, 0),
        Color.fromRGBO(104, 58, 120, .5),
        Color.fromRGBO(226, 124, 86, .8),
        Color.fromRGBO(16, 14, 40, .95),
        Color(0xFF090D24),
      ], const [
        0,
        .42,
        .54,
        .614,
        .615,
        1
      ]);
      return StageBox(children: [
        Positioned.fill(
          child: Part('sr-warm',
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: warmC, stops: warmS)),
              )),
        ),
        _at(0, 380, 390, 280, const Part('sr-glow', child: RadialGlow(colors: [Color.fromRGBO(255, 190, 120, .5), Color.fromRGBO(255, 150, 96, .16), transparent], stops: [0, .6, 1], premul: true))),
        Positioned(
          left: 0,
          right: 0,
          top: 400,
          height: 120,
          child: ClipRect(
            child: Stack(clipBehavior: Clip.none, children: [
              // `radial-gradient(circle at 50% 30%, …)`: a circle to the
              // farthest corner, √(60² + 84²) = 103.23 px of the 120 px box.
              _at(
                  135,
                  60,
                  120,
                  120,
                  const Part('sr-sun',
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: Alignment(0, -.4),
                            radius: 103.228 / 120,
                            colors: [Color(0xFFFFE2B0), Color(0xFFFFB36B), Color(0xFFF08A55)],
                            stops: [0, .6, 1],
                          ),
                        ),
                      ))),
            ]),
          ),
        ),
        Positioned(left: 24, right: 24, top: 519, height: 1.5, child: Part('sr-line', child: ColoredBox(color: cmix(c.accent, .6, transparent)))),
        _title(c, 318, 50),
      ]);
    },
    intro: (c) => [
      Tk('sr-warm', const [Kf(o: 0), Kf(o: 1)], dur: 900, ease: _calm),
      Tk('sr-line', const [Kf(o: 0, t: Tf(sx: .6)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Tk('sr-sun', const [Kf(t: Tf(y: 64)), Kf(t: Tf(y: 0))], dur: 760, ease: _calm, delay: 100),
      _fadeIn('sr-glow', 200, 700),
      _blurIn('t-word', 440, 460),
      _fadeUp('t-tag', 600, 300, 6),
    ],
  ),
];
