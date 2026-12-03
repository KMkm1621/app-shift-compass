// Music and audio splashes C (variants/mus-c.js) — radio, karaoke & lyrics,
// DJ & mixing. Silent and warm: light fades, never blinks; every move
// settles. Lyric text is the app's own short line (`city`). Frame 0 is
// background only, the name lands last and holds still.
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

// ---- Local helpers (the mus-c.js helpers) ---------------------------------------

/// mus-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// mus-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// mus-c.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// mus-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// A falling ball gains speed into each touch (`fall`).
const Curve _fall = Cubic(.45, 0, .8, .55);

/// `col(c, art, {pre, font, size, gap})`: an object, the name, the tagline —
/// centred on screen (`.sp-col` gap 0, the name `margin-top: gap`, the
/// tagline `margin-top: 12px`).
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

/// `nameIn(c, pre, d)`.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 80, 300, 6)];

/// `mic(cls, w)`: a handheld mic drawn upright (viewBox 60 × 150): grille
/// head, band, tapered handle.
Widget _mic(SplashCtx c, [double w = 60]) => SvgPaint(
      viewBox: const Rect.fromLTWH(0, 0, 60, 150),
      width: w,
      height: w * 2.5,
      shapes: [
        SvgShape.circle(30, 28, 25, fill: c.ink),
        // <g stroke-opacity=".35" stroke-width="2"> — SVG's own butt caps.
        SvgShape.path('M9 20h42M6 30h48M9 40h42M22 5v46M38 5v46', stroke: c.bg, width: 2, opacity: .35, cap: StrokeCap.butt, join: StrokeJoin.miter),
        SvgShape.rect(11, 52, 38, 9, rx: 3, fill: c.accent),
        SvgShape.path('M13 61h34l-8 82a5 5 0 0 1-5 5h-8a5 5 0 0 1-5-5z', fill: c.ink, opacity: .82),
      ],
    );

/// `words(txt)`: a short line split into words (at most six).
List<String> _words(String? txt) => (txt ?? '').trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(6).toList();

Widget _box(double w, double h, Color color, double r) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r))));

