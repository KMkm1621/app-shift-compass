// Weather splashes B (variants/wea-b.js) — radar & rain, air quality.
// Frame 0 is background only, intro ≤ 1000 ms, one idea each, the name lands
// last and holds still. A number on a splash is the app's sample value
// (`sale`); air-quality colours are mixes of the app's own colours.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the wea-b.js helpers) ------------------------------------

/// wea-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// wea-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// wea-b.js `draw` (dasharray `1 1` → engine.js's `1 2`, offset 1.02 → 0).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// wea-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// wea-b.js `calm`: a soft in-out for breathing.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// wea-b.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font] '' =
/// Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) {
  final st = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, st)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// wea-b.js `nameIn`: the name blurs in (380 ms), the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// wea-b.js `bead(s)`: a soft accent drop with a small highlight —
/// `radial-gradient(circle at 34% 30%, ink 85% 0 round(s·.09)px, accent 70%
/// round(s·.22)px, accent 28%)` (every stop mixed with transparent, so
/// premultiplied), round.
Widget _bead(SplashCtx c, double s) {
  const at = Offset(.34, .30);
  final r = cssCircleFarthest(Size(s, s), at);
  final r1 = jsRound(s * .09) / r, r2 = jsRound(s * .22) / r;
  final hi = cmix(c.ink, .85, transparent);
  return SizedBox(
    width: s,
    height: s,
    child: ClipOval(
      child: RadialGlow.circleAt(
        colors: [hi, hi, cmix(c.accent, .70, transparent), cmix(c.accent, .28, transparent)],
        stops: [0, r1, r2, 1],
        at: at,
        premul: true,
      ),
    ),
  );
}

