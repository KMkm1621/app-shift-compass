// Real estate splashes A (variants/est-a.js) — buy a home (8) and rent a place (2).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Real estate is calm, trustworthy and plain: a home is a big decision. No
// shaking, flashing or loops; the only figure is the app's `sale`, shown as
// decoration. The two rent splashes allow one small damped swing.

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the est-a.js helpers) -------------------------------------

/// est-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// est-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// est-a.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// est-a.js `blurIn` (default 360 ms, dy 8, blur 6).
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
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (360 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// A pill with a 1.5 px border (`border: 1.5px solid color-mix(ink p%,
/// transparent)`), padding [py] × [px] and 600 14/1 Inter text.
Widget _pill(SplashCtx c, String text, {required double py, required double px, required double inkPct, double? maxWidth}) {
  final style = SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.ink, height: 1);
  return Builder(builder: (context) {
    final b = cssBorderWidth(context, 1.5);
    return Container(
      constraints: maxWidth == null ? null : BoxConstraints(maxWidth: maxWidth),
      // Container adds the border's width to the padding itself (as CSS
      // lays a border-box pill out round its text): 14 + 2 × 9 + 2 × 1 = 34.
      padding: EdgeInsets.symmetric(horizontal: px, vertical: py),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: cmix(c.ink, inkPct, transparent), width: b),
      ),
      child: Text(text, maxLines: 1, softWrap: false, overflow: maxWidth == null ? TextOverflow.visible : TextOverflow.ellipsis, style: style),
    );
  });
}

