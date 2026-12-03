// Medical & pharmacy splashes A (variants/med-a.js) — doctor booking (7) and pharmacy & meds (3).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Medical is calm, warm and practical — a clinic you trust: one motion beat,
// then still; no shake, no flashing, overshoot ≤ 1.08, no loops. A plus is the
// app's accent on a tinted ground, never red on white; the only figure is the
// app's `sale`, shown as decoration (a slot, a refill state), never a reading.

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

// ---- Local helpers (the med-a.js helpers) -------------------------------------

const Color _white = Color(0xFFFFFFFF);

/// med-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// med-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// med-a.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// med-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `{opacity: 0, transform: scale(s)} → {opacity: 1, transform: none}`.
Tk _scaleIn(String part, num delay, int dur, double s) => Tk(
  part,
  [Kf(o: 0, t: Tf(s: s)), const Kf(o: 1, t: Tf())],
  dur: dur,
  ease: Ease.out,
  delay: delay,
);

/// `col(c, art, {pre, size, gap, after})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen; [after] below.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 46, double gap = 28, List<Widget> after = const []}) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ...after,
    ],
  ),
);

/// `nameIn(c, pre, d)`: the name blurs in (360 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A pill chip: `padding: py px; border-radius: 999px; border: 1.5px solid
/// [border]`, 600 [size]/1 Inter ink text, nowrap.
Widget _chip(SplashCtx c, String text, {required double py, required double px, required double size, required Color fill, required Color border}) => Builder(
  builder: (context) {
    final b = cssBorderWidth(context, 1.5);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: px, vertical: py),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border, width: b),
      ),
      // Container adds the border's width to the padding, as CSS lays it
      // out round an auto-width box.
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        style: SplashFonts.sans(size: size, weight: FontWeight.w600, color: c.ink, height: 1),
      ),
    );
  },
);

