// Home services splashes A (variants/hsv-a.js) — home cleaning, handyman &
// repairs. Same engine and rules as every set: frame 0 is background only,
// intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Home services is calm and trustworthy — someone is coming into your home:
// objects and abstract shapes only, no people, no prices, no claims, nothing
// that reads as damage; overshoot stays under 1.08, nothing loops or shakes.
// Every object is drawn flat in the args colours.

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the hsv-a.js helpers) -------------------------------------

/// hsv-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// hsv-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// hsv-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for tilts and sweeps.
final Curve _calm = Ease.cb(.45, 0, .25, 1);

/// `blink(c, el, delay, dur, peak, a, b)`: one opacity track for something
/// that shows and then leaves, 0 → [peak] → 0.
Tk _blink(String part, num delay, int dur, [double peak = 1, double a = .25, double b = .7]) => Tk(part, [
      const Kf(o: 0, off: 0, ease: Ease.out),
      Kf(o: peak, off: a),
      Kf(o: peak, off: b, ease: Ease.exit),
      const Kf(o: 0, off: 1),
    ], dur: dur, ease: Ease.linear, delay: delay);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, tag})`: an object, the name
/// (margin-top [gap]) and the tagline (12 px under it, or [tag] in its
/// place), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, Widget? tag}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        tag ?? Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name sharpens up 8 px (380 ms), the tagline
/// rises 6 px 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `twinkle`: a small four-point sparkle (16 × 16 box).
const String _twinkle = 'M8 0C8.9 5 11 7.1 16 8 11 8.9 8.9 11 8 16 7.1 11 5 8.9 0 8 5 7.1 7.1 5 8 0Z';

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, double radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))));

/// A round outline `border: [w]px solid [color]; border-radius: 50%` (the
/// border inside the box, `box-sizing: border-box`).
Widget _ringBox(Color color, double w) => DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: w)));

const Color _white = Color(0xFFFFFFFF);

final List<SplashDef> homeservicesA = [
  // ===================== HOME CLEANING ========================================

  // 1 — Sparkle Wipe -----------------------------------------------------------
  SplashDef(
    id: 'hsv-sparkle-wipe',
    cat: 'homeservices',
    sub: 'cleaning',
    name: 'Sparkle Wipe',
    line: 'A diagonal clean streak wipes across a soft tile and reveals the logo; four small sparkles pop at the tile’s edge.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gleamly', 'tagline': 'Fresh rooms, every week', 'mark': 'spark', 'bg': '#dcedf0', 'ink': '#0e2f36', 'accent': '#138a9c', 'homeBg': '#f5fafb', 'homeInk': '#0e2f36'},
    build: (c) {
      Widget star(int i, double x, double y, double s) => Positioned(
            left: x,
            top: y,
            child: Part('sw-star$i', child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 16, 16), width: s, height: s, shapes: [SvgShape.path(_twinkle, fill: c.accent)])),
          );
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 20,
            top: 20,
            child: Part('sw-tile',
                child: SizedBox(
                  width: 160,
                  height: 160,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: cmix(c.bg, .22, _white), borderRadius: BorderRadius.circular(40)),
                    child: Center(child: Part('sw-mark', child: c.mark(size: 84, color: c.accent))),
                  ),
                )),
          ),
          star(0, 168, 4, 18),
          star(1, 184, 46, 11),
          star(2, 4, 160, 13),
          star(3, 36, 184, 9),
        ]),
      );
      return _col(c, art, pre: 'sw', size: 50, gap: 26);
    },
    intro: (c) => [
      // The streak: a slanted edge travels from the top-left corner across.
      Tk('sw-tile', [
        Kf(clip: ClipPoly.pct(const [(0, 0), (0, 0), (0, 1), (0, 1)])),
        Kf(clip: ClipPoly.pct(const [(0, 0), (1.5, 0), (1, 1), (0, 1)])),
      ], dur: 520, ease: Ease.inOut),
      Tk('sw-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 200),
      for (var i = 0; i < 4; i++) Tk('sw-star$i', const [Kf(o: 0, t: Tf(s: .7, rot: -25)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 300 + i * 60),
      ..._nameIn('sw', 440),
    ],
  ),

  // 2 — Bubble Rise ------------------------------------------------------------
  SplashDef(
    id: 'hsv-bubble-rise',
    cat: 'homeservices',
    sub: 'cleaning',
    name: 'Bubble Rise',
    line: 'Five soap bubbles float up; the logo forms inside the biggest one while the small ones fade away.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bubblehaus', 'tagline': 'Spotless, without the fuss', 'mark': 'monogram', 'bg': '#e9f0fd', 'ink': '#16244a', 'accent': '#3f6fe0', 'homeBg': '#f6f8fe', 'homeInk': '#16244a'},
    build: (c) {
      // `bub`: a 2.5 px accent ring over radial-gradient(circle at 32% 30%,
      // white 80% 0 14%, accent 10% 15%) — the gradient on the padding box
      // (the border covers the rest).
      Widget bub(double s) => SizedBox(
            width: s,
            height: s,
            child: Stack(fit: StackFit.expand, children: [
              Padding(
                padding: const EdgeInsets.all(2.5),
                child: ClipOval(
                  child: RadialGlow.circleAt(
                    colors: [_white.withValues(alpha: .8), _white.withValues(alpha: .8), c.accent.withValues(alpha: .1), c.accent.withValues(alpha: .1)],
                    stops: const [0, .14, .15, 1],
                    at: const Offset(.32, .30),
                    premul: true,
                  ),
                ),
              ),
              _ringBox(c.accent, 2.5),
            ]),
          );
      const small = [(18.0, 150.0, 34.0), (214.0, 132.0, 28.0), (34.0, 34.0, 24.0), (200.0, 20.0, 40.0)];
      final art = SizedBox(
        width: 260,
        height: 220,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < small.length; i++) Positioned(left: small[i].$1, top: small[i].$2, child: Part('br-s$i', child: bub(small[i].$3))),
          Positioned(
            left: 66,
            top: 46,
            child: Part('br-big',
                child: SizedBox(
                  width: 128,
                  height: 128,
                  child: Stack(clipBehavior: Clip.none, children: [
                    bub(128),
                    Positioned(left: 28, top: 28, child: Part('br-mark', child: c.mark(size: 72, color: c.ink))),
                  ]),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'br', font: 'sans', size: 46, gap: 22);
    },
    intro: (c) => [
      _fadeIn('br-big', 0, 240),
      Tk('br-big', const [Kf(t: Tf(y: 120)), Kf(t: Tf())], dur: 640, ease: Ease.out),
      // Small bubbles rise past their spots and fade (one opacity track each).
      for (var i = 0; i < 4; i++) ...[
        Tk('br-s$i', const [Kf(t: Tf(y: 110)), Kf(t: Tf(y: -24))], dur: 680, ease: Ease.out, delay: 40 + i * 45),
        _blink('br-s$i', 40 + i * 45, 680, 1, .2, .55),
      ],
      Tk('br-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 400),
      ..._nameIn('br', 480),
    ],
  ),

  // 3 — Squeegee Reveal --------------------------------------------------------
  SplashDef(
    id: 'hsv-squeegee-reveal',
    cat: 'homeservices',
    sub: 'cleaning',
    name: 'Squeegee Reveal',
    line: 'A squeegee drags down a misted pane and clears the fog off the logo underneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Clearpane', 'tagline': 'Windows that shine again', 'mark': 'house', 'bg': '#163542', 'ink': '#eef7fa', 'accent': '#62cfe3', 'homeBg': '#f3f9fb', 'homeInk': '#163542'},
    build: (c) {
      final art = SizedBox(
        width: 220,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('sq-pane',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: ColoredBox(
                    color: cmix(c.bg, .84, _white),
                    child: Stack(children: [
                      Positioned(left: 54, top: 42, child: c.mark(size: 112, color: c.accent)),
                      Positioned.fill(child: Part('sq-fog', child: ColoredBox(color: cmix(c.bg, .58, const Color(0xFFCFE3EA))))),
                    ]),
                  ),
                )),
          ),
          Positioned(
            left: -12,
            top: -7,
            child: Part('sq-bar',
                child: SizedBox(
                  width: 244,
                  height: 14,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: _box(244, 14, c.ink, 7)),
                    Positioned(left: 117, top: -46, child: Opacity(opacity: .8, child: _box(10, 48, c.ink, 5))),
                  ]),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'sq', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeIn('sq-pane', 0, 200),
      Tk('sq-fog', [Kf(clip: ClipInset.pct(0, 0, 0, 0)), Kf(clip: ClipInset.pct(1, 0, 0, 0))], dur: 560, ease: Ease.inOut, delay: 180),
      Tk('sq-bar', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: 196))], dur: 560, ease: Ease.inOut, delay: 180),
      _blink('sq-bar', 40, 760, 1, .2, .8),
      ..._nameIn('sq', 520),
    ],
  ),

  // 4 — Shine Sweep ------------------------------------------------------------
  SplashDef(
    id: 'hsv-shine-sweep',
    cat: 'homeservices',
    sub: 'cleaning',
    name: 'Shine Sweep',
    line: 'A logo tile appears and one band of light crosses it once, like a freshly polished surface.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glossway', 'tagline': 'The polish your home deserves', 'mark': 'spark', 'bg': '#101c2b', 'ink': '#f2f6fb', 'accent': '#3cc2b0', 'homeBg': '#f4f8fa', 'homeInk': '#101c2b'},
    build: (c) {
      final art = Part('ss-tile',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(38),
            child: SizedBox(
              width: 136,
              height: 136,
              child: ColoredBox(
                color: c.accent,
                child: Stack(clipBehavior: Clip.none, children: [
                  Center(child: c.mark(size: 80, color: c.bg)),
                  const Positioned(
                    left: -70,
                    top: -40,
                    width: 48,
                    height: 216,
                    child: Part('ss-bar',
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [Color(0x00FFFFFF), Color.fromRGBO(255, 255, 255, .62), Color(0x00FFFFFF)]),
                          ),
                        )),
                  ),
                ]),
              ),
            ),
          ));
      return _col(c, art, pre: 'ss', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('ss-tile', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      Tk('ss-bar', const [Kf(t: Tf(x: 0, rot: 20)), Kf(t: Tf(x: 250, rot: 20))], dur: 540, ease: Ease.inOut, delay: 220),
      ..._nameIn('ss', 460),
    ],
  ),

  // 5 — Rinse Ripple -----------------------------------------------------------
  SplashDef(
    id: 'hsv-rinse-ripple',
    cat: 'homeservices',
    sub: 'cleaning',
    name: 'Rinse Ripple',
    line: 'A water drop lands, two rings widen from where it fell, and the logo grows from their centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rinsewell', 'tagline': 'Clean homes, calmly done', 'mark': 'leaf', 'bg': '#eff7fa', 'ink': '#123247', 'accent': '#2a86c9', 'homeBg': '#f8fbfd', 'homeInk': '#123247'},
    build: (c) {
      Widget ring(int i) => Positioned(left: 10, top: -10, width: 180, height: 180, child: Part('rr-ring$i', child: _ringBox(c.accent, 2.5)));
      final art = SizedBox(
        width: 200,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          ring(0),
          ring(1),
          Positioned(
            left: 88,
            top: 46,
            child: Part('rr-drop',
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 24, 34),
                  width: 24,
                  height: 34,
                  shapes: [SvgShape.path('M12 0S0 14 0 22a12 12 0 0 0 24 0C24 14 12 0 12 0Z', fill: c.accent)],
                )),
          ),
          Positioned(left: 56, top: 36, child: Part('rr-mark', child: c.mark(size: 88, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'rr', size: 50, gap: 22);
    },
    intro: (c) => [
      Tk('rr-drop', const [Kf(t: Tf(y: -64)), Kf(t: Tf(y: 0))], dur: 280, ease: Ease.out),
      _blink('rr-drop', 0, 320, 1, .15, .75),
      for (var i = 0; i < 2; i++) ...[
        Tk('rr-ring$i', const [Kf(t: Tf(s: .15)), Kf(t: Tf(s: 1))], dur: 580, ease: Ease.out, delay: 250 + i * 110),
        Tk('rr-ring$i', const [Kf(o: 0, off: 0), Kf(o: .7, off: .12), Kf(o: 0, off: 1)], dur: 580, ease: Ease.linear, delay: 250 + i * 110),
      ],
      Tk('rr-mark', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out, delay: 300),
      ..._nameIn('rr', 480),
    ],
  ),

  // 6 — Tidy Lines -------------------------------------------------------------
  SplashDef(
    id: 'hsv-tidy-lines',
    cat: 'homeservices',
    sub: 'cleaning',
    name: 'Tidy Lines',
    line: 'Four scattered strokes slide into neat alignment and close into a square frame around the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Neatnest', 'tagline': 'Every room, put right', 'mark': 'house', 'bg': '#f7f4ee', 'ink': '#24312b', 'accent': '#3a9474', 'homeBg': '#fcfbf8', 'homeInk': '#24312b'},
    build: (c) {
      const bars = [(0.0, 0.0, 152.0, 6.0), (146.0, 0.0, 6.0, 152.0), (0.0, 146.0, 152.0, 6.0), (0.0, 0.0, 6.0, 152.0)];
      final art = SizedBox(
        width: 152,
        height: 152,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 4; i++) Positioned(left: bars[i].$1, top: bars[i].$2, child: Part('tl-bar$i', child: _box(bars[i].$3, bars[i].$4, c.accent, 3))),
          Positioned(left: 34, top: 34, child: Part('tl-mark', child: c.mark(size: 84, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'tl', size: 50, gap: 30);
    },
    intro: (c) {
      const from = [Tf(x: -34, y: -46, rot: -14), Tf(x: 52, y: -18, rot: 9), Tf(x: 26, y: 44, rot: -8), Tf(x: -50, y: 22, rot: 11)];
      return [
        for (var i = 0; i < 4; i++) ...[
          _fadeIn('tl-bar$i', i * 60, 200),
          Tk('tl-bar$i', [Kf(t: from[i]), const Kf(t: Tf())], dur: 540, ease: Ease.out, delay: i * 60),
        ],
        Tk('tl-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 460),
        ..._nameIn('tl', 500),
      ];
    },
  ),

  // 7 — Fresh Tick -------------------------------------------------------------
  SplashDef(
    id: 'hsv-fresh-tick',
    cat: 'homeservices',
    sub: 'cleaning',
    name: 'Fresh Tick',
    line: 'The logo and the name sharpen out of a soft blur, then a small check draws beside the tagline.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Crispnest', 'tagline': 'Cleaned and ready for you', 'mark': 'monogram', 'bg': '#edf6ee', 'ink': '#173a24', 'accent': '#2c8f50', 'homeBg': '#f8fbf8', 'homeInk': '#173a24'},
    build: (c) {
      // The check sits 8 px left of the tagline (`right: calc(100% + 8px)`),
      // centred on its line (`top: 50%; margin-top: -9px`).
      final tag = Stack(clipBehavior: Clip.none, children: [
        Part('ft-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        Positioned(
          left: -8 - 18,
          top: 0,
          bottom: 0,
          width: 18,
          child: Center(
            child: Part.builder('ft-check',
                builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 18, 18),
                      width: 18,
                      height: 18,
                      draw: v.draw,
                      shapes: [SvgShape.path('M3 9.5 7.5 14 15 4.5', stroke: c.accent, width: 2.6)],
                    )),
          ),
        ),
      ]);
      final art = Part('ft-mark', child: c.mark(size: 96, color: c.accent));
      return _col(c, art, pre: 'ft', size: 50, gap: 26, tag: tag);
    },
    intro: (c) {
      const sharpen = [Kf(o: 0, blur: 10, t: Tf(s: 1.03)), Kf(o: 1, blur: 0, t: Tf())];
      return [
        Tk('ft-mark', sharpen, dur: 520, ease: Ease.out),
        Tk('ft-word', sharpen, dur: 520, ease: Ease.out, delay: 180),
        _fadeUp('ft-tag', 420, 300, 6),
        Moves.draw('ft-check', 600, 260, Ease.out),
      ];
    },
  ),

  // ===================== HANDYMAN & REPAIRS ===================================

  // 8 — Tool Stamp -------------------------------------------------------------
  SplashDef(
    id: 'hsv-tool-stamp',
    cat: 'homeservices',
    sub: 'handyman',
    name: 'Tool Stamp',
    line: 'The logo plate drops into place with a small overshoot and sends out one short ring as it lands.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Boltworks', 'tagline': 'Small jobs, sorted properly', 'mark': 'wrench', 'bg': '#1f2329', 'ink': '#f5f3ee', 'accent': '#f0a33c', 'homeBg': '#f7f6f3', 'homeInk': '#1f2329'},
    build: (c) {
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            left: 10,
            top: 10,
            right: 10,
            bottom: 10,
            child: Part('ts-ring',
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(40), border: Border.all(color: c.accent, width: 3)))),
          ),
          Positioned(
            left: 20,
            top: 20,
            child: Part('ts-plate',
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(32)),
                    child: Center(child: c.mark(size: 70, color: c.bg)),
                  ),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'ts', font: 'grotesk', size: 48, gap: 26);
    },
    intro: (c) {
      final sp = Spring(560, .7); // overshoot ≈ 5 %, under the 1.08 limit
      final land = jsRound(sp.durationMs * .3); // about when the plate first reaches its place
      return [
        _fadeIn('ts-plate', 0, 140),
        Tk('ts-plate', const [Kf(t: Tf(y: -44, s: 1.06)), Kf(t: Tf())], spring: sp),
        Tk('ts-ring', const [Kf(t: Tf(s: .86)), Kf(t: Tf(s: 1.22))], dur: 440, ease: Ease.out, delay: land),
        Tk('ts-ring', const [Kf(o: 0, off: 0), Kf(o: .6, off: .12), Kf(o: 0, off: 1)], dur: 440, ease: Ease.linear, delay: land),
        ..._nameIn('ts', 420),
      ];
    },
  ),

  // 9 — Blueprint Draw ---------------------------------------------------------
  SplashDef(
    id: 'hsv-blueprint-draw',
    cat: 'homeservices',
    sub: 'handyman',
    name: 'Blueprint Draw',
    line: 'A faint grid fades in, the logo strokes on as a thin blueprint line, then fills in its full colour.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Draftwell', 'tagline': 'Planned, fixed, finished', 'mark': 'house', 'bg': '#123158', 'ink': '#e9f2ff', 'accent': '#ffd166', 'homeBg': '#f4f7fc', 'homeInk': '#123158'},
    build: (c) {
      // The grid: one 1 px <line> each (each its own stroke-opacity, so the
      // crossings are darker), every 26 px from x 13 and y 4, in a 390 × 844
      // viewBox laid over the stage with `xMidYMid slice`.
      const step = 26.0;
      final line = c.ink.withValues(alpha: c.ink.a * .09);
      final lines = <SvgShape>[
        for (var x = step / 2; x < 390; x += step) SvgShape.path('M$x 0L$x 844', stroke: line, width: 1, cap: StrokeCap.butt, join: StrokeJoin.miter),
        for (var y = 4.0; y < 844; y += step) SvgShape.path('M0 ${y}L390 $y', stroke: line, width: 1, cap: StrokeCap.butt, join: StrokeJoin.miter),
      ];
      final grid = Positioned.fill(
        child: Part('bp-grid',
            child: ClipRect(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(width: 390, height: 844, child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 390, 844), width: 390, height: 844, shapes: lines)),
              ),
            )),
      );
      // The thin line: the mark piece by piece (every stroke 1.8 wide); a
      // monogram's letter has no pathLength in the HTML, so it is not drawn
      // on (it shows from the start, as there).
      final k = c.a.mark;
      final Widget thin;
      if (Mark.isImageLogo(k)) {
        thin = Part.builder('bp-l0', builder: (_, v) => c.mark(size: 120, color: c.ink, draw: v.draw));
      } else {
        final sh = Mark.widened(Mark.shapes(k, c.ink), 1.8);
        thin = SizedBox.square(
          dimension: 120,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < sh.length; i++)
              Positioned.fill(child: Part.builder('bp-l$i', builder: (_, v) => SvgPaint(shapes: [sh[i]], draw: Mark.drawsOn(sh[i]) ? v.draw : 1))),
            if (Mark.isMonogram(k)) Positioned.fill(child: c.mark(size: 120, color: c.ink, paths: false)),
          ]),
        );
      }
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: thin),
          Positioned.fill(child: Part('bp-fill', child: c.mark(size: 120, color: c.accent))),
        ]),
      );
      return Stack(fit: StackFit.expand, children: [grid, _col(c, art, pre: 'bp', font: 'grotesk', size: 48, gap: 28)]);
    },
    intro: (c) {
      final k = c.a.mark;
      final slots = Mark.isImageLogo(k) ? const <int?>[0] : Mark.drawSlots(k);
      return [
        _fadeIn('bp-grid', 0, 420),
        for (var i = 0; i < slots.length; i++)
          if (slots[i] != null) Moves.draw('bp-l$i', 60 + slots[i]! * 80, 460),
        _fadeIn('bp-fill', 560, 300),
        ..._nameIn('bp', 520),
      ];
    },
  ),

  // 10 — Level Settle ----------------------------------------------------------
  SplashDef(
    id: 'hsv-level-settle',
    cat: 'homeservices',
    sub: 'handyman',
    name: 'Level Settle',
    line: 'A spirit level tilts, eases back to flat as its bubble centres, and the logo locks in above it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Truelevel', 'tagline': 'Done straight, the first time', 'mark': 'monogram', 'bg': '#f4efe6', 'ink': '#2a2622', 'accent': '#c9762a', 'homeBg': '#fbf9f5', 'homeInk': '#2a2622'},
    build: (c) {
      Widget tick(double x) => Positioned(left: x, top: 9, child: Opacity(opacity: .35, child: SizedBox(width: 2, height: 18, child: ColoredBox(color: c.ink))));
      final art = SizedBox(
        width: 236,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 86, top: 0, child: Part('lv-mark', child: c.mark(size: 64, color: c.ink))),
          Positioned(
            left: 0,
            top: 96,
            child: Part('lv-bar',
                child: SizedBox(
                  width: 236,
                  height: 36,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(12)),
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(left: 78, top: 10, child: _box(80, 16, cmix(c.bg, .72, _white), 8)),
                      tick(110),
                      tick(124),
                      Positioned(left: 111, top: 13, child: Part('lv-bub', child: Opacity(opacity: .75, child: _box(14, 10, c.ink, 5)))),
                    ]),
                  ),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'lv', size: 50, gap: 30);
    },
    intro: (c) {
      Kf k(Tf v, double o) => Kf(t: v, off: o, ease: _calm);
      return [
        _fadeIn('lv-bar', 0, 200),
        // A damped tilt: 6° → −2.5° → 1° → flat, each swing slower and smaller.
        Tk('lv-bar', [k(const Tf(rot: 6), 0), k(const Tf(rot: -2.5), .38), k(const Tf(rot: 1), .7), const Kf(t: Tf(rot: 0), off: 1)], dur: 760, ease: Ease.linear),
        Tk('lv-bub', [k(const Tf(x: -22), 0), k(const Tf(x: 9), .38), k(const Tf(x: -3), .7), const Kf(t: Tf(x: 0), off: 1)], dur: 760, ease: Ease.linear),
        Tk('lv-mark', const [Kf(o: 0, t: Tf(y: -10)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 480),
        ..._nameIn('lv', 540),
      ];
    },
  ),
];
