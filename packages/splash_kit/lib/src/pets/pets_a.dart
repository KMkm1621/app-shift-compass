// Pets splashes A (variants/pet-a.js) — pet care (8) and vets (2).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Pets are warm, steady and optimistic: soft springs (overshoot ≤ 1.1), no
// loops, no flashing. Paws and hearts are simple shapes, never animal
// drawings; vets stay calm — the plus is the app's accent on a tinted ground,
// never red on white, and nothing reads as a medical claim.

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

// ---- Local helpers (the pet-a.js helpers) -------------------------------------

/// pet-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pet-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pet-a.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// pet-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for swings and pulses.
final Curve _calm = Ease.cb(.45, 0, .25, 1);

/// `col(c, art, {pre, size, gap})`: an object, the name (margin-top [gap])
/// and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 46, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (360 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A disc of [size] in [color].
Widget _disc(double size, Color color) => SizedBox(width: size, height: size, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

const Color _white = Color(0xFFFFFFFF);

final List<SplashDef> petsA = [
  // ===================== PET CARE =============================================

  // 1 — Paw Draw ---------------------------------------------------------------
  SplashDef(
    id: 'pet-paw-draw',
    cat: 'pets',
    sub: 'petcare',
    name: 'Paw Draw',
    line: 'A paw print strokes on, the big pad first and then each toe in turn, and fills with colour; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Toebean', 'tagline': 'Everyday care for your pet', 'mark': 'paw', 'bg': '#fff4e6', 'ink': '#3a2414', 'accent': '#e9802f', 'homeBg': '#fffaf3', 'homeInk': '#3a2414'},
    build: (c) {
      const pad = 'M32 33c-9 0-16 10-16 16 0 5 4 7 8 7 3 0 5-2 8-2s5 2 8 2c4 0 8-2 8-7 0-6-7-16-16-16z';
      const toes = [(15.0, 27.0), (25.0, 15.0), (39.0, 15.0), (49.0, 27.0)];
      const vb = Rect.fromLTWH(0, 0, 64, 64);
      Widget layer(Widget child) => Positioned.fill(child: child);
      final art = SizedBox(
        width: 136,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          layer(Part('pd-fill',
              child: SvgPaint(viewBox: vb, width: 136, height: 136, shapes: [
                SvgShape.path(pad, fill: c.accent),
                for (final t in toes) SvgShape.circle(t.$1, t.$2, 5, fill: c.accent),
              ]))),
          layer(Part.builder('pd-pad', builder: (_, v) => SvgPaint(viewBox: vb, width: 136, height: 136, draw: v.draw, shapes: [SvgShape.path(pad, stroke: c.accent, width: 4)]))),
          // `transform="rotate(-90 x y)"`: each toe draws on from 12 o'clock.
          for (var i = 0; i < toes.length; i++)
            layer(Part.builder('pd-toe$i',
                builder: (_, v) => SvgPaint(viewBox: vb, width: 136, height: 136, draw: v.draw, shapes: [SvgShape.circle(toes[i].$1, toes[i].$2, 5, stroke: c.accent, width: 3.6, start: -90)]))),
        ]),
      );
      return _col(c, art, pre: 'pd', size: 48, gap: 26);
    },
    intro: (c) => [
      _draw('pd-pad', 0, 340, Ease.out),
      for (var i = 0; i < 4; i++) _draw('pd-toe$i', 150 + i * 70, 240, Ease.out),
      _fadeIn('pd-fill', 470, 300),
      ..._nameIn('pd', 520),
    ],
  ),

  // 2 — Diary Page -------------------------------------------------------------
  SplashDef(
    id: 'pet-diary-page',
    cat: 'pets',
    sub: 'petcare',
    name: 'Diary Page',
    line: 'A binding strip draws out and a rounded diary card wipes down from it like a page turning, with the logo tucked in its corner.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tailnote', 'tagline': 'Every walk, meal and nap, noted', 'mark': 'paw', 'bg': '#f1ece2', 'ink': '#25302a', 'accent': '#4f8a5d', 'homeBg': '#faf7f1', 'homeInk': '#25302a'},
    build: (c) {
      // The card is `data-fit-box`: engine.js keeps a long name and the
      // nowrap tagline to its width less its padding (310 − 2 × 24 = 262,
      // the border not taken off), centred. The horizontal padding is 24
      // here with the border painted inside it, so each `Line` is laid out
      // in exactly that room (and sets the app's words smaller to it).
      final card = Builder(builder: (context) {
        final b = cssBorderWidth(context, 1.5);
        return SizedBox(
          width: 310,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: cmix(_white, .72, c.bg),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: cmix(c.ink, .12, transparent), width: b),
            ),
            child: Stack(clipBehavior: Clip.none, children: [
              Padding(
                padding: EdgeInsets.fromLTRB(24, 72 + b, 24, 34 + b),
                child: SizedBox(
                    width: double.infinity,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('dp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
                  const SizedBox(height: 12),
                  Part('dp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                ])),
              ),
              // `left: 22px; top: 20px` from the padding box (inside the border).
              Positioned(left: 22 + b, top: 20 + b, child: Part('dp-mark', child: c.mark(size: 36, color: c.accent))),
            ]),
          ),
        );
      });
      return Center(
        child: Stack(clipBehavior: Clip.none, children: [
          Part('dp-card', child: card),
          Positioned(left: 22, right: 22, top: -3, height: 7, child: Part('dp-spine', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(4))))),
        ]),
      );
    },
    intro: (c) => [
      // The binding draws out from the middle, then the page wipes down from it.
      Tk('dp-spine', [Kf(clip: ClipInset.pct(0, .5, 0, .5)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 280, ease: Ease.out),
      Tk('dp-card', const [
        Kf(clip: ClipInset(Len(0), Len(0), Len.pct(1), Len(0), radius: 26)),
        Kf(clip: ClipInset(Len(0), Len(0), Len.pct(0), Len(0), radius: 26)),
      ], dur: 520, ease: Ease.inOut, delay: 120),
      Tk('dp-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 300),
      ..._nameIn('dp', 480),
    ],
  ),

  // 3 — Heart Beat -------------------------------------------------------------
  SplashDef(
    id: 'pet-heart-beat',
    cat: 'pets',
    sub: 'petcare',
    name: 'Heart Beat',
    line: 'The heart logo pops in on a soft disc and gives one gentle pulse; then the name fades in below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Snugglo', 'tagline': 'Love, looked after', 'mark': 'heart', 'bg': '#ffeee8', 'ink': '#3b1d1a', 'accent': '#dd5f50', 'homeBg': '#fff8f5', 'homeInk': '#3b1d1a'},
    build: (c) {
      final art = Part('hb-pop',
          child: Part('hb-pulse',
              child: SizedBox(
                width: 136,
                height: 136,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.accent, .16, c.bg), shape: BoxShape.circle),
                  child: Center(child: c.mark(size: 76, color: c.accent)),
                ),
              )));
      return _col(c, art, pre: 'hb', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('hb-pop', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft),
      // One soft pulse, once (1 → 1.06 → 1) on the inner layer.
      Tk('hb-pulse', [Kf(t: const Tf(s: 1), off: 0, ease: _calm), const Kf(t: Tf(s: 1.06), off: .4, ease: Ease.out), const Kf(t: Tf(s: 1), off: 1)], dur: 440, ease: Ease.linear, delay: 320),
      Tk('hb-word', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 500),
      _fadeUp('hb-tag', 600, 300, 6),
    ],
  ),

  // 4 — Tag Swing --------------------------------------------------------------
  SplashDef(
    id: 'pet-tag-swing',
    cat: 'pets',
    sub: 'petcare',
    name: 'Tag Swing',
    line: 'A round collar tag with the logo drops in on a short line and swings to rest, each swing smaller than the last.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Collaro', 'tagline': 'Their whole life, in one tag', 'mark': 'paw', 'bg': '#1f3a4a', 'ink': '#fdf6ec', 'accent': '#f4b44c', 'homeBg': '#f8f4ec', 'homeInk': '#1f3a4a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 176);
      final line = c.ink.withValues(alpha: c.ink.a * .7); // stroke-opacity .7
      final art = Part('tg-drop',
          child: SizedBox(
            width: 120,
            height: 176,
            child: Part('tg-swing',
                // transform-origin: 60px 8px of the 120 × 176 box.
                origin: const Alignment(0, 8 / 176 * 2 - 1),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                      child: Part.builder('tg-line',
                          builder: (_, v) => SvgPaint(viewBox: vb, width: 120, height: 176, draw: v.draw, shapes: [SvgShape.path('M60 14V64', stroke: line, width: 3)]))),
                  Positioned.fill(
                      child: SvgPaint(viewBox: vb, width: 120, height: 176, shapes: [SvgShape.circle(60, 8, 6, stroke: line, width: 3, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
                  Positioned(
                    left: 8,
                    top: 64,
                    child: SizedBox(
                      width: 104,
                      height: 104,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                        child: Stack(clipBehavior: Clip.none, children: [
                          Positioned(left: 46, top: 8, child: _disc(12, c.bg)),
                          // grid place-items:center, the 52 px mark with
                          // margin-top 10: (104 − 62) / 2 + 10 = 31 down, 26 in.
                          Positioned(left: 26, top: 31, child: c.mark(size: 52, color: c.bg)),
                        ]),
                      ),
                    ),
                  ),
                ])),
          ));
      return _col(c, art, pre: 'tg', size: 48, gap: 26);
    },
    intro: (c) => [
      Tk('tg-drop', const [Kf(o: 0, t: Tf(y: -18)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      _draw('tg-line', 0, 240, Ease.out),
      // A damped swing round the ring: 14° → −8° → 4° → −1.5° → rest.
      Tk('tg-swing', [
        Kf(t: const Tf(rot: 14), off: 0, ease: _calm),
        Kf(t: const Tf(rot: -8), off: .3, ease: _calm),
        Kf(t: const Tf(rot: 4), off: .56, ease: _calm),
        const Kf(t: Tf(rot: -1.5), off: .78, ease: Ease.out),
        const Kf(t: Tf(rot: 0), off: 1),
      ], dur: 860, ease: Ease.linear, delay: 40),
      ..._nameIn('tg', 520),
    ],
  ),

  // 5 — Tick List --------------------------------------------------------------
  SplashDef(
    id: 'pet-tick-list',
    cat: 'pets',
    sub: 'petcare',
    name: 'Tick List',
    line: 'Three care words line up, and a small tick draws beside each in turn, like a day of care done; the name lands under them.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Daypaw',
      'tagline': 'The day’s care, all ticked off',
      'mark': 'check',
      'categories': ['Breakfast', 'Walk', 'Playtime'],
      'bg': '#edf5ea',
      'ink': '#1f3324',
      'accent': '#3a9257',
      'homeBg': '#f7fbf5',
      'homeInk': '#1f3324',
    },
    build: (c) {
      // `(c.a.categories || []).slice(0, 3)`: the app's own words only.
      final words = c.a.ownCategories.take(3).toList();
      final style = SplashFonts.sans(size: 19, weight: FontWeight.w600, color: c.ink, height: 1.2);
      Widget row(int i) => Part('tl-row$i',
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 28, 28), width: 28, height: 28, shapes: [SvgShape.circle(14, 14, 12.5, fill: cmix(c.accent, .16, c.bg))])),
                Positioned.fill(
                    child: Part.builder('tl-check$i',
                        builder: (_, v) => SvgPaint(
                            viewBox: const Rect.fromLTWH(0, 0, 28, 28),
                            width: 28,
                            height: 28,
                            draw: v.draw,
                            shapes: [SvgShape.path('M8.5 14.5 12.5 18.5 20 10', stroke: c.accent, width: 3.2)]))),
              ]),
            ),
            const SizedBox(width: 12),
            Text(words[i], style: style, maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
          ]));
      final art = Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < words.length; i++) ...[if (i > 0) const SizedBox(height: 14), row(i)],
      ]);
      return _col(c, art, pre: 'tl', size: 48, gap: 34);
    },
    intro: (c) {
      final n = math.min(3, c.a.ownCategories.length);
      return [
        for (var i = 0; i < n; i++) _fadeUp('tl-row$i', i * 70, 300, 8),
        for (var i = 0; i < n; i++) _draw('tl-check$i', 190 + i * 110, 240, Ease.out),
        ..._nameIn('tl', 520),
      ];
    },
  ),

  // 6 — Name Focus -------------------------------------------------------------
  SplashDef(
    id: 'pet-name-focus',
    cat: 'pets',
    sub: 'petcare',
    name: 'Name Focus',
    line: 'The logo grows gently into place while the name below it slowly sharpens out of a soft blur.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Whiskerly', 'tagline': 'Gentle care for curious cats', 'mark': 'heart', 'bg': '#2a2140', 'ink': '#f7f0ff', 'accent': '#c6a6ff', 'homeBg': '#f8f5fd', 'homeInk': '#2a2140'},
    build: (c) => _col(c, Part('nf-mark', child: c.mark(size: 92, color: c.accent)), pre: 'nf', size: 50, gap: 26),
    intro: (c) => [
      _fadeIn('nf-mark', 0, 300),
      Tk('nf-mark', const [Kf(t: Tf(s: .92)), Kf(t: Tf(s: 1))], dur: 760, ease: Ease.out),
      _fadeIn('nf-word', 80, 280),
      Tk('nf-word', const [Kf(blur: 10), Kf(blur: 0)], dur: 720, ease: Ease.out, delay: 80),
      _fadeUp('nf-tag', 560, 300, 6),
    ],
  ),

  // 7 — Care Stamp -------------------------------------------------------------
  SplashDef(
    id: 'pet-care-stamp',
    cat: 'pets',
    sub: 'petcare',
    name: 'Care Stamp',
    line: 'A round seal with the logo stamps down onto the screen and one ring widens from it and fades.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Furwell', 'tagline': 'Care you can count on', 'mark': 'paw', 'bg': '#fff5dc', 'ink': '#352a10', 'accent': '#d27a24', 'homeBg': '#fffbef', 'homeInk': '#352a10'},
    build: (c) {
      final art = SizedBox(
        width: 124,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('cs-ring',
                child: Builder(
                    builder: (context) => DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: cssBorderWidth(context, 2.5)))))),
          ),
          Positioned.fill(
            child: Part('cs-seal',
                child: Stack(fit: StackFit.expand, children: [
                  _disc(124, c.accent),
                  InsetShadow(color: cmix(c.bg, .3, transparent), spread: 6, oval: true),
                  Center(child: c.mark(size: 62, color: c.bg)),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'cs', size: 48, gap: 30);
    },
    intro: (c) => [
      // Down onto the page with a small give (1.22 → .97 → 1).
      Tk('cs-seal', const [
        Kf(o: 0, t: Tf(s: 1.22), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .97), off: .62, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 380, ease: Ease.linear, delay: 30),
      // One ring, once: 0 → .55 → 0 in one opacity track.
      Tk('cs-ring', const [Kf(o: 0, off: 0), Kf(o: .55, off: .15), Kf(o: 0, off: 1)], dur: 620, ease: Ease.out, delay: 240),
      Tk('cs-ring', const [Kf(t: Tf(s: 1)), Kf(t: Tf(s: 1.6))], dur: 620, ease: Ease.out, delay: 240),
      ..._nameIn('cs', 460),
    ],
  ),

  // 8 — Bowl Rise --------------------------------------------------------------
  SplashDef(
    id: 'pet-bowl-rise',
    cat: 'pets',
    sub: 'petcare',
    name: 'Bowl Rise',
    line: 'A food bowl rises into place, the name settles above it, and the tagline slides up out of the bowl’s rim.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Mealpaw', 'tagline': 'Fresh meals, right on time', 'mark': 'paw', 'bg': '#fdf0e6', 'ink': '#3a2218', 'accent': '#c65f36', 'homeBg': '#fff9f4', 'homeInk': '#3a2218'},
    build: (c) {
      final bowl = Part('br-bowl',
          child: SizedBox(
            width: 176,
            height: 70,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 176, 70), width: 176, height: 70, shapes: [
                  SvgShape.path('M8 8H168C168 44 134 68 88 68S8 44 8 8Z', fill: c.accent),
                  SvgShape.rect(0, 0, 176, 12, rx: 6, fill: cmix(c.accent, .72, c.ink)),
                ]),
              ),
              Positioned(left: 72, top: 22, child: Part('br-mark', child: c.mark(size: 32, color: c.bg))),
            ]),
          ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('br-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 12),
          // A 42 px window (overflow: hidden) the tagline rises into, its
          // line at the top (align-items: start), clear of the rim.
          ClipRect(
            child: SizedBox(
              height: 42,
              child: Align(alignment: Alignment.topCenter, widthFactor: 1, child: Part('br-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
            ),
          ),
          const SizedBox(height: 2),
          bowl,
        ]),
      );
    },
    intro: (c) => [
      Tk('br-bowl', const [Kf(o: 0, t: Tf(y: 28)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out),
      _fadeIn('br-mark', 200, 260),
      _blurIn('br-word', 280, 360),
      // Up out of the rim (the row clips it just above the rim) to rest
      // clear of it.
      Tk('br-tag', const [Kf(o: 0, t: Tf(y: 42)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 440),
    ],
  ),

  // ===================== VETS =================================================

  // 9 — Plus Bloom -------------------------------------------------------------
  SplashDef(
    id: 'pet-plus-bloom',
    cat: 'pets',
    sub: 'vet',
    name: 'Plus Bloom',
    line: 'A rounded plus in the app’s colour grows out from its centre, and the paw logo settles into the middle of it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kindvet', 'tagline': 'Friendly vets, close by', 'mark': 'paw', 'bg': '#e6f3f5', 'ink': '#0f2a30', 'accent': '#25899d', 'homeBg': '#f5fafb', 'homeInk': '#0f2a30'},
    build: (c) {
      final art = Part('pb-plus',
          child: SizedBox(
            width: 148,
            height: 148,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 148, 148), width: 148, height: 148, shapes: [
                  SvgShape.rect(48, 6, 52, 136, rx: 20, fill: c.accent),
                  SvgShape.rect(6, 48, 136, 52, rx: 20, fill: c.accent),
                ]),
              ),
              Positioned(left: 46, top: 46, child: Part('pb-mark', child: c.mark(size: 56, color: c.bg))),
            ]),
          ));
      return _col(c, art, pre: 'pb', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('pb-plus', const [
        Kf(clip: ClipCircle(Len.pct(0)), t: Tf(s: .9)),
        Kf(clip: ClipCircle(Len.pct(.72)), t: Tf()),
      ], dur: 520, ease: Ease.out),
      Tk('pb-mark', const [Kf(o: 0, t: Tf(y: -8, s: .94)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 300),
      ..._nameIn('pb', 460),
    ],
  ),

  // 10 — Video Frame -----------------------------------------------------------
  SplashDef(
    id: 'pet-video-frame',
    cat: 'pets',
    sub: 'vet',
    name: 'Video Frame',
    line: 'A rounded call frame draws itself on, then fills with the brand colour, and the name and tagline appear inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pawcall', 'tagline': 'Talk to a vet from home', 'mark': 'paw', 'bg': '#edf2f8', 'ink': '#13263a', 'accent': '#275f99', 'homeBg': '#f7f9fc', 'homeInk': '#13263a'},
    build: (c) {
      // A long name stays inside the frame (`data-fit`: the HTML fits it
      // itself, engine.js's fitName leaves it alone): 44 px, or
      // max(28, 44 × 272 / its width) when wider than 272. A plain line, so
      // the stage-wide name fit (`Line`) does not shrink it again.
      final w = SplashFonts.measure(c.a.brand, size: 44, ls: -.02);
      final size = w > 272 ? math.max(28.0, 44 * 272 / w) : 44.0;
      final style = SplashFonts.word(c.bg, size: size);
      final word = Transform.translate(
        // Line's CSS letter-spacing shift (Flutter puts ls / 2 before each glyph).
        offset: Offset(-(style.letterSpacing ?? 0) / 2, 0),
        child: Text(c.a.brand, style: style, maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
      );
      return Center(
        child: SizedBox(
          width: 320,
          height: 184,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('vf-fill', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(32))))),
            Positioned.fill(
              child: Part.builder('vf-edge',
                  builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 320, 184),
                      width: 320,
                      height: 184,
                      draw: v.draw,
                      shapes: [SvgShape.rect(1.5, 1.5, 317, 181, rx: 31, stroke: c.accent, width: 3, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
            ),
            Positioned(left: 22, top: 18, child: Part('vf-mark', child: c.mark(size: 28, color: c.bg))),
            Positioned(right: 26, top: 26, child: Part('vf-dot', child: _disc(10, c.bg))),
            // grid place-items:center; margin-top 14 moves the centred box 7 down.
            Positioned.fill(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Part('vf-word', child: word),
                    const SizedBox(height: 12),
                    Part('vf-tag',
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 272),
                          child: Text(c.a.tagline, textAlign: TextAlign.center, style: SplashFonts.tag(c.bg)),
                        )),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      );
    },
    intro: (c) => [
      _draw('vf-edge', 0, 460, Ease.inOut),
      Tk('vf-fill', const [Kf(o: 0, t: Tf(s: .97)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 400),
      _fadeIn('vf-mark', 520, 260),
      _fadeIn('vf-dot', 560, 240),
      ..._nameIn('vf', 520),
    ],
  ),
];