final List<SplashDef> musicC = [
  // ===================== RADIO ================================================

  // 1 — Station Cards ----------------------------------------------------------
  SplashDef(
    id: 'mus-station-cards',
    cat: 'music',
    sub: 'radio',
    name: 'Station Cards',
    line: 'Three station cards fan out from a stack and the middle one, your station, lifts up.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale', 'categories'],
    args: const {
      'brand': 'Bandwave',
      'tagline': 'Every station, live',
      'mark': 'wave',
      'sale': '98.4 FM',
      'categories': ['Talk', 'Jazz', 'Local', 'Sports'],
      'bg': '#c2361c',
      'ink': '#ffffff',
      'accent': '#ffe14d',
      'homeBg': '#fff6f2',
      'homeInk': '#2a0f08',
    },
    build: (c) {
      final cats = c.a.categories;
      final tint = cmix(c.bg, .7, const Color(0xFF000000));
      final bars = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 40, 22), width: 40, height: 22, shapes: [
        SvgShape.rect(0, 8, 5, 14, rx: 2.5, fill: c.ink),
        SvgShape.rect(9, 2, 5, 20, rx: 2.5, fill: c.ink),
        SvgShape.rect(18, 10, 5, 12, rx: 2.5, fill: c.ink),
        SvgShape.rect(27, 5, 5, 17, rx: 2.5, fill: c.ink),
        SvgShape.rect(36, 12, 4, 10, rx: 2, fill: c.ink),
      ]);
      // A card: 98 × 128 at left 50% − 49 (= 81), top 18; flex column,
      // centred, gap 12.
      Widget body(Color fill, List<Widget> kids, [List<BoxShadow>? shadow]) => SizedBox(
            width: 98,
            height: 128,
            child: DecoratedBox(
              decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(20), boxShadow: shadow),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [kids[0], const SizedBox(height: 12), kids[1]]),
            ),
          );
      Widget side(String part, String t) => Positioned(
            left: 81,
            top: 18,
            width: 98,
            height: 128,
            child: Part(part,
                origin: Alignment.bottomCenter,
                child: body(tint, [bars, Line(t, SplashFonts.grotesk(size: 15, weight: FontWeight.w700, height: 1, color: c.ink))])),
          );
      final art = SizedBox(
        width: 260,
        height: 156,
        child: Stack(clipBehavior: Clip.none, children: [
          side('stc-l', cats.isNotEmpty ? cats[0] : ''),
          side('stc-r', cats.length > 1 ? cats[1] : ''),
          Positioned(
            left: 81,
            top: 18,
            width: 98,
            height: 128,
            child: Part.builder('stc-m', origin: Alignment.bottomCenter, builder: (_, v) {
              // box-shadow 0 0 0 rgba(0,0,0,0) → 0 16px 28px rgba(0,0,0,.22).
              final k = v.v ?? 0;
              return body(
                c.ink,
                [c.mark(size: 44, color: c.bg), Line(c.a.sale ?? '', SplashFonts.grotesk(size: 16, weight: FontWeight.w700, height: 1, color: c.bg))],
                k <= 0 ? null : [cssShadow(0, 16 * k, 28 * k, Color.fromRGBO(0, 0, 0, .22 * k))],
              );
            }),
          ),
        ]),
      );
      return _col(c, art, pre: 'stc', font: 'grotesk', size: 48, gap: 8);
    },
    intro: (c) {
      Tk fan(String p, double deg, double x) => Tk(p, [const Kf(t: Tf()), Kf(t: Tf(x: x, rot: deg))], dur: 460, ease: Ease.out, delay: 140);
      return [
        _fadeUp('stc-m', 0, 260, 14),
        _fadeIn('stc-l', 40, 220),
        _fadeIn('stc-r', 40, 220),
        fan('stc-l', -14, -78),
        fan('stc-r', 14, 78),
        // The chosen card lifts (one transform track after its entrance).
        Tk('stc-m', const [Kf(t: Tf(), v: 0), Kf(t: Tf(y: -16), v: 1)], dur: 340, ease: Ease.out, delay: 470),
        ..._nameIn('stc', 560),
      ];
    },
  ),

  // ===================== KARAOKE ==============================================

  // 2 — Lyric Sweep ------------------------------------------------------------
  SplashDef(
    id: 'mus-lyric-sweep',
    cat: 'music',
    sub: 'karaoke',
    name: 'Lyric Sweep',
    line: 'A short lyric line lights up word by word as a colour bar sweeps under it; the name follows.',
    uses: const ['brand', 'tagline', 'colours', 'city'],
    args: const {
      'brand': 'Singalong',
      'tagline': 'Your stage, anywhere',
      'mark': 'star',
      'city': 'Sing it under city lights',
      'bg': '#120a2a',
      'ink': '#ffffff',
      'accent': '#ff4fd8',
      'homeBg': '#f8f4ff',
      'homeInk': '#120a2a',
    },
    build: (c) {
      final ws = _words(c.a['city'] as String?);
      final style = SplashFonts.sans(size: 24, weight: FontWeight.w600, height: 1.25);
      // The inline-block box shrinks to the line (max 340): measured, so a
      // wrapped line keeps the box (and the bar) 340 wide as in CSS.
      final space = SplashFonts.measure('a a', face: SplashFace.sans, size: 24) - SplashFonts.measure('aa', face: SplashFace.sans, size: 24);
      var total = 0.0;
      for (var i = 0; i < ws.length; i++) {
        total += SplashFonts.measure(ws[i], face: SplashFace.sans, size: 24) + (i > 0 ? space : 0);
      }
      final line = Wrap(alignment: WrapAlignment.center, spacing: space, children: [
        for (var i = 0; i < ws.length; i++) Part.builder('lsw-w$i', builder: (_, v) => Text(ws[i], style: style.copyWith(color: v.color2 ?? c.muted))),
      ]);
      final art = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SizedBox(
          width: total > 340 ? 340 : null,
          child: Stack(clipBehavior: Clip.none, children: [
            Padding(padding: const EdgeInsets.only(bottom: 14), child: Part('lsw-line', child: line)),
            Positioned(left: 0, right: 0, bottom: 0, height: 4, child: Part('lsw-bar', origin: Alignment.centerLeft, child: _box(double.infinity, 4, c.accent, 2))),
          ]),
        ),
      );
      return _col(c, art, pre: 'lsw', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      final ws = _words(c.a['city'] as String?);
      final n = ws.isEmpty ? 1 : ws.length;
      const t0 = 200, span = 520;
      return [
        _fadeIn('lsw-line', 0, 240),
        Tk('lsw-bar', const [Kf(t: Tf(sx: 0), o: 1), Kf(t: Tf(sx: 1), o: 1)], dur: span, ease: Ease.linear, delay: t0),
        // Each word takes the accent as the bar passes it.
        for (var i = 0; i < ws.length; i++) Tk('lsw-w$i', [Kf(color2: c.muted), Kf(color2: c.accent)], dur: 140, ease: Ease.out, delay: t0 + (span * i) / n),
        ..._nameIn('lsw', 600),
      ];
    },
  ),

  // 3 — Bouncing Ball ----------------------------------------------------------
  SplashDef(
    id: 'mus-bouncing-ball',
    cat: 'music',
    sub: 'karaoke',
    name: 'Bouncing Ball',
    line: 'A ball hops over four sung syllables, lighting each, then lands on top of the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'categories'],
    args: const {
      'brand': 'Hopsong',
      'tagline': 'Follow the ball, sing along',
      'mark': 'note',
      'categories': ['Sing', 'it', 'out', 'loud'],
      'bg': '#1b1036',
      'ink': '#fff7ee',
      'accent': '#ffb23f',
      'homeBg': '#fff8ef',
      'homeInk': '#1b1036',
    },
    build: (c) {
      final syl = c.a.categories.take(4).toList();
      final art = SizedBox(
        width: 280,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < syl.length; i++)
            Positioned(
              left: i * 70.0,
              top: 34,
              width: 70,
              child: Part.builder('bb-s$i',
                  builder: (_, v) => Line(syl[i], SplashFonts.sans(size: 20, weight: FontWeight.w700, height: 1, color: v.color2 ?? c.muted))),
            ),
          Positioned(left: 110, top: 90, width: 60, height: 60, child: Part('bb-mk', origin: Alignment.bottomCenter, child: c.mark(size: 60, color: c.ink))),
          Positioned(
            left: 132,
            top: 14,
            width: 16,
            height: 16,
            child: Part('bb-x',
                child: Part('bb-ball', child: SizedBox(width: 16, height: 16, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))))),
          ),
        ]),
      );
      return _col(c, art, pre: 'bb', size: 48, gap: 26);
    },
    intro: (c) {
      final n = c.a.categories.take(4).length;
      final nn = n == 0 ? 4 : n;
      // Touch times (ms) on each syllable, then the logo; x of each touch.
      const t = 820.0, land = t;
      final touch = const [150.0, 300.0, 450.0, 600.0].take(nn).toList();
      final xs = const [-105.0, -35.0, 35.0, 105.0].take(nn).toList();
      final xK = <Kf>[const Kf(t: Tf(x: -130), off: 0)];
      final yK = <Kf>[const Kf(t: Tf(y: -46), off: 0, ease: _fall)];
      for (var i = 0; i < touch.length; i++) {
        final o = touch[i] / t;
        xK.add(Kf(t: Tf(x: xs[i]), off: o));
        yK.add(Kf(t: const Tf(), off: o, ease: Ease.out));
        final nt = i < nn - 1 ? touch[i + 1] : land, peak = (touch[i] + nt) / 2 / t;
        yK.add(Kf(t: Tf(y: i < nn - 1 ? -34 : -44), off: peak, ease: i < nn - 1 ? _fall : Ease.out));
      }
      xK.add(const Kf(t: Tf(), off: 1));
      // Lands on the logo's top: ball bottom on the mark's top edge.
      yK.add(const Kf(t: Tf(y: 68), off: 1));
      return [
        Tk('bb-ball', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out),
        Tk('bb-x', xK, dur: t.toInt(), ease: Ease.linear),
        Tk('bb-ball', yK, dur: t.toInt(), ease: Ease.linear),
        for (var i = 0; i < n; i++)
          Tk('bb-s$i', [
            Kf(o: 0, color2: c.muted, off: 0),
            Kf(o: 1, color2: c.muted, off: (touch[i] - 40) / (touch[i] + 120)),
            Kf(o: 1, color2: c.accent, off: 1),
          ], dur: (touch[i] + 120).toInt(), ease: Ease.out),
        // The logo appears as the ball nears, and gives a small squash on landing.
        Tk('bb-mk', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 480),
        Tk('bb-mk', const [Kf(t: Tf(sx: 1, sy: 1)), Kf(t: Tf(sx: 1.06, sy: .92), off: .35), Kf(t: Tf(sx: 1, sy: 1))], dur: 170, ease: Ease.out, delay: land, add: true),
        ..._nameIn('bb', 600),
      ];
    },
  ),

  // 4 — Mic Swing --------------------------------------------------------------
  SplashDef(
    id: 'mus-mic-swing',
    cat: 'music',
    sub: 'karaoke',
    name: 'Mic Swing',
    line: 'A handheld mic swings in on its cord, rocks once and comes to rest upright.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Micdrop',
      'tagline': 'Karaoke night, at home',
      'mark': 'star',
      'bg': '#2a0d3d',
      'ink': '#fff3fb',
      'accent': '#ff6fb5',
      'homeBg': '#fff5fa',
      'homeInk': '#2a0d3d',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 170);
      final art = SizedBox(
        width: 200,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('ms-cord',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M100 168C100 178 70 178 58 166S36 140 14 150', stroke: c.accent, width: 3)])),
          ),
          // transform-origin 26px 130px = its bottom centre.
          Positioned(left: 74, top: 36, width: 52, height: 130, child: Part('ms-mic', origin: Alignment.bottomCenter, child: _mic(c, 52))),
        ]),
      );
      return _col(c, art, pre: 'ms', size: 50, gap: 30);
    },
    intro: (c) => [
      _fadeIn('ms-mic', 0, 200),
      _draw('ms-cord', 0, 460, Ease.out),
      // A damped swing about the base: in from the left, one rock, upright.
      Tk('ms-mic', const [
        Kf(t: Tf(rot: -58), off: 0, ease: Ease.inOut),
        Kf(t: Tf(rot: 14), off: .42, ease: Ease.inOut),
        Kf(t: Tf(rot: -5), off: .7, ease: Ease.inOut),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 760, ease: Ease.linear),
      ..._nameIn('ms', 600),
    ],
  ),

  // 5 — Lyric Scroll -----------------------------------------------------------
  SplashDef(
    id: 'mus-lyric-scroll',
    cat: 'music',
    sub: 'karaoke',
    name: 'Lyric Scroll',
    line: 'Lyric lines scroll up like a karaoke screen and the middle line locks bright.',
    uses: const ['brand', 'tagline', 'colours', 'city'],
    args: const {
      'brand': 'Chorusly',
      'tagline': 'Every word, on cue',
      'mark': 'note',
      'city': 'Tonight the whole room sings',
      'bg': '#0e1430',
      'ink': '#f2f4ff',
      'accent': '#7cf0d0',
      'homeBg': '#f4f6ff',
      'homeInk': '#0e1430',
    },
    build: (c) {
      Widget bar(double w) => Opacity(opacity: .18, child: _box(w, 12, c.ink, 6));
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('lsc-a', child: bar(150)),
        const SizedBox(height: 28),
        Part('lsc-mid',
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Part.builder('lsc-txt',
                  builder: (_, v) => Text(c.a['city'] as String? ?? '',
                      textAlign: TextAlign.center, style: SplashFonts.sans(size: 20, weight: FontWeight.w600, height: 1.25, color: v.color2 ?? c.accent))),
            )),
        const SizedBox(height: 28),
        Part('lsc-b', child: bar(180)),
      ]);
      return _col(c, art, pre: 'lsc', size: 50, gap: 26);
    },
    intro: (c) {
      Tk up(String p, num d) => Tk(p, const [Kf(o: 0, t: Tf(y: 46)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: d);
      return [
        up('lsc-a', 0),
        up('lsc-mid', 60),
        up('lsc-b', 120),
        // The sung line locks: it brightens to the accent (color-mix() → a
        // colour: Chrome interpolates in Oklab).
        Tk('lsc-txt', [Kf(color2: cmix(c.ink, .55, c.bg)), Kf(color2: c.accent)], dur: 320, ease: Ease.out, delay: 460, oklab: true),
        ..._nameIn('lsc', 600),
      ];
    },
  ),

  // 6 — Score Meter ------------------------------------------------------------
  SplashDef(
    id: 'mus-score-meter',
    cat: 'music',
    sub: 'karaoke',
    name: 'Score Meter',
    line: 'Pitch bars fill up one after another and a star pops at the end of the run.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Pitchstar',
      'tagline': 'Sing, score, repeat',
      'mark': 'star',
      'bg': '#170b33',
      'ink': '#ffffff',
      'accent': '#ffd23f',
      'homeBg': '#fbf8ff',
      'homeInk': '#170b33',
    },
    build: (c) {
      const hs = [34.0, 52.0, 44.0, 70.0, 58.0, 84.0, 96.0];
      final art = SizedBox(
        width: 250,
        height: 110,
        child: Stack(clipBehavior: Clip.none, children: [
          // bottom −10, height 3 → top 117.
          Positioned(left: 0, top: 117, width: 172, height: 3, child: Part('sm-base', origin: Alignment.centerLeft, child: Opacity(opacity: .2, child: _box(172, 3, c.ink, 2)))),
          for (var i = 0; i < hs.length; i++)
            Positioned(
              left: i * 26.0,
              top: 110 - hs[i],
              width: 16,
              height: hs[i],
              child: Part('sm-b$i', origin: Alignment.bottomCenter, child: Opacity(opacity: toFixed(.5 + i * .08, 2), child: _box(16, hs[i], c.accent, 8))),
            ),
          // bottom 26 → top 110 − 26 − 64 = 20.
          Positioned(left: 186, top: 20, width: 64, height: 64, child: Part('sm-star', child: c.mark(size: 64, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sm', font: 'sans', size: 48, gap: 34);
    },
    intro: (c) => [
      Tk('sm-base', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 360, ease: Ease.out),
      for (var i = 0; i < 7; i++) Tk('sm-b$i', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 300, ease: Ease.out, delay: 40 + i * 55),
      Tk('sm-star', const [Kf(o: 0, t: Tf(s: .6, rot: -20)), Kf(o: 1, t: Tf(s: 1, rot: 0))], spring: Spring.pop, delay: 430),
      ..._nameIn('sm', 600),
    ],
  ),

  // 7 — Duet Split -------------------------------------------------------------
  SplashDef(
    id: 'mus-duet-split',
    cat: 'music',
    sub: 'karaoke',
    name: 'Duet Split',
    line: 'Two halves of the logo slide in from either side, one per singer, and meet as one.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Duetto',
      'tagline': 'Two voices, one song',
      'mark': 'note',
      'bg': '#1a0f2e',
      'ink': '#ffffff',
      'accent': '#ff5f9e',
      'homeBg': '#fff6fa',
      'homeInk': '#1a0f2e',
    },
    build: (c) {
      // Each half: `position:absolute; inset:0; clip-path: inset(…)` — the
      // clip is the element's own, so it moves with its transform.
      Widget half(String p, ClipInset clip, Color color) => Positioned.fill(child: Part(p, child: ShapeClip(clip, child: c.mark(size: 120, color: color))));
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          half('du-l', ClipInset.pct(0, .5, 0, 0), c.accent),
          half('du-r', ClipInset.pct(0, 0, 0, .5), c.ink),
        ]),
      );
      return _col(c, art, pre: 'du', size: 50, gap: 30);
    },
    intro: (c) {
      Tk slide(String p, double x) => Tk(p, [Kf(o: 0, t: Tf(x: x)), const Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 40);
      return [
        slide('du-l', -130),
        slide('du-r', 130),
        ..._nameIn('du', 560),
      ];
    },
  ),

  // 8 — Spotlight --------------------------------------------------------------
  SplashDef(
    id: 'mus-spotlight',
    cat: 'music',
    sub: 'karaoke',
    name: 'Spotlight',
    line: 'A soft spotlight cone fades down over a mic stand and the name, like the stage is yours.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Micstand',
      'tagline': 'Your turn to shine',
      'mark': 'star',
      'bg': '#0b0716',
      'ink': '#fff6e8',
      'accent': '#ffcf7a',
      'homeBg': '#fffaf2',
      'homeInk': '#0b0716',
    },
    build: (c) => Stack(fit: StackFit.expand, children: [
      Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: 640,
        child: Part('spl-cone',
            child: ShapeClip(
              ClipPoly.pct(const [(.46, 0), (.54, 0), (.92, 1), (.08, 1)]),
              child: CssBackground([
                CssLinearLayer(180, [cmix(c.accent, .34, transparent), cmix(c.accent, .10, transparent), transparent], const [0, .8, 1], premul: true),
              ]),
            )),
      ),
      // left 50% − 150 = 45, top 574, 300 × 56, border-radius 50%.
      Positioned(
        left: 45,
        top: 574,
        width: 300,
        height: 56,
        child: Part('spl-pool', child: RadialGlow(colors: [cmix(c.accent, .24, transparent), transparent], premul: true)),
      ),
      _col(c, Padding(padding: const EdgeInsets.only(top: 40), child: Part('spl-mic', child: _mic(c, 50))), pre: 'spl', size: 50, gap: 28),
    ]),
    intro: (c) => [
      // The light fades down from the top (a wipe plus a fade: never blinks).
      Tk('spl-cone', [
        Kf(o: 0, clip: ClipPoly.pct(const [(.46, 0), (.54, 0), (.54, 0), (.46, 0)])),
        Kf(o: 1, clip: ClipPoly.pct(const [(.46, 0), (.54, 0), (.92, 1), (.08, 1)])),
      ], dur: 620, ease: Ease.inOut),
      _fadeIn('spl-pool', 360, 400),
      _fadeUp('spl-mic', 180, 420, 12),
      ..._nameIn('spl', 560),
    ],
  ),

  // ===================== DJ & MIXING ==========================================

  // 9 — Crossfader -------------------------------------------------------------
  SplashDef(
    id: 'mus-crossfader',
    cat: 'music',
    sub: 'djmix',
    name: 'Crossfader',
    line: 'A crossfader slides from left to centre and the two deck colours glide together into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Crossfade',
      'tagline': 'Mix it live',
      'mark': 'knot',
      'bg': '#050505',
      'ink': '#ffffff',
      'accent': '#00e5ff',
      'homeBg': '#f4f4f4',
      'homeInk': '#050505',
    },
    build: (c) {
      final b = c.a.color('accent2') ?? cmix(c.accent, .4, c.ink);
      // A deck disc: 104 px round, `mix-blend-mode: screen` (blends with the
      // background under it). Its inline opacity .9 is what its track animates.
      Widget disc(String p, double x, Color col) => Positioned(
            left: x,
            top: 0,
            width: 104,
            height: 104,
            child: Builder(
                builder: (ctx) => BlendLayer(
                    mode: BlendMode.screen,
                    values: Part.valuesOf(ctx, p),
                    child: SizedBox(width: 104, height: 104, child: DecoratedBox(decoration: BoxDecoration(color: col, shape: BoxShape.circle))))),
          );
      final art = SizedBox(
        width: 240,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            width: 240,
            height: 104,
            child: Stack(clipBehavior: Clip.none, children: [
              disc('cf-a', 32, c.accent),
              disc('cf-b', 104, b),
              Positioned(left: 88, top: 20, child: Part('cf-mk', child: c.mark(size: 64, color: c.ink))),
            ]),
          ),
          // Their inline opacities (.22, .35) are replaced by the fade-in
          // tracks (which end at 1), as in the HTML.
          Positioned(left: 30, top: 148, width: 180, height: 6, child: Part('cf-track', child: _box(180, 6, c.ink, 3))),
          Positioned(left: 119, top: 138, width: 2, height: 26, child: Part('cf-mid', child: ColoredBox(color: c.ink))),
          Positioned(left: 106, top: 136, width: 28, height: 30, child: Part('cf-knob', child: _box(28, 30, c.ink, 7))),
        ]),
      );
      return _col(c, art, pre: 'cf', font: 'grotesk', size: 48, gap: 24);
    },
    intro: (c) {
      Tk glide(String p, double x) => Tk(p, [Kf(o: 0, t: Tf(x: x)), const Kf(o: .9, t: Tf())], dur: 600, ease: Ease.inOut, delay: 120);
      return [
        _fadeIn('cf-track', 0, 240),
        _fadeIn('cf-mid', 40, 240),
        Tk('cf-knob', const [Kf(o: 0, t: Tf(x: -76), off: 0), Kf(o: 1, t: Tf(x: -76), off: .25), Kf(o: 1, t: Tf())], dur: 720, ease: Ease.inOut),
        // Deck A sits left at full, deck B comes in as the fader moves; both meet.
        glide('cf-a', -60),
        glide('cf-b', 60),
        Tk('cf-mk', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 520),
        ..._nameIn('cf', 600),
      ];
    },
  ),

  // 10 — Platter Stop ----------------------------------------------------------
  SplashDef(
    id: 'mus-platter-stop',
    cat: 'music',
    sub: 'djmix',
    name: 'Platter Stop',
    line: 'A jog wheel spins, slows and stops with its cue mark lined up at the top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Cuepoint',
      'tagline': 'Drop it on the one',
      'mark': 'note',
      'bg': '#0a0a12',
      'ink': '#f4f6ff',
      'accent': '#9dff3a',
      'homeBg': '#f6f7fb',
      'homeInk': '#0a0a12',
    },
    build: (c) {
      final art = SizedBox(
        width: 172,
        height: 182,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            width: 172,
            height: 12,
            child: Part('ps-ptr', child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 172, 12), shapes: [SvgShape.path('M79 0h14l-7 10z', fill: c.accent)])),
          ),
          Positioned(
            left: 6,
            top: 16,
            width: 160,
            height: 160,
            child: Part('ps-wheel',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 160, 160), shapes: [
                      // fill opaque, stroke-opacity .3.
                      SvgShape.circle(80, 80, 78, fill: cmix(c.ink, .08, c.bg)),
                      SvgShape.circle(80, 80, 78, stroke: c.ink, width: 3, opacity: .3),
                      for (final r in const [66.0, 56.0, 46.0]) SvgShape.circle(80, 80, r, stroke: c.ink, width: 2, opacity: .12),
                      SvgShape.rect(76, 6, 8, 24, rx: 4, fill: c.accent),
                    ]),
                  ),
                  Positioned(left: 52, top: 52, child: c.mark(size: 56, color: c.ink)),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'ps', font: 'grotesk', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('ps-wheel', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out),
      // Spins at speed and decelerates to rest with the cue mark at 12.
      Tk('ps-wheel', const [Kf(t: Tf(rot: -540)), Kf(t: Tf(rot: 0))], dur: 860, ease: Ease.out),
      _fadeUp('ps-ptr', 420, 300, -6),
      ..._nameIn('ps', 600),
    ],
  ),
];