final List<SplashDef> realestateA = [
  // ===================== BUY A HOME ===========================================

  // 1 — Roofline Draw ----------------------------------------------------------
  SplashDef(
    id: 'est-roofline-draw',
    cat: 'realestate',
    sub: 'homebuy',
    name: 'Roofline Draw',
    line: 'The house logo draws itself: roof and walls first, then the door; the name fades in under it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gablewood', 'tagline': 'Homes worth coming back to', 'mark': 'house', 'bg': '#f6f3ee', 'ink': '#1d2a24', 'accent': '#2f6f5e', 'homeBg': '#fbfaf7', 'homeInk': '#1d2a24'},
    build: (c) {
      // `$$('.rd-mark path')`: the first <path> is the walls, the second the
      // door; any other piece (a circle, a rect) is not drawn on.
      final shapes = Mark.shapes(c.a.mark, c.accent);
      final art = SizedBox(
        width: 104,
        height: 104,
        child: Builder(builder: (ctx) {
          final walls = Part.valuesOf(ctx, 'rd-walls').draw, door = Part.valuesOf(ctx, 'rd-door').draw;
          var n = 0;
          final each = [
            for (final s in shapes)
              if (s.d != null || s.asPath)
                switch (n++) {
                  0 => walls,
                  1 => door,
                  _ => 1.0,
                }
              else
                1.0,
          ];
          return c.mark(size: 104, color: c.accent, drawEach: each);
        }),
      );
      return _col(c, art, pre: 'rd', size: 48, gap: 24);
    },
    intro: (c) {
      final paths = Mark.shapes(c.a.mark, c.accent).where((s) => s.d != null || s.asPath).length;
      return [
        if (paths > 0) _draw('rd-walls', 0, 560, Ease.inOut),
        if (paths > 1) _draw('rd-door', 380, 300, Ease.out),
        ..._nameIn('rd', 460),
      ];
    },
  ),

  // 2 — Door Open --------------------------------------------------------------
  SplashDef(
    id: 'est-door-open',
    cat: 'realestate',
    sub: 'homebuy',
    name: 'Door Open',
    line: 'A doorway draws and its closed door swings open inward onto the logo; the name follows beneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lintel', 'tagline': 'Step into your next home', 'mark': 'house', 'bg': '#fbf7f1', 'ink': '#2a211b', 'accent': '#b4532a', 'homeBg': '#fffdf9', 'homeInk': '#2a211b'},
    build: (c) {
      Widget inset(double top) => Positioned(
            left: 16,
            right: 16,
            top: top,
            height: 68,
            child: Opacity(
              opacity: .35,
              child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(5), border: Border.all(color: c.bg, width: 2))),
            ),
          );
      // The doorway frames the logo only; the name and tagline sit under it
      // at full width, so a long name never meets the door posts.
      final frame = SizedBox(
        width: 150,
        height: 190,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('do-jamb',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 150, 190), draw: v.draw, shapes: [
                      SvgShape.path('M3 190V14a11 11 0 0 1 11-11h122a11 11 0 0 1 11 11v176', stroke: c.ink.withValues(alpha: .32), width: 3),
                    ])),
          ),
          // place-items: center → the 60 px mark at (45, 65).
          Positioned(left: 45, top: 65, child: Part('do-mark', child: c.mark(size: 60, color: c.accent))),
          // left 8, top 8, right 8, bottom 0; transform-origin 0 50%.
          Positioned(
            left: 8,
            top: 8,
            right: 8,
            bottom: 0,
            child: Part(
              'do-panel',
              origin: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.vertical(top: Radius.circular(8))),
                child: Stack(children: [
                  inset(16),
                  inset(96),
                  Positioned(right: 14, top: 100, child: _box(10, 10, c.bg, BorderRadius.circular(5))),
                ]),
              ),
            ),
          ),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          frame,
          const SizedBox(height: 28),
          Part('do-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
          const SizedBox(height: 12),
          Part('do-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _draw('do-jamb', 0, 420, Ease.out),
      // The door: appears closed, swings away on its left hinge, fades as it
      // turns edge-on.
      Tk('do-panel', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .2),
        Kf(o: 1, off: .78, ease: Ease.out),
        Kf(o: 0, off: 1),
      ], dur: 760, ease: Ease.linear, delay: 0),
      Tk('do-panel', const [Kf(t: Tf(persp: 900, rotY: 0)), Kf(t: Tf(persp: 900, rotY: -88))], dur: 560, ease: Ease.inOut, delay: 200),
      Tk('do-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 300),
      ..._nameIn('do', 440),
    ],
  ),

  // 3 — Pin Drop ---------------------------------------------------------------
  SplashDef(
    id: 'est-pin-drop',
    cat: 'realestate',
    sub: 'homebuy',
    name: 'Pin Drop',
    line: 'A map pin springs down onto a ring on the ground, the place name pops up beside it and the ring widens once.',
    uses: const ['brand', 'tagline', 'city', 'colours'],
    args: const {'brand': 'Plotpoint', 'tagline': 'Homes on the streets you know', 'mark': 'pin', 'city': 'Elm Hollow', 'bg': '#f2f6f8', 'ink': '#13283a', 'accent': '#e2583e', 'homeBg': '#fbfcfd', 'homeInk': '#13283a'},
    build: (c) {
      final city = c.a['city'] == null ? '' : '${c.a['city']}';
      final art = SizedBox(
        width: 320,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // An SVG element scales from the viewBox origin (transform-box:
          // view-box; transform-origin 0 0), not its own centre.
          Positioned.fill(
            child: Part('pd-ring',
                origin: Alignment.topLeft,
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 320, 150), shapes: [SvgShape.ellipse(160, 132, 34, 10, stroke: c.accent, width: 3)])),
          ),
          Positioned(
            left: 126,
            top: 122,
            width: 68,
            height: 20,
            child: Part('pd-wave',
                child: DecoratedBox(
                    decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.elliptical(34, 10)),
                  border: Border.all(color: c.accent, width: 2),
                ))),
          ),
          Positioned(
            left: 138,
            top: 72,
            child: Part('pd-pin',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 44, 60), width: 44, height: 60, shapes: [
                  SvgShape.path('M22 60S2 38 2 22a20 20 0 0 1 40 0c0 16-20 38-20 38z', fill: c.accent),
                  SvgShape.circle(22, 21, 8, fill: c.bg),
                ])),
          ),
          // max-width 128 (border-box): text ellipsised past 128 − 24 − 3.
          Positioned(
            left: 192,
            top: 76,
            child: Part('pd-label', origin: Alignment.centerLeft, child: _pill(c, city, py: 7, px: 12, inkPct: .28, maxWidth: 128)),
          ),
        ]),
      );
      return _col(c, art, pre: 'pd', font: 'sans', size: 44, gap: 26);
    },
    intro: (c) => [
      Tk('pd-ring', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      Tk('pd-pin', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 60),
      Tk('pd-pin', const [Kf(t: Tf(y: -64)), Kf(t: Tf())], spring: Spring.soft, delay: 60),
      // The ring widens once as the pin lands (one opacity track: in and out).
      Tk('pd-wave', const [Kf(o: 0, off: 0), Kf(o: .55, off: .15), Kf(o: 0, off: 1)], dur: 560, ease: Ease.out, delay: 300),
      Tk('pd-wave', const [Kf(t: Tf(s: 1)), Kf(t: Tf(s: 2.1))], dur: 560, ease: Ease.out, delay: 300),
      Tk('pd-label', const [Kf(o: 0, t: Tf(x: -6, s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 360),
      ..._nameIn('pd', 480),
    ],
  ),

  // 4 — Key Turn ---------------------------------------------------------------
  SplashDef(
    id: 'est-key-turn',
    cat: 'realestate',
    sub: 'homebuy',
    name: 'Key Turn',
    line: 'A key slides into a round lock and turns a quarter; the name slides down out from behind the lock.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Turnbolt', 'tagline': 'The keys to your own place', 'mark': 'key', 'bg': '#10221c', 'ink': '#eef4ef', 'accent': '#d9b26a', 'homeBg': '#f5f8f6', 'homeInk': '#10221c'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 200);
      final lock = SizedBox(
        width: 220,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          // rotate(90 110 146): the ring starts at 6 o'clock.
          Positioned.fill(
            child: Part.builder('kt-plate',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(110, 146, 42, stroke: c.ink.withValues(alpha: .4), width: 3, start: 90)])),
          ),
          Positioned.fill(
            child: Part('kt-hole',
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.circle(110, 141, 7, fill: c.ink),
                  SvgShape.path('M106 144h8l3 17h-14z', fill: c.ink),
                ])),
          ),
          Positioned.fill(
            child: Part('kt-slide',
                child: Stack(clipBehavior: Clip.none, children: [
                  // transform-origin 14px 20px of the 120 × 40 box.
                  Positioned(
                    left: 96,
                    top: 126,
                    width: 120,
                    height: 40,
                    child: Part('kt-rot',
                        origin: const Alignment(14 / 120 * 2 - 1, 0),
                        child: SvgPaint(viewBox: const Rect.fromLTWH(96, 126, 120, 40), shapes: [
                          SvgShape.path('M110 146H178M142 146v12M156 146v8', stroke: c.accent, width: 7),
                          SvgShape.circle(194, 146, 16, stroke: c.accent, width: 7),
                        ])),
                  ),
                ])),
          ),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          lock,
          const SizedBox(height: 14),
          // The slot: 358 wide, overflow hidden, padding 6 0 4.
          ClipRect(
            child: SizedBox(
              width: 358,
              child: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 4),
                child: Center(child: Part('kt-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46)))),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Part('kt-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _draw('kt-plate', 0, 380, Ease.out),
      _fadeIn('kt-hole', 60, 260),
      Tk('kt-slide', const [Kf(o: 0, t: Tf(x: 36)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 80),
      // The quarter turn: key points up when the lock opens.
      Tk('kt-rot', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -90))], dur: 380, ease: Ease.inOut, delay: 380),
      // The name slides down out of the slot under the lock.
      Tk('kt-word', const [Kf(o: 0, t: Tf(y: -58), off: 0), Kf(o: 1, off: .35), Kf(o: 1, t: Tf(), off: 1)], dur: 380, ease: Ease.out, delay: 560),
      _fadeUp('kt-tag', 660, 300, 6),
    ],
  ),

  // 5 — Price Flip -------------------------------------------------------------
  SplashDef(
    id: 'est-price-flip',
    cat: 'realestate',
    sub: 'homebuy',
    name: 'Price Flip',
    line: 'A tag hung from a nail on a short string flips down into view carrying the home\'s details; the name settles below it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Tagwell',
      'tagline': 'Every home, priced in plain sight',
      'mark': 'tag',
      'sale': '3 bed · 2 bath',
      'bg': '#f4f1ea',
      'ink': '#14202c',
      'accent': '#1f4d7a',
      'homeBg': '#fbfaf6',
      'homeInk': '#14202c'
    },
    build: (c) {
      const white = Color(0xFFFFFFFF);
      // A nail, a string from it into the tag's eyelet (top centre), and the
      // tag: the string is drawn over the card so it reads as threaded.
      // Wrapper padding-top 34; the string 48 tall from the top (ends at the
      // eyelet's centre, 14 px into the card); the nail centred on its top.
      final art = Stack(clipBehavior: Clip.none, children: [
        Padding(
          padding: const EdgeInsets.only(top: 34),
          // transform-origin 50% 0.
          child: Part(
            'pf-card',
            origin: Alignment.topCenter,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [cssShadow(0, 10, 24, const Color.fromRGBO(0, 0, 0, .45), spread: -14)],
              ),
              child: Stack(clipBehavior: Clip.none, children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 18),
                  child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 24, weight: FontWeight.w700, color: white, height: 1, ls: -.01)),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 8,
                  height: 12,
                  child: Center(
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: white, width: 2.5)),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 48,
          child: Center(
            child: Part.builder('pf-string',
                builder: (_, v) => SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 4, 48),
                    width: 4,
                    height: 48,
                    draw: v.draw,
                    shapes: [SvgShape.path('M2 0V48', stroke: c.ink.withValues(alpha: .45), width: 2)])),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: -5,
          height: 10,
          child: Center(child: Part('pf-nail', child: _box(10, 10, c.ink, BorderRadius.circular(5)))),
        ),
      ]);
      return _col(c, art, pre: 'pf', size: 46, gap: 30);
    },
    intro: (c) => [
      _fadeIn('pf-nail', 0, 160),
      _draw('pf-string', 0, 220, Ease.out),
      Tk('pf-card', const [Kf(o: 0, off: 0), Kf(o: 1, off: .3), Kf(o: 1, off: 1)], dur: 520, ease: Ease.out, delay: 80),
      Tk('pf-card', const [Kf(t: Tf(persp: 700, rotX: -96)), Kf(t: Tf(persp: 700, rotX: 0))], dur: 560, ease: Ease.out, delay: 80),
      ..._nameIn('pf', 440),
    ],
  ),

  // 6 — Window Focus -----------------------------------------------------------
  SplashDef(
    id: 'est-window-focus',
    cat: 'realestate',
    sub: 'homebuy',
    name: 'Window Focus',
    line: 'Four lit window panes come into focus from a blur and settle into a house outline that draws around them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Paneview', 'tagline': 'See it before you visit', 'mark': 'house', 'bg': '#1b2433', 'ink': '#f1efe8', 'accent': '#f2b660', 'homeBg': '#f7f6f2', 'homeInk': '#1b2433'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 124, 124);
      SvgShape pane(double x, double y) => SvgShape.rect(x, y, 19, 19, rx: 3, fill: c.accent);
      final art = SizedBox(
        width: 124,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('wf-house',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      SvgShape.path('M10 60 62 14l52 46M24 48v68h76V48', stroke: c.ink, width: 6),
                    ])),
          ),
          // transform-origin 62px 80px of the 124 × 124 box.
          Positioned.fill(
            child: Part('wf-panes',
                origin: const Alignment(0, 80 / 124 * 2 - 1),
                child: SvgPaint(viewBox: vb, shapes: [pane(41, 59), pane(64, 59), pane(41, 82), pane(64, 82)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'wf', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('wf-panes', const [
        Kf(o: 0, blur: 10, t: Tf(s: 2.2), off: 0),
        Kf(o: 1, off: .3),
        Kf(o: 1, blur: 0, t: Tf(s: 1), off: 1),
      ], dur: 620, ease: Ease.out),
      _draw('wf-house', 340, 460, Ease.inOut),
      ..._nameIn('wf', 520),
    ],
  ),

  // 7 — Chip Cascade -----------------------------------------------------------
  SplashDef(
    id: 'est-chip-cascade',
    cat: 'realestate',
    sub: 'homebuy',
    name: 'Chip Cascade',
    line: 'Four search chips slide out from under the logo tile, one after another, and line up beneath it.',
    uses: const ['brand', 'tagline', 'mark', 'categories', 'colours'],
    args: const {
      'brand': 'Hearthfind',
      'tagline': 'Search homes the simple way',
      'mark': 'house',
      'categories': ['Buy', 'Map', 'Saved', 'Open homes'],
      'bg': '#fff8f2',
      'ink': '#2b1a12',
      'accent': '#c94f24',
      'homeBg': '#fffcf9',
      'homeInk': '#2b1a12'
    },
    build: (c) {
      final words = c.a.ownCategories.where((w) => w.isNotEmpty).take(4).toList();
      final tile = Part(
        'cc-tile',
        child: Container(
          width: 80,
          height: 80,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(22)),
          child: c.mark(size: 50, color: c.bg),
        ),
      );
      final chips = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < words.length; i++) Part('cc-chip$i', child: _pill(c, words[i], py: 9, px: 14, inkPct: .24)),
        ]),
      );
      // The tile sits over the chips (z-index 2 over 1): they slide out
      // from under it.
      final art = Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        Padding(padding: EdgeInsets.only(top: words.isEmpty ? 80 : 100), child: words.isEmpty ? const SizedBox(width: 80) : chips),
        tile,
      ]);
      return _col(c, art, pre: 'cc', size: 44, gap: 30);
    },
    intro: (c) {
      final n = c.a.ownCategories.where((w) => w.isNotEmpty).take(4).length;
      return [
        Tk('cc-tile', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
        for (var i = 0; i < n; i++) Tk('cc-chip$i', const [Kf(o: 0, t: Tf(y: -62, s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 200 + i * 60),
        ..._nameIn('cc', 520),
      ];
    },
  ),

  // 8 — Skyline Wipe -----------------------------------------------------------
  SplashDef(
    id: 'est-skyline-wipe',
    cat: 'realestate',
    sub: 'homebuy',
    name: 'Skyline Wipe',
    line: 'A line of rooftops draws from left to right, and the name is wiped in beneath it at the same pace.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Skylot', 'tagline': 'Find your corner of the city', 'mark': 'house', 'bg': '#0f1b2d', 'ink': '#f3f5f8', 'accent': '#6fc3d8', 'homeBg': '#f6f8fa', 'homeInk': '#0f1b2d'},
    build: (c) {
      final art = Part.builder('sw-line',
          builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 300, 96), width: 300, height: 96, draw: v.draw, shapes: [
                SvgShape.path('M0 94H22V64H44V74H64V38H86V56H104V24L118 10 132 24V50H154V66H174V44H196V70H216V30H240V60H262V76H282V58H300', stroke: c.accent, width: 3),
              ]));
      return _col(c, art, pre: 'sw', font: 'grotesk', size: 48, gap: 26);
    },
    intro: (c) => [
      _draw('sw-line', 0, 640, Ease.inOut),
      Tk('sw-word', [Kf(clip: ClipInset.pct(-.1, 1, -.1, 0)), Kf(clip: ClipInset.pct(-.1, 0, -.1, 0))], dur: 600, ease: Ease.inOut, delay: 120),
      _fadeUp('sw-tag', 620, 300, 6),
    ],
  ),

  // ===================== RENT A PLACE =========================================

  // 9 — Keyring Swing ----------------------------------------------------------
  SplashDef(
    id: 'est-keyring-swing',
    cat: 'realestate',
    sub: 'homerent',
    name: 'Keyring Swing',
    line: 'A key hangs from a ring and swings to and fro a few times, coming to rest; then the name fades in.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Latchly', 'tagline': 'Rentals with the keys ready', 'mark': 'key', 'bg': '#1d2b4f', 'ink': '#f4f2ff', 'accent': '#ffc46b', 'homeBg': '#f6f5fc', 'homeInk': '#1d2b4f'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 190);
      final art = SizedBox(
        width: 160,
        height: 190,
        child: Stack(clipBehavior: Clip.none, children: [
          // rotate(90 80 22): the ring starts at 6 o'clock.
          Positioned.fill(
            child: Part.builder('kr-ring',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(80, 22, 18, stroke: c.ink.withValues(alpha: .7), width: 4, start: 90)])),
          ),
          // transform-origin 80px 40px of the 160 × 190 box.
          Positioned.fill(
            child: Part('kr-key',
                origin: const Alignment(0, 40 / 190 * 2 - 1),
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.circle(80, 66, 20, stroke: c.accent, width: 7),
                  SvgShape.path('M80 40V46M80 86V184M80 160H98M80 176H94', stroke: c.accent, width: 7),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'kr', font: 'sans', size: 44, gap: 24);
    },
    intro: (c) => [
      _draw('kr-ring', 0, 300, Ease.out),
      _fadeIn('kr-key', 40, 200),
      // One damped swing (each leg eases out and in at the turn), no loop.
      Tk('kr-key', const [
        Kf(t: Tf(rot: 24), off: 0, ease: Ease.inOut),
        Kf(t: Tf(rot: -13), off: .32, ease: Ease.inOut),
        Kf(t: Tf(rot: 7), off: .58, ease: Ease.inOut),
        Kf(t: Tf(rot: -2.5), off: .8, ease: Ease.out),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 760, ease: Ease.linear, delay: 40),
      ..._nameIn('kr', 540),
    ],
  ),

  // 10 — Floorplan Trace -------------------------------------------------------
  SplashDef(
    id: 'est-floorplan-trace',
    cat: 'realestate',
    sub: 'homerent',
    name: 'Floorplan Trace',
    line: 'A room\'s walls trace on like a floor plan, then its door swings open along a drawn arc; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Plancraft', 'tagline': 'Know the room before you move', 'mark': 'house', 'bg': '#f3f0fa', 'ink': '#241b4a', 'accent': '#6b55e0', 'homeBg': '#fbfaff', 'homeInk': '#241b4a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 150);
      Widget drawn(String part, SvgShape shape) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [shape])));
      final art = SizedBox(
        width: 200,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          drawn('fp-walls', SvgShape.path('M84 140H180V10H20V140H44', stroke: c.ink, width: 6)),
          drawn('fp-wall2', SvgShape.path('M120 10V64', stroke: c.ink.withValues(alpha: .45), width: 4)),
          drawn('fp-arc', SvgShape.path('M84 140A40 40 0 0 0 44 100', stroke: c.accent, width: 2.5)),
          // transform-origin 4px 4px of the 48 × 8 box.
          Positioned(
            left: 40,
            top: 136,
            width: 48,
            height: 8,
            child: Part('fp-door',
                origin: const Alignment(4 / 48 * 2 - 1, 0),
                child: SvgPaint(viewBox: const Rect.fromLTWH(40, 136, 48, 8), shapes: [SvgShape.path('M44 140H84', stroke: c.accent, width: 5)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'fp', size: 46, gap: 28);
    },
    intro: (c) => [
      _draw('fp-walls', 0, 560, Ease.inOut),
      _draw('fp-wall2', 260, 260, Ease.out),
      _fadeIn('fp-door', 300, 160),
      Tk('fp-door', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -90))], dur: 420, ease: Ease.out, delay: 380),
      _draw('fp-arc', 380, 420, Ease.out),
      ..._nameIn('fp', 560),
    ],
  ),
];
