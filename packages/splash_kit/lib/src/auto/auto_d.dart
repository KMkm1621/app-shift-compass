// Auto & EV splashes D (variants/aut-d.js) — fuel prices (6) and car
// companion (4). Same engine and rules as every set: frame 0 is background
// only, intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Auto is calm, trustworthy and a little premium: nothing races, nothing
// flashes; anything that moves does so at an even pace and stops gently.
// The only number shown is the app's `sale` (never a made-up price).

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the aut-d.js helpers) -------------------------------------

/// aut-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// aut-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// aut-d.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// aut-d.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// aut-d.js `popIn`: scale [s0] → 1 with the opacity on the spring.
Tk _popIn(String part, num delay, [Spring? sp, double s0 = .9]) => Moves.scaleIn(part, delay, from: s0, spring: sp ?? Spring.soft);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => font == 'grotesk' ? SplashFonts.wordGrotesk(c.ink, size: size) : SplashFonts.word(c.ink, size: size);

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// One SVG layer of a [w] × [h] box (viewBox the same px).
Widget _layer(double w, double h, List<SvgShape> shapes, [double draw = 1]) =>
    SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw, shapes: shapes);

/// `strokeDasharray: lvl 2` on a `pathLength="1"` stroke (Battery Ring).
List<double> _levelDash(double lvl) => [lvl, 2];

/// Battery Ring's level: `(\d{1,3})(?:[.,]\d+)?\s*%` in the sale, clamped
/// to .05 – 1; .8 when the sale has no percentage.
double _level(String? sale) {
  final m = RegExp(r'(\d{1,3})(?:[.,]\d+)?\s*%').firstMatch(sale ?? '');
  return m != null ? math.min(1, math.max(.05, int.parse(m.group(1)!) / 100)) : .8;
}

