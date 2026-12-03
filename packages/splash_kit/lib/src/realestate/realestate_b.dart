// Real estate splashes B (variants/est-b.js) — rent a place (5) and agents &
// selling (5). Same engine and rules as every set: frame 0 is background
// only, intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Real estate is calm and plain: rent may bounce a little, agents stay sober;
// the only figure is the app's `sale`, shown as decoration (no claims, no
// urgency, no people, no loops).

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the est-b.js helpers) -------------------------------------

/// est-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// est-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// est-b.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// est-b.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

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

/// `nameIn(c, pre, d, dn = 360)`: the name blurs in 8 px up, the tagline
/// rises 6 px 80 ms later.
List<Tk> _nameIn(String pre, num d, [int dn = 360]) => [_blurIn('$pre-word', d, dn), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, [double radius = 0]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))));

/// Dial Arc's five ticks, `toFixed(1)` as the HTML writes them.
String _daTicks() {
  final out = StringBuffer();
  for (final t in const [0, .25, .5, .75, 1]) {
    final a = math.pi * (1 - t);
    const r0 = 70.0, r1 = 78.0;
    String f(double v) => v.toStringAsFixed(1);
    out.write('M${f(110 + math.cos(a) * r0)} ${f(120 - math.sin(a) * r0)}L${f(110 + math.cos(a) * r1)} ${f(120 - math.sin(a) * r1)}');
  }
  return out.toString();
}

