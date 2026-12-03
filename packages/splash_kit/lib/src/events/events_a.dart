// Events & tickets splashes A (variants/evt-a.js) — event tickets (8), festivals (2).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Welcoming, reliable, a little festive: tickets are drawn as simple flat
// stubs, nothing flickers (the one foil highlight crosses once, slowly), no
// pressure, no dates or counts but the app's own `sale`. Overshoot ≤ 1.08.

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

// ---- Local helpers (the evt-a.js helpers) -------------------------------------

/// evt-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// evt-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// evt-a.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// evt-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for slow light (the foil, the sun).
final Curve _calm = Ease.cb(.45, 0, .25, 1);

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

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 6 px
/// 80 ms later (280 ms).
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// `ticketPaths(w, h, cut, r, rad)`: a horizontal ticket cut in two at x =
/// [cut] — the main part and the stub, with round notches at the cut.
({String main, String stub}) _ticketPaths(int w, int h, int cut, [int r = 9, int rad = 12]) => (
      main: 'M$rad 0H${cut - r}A$r $r 0 0 0 $cut ${r}V${h - r}A$r $r 0 0 0 ${cut - r} ${h}H${rad}A$rad $rad 0 0 1 0 ${h - rad}V${rad}A$rad $rad 0 0 1 $rad 0Z',
      stub: 'M${cut + r} 0H${w - rad}A$rad $rad 0 0 1 $w ${rad}V${h - rad}A$rad $rad 0 0 1 ${w - rad} ${h}H${cut + r}A$r $r 0 0 0 $cut ${h - r}V${r}A$r $r 0 0 0 ${cut + r} 0Z',
    );

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// A round dot (`border-radius: 50%`) of [d] px.
Widget _disc(double d, Color color) => SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// `border-top: 2px dashed c` on a box: one dashed line 2 px tall.
Widget _dashTop(Color color) => SizedBox(height: 2, child: DashedBorder(color: color, width: 2, right: false, bottom: false, left: false));