final List<SplashDef> autoD = [
  // ===================== FUEL PRICES ==========================================

  // 1 — Pump Draw --------------------------------------------------------------
  SplashDef(
    id: 'aut-pump-draw',
    cat: 'auto',
    sub: 'fuelprices',
    name: 'Pump Draw',
    line: 'A fuel pump outline draws on, then its hose curls down to the nozzle; the name settles under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tankstop', 'tagline': 'Fuel stations on your way', 'mark': 'pin', 'bg': '#fbf4e8', 'ink': '#2b2110', 'accent': '#d9822b', 'homeBg': '#fffaf2', 'homeInk': '#2b2110'},
    build: (c) {
      const s = 150.0;
      Widget layer(Widget child) => Positioned.fill(child: child);
      final art = SizedBox(
        width: s,
        height: s,
        child: Stack(clipBehavior: Clip.none, children: [
          layer(Part.builder('pd-body',
              builder: (_, v) => _layer(s, s, [SvgShape.path('M34 136V26a12 12 0 0 1 12-12h40a12 12 0 0 1 12 12v110M22 136h88', stroke: c.ink, width: 6)], v.draw))),
          layer(Part.builder('pd-win', builder: (_, v) => _layer(s, s, [SvgShape.rect(48, 30, 36, 28, rx: 6, stroke: c.accent, width: 5)], v.draw))),
          layer(Part.builder('pd-hose', builder: (_, v) => _layer(s, s, [SvgShape.path('M98 50h10a10 10 0 0 1 10 10v50a8 8 0 0 0 16 0V64l-8-12', stroke: c.ink, width: 5)], v.draw))),
          // A CSS transform on an SVG child turns about the viewBox's 0 0
          // (transform-box: view-box), so the base grows from x = 0.
          layer(Part('pd-base', origin: Alignment.topLeft, child: _layer(s, s, [SvgShape.rect(48, 76, 36, 8, rx: 4, fill: c.accent)]))),
        ]),
      );
      return _col(c, art, pre: 'pd', size: 48, gap: 26);
    },
    intro: (c) => [
      _draw('pd-body', 0, 440),
      _draw('pd-win', 180, 320),
      _draw('pd-hose', 300, 420),
      Tk('pd-base', const [Kf(o: 0, t: Tf(sx: .4)), Kf(o: 1, t: Tf(sx: 1))], dur: 300, ease: Ease.out, delay: 360),
      ..._nameIn('pd', 480),
    ],
  ),

  // 2 — Digit Roll -------------------------------------------------------------
  SplashDef(
    id: 'aut-digit-roll',
    cat: 'auto',
    sub: 'fuelprices',
    name: 'Digit Roll',
    line: 'Odometer wheels roll left to right and land, one by one, on the app\'s own figure; the name follows.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Literoll', 'tagline': 'Fuel prices near you, today', 'mark': 'pin', 'sale': '06:45', 'bg': '#1d1a14', 'ink': '#f6efe0', 'accent': '#f2a541', 'homeBg': '#faf6ee', 'homeInk': '#1d1a14'},
    build: (c) {
      const h = 34.0;
      // font: 700 26px Space Grotesk, tabular figures; every cell 34 tall
      // with a 34 px line.
      final st = SplashFonts.grotesk(size: 26, weight: FontWeight.w700, color: c.accent, height: h / 26).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);
      final cells = <Widget>[];
      var r = 0, g = 0;
      for (final ch in (c.a.sale ?? '').split('')) {
        if (RegExp(r'\d').hasMatch(ch)) {
          final d = int.parse(ch);
          final seq = [for (var i = 0; i < 10; i++) (d + 1 + i) % 10];
          cells.add(RollWindow(
            height: h,
            child: Part('dr-reel${r++}',
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  for (final n in seq) SizedBox(height: h, child: Line('$n', st)),
                ])),
          ));
        } else {
          cells.add(Part('dr-glyph${g++}', child: SizedBox(height: h, child: Line(ch, st))));
        }
      }
      // The box is `data-fit-box`, but the name is outside it (in the
      // column), so the box changes nothing for the name.
      final box = Builder(
          builder: (context) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                  color: cmix(c.ink, .08, c.bg),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cmix(c.ink, .22, c.bg), width: cssBorderWidth(context, 1.5)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: cells),
              ));
      return _col(c, Part('dr-box', child: box), pre: 'dr', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) {
      const h = 34.0;
      final chars = (c.a.sale ?? '').split('');
      final reels = chars.where((ch) => RegExp(r'\d').hasMatch(ch)).length, glyphs = chars.length - reels;
      final n = math.max(1, reels);
      return [
        Tk('dr-box', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
        // Each wheel rolls up nine places and stops gently on its digit.
        for (var i = 0; i < reels; i++) Tk('dr-reel$i', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: -9 * h))], dur: 520, ease: Ease.out, delay: 80 + i * (220 / n)),
        for (var i = 0; i < glyphs; i++) _fadeIn('dr-glyph$i', 200 + i * 12, 260),
        ..._nameIn('dr', 520),
      ];
    },
  ),

  // 3 — Nearby Scan ------------------------------------------------------------
  SplashDef(
    id: 'aut-nearby-scan',
    cat: 'auto',
    sub: 'fuelprices',
    name: 'Nearby Scan',
    line: 'A slow sweep turns once round a faint ring and three station dots appear as it passes; then the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Nearpump', 'tagline': 'Stations around you, at a glance', 'mark': 'pin', 'bg': '#0f2a2e', 'ink': '#eaf6f4', 'accent': '#f0b44c', 'homeBg': '#f4faf9', 'homeInk': '#0f2a2e'},
    build: (c) {
      const dots = [(40, 70.0), (160, 54.0), (262, 84.0)];
      // left / top = 110 + cos / sin((deg − 90)°) × r − 6, toFixed(1).
      Widget dot(int i) {
        final a = (dots[i].$1 - 90) * math.pi / 180, r = dots[i].$2;
        return Positioned(
          left: toFixed(110 + math.cos(a) * r - 6),
          top: toFixed(110 + math.sin(a) * r - 6),
          width: 12,
          height: 12,
          child: Part('ns-dot$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
        );
      }

      final art = SizedBox(
        width: 220,
        height: 220,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part('ns-rings',
                  child: _layer(220, 220, [
                    SvgShape.circle(110, 110, 100, stroke: c.ink.withValues(alpha: .16), width: 1.5),
                    SvgShape.circle(110, 110, 62, stroke: c.ink.withValues(alpha: .12), width: 1.5),
                  ]))),
          // left: 110px; margin-left: −1px; top: 10px; 2 × 100, turning
          // about its bottom centre (the ring's centre).
          Positioned(
            left: 109,
            top: 10,
            width: 2,
            height: 100,
            child: Part('ns-arm',
                origin: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(1),
                    gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [c.accent.withValues(alpha: 0), c.accent], stops: const [.3, 1]),
                  ),
                )),
          ),
          for (var i = 0; i < dots.length; i++) dot(i),
          Positioned(left: 82, top: 82, child: Part('ns-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ns', size: 46, gap: 24);
    },
    intro: (c) {
      const t0 = 60, dur = 620;
      const degs = [40, 160, 262];
      return [
        _fadeIn('ns-rings', 0, 260),
        // One even turn (linear: a constant-speed pass), visible only while turning.
        Tk('ns-arm', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 360))], dur: dur, ease: Ease.linear, delay: t0),
        Tk('ns-arm', const [Kf(o: 0, off: 0), Kf(o: 1, off: .12), Kf(o: 1, off: .82, ease: Ease.exit), Kf(o: 0, off: 1)], dur: dur + 80, ease: Ease.linear, delay: t0),
        for (var i = 0; i < degs.length; i++) _popIn('ns-dot$i', t0 + jsRound(degs[i] / 360 * dur), Spring.soft, .6),
        _popIn('ns-mark', 520),
        ..._nameIn('ns', 560),
      ];
    },
  ),

  // 4 — Fuel Fill --------------------------------------------------------------
  SplashDef(
    id: 'aut-fuel-fill',
    cat: 'auto',
    sub: 'fuelprices',
    name: 'Fuel Fill',
    line: 'A droplet outline draws on and fills from the bottom with the brand colour; the logo shows inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Brimful', 'tagline': 'Fill up close to home', 'mark': 'pin', 'bg': '#f4f1ea', 'ink': '#1e2a35', 'accent': '#c96a1c', 'homeBg': '#fbfaf6', 'homeInk': '#1e2a35'},
    build: (c) {
      const d = 'M60 8C60 8 16 62 16 98a44 44 0 0 0 88 0C104 62 60 8 60 8z';
      final art = SizedBox(
        width: 120,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('ff-fill', child: _layer(120, 150, [SvgShape.path(d, fill: c.accent)]))),
          Positioned.fill(child: Part.builder('ff-line', builder: (_, v) => _layer(120, 150, [SvgShape.path(d, stroke: c.ink, width: 5)], v.draw))),
          Positioned(left: 38, top: 74, child: Part('ff-mark', child: c.mark(size: 44, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'ff', size: 48, gap: 26);
    },
    intro: (c) => [
      _draw('ff-line', 0, 420),
      // The level rises from the bottom (a clip, no height change).
      Tk('ff-fill', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 560, ease: Ease.inOut, delay: 180),
      Tk('ff-mark', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 560),
      ..._nameIn('ff', 520),
    ],
  ),

  // 5 — Station Board ----------------------------------------------------------
  SplashDef(
    id: 'aut-station-board',
    cat: 'auto',
    sub: 'fuelprices',
    name: 'Station Board',
    line: 'A roadside board\'s rows flip down one by one; the top row shows the app\'s figure.',
    uses: const ['brand', 'tagline', 'sale', 'categories', 'colours'],
    args: const {
      'brand': 'Pricepost',
      'tagline': 'Every pump\'s price, posted',
      'mark': 'pin',
      'sale': 'Pump 4',
      'categories': ['Petrol', 'Diesel', 'LPG'],
      'bg': '#eef1f4',
      'ink': '#17212c',
      'accent': '#e08a1e',
      'homeBg': '#f8fafb',
      'homeInk': '#17212c',
    },
    build: (c) {
      // `(c.a.categories || []).slice(0, 3)`, padded with '' to three.
      final cats = c.a.wordsOr(3, const ['', '', '']);
      Widget row(int i, String label, Widget value, bool top) => Part(
            'sb-row$i',
            origin: Alignment.topCenter,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: top ? cmix(c.bg, .12, c.ink) : null, borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Line(label, SplashFonts.sans(size: 15, weight: FontWeight.w600, height: 1, color: cmix(c.bg, .82, c.ink))),
                const SizedBox(width: 22),
                value,
              ]),
            ),
          );
      final blank = SizedBox(width: 58, height: 6, child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.bg, .30, c.ink), borderRadius: BorderRadius.circular(3))));
      // A flex column (rows stretched), at least 236 wide, padding 10; the
      // rows turn in the board's `perspective: 500px` (origin its centre).
      final board = ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 236),
        child: DecoratedBox(
          decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: IntrinsicWidth(
              child: Perspective(
                depth: 500,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  row(0, cats[0], Line(c.a.sale ?? '', SplashFonts.grotesk(size: 20, weight: FontWeight.w700, height: 1, color: c.accent)), true),
                  const SizedBox(height: 4),
                  row(1, cats[1], blank, false),
                  const SizedBox(height: 4),
                  row(2, cats[2], blank, false),
                ]),
              ),
            ),
          ),
        ),
      );
      return _col(c, Part('sb-board', child: board), pre: 'sb', size: 46, gap: 28);
    },
    intro: (c) => [
      Tk('sb-board', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      for (var i = 0; i < 3; i++) Tk('sb-row$i', const [Kf(o: 0, t: Tf(rotX: -90)), Kf(o: 1, t: Tf(rotX: 0))], dur: 380, ease: Ease.out, delay: 120 + i * 110),
      ..._nameIn('sb', 500),
    ],
  ),

  // 6 — Street Grid ------------------------------------------------------------
  SplashDef(
    id: 'aut-street-grid',
    cat: 'auto',
    sub: 'fuelprices',
    name: 'Street Grid',
    line: 'A faint street map comes into focus and the logo, in a round badge, scales in over its crossroads.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gridfuel', 'tagline': 'Fuel on the streets you drive', 'mark': 'pin', 'bg': '#fff6e9', 'ink': '#2c1f0c', 'accent': '#d2711a', 'homeBg': '#fffbf5', 'homeInk': '#2c1f0c'},
    build: (c) {
      // SVG's own stroke defaults: butt caps, miter joins.
      SvgShape line(String d, Color color, double w) => SvgShape.path(d, stroke: color, width: w, cap: StrokeCap.butt, join: StrokeJoin.miter);
      final shapes = <SvgShape>[
        line('M0 196 84 112 224 28', c.ink.withValues(alpha: .1), 7),
        for (var i = 1; i < 8; i++)
          line('M${i * 28} 0V224M0 ${i * 28}H224', i == 4 ? c.accent.withValues(alpha: .45) : c.ink.withValues(alpha: .13), i == 4 ? 5 : 2),
      ];
      final art = SizedBox(
        width: 224,
        height: 224,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('sg-grid', child: ClipRRect(borderRadius: BorderRadius.circular(32), child: _layer(224, 224, shapes)))),
          Positioned(
            left: 72,
            top: 72,
            width: 80,
            height: 80,
            child: Part('sg-badge',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [cssShadow(0, 0, 0, c.bg, spread: 8)]),
                  child: Center(child: c.mark(size: 44, color: c.bg)),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'sg', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('sg-grid', const [Kf(o: 0, t: Tf(s: 1.04), blur: 6), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 560, ease: Ease.out),
      _popIn('sg-badge', 300, Spring.soft, .9),
      ..._nameIn('sg', 500),
    ],
  ),

  // ===================== CAR COMPANION ========================================

  // 7 — Lock Click -------------------------------------------------------------
  SplashDef(
    id: 'aut-lock-click',
    cat: 'auto',
    sub: 'carcompanion',
    name: 'Lock Click',
    line: 'A padlock with the logo on it appears; its shackle lowers and closes with one small settle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lockstead', 'tagline': 'Lock up from anywhere', 'mark': 'car', 'bg': '#13161c', 'ink': '#eef1f6', 'accent': '#6cb8ff', 'homeBg': '#f5f7fa', 'homeInk': '#13161c'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('lc-shackle', child: _layer(120, 150, [SvgShape.path('M32 74V46a28 28 0 0 1 56 0v28', stroke: c.ink, width: 10)]))),
          Positioned(
            left: 10,
            top: 66,
            width: 100,
            height: 80,
            child: Part('lc-body',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
                  child: Center(child: c.mark(size: 48, color: c.bg)),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'lc', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('lc-body', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      // Shackle: fades in raised, lowers, dips 2 px past home and settles.
      Tk('lc-shackle', const [
        Kf(o: 0, t: Tf(y: -18), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -18), off: .3, ease: Ease.inOut),
        Kf(o: 1, t: Tf(y: 2), off: .78, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 80),
      ..._nameIn('lc', 500),
    ],
  ),

  // 8 — Climate Wash -----------------------------------------------------------
  SplashDef(
    id: 'aut-climate-wash',
    cat: 'auto',
    sub: 'carcompanion',
    name: 'Climate Wash',
    line: 'A soft glow behind the logo shifts slowly from warm amber to cool blue, like the cabin settling.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cabinair', 'tagline': 'The right cabin, before you go', 'mark': 'car', 'bg': '#101318', 'ink': '#f1f3f6', 'accent': '#5ab4f0', 'warm': '#f09a4a', 'homeBg': '#f4f6f9', 'homeInk': '#101318'},
    build: (c) {
      final warm = c.a.color('warm') ?? const Color(0xFFF09A4A);
      final art = SizedBox(
        width: 170,
        height: 170,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          // inset: 14px; border-radius: 50%; filter: blur(28px).
          Positioned.fill(
            left: 14,
            top: 14,
            right: 14,
            bottom: 14,
            child: Part.builder('cw-glow',
                builder: (_, v) => ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28, tileMode: TileMode.decal),
                      child: DecoratedBox(decoration: BoxDecoration(color: v.color ?? warm, shape: BoxShape.circle)),
                    )),
          ),
          Part('cw-mark', child: c.mark(size: 76, color: c.ink)),
        ]),
      );
      return _col(c, art, pre: 'cw', size: 48, gap: 24);
    },
    intro: (c) {
      final warm = c.a.color('warm') ?? const Color(0xFFF09A4A);
      return [
        Tk('cw-glow', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: .7, t: Tf(s: 1))], dur: 520, ease: Ease.out),
        Tk('cw-glow', [Kf(color: warm), Kf(color: warm, off: .2), Kf(color: c.accent)], dur: 820, ease: Ease.inOut),
        Tk('cw-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 160),
        ..._nameIn('cw', 480),
      ];
    },
  ),

  // 9 — Signal Arcs ------------------------------------------------------------
  SplashDef(
    id: 'aut-signal-arcs',
    cat: 'auto',
    sub: 'carcompanion',
    name: 'Signal Arcs',
    line: 'Three arcs draw outward above the logo, one after another, like a remote reaching the car.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Fobline', 'tagline': 'Your car, one tap away', 'mark': 'car', 'bg': '#0f1720', 'ink': '#eef3f8', 'accent': '#4fd1c5', 'homeBg': '#f4f8fa', 'homeInk': '#0f1720'},
    build: (c) {
      const cx = 90.0, cy = 112.0, radii = [34.0, 58.0, 82.0];
      String arc(double r) {
        const a = 50 * math.pi / 180;
        final x0 = (cx - math.sin(a) * r).toStringAsFixed(1), x1 = (cx + math.sin(a) * r).toStringAsFixed(1), y = (cy - math.cos(a) * r).toStringAsFixed(1);
        return 'M$x0 ${y}A${r.toInt()} ${r.toInt()} 0 0 1 $x1 $y';
      }

      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++)
            Positioned.fill(
                child: Part.builder('sa-arc$i',
                    builder: (_, v) => _layer(180, 180, [SvgShape.path(arc(radii[i]), stroke: c.accent.withValues(alpha: toFixed(1 - i * .25, 2)), width: 6)], v.draw))),
          Positioned(left: 54, top: 104, child: Part('sa-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sa', size: 48, gap: 20);
    },
    intro: (c) => [
      Tk('sa-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      for (var i = 0; i < 3; i++) _draw('sa-arc$i', 160 + i * 140, 320, Ease.out),
      ..._nameIn('sa', 540),
    ],
  ),

  // 10 — Battery Ring ----------------------------------------------------------
  SplashDef(
    id: 'aut-battery-ring',
    cat: 'auto',
    sub: 'carcompanion',
    name: 'Battery Ring',
    line: 'A ring draws round the logo and stops at the car\'s charge level; the reading fades in beneath.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Voltcove', 'tagline': 'Your charge, at a glance', 'mark': 'car', 'sale': '82% · 410 km', 'bg': '#0e1512', 'ink': '#eef6f1', 'accent': '#5fe08f', 'homeBg': '#f4f9f6', 'homeInk': '#0e1512'},
    build: (c) {
      final lvl = _level(c.a.sale);
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 176,
          height: 176,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('br-track', child: _layer(176, 176, [SvgShape.circle(88, 88, 80, stroke: c.ink.withValues(alpha: .14), width: 8)]))),
            // `rotate(-90 88 88)`: the level runs clockwise from 12 o'clock.
            Positioned.fill(
                child: Part.builder('br-arc',
                    builder: (_, v) => _layer(176, 176, [SvgShape.circle(88, 88, 80, stroke: c.accent, width: 8, start: -90, dash: _levelDash(lvl), dashOffset: v.v ?? 0, pathLength: 1)]))),
            Positioned(left: 54, top: 54, child: Part('br-mark', child: c.mark(size: 68, color: c.ink))),
          ]),
        ),
        const SizedBox(height: 16),
        Part('br-read', child: Line(c.a.sale ?? '', SplashFonts.sans(size: 16, weight: FontWeight.w600, height: 1.2, color: c.accent))),
      ]);
      return _col(c, art, pre: 'br', size: 48, gap: 20);
    },
    intro: (c) {
      final lvl = _level(c.a.sale);
      return [
        // The car first (it wakes), then the track, then the charge sweeps
        // round quickly and eases to a stop at the level, like a gauge.
        _popIn('br-mark', 0, Spring.soft, .8),
        _fadeIn('br-track', 100, 200),
        // Dash of the level's length; it starts just past hidden (cap included)
        // and draws round to the level.
        Moves.dashMove('br-arc', lvl + .03, 0, 200, 720, Ease.out),
        _fadeUp('br-read', 520, 300, 6),
        ..._nameIn('br', 580),
      ];
    },
  ),
];
