// Pets splashes B (variants/pet-b.js) — vets and walking & sitting.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Pets are warm, steady and optimistic: vets stay calm (no bounce, no pulse
// spikes, 600–850 ms, the plus never red on white); walking may be a little
// playful (one soft bounce, overshoot ≤ 1.1). Paws and hearts are shapes only.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the pet-b.js helpers) -------------------------------------

/// pet-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pet-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pet-b.js `draw`: the dash draw (default ease inOut) and its opacity
/// coming up over the first 90 ms, so a round cap never shows as a dot.
List<Tk> _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => [Moves.draw(part, delay, dur, ease), Moves.fadeIn(part, delay, 90)];

/// pet-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `{opacity: 0, transform: scale(s)} → {opacity: 1, transform: scale(1)}` on
/// [Ease.out].
Tk _scaleIn(String part, num delay, double from, int dur) => Moves.scaleIn(part, delay, from: from, dur: dur);

/// pet-b.js `fall`: gravity on the way down, never into the resting pose.
const Curve _fall = Cubic(.5, 0, .85, .55);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _word(SplashCtx c, String font, double size) => switch (font) {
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
        Part('$pre-word', child: Line(c.a.brand, _word(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A drawn-on stroke in a [w] × [h] SVG (viewBox = the box).
Widget _drawn(String part, double w, double h, SvgShape shape) =>
    Part.builder(part, builder: (_, v) => SvgPaint(shapes: [shape], viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: v.draw));

/// A static SVG of [w] × [h] (viewBox = the box).
Widget _svg(double w, double h, List<SvgShape> shapes) => SvgPaint(shapes: shapes, viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h);

/// `transform-origin: x y` in user units of an unscaled [w] × [h] SVG.
Alignment _at(double x, double y, double w, double h) => Alignment(x / w * 2 - 1, y / h * 2 - 1);

final List<SplashDef> petsB = [
  // ===================== VETS ================================================

  // 1 — Heart Path -------------------------------------------------------------
  SplashDef(
    id: 'pet-heart-path',
    cat: 'pets',
    sub: 'vet',
    name: 'Heart Path',
    line: 'A gentle curving line draws across from the left and finishes by tracing a heart, which softly fills.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Heartvale', 'tagline': 'Gentle care for every pet', 'mark': 'heart', 'bg': '#eaf6f4', 'ink': '#0f2b27', 'accent': '#17a08a', 'homeBg': '#f6fbfa', 'homeInk': '#0f2b27'},
    build: (c) {
      const heart = 'C160 90 148 76 148 62A17 17 0 0 1 180 54A17 17 0 0 1 212 62C212 76 200 90 180 104';
      final art = SizedBox(
        width: 240,
        height: 130,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('hp-fill', origin: _at(180, 80, 240, 130), child: _svg(240, 130, [SvgShape.path('M180 104${heart}z', fill: c.accent)])),
          ),
          Positioned.fill(
            child: _drawn('hp-line', 240, 130, SvgShape.path('M10 112C50 114 74 76 116 90S160 112 180 104$heart', stroke: c.accent, width: 5)),
          ),
        ]),
      );
      return _col(c, art, pre: 'hp', size: 46, gap: 30);
    },
    intro: (c) => [
      ..._draw('hp-line', 0, 600),
      Tk('hp-fill', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 430),
      ..._nameIn('hp', 440),
    ],
  ),

  // 2 — Visit Card -------------------------------------------------------------
  SplashDef(
    id: 'pet-visit-card',
    cat: 'pets',
    sub: 'vet',
    name: 'Visit Card',
    line: 'The logo appears, then an appointment card slides up beneath it with the visit time in a chip.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Tailwell', 'tagline': 'Book a vet in a minute', 'mark': 'cross', 'bg': '#f2f6fb', 'ink': '#14263d', 'accent': '#22689c', 'homeBg': '#f8fafd', 'homeInk': '#14263d', 'sale': 'Today · 10:30'},
    build: (c) {
      final cal = SizedBox.square(
        dimension: 28,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: _drawn('vc-cal0', 28, 28, SvgShape.rect(3, 5, 22, 20, rx: 5, stroke: c.ink, width: 2.4))),
          Positioned.fill(child: _drawn('vc-cal1', 28, 28, SvgShape.path('M3 11h22M9 2.5v5M19 2.5v5', stroke: c.ink, width: 2.4))),
        ]),
      );
      final chip = Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 14),
        decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(999)),
        child: Line(c.a.sale ?? '', SplashFonts.sans(size: 15, weight: FontWeight.w600, color: c.bg, height: 1)),
      );
      final card = DecoratedBox(
        decoration: BoxDecoration(
          color: c.bg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [cssShadow(0, 12, 30, const Color.fromRGBO(20, 38, 61, .13))],
        ),
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            child: Row(mainAxisSize: MainAxisSize.min, children: [cal, const SizedBox(width: 14), Part('vc-chip', child: chip)]),
          ),
          // The `<i>` ring: `inset: 0; border: 1.5px solid ink; opacity: .12`.
          Positioned.fill(
            child: Builder(
              builder: (context) => Opacity(
                opacity: .12,
                child: DecoratedBox(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: c.ink, width: cssBorderWidth(context, 1.5))),
                ),
              ),
            ),
          ),
        ]),
      );
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('vc-mark', child: c.mark(size: 60, color: c.accent)),
        const SizedBox(height: 22),
        Part('vc-card', child: card),
      ]);
      return _col(c, art, pre: 'vc', font: 'sans', size: 44, gap: 30);
    },
    intro: (c) => [
      _scaleIn('vc-mark', 0, .9, 380),
      Moves.fadeUp('vc-card', 120, 480, 36),
      for (var i = 0; i < 2; i++) ..._draw('vc-cal$i', 300 + i * 80, 360),
      Tk('vc-chip', const [Kf(o: 0, t: Tf(x: -10)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 380),
      ..._nameIn('vc', 450),
    ],
  ),

  // 3 — Shield Focus -----------------------------------------------------------
  SplashDef(
    id: 'pet-shield-focus',
    cat: 'pets',
    sub: 'vet',
    name: 'Shield Focus',
    line: 'A soft shield outline sharpens out of a blur around the logo, like a lens coming into focus.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Furguard', 'tagline': 'Health plans for pets', 'mark': 'paw', 'bg': '#103a36', 'ink': '#eef7f3', 'accent': '#7fd6bd', 'homeBg': '#f3faf7', 'homeInk': '#103a36'},
    build: (c) {
      const d = 'M74 6 140 30v44c0 42-28 70-66 86C36 144 8 116 8 74V30z';
      final art = SizedBox(
        width: 148,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          // One path with `fill-opacity: .1` and a full stroke: the fill, then the stroke over it.
          Positioned.fill(
            child: Part('sf-shield',
                child: _svg(148, 168, [
                  SvgShape.path(d, fill: c.accent.withValues(alpha: .1)),
                  SvgShape.path(d, stroke: c.accent, width: 5),
                ])),
          ),
          Positioned(left: 42, top: 50, child: Part('sf-mark', child: c.mark(size: 64, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sf', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('sf-shield', const [Kf(o: 0, t: Tf(s: 1.08), blur: 8), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 560, ease: Ease.out),
      _fadeUp('sf-mark', 240, 360, 6),
      ..._nameIn('sf', 450),
    ],
  ),

  // 4 — Scope Loop -------------------------------------------------------------
  SplashDef(
    id: 'pet-scope-loop',
    cat: 'pets',
    sub: 'vet',
    name: 'Scope Loop',
    line: 'One curved line draws out from the logo, arcs over and ends in a small round disc beside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hearthvet', 'tagline': 'Your neighbourhood vet', 'mark': 'heart', 'bg': '#f6f2ea', 'ink': '#22302b', 'accent': '#3d8c74', 'homeBg': '#fbf9f4', 'homeInk': '#22302b'},
    build: (c) {
      final art = SizedBox(
        width: 204,
        height: 130,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 8, top: 50, child: Part('sl-mark', child: c.mark(size: 68, color: c.ink))),
          Positioned.fill(
            // No stroke-linejoin on the line: SVG's miter (its joins are smooth).
            child: _drawn('sl-line', 204, 130, SvgShape.path('M80 84C118 84 120 26 154 26C184 26 194 64 172 89', stroke: c.accent, width: 5, join: StrokeJoin.miter)),
          ),
          Positioned.fill(
            child: Part('sl-disc',
                origin: _at(170, 104, 204, 130),
                child: _svg(204, 130, [
                  SvgShape.circle(170, 104, 15, stroke: c.accent, width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  SvgShape.circle(170, 104, 6, fill: c.accent),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'sl', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('sl-mark', const [Kf(o: 0, t: Tf(x: -8)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
      ..._draw('sl-line', 100, 480),
      _scaleIn('sl-disc', 500, .9, 300),
      ..._nameIn('sl', 460),
    ],
  ),

  // 5 — Dot Row ----------------------------------------------------------------
  SplashDef(
    id: 'pet-dot-row',
    cat: 'pets',
    sub: 'vet',
    name: 'Dot Row',
    line: 'Small dots appear one after another in a row; the last one grows into a disc carrying the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Purrdoc', 'tagline': 'Vet advice, day and night', 'mark': 'paw', 'bg': '#eef3f8', 'ink': '#172433', 'accent': '#3f63b8', 'homeBg': '#f7f9fc', 'homeInk': '#172433'},
    build: (c) {
      Widget disc(double s) => SizedBox.square(dimension: s, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)));
      final art = SizedBox(
        width: 196,
        height: 76,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final (i, x) in const [0.0, 30.0, 60.0, 90.0].indexed) Positioned(left: x, top: 31, child: Part('dr-dot$i', child: disc(14))),
          // `transform-origin: 7px 38px`: it grows out of the dot that pops in at its left.
          Positioned(left: 120, top: 0, child: Part('dr-disc', origin: _at(7, 38, 76, 76), child: disc(76))),
          Positioned(left: 132, top: 12, child: Part('dr-mark', child: c.mark(size: 52, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'dr', font: 'sans', size: 44, gap: 34);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('dr-dot$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: i * 70),
      // Pops in as a dot the size of the others, then grows into the disc.
      Tk('dr-disc', const [
        Kf(o: 0, t: Tf(s: .12), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .184), off: .3, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 260),
      _scaleIn('dr-mark', 520, .9, 280),
      ..._nameIn('dr', 460),
    ],
  ),

  // ===================== WALKING & SITTING ===================================

  // 6 — Leash Line -------------------------------------------------------------
  SplashDef(
    id: 'pet-leash-line',
    cat: 'pets',
    sub: 'dogwalk',
    name: 'Leash Line',
    line: 'A loose leash line draws down from the top corner in one easy curve and clips onto the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Strollwise', 'tagline': 'Daily walks, nearby walkers', 'mark': 'paw', 'bg': '#1f3b2d', 'ink': '#f6f1e4', 'accent': '#f2b84b', 'homeBg': '#f8f5ec', 'homeInk': '#1f3b2d'},
    build: (c) {
      final art = SizedBox(
        width: 212,
        height: 224,
        child: Stack(clipBehavior: Clip.none, children: [
          // The loop has no stroke-linecap: SVG's butt.
          Positioned.fill(
            child: _drawn('ll-loop', 212, 224, SvgShape.circle(18, 18, 11, stroke: c.accent, width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter, xf: const SvgXf.rotate(45, 18, 18))),
          ),
          Positioned.fill(
            child: _drawn('ll-line', 212, 224, SvgShape.path('M26 26C90 40 16 108 76 122S112 128 106 146', stroke: c.accent, width: 5, join: StrokeJoin.miter)),
          ),
          Positioned.fill(child: Part('ll-clip', origin: _at(106, 148, 212, 224), child: _svg(212, 224, [SvgShape.circle(106, 148, 6, fill: c.accent)]))),
          Positioned(left: 68, top: 148, child: Part('ll-mark', child: c.mark(size: 76, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'll', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      ..._draw('ll-loop', 0, 220, Ease.out),
      ..._draw('ll-line', 120, 500),
      Tk('ll-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 200),
      _scaleIn('ll-clip', 560, .6, 280),
      ..._nameIn('ll', 480),
    ],
  ),

  // 7 — Paw Trail --------------------------------------------------------------
  SplashDef(
    id: 'pet-paw-trail',
    cat: 'pets',
    sub: 'dogwalk',
    name: 'Paw Trail',
    line: 'Four paw prints appear one by one along a diagonal, left, right, left, right, and the name follows them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Trailtail', 'tagline': 'Walks they look forward to', 'mark': 'paw', 'bg': '#f7efe2', 'ink': '#2b2118', 'accent': '#c4622c', 'homeBg': '#fcf8f1', 'homeInk': '#2b2118'},
    build: (c) {
      final a = c.accent;
      final shapes = [
        SvgShape.path('M18 17c-6 0-10 6-10 10 0 3 2.5 5 5 5 2 0 3-1 5-1s3 1 5 1c2.5 0 5-2 5-5 0-4-4-10-10-10z', fill: a),
        SvgShape.ellipse(7, 13, 3.4, 4.2, fill: a),
        SvgShape.ellipse(13.5, 6, 3.4, 4.4, fill: a),
        SvgShape.ellipse(22.5, 6, 3.4, 4.4, fill: a),
        SvgShape.ellipse(29, 13, 3.4, 4.2, fill: a),
      ];
      // Each print rests at `rotate(60deg)` and animates `rotate(60deg)
      // translateY(6px) scale(.9)` → `rotate(60deg) translateY(0) scale(1)`:
      // the constant turn sits outside, the moving translate · scale inside
      // (both about the print's centre), the same matrix as CSS.
      Widget print(int i, double x, double y) => Positioned(
            left: x,
            top: y,
            child: Transform.rotate(angle: 60 * math.pi / 180, child: Part('pt-print$i', child: _svg(36, 36, shapes))),
          );
      final art = SizedBox(
        width: 216,
        height: 136,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final (i, (x, y)) in const [(8.0, 96.0), (68.0, 82.0), (112.0, 36.0), (172.0, 22.0)].indexed) print(i, x, y),
        ]),
      );
      return _col(c, art, pre: 'pt', size: 48, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('pt-print$i', const [Kf(o: 0, t: Tf(y: 6, s: .9)), Kf(o: 1, t: Tf(y: 0, s: 1))], dur: 280, ease: Ease.out, delay: i * 130),
      ..._nameIn('pt', 520),
    ],
  ),

  // 8 — Door Welcome -----------------------------------------------------------
  SplashDef(
    id: 'pet-door-welcome',
    cat: 'pets',
    sub: 'dogwalk',
    name: 'Door Welcome',
    line: 'A rounded front door swings open on its left hinge and the logo is waiting inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sitwell', 'tagline': 'Sitters who feel like family', 'mark': 'heart', 'bg': '#e9effa', 'ink': '#1c2a4a', 'accent': '#3d63c4', 'homeBg': '#f6f8fd', 'homeInk': '#1c2a4a'},
    build: (c) {
      // `border-radius: 62px 62px 12px 12px`.
      const arch = BorderRadius.only(topLeft: Radius.circular(62), topRight: Radius.circular(62), bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12));
      final art = SizedBox(
        width: 124,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          // Its resting opacity (.14) is the end of its fade.
          Positioned.fill(child: Part('dw-frame', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: arch)))),
          Positioned(left: 30, top: 66, child: Part('dw-mark', child: c.mark(size: 64, color: c.ink))),
          Positioned.fill(
            child: Part('dw-door',
                origin: Alignment.centerLeft,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: arch),
                  child: Stack(children: [
                    Positioned(right: 16, top: 92, child: SizedBox.square(dimension: 10, child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle)))),
                  ]),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'dw', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('dw-frame', const [Kf(o: 0), Kf(o: .14)], dur: 260, ease: Ease.out),
      _fadeIn('dw-door', 0, 160),
      _fadeIn('dw-mark', 200, 200),
      Tk('dw-door', const [Kf(t: Tf(persp: 700, rotY: 0)), Kf(t: Tf(persp: 700, rotY: -72))], dur: 560, ease: const Cubic(.45, 0, .2, 1), delay: 200),
      ..._nameIn('dw', 470),
    ],
  ),

  // 9 — Ground Bounce ----------------------------------------------------------
  SplashDef(
    id: 'pet-ground-bounce',
    cat: 'pets',
    sub: 'dogwalk',
    name: 'Ground Bounce',
    line: 'The logo drops onto a ground line, squashes, hops once more and settles, like a dog ready for a walk.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bounder', 'tagline': 'Walkers on call all day', 'mark': 'paw', 'bg': '#20305c', 'ink': '#ffffff', 'accent': '#ffd23f', 'homeBg': '#f5f7fc', 'homeInk': '#20305c'},
    build: (c) {
      final art = SizedBox(
        width: 200,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          // Its resting opacity (.3) is the end of its fade.
          Positioned(
            left: 10,
            right: 10,
            bottom: 8,
            height: 4,
            child: Part('gb-ground', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(2)))),
          ),
          Positioned(
            left: 62,
            bottom: 4,
            width: 76,
            height: 76,
            child: Part('gb-mark', origin: Alignment.bottomCenter, child: c.mark(size: 76, color: c.accent)),
          ),
        ]),
      );
      return _col(c, art, pre: 'gb', font: 'grotesk', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('gb-ground', const [Kf(o: 0, t: Tf(sx: .3)), Kf(o: .3, t: Tf(sx: 1))], dur: 360, ease: Ease.out),
      Tk('gb-mark', const [
        Kf(o: 0, t: Tf(y: -110, sx: .96, sy: 1.06), off: 0, ease: _fall),
        Kf(o: 1, off: .2),
        Kf(t: Tf(y: 0, sx: 1.1, sy: .88), off: .42, ease: Ease.out),
        Kf(t: Tf(y: -22, sx: .98, sy: 1.03), off: .64, ease: _fall),
        Kf(t: Tf(y: 0, sx: 1.04, sy: .96), off: .82, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0, sx: 1, sy: 1), off: 1),
      ], dur: 760, ease: Ease.linear, delay: 60),
      ..._nameIn('gb', 540),
    ],
  ),

  // 10 — Walk Timer ------------------------------------------------------------
  SplashDef(
    id: 'pet-walk-timer',
    cat: 'pets',
    sub: 'dogwalk',
    name: 'Walk Timer',
    line: 'A ring draws once round the logo like a walk timer filling, and the next walk time fades in beneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Walkies', 'tagline': 'Every walk, on the dot', 'mark': 'paw', 'bg': '#2d2a4a', 'ink': '#fdf7ef', 'accent': '#8fd3b6', 'homeBg': '#f8f6fb', 'homeInk': '#2d2a4a', 'sale': 'Walk at 12:30'},
    build: (c) {
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox.square(
          dimension: 156,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('wt-track', child: _svg(156, 156, [SvgShape.circle(78, 78, 70, stroke: c.ink.withValues(alpha: .14), width: 7, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
            ),
            // `transform="rotate(-90 78 78)"`: it starts at 12 o'clock.
            Positioned.fill(child: _drawn('wt-ring', 156, 156, SvgShape.circle(78, 78, 70, stroke: c.accent, width: 7, start: -90, join: StrokeJoin.miter))),
            Positioned(left: 46, top: 46, child: Part('wt-mark', child: c.mark(size: 64, color: c.ink))),
          ]),
        ),
        const SizedBox(height: 18),
        Part('wt-time', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 17, weight: FontWeight.w600, color: c.accent, height: 1))),
      ]);
      return _col(c, art, pre: 'wt', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      _fadeIn('wt-track', 0, 260),
      ..._draw('wt-ring', 40, 620),
      _scaleIn('wt-mark', 160, .9, 360),
      _fadeUp('wt-time', 420, 300, 6),
      ..._nameIn('wt', 500),
    ],
  ),
];