final List<SplashDef> medicalA = [
  // ===================== DOCTOR BOOKING =======================================

  // 1 — Slot Tick --------------------------------------------------------------
  SplashDef(
    id: 'med-slot-tick',
    cat: 'medical',
    sub: 'doctorbook',
    name: 'Slot Tick',
    line: 'A calendar card rounds in, a check strokes in on it, and the next free slot slides up beneath it in a chip.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Slotcare',
      'tagline': 'Book a doctor in a minute',
      'mark': 'check',
      'sale': 'Next slot 10:40',
      'bg': '#eef4fb',
      'ink': '#0f2236',
      'accent': '#1f68c7',
      'homeBg': '#f7fafd',
      'homeInk': '#0f2236',
    },
    build: (c) {
      Widget dot({double? left, double? right}) => Positioned(
        left: left,
        right: right,
        top: 12,
        width: 10,
        height: 10,
        child: const DecoratedBox(
          decoration: BoxDecoration(color: _white, shape: BoxShape.circle),
        ),
      );
      // The card's box-shadow is never seen: its clip-path (filled both ways,
      // `inset(0 round 28px)` at rest) clips everything outside the box.
      final card = Part(
        'st-card',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            width: 128,
            height: 128,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(child: ColoredBox(color: _white)),
                Positioned(left: 0, right: 0, top: 0, height: 34, child: ColoredBox(color: c.accent)),
                dot(left: 36),
                dot(right: 36),
                Positioned.fill(
                  child: Part.builder(
                    'st-check',
                    builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 128, 128),
                      draw: v.draw,
                      shapes: [SvgShape.path('M40 80 57 97 90 62', stroke: c.accent, width: 10)],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final art = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          card,
          const SizedBox(height: 18),
          Part(
            'st-chip',
            child: _chip(c, c.a.sale ?? '', py: 10, px: 18, size: 16, fill: _white, border: cmix(c.accent, .30, transparent)),
          ),
        ],
      );
      return _col(c, art, pre: 'st', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk(
        'st-card',
        [Kf(o: 0, t: const Tf(s: .9), clip: ClipInset.pct(0, 0, 0, 0, radius: 64)), Kf(o: 1, t: const Tf(), clip: ClipInset.pct(0, 0, 0, 0, radius: 28))],
        dur: 420,
        ease: Ease.out,
      ),
      _draw('st-check', 240, 300, Ease.out),
      _fadeUp('st-chip', 380, 340, 14),
      ..._nameIn('st', 500),
    ],
  ),

  // 2 — Day Grid ---------------------------------------------------------------
  SplashDef(
    id: 'med-day-grid',
    cat: 'medical',
    sub: 'doctorbook',
    name: 'Day Grid',
    line: 'Seven week dots fade in along a row; one fills with the accent and the logo pops into it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Weekwell',
      'tagline': 'Appointments that fit your week',
      'mark': 'heart',
      'bg': '#f5f1ea',
      'ink': '#1f2d33',
      'accent': '#2a7a68',
      'homeBg': '#fbf9f5',
      'homeInk': '#1f2d33',
    },
    build: (c) {
      final dotColor = cmix(c.ink, .16, c.bg);
      final pick = SizedBox(
        width: 60,
        height: 60,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Part(
                'dg-fill',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                ),
              ),
            ),
            Part(
              'dg-mark',
              child: SizedBox(width: 32, height: 32, child: c.mark(size: 32, color: _white)),
            ),
          ],
        ),
      );
      var n = 0;
      final items = <Widget>[];
      for (var i = 0; i < 7; i++) {
        if (i > 0) items.add(const SizedBox(width: 14));
        items.add(
          i == 3
              ? pick
              : Part(
                  'dg-dot${n++}',
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                    ),
                  ),
                ),
        );
      }
      final art = SizedBox(
        height: 60,
        child: Row(mainAxisSize: MainAxisSize.min, children: items),
      );
      return _col(c, art, pre: 'dg', size: 46, gap: 32);
    },
    intro: (c) => [
      for (var i = 0; i < 6; i++) _scaleIn('dg-dot$i', i * 40, 300, .9),
      _scaleIn('dg-fill', 220, 380, .37),
      Tk(
        'dg-mark',
        const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())],
        spring: Spring.soft,
        delay: 380,
      ),
      ..._nameIn('dg', 480),
    ],
  ),

  // 3 — Pin Settle -------------------------------------------------------------
  SplashDef(
    id: 'med-pin-settle',
    cat: 'medical',
    sub: 'doctorbook',
    name: 'Pin Settle',
    line: 'A location pin drops onto its spot, one soft ring spreads from beneath it once, and the name fades in.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Nearcare',
      'tagline': 'Doctors close to home',
      'mark': 'pin',
      'bg': '#e9f3f1',
      'ink': '#12302b',
      'accent': '#1f7d6c',
      'homeBg': '#f6faf9',
      'homeInk': '#12302b',
    },
    build: (c) {
      final art = SizedBox(
        width: 150,
        height: 140,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 35,
              top: 112,
              width: 80,
              height: 24,
              child: Part(
                'ps-ring',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.elliptical(40, 12)),
                    border: Border.all(color: c.accent, width: 2),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 55,
              top: 118,
              width: 40,
              height: 12,
              child: Part(
                'ps-spot',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.ink, .16, c.bg), borderRadius: const BorderRadius.all(Radius.elliptical(20, 6))),
                ),
              ),
            ),
            Positioned(
              left: 35,
              top: 0,
              width: 80,
              height: 124,
              child: Part(
                'ps-pin',
                origin: const Alignment(0, 1),
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 80, 124),
                  width: 80,
                  height: 124,
                  shapes: [
                    SvgShape.path('M40 122S4 78 4 40a36 36 0 0 1 72 0c0 38-36 82-36 82z', fill: c.accent),
                    SvgShape.circle(40, 40, 15, fill: c.bg),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
      return _col(c, art, pre: 'ps', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('ps-pin', const [Kf(o: 0, off: 0), Kf(o: 1, off: .3), Kf(o: 1, off: 1)], dur: 420, ease: Ease.out),
      Tk('ps-pin', const [Kf(t: Tf(y: -46)), Kf(t: Tf())], spring: Spring.soft),
      _fadeIn('ps-spot', 120, 300),
      // One soft ring, once: 0 → .5 → 0 in one opacity track.
      Tk('ps-ring', const [Kf(o: 0, off: 0), Kf(o: .5, off: .2), Kf(o: 0, off: 1)], dur: 620, ease: Ease.out, delay: 260),
      Tk(
        'ps-ring',
        const [Kf(t: Tf(s: .6)), Kf(t: Tf(s: 1.5))],
        dur: 620,
        ease: Ease.out,
        delay: 260,
      ),
      ..._nameIn('ps', 440),
    ],
  ),

  // 4 — Card Wipe --------------------------------------------------------------
  SplashDef(
    id: 'med-card-wipe',
    cat: 'medical',
    sub: 'doctorbook',
    name: 'Card Wipe',
    line: 'An appointment card is wiped open from left to right, with the logo, the name and the tagline inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Visitday',
      'tagline': 'Your next visit, in one place',
      'mark': 'monogram',
      'bg': '#f4f2ee',
      'ink': '#1a2638',
      'accent': '#3b5fa8',
      'homeBg': '#fbfaf8',
      'homeInk': '#1a2638',
    },
    build: (c) {
      // The card is `data-fit-box`: engine.js keeps a long name, and the
      // nowrap tagline, to the card's width less its padding (326 − 2 × 24
      // = 278, the border not taken off), centred. The horizontal padding is
      // 24 here with the 1.5 px border painted inside it, so each `Line` gets
      // exactly that room and sets the app's name smaller to it.
      return Center(
        child: Builder(
          builder: (context) {
            final b = cssBorderWidth(context, 1.5);
            return Part(
              'cw-card',
              child: SizedBox(
                width: 326,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cmix(c.accent, .07, c.bg),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: cmix(c.accent, .26, transparent), width: b),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    // The column takes the card's full inner width (grid, justify-items centre).
                    fit: StackFit.passthrough,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(24, 30 + b, 24, 30 + b),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Part(
                              'cw-mark',
                              child: SizedBox(width: 60, height: 60, child: c.mark(size: 60, color: c.accent)),
                            ),
                            const SizedBox(height: 20),
                            Part('cw-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
                            const SizedBox(height: 12),
                            Part('cw-tag', child: Line(c.a.tagline, SplashFonts.tag(cmix(c.ink, .82, c.bg)))),
                          ],
                        ),
                      ),
                      // Absolute in the padding box: left / right 24 inside the border.
                      Positioned(
                        left: 24 + b,
                        right: 24 + b,
                        top: b,
                        height: 5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: c.accent,
                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(4)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    },
    intro: (c) => [
      Tk(
        'cw-card',
        [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 26)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 26))],
        dur: 560,
        ease: Ease.inOut,
      ),
      _scaleIn('cw-mark', 260, 340, .92),
      ..._nameIn('cw', 400),
    ],
  ),

  // 5 — Loop Draw --------------------------------------------------------------
  SplashDef(
    id: 'med-loop-draw',
    cat: 'medical',
    sub: 'doctorbook',
    name: 'Loop Draw',
    line: 'A plain stethoscope-like line strokes in — the two arms, then the tube looping down — and ends at the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Listenwell',
      'tagline': 'Care that listens',
      'mark': 'heart',
      'bg': '#13232e',
      'ink': '#eef4f5',
      'accent': '#7cc8bf',
      'homeBg': '#f5f9f9',
      'homeInk': '#13232e',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 190, 196);
      Widget stroke(String part, String d, Color color) => Positioned.fill(
        child: Part.builder(
          part,
          builder: (_, v) => SvgPaint(
            viewBox: vb,
            draw: v.draw,
            shapes: [SvgShape.path(d, stroke: color, width: 6)],
          ),
        ),
      );
      final arm = c.ink.withValues(alpha: c.ink.a * .85);
      final art = SizedBox(
        width: 190,
        height: 196,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            stroke('ld-arms', 'M46 10C38 64 62 98 84 102', arm),
            stroke('ld-arms2', 'M122 10C130 64 106 98 84 102', arm),
            stroke('ld-tube', 'M84 102C84 146 44 150 44 172C44 194 92 196 120 172', c.accent),
            // transform-box: fill-box; origin centre → the circle's centre (146, 154).
            Positioned.fill(
              child: Part(
                'ld-disc',
                origin: const Alignment(146 / 190 * 2 - 1, 154 / 196 * 2 - 1),
                child: SvgPaint(
                  viewBox: vb,
                  shapes: [SvgShape.circle(146, 154, 34, stroke: c.accent, width: 6)],
                ),
              ),
            ),
            Positioned(
              left: 126,
              top: 134,
              child: Part(
                'ld-mark',
                child: SizedBox(width: 40, height: 40, child: c.mark(size: 40, color: c.accent)),
              ),
            ),
          ],
        ),
      );
      return _col(c, art, pre: 'ld', size: 46, gap: 26);
    },
    intro: (c) => [
      _draw('ld-arms', 0, 320, Ease.out),
      _draw('ld-arms2', 0, 320, Ease.out),
      _draw('ld-tube', 260, 380, Ease.inOut),
      _scaleIn('ld-disc', 560, 320, .9),
      _scaleIn('ld-mark', 600, 320, .9),
      ..._nameIn('ld', 560),
    ],
  ),

  // 6 — Soft Focus -------------------------------------------------------------
  SplashDef(
    id: 'med-soft-focus',
    cat: 'medical',
    sub: 'doctorbook',
    name: 'Soft Focus',
    line: 'The name sharpens out of a soft blur while the logo grows the last few percent to full size.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Calmvisit',
      'tagline': 'A doctor, without the wait',
      'mark': 'cross',
      'bg': '#e8f0fa',
      'ink': '#102640',
      'accent': '#1d62bd',
      'homeBg': '#f6f9fd',
      'homeInk': '#102640',
    },
    build: (c) {
      final art = Part(
        'sf-mark',
        child: Container(
          width: 96,
          height: 96,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: cmix(c.accent, .12, c.bg), borderRadius: BorderRadius.circular(30)),
          child: c.mark(size: 60, color: c.accent),
        ),
      );
      return _col(c, art, pre: 'sf', size: 48, gap: 28);
    },
    intro: (c) => [
      _scaleIn('sf-mark', 0, 700, .92),
      Tk('sf-word', const [Kf(o: 0, blur: 12), Kf(o: 1, blur: 0)], dur: 600, ease: Ease.out, delay: 120),
      _fadeUp('sf-tag', 420, 320, 6),
    ],
  ),

  // 7 — Chip Stagger -----------------------------------------------------------
  SplashDef(
    id: 'med-chip-stagger',
    cat: 'medical',
    sub: 'doctorbook',
    name: 'Chip Stagger',
    line: 'The logo and name settle, then four specialty chips rise one after another beneath them.',
    uses: const ['brand', 'tagline', 'mark', 'categories', 'colours'],
    args: const {
      'brand': 'Docnook',
      'tagline': 'The right doctor for it',
      'mark': 'monogram',
      'categories': ['GP', 'Skin', 'Kids', 'Video'],
      'bg': '#fbf7f1',
      'ink': '#232a30',
      'accent': '#2d6c8c',
      'homeBg': '#fefcf9',
      'homeInk': '#232a30',
    },
    build: (c) {
      final words = c.a.ownCategories.where((w) => w.isNotEmpty).take(4).toList();
      final art = Part(
        'cs-mark',
        child: SizedBox(width: 72, height: 72, child: c.mark(size: 72, color: c.accent)),
      );
      final chips = ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 0; i < words.length; i++)
              Part(
                'cs-chip$i',
                child: _chip(c, words[i], py: 10, px: 16, size: 15, fill: cmix(c.accent, .10, c.bg), border: cmix(c.accent, .28, transparent)),
              ),
          ],
        ),
      );
      return _col(c, art, pre: 'cs', size: 46, gap: 24, after: [const SizedBox(height: 26), chips]);
    },
    intro: (c) {
      final n = c.a.ownCategories.where((w) => w.isNotEmpty).take(4).length;
      return [_scaleIn('cs-mark', 0, 340, .9), for (var i = 0; i < n; i++) _fadeUp('cs-chip$i', 160 + i * 60, 320, 14), ..._nameIn('cs', 420)];
    },
  ),

  // ===================== PHARMACY & MEDS ======================================

  // 8 — Capsule Snap -----------------------------------------------------------
  SplashDef(
    id: 'med-capsule-snap',
    cat: 'medical',
    sub: 'pharmacy',
    name: 'Capsule Snap',
    line: 'Two capsule halves slide together and close with one small click, then the name is revealed beneath.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Pillnest',
      'tagline': 'Your pharmacy, close by',
      'mark': 'pill',
      'bg': '#ecf6f0',
      'ink': '#0f2a1c',
      'accent': '#1b8a50',
      'homeBg': '#f7fbf8',
      'homeInk': '#0f2a1c',
    },
    build: (c) {
      const rightR = BorderRadius.horizontal(right: Radius.circular(32));
      final pill = Transform.rotate(
        angle: -24 * math.pi / 180,
        child: SizedBox(
          width: 168,
          height: 64,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: 0,
                width: 84,
                height: 64,
                child: Part(
                  'cp-l',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(32)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [cmix(c.accent, .78, _white), c.accent],
                        stops: const [0, .45],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 84,
                top: 0,
                width: 84,
                height: 64,
                child: Part(
                  'cp-r',
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: _white, borderRadius: rightR),
                        ),
                      ),
                      Positioned.fill(
                        child: InsetShadow(color: cmix(c.accent, .40, transparent), spread: 3, radii: rightR),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      final art = Part(
        'cp-click',
        child: Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: pill),
      );
      return _col(c, art, pre: 'cp', size: 46, gap: 24);
    },
    intro: (c) => [
      Tk(
        'cp-l',
        const [Kf(o: 0, t: Tf(x: -58)), Kf(o: 1, t: Tf())],
        dur: 420,
        ease: Ease.out,
      ),
      Tk(
        'cp-r',
        const [Kf(o: 0, t: Tf(x: 58)), Kf(o: 1, t: Tf())],
        dur: 420,
        ease: Ease.out,
      ),
      // The click: one small press and release (≤ 1.05).
      Tk(
        'cp-click',
        const [Kf(t: Tf(s: 1), off: 0), Kf(t: Tf(s: 1.05), off: .35, ease: Ease.out), Kf(t: Tf(s: 1), off: 1)],
        dur: 300,
        ease: Ease.out,
        delay: 380,
      ),
      Tk(
        'cp-word',
        [Kf(o: 0, clip: ClipInset.pct(0, 0, 1, 0), t: const Tf(y: 10)), Kf(o: 1, clip: ClipInset.pct(-.1, 0, -.1, 0), t: const Tf())],
        dur: 380,
        ease: Ease.out,
        delay: 500,
      ),
      _fadeUp('cp-tag', 600, 300, 6),
    ],
  ),

  // 9 — Bag Seal ---------------------------------------------------------------
  SplashDef(
    id: 'med-bag-seal',
    cat: 'medical',
    sub: 'pharmacy',
    name: 'Bag Seal',
    line: 'A paper pharmacy bag outline draws, its top folds closed, and a small tag with the order state hangs from it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Refillo',
      'tagline': 'Prescriptions, packed and ready',
      'mark': 'pill',
      'sale': 'Refill ready',
      'bg': '#f5efe5',
      'ink': '#2a2117',
      'accent': '#2a7657',
      'homeBg': '#fbf8f3',
      'homeInk': '#2a2117',
    },
    build: (c) {
      final label = Part(
        'bs-label',
        origin: Alignment.topCenter,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(12)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 9,
                height: 9,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _white, width: 2),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                c.a.sale ?? '',
                maxLines: 1,
                softWrap: false,
                style: SplashFonts.sans(size: 16, weight: FontWeight.w700, color: _white, height: 1),
              ),
            ],
          ),
        ),
      );
      final art = SizedBox(
        width: 200,
        height: 188,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Part.builder(
                'bs-body',
                builder: (_, v) => SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 200, 188),
                  draw: v.draw,
                  shapes: [SvgShape.path('M40 44H160L152 176H48Z', stroke: c.ink, width: 5)],
                ),
              ),
            ),
            Positioned(
              left: 36,
              top: 18,
              width: 128,
              height: 28,
              child: Part(
                'bs-fold',
                origin: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(6),
                      bottomLeft: Radius.circular(2),
                      bottomRight: Radius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 98,
              top: 46,
              width: 4,
              height: 40,
              child: Part.builder(
                'bs-line',
                builder: (_, v) => SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 4, 40),
                  draw: v.draw,
                  shapes: [SvgShape.path('M2 0V40', stroke: c.ink.withValues(alpha: c.ink.a * .55), width: 2)],
                ),
              ),
            ),
            // left 0, right 0, top 84, justify-items centre: the label centred
            // on the art (allowed to grow past its 200 px either side).
            Positioned(
              left: -200,
              right: -200,
              top: 84,
              child: Align(alignment: Alignment.topCenter, child: label),
            ),
          ],
        ),
      );
      return _col(c, art, pre: 'bs', size: 46, gap: 26);
    },
    intro: (c) => [
      _draw('bs-body', 0, 420, Ease.inOut),
      Tk(
        'bs-fold',
        const [Kf(o: 0, t: Tf(persp: 600, rotX: -110)), Kf(o: 1, t: Tf(persp: 600, rotX: 0))],
        dur: 380,
        ease: Ease.out,
        delay: 260,
      ),
      _draw('bs-line', 420, 180, Ease.out),
      Tk(
        'bs-label',
        const [Kf(o: 0, t: Tf(y: -10, rot: -6)), Kf(o: 1, t: Tf())],
        spring: Spring.soft,
        delay: 480,
      ),
      ..._nameIn('bs', 560),
    ],
  ),

  // 10 — Pad Reveal ------------------------------------------------------------
  SplashDef(
    id: 'med-pad-reveal',
    cat: 'medical',
    sub: 'pharmacy',
    name: 'Pad Reveal',
    line: 'A prescription pad is unmasked from top to bottom, then the name writes on beneath it from left to right.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Padmark',
      'tagline': 'Prescriptions, simply sent',
      'mark': 'pill',
      'bg': '#e6eff5',
      'ink': '#0f2a3d',
      'accent': '#2a6f9e',
      'homeBg': '#f6f9fb',
      'homeInk': '#0f2a3d',
    },
    build: (c) {
      final lineColor = cmix(c.ink, .12, _white);
      Widget line(double y, double w) => Positioned(
        left: 24,
        top: y,
        width: w,
        height: 6,
        child: DecoratedBox(
          decoration: BoxDecoration(color: lineColor, borderRadius: BorderRadius.circular(3)),
        ),
      );
      // The pad's box-shadow is never seen: its clip-path (filled both ways)
      // clips everything outside the box.
      final art = Part(
        'pr-pad',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            width: 168,
            height: 196,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Positioned.fill(child: ColoredBox(color: _white)),
                Positioned(left: 0, right: 0, top: 0, height: 40, child: ColoredBox(color: c.accent)),
                for (final x in const [44.0, 74.0, 104.0])
                  Positioned(
                    left: x,
                    top: -6,
                    width: 18,
                    height: 18,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle),
                    ),
                  ),
                Positioned(
                  left: 22,
                  top: 58,
                  child: SizedBox(width: 36, height: 36, child: c.mark(size: 36, color: c.accent)),
                ),
                line(112, 120),
                line(132, 96),
                line(152, 108),
                line(172, 60),
              ],
            ),
          ),
        ),
      );
      return _col(c, art, pre: 'pr', size: 46, gap: 28);
    },
    intro: (c) => [
      Tk(
        'pr-pad',
        [Kf(clip: ClipInset.pct(0, 0, 1, 0, radius: 18), o: 0), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 18), o: 1)],
        dur: 520,
        ease: Ease.inOut,
      ),
      Tk(
        'pr-word',
        [Kf(clip: ClipInset.pct(-.1, 1, -.1, 0)), Kf(clip: ClipInset.pct(-.1, 0, -.1, 0))],
        dur: 440,
        ease: Ease.inOut,
        delay: 380,
      ),
      _fadeUp('pr-tag', 680, 300, 6),
    ],
  ),
];