Widget _disc(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

// ---- Particle Clear scatter ----------------------------------------------------

/// wea-b.js Particle Clear: a fixed golden-angle scatter in the 220 × 150
/// box, centre kept clear — (left, top, size, data-a) as the HTML writes
/// them (`toFixed(1)` positions, `toFixed(3)` angle).
final List<(double, double, double, double)> _specks = List.generate(20, (i) {
  final a = i * 2.39996, r = 46 + (i * 37 % 54);
  final x = 110 + math.cos(a) * r * 1.15, y = 75 + math.sin(a) * r * .7;
  final s = (4 + (i * 7 % 4)).toDouble();
  return (toFixed(x - s / 2, 1), toFixed(y - s / 2, 1), s, toFixed(a, 3));
});

final List<SplashDef> weatherB = [
  // ===================== RADAR & RAIN =========================================

  // 1 — Window Beads -----------------------------------------------------------
  SplashDef(
    id: 'wea-window-beads',
    cat: 'weather',
    sub: 'radar',
    name: 'Window Beads',
    line: 'Raindrops grow on a pane of glass, one by one, and one of them slides down leaving a thin trail.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Panedrop', 'tagline': 'The forecast, from your window', 'mark': 'cloud', 'bg': '#1d2b3a', 'ink': '#eaf2f8', 'accent': '#7fc4e8', 'homeBg': '#f2f6f9', 'homeInk': '#1d2b3a'},
    build: (c) {
      // [x, y, size] inside a 164 × 188 pane; the last one slides.
      const beads = [(30.0, 34.0, 12.0), (92.0, 22.0, 9.0), (124.0, 58.0, 15.0), (46.0, 96.0, 10.0), (108.0, 120.0, 11.0), (26.0, 148.0, 8.0), (134.0, 156.0, 9.0)];
      const trail = Size(4, 84);
      final art = SizedBox(
        width: 164,
        height: 188,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('wb-pane',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cmix(c.ink, .07, transparent),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: cmix(c.ink, .20, transparent), width: 1.5),
                  ),
                )),
          ),
          for (var i = 0; i < beads.length; i++) Positioned(left: beads[i].$1, top: beads[i].$2, child: Part('wb-b$i', child: _bead(c, beads[i].$3))),
          Positioned(
            left: 75,
            top: 50,
            width: trail.width,
            height: trail.height,
            child: Part('wb-trail',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: cssLinear(180, trail, [cmix(c.accent, .10, transparent), cmix(c.accent, .45, transparent)]),
                  ),
                )),
          ),
          Positioned(left: 68, top: 40, child: Part('wb-slide', child: Part('wb-sb', child: _bead(c, 18)))),
        ]),
      );
      return _col(c, art, pre: 'wb', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) {
      const order = [2, 0, 4, 1, 6, 3, 5];
      return [
        _fadeIn('wb-pane', 0, 320),
        for (var i = 0; i < order.length; i++) Tk('wb-b$i', const [Kf(o: 0, t: Tf(s: .3)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 60 + order[i] * 45),
        Tk('wb-sb', const [Kf(o: 0, t: Tf(s: .3)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 100),
        // It gets heavy and slides down; the trail opens behind it.
        Tk('wb-slide', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: 84))], dur: 460, ease: Ease.inOut, delay: 360),
        Tk('wb-trail', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 460, ease: Ease.inOut, delay: 360),
        ..._nameIn('wb', 500),
      ];
    },
  ),

  // 2 — Contour Bands ----------------------------------------------------------
  SplashDef(
    id: 'wea-contour-bands',
    cat: 'weather',
    sub: 'radar',
    name: 'Contour Bands',
    line: 'Three soft contour rings open outward from the centre, inner first, with the logo in the middle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rainring', 'tagline': 'Showers, mapped softly', 'mark': 'cloud', 'bg': '#eef4f1', 'ink': '#15302a', 'accent': '#2c8c76', 'homeBg': '#f7faf8', 'homeInk': '#15302a'},
    build: (c) {
      Widget disc(String cls, double d, double mix) =>
          Positioned(left: (196 - d) / 2, top: (196 - d) / 2, child: Part(cls, child: _disc(d, cmix(c.accent, mix / 100, c.bg))));
      final art = SizedBox(
        width: 196,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          disc('cb-3', 196, 16),
          disc('cb-2', 136, 34),
          disc('cb-1', 82, 70),
          Positioned(left: 74, top: 74, child: Part('cb-mark', child: c.mark(size: 48, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'cb', size: 48, gap: 30);
    },
    intro: (c) => [
      // DOM order is outer → inner; open inner first.
      for (final (i, d) in const ['cb-1', 'cb-2', 'cb-3'].indexed)
        Tk(d, const [Kf(clip: ClipCircle(Len.pct(0))), Kf(clip: ClipCircle(Len.pct(.5)))], dur: 480, ease: Ease.out, delay: i * 110),
      Tk('cb-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 240),
      ..._nameIn('cb', 460),
    ],
  ),

  // 3 — Umbrella Open ----------------------------------------------------------
  SplashDef(
    id: 'wea-umbrella-open',
    cat: 'weather',
    sub: 'radar',
    name: 'Umbrella Open',
    line: 'An umbrella stem and handle draw down, then the canopy opens wide from the folded tip.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Brolly', 'tagline': 'Know before it pours', 'mark': 'cloud', 'bg': '#27304a', 'ink': '#f5f1e8', 'accent': '#f2b84b', 'homeBg': '#f7f5f0', 'homeInk': '#27304a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 176);
      final art = SizedBox(
        width: 180,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('uo-stem',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M90 88V150A12 12 0 0 1 66 150', stroke: c.ink, width: 5)])),
          ),
          // transform-origin: 90px 14px on 180 × 176.
          Positioned.fill(
            child: Part('uo-can',
                origin: const Alignment(0, 14 / 88 - 1),
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.path('M10 92A80 80 0 0 1 170 92Q150 78 130 92Q110 78 90 92Q70 78 50 92Q30 78 10 92Z', fill: c.accent),
                  SvgShape.path('M90 12Q60 40 50 90M90 12Q120 40 130 90M90 12V90', stroke: c.bg, opacity: .28, width: 2.5),
                  SvgShape.circle(90, 9, 4, fill: c.accent),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'uo', font: 'grotesk', size: 50, gap: 26);
    },
    intro: (c) => [
      _draw('uo-stem', 0, 380, Ease.out),
      // Folded along the stem, then it opens from the tip.
      Tk('uo-can', const [
        Kf(o: 0, t: Tf(sx: .08, sy: .86), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: .12, sy: .9), off: .2, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1, sy: 1), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 120),
      ..._nameIn('uo', 480),
    ],
  ),

  // 4 — Puddle Mirror ----------------------------------------------------------
  SplashDef(
    id: 'wea-puddle-mirror',
    cat: 'weather',
    sub: 'radar',
    name: 'Puddle Mirror',
    line: 'The logo drops onto a waterline, one ripple spreads and its soft reflection fades in below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stillpool', 'tagline': 'After the rain, clear skies', 'mark': 'cloud', 'bg': '#e6edf3', 'ink': '#1a2532', 'accent': '#4a6ca6', 'homeBg': '#f6f8fb', 'homeInk': '#1a2532'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 146);
      final art = SizedBox(
        width: 180,
        height: 146,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 56, top: 0, child: Part('pm-mark', child: c.mark(size: 68, color: c.accent))),
          Positioned.fill(
            child: Part.builder('pm-line',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M90 72H14M90 72H166', stroke: c.ink, opacity: .32, width: 2.5)])),
          ),
          // A CSS transform on an SVG element turns about the SVG's own
          // origin (transform-box: view-box, transform-origin: 0 0), not the
          // ellipse's centre: the ripple scales from the box's top-left.
          Positioned.fill(
            child: Part('pm-ring',
                origin: Alignment.topLeft, child: SvgPaint(viewBox: vb, shapes: [SvgShape.ellipse(90, 72, 44, 6, stroke: c.accent, width: 1.6)])),
          ),
          // The reflection: the mark under a `scaleY(-1)` wrapper.
          Positioned(
            left: 56,
            top: 76,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(1, -1, 1),
              child: Part('pm-ref', child: c.mark(size: 68, color: c.accent)),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'pm', size: 48, gap: 22);
    },
    intro: (c) => [
      // dasharray `1 1` → engine.js's `1 2`, offset 1 → 1.02.
      Tk('pm-line', const [Kf(draw: -.02, o: 0), Kf(draw: 1, o: 1)], dur: 380, ease: Ease.out),
      Tk('pm-mark', const [Kf(o: 0, t: Tf(y: -30)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 80),
      // One ripple where it lands (a single 0 → 1 → 0 track).
      Tk('pm-ring', const [
        Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out),
        Kf(o: .7, t: Tf(s: .8), off: .3, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.5), off: 1),
      ], dur: 620, ease: Ease.linear, delay: 240),
      Tk('pm-ref', const [Kf(o: 0, blur: 5, t: Tf(y: -8)), Kf(o: .3, blur: 1.5, t: Tf())], dur: 460, ease: Ease.out, delay: 300),
      ..._nameIn('pm', 480),
    ],
  ),

  // ===================== AIR QUALITY ==========================================

  // 5 — AQI Dial ---------------------------------------------------------------
  SplashDef(
    id: 'wea-aqi-dial',
    cat: 'weather',
    sub: 'airquality',
    name: 'AQI Dial',
    line: 'A three-quarter dial fills in the accent colour to the app’s index value, which fades in at its centre.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {'brand': 'Airgauge', 'tagline': 'Know the air today', 'mark': 'leaf', 'sale': 'AQI 58', 'bg': '#151a33', 'ink': '#eef0fb', 'accent': '#b4a3ff', 'homeBg': '#f6f6fc', 'homeInk': '#151a33'},
    build: (c) {
      final sale = c.a.sale ?? '';
      final m = RegExp(r'(\d+)').firstMatch(sale);
      final num = m != null ? m.group(1)! : sale;
      final label = m != null ? sale.replaceFirst(num, '').replaceAll(RegExp(r'[·:|-]'), ' ').trim() : '';
      const d = 'M39.1 140.9A72 72 0 1 1 140.9 140.9';
      const vb = Rect.fromLTWH(0, 0, 180, 162);
      final art = SizedBox(
        width: 180,
        height: 162,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('ad-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(d, stroke: c.ink, opacity: .14, width: 12)]))),
          Positioned.fill(
            child: Part.builder('ad-arc',
                builder: (_, v) => SvgPaint(viewBox: vb, shapes: [SvgShape.path(d, stroke: c.accent, width: 12, dash: Moves.lineDash, dashOffset: v.v ?? 1.02, pathLength: 1)])),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 56,
            child: Part('ad-val',
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Line(num, SplashFonts.grotesk(size: 40, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.02)),
                  if (label.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Line(label, SplashFonts.sans(size: 12, weight: FontWeight.w600, color: c.muted, height: 1, ls: .14)),
                  ],
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'ad', font: 'grotesk', size: 48, gap: 22);
    },
    intro: (c) {
      final m = RegExp(r'(\d+)').firstMatch(c.a.sale ?? '');
      final frac = m != null ? math.min(1.0, math.max(.06, int.parse(m.group(1)!) / 200)) : .5;
      return [
        _fadeIn('ad-track', 0, 280),
        Moves.dashMove('ad-arc', 1.02, toFixed(1 - frac, 3), 80, 620, Ease.out),
        _fadeUp('ad-val', 220, 340, 6),
        ..._nameIn('ad', 460),
      ];
    },
  ),

  // 6 — Breath Bloom -----------------------------------------------------------
  SplashDef(
    id: 'wea-breath-bloom',
    cat: 'weather',
    sub: 'airquality',
    name: 'Breath Bloom',
    line: 'A soft circle of air grows like one slow breath, a little past full and back, around the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Exhale', 'tagline': 'Fresh air, gently measured', 'mark': 'leaf', 'bg': '#f5efe5', 'ink': '#2a251f', 'accent': '#6f9fbf', 'homeBg': '#fbf8f3', 'homeInk': '#2a251f'},
    build: (c) {
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('bb-bloom',
                child: ClipOval(
                    child: RadialGlow(colors: [cmix(c.accent, .32, c.bg), cmix(c.accent, .14, c.bg), cmix(c.accent, 0, c.bg)], stops: const [.64, .84, 1]))),
          ),
          Positioned.fill(left: 48, top: 48, right: 48, bottom: 48, child: Part('bb-core', child: _disc(84, c.accent))),
          Positioned(left: 64, top: 64, child: Part('bb-mark', child: c.mark(size: 52, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'bb', size: 50, gap: 22);
    },
    intro: (c) => [
      // One slow breath: in past full, then out to rest.
      Tk('bb-bloom', const [
        Kf(o: 0, t: Tf(s: .92), off: 0, ease: _calm),
        Kf(o: 1, t: Tf(s: 1.04), off: .58, ease: _calm),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 860, ease: Ease.linear),
      Tk('bb-core', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 120),
      Tk('bb-mark', const [Kf(o: 0), Kf(o: 1)], dur: 320, ease: Ease.out, delay: 280),
      Tk('bb-word', const [Kf(o: 0), Kf(o: 1)], dur: 420, ease: Ease.out, delay: 420),
      _fadeIn('bb-tag', 520, 340),
    ],
  ),

  // 7 — Particle Clear ---------------------------------------------------------
  SplashDef(
    id: 'wea-particle-clear',
    cat: 'weather',
    sub: 'airquality',
    name: 'Particle Clear',
    line: 'About twenty specks of dust drift outward and fade, leaving clear air and the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Clearfield', 'tagline': 'Cleaner air, day by day', 'mark': 'leaf', 'bg': '#e9f2f7', 'ink': '#11283a', 'accent': '#2f7fb0', 'homeBg': '#f5f9fc', 'homeInk': '#11283a'},
    build: (c) {
      final art = SizedBox(
        width: 220,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final (i, (x, y, s, _)) in _specks.indexed) Positioned(left: x, top: y, child: Part('pc-d$i', child: _disc(s, c.ink))),
          Positioned(left: 74, top: 39, child: Part('pc-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pc', font: 'sans', size: 46, gap: 18);
    },
    intro: (c) => [
      for (final (i, (_, _, _, a)) in _specks.indexed)
        Tk('pc-d$i', [
          const Kf(o: 0, t: Tf(x: 0, y: 0), off: 0, ease: Ease.out),
          const Kf(o: .34, t: Tf(x: 0, y: 0), off: .2, ease: Ease.out),
          Kf(o: 0, t: Tf(x: toFixed(math.cos(a) * 30, 1), y: toFixed(math.sin(a) * 22 - 10, 1)), off: 1),
        ], dur: 640, ease: Ease.linear, delay: (i * 5 % 9) * 16),
      Tk('pc-mark', const [Kf(o: 0, t: Tf(s: .92), blur: 4), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 420, ease: Ease.out, delay: 300),
      ..._nameIn('pc', 480),
    ],
  ),

  // 8 — Leaf Filter ------------------------------------------------------------
  SplashDef(
    id: 'wea-leaf-filter',
    cat: 'weather',
    sub: 'airquality',
    name: 'Leaf Filter',
    line: 'A leaf outline draws behind a light haze, and the haze lifts away as the leaf fills.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Leafsieve', 'tagline': 'Pollen and air, made simple', 'mark': 'leaf', 'bg': '#f1f5ec', 'ink': '#1e3221', 'accent': '#4f8a3a', 'homeBg': '#f9fbf6', 'homeInk': '#1e3221'},
    build: (c) {
      const leaf = 'M30 130C30 70 66 30 130 24C130 92 94 130 30 130Z';
      const vb = Rect.fromLTWH(0, 0, 160, 154);
      final art = SizedBox(
        width: 160,
        height: 154,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('lf-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(leaf, fill: cmix(c.accent, .22, c.bg))]))),
          Positioned.fill(
            child: Part.builder('lf-edge', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(leaf, stroke: c.accent, width: 5)])),
          ),
          Positioned.fill(
            child: Part.builder('lf-vein',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M30 130C56 100 84 70 112 44', stroke: c.accent, width: 4)])),
          ),
          // inset: -34px -44px; the gradient ends transparent at the oval's
          // edge (closest-side), so the border-radius clips nothing.
          Positioned(
            left: -44,
            top: -34,
            width: 248,
            height: 222,
            child: Part('lf-haze', child: RadialGlow(colors: [cmix(c.ink, .12, c.bg), cmix(c.ink, .12, c.bg).withValues(alpha: 0)], stops: const [.4, 1], premul: true)),
          ),
        ]),
      );
      return _col(c, art, pre: 'lf', size: 48, gap: 28);
    },
    intro: (c) => [
      // The haze settles over the leaf, then lifts up and out (one track).
      Tk('lf-haze', const [
        Kf(o: 0, t: Tf(y: 0), off: 0, ease: Ease.out),
        Kf(o: .9, t: Tf(y: 0), off: .14, ease: Ease.out),
        Kf(o: .9, t: Tf(y: -2), off: .36, ease: Ease.inOut),
        Kf(o: 0, t: Tf(y: -40), off: 1),
      ], dur: 800, ease: Ease.linear),
      _draw('lf-edge', 60, 520, Ease.inOut),
      _draw('lf-vein', 300, 380, Ease.out),
      _fadeIn('lf-fill', 420, 360),
      ..._nameIn('lf', 500),
    ],
  ),

  // 9 — Scale Strip ------------------------------------------------------------
  SplashDef(
    id: 'wea-scale-strip',
    cat: 'weather',
    sub: 'airquality',
    name: 'Scale Strip',
    line: 'Six bar segments in shades of the app’s colour rise in turn, and a pointer slides along to one band.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Bandwise', 'tagline': 'Your air, on one scale', 'mark': 'leaf', 'bg': '#1b1f24', 'ink': '#f0f2f4', 'accent': '#ffb36b', 'homeBg': '#f6f6f7', 'homeInk': '#1b1f24'},
    build: (c) {
      const mixes = [18, 34, 50, 66, 83, 100];
      const w = 36.0, g = 4.0;
      BorderRadius radius(int i) => switch (i) {
            0 => const BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(3), bottomRight: Radius.circular(3), bottomLeft: Radius.circular(8)),
            5 => const BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(8), bottomRight: Radius.circular(8), bottomLeft: Radius.circular(3)),
            _ => BorderRadius.circular(3),
          };
      final art = SizedBox(
        width: 6 * w + 5 * g,
        height: 60,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < mixes.length; i++)
            Positioned(
              left: i * (w + g),
              top: 30,
              width: w,
              height: 16,
              child: Part('ss-s$i', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, mixes[i] / 100, c.bg), borderRadius: radius(i)))),
            ),
          Positioned(
            left: w / 2 - 8,
            top: 4,
            child: Part('ss-ptr',
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 16, 18),
                  width: 16,
                  height: 18,
                  shapes: [SvgShape.path('M2 2h12a1.5 1.5 0 0 1 1.2 2.4L9.2 15a1.5 1.5 0 0 1-2.4 0L.8 4.4A1.5 1.5 0 0 1 2 2Z', fill: c.ink)],
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'ss', font: 'grotesk', size: 48, gap: 34);
    },
    intro: (c) => [
      for (var i = 0; i < 6; i++) Tk('ss-s$i', const [Kf(o: 0, t: Tf(sy: 0)), Kf(o: 1, t: Tf(sy: 1))], dur: 300, ease: Ease.out, delay: i * 50),
      _fadeIn('ss-ptr', 240, 200),
      Tk('ss-ptr', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: 2 * 40))], dur: 520, ease: Ease.out, delay: 280),
      ..._nameIn('ss', 460),
    ],
  ),

  // 10 — Haze Lift -------------------------------------------------------------
  SplashDef(
    id: 'wea-haze-lift',
    cat: 'weather',
    sub: 'airquality',
    name: 'Haze Lift',
    line: 'A city skyline sits under a soft haze that rises up and away, and the buildings come into focus.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hazeline', 'tagline': 'See the city breathe', 'mark': 'sun', 'bg': '#fbf1e4', 'ink': '#2b2a3a', 'accent': '#d9814f', 'homeBg': '#fdf9f3', 'homeInk': '#2b2a3a'},
    build: (c) {
      // [x, width, height] of each building on a 236-wide street.
      const bs = [(0.0, 26.0, 50.0), (28.0, 20.0, 74.0), (50.0, 30.0, 58.0), (82.0, 22.0, 96.0), (106.0, 34.0, 66.0), (142.0, 18.0, 84.0), (162.0, 28.0, 52.0), (192.0, 22.0, 70.0), (216.0, 20.0, 44.0)];
      final fill = cmix(c.ink, .88, c.bg);
      final art = SizedBox(
        width: 236,
        height: 116,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 150, top: 6, child: Part('hl-sun', child: _disc(44, c.accent))),
          Positioned.fill(
            child: Part('hl-city',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 236, 116), shapes: [
                  for (final (x, w, h) in bs) SvgShape.rect(x, 110 - h, w, h, rx: 2, fill: fill),
                  SvgShape.rect(-6, 108, 248, 4, rx: 2, fill: c.ink),
                ])),
          ),
          // inset: -40px -80px; a soft haze fading to transparent (premultiplied).
          Positioned(
            left: -80,
            top: -40,
            width: 396,
            height: 196,
            child: Part('hl-haze', child: RadialGlow(colors: [cmix(c.accent, .14, c.bg), cmix(c.accent, .14, c.bg).withValues(alpha: 0)], stops: const [.62, 1], premul: true)),
          ),
        ]),
      );
      return _col(c, art, pre: 'hl', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('hl-city', const [Kf(o: 0, blur: 3), Kf(o: 1, blur: 3, off: .3), Kf(o: 1, blur: 0)], dur: 760, ease: Ease.out),
      Tk('hl-sun', const [Kf(o: 0, t: Tf(y: 16)), Kf(o: 1, t: Tf())], dur: 620, ease: Ease.out, delay: 120),
      // The haze sits over the street, then rises up and out (one track).
      Tk('hl-haze', const [
        Kf(o: 0, t: Tf(y: 0), off: 0, ease: Ease.out),
        Kf(o: .92, t: Tf(y: 0), off: .1, ease: Ease.out),
        Kf(o: .92, t: Tf(y: 0), off: .28, ease: _calm),
        Kf(o: 0, t: Tf(y: -38), off: 1),
      ], dur: 820, ease: Ease.linear, delay: 20),
      ..._nameIn('hl', 500),
    ],
  ),
];
