// Entertainment splashes B (variants/ent-b.js) — live TV and anime.
// Live TV is calm (quick, no bounce, 650–850 ms); anime is energetic but
// clean: no strobe, any pulse once, every luminance change over ≥ 150 ms.
// Frame 0 is background only, the name lands last and holds still.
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

// ---- Local helpers (the ent-b.js helpers) ----------------------------------------

/// ent-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// ent-b.js `col`: an object, the name, the tagline — centred on screen
/// (`.sp-col` with gap 0: the name [gap] below the art, the tagline 12 below
/// the name, then [after]).
Widget _col(SplashCtx c, Widget art, {String pre = 'x', double size = 48, double gap = 24, Widget? after}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ?after,
      ]),
    );

/// ent-b.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [Moves.blurIn('$pre-word', d, 360, 8), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// ent-b.js `cats(c, n)`.
List<String> _cats(SplashCtx c, int n) => ((c.a['categories'] as List?) ?? const []).cast<String>().take(n).toList();

/// ent-b.js `brush(x)`: a polygon whose right edge is ragged like a dry brush,
/// at [x] % across (same point count every frame, so it interpolates).
ClipPoly _brush(double x) {
  const j = [0, 4, -2, 5, -1, 4, -3, 2, 0];
  return ClipPoly.pct([
    (-.1, -.1),
    (x / 100, -.1),
    for (var i = 0; i < j.length; i++) ((x + j[i]) / 100, i / (j.length - 1)),
    (x / 100, 1.1),
    (-.1, 1.1),
  ]);
}

Widget _rbox(Color c, double r, [Widget? child]) => DecoratedBox(decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(r)), child: child);