final List<SplashDef> realestateB = [
  // ===================== RENT A PLACE =========================================

  // 1 — Window Light -----------------------------------------------------------
  SplashDef(
    id: 'est-window-light',
    cat: 'realestate',
    sub: 'homerent',
    name: 'Window Light',
    line: 'A window frame draws on and its panes fill with warm light from the sill up; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lamplease', 'tagline': 'Rooms with the lights on', 'mark': 'key', 'bg': '#1d1a2e', 'ink': '#fbf4e6', 'accent': '#ffb85c', 'homeBg': '#faf6ee', 'homeInk': '#1d1a2e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 128, 156);
      final art = SizedBox(
        width: 128,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 7,
            top: 7,
            width: 114,
            height: 136,
            child: Part('wl-light',
                origin: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [c.accent, cmix(c.accent, .55, const Color(0xFFFFFFFF))]),
                    boxShadow: [cssShadow(0, 0, 36, cmix(c.accent, .45, transparent))],
                  ),
                )),
          ),
          // The frame: the rect's own butt cap at the drawn end, round joins.
          Positioned.fill(
            child: Part.builder('wl-frame',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      SvgShape.rect(4, 4, 120, 142, rx: 6, stroke: c.ink, width: 5, cap: StrokeCap.butt),
                    ])),
          ),
          // No stroke-linecap on the bars: SVG's butt.
          Positioned.fill(
            child: Part('wl-bars', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M64 6V144M6 75H122', stroke: c.ink, width: 4, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          Positioned.fill(
            child: Part('wl-sill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M-8 151H136', stroke: c.ink, width: 5)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'wl', size: 48);
    },
    intro: (c) => [
      _draw('wl-frame', 0, 380, Ease.out),
      _fadeIn('wl-sill', 60, 280),
      _fadeIn('wl-bars', 200, 260),
      // The light rises from the sill: one track for scale + opacity.
      Tk('wl-light', const [Kf(o: 0, t: Tf(sy: 0)), Kf(o: 1, t: Tf(sy: .08), off: .1), Kf(o: 1, t: Tf(sy: 1))], dur: 520, ease: Ease.out, delay: 240),
      ..._nameIn('wl', 500),
    ],
  ),

  // 2 — Box Pop ----------------------------------------------------------------
  SplashDef(
    id: 'est-box-pop',
    cat: 'realestate',
    sub: 'homerent',
    name: 'Box Pop',
    line: 'A moving box drops in with a small bounce, its two flaps fold open and the logo rises out of it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Boxday', 'tagline': 'Move in on your schedule', 'mark': 'key', 'bg': '#fff1e0', 'ink': '#3a2414', 'accent': '#d9733a', 'homeBg': '#fffaf3', 'homeInk': '#3a2414'},
    build: (c) {
      Widget flap(String name, double x, Alignment origin) => Positioned(
            left: x,
            top: 66,
            width: 55,
            height: 8,
            child: Part(name, origin: origin, child: _box(55, 8, cmix(c.accent, .78, const Color(0xFF000000)), 2)),
          );
      final art = Part(
        'bp-drop',
        child: SizedBox(
          width: 150,
          height: 146,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 43, top: 2, child: Part('bp-mark', child: c.mark(size: 64, color: c.ink))),
            Positioned.fill(
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 150, 146), shapes: [
                SvgShape.rect(20, 70, 110, 74, rx: 4, fill: c.accent),
                SvgShape.path('M75 70V96', stroke: cmix(c.accent, .7, const Color(0xFFFFFFFF)), width: 10, cap: StrokeCap.butt, join: StrokeJoin.miter),
                SvgShape.path('M36 126H64', stroke: cmix(c.accent, .7, const Color(0xFF000000)), width: 4),
              ]),
            ),
            flap('bp-fl', 20, Alignment.centerLeft),
            flap('bp-fr', 75, Alignment.centerRight),
          ]),
        ),
      );
      return _col(c, art, pre: 'bp', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('bp-drop', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
      Tk('bp-drop', const [Kf(t: Tf(y: -64)), Kf(t: Tf())], spring: Spring.soft),
      Tk('bp-fl', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -148))], dur: 380, ease: Ease.out, delay: 340),
      Tk('bp-fr', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 148))], dur: 380, ease: Ease.out, delay: 380),
      // The logo rises from behind the box's front (the box covers its start).
      Tk('bp-mark', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 460),
      ..._nameIn('bp', 560),
    ],
  ),

  // 3 — Rent Tag ---------------------------------------------------------------
  SplashDef(
    id: 'est-rent-tag',
    cat: 'realestate',
    sub: 'homerent',
    name: 'Rent Tag',
    line: 'A tag slides in from the side carrying the listing, tilts level, and the name lands under it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Leasely', 'tagline': 'Rentals with the price up front', 'mark': 'tag', 'bg': '#e9f1ee', 'ink': '#14332b', 'accent': '#1f8a66', 'homeBg': '#f6faf8', 'homeInk': '#14332b', 'sale': '2 bed · garden'},
    build: (c) {
      // clip-path: polygon(20px 0, 100% 0, 100% 100%, 20px 100%, 0 50%).
      const shape = ClipPoly([
        (Len(20), Len(0)),
        (Len.pct(1), Len(0)),
        (Len.pct(1), Len.pct(1)),
        (Len(20), Len.pct(1)),
        (Len(0), Len.pct(.5)),
      ]);
      // margin-left: 8px in a centred column: the tag sits 4 px right.
      final art = Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Part(
          'rn-tag',
          origin: Alignment.centerLeft,
          child: ShapeClip(
            shape,
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(10)),
              child: SizedBox(
                height: 54,
                child: Stack(children: [
                  Positioned(left: 16, top: 22, child: _box(10, 10, c.accent, 5)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(40, 0, 24, 0),
                    child: Center(widthFactor: 1, child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 21, weight: FontWeight.w600, color: c.bg, height: 1))),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
      return _col(c, art, pre: 'rt', size: 50, gap: 30);
    },
    intro: (c) => [
      Tk('rn-tag', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out),
      Tk('rn-tag', const [Kf(t: Tf(x: -150, rot: -9)), Kf(t: Tf())], spring: Spring.soft),
      ..._nameIn('rt', 480),
    ],
  ),

  // 4 — Dots Gather ------------------------------------------------------------
  SplashDef(
    id: 'est-dots-gather',
    cat: 'realestate',
    sub: 'homerent',
    name: 'Dots Gather',
    line: 'Scattered dots drift together onto the city name, which settles under the brand.',
    uses: const ['brand', 'tagline', 'city', 'colours'],
    args: const {'brand': 'Nearwalk', 'tagline': 'Rentals by the neighbourhood', 'mark': 'pin', 'bg': '#f6efe7', 'ink': '#2a1e3d', 'accent': '#b4472f', 'homeBg': '#fbf8f4', 'homeInk': '#2a1e3d', 'city': 'Lisbon'},
    build: (c) {
      const n = 14;
      final city = Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
        // The dots hang on a zero-size box at the centre of the city line.
        Positioned.fill(
          child: Center(
            child: SizedBox(
              width: 0,
              height: 0,
              child: Stack(clipBehavior: Clip.none, children: [
                for (var i = 0; i < n; i++) Positioned(left: -4, top: -4, width: 8, height: 8, child: Part('dg-dot$i', child: _box(8, 8, c.accent, 4))),
              ]),
            ),
          ),
        ),
        Part('dg-city', child: Line((c.a['city'] as String?) ?? '', SplashFonts.grotesk(size: 14, weight: FontWeight.w600, color: c.accent, height: 20 / 14, ls: .16), upper: true)),
      ]);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('dg-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
          const SizedBox(height: 12),
          Part('dg-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 22),
          city,
        ]),
      );
    },
    intro: (c) {
      const n = 14;
      return [
        for (var i = 0; i < n; i++) ...() {
          final ang = (i / n) * math.pi * 2 + .4, r = 120 + (i % 3) * 14;
          final x0 = toFixed(math.cos(ang) * r), y0 = toFixed(math.sin(ang) * r * .9);
          final x1 = toFixed((i / (n - 1) - .5) * 70), y1 = i.isOdd ? 3.0 : -3.0;
          return [
            Tk('dg-dot$i', [Kf(t: Tf(x: x0, y: y0)), Kf(t: Tf(x: x1, y: y1, s: .6))], dur: 520, ease: Ease.out, delay: i * 18),
            // One opacity track: in, hold, out as the word takes their place.
            Tk('dg-dot$i', const [Kf(o: 0, off: 0), Kf(o: 1, off: .22), Kf(o: 1, off: .72), Kf(o: 0, off: 1)], dur: 640, ease: Ease.linear, delay: i * 18),
          ];
        }(),
        _blurIn('dg-city', 440, 320, 4),
        ..._nameIn('dg', 540),
      ];
    },
  ),

  // 5 — Count Up ---------------------------------------------------------------
  SplashDef(
    id: 'est-count-up',
    cat: 'realestate',
    sub: 'homerent',
    name: 'Count Up',
    line: 'Under the logo the listing types in one character at a time, then the name settles below it.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Keyfolio', 'tagline': 'Every rent, in plain sight', 'mark': 'key', 'bg': '#10263a', 'ink': '#eef5fb', 'accent': '#6cc3ff', 'homeBg': '#f4f8fb', 'homeInk': '#10263a', 'sale': 'Flat 4B · 2 bed'},
    build: (c) {
      final chars = (c.a.sale ?? '').characters.toList();
      final style = SplashFonts.grotesk(size: 28, weight: FontWeight.w600, color: c.accent, height: 1);
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('cu-mark', child: c.mark(size: 64, color: c.ink)),
        const SizedBox(height: 20),
        // Each character its own inline-block (no kerning across them).
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < chars.length; i++) Part('cu-ch$i', child: Text(chars[i], style: style, maxLines: 1, softWrap: false)),
        ]),
      ]);
      return _col(c, art, pre: 'cu', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      final n = (c.a.sale ?? '').characters.length;
      final step = n > 1 ? math.min(34.0, 340 / (n - 1)) : 0.0;
      return [
        _fadeUp('cu-mark', 0, 340, 8),
        for (var i = 0; i < n; i++) Tk('cu-ch$i', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 160, ease: Ease.out, delay: 150 + i * step),
        ..._nameIn('cu', 560),
      ];
    },
  ),

  // ===================== AGENTS & SELLING =====================================

  // 6 — Sign Post --------------------------------------------------------------
  SplashDef(
    id: 'est-sign-post',
    cat: 'realestate',
    sub: 'agents',
    name: 'Sign Post',
    line: 'A sign frame rises, its arm reaches across, and a board swings in on two hooks with the name printed on it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Signpath', 'tagline': 'Local agents, plain advice', 'mark': 'pin', 'bg': '#f4f1ea', 'ink': '#1d2b24', 'accent': '#2e7d5b', 'homeBg': '#fbfaf6', 'homeInk': '#1d2b24'},
    build: (c) {
      Widget post(int i, {double? left, double? right}) => Positioned(
            left: left,
            right: right,
            top: 4,
            bottom: -22,
            width: 8,
            child: Part('sg-post$i', origin: Alignment.bottomCenter, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(3)))),
          );
      Widget hook({double? left, double? right}) => Positioned(left: left, right: right, top: 2, width: 3, height: 36, child: _box(3, 36, c.ink, 2));
      // The name is printed on the board (`data-fit-box`): engine.js keeps a
      // long name, and the nowrap tagline, to the board's width less its
      // padding (260 − 2 × 16 = 228, the border not taken off), centred. The
      // horizontal padding is 16 here with the 3 px border painted inside
      // it, so the lines get exactly that room. `Line` sets the app's name
      // (and tagline) smaller to the room it is given, as fitName sets the
      // font size; not in a FitWidth, which lays its child out unbounded
      // (a Line there keeps to the sample's width and shrinks too far).
      final board = SizedBox(
        width: 260,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: cmix(c.ink, .04, c.bg),
            border: Border.all(color: c.ink, width: 3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 3 + 24, 16, 22 + 3),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part('sg-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 40))),
              const SizedBox(height: 12),
              Part('sg-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
            ]),
          ),
        ),
      );
      // `.sg-swing` turns about 50% 8px: the part's box starts 8 px down the
      // swing (nothing is drawn above that), so its top centre is the pivot
      // whatever the board's height. Its padding-top 44 → 36, the hooks'
      // top 10 → 2.
      final swing = Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Part(
          'sg-swing',
          origin: Alignment.topCenter,
          child: Stack(clipBehavior: Clip.none, children: [
            hook(left: 36),
            hook(right: 36),
            Padding(padding: const EdgeInsets.only(top: 36), child: board),
          ]),
        ),
      );
      return Center(
        child: SizedBox(
          width: 260,
          child: Stack(clipBehavior: Clip.none, children: [
            post(0, left: -26),
            post(1, right: -26),
            Positioned(
              left: -26,
              right: -26,
              top: 4,
              height: 7,
              child: Part('sg-arm', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(3)))),
            ),
            swing,
          ]),
        ),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++)
        Tk('sg-post$i', const [Kf(o: 0, t: Tf(sy: 0)), Kf(o: 1, t: Tf(sy: .1), off: .12), Kf(o: 1, t: Tf(sy: 1))], dur: 380, ease: Ease.out, delay: i * 40),
      Tk('sg-arm', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: .1), off: .12), Kf(o: 1, t: Tf(sx: 1))], dur: 360, ease: Ease.out, delay: 220),
      Tk('sg-swing', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 400),
      Tk('sg-swing', const [Kf(t: Tf(rot: 9)), Kf(t: Tf())], spring: Spring.soft, delay: 400),
      _fadeIn('sg-word', 600, 300),
      _fadeUp('sg-tag', 680, 260, 6),
    ],
  ),

  // 7 — Stamp Settle -----------------------------------------------------------
  SplashDef(
    id: 'est-stamp-settle',
    cat: 'realestate',
    sub: 'agents',
    name: 'Stamp Settle',
    line: 'The logo in a round seal presses down once and a single ring ripples out from it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sealhouse', 'tagline': 'Your sale, handled with care', 'mark': 'house', 'bg': '#0f1f33', 'ink': '#f3f6fa', 'accent': '#e6b85c', 'homeBg': '#f6f8fb', 'homeInk': '#0f1f33'},
    build: (c) {
      // `inset: 9px` inside the seal's 4 px border: a 106 px circle at 13.
      // Its `border: 1.5px dashed`: Chrome does not follow its best-gap rule
      // for borders this thin (PORTING, games_e Friends Orbit: 144 px →
      // 90 dashes of ~3 px); matched by eye on the frame — dashes of 3 px
      // spread evenly, a period near 5 px (66 on 2π · 52.25 ≈ 328 px).
      const rr = 53 - .75, n = 66;
      const per = 2 * math.pi * rr / n;
      final dashed = SvgPaint(
          viewBox: const Rect.fromLTWH(0, 0, 106, 106),
          width: 106,
          height: 106,
          shapes: [SvgShape.circle(53, 53, rr, stroke: cmix(c.accent, .6, transparent), width: 1.5, cap: StrokeCap.butt, start: -90, dash: const [3, per - 3])]);
      final art = SizedBox(
        width: 132,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ss-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
          ),
          Positioned.fill(
            child: Part(
              'ss-seal',
              child: DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 4)),
                child: Stack(alignment: Alignment.center, children: [
                  Positioned(left: 13, top: 13, width: 106, height: 106, child: dashed),
                  c.mark(size: 64, color: c.ink),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'ss', size: 48, gap: 30);
    },
    intro: (c) => [
      // Presses down: from a little larger to rest, with a tiny settle (no shake).
      Tk('ss-seal', const [
        Kf(o: 0, t: Tf(s: 1.32), ease: Ease.out),
        Kf(o: 1, t: Tf(s: .97), off: .62, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1)),
      ], dur: 420, ease: Ease.linear),
      Tk('ss-ring', const [Kf(o: 0, t: Tf(s: 1)), Kf(o: .55, t: Tf(s: 1.08), off: .12), Kf(o: 0, t: Tf(s: 1.7))], dur: 620, ease: Ease.out, delay: 240),
      ..._nameIn('ss', 440),
    ],
  ),

  // 8 — Dial Arc ---------------------------------------------------------------
  SplashDef(
    id: 'est-dial-arc',
    cat: 'realestate',
    sub: 'agents',
    name: 'Dial Arc',
    line: 'A half-dial arc draws round as its needle swings over and stops at a fixed point; no numbers.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fairgauge', 'tagline': 'A clear view of your home', 'mark': 'house', 'bg': '#eef2f7', 'ink': '#18263a', 'accent': '#3462d9', 'homeBg': '#f7f9fc', 'homeInk': '#18263a'},
    build: (c) {
      const arc = 'M20 120A90 90 0 0 1 200 120';
      const vb = Rect.fromLTWH(0, 0, 220, 132);
      final art = SizedBox(
        width: 220,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('da-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(arc, stroke: c.ink.withValues(alpha: .12), width: 10)])),
          ),
          Positioned.fill(
            child: Part('da-ticks', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_daTicks(), stroke: c.ink.withValues(alpha: .35), width: 2.5)])),
          ),
          Positioned.fill(
            child: Part.builder('da-arc',
                builder: (_, v) => SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path(arc, stroke: c.accent, width: 10, dash: Moves.lineDash, dashOffset: v.v ?? 1.02, pathLength: 1),
                    ])),
          ),
          // transform-origin: 9px 65px of the 18 × 74 needle.
          Positioned(
            left: 101,
            top: 55,
            width: 18,
            height: 74,
            child: Part('da-needle',
                origin: const Alignment(0, 65 / 74 * 2 - 1),
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 18, 74), shapes: [
                  SvgShape.path('M9 65V3', stroke: c.ink, width: 5),
                  SvgShape.circle(9, 65, 9, fill: c.ink),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'da', size: 48, gap: 28);
    },
    intro: (c) {
      const t = .7; // where the needle rests along the arc (fixed, unlabeled)
      return [
        Tk('da-track', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out),
        _fadeIn('da-ticks', 80, 260),
        Moves.dashMove('da-arc', 1.02, 1 - t, 120, 600, Ease.out),
        Tk('da-needle', const [Kf(o: 0, t: Tf(rot: -90)), Kf(o: 1, t: Tf(rot: -76), off: .1), Kf(o: 1, t: Tf(rot: -90 + t * 180))], dur: 600, ease: Ease.out, delay: 120),
        ..._nameIn('da', 460),
      ];
    },
  ),

  // 9 — Handshake Arcs ---------------------------------------------------------
  SplashDef(
    id: 'est-handshake-arcs',
    cat: 'realestate',
    sub: 'agents',
    name: 'Handshake Arcs',
    line: 'Two arcs draw up from opposite sides, meet at a point like a roof, and the logo settles beneath them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Meetpoint', 'tagline': 'Every offer, side by side', 'mark': 'house', 'bg': '#1b2a24', 'ink': '#eef7f1', 'accent': '#7fd1a6', 'homeBg': '#f5faf7', 'homeInk': '#1b2a24'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 130);
      Widget arc(String name, String d) => Positioned.fill(
            child: Part.builder(name, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: 6)])),
          );
      final art = SizedBox(
        width: 180,
        height: 130,
        child: Stack(clipBehavior: Clip.none, children: [
          arc('ha-l', 'M12 122C12 74 46 34 90 14'),
          arc('ha-r', 'M168 122C168 74 134 34 90 14'),
          // transform-box: fill-box; origin: centre → the dot's centre (90, 14).
          Positioned.fill(
            child: Part('ha-dot',
                origin: const Alignment(90 / 180 * 2 - 1, 14 / 130 * 2 - 1),
                child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(90, 14, 7, fill: c.accent)])),
          ),
          Positioned(left: 58, top: 58, child: Part('ha-mark', child: c.mark(size: 64, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ha', size: 48, gap: 28);
    },
    intro: (c) => [
      _draw('ha-l', 0, 480, Ease.out),
      _draw('ha-r', 0, 480, Ease.out),
      Tk('ha-dot', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.snappy, delay: 380),
      Tk('ha-mark', const [Kf(o: 0, t: Tf(y: 8, s: .92)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 400),
      ..._nameIn('ha', 500),
    ],
  ),

  // 10 — Ribbon Wipe -----------------------------------------------------------
  SplashDef(
    id: 'est-ribbon-wipe',
    cat: 'realestate',
    sub: 'agents',
    name: 'Ribbon Wipe',
    line: 'A diagonal ribbon wipes across the screen and carries the name in with it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Bannerkey', 'tagline': 'List it, show it, sell it', 'mark': 'key', 'bg': '#141c2b', 'ink': '#f6f3ec', 'accent': '#d9a441', 'homeBg': '#faf8f3', 'homeInk': '#141c2b'},
    build: (c) {
      // The ribbon is centred on the name's cell (left/top 50%, negative
      // margins), whatever the name's size.
      final ribbon = Positioned.fill(
        child: OverflowBox(
          minWidth: 336,
          maxWidth: 336,
          minHeight: 66,
          maxHeight: 66,
          child: Part(
            'rw-ribbon',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cmix(c.accent, .22, c.bg),
                border: Border(top: BorderSide(color: c.accent, width: 2), bottom: BorderSide(color: c.accent, width: 2)),
              ),
              child: const SizedBox(width: 336, height: 66),
            ),
          ),
        ),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            ribbon,
            Part('rw-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 40))),
          ]),
          const SizedBox(height: 32),
          Part('rw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('rw-ribbon', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 560, ease: Ease.inOut),
      // Its resting `rotate(-4deg)` is the end of this track (it fills both ways).
      Tk('rw-ribbon', const [Kf(t: Tf(rot: -4, x2: -14)), Kf(t: Tf(rot: -4))], dur: 640, ease: Ease.out),
      Tk('rw-word', [Kf(clip: ClipInset.pct(-.1, 1, -.1, 0), t: const Tf(x: -10)), Kf(clip: ClipInset.pct(-.1, 0, -.1, 0), t: const Tf())], dur: 520, ease: Ease.inOut, delay: 150),
      _fadeUp('rw-tag', 580, 280, 6),
    ],
  ),
];
