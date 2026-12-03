// Events & tickets splashes E (variants/evt-e.js) — nightlife (3) and event
// hosting (7).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Nightlife is moody but never edgy: glows change slowly, nothing flickers,
// no glasses or bottles. Hosting is quiet and reliable: the door, the list,
// the count. Overshoot stays ≤ 1.08 (soft springs only).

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

// ---- Local helpers (the evt-e.js helpers) -------------------------------------

/// evt-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// evt-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// evt-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// evt-e.js `blurIn` (default 360 ms, dy 8, blur 6).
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

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later (300 ms).
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius, {List<BoxShadow>? shadow}) => SizedBox(
    width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius, boxShadow: shadow)));

/// evt-count-roll's split of the sale: `^(\D*?)(\d[\d,.]*)(.*)$` — the text
/// before the figure, the figure, the text after it; null when no digit.
(String, String, String)? _saleParts(String sale) {
  final m = RegExp(r'^(\D*?)(\d[\d,.]*)(.*)$', dotAll: false).firstMatch(sale);
  if (m == null) return null;
  return (m.group(1)!, m.group(2)!, m.group(3)!);
}

final List<SplashDef> eventsE = [
  // ===================== NIGHTLIFE ============================================

  // 1 — Bend Line --------------------------------------------------------------
  SplashDef(
    id: 'evt-bend-line',
    cat: 'events',
    sub: 'nightlife',
    name: 'Bend Line',
    line: 'One glowing flat line bends once in the middle, folds away into the centre, and the logo takes its place.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Duskbend', 'tagline': 'Find where the night leads', 'mark': 'spark', 'bg': '#0b0a14', 'ink': '#f4f1ff', 'accent': '#ff6fae', 'homeBg': '#121020', 'homeInk': '#f4f1ff'},
    build: (c) {
      Widget bar(String cls, double x, Alignment origin) => Positioned(
            left: x,
            top: 69,
            child: Part(cls,
                origin: origin,
                child: _box(110, 3, c.accent, BorderRadius.circular(2), shadow: [cssShadow(0, 0, 10, c.accent)])),
          );
      final art = SizedBox(
        width: 240,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          bar('bl-l', 10, Alignment.centerRight),
          bar('bl-r', 120, Alignment.centerLeft),
          Positioned(
            left: 76,
            top: 26,
            child: Part('bl-mark', child: DropShadow(blur: 10, color: c.accent, child: c.mark(size: 88, color: c.ink))),
          ),
        ]),
      );
      return _col(c, art, pre: 'bl', font: 'grotesk', size: 48, gap: 20);
    },
    intro: (c) {
      // One track per bar: grow out, bend (both ends lift), fold into the centre.
      List<Kf> bend(double deg) => [
            const Kf(o: 0, t: Tf(rot: 0, sx: 0), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(rot: 0, sx: 1), off: .34, ease: Ease.inOut),
            Kf(o: 1, t: Tf(rot: deg, sx: 1), off: .62, ease: Ease.inOut),
            Kf(o: 0, t: Tf(rot: deg, sx: 0), off: 1),
          ];
      return [
        Tk('bl-l', bend(14), dur: 760, ease: Ease.linear),
        Tk('bl-r', bend(-14), dur: 760, ease: Ease.linear),
        Tk('bl-mark', const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 440),
        ..._nameIn('bl', 540),
      ];
    },
  ),

  // 2 — Hand Stamp -------------------------------------------------------------
  SplashDef(
    id: 'evt-hand-stamp',
    cat: 'events',
    sub: 'nightlife',
    name: 'Hand Stamp',
    line: 'A square stamp presses down with a small bounce and lifts away, leaving the logo printed in a rounded frame.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inkhour', 'tagline': 'Your way in, every night', 'mark': 'heart', 'bg': '#120d1c', 'ink': '#fbf7ff', 'accent': '#6fe8c8', 'homeBg': '#181226', 'homeInk': '#fbf7ff'},
    build: (c) {
      final art = SizedBox(
        width: 180,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset 20, rotate(-4deg): the print, tilted a touch.
          Positioned(
            left: 20,
            top: 20,
            width: 140,
            height: 140,
            child: Transform.rotate(
              angle: -4 * 3.141592653589793 / 180,
              child: Part('hs-print',
                  child: DecoratedBox(
                    decoration: BoxDecoration(border: Border.all(color: c.accent, width: 4), borderRadius: BorderRadius.circular(24)),
                    child: Center(child: c.mark(size: 78, color: c.accent)),
                  )),
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            width: 156,
            height: 156,
            child: Part('hs-head',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 56,
                    top: -46,
                    child: _box(44, 52, cmix(c.ink, .26, c.bg),
                        const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14), bottomLeft: Radius.circular(6), bottomRight: Radius.circular(6))),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                      color: cmix(c.ink, .16, c.bg),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [cssShadow(0, 18, 40, const Color.fromRGBO(0, 0, 0, .45))],
                    )),
                  ),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'hs', font: 'grotesk', size: 46, gap: 10);
    },
    intro: (c) => [
      // The head comes down, squashes a touch on contact, then lifts away.
      Tk('hs-head', const [
        Kf(o: 0, t: Tf(y: -54, s: 1.08), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -30, s: 1.05), off: .16, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0, s: .97), off: .42, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0, s: 1), off: .56, ease: Ease.out),
        Kf(o: 0, t: Tf(y: -64, s: 1.04), off: 1),
      ], dur: 780, ease: Ease.linear),
      // The print shows from the moment of contact.
      Tk('hs-print', const [Kf(o: 0, t: Tf(s: 1.03)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 330),
      ..._nameIn('hs', 560),
    ],
  ),

  // 3 — Neon Trace -------------------------------------------------------------
  SplashDef(
    id: 'evt-neon-trace',
    cat: 'events',
    sub: 'nightlife',
    name: 'Neon Trace',
    line: 'The logo\'s outline draws once like a neon tube and its soft glow warms up slowly; nothing flickers.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glowmoth', 'tagline': 'Late plans, lit softly', 'mark': 'star', 'bg': '#07080f', 'ink': '#ffffff', 'accent': '#b48cff', 'homeBg': '#0e1020', 'homeInk': '#ffffff'},
    build: (c) {
      final art = SizedBox(
        width: 140,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          // filter: blur(9px) — σ 9.
          Positioned.fill(
            child: Part('nt-glow',
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9, tileMode: TileMode.decal),
                  child: c.mark(size: 140, color: c.accent),
                )),
          ),
          Positioned.fill(child: c.markPieces('nt-tube', size: 140, color: c.accent)),
        ]),
      );
      return _col(c, art, pre: 'nt', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      ...c.drawMarkPieces('nt-tube', 0, 560, step: 70),
      Tk('nt-glow', const [Kf(o: 0), Kf(o: .75)], dur: 620, ease: Ease.out, delay: 300),
      ..._nameIn('nt', 540),
    ],
  ),

  // ===================== EVENT HOSTING ========================================

  // 4 — Scan Brackets ----------------------------------------------------------
  SplashDef(
    id: 'evt-scan-brackets',
    cat: 'events',
    sub: 'eventhost',
    name: 'Scan Brackets',
    line: 'Four corner brackets close in on the logo like a scanner finding a ticket; one soft line passes over it once.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gatewell', 'tagline': 'Every guest, scanned in calmly', 'mark': 'ticket', 'bg': '#eef2f6', 'ink': '#131b26', 'accent': '#1f6feb', 'homeBg': '#f8fafc', 'homeInk': '#131b26'},
    build: (c) {
      const ds = ['M4 32V12a8 8 0 0 1 8-8h20', 'M8 4h20a8 8 0 0 1 8 8v20', 'M4 8v20a8 8 0 0 0 8 8h20', 'M8 36h20a8 8 0 0 0 8-8V8'];
      Widget corner(int i) => Positioned(
            left: i % 2 == 1 ? 130 : 0,
            top: i > 1 ? 130 : 0,
            child: Part('sb-c$i',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 40, 40), width: 40, height: 40, shapes: [
                  SvgShape.path(ds[i], stroke: c.accent, width: 5, join: StrokeJoin.miter),
                ])),
          );
      final art = SizedBox(
        width: 170,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 4; i++) corner(i),
          Positioned(left: 41, top: 41, child: Part('sb-mark', child: c.mark(size: 88, color: c.ink))),
          Positioned(
            left: 20,
            top: 22,
            width: 130,
            height: 126,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 0, top: 0, child: Part('sb-line', child: _box(130, 3, c.accent, BorderRadius.circular(2)))),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'sb', font: 'sans', size: 44, gap: 28);
    },
    intro: (c) {
      const out = [(-30.0, -30.0), (30.0, -30.0), (-30.0, 30.0), (30.0, 30.0)];
      return [
        for (var i = 0; i < 4; i++)
          Tk('sb-c$i', [Kf(o: 0, t: Tf(x: out[i].$1, y: out[i].$2)), const Kf(o: 1, t: Tf(x: 0, y: 0))], dur: 520, ease: Ease.out, delay: i * 40),
        Tk('sb-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 260),
        // One pass, top to bottom, in and out on a single track.
        Tk('sb-line', const [
          Kf(o: 0, t: Tf(y: 0), off: 0, ease: Ease.out),
          Kf(o: .55, t: Tf(y: 30), off: .25, ease: Ease.linear),
          Kf(o: .55, t: Tf(y: 96), off: .75, ease: Ease.out),
          Kf(o: 0, t: Tf(y: 123), off: 1),
        ], dur: 520, ease: Ease.linear, delay: 320),
        ..._nameIn('sb', 540),
      ];
    },
  ),

  // 5 — Check-in Tick ----------------------------------------------------------
  SplashDef(
    id: 'evt-checkin-tick',
    cat: 'events',
    sub: 'eventhost',
    name: 'Check-in Tick',
    line: 'A small ring draws round, fills with the accent and a tick draws inside it: a guest checked in.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Arrivo', 'tagline': 'Guests in, list up to date', 'mark': 'check', 'bg': '#f1f6f3', 'ink': '#14231b', 'accent': '#1d8f5a', 'homeBg': '#fafcfb', 'homeInk': '#14231b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 132, 132);
      final art = SizedBox(
        width: 132,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            left: 3,
            top: 3,
            right: 3,
            bottom: 3,
            child: Part('ct-fill', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
          ),
          // The ring has no linecap (butt); rotate(-90 66 66): it starts at 12 o'clock.
          Positioned.fill(
            child: Part.builder('ct-ring',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      SvgShape.circle(66, 66, 62, stroke: c.accent, width: 6, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter),
                    ])),
          ),
          Positioned.fill(
            child: Part.builder('ct-tick',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      const SvgShape.path('M40 68 58 86 94 48', stroke: Color(0xFFFFFFFF), width: 10),
                    ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'ct', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) => [
      _draw('ct-ring', 0, 400),
      Tk('ct-fill', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 330),
      _draw('ct-tick', 520, 280, Ease.out),
      ..._nameIn('ct', 560),
    ],
  ),

  // 6 — Count Roll -------------------------------------------------------------
  SplashDef(
    id: 'evt-count-roll',
    cat: 'events',
    sub: 'eventhost',
    name: 'Count Roll',
    line: 'The digits of the app\'s count roll like a counter and land on it ("318 checked in"); the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Tallyhost', 'tagline': 'The door, counted for you', 'mark': 'pin', 'bg': '#f4f3fb', 'ink': '#1b1838', 'accent': '#5543d6', 'homeBg': '#fbfbfe', 'homeInk': '#1b1838', 'sale': '318 checked in'},
    build: (c) {
      const lh = 52.0;
      final sale = c.a.sale ?? '';
      final m = _saleParts(sale);
      // `.cr-rest`: font 600 18px/1 Inter, ink.
      final rest = SplashFonts.sans(size: 18, weight: FontWeight.w600, color: c.ink, height: 1);
      Widget row;
      if (m != null) {
        // `.cr-num`: font 700 48px/52px Space Grotesk, tabular figures, accent.
        final st = SplashFonts.grotesk(size: 48, weight: FontWeight.w700, color: c.accent, height: lh / 48).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);
        final cols = <Widget>[];
        var r = 0, s = 0;
        for (final ch in m.$2.split('')) {
          if (!RegExp(r'\d').hasMatch(ch)) {
            cols.add(Part('cr-sep${s++}', child: SizedBox(height: lh, child: Line(ch, st))));
            continue;
          }
          final t = int.parse(ch);
          final seq = [for (var k = 0; k < 10; k++) (t + 1 + k) % 10];
          cols.add(RollWindow(
            height: lh,
            child: Part('cr-roll${r++}',
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  for (final d in seq) SizedBox(height: lh, child: Line('$d', st)),
                ])),
          ));
        }
        var ri = 0;
        final pre = m.$1.trim(), post = m.$3.trim();
        row = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
          if (m.$1.isNotEmpty) ...[Part('cr-rest${ri++}', child: Line(pre, rest)), const SizedBox(width: 8)],
          Part('cr-num', child: Row(mainAxisSize: MainAxisSize.min, children: cols)),
          if (m.$3.isNotEmpty) ...[const SizedBox(width: 10), Flexible(child: Part('cr-rest${ri++}', child: Line(post, rest)))],
        ]);
      } else if (sale.isEmpty) {
        // An empty span in the flex row: no height.
        row = const Part('cr-rest0', child: SizedBox.shrink());
      } else {
        row = Part('cr-rest0', child: Text(sale, textAlign: TextAlign.center, style: rest));
      }
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('cr-mark', child: c.mark(size: 44, color: c.accent)),
        const SizedBox(height: 18),
        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 358), child: row),
      ]);
      return _col(c, art, pre: 'cr', font: 'sans', size: 44, gap: 24);
    },
    intro: (c) {
      const lh = 52.0;
      final sale = c.a.sale ?? '';
      final m = _saleParts(sale);
      final fig = m?.$2 ?? '';
      final rolls = fig.split('').where((ch) => RegExp(r'\d').hasMatch(ch)).length;
      final seps = fig.length - rolls;
      final rests = m == null ? 1 : (m.$1.isNotEmpty ? 1 : 0) + (m.$3.isNotEmpty ? 1 : 0);
      return [
        _fadeUp('cr-mark', 0, 300, 8),
        if (m != null) _fadeIn('cr-num', 40, 200),
        for (var i = 0; i < seps; i++) _fadeIn('cr-sep$i', 300, 240),
        // Each digit rolls through nine numbers and lands; the last lands last.
        for (var i = 0; i < rolls; i++) Tk('cr-roll$i', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: -9 * lh))], dur: 560 + i * 90, ease: Ease.out, delay: 40),
        for (var i = 0; i < rests; i++) _fadeUp('cr-rest$i', 380, 300, 6),
        ..._nameIn('cr', 560),
      ];
    },
  ),

  // 7 — Door Split -------------------------------------------------------------
  SplashDef(
    id: 'evt-door-split',
    cat: 'events',
    sub: 'eventhost',
    name: 'Door Split',
    line: 'A thin upright line of light parts into two door edges that slide aside, opening a warm doorway with the logo inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Openfold', 'tagline': 'Welcome every guest by name', 'mark': 'house', 'bg': '#f6f1ea', 'ink': '#211a13', 'accent': '#c4621c', 'homeBg': '#fcf9f4', 'homeInk': '#211a13'},
    build: (c) {
      // The doorway: 150 × 180, place-items end center, padding-bottom 30 —
      // the 76 px mark at left (150 − 76) / 2 = 37, top 180 − 30 − 76 = 74.
      final light = SizedBox(
        width: 150,
        height: 180,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.accent,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(75), topRight: Radius.circular(75), bottomLeft: Radius.circular(8), bottomRight: Radius.circular(8)),
          ),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: 37, top: 74, child: Part('ds-mark', child: c.mark(size: 76, color: const Color(0xFFFFF8EF)))),
          ]),
        ),
      );
      final art = SizedBox(
        width: 170,
        height: 184,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 10, top: 2, child: Part('ds-light', child: light)),
          Positioned(left: 79, top: 0, child: Part('ds-l', child: _box(6, 184, c.ink, BorderRadius.circular(3)))),
          Positioned(left: 85, top: 0, child: Part('ds-r', child: _box(6, 184, c.ink, BorderRadius.circular(3)))),
        ]),
      );
      return _col(c, art, pre: 'ds', size: 46, gap: 22);
    },
    intro: (c) {
      List<Kf> edge(double dx) => [
            const Kf(t: Tf(x: 0, sy: 0), off: 0, ease: Ease.out),
            const Kf(t: Tf(x: 0, sy: 1), off: .36, ease: Ease.inOut),
            Kf(t: Tf(x: dx, sy: 1), off: 1),
          ];
      return [
        Tk('ds-l', edge(-79), dur: 760, ease: Ease.linear),
        Tk('ds-r', edge(79), dur: 760, ease: Ease.linear),
        Tk('ds-light', [Kf(clip: ClipInset.pct(0, .5, 0, .5)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 486, ease: Ease.inOut, delay: 274),
        Tk('ds-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 460),
        ..._nameIn('ds', 560),
      ];
    },
  ),

  // 8 — Clipboard --------------------------------------------------------------
  SplashDef(
    id: 'evt-clipboard',
    cat: 'events',
    sub: 'eventhost',
    name: 'Clipboard',
    line: 'Three rows on a clipboard tick off in turn, then fade and the logo takes their place on the board.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Listkeep', 'tagline': 'The guest list, always in hand', 'mark': 'book', 'bg': '#edf5f7', 'ink': '#10262d', 'accent': '#0d8193', 'homeBg': '#f8fbfc', 'homeInk': '#10262d'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 154, 192);
      const ys = [66, 108, 150];
      final art = SizedBox(
        width: 154,
        height: 192,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset: 8px 0 0 0 → 154 × 184 at top 8; the clip is placed from
          // the board's padding box (inside its 4 px border): left 4 + 43,
          // top 4 − 14.
          Positioned(
            left: 0,
            top: 8,
            width: 154,
            height: 184,
            child: Part('cb-board',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                      color: cmix(c.ink, .05, c.bg),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: c.ink, width: 4),
                    )),
                  ),
                  Positioned(left: 47, top: -10, child: _box(60, 20, c.ink, BorderRadius.circular(8))),
                ])),
          ),
          Positioned.fill(
            child: Part('cb-rows',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < 3; i++) ...[
                    Positioned.fill(
                      child: Part.builder('cb-tick$i',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M30 ${ys[i]}l7 7 13-14', stroke: c.accent, width: 5)])),
                    ),
                    Positioned.fill(
                      child: Part.builder('cb-line$i',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                                SvgShape.path('M62 ${ys[i]}H124', stroke: c.ink.withValues(alpha: .32), width: 5),
                              ])),
                    ),
                  ],
                ])),
          ),
          Positioned(left: 37, top: 80, child: Part('cb-mark', child: c.mark(size: 80, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'cb', size: 46, gap: 26);
    },
    intro: (c) => [
      _fadeIn('cb-board', 0, 260),
      for (var i = 0; i < 3; i++) ...[_draw('cb-tick$i', 80 + i * 110, 200, Ease.out), _draw('cb-line$i', 130 + i * 110, 240, Ease.out)],
      Tk('cb-rows', const [Kf(o: 1), Kf(o: 0)], dur: 200, ease: Ease.exit, delay: 540),
      Tk('cb-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 590),
      ..._nameIn('cb', 600),
    ],
  ),

  // 9 — Pass Stack -------------------------------------------------------------
  SplashDef(
    id: 'evt-pass-stack',
    cat: 'events',
    sub: 'eventhost',
    name: 'Pass Stack',
    line: 'Three guest passes slide up one after another and settle into a neat stack with a soft spring; the top one carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Passbay', 'tagline': 'Passes ready before the doors', 'mark': 'ticket', 'bg': '#f5f2ec', 'ink': '#1d1a16', 'accent': '#cf4e26', 'homeBg': '#fcfbf8', 'homeInk': '#1d1a16'},
    build: (c) {
      Widget card(String cls, Color tint, [List<Widget> inner = const []]) => Positioned(
            left: 20,
            top: 22,
            child: Part(cls,
                child: SizedBox(
                  width: 190,
                  height: 118,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tint,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [cssShadow(0, 10, 24, const Color.fromRGBO(29, 26, 22, .14))],
                    ),
                    child: Stack(clipBehavior: Clip.none, children: inner),
                  ),
                )),
          );
      final front = [
        Positioned(left: 24, top: 24, child: c.mark(size: 70, color: const Color(0xFFFFFFFF))),
        // left 134, top / bottom 14: a 3 px dashed left border, 90 px tall.
        const Positioned(
          left: 134,
          top: 14,
          bottom: 14,
          width: 3,
          child: DashedBorder(color: Color.fromRGBO(255, 255, 255, .55), width: 3, top: false, right: false, bottom: false),
        ),
      ];
      final art = SizedBox(
        width: 230,
        height: 162,
        child: Stack(clipBehavior: Clip.none, children: [
          card('ps-a', cmix(c.accent, .30, c.bg)),
          card('ps-b', cmix(c.accent, .62, c.bg)),
          card('ps-c', c.accent, front),
        ]),
      );
      return _col(c, art, pre: 'ps', size: 46, gap: 26);
    },
    intro: (c) {
      const rest = [Tf(x: -10, y: -10, rot: -6), Tf(x: 10, y: -5, rot: 3), Tf(x: 0, y: 0, rot: 0)];
      const from = [Tf(x: -10, y: 150, rot: 0), Tf(x: 10, y: 150, rot: 0), Tf(x: 0, y: 150, rot: 0)];
      const parts = ['ps-a', 'ps-b', 'ps-c'];
      return [
        for (var i = 0; i < 3; i++) ...[
          Tk(parts[i], [Kf(t: from[i]), Kf(t: rest[i])], spring: Spring.soft, delay: i * 100),
          Tk(parts[i], const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: i * 100),
        ],
        ..._nameIn('ps', 560),
      ];
    },
  ),

  // 10 — QR Assemble -----------------------------------------------------------
  SplashDef(
    id: 'evt-qr-assemble',
    cat: 'events',
    sub: 'eventhost',
    name: 'QR Assemble',
    line: 'A 7 × 7 grid of squares fills in a diagonal wave like a scan code, then settles away into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Scanlark', 'tagline': 'Check-in in one tap', 'mark': 'ticket', 'bg': '#eff3f9', 'ink': '#0f1a2b', 'accent': '#2a5bd7', 'homeBg': '#f9fbfe', 'homeInk': '#0f1a2b'},
    build: (c) {
      // A fixed, made-up pattern: three solid corners and a scatter between.
      const on = '1100011' '1101011' '0010100' '1001001' '0110110' '1101010' '1100101';
      final off = cmix(c.ink, .10, c.bg);
      final cells = <Widget>[];
      for (var k = 0; k < on.length; k++) {
        final i = k % 7, j = k ~/ 7;
        final corner = (i < 2 && j < 2) || (i > 4 && j < 2) || (i < 2 && j > 4);
        final bg = on[k] == '1' ? (corner ? c.accent : c.ink) : off;
        cells.add(Positioned(left: i * 20.0, top: j * 20.0, child: Part('qr-cell$k', child: _box(16, 16, bg, BorderRadius.circular(4)))));
      }
      final art = SizedBox(
        width: 136,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('qr-grid', child: Stack(clipBehavior: Clip.none, children: cells))),
          Positioned(left: 14, top: 14, child: Part('qr-mark', child: c.mark(size: 108, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'qr', font: 'sans', size: 44, gap: 30);
    },
    intro: (c) => [
      // data-w = i + j: the diagonal wave, 24 ms a step.
      for (var k = 0; k < 49; k++) Tk('qr-cell$k', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: (k % 7 + k ~/ 7) * 24),
      Tk('qr-grid', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 0, t: Tf(s: .9))], dur: 220, ease: Ease.exit, delay: 500),
      Tk('qr-mark', const [Kf(o: 0, t: Tf(s: 1.08)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 530),
      ..._nameIn('qr', 560),
    ],
  ),
];
