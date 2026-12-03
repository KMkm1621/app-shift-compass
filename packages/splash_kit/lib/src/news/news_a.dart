// News and magazines splashes A (variants/nws-a.js) — breaking news and local
// news. A calm category: trust over flash, typographic, words staggered
// (never letters), neutral palettes. Frame 0 is background only, the name
// lands last and holds still.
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

// ---- Local helpers (the nws-a.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);

/// nws-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// nws-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// nws-a.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// nws-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// nws-a.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font] '' =
/// Fraunces (`.sp-word`), 'sans'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) {
  final st = font == 'sans' ? SplashFonts.wordSans(c.ink, size: size) : SplashFonts.word(c.ink, size: size);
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

/// nws-a.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// nws-a.js `kick`: `font: 600 12px/1 var(--sp-sans); letter-spacing: .16em;
/// text-transform: uppercase` (use with `Line(…, upper: true)`).
TextStyle _kick(Color color, {double ls = .16}) => SplashFonts.sans(size: 12, weight: FontWeight.w600, height: 1, ls: ls, color: color);

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _dot(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// The tagline (`.sp-tag`) as a part.
Widget _tag(SplashCtx c, String part) => Part(part, child: Line(c.a.tagline, SplashFonts.tag(c.muted)));

// ---- Globe lines --------------------------------------------------------------

/// The latitude paths: y −56, −30, 30, 56 then the equator, each drawn from
/// the centre line outwards (`Math.sqrt(R² − y²).toFixed(1)`).
final List<String> _glLat = [
  for (final y in const [-56, -30, 30, 56]) () {
    final hw = toFixed(math.sqrt(80 * 80 - y * y), 1);
    return 'M88 ${88 + y}h-${hw}M88 ${88 + y}h$hw';
  }(),
  'M88 88h-80M88 88h80',
];

// ---- Street grid --------------------------------------------------------------

const _sgMain = ['M130 100H14M130 100H246', 'M130 100V10M130 100V190'];
const _sgSide = ['M130 44H34M130 44H226', 'M130 156H44M130 156H216', 'M66 100V24M66 100V176', 'M196 100V30M196 100V170', 'M130 100L218 28M130 100L46 170'];

// ---- Skyline --------------------------------------------------------------------

/// [x, width, height, roof] — roof: 0 flat, 1 pitched, 2 spire.
const _skB = [(0, 30, 44, 1), (32, 22, 66, 0), (56, 36, 52, 0), (94, 18, 92, 2), (114, 40, 70, 0), (156, 26, 104, 0), (184, 34, 60, 1), (220, 22, 80, 0), (244, 32, 48, 0), (278, 22, 62, 1)];
const _skOp = [.7, 1.0, .82, 1.0, .9, 1.0, .82, 1.0, .74, .9];
final _skRoof1 = ClipPoly.pct(const [(0, .22), (.5, 0), (1, .22), (1, 1), (0, 1)]);
final _skRoof2 = ClipPoly.pct(const [(.42, 0), (.58, 0), (.58, .18), (1, .26), (1, 1), (0, 1), (0, .26), (.42, .18)]);

final List<SplashDef> newsA = [
  // ===================== BREAKING =============================================

  // 1 — Headline Stack ---------------------------------------------------------
  SplashDef(
    id: 'nws-headline-stack',
    cat: 'news',
    sub: 'breaking',
    name: 'Headline Stack',
    line: 'Three headline bars slide in and stack; the lower two thin into rules and the top one wipes away into the masthead.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fairline', 'tagline': 'The news, plainly told', 'mark': 'paper', 'bg': '#f5f3ee', 'ink': '#16181d', 'accent': '#5b6470', 'homeBg': '#fbfaf7', 'homeInk': '#16181d'},
    build: (c) {
      Widget rule(String cls, double h, double mt) => Padding(
            padding: EdgeInsets.only(top: mt),
            child: Part('${cls}w', child: SizedBox(width: 232, height: h, child: Part.builder(cls, builder: (_, v) => ColoredBox(color: v.color ?? c.ink)))),
          );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // `.hs-name` (padding 6 0): the bar is positioned, the clipped word
          // a stacking context after it — the word paints on top.
          Stack(clipBehavior: Clip.none, children: [
            Positioned(left: -14, right: -14, top: 31 - 8, height: 16, child: Part('hs-b1', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(3))))),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Part('hs-clip', child: Part('hs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50)))),
            ),
          ]),
          rule('hs-r2', 3, 9),
          rule('hs-r3', 1, 3),
          const SizedBox(height: 11),
          _tag(c, 'hs-tag'),
        ]),
      );
    },
    intro: (c) {
      // Stacked headline positions (relative to the rules' resting rows).
      Tk slide(String part, double y, num delay) => Tk(part, [
            Kf(o: 0, t: Tf(x: -44, y: y), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(y: y), off: .45),
            Kf(o: 1, t: Tf(y: y), off: .62, ease: Ease.inOut),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 660, ease: Ease.linear, delay: delay);
      Tk thin(String part, double sx, double sy, num delay) =>
          Tk(part, [Kf(t: Tf(sx: sx, sy: sy), color: c.accent), Kf(t: const Tf(), color: c.ink)], dur: 250, ease: Ease.inOut, delay: delay);
      return [
        // Bottom bar lands first, then the middle, then the top one.
        slide('hs-r3w', -3, 0), slide('hs-r2w', -20, 60),
        thin('hs-r3', .7, 16, 410), thin('hs-r2', .82, 5.3, 470),
        Tk('hs-b1', const [Kf(o: 0, t: Tf(x: -44)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 120),
        // The top bar wipes away left to right and leaves the masthead.
        Tk('hs-b1', [Kf(clip: ClipInset.pct(0, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 1))], dur: 380, ease: Ease.inOut, delay: 420),
        Tk('hs-clip', const [Kf(clip: ClipInset(Len(-10), Len.pct(1), Len(-10), Len(0))), Kf(clip: ClipInset(Len(-10), Len(0), Len(-10), Len(0)))], dur: 380, ease: Ease.inOut, delay: 420),
        _fadeIn('hs-word', 420, 120),
        _fadeUp('hs-tag', 540, 300, 6),
      ];
    },
  ),

  // 2 — Wire Ticker ------------------------------------------------------------
  SplashDef(
    id: 'nws-wire-ticker',
    cat: 'news',
    sub: 'breaking',
    name: 'Wire Ticker',
    line: 'One thin ticker band crawls in from the right with the edition and the sections, slows, stops and settles under the name.',
    uses: const ['brand', 'tagline', 'sale', 'categories', 'colours'],
    args: const {
      'brand': 'Signalpost',
      'tagline': 'Every hour, checked twice',
      'mark': 'paper',
      'bg': '#14171c',
      'ink': '#f2f0ea',
      'accent': '#e0b04a',
      'sale': '6 AM edition',
      'categories': ['World', 'Business', 'Science', 'Culture'],
      'homeBg': '#f7f6f2',
      'homeInk': '#14171c'
    },
    build: (c) {
      final rule = cmix(c.ink, .3, transparent);
      final st = _kick(c.ink, ls: .1);
      final items = c.a.categories.take(4).take(2).toList();
      final run = <Widget>[
        Container(
          padding: const EdgeInsets.fromLTRB(7, 5, 7, 4),
          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(3)),
          child: Line(c.a.sale ?? '', st.copyWith(color: c.bg), upper: true),
        ),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) Opacity(opacity: .45, child: Line('·', st, upper: true)),
          Line(items[i], st, upper: true),
        ],
      ];
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('wt-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          const SizedBox(height: 12),
          _tag(c, 'wt-tag'),
          const SizedBox(height: 30),
          SizedBox(
            width: 340,
            height: 34,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, right: 0, top: 0, height: 1, child: Part('wt-r1', origin: Alignment.centerRight, child: ColoredBox(color: rule))),
              Positioned(left: 0, right: 0, bottom: 0, height: 1, child: Part('wt-r2', origin: Alignment.centerRight, child: ColoredBox(color: rule))),
              Positioned(
                left: 0,
                right: 0,
                top: 1,
                bottom: 1,
                child: ClipRect(
                  child: Part('wt-run',
                      child: SizedBox(
                        height: 32,
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          for (var i = 0; i < run.length; i++) ...[if (i > 0) const SizedBox(width: 9), run[i]],
                        ]),
                      )),
                ),
              ),
            ]),
          ),
        ]),
      );
    },
    intro: (c) => [
      Moves.growX('wt-r1', 0, 420),
      Moves.growX('wt-r2', 40, 420),
      // The run crawls in at an even pace, then slows to a stop.
      Tk('wt-run', [
        const Kf(o: 0, t: Tf(x: 330), off: 0, ease: Ease.linear),
        Kf(o: 1, t: const Tf(x: 220), off: .22, ease: Ease.cb(.33, .55, .25, 1)),
        const Kf(o: 1, t: Tf(), off: 1),
      ], dur: 820, ease: Ease.linear, delay: 30),
      ..._nameIn('wt', 420),
    ],
  ),

  // 3 — Globe Lines ------------------------------------------------------------
  SplashDef(
    id: 'nws-globe-lines',
    cat: 'news',
    sub: 'breaking',
    name: 'Globe Lines',
    line: 'A globe outline and its latitude lines draw on while it turns 20 degrees; the logo sits at its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Meridian Desk', 'tagline': 'World news, without the noise', 'mark': 'paper', 'bg': '#10202b', 'ink': '#eef3f4', 'accent': '#7fb7b0', 'homeBg': '#f4f7f7', 'homeInk': '#10202b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 176, 176);
      final art = SizedBox(
        width: 176,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('gl-globe',
                child: Stack(clipBehavior: Clip.none, children: [
                  // `<g stroke-opacity=".5" stroke-width="2">`: the latitudes, then the meridians.
                  for (var i = 0; i < _glLat.length; i++)
                    Positioned.fill(
                        child: Part.builder('gl-lat$i',
                            builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(_glLat[i], stroke: c.accent, width: 2, opacity: .5)]))),
                  for (final (i, rx) in const [28.0, 56.0].indexed)
                    Positioned.fill(child: Part('gl-mer$i', child: SvgPaint(viewBox: vb, shapes: [SvgShape.ellipse(88, 88, rx, 80, stroke: c.accent, width: 2, opacity: .5)]))),
                  Positioned.fill(
                      child: Part.builder('gl-rim',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(88, 88, 80, stroke: c.accent, width: 3, start: -90)]))),
                ])),
          ),
          Positioned(
            left: 52,
            top: 52,
            width: 72,
            height: 72,
            child: Part('gl-hub', child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle), child: Center(child: c.mark(size: 46, color: c.ink)))),
          ),
        ]),
      );
      return _col(c, art, pre: 'gl', size: 42, gap: 30);
    },
    intro: (c) => [
      _draw('gl-rim', 0, 520, Ease.out),
      for (var i = 0; i < _glLat.length; i++) _draw('gl-lat$i', 60 + i * 45, 380, Ease.out),
      for (var i = 0; i < 2; i++) Tk('gl-mer$i', const [Kf(o: 0), Kf(o: 1)], dur: 320, ease: Ease.out, delay: 180 + i * 60),
      Tk('gl-globe', const [Kf(t: Tf(rot: -20)), Kf(t: Tf())], dur: 720, ease: Ease.inOut),
      Tk('gl-hub', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 260),
      ..._nameIn('gl', 440),
    ],
  ),

  // 4 — Time Zones -------------------------------------------------------------
  SplashDef(
    id: 'nws-time-zones',
    cat: 'news',
    sub: 'breaking',
    name: 'Time Zones',
    line: 'Three small clocks sweep their hands to three different times; the middle clock hands over to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Allhours', 'tagline': 'News across every time zone', 'mark': 'globe', 'bg': '#f2f0ea', 'ink': '#1b1d22', 'accent': '#8a6a3b', 'homeBg': '#faf9f5', 'homeInk': '#1b1d22'},
    build: (c) {
      // A hand: w wide, len + w/2 tall, turning about (w/2, len) = the
      // clock's centre (32, 32). `border-radius: w` on a w-wide box = w/2.
      Widget hand(String part, double len, double w, Color color) => Positioned(
            left: 32 - w / 2,
            top: 32 - len,
            width: w,
            height: len + w / 2,
            child: Part(part, origin: Alignment(0, len / (len + w / 2) * 2 - 1), child: _box(w, len + w / 2, color, BorderRadius.circular(w / 2))),
          );
      Widget clock(int i) => Part('tz-c$i',
          child: SizedBox(
            width: 64,
            height: 64,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.ink, width: 3)))),
              hand('tz-h$i', 16, 4, c.ink),
              hand('tz-m$i', 23, 3, c.accent),
              Positioned(left: 29, top: 29, child: _dot(6, c.ink)),
            ]),
          ));
      final art = Row(mainAxisSize: MainAxisSize.min, children: [
        clock(0),
        const SizedBox(width: 26),
        SizedBox(
          width: 72,
          height: 72,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 4, top: 4, child: Part('tz-mid', child: clock(1))),
            Positioned.fill(child: Part('tz-mark', child: c.mark(size: 72, color: c.ink))),
          ]),
        ),
        const SizedBox(width: 26),
        clock(2),
      ]);
      return _col(c, art, pre: 'tz', font: 'sans', size: 46, gap: 34);
    },
    intro: (c) {
      // Hour / minute angles for the three clocks (all different times).
      const times = [(210.0, 0.0), (300.0, 180.0), (60.0, 90.0)];
      return [
        for (var i = 0; i < 3; i++) ...[
          Tk('tz-c$i', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf())], dur: 280, ease: Ease.out, delay: i * 60),
          Tk('tz-h$i', [const Kf(t: Tf()), Kf(t: Tf(rot: times[i].$1))], dur: 540, ease: Ease.inOut, delay: i * 60 + 40),
          Tk('tz-m$i', [const Kf(t: Tf()), Kf(t: Tf(rot: 360 + times[i].$2))], dur: 540, ease: Ease.inOut, delay: i * 60 + 40),
        ],
        // The middle clock steps back and the logo takes its place.
        Tk('tz-mid', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(s: .9))], dur: 200, ease: Ease.exit, delay: 520),
        Tk('tz-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 540),
        ..._nameIn('tz', 440),
      ];
    },
  ),

  // 5 — Bulletin Bar -----------------------------------------------------------
  SplashDef(
    id: 'nws-bulletin-bar',
    cat: 'news',
    sub: 'breaking',
    name: 'Bulletin Bar',
    line: 'A solid bar wipes across under the edition line and the name appears cut out of it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Plainsay', 'tagline': 'What happened, and why', 'mark': 'paper', 'bg': '#ece9e2', 'ink': '#1a1a1a', 'accent': '#6b6458', 'sale': 'Evening edition', 'homeBg': '#f8f7f3', 'homeInk': '#1a1a1a'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('bb-kick', child: Line(c.a.sale ?? '', _kick(c.muted), upper: true)),
        const SizedBox(height: 14),
        Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('bb-bar', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(4))))),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 13, 24, 14),
            child: Part('bb-word', child: Line(c.a.brand, SplashFonts.wordSans(c.bg, size: 46))),
          ),
        ]),
        const SizedBox(height: 14),
        _tag(c, 'bb-tag'),
      ]),
    ),
    intro: (c) => [
      _fadeUp('bb-kick', 0, 300, 6),
      Tk('bb-bar', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 4)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 4))], dur: 440, ease: Ease.inOut, delay: 80),
      _fadeIn('bb-bar', 80, 100),
      // The name is "cut out": it comes up in the bar's paper colour.
      Tk('bb-word', const [Kf(o: 0, t: Tf(s: .97), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 360, ease: Ease.out, delay: 420),
      _fadeUp('bb-tag', 540, 300, 6),
    ],
  ),

  // 6 — Press Roll -------------------------------------------------------------
  SplashDef(
    id: 'nws-press-roll',
    cat: 'news',
    sub: 'breaking',
    name: 'Press Roll',
    line: 'A printing roller rolls across left to right and prints the masthead and its rule behind it, then lifts away.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Rollerprint', 'tagline': 'Printed fresh, every morning', 'mark': 'paper', 'bg': '#f7f4ec', 'ink': '#191714', 'accent': '#6b5a45', 'homeBg': '#fcfaf5', 'homeInk': '#191714'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 68, 68);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 300,
            child: Stack(clipBehavior: Clip.none, children: [
              // `.pr-print`: padding 4 0, the name, a 240 × 2 rule 12 below
              // (74 tall); the track sits at top 50% − 38 = −1.
              Part('pr-print',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      SizedBox(width: 300, child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
                      const SizedBox(height: 12),
                      _box(240, 2, c.ink),
                    ]),
                  )),
              Positioned(
                left: -34,
                top: 37 - 38,
                width: 68,
                height: 68,
                child: Part('pr-track',
                    child: Part('pr-roll',
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                          child: SvgPaint(viewBox: vb, width: 68, height: 68, shapes: [
                            SvgShape.circle(34, 34, 24, stroke: c.bg, width: 2, opacity: .5),
                            SvgShape.path('M34 14v40M14 34h40', stroke: c.bg, width: 3),
                            SvgShape.circle(34, 34, 5, fill: c.bg),
                          ]),
                        ))),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          _tag(c, 'pr-tag'),
        ]),
      );
    },
    intro: (c) {
      const d = 100, dur = 620;
      return [
        // Roll: 300 px over a 34 px radius is about 505° of turn.
        Tk('pr-track', const [Kf(t: Tf()), Kf(t: Tf(x: 300))], dur: dur, ease: Ease.inOut, delay: d),
        Tk('pr-roll', const [Kf(t: Tf()), Kf(t: Tf(rot: 505))], dur: dur, ease: Ease.inOut, delay: d),
        Tk('pr-print', const [Kf(clip: ClipInset(Len(-10), Len.pct(1), Len(-10), Len(0))), Kf(clip: ClipInset(Len(-10), Len(0), Len(-10), Len(0)))], dur: dur, ease: Ease.inOut, delay: d),
        _fadeIn('pr-print', d, 120),
        // One opacity track for the roller: in, hold, lift away.
        Tk('pr-roll', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .2),
          Kf(o: 1, off: .78, ease: Ease.exit),
          Kf(o: 0, off: 1),
        ], dur: 820, ease: Ease.linear),
        _fadeUp('pr-tag', 540, 300, 6),
      ];
    },
  ),

  // 7 — Dateline ---------------------------------------------------------------
  SplashDef(
    id: 'nws-dateline',
    cat: 'news',
    sub: 'breaking',
    name: 'Dateline',
    line: 'A small-caps dateline, the city then the date, types in word by word; a short rule draws and the name fades up.',
    uses: const ['brand', 'tagline', 'city', 'sale', 'colours'],
    args: const {
      'brand': 'Northpage',
      'tagline': 'Reported where it happens',
      'mark': 'paper',
      'bg': '#1c1f24',
      'ink': '#f3f1ec',
      'accent': '#b9c2cc',
      'city': 'Harbourton',
      'sale': 'Thu 13 Nov',
      'homeBg': '#f7f6f3',
      'homeInk': '#1c1f24'
    },
    build: (c) {
      final words = _dlWords(c);
      final st = _kick(c.accent);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // `display: flex; gap: .42em` (of the kicker's 12px).
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < words.length; i++) ...[if (i > 0) const SizedBox(width: 12 * .42), Part('dl-w$i', child: Line(words[i], st, upper: true))],
          ]),
          const SizedBox(height: 16),
          Part('dl-rule', child: _box(44, 2, c.accent)),
          const SizedBox(height: 22),
          Part('dl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
          const SizedBox(height: 12),
          _tag(c, 'dl-tag'),
        ]),
      );
    },
    intro: (c) {
      final n = _dlWords(c).length;
      final step = math.min(90, 320 / math.max(1, n - 1));
      return [
        for (var i = 0; i < n; i++) Tk('dl-w$i', const [Kf(o: 0, t: Tf(y: 4)), Kf(o: 1, t: Tf())], dur: 200, ease: Ease.out, delay: i * step),
        Tk('dl-rule', const [Kf(t: Tf(sx: 0)), Kf(t: Tf())], dur: 360, ease: Ease.inOut, delay: 300),
        Tk('dl-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 420),
        _fadeUp('dl-tag', 520, 300, 6),
      ];
    },
  ),

  // ===================== LOCAL NEWS ===========================================

  // 8 — Street Grid ------------------------------------------------------------
  SplashDef(
    id: 'nws-street-grid',
    cat: 'news',
    sub: 'localnews',
    name: 'Street Grid',
    line: 'Map streets draw outward from the centre, main roads first; the logo pin drops onto the crossroads.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Blockwise', 'tagline': 'News from your neighbourhood', 'mark': 'pin', 'bg': '#f1ece2', 'ink': '#1d1b17', 'accent': '#3f6b4f', 'homeBg': '#faf8f3', 'homeInk': '#1d1b17'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 260, 200);
      Widget road(String part, String d, double w, double op) =>
          Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.ink, width: w, opacity: op)])));
      final art = SizedBox(
        width: 260,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _sgSide.length; i++) road('sg-side$i', _sgSide[i], 5, .13),
          for (var i = 0; i < _sgMain.length; i++) road('sg-main$i', _sgMain[i], 10, .24),
          Positioned(left: 130 - 34, top: 100 - 34, child: Part('sg-disc', child: _dot(68, c.bg))),
          Positioned(left: 130 - 28, top: 100 - 40, child: Part('sg-pin', child: c.mark(size: 56, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sg', size: 46, gap: 26);
    },
    intro: (c) => [
      for (var i = 0; i < _sgMain.length; i++) _draw('sg-main$i', i * 50, 460, Ease.out),
      for (var i = 0; i < _sgSide.length; i++) _draw('sg-side$i', 160 + i * 40, 400, Ease.out),
      Tk('sg-disc', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 220),
      Tk('sg-pin', const [Kf(o: 0, t: Tf(y: -14)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 280),
      ..._nameIn('sg', 460),
    ],
  ),

  // 9 — Skyline ----------------------------------------------------------------
  SplashDef(
    id: 'nws-skyline',
    cat: 'news',
    sub: 'localnews',
    name: 'Skyline',
    line: 'A flat town skyline grows up from its baseline, building by building from the middle out, under the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Townleaf', 'tagline': 'The paper for your town', 'mark': 'pin', 'bg': '#e8e4da', 'ink': '#22211d', 'accent': '#6f7d6a', 'homeBg': '#f8f6f1', 'homeInk': '#22211d'},
    build: (c) {
      Widget building(int i) {
        final (x, w, h, r) = _skB[i];
        Widget body = ColoredBox(color: c.accent);
        if (r == 1) body = ShapeClip(_skRoof1, child: body);
        if (r == 2) body = ShapeClip(_skRoof2, child: body);
        return Positioned(
          left: x.toDouble(),
          bottom: 3,
          width: w.toDouble(),
          height: h.toDouble(),
          child: Part('sk-b$i', origin: Alignment.bottomCenter, child: Opacity(opacity: _skOp[i], child: body)),
        );
      }

      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('sk-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 12),
          _tag(c, 'sk-tag'),
          const SizedBox(height: 30),
          SizedBox(
            width: 300,
            height: 110,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < _skB.length; i++) building(i),
              Positioned(left: -6, right: -6, bottom: 0, height: 3, child: Part('sk-base', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(2))))),
            ]),
          ),
        ]),
      );
    },
    intro: (c) {
      final mid = (_skB.length - 1) / 2;
      return [
        Tk('sk-base', const [Kf(t: Tf(sx: 0)), Kf(t: Tf())], dur: 380, ease: Ease.inOut),
        for (var i = 0; i < _skB.length; i++) Tk('sk-b$i', const [Kf(t: Tf(sy: 0)), Kf(t: Tf())], dur: 420, ease: Ease.out, delay: 120 + (i - mid).abs() * 40),
        ..._nameIn('sk', 380),
      ];
    },
  ),

  // 10 — Porch Toss ------------------------------------------------------------
  SplashDef(
    id: 'nws-porch-toss',
    cat: 'news',
    sub: 'localnews',
    name: 'Porch Toss',
    line: 'A rolled paper slides in and lands, then unrolls left to right into the masthead sheet.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stoopside', 'tagline': 'Local news, delivered daily', 'mark': 'paper', 'bg': '#d9d2c4', 'ink': '#1f1c18', 'accent': '#8b5e34', 'homeBg': '#f8f5ef', 'homeInk': '#1f1c18'},
    build: (c) {
      final paper = cmix(c.bg, .22, _white);
      // The sheet: padding 16 30 12, the name (46), a rule 8 below at 70 %
      // of the name's width: 84 tall; the roll is 84 + 10 = 94 tall.
      final sheet = DecoratedBox(
        decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(4), boxShadow: [cssShadow(0, 6, 18, const Color.fromRGBO(0, 0, 0, .12))]),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(30, 16, 30, 12),
          child: Stack(clipBehavior: Clip.none, children: [
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
            Positioned(left: 0, right: 0, bottom: 0, height: 2, child: FractionallySizedBox(widthFactor: .7, child: ColoredBox(color: c.ink))),
          ]),
        ),
      );
      final roll = DecoratedBox(
        decoration: BoxDecoration(
          gradient: cssLinear(90, const Size(30, 94), [cmix(paper, .78, c.ink), paper, cmix(paper, .85, c.ink)], const [0, .45, 1]),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [cssShadow(0, 4, 10, const Color.fromRGBO(0, 0, 0, .16))],
        ),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, top: 47 - 4.5, height: 9, child: ColoredBox(color: c.accent)),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Part('pt-sheet', child: sheet),
            Positioned.fill(
              child: Part('pt-track',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: -15, top: -5, bottom: -5, width: 30, child: Part('pt-roll', child: roll)),
                  ])),
            ),
          ]),
          const SizedBox(height: 10),
          _tag(c, 'pt-tag'),
        ]),
      );
    },
    intro: (c) {
      const d = 360, dur = 420;
      return [
        // Tossed in: slides from lower left, turning, and lands upright.
        Tk('pt-roll', const [
          Kf(o: 0, t: Tf(x: -130, y: 90, rot: -80), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(x: -60, y: 34, rot: -30), off: .3, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 380, ease: Ease.linear),
        // Unrolls: the roll travels the sheet's width (100 % of its track),
        // the sheet appears behind it.
        Tk('pt-track', const [Kf(t: Tf()), Kf(t: Tf(xp: 1))], dur: dur, ease: Ease.inOut, delay: d),
        Tk('pt-sheet', const [Kf(clip: ClipInset(Len(-20), Len.pct(1), Len(-30), Len(0))), Kf(clip: ClipInset(Len(-20), Len(0), Len(-30), Len(0)))], dur: dur, ease: Ease.inOut, delay: d),
        _fadeIn('pt-sheet', d, 120),
        Tk('pt-track', const [Kf(o: 1), Kf(o: 0)], dur: 160, ease: Ease.exit, delay: d + dur - 100),
        _fadeUp('pt-tag', 560, 280, 6),
      ];
    },
  ),
];

/// nws-dateline's words: the city's words, a dash, the date's words.
List<String> _dlWords(SplashCtx c) => [
      ...((c.a['city'] as String?) ?? '').split(RegExp(r'\s+')),
      '—',
      ...(c.a.sale ?? '').split(RegExp(r'\s+')),
    ].where((w) => w.isNotEmpty).toList();