final List<SplashDef> eventsA = [
  // ===================== EVENT TICKETS =========================================

  // 1 — Perforation ------------------------------------------------------------
  SplashDef(
    id: 'evt-perforation',
    cat: 'events',
    sub: 'tickets',
    name: 'Perforation',
    line: 'A ticket appears and a dotted perforation runs down it, top to bottom; the stub then slides 12 px away.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ticketmoor', 'tagline': 'Tickets for the nights ahead', 'mark': 'star', 'bg': '#151432', 'ink': '#f6f4ff', 'accent': '#ff8a65', 'homeBg': '#f7f6fc', 'homeInk': '#151432'},
    build: (c) {
      const w = 260, h = 120, cut = 186;
      final p = _ticketPaths(w, h, cut);
      const vb = Rect.fromLTWH(0, 0, 260, 120);
      final art = SizedBox(
        width: 272,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 0, child: SvgPaint(viewBox: vb, width: 260, height: 120, shapes: [SvgShape.path(p.main, fill: c.accent)])),
          Positioned(
            left: 0,
            top: 0,
            width: 260,
            height: 120,
            child: Part(
              'pf-stub',
              child: SvgPaint(viewBox: vb, width: 260, height: 120, shapes: [
                SvgShape.path(p.stub, fill: cmix(c.accent, .78, c.ink)),
                SvgShape.circle((cut + w) / 2 + 4, h / 2, 9, stroke: c.bg, width: 3, opacity: .7),
              ]),
            ),
          ),
          // The perforation: 8 dots down the cut, r 2.6.
          for (var i = 0; i < 8; i++) Positioned(left: cut - 2.6, top: 18 + i * 12 - 2.6, child: Part('pf-dot$i', child: _disc(5.2, c.bg))),
          Positioned(left: cut / 2 - 31, top: h / 2 - 31, child: Part('pf-mark', child: c.mark(size: 62, color: c.bg))),
        ]),
      );
      return _col(c, Part('pf-art', child: art), pre: 'pf', size: 46, gap: 34);
    },
    intro: (c) => [
      _fadeUp('pf-art', 0, 380, 14),
      // The perforation punches through, top to bottom.
      for (var i = 0; i < 8; i++) _fadeIn('pf-dot$i', 180 + i * 34, 140),
      Moves.scaleIn('pf-mark', 140, from: .9, dur: 340),
      // The stub comes away along it.
      Tk('pf-stub', const [Kf(t: Tf()), Kf(t: Tf(x: 12))], dur: 420, ease: Ease.out, delay: 470),
      ..._nameIn('pf', 500),
    ],
  ),

  // 2 — Stub Notch -------------------------------------------------------------
  SplashDef(
    id: 'evt-stub-notch',
    cat: 'events',
    sub: 'tickets',
    name: 'Stub Notch',
    line: 'A plain ticket card appears, round notches open at its two edges, and the logo fades up between them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Notchpass', 'tagline': 'Your seats, ready at the door', 'mark': 'ticket', 'bg': '#f6f1e9', 'ink': '#1d1b18', 'accent': '#1f6b66', 'homeBg': '#fbf8f3', 'homeInk': '#1d1b18'},
    build: (c) {
      const w = 232.0, h = 136.0;
      Widget notch(int i, {double? left, double? right}) =>
          Positioned(left: left, right: right, top: h / 2 - 15, child: Part('sn-notch$i', child: _disc(30, c.bg)));
      final card = SizedBox(
        width: w,
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(16)))),
          notch(0, left: -15),
          notch(1, right: -15),
          // The dashed line: its clip-path is taken on the path's own box
          // (x 22…210, measured in Chrome: it opens from x 116 and no stroke
          // is cut vertically), so the part is that box, the SVG shifted in it.
          Positioned(
            left: 20.75,
            top: 0,
            width: 190.5,
            height: h,
            child: Part(
              'sn-line',
              child: SvgPaint(viewBox: const Rect.fromLTWH(20.75, 0, 190.5, h), width: 190.5, height: h, shapes: [
                SvgShape.path('M22 ${h / 2}H${w / 2 - 46}M${w / 2 + 46} ${h / 2}H${w - 22}', stroke: c.bg.withValues(alpha: .55), width: 2.5, dash: const [5, 6]),
              ]),
            ),
          ),
          Positioned(left: w / 2 - 34, top: h / 2 - 34, child: Part('sn-mark', child: c.mark(size: 68, color: c.bg))),
        ]),
      );
      return _col(c, Part('sn-card', child: card), pre: 'sn', font: 'sans', size: 44, gap: 32);
    },
    intro: (c) => [
      Moves.scaleIn('sn-card', 0, from: .94, dur: 360),
      // The notches open from nothing at each edge (a growing round clip).
      for (var i = 0; i < 2; i++)
        Tk('sn-notch$i', const [Kf(clip: ClipCircle(Len(0))), Kf(clip: ClipCircle(Len(15)))], dur: 380, ease: Ease.out, delay: 200 + i * 60),
      Tk('sn-line', [Kf(o: 0, clip: ClipInset.pct(0, .5, 0, .5)), Kf(o: 1, clip: ClipInset.full)], dur: 420, ease: Ease.inOut, delay: 300),
      _fadeUp('sn-mark', 360, 380, 8),
      ..._nameIn('sn', 500),
    ],
  ),

  // 3 — Barcode Bars -----------------------------------------------------------
  SplashDef(
    id: 'evt-barcode-bars',
    cat: 'events',
    sub: 'tickets',
    name: 'Barcode Bars',
    line: 'Barcode bars draw in from left to right, then gather to the centre and become the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Barlume', 'tagline': 'Scan in, step inside', 'mark': 'ticket', 'bg': '#0f1a22', 'ink': '#eef3f6', 'accent': '#7fdcc4', 'homeBg': '#f3f7f8', 'homeInk': '#0f1a22'},
    build: (c) {
      final xs = _barX();
      final art = SizedBox(
        width: _barW,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _bars.length; i++)
            Positioned(left: xs[i], top: 0, child: Part('bc-bar$i', child: _box(_bars[i], 96, c.ink, BorderRadius.circular(1.5)))),
          Positioned(left: _barW / 2 - 46, top: 2, child: Part('bc-mark', child: c.mark(size: 92, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'bc', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) {
      final xs = _barX();
      return [
        for (var i = 0; i < _bars.length; i++) ...[
          Tk('bc-bar$i', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.full)], dur: 260, ease: Ease.out, delay: i * 18),
          // Gather: each bar slides to the centre and thins as it fades.
          Tk('bc-bar$i', [const Kf(t: Tf(), off: 0, ease: Ease.inOut), Kf(t: Tf(x: toFixed(_barW / 2 - (xs[i] + _bars[i] / 2), 1), sx: .25), off: 1)],
              dur: 300, ease: Ease.linear, delay: 420),
          // One opacity track: in with its draw, out as it reaches the centre
          // (every bar is gone by 700 ms, whatever its start).
          Tk(
              'bc-bar$i',
              [
                const Kf(o: 0, off: 0, ease: Ease.out),
                Kf(o: 1, off: 90 / (700 - i * 18)),
                Kf(o: 1, off: (470 - i * 18) / (700 - i * 18), ease: Ease.exit),
                const Kf(o: 0, off: 1),
              ],
              dur: 700 - i * 18,
              ease: Ease.linear,
              delay: i * 18),
        ],
        Moves.scaleIn('bc-mark', 540, from: .82, dur: 360),
        ..._nameIn('bc', 560),
      ];
    },
  ),

  // 4 — Admit Stamp ------------------------------------------------------------
  SplashDef(
    id: 'evt-admit-stamp',
    cat: 'events',
    sub: 'tickets',
    name: 'Admit Stamp',
    line: 'A round entry stamp carrying the logo comes down a little large and tilted, and settles flat on the page.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Admitto', 'tagline': 'Every show, one pass', 'mark': 'ticket', 'bg': '#fbf3e8', 'ink': '#2a1f38', 'accent': '#6b42a8', 'homeBg': '#fdf9f3', 'homeInk': '#2a1f38'},
    build: (c) {
      final art = SizedBox(
        width: 152,
        height: 152,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('as-press', child: _disc(152, cmix(c.accent, .18, transparent)))),
          Positioned.fill(
            child: Part(
              'as-stamp',
              child: Stack(clipBehavior: Clip.none, children: [
                SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 152, 152), width: 152, height: 152, shapes: [
                  SvgShape.circle(76, 76, 72, stroke: c.accent, width: 5),
                  SvgShape.circle(76, 76, 61, stroke: c.accent, width: 2, dash: const [3, 5]),
                ]),
                Positioned(left: 40, top: 40, child: c.mark(size: 72, color: c.accent)),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'as', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('as-stamp', const [Kf(o: 0, off: 0), Kf(o: 1, off: .35), Kf(o: 1, off: 1)], dur: 460, ease: Ease.out),
      Tk('as-stamp', const [Kf(t: Tf(s: 1.15, rot: -3)), Kf(t: Tf())], dur: 520, ease: Ease.out),
      // The press leaves one faint ring that spreads and fades once.
      Tk(
          'as-press',
          const [
            Kf(o: 0, t: Tf(s: .96), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1.04), off: .3, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.2), off: 1),
          ],
          dur: 560,
          ease: Ease.linear,
          delay: 260),
      ..._nameIn('as', 420),
    ],
  ),

  // 5 — Pass Rise --------------------------------------------------------------
  SplashDef(
    id: 'evt-pass-rise',
    cat: 'events',
    sub: 'tickets',
    name: 'Pass Rise',
    line: 'A ticket card rises out of a slot like a pass from a reader, and the name wipes in beneath it, left to right.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Passwick', 'tagline': 'Your pass, always on hand', 'mark': 'star', 'bg': '#0e2433', 'ink': '#f2f7fa', 'accent': '#ffc65c', 'homeBg': '#f4f8fa', 'homeInk': '#0e2433'},
    build: (c) {
      final card = SizedBox(
        width: 76,
        height: 108,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(14)))),
          Positioned(left: -8, top: 68, child: _disc(16, c.bg)),
          Positioned(right: -8, top: 68, child: _disc(16, c.bg)),
          Positioned(left: 13, right: 13, top: 75, child: _dashTop(cmix(c.bg, .55, transparent))),
          Positioned(left: 24, top: 88, child: _box(28, 6, cmix(c.bg, .40, transparent), BorderRadius.circular(3))),
          Positioned(left: 14, top: 12, child: c.mark(size: 48, color: c.bg)),
        ]),
      );
      // `.pr-clip`: clip-path inset(-20px -20px 0 -20px) — the card rises out
      // of its bottom edge, the slot's top.
      final clip = ShapeClip(const ClipInset(Len(-20), Len(-20), Len(0), Len(-20)), child: Part('pr-card', child: card));
      // `.pr-wipe` (`data-name-outer`): padding 6 0 10, margin 22 0 −10 — the
      // name sits 28 px under the slot and the tagline 12 px under the name.
      final wipe = CssMargin(
        margin: const EdgeInsets.fromLTRB(0, 22, 0, -10),
        child: Part(
          'pr-wipe',
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 6, 0, 10),
            child: Part('pr-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          ),
        ),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          clip,
          Part('pr-slot', child: _box(116, 4, cmix(c.ink, .28, c.bg), BorderRadius.circular(2))),
          wipe,
          const SizedBox(height: 12),
          Part('pr-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('pr-slot', const [Kf(o: 0, t: Tf(sx: .6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      _fadeUp('pr-card', 80, 600, 112),
      Tk('pr-wipe', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.full)], dur: 440, ease: Ease.inOut, delay: 400),
      Tk('pr-word', const [Kf(o: 0, t: Tf(x: -10)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 400),
      _fadeUp('pr-tag', 660, 300, 6),
    ],
  ),

  // 6 — Wallet Fan -------------------------------------------------------------
  SplashDef(
    id: 'evt-wallet-fan',
    cat: 'events',
    sub: 'tickets',
    name: 'Wallet Fan',
    line: 'Three ticket outlines fan out from one stack like cards in a hand; the logo fades up on the front one.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pocketfan', 'tagline': 'All your tickets together', 'mark': 'ticket', 'bg': '#1b1230', 'ink': '#fbf6ff', 'accent': '#ff7eb6', 'homeBg': '#faf7fd', 'homeInk': '#1b1230'},
    build: (c) {
      const w = 92.0, h = 132.0;
      // The SVG path's own joins (no linejoin set): miter at the notch corners.
      Widget shape(Color fill, Color stroke) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, w, h), width: w, height: h, shapes: [
            SvgShape.path('M12 0H80A12 12 0 0 1 92 12V58A8 8 0 0 0 92 74V120A12 12 0 0 1 80 132H12A12 12 0 0 1 0 120V74A8 8 0 0 0 0 58V12A12 12 0 0 1 12 0Z',
                fill: fill, stroke: stroke, width: 3, join: StrokeJoin.miter, cap: StrokeCap.butt),
          ]);
      // transform-origin: 50% 150%.
      const origin = Alignment(0, 2);
      Widget back(String name) => Positioned(left: (170 - w) / 2, top: 12, child: Part(name, origin: origin, child: shape(c.bg, cmix(c.ink, .55, c.bg))));
      final art = SizedBox(
        width: 170,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          back('wf-l'),
          back('wf-r'),
          Positioned(
            left: (170 - w) / 2,
            top: 12,
            child: Part(
              'wf-front',
              origin: origin,
              child: SizedBox(
                width: w,
                height: h,
                child: Stack(clipBehavior: Clip.none, children: [
                  shape(c.accent, c.accent),
                  Positioned(left: 12, right: 12, top: h / 2 - 1, child: _dashTop(cmix(c.bg, .5, transparent))),
                  Positioned(left: w / 2 - 24, top: 12, child: Part('wf-mark', child: c.mark(size: 48, color: c.bg))),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'wf', size: 48, gap: 30);
    },
    intro: (c) {
      Tk fan(String part, double deg, num delay) => Tk(part, [const Kf(o: 0, t: Tf()), Kf(o: 1, t: Tf(rot: deg))], dur: 520, ease: Ease.out, delay: delay);
      return [
        _fadeUp('wf-front', 0, 340, 12),
        fan('wf-l', -14, 120),
        fan('wf-r', 14, 170),
        Moves.scaleIn('wf-mark', 360, from: .9, dur: 340),
        ..._nameIn('wf', 480),
      ];
    },
  ),

  // 7 — Foil Sweep -------------------------------------------------------------
  SplashDef(
    id: 'evt-foil-sweep',
    cat: 'events',
    sub: 'tickets',
    name: 'Foil Sweep',
    line: 'A foil ticket appears and one slow, soft highlight crosses it once, left to right.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Foilgate', 'tagline': 'Tickets worth keeping', 'mark': 'star', 'bg': '#101820', 'ink': '#f5f1e8', 'accent': '#d9b66a', 'homeBg': '#f7f5ef', 'homeInk': '#101820'},
    build: (c) {
      const w = 248.0, h = 124.0;
      const white = Color(0xFFFFFFFF);
      final foil = cssLinear(135, const Size(w, h), [cmix(c.accent, .82, white), c.accent, cmix(c.accent, .72, c.bg)], const [0, .45, 1]);
      // linear-gradient(90deg, transparent, rgba(255,255,255,.42), transparent):
      // CSS mixes premultiplied, so the ends are white at alpha 0.
      const shine = LinearGradient(colors: [Color(0x00FFFFFF), Color.fromRGBO(255, 255, 255, .42), Color(0x00FFFFFF)]);
      Widget notch({double? left, double? right}) => Positioned(left: left, right: right, top: h / 2 - 13, child: _disc(26, c.bg));
      final ticket = ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: w,
          height: h,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: foil))),
            const Positioned(
              top: -30,
              bottom: -30,
              left: 0,
              width: 90,
              child: Part('fs-shine', child: DecoratedBox(decoration: BoxDecoration(gradient: shine))),
            ),
            Positioned.fill(
              left: 9,
              top: 9,
              right: 9,
              bottom: 9,
              child: Builder(
                builder: (context) => DecoratedBox(
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(9), border: Border.all(color: cmix(c.bg, .35, transparent), width: cssBorderWidth(context, 1.5))),
                ),
              ),
            ),
            notch(left: -13),
            notch(right: -13),
            Positioned(left: w / 2 - 32, top: h / 2 - 32, child: c.mark(size: 64, color: c.bg)),
          ]),
        ),
      );
      return _col(c, Part('fs-ticket', child: ticket), pre: 'fs', size: 48, gap: 32);
    },
    intro: (c) => [
      Tk('fs-ticket', const [Kf(o: 0, t: Tf(y: 12, s: .97)), Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out),
      // One pass, slow and even, then gone (it ends off the ticket); at rest
      // it waits at translateX(-120px) skewX(-18deg), off the ticket's left.
      Tk('fs-shine', const [Kf(t: Tf(x: -120, skewX: -18)), Kf(t: Tf(x: 290, skewX: -18))], dur: 760, ease: _calm, delay: 200),
      ..._nameIn('fs', 460),
    ],
  ),

  // 8 — Stub Tear --------------------------------------------------------------
  SplashDef(
    id: 'evt-stub-tear',
    cat: 'events',
    sub: 'tickets',
    name: 'Stub Tear',
    line: 'A ticket appears with a dashed edge; its stub peels away along it and falls out of sight, the logo stays.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tearline', 'tagline': 'Keep the stub, enjoy the show', 'mark': 'ticket', 'bg': '#fff5ea', 'ink': '#26170f', 'accent': '#e0663a', 'homeBg': '#fffaf4', 'homeInk': '#26170f'},
    build: (c) {
      // The main part is centred; the stub hangs off its right edge.
      const w = 232, h = 124, cut = 164;
      final p = _ticketPaths(w, h, cut);
      final art = SizedBox(
        width: cut.toDouble(),
        height: h.toDouble(),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            child: Part(
              'st-stub',
              // transform-origin: 164px 0.
              origin: const Alignment(cut / w * 2 - 1, -1),
              child: SvgPaint(
                  viewBox: Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
                  width: w.toDouble(),
                  height: h.toDouble(),
                  shapes: [SvgShape.path(p.stub, fill: cmix(c.accent, .72, c.bg))]),
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: Part(
              'st-main',
              child: SizedBox(
                width: cut.toDouble(),
                height: h.toDouble(),
                child: Stack(clipBehavior: Clip.none, children: [
                  SvgPaint(viewBox: Rect.fromLTWH(0, 0, cut.toDouble(), h.toDouble()), width: cut.toDouble(), height: h.toDouble(), shapes: [
                    SvgShape.path(p.main, fill: c.accent),
                    SvgShape.path('M${cut - 1} 14V${h - 14}', stroke: c.bg, width: 2.5, dash: const [5, 5], opacity: .8),
                  ]),
                  Positioned(left: cut / 2 - 32, top: h / 2 - 32, child: c.mark(size: 64, color: c.bg)),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'st', font: 'sans', size: 44, gap: 32);
    },
    intro: (c) => [
      _fadeUp('st-main', 0, 360, 12),
      // The stub: in with the ticket, a beat, then peels down and away.
      Tk(
          'st-stub',
          const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: 1, off: .38),
            Kf(o: 1, off: .62, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ],
          dur: 940,
          ease: Ease.linear),
      Tk(
          'st-stub',
          [
            const Kf(t: Tf(y: 12), off: 0, ease: Ease.out),
            const Kf(t: Tf(), off: .38),
            Kf(t: const Tf(), off: .44, ease: Ease.cb(.4, 0, .6, 1)),
            const Kf(t: Tf(x: 14, y: 26, rot: 12), off: 1),
          ],
          dur: 940,
          ease: Ease.linear),
      ..._nameIn('st', 520),
    ],
  ),

  // ===================== FESTIVALS =============================================

  // 9 — Wristband --------------------------------------------------------------
  SplashDef(
    id: 'evt-wristband',
    cat: 'events',
    sub: 'festivals',
    name: 'Wristband',
    line: 'A festival wristband draws itself round the logo, and its clasp closes with a small spring.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bandfield', 'tagline': 'Your weekend in the fields', 'mark': 'sun', 'bg': '#fff0dc', 'ink': '#2b1608', 'accent': '#e8613c', 'homeBg': '#fff8ef', 'homeInk': '#2b1608'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 168, 168);
      final band = SizedBox(
        width: 168,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder(
              'wb-ring',
              builder: (_, v) => SvgPaint(viewBox: vb, width: 168, height: 168, draw: v.draw, shapes: [SvgShape.circle(84, 84, 74, stroke: c.accent, width: 16, start: -90)]),
            ),
          ),
          Positioned.fill(
            child: Part(
              'wb-stitch',
              child: SvgPaint(viewBox: vb, width: 168, height: 168, shapes: [SvgShape.circle(84, 84, 74, stroke: c.bg.withValues(alpha: .7), width: 2, dash: const [2, 7])]),
            ),
          ),
          Positioned(left: 70, top: -2, child: Part('wb-clasp', child: _box(28, 24, c.ink, BorderRadius.circular(7)))),
          Positioned(left: 44, top: 44, child: Part('wb-mark', child: c.mark(size: 80, color: c.ink))),
        ]),
      );
      return _col(c, Part('wb-band', child: band), pre: 'wb', size: 48, gap: 30);
    },
    intro: (c) => [
      Moves.scaleIn('wb-mark', 0, from: .9, dur: 340),
      _draw('wb-ring', 40, 460, Ease.inOut),
      _fadeIn('wb-stitch', 460, 260),
      // The clasp snaps shut and the band answers with a small spring.
      Moves.scaleIn('wb-clasp', 480, from: .9, dur: 200),
      Tk('wb-band', const [Kf(t: Tf(s: 1.04)), Kf(t: Tf())], spring: Spring.soft, delay: 500),
      ..._nameIn('wb', 480),
    ],
  ),

  // 10 — Sun Rise --------------------------------------------------------------
  SplashDef(
    id: 'evt-sun-rise',
    cat: 'events',
    sub: 'festivals',
    name: 'Sun Rise',
    line: 'A horizon line draws, a half sun rises slowly behind the logo above it, and the name fades up.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Solmeadow', 'tagline': 'Long days, open skies', 'mark': 'star', 'bg': '#ffe9d2', 'ink': '#2d1405', 'accent': '#ff8f3f', 'homeBg': '#fff7ee', 'homeInk': '#2d1405'},
    build: (c) {
      final glow = cmix(c.accent, .34, transparent);
      final art = SizedBox(
        width: 240,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            width: 240,
            height: 120,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                // radial-gradient(closest-side, glow 70%, transparent).
                Positioned(
                    left: 10,
                    top: 10,
                    width: 220,
                    height: 220,
                    child: Part('sr-glow', child: RadialGlow(colors: [glow, glow, c.accent.withValues(alpha: 0)], stops: const [0, .7, 1]))),
                Positioned(left: 40, top: 40, child: Part('sr-sun', child: _disc(160, c.accent))),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part.builder(
              'sr-line',
              builder: (_, v) =>
                  SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 240, 124), width: 240, height: 124, draw: v.draw, shapes: [SvgShape.path('M0 120H240', stroke: c.ink, width: 4)]),
            ),
          ),
          Positioned(left: 90, top: 56, child: Part('sr-mark', child: c.mark(size: 60, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sr', size: 50, gap: 30);
    },
    intro: (c) => [
      _draw('sr-line', 0, 420, Ease.out),
      Tk('sr-sun', const [Kf(t: Tf(y: 84)), Kf(t: Tf())], dur: 760, ease: Ease.out, delay: 80),
      Tk('sr-glow', const [Kf(o: 0, t: Tf(y: 84)), Kf(o: 1, t: Tf())], dur: 820, ease: _calm, delay: 120),
      _fadeUp('sr-mark', 360, 380, 10),
      ..._nameIn('sr', 500),
    ],
  ),
];

// ---- Barcode Bars layout -------------------------------------------------------

/// `BARS`: the bar widths, 4 px apart.
const List<double> _bars = [3, 6, 2, 4, 8, 3, 2, 6, 3, 5, 2, 7, 3, 4, 2, 6, 3];

/// Each bar's left edge.
List<double> _barX() {
  var x = 0.0;
  return [
    for (final w in _bars) (() {
      final l = x;
      x += w + 4;
      return l;
    })(),
  ];
}

/// The art's width: the last bar's right edge (133).
final double _barW = _bars.fold<double>(0, (s, w) => s + w + 4) - 4;