final List<SplashDef> entertainmentB = [
  // ===================== LIVE TV ==============================================

  // 1 — Ticker Crawl -----------------------------------------------------------
  SplashDef(
    id: 'ent-ticker-crawl',
    cat: 'entertainment',
    sub: 'livetv',
    name: 'Ticker Crawl',
    line: 'A lower-third bar slides in with a short line crawling along it; the logo and name sit above it as the bar settles.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale', 'categories'],
    args: const {
      'brand': 'Northline',
      'tagline': 'Live TV, all day',
      'mark': 'paper',
      'sale': 'LIVE',
      'categories': ['News', 'Weather', 'Sports'],
      'bg': '#0e1630',
      'ink': '#ffffff',
      'accent': '#4dd0ff',
      'homeBg': '#f4f7fc',
      'homeInk': '#0e1630',
    },
    build: (c) {
      // The crawl line is centred on the whole bar (inset 0 66px mirrors the
      // badge) so the lower third stays balanced on the screen's centre line.
      // `white-space: nowrap` collapses the join's double spaces to one.
      final crawl = _cats(c, 3).join('  ·  ').replaceAll(RegExp(r'\s+'), ' ');
      final bar = Padding(
        padding: const EdgeInsets.only(top: 34),
        child: Part('tk-bar',
            child: SizedBox(
              width: 300,
              height: 40,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: ColoredBox(color: cmix(c.ink, .09, c.bg))),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      color: c.accent,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      alignment: Alignment.center,
                      child: Line(c.a.sale ?? 'LIVE', SplashFonts.sans(size: 12, weight: FontWeight.w700, height: 1, ls: .08, color: c.bg)),
                    ),
                  ),
                  Positioned(
                    left: 66,
                    right: 66,
                    top: 0,
                    bottom: 0,
                    child: ClipRect(
                      child: OverflowBox(
                        minWidth: 0,
                        maxWidth: double.infinity,
                        minHeight: 0,
                        child: Part('tk-line', child: Line(crawl, SplashFonts.sans(size: 13, weight: FontWeight.w600, height: 1, color: c.ink))),
                      ),
                    ),
                  ),
                ]),
              ),
            )),
      );
      return _col(c, Part('tk-mark', child: c.mark(size: 64, color: c.accent)), pre: 'tk', size: 46, after: bar);
    },
    intro: (c) => [
      // The bar slides in from the left edge and its reveal opens with it.
      Tk('tk-bar', const [
        Kf(o: 0, t: Tf(x: -48), clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 10)),
        Kf(o: 1, t: Tf(), clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 10)),
      ], dur: 460, ease: Ease.out),
      // The line crawls in from the right and comes to rest.
      Tk('tk-line', const [Kf(t: Tf(x: 220)), Kf(t: Tf())], dur: 720, ease: Ease.out, delay: 120),
      _fadeUp('tk-mark', 160, 360, 8),
      ..._nameIn('tk', 380),
    ],
  ),

  // 2 — Remote Ripple ----------------------------------------------------------
  SplashDef(
    id: 'ent-remote-ripple',
    cat: 'entertainment',
    sub: 'livetv',
    name: 'Remote Ripple',
    line: 'One soft ripple rises from the bottom edge like a remote signal and reaches the logo, which lights up.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Channelo',
      'tagline': 'Every channel, one tap',
      'mark': 'play',
      'bg': '#121a2e',
      'ink': '#ffffff',
      'accent': '#ffb547',
      'homeBg': '#f6f6fa',
      'homeInk': '#121a2e',
    },
    build: (c) {
      const r = 520.0;
      Widget ring(String part, double w) => Positioned(
            left: 195 - r,
            top: 844 - r,
            width: r * 2,
            height: r * 2,
            child: Part(part, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: w)))),
          );
      return Stack(fit: StackFit.expand, children: [
        StageBox(children: [ring('rr-a', 3), ring('rr-b', 2)]),
        _col(c, Part('rr-mark', child: c.mark(size: 76, color: c.accent)), pre: 'rr', size: 46),
      ]);
    },
    intro: (c) {
      Tk wave(String part, num delay, double peak) => Tk(part, [
            const Kf(t: Tf(s: .03), o: 0, off: 0),
            Kf(o: peak, off: .2),
            Kf(o: peak * .8, off: .7),
            const Kf(t: Tf(s: 1), o: 0, off: 1),
          ], dur: 680, ease: Ease.out, delay: delay);
      return [
        wave('rr-a', 0, .7),
        wave('rr-b', 90, .35),
        // The logo lights as the ripple arrives.
        Tk('rr-mark', const [Kf(o: 0, t: Tf(y: 10, s: .94)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 300),
        ..._nameIn('rr', 430),
      ];
    },
  ),

  // 3 — Guide Slide ------------------------------------------------------------
  SplashDef(
    id: 'ent-guide-slide',
    cat: 'entertainment',
    sub: 'livetv',
    name: 'Guide Slide',
    line: 'A TV-guide row of time slots slides sideways and stops on NOW, which lights up under the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Gridview',
      'tagline': 'What’s on, right now',
      'mark': 'monogram',
      'sale': 'NOW',
      'bg': '#0f1d24',
      'ink': '#ffffff',
      'accent': '#3ee0b0',
      'homeBg': '#f3f8f7',
      'homeInk': '#0f1d24',
    },
    build: (c) {
      final slots = ['19:00', '19:30', '20:00', c.a.sale ?? 'NOW', '21:00'];
      const w = 104.0, g = 8.0, now = 3;
      final cellBg = cmix(c.ink, .09, c.bg), cellInk = cmix(c.ink, .78, c.bg);
      // The wrapper is 358 wide; the NOW cell's centre sits on its centre.
      const left = 179 - (now * (w + g) + w / 2);
      final row = Padding(
        padding: const EdgeInsets.only(top: 36),
        child: SizedBox(
          width: 358,
          height: 44,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 177, top: -12, width: 4, height: 8, child: Part('gs-tick', child: _rbox(c.accent, 2))),
            Positioned(
              left: left,
              top: 0,
              width: slots.length * (w + g),
              height: 44,
              child: Part('gs-row',
                  child: Stack(clipBehavior: Clip.none, children: [
                    for (var i = 0; i < slots.length; i++)
                      Positioned(
                        left: i * (w + g),
                        top: 0,
                        width: w,
                        height: 44,
                        child: Part.builder('gs-c$i',
                            builder: (_, v) => _rbox(
                                  v.color ?? cellBg,
                                  10,
                                  Center(child: Line(slots[i], SplashFonts.sans(size: 14, weight: FontWeight.w600, height: 1, ls: .02, color: v.color2 ?? cellInk))),
                                )),
                      ),
                  ])),
            ),
          ]),
        ),
      );
      return _col(c, Part('gs-mark', child: c.mark(size: 60, color: c.ink)), pre: 'gs', size: 46, after: row);
    },
    intro: (c) {
      const shift = 3 * 112.0;
      return [
        Tk('gs-row', const [Kf(o: 0, t: Tf(x: shift)), Kf(o: 1, t: Tf(x: shift - 60), off: .2), Kf(o: 1, t: Tf())], dur: 700, ease: Ease.out),
        // The slots it passes fade as they leave the screen.
        Tk('gs-c0', const [Kf(o: 1), Kf(o: 0)], dur: 300, ease: Ease.out, delay: 120),
        Tk('gs-c1', const [Kf(o: 1), Kf(o: 0)], dur: 320, ease: Ease.out, delay: 260),
        // NOW lights up once the row stops (color-mix → a colour: Oklab, as Chrome).
        Tk('gs-c3', [
          Kf(color: cmix(c.ink, .09, c.bg), color2: cmix(c.ink, .78, c.bg)),
          Kf(color: c.accent, color2: c.bg),
        ], dur: 260, ease: Ease.out, delay: 560, oklab: true),
        Tk('gs-tick', const [Kf(o: 0, t: Tf(y: -6)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: 580),
        _fadeUp('gs-mark', 140, 340, 8),
        ..._nameIn('gs', 400),
      ];
    },
  ),

  // 4 — Picture in Picture -----------------------------------------------------
  SplashDef(
    id: 'ent-picture-in-picture',
    cat: 'entertainment',
    sub: 'livetv',
    name: 'Picture in Picture',
    line: 'A small video window appears in the bottom corner and grows into a centred card holding the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Twinview',
      'tagline': 'Keep watching, anywhere',
      'mark': 'play',
      'bg': '#16131f',
      'ink': '#ffffff',
      'accent': '#8a96ff',
      'homeBg': '#f6f5fb',
      'homeInk': '#16131f',
    },
    build: (c) {
      const size = Size(212, 132);
      final card = Part('pp-card',
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: cssLinear(135, size, [cmix(c.accent, .55, c.bg), cmix(c.accent, .22, c.bg)]),
                boxShadow: [cssShadow(0, 18, 40, const Color.fromRGBO(0, 0, 0, .35))],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 72, top: 32, child: Part('pp-mark', child: c.mark(size: 68, color: c.ink))),
                  Positioned(left: 14, right: 14, bottom: 12, height: 4, child: _rbox(cmix(c.ink, .25, transparent), 2)),
                  Positioned(left: 14, width: 184, bottom: 12, height: 4, child: Part('pp-prog', origin: Alignment.centerLeft, child: _rbox(c.ink, 2))),
                ]),
              ),
            ),
          ));
      return _col(c, card, pre: 'pp', size: 46, gap: 28);
    },
    intro: (c) => [
      // A small window shows in the corner, then grows to the centre.
      Tk('pp-card', const [
        Kf(o: 0, t: Tf(x: 104, y: 300, s: .38), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: 104, y: 300, s: .38), off: .22, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 660, ease: Ease.linear),
      Tk('pp-prog', const [Kf(t: Tf(sx: .08)), Kf(t: Tf(sx: .42))], dur: 700, ease: Ease.out, delay: 40),
      Tk('pp-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 400),
      ..._nameIn('pp', 460),
    ],
  ),

  // ===================== ANIME ================================================

  // 5 — Speed Lines ------------------------------------------------------------
  SplashDef(
    id: 'ent-speed-lines',
    cat: 'entertainment',
    sub: 'anime',
    name: 'Speed Lines',
    line: 'Radial speed lines rush in toward the centre and clear, leaving the logo; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Kazeru',
      'tagline': 'New episodes every week',
      'mark': 'star',
      'bg': '#120a24',
      'ink': '#ffffff',
      'accent': '#ff6fb5',
      'homeBg': '#fbf7ff',
      'homeInk': '#120a24',
    },
    build: (c) {
      const n = 28;
      final art = SizedBox(
        width: 84,
        height: 84,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < n; i++)
            () {
              final a = (i / n) * 360 + (i % 3) * 4, w = 2.0 + (i % 3), len = 110.0 + (i * 37) % 90;
              // A 0 × 0 box at the centre turned [a]°: the line's left middle
              // is the turning point.
              return Positioned(
                left: 42,
                top: 42 - w / 2,
                width: len,
                height: w,
                child: Transform(
                  alignment: Alignment.centerLeft,
                  transform: Matrix4.rotationZ(a * math.pi / 180),
                  child: Part('sl-ln$i', origin: Alignment.centerLeft, child: _rbox(i % 4 != 0 ? c.ink : c.accent, w / 2)),
                ),
              );
            }(),
          Positioned.fill(child: Part('sl-mark', child: c.mark(size: 84, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sl', size: 50, gap: 26);
    },
    intro: (c) => [
      for (var i = 0; i < 28; i++)
        Tk('sl-ln$i', const [
          Kf(t: Tf(x: 460, sx: .5), o: 0, off: 0),
          Kf(o: .75, off: .3),
          Kf(t: Tf(x: 96, sx: 1), o: 0, off: 1),
        ], dur: 520, ease: Ease.out, delay: (i * 53) % 150),
      // One pop as the lines clear (a single pulse, ≥ 150 ms).
      Tk('sl-mark', const [Kf(o: 0, t: Tf(s: 1.18)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 320),
      ..._nameIn('sl', 470),
    ],
  ),

  // 6 — Petal Drift ------------------------------------------------------------
  SplashDef(
    id: 'ent-petal-drift',
    cat: 'entertainment',
    sub: 'anime',
    name: 'Petal Drift',
    line: 'Four petals drift in on a diagonal while the name is revealed by a brush-edged wipe.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Hanaori',
      'tagline': 'Seasonal anime, simulcast',
      'mark': 'star',
      'bg': '#fdf1f4',
      'ink': '#3a1530',
      'accent': '#ec7fa0',
      'homeBg': '#fffafb',
      'homeInk': '#3a1530',
    },
    build: (c) {
      // Resting spots around the name (stage px), away from the text.
      const spots = [
        [58.0, 318.0, -24.0, 1.0],
        [300.0, 350.0, 32.0, .8],
        [96.0, 512.0, 18.0, .7],
        [290.0, 486.0, -40.0, 1.1],
      ];
      return Stack(fit: StackFit.expand, children: [
        StageBox(children: [
          for (var i = 0; i < spots.length; i++)
            Positioned(
              left: spots[i][0],
              top: spots[i][1],
              width: 26,
              height: 18,
              child: Part('pd-p$i',
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationZ(spots[i][2] * math.pi / 180)..scaleByDouble(spots[i][3], spots[i][3], 1, 1),
                    child: SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 26, 18),
                      width: 26,
                      height: 18,
                      shapes: [SvgShape.path('M1 9C6 1 18 0 25 6c-3 1-3 5 0 6C18 18 6 17 1 9Z', fill: c.accent, opacity: i.isOdd ? .65 : .9)],
                    ),
                  )),
            ),
        ]),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('pd-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54))),
            const SizedBox(height: 14),
            Part('pd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++)
        Tk('pd-p$i', const [
          Kf(o: 0, t: Tf(x: -110, y: -140, rot: -70)),
          Kf(o: 1, t: Tf(x: -40, y: -52, rot: -24), off: .4),
          Kf(o: 1, t: Tf()),
        ], dur: 780, ease: Ease.out, delay: i * 70),
      Tk('pd-word', [Kf(clip: _brush(-12)), Kf(clip: _brush(112))], dur: 560, ease: Ease.inOut, delay: 260),
      Tk('pd-word', const [Kf(t: Tf(x: -8), o: 0), Kf(o: 1, off: .25), Kf(t: Tf(), o: 1)], dur: 560, ease: Ease.out, delay: 260),
      _fadeUp('pd-tag', 640, 300, 6),
    ],
  ),

  // 7 — Brush Stroke -----------------------------------------------------------
  SplashDef(
    id: 'ent-brush-stroke',
    cat: 'entertainment',
    sub: 'anime',
    name: 'Brush Stroke',
    line: 'One ink brush stroke wipes across the screen and the wordmark is revealed on it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Sumiko',
      'tagline': 'Stories in every frame',
      'mark': 'star',
      'bg': '#14101a',
      'ink': '#ffffff',
      'accent': '#c8283c',
      'homeBg': '#fbf8fa',
      'homeInk': '#14101a',
    },
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
          width: 340,
          height: 96,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            Positioned(
              left: 0,
              top: 0,
              width: 340,
              height: 96,
              child: Part('bs-stroke',
                  child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 340, 96), width: 340, height: 96, shapes: [
                    SvgShape.path('M10 52C36 22 118 14 206 16S322 24 334 34c4 10-6 22-26 30-50 18-150 22-238 22-34 0-58-6-64-14-6-8-2-14 4-20Z', fill: c.accent),
                    SvgShape.path('M40 30C110 22 220 20 300 28M30 74C120 80 230 76 300 62', stroke: c.bg, width: 2, opacity: .28),
                  ])),
            ),
            Part('bs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
          ]),
        ),
        const SizedBox(height: 6),
        Part('bs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) => [
      Tk('bs-stroke', [
        Kf(clip: ClipInset.pct(-.1, 1, -.1, -.04), t: const Tf(x: -14)),
        Kf(clip: ClipInset.pct(-.1, -.04, -.1, -.04), t: const Tf()),
      ], dur: 540, ease: Ease.inOut),
      Tk('bs-word', [
        Kf(clip: ClipInset.pct(-.2, 1, -.2, -.1), o: 0),
        Kf(clip: ClipInset.pct(-.2, -.1, -.2, -.1), o: 1),
      ], dur: 460, ease: Ease.inOut, delay: 200),
      Tk('bs-word', const [Kf(t: Tf(x: -10)), Kf(t: Tf())], dur: 520, ease: Ease.out, delay: 200),
      _fadeUp('bs-tag', 600, 300, 6),
    ],
  ),

  // 8 — Seal Stamp -------------------------------------------------------------
  SplashDef(
    id: 'ent-seal-stamp',
    cat: 'entertainment',
    sub: 'anime',
    name: 'Seal Stamp',
    line: 'A square seal stamps down (1.15 → 1) with a tiny settle and a faint ink ring; the name sits below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Shirube',
      'tagline': 'Your anime, catalogued',
      'mark': 'star',
      'bg': '#f4ede2',
      'ink': '#2a1a14',
      'accent': '#c7362f',
      'homeBg': '#fbf8f3',
      'homeInk': '#2a1a14',
    },
    build: (c) {
      final art = SizedBox(
        width: 116,
        height: 116,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -4,
            top: -4,
            right: -4,
            bottom: -4,
            child: Part('ss-ring',
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: c.accent, width: 2)))),
          ),
          Positioned.fill(
            child: Part('ss-seal',
                child: _rbox(
                    c.accent,
                    12,
                    Stack(alignment: Alignment.center, children: [
                      Positioned(
                        left: 7,
                        top: 7,
                        right: 7,
                        bottom: 7,
                        child: Opacity(
                          opacity: .75,
                          child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), border: Border.all(color: c.bg, width: 2))),
                        ),
                      ),
                      c.mark(size: 62, color: c.bg),
                    ]))),
          ),
        ]),
      );
      return _col(c, art, pre: 'ss', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('ss-seal', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
      Tk('ss-seal', const [
        Kf(t: Tf(s: 1.15, rot: -6), off: 0, ease: Ease.out),
        Kf(t: Tf(s: .985, rot: -3), off: .62, ease: Ease.out),
        Kf(t: Tf(s: 1, rot: -3), off: 1),
      ], dur: 560, ease: Ease.linear),
      // A faint ink ring spreads once as it presses.
      Tk('ss-ring', const [
        Kf(o: 0, t: Tf(s: .96, rot: -3), off: 0),
        Kf(o: .35, off: .3),
        Kf(o: 0, t: Tf(s: 1.16, rot: -3), off: 1),
      ], dur: 460, ease: Ease.out, delay: 260),
      ..._nameIn('ss', 400),
    ],
  ),

  // 9 — Eyecatch Split ---------------------------------------------------------
  SplashDef(
    id: 'ent-eyecatch-split',
    cat: 'entertainment',
    sub: 'anime',
    name: 'Eyecatch Split',
    line: 'Two colour halves meet on a diagonal, then slide apart to show the logo, like an eyecatch card.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Kirameki',
      'tagline': 'Next episode, right after this',
      'mark': 'spark',
      'bg': '#101018',
      'ink': '#ffffff',
      'accent': '#ffd23f',
      'homeBg': '#fafaf6',
      'homeInk': '#101018',
    },
    build: (c) {
      Widget half(String part, List<(double, double)> poly, Color fill) =>
          Positioned.fill(child: Part(part, child: ShapeClip(ClipPoly.pct(poly), child: ColoredBox(color: fill))));
      return Stack(fit: StackFit.expand, children: [
        _col(c, Part('ec-mark', child: c.mark(size: 80, color: c.accent)), pre: 'ec', size: 48, gap: 26),
        half('ec-a', const [(0, 0), (1, 0), (1, .4), (0, .6)], c.accent),
        half('ec-b', const [(0, .6), (1, .4), (1, 1), (0, 1)], cmix(c.accent, .3, c.ink)),
      ]);
    },
    intro: (c) {
      Tk part(String p, Tf from, Tf to) => Tk(p, [
            Kf(t: from, o: 0, off: 0, ease: Ease.out),
            const Kf(o: 1, off: .2, ease: Ease.out),
            const Kf(t: Tf(), o: 1, off: .36),
            const Kf(t: Tf(), off: .44, ease: Ease.inOut),
            Kf(t: to, off: 1),
          ], dur: 800, ease: Ease.linear);
      return [
        part('ec-a', const Tf(xp: -.12, yp: -.7), const Tf(xp: -.14, yp: -.84)),
        part('ec-b', const Tf(xp: .12, yp: .7), const Tf(xp: .14, yp: .84)),
        Tk('ec-mark', const [Kf(o: 0, t: Tf(s: .9, rot: -12)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 400),
        ..._nameIn('ec', 520),
      ];
    },
  ),

  // 10 — Orb Charge ------------------------------------------------------------
  SplashDef(
    id: 'ent-orb-charge',
    cat: 'entertainment',
    sub: 'anime',
    name: 'Orb Charge',
    line: 'Small sparks gather into a glowing orb, which swells once and holds the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Hoshibi',
      'tagline': 'Charge up the next episode',
      'mark': 'star',
      'bg': '#0b0a1f',
      'ink': '#ffffff',
      'accent': '#7ad8ff',
      'homeBg': '#f6f8ff',
      'homeInk': '#0b0a1f',
    },
    build: (c) {
      // radial-gradient(circle at 38% 34%, …): the default size is the
      // farthest corner — from (42.56, 38.08) in the 112 orb, 101.4 px.
      const d = 112.0;
      final far = cssCircleFarthest(const Size(d, d), const Offset(.38, .34));
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 12; i++)
            () {
              final s = 5.0 + (i % 3) * 2;
              return Positioned(
                left: 60 - s / 2,
                top: 60 - s / 2,
                width: s,
                height: s,
                child: Part('oc-dot$i', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent))),
              );
            }(),
          Positioned(
            left: 4,
            top: 4,
            right: 4,
            bottom: 4,
            child: Part('oc-orb',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(.38 * 2 - 1, .34 * 2 - 1),
                      radius: far / d,
                      colors: [cmix(c.accent, .55, const Color(0xFFFFFFFF)), c.accent, cmix(c.accent, .7, c.bg)],
                      stops: const [0, .6, 1],
                    ),
                    boxShadow: [cssShadow(0, 0, 36, cmix(c.accent, .55, transparent))],
                  ),
                  child: Center(child: Part('oc-mark', child: c.mark(size: 60, color: c.bg))),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'oc', size: 48, gap: 28);
    },
    intro: (c) => [
      for (var i = 0; i < 12; i++)
        () {
          // data-x / data-y: the spark's start, toFixed(1).
          final a = (i / 12) * math.pi * 2 + .3, r = 118.0 + (i % 3) * 22;
          return Tk('oc-dot$i', [
            Kf(o: 0, t: Tf(x: toFixed(math.cos(a) * r), y: toFixed(math.sin(a) * r)), off: 0),
            const Kf(o: 1, off: .35),
            const Kf(o: 0, t: Tf(s: .6), off: 1),
          ], dur: 460, ease: Ease.out, delay: (i % 4) * 30);
        }(),
      // The orb charges small, then swells once to full size.
      Tk('oc-orb', const [
        Kf(o: 0, t: Tf(s: .18), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .42), off: .4, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 600, ease: Ease.linear, delay: 140),
      Tk('oc-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 520),
      ..._nameIn('oc', 580),
    ],
  ),
];
