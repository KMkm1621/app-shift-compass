// Ai assistant splashes E (variants/ast-e.js) — meeting notes and AI agents.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// AI assistants are calm and trustworthy, not "superintelligence": abstract
// bars, dots, lines and cards in the args colours; no faces, no sparkles, no
// typed answers — the only words besides the name are the app's own
// `categories`.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the ast-e.js helpers) ---------------------------------------

/// ast-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// ast-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// ast-e.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// ast-e.js `blink`: appears, holds, leaves — one opacity track.
Tk _blink(String part, num delay, int dur, [double a = .12, double b = .86]) => Tk(
    part,
    [
      const Kf(o: 0, off: 0, ease: Ease.out),
      Kf(o: 1, off: a),
      Kf(o: 1, off: b, ease: Ease.exit),
      const Kf(o: 0, off: 1),
    ],
    dur: dur,
    ease: Ease.linear,
    delay: delay);

TextStyle _word(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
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

Widget _box(double w, double h, Color color, [BorderRadius? r]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _disc(double size, Color color, {List<BoxShadow>? shadow}) =>
    SizedBox(width: size, height: size, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow)));

/// An SVG drawn 1:1 into a [w] × [h] box (viewBox = the box), overflow visible.
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(shapes: shapes, viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw);

Widget _at(double x, double y, Widget child, {double? w, double? h}) => Positioned(left: x, top: y, width: w, height: h, child: child);

final List<SplashDef> assistantE = [
  // ===================== MEETING NOTES ========================================

  // 1 — Line Highlight ---------------------------------------------------------
  SplashDef(
    id: 'ast-line-highlight',
    cat: 'assistant',
    sub: 'meetingai',
    name: 'Line Highlight',
    line: 'Three grey note lines write in, then a band in the accent wipes across the middle one, like a highlighter.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Minuteline', 'tagline': 'The part that mattered', 'mark': 'chat', 'bg': '#fbf7ef', 'ink': '#1f2430', 'accent': '#f2b84b', 'homeBg': '#fffdf8', 'homeInk': '#1f2430'},
    build: (c) {
      final bar = hexMix(c.bg, c.ink, .2), lit = hexMix(c.bg, c.ink, .5);
      final rows = [(196.0, bar), (164.0, lit), (180.0, bar)];
      final art = SizedBox(
        width: 220,
        height: 116,
        child: Stack(clipBehavior: Clip.none, children: [
          _at(12, 39, Part('lh-band', child: _box(196, 30, hexMix(c.bg, c.accent, .8), BorderRadius.circular(7)))),
          for (var i = 0; i < 3; i++) ...[
            _at(0, i * 40 + 13, Part('lh-dot$i', child: _disc(10, rows[i].$2))),
            _at(22, i * 40 + 13, Part('lh-bar$i', child: _box(rows[i].$1, 10, rows[i].$2, BorderRadius.circular(5)))),
          ],
        ]),
      );
      return _col(c, art, pre: 'lh', size: 48, gap: 34);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Moves.scaleIn('lh-dot$i', i * 70, from: .5, dur: 240),
      for (var i = 0; i < 3; i++)
        Tk('lh-bar$i', const [
          Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 5)),
          Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 5)),
        ], dur: 380, ease: Ease.out, delay: 40 + i * 70),
      // The highlighter pass: one even sweep, left to right.
      Tk('lh-band', const [
        Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 7)),
        Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 7)),
      ], dur: 420, ease: Ease.inOut, delay: 300),
      ..._nameIn('lh', 500),
    ],
  ),

  // 2 — Calendar Fold ----------------------------------------------------------
  SplashDef(
    id: 'ast-calendar-fold',
    cat: 'assistant',
    sub: 'meetingai',
    name: 'Calendar Fold',
    line: 'A calendar square flips over on its top edge and lands as a lined notepad: the meeting becomes notes.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Agendo', 'tagline': 'From invite to notes', 'mark': 'monogram', 'bg': '#13233a', 'ink': '#eef3fa', 'accent': '#ff8a65', 'homeBg': '#f4f7fb', 'homeInk': '#13233a'},
    build: (c) {
      final card = hexMix(c.bg, c.ink, .1), faint = hexMix(c.bg, c.ink, .32);
      // `border-radius: 22px; overflow: hidden` round each face.
      Widget face(List<Widget> inner) => ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(width: 132, height: 132, child: ColoredBox(color: card, child: Stack(clipBehavior: Clip.none, children: inner))),
          );
      final front = face([
        Positioned(left: 0, top: 0, right: 0, height: 38, child: ColoredBox(color: c.accent)),
        for (var i = 0; i < 12; i++)
          _at(
            22 + (i % 4) * 26,
            58 + (i ~/ 4) * 22,
            // `border-radius: 3%` (0.3 px) on the one picked day, 50 % on the rest.
            i == 6 ? _box(10, 10, c.accent, BorderRadius.circular(.3)) : _disc(10, faint),
          ),
      ]);
      final backFace = face([
        Positioned(left: 18, top: 14, bottom: 14, width: 2, child: Opacity(opacity: .8, child: ColoredBox(color: c.accent))),
        for (var i = 0; i < 4; i++) _at(30, 44 + i * 20.0, _box(const [78.0, 64.0, 72.0, 44.0][i], 7, faint, BorderRadius.circular(4))),
      ]);
      // The far face is already turned `rotateX(180deg)` (backface-visibility: hidden).
      final back = Transform(alignment: Alignment.center, transform: Matrix4.rotationX(math.pi), child: backFace);
      final art = Part('cf-in',
          child: SizedBox(
            width: 132,
            height: 140,
            child: Stack(clipBehavior: Clip.none, children: [
              _at(0, 8, Part.builder('cf-flip', builder: (_, v) => Backface(t: v.t, back: back, child: front)), w: 132, h: 132),
              _at(34, 0, _box(10, 20, c.ink, BorderRadius.circular(5))),
              _at(88, 0, _box(10, 20, c.ink, BorderRadius.circular(5))),
            ]),
          ));
      return _col(c, art, pre: 'cf', font: 'sans', size: 48, gap: 32);
    },
    intro: (c) => [
      _fadeUp('cf-in', 0, 300, 10),
      // Over the top edge, once: the calendar face turns away, the notepad lands.
      Tk('cf-flip', const [Kf(t: Tf(persp: 700, rotX: 0)), Kf(t: Tf(persp: 700, rotX: -180))], dur: 520, ease: Ease.inOut, delay: 240),
      ..._nameIn('cf', 520),
    ],
  ),

  // ===================== AI AGENTS ============================================

  // 3 — Task Ticks -------------------------------------------------------------
  SplashDef(
    id: 'ast-task-ticks',
    cat: 'assistant',
    sub: 'aiagent',
    name: 'Task Ticks',
    line: 'Three checklist rows appear and their boxes tick one after another; each row is one of the app\'s tasks.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Doneby',
      'tagline': 'Off your list by noon',
      'mark': 'check',
      'bg': '#f1f5ee',
      'ink': '#18261d',
      'accent': '#2f8f5b',
      'homeBg': '#fafcf8',
      'homeInk': '#18261d',
      'categories': ['Inbox', 'Invoices', 'Errands'],
    },
    build: (c) {
      final ws = c.a.wordsFill(3, const ['Inbox', 'Invoices', 'Errands']);
      final outline = hexMix(c.bg, c.ink, .32);
      final text = SplashFonts.sans(size: 19, weight: FontWeight.w600, height: 1.2, color: c.ink);
      Widget row(int i) => Part('tt-row$i',
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: _svg(28, 28, [SvgShape.rect(1.5, 1.5, 25, 25, rx: 7, stroke: outline, width: 2.5, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
                // transform-origin: 14px 14px (the box's centre).
                Positioned.fill(child: Part('tt-fill$i', child: _svg(28, 28, [SvgShape.rect(0, 0, 28, 28, rx: 8, fill: c.accent)]))),
                Positioned.fill(
                  child: Part.builder('tt-check$i', builder: (_, v) => _svg(28, 28, [SvgShape.path('M8 14.5l4.2 4.2L20 10', stroke: c.bg, width: 3)], draw: v.draw)),
                ),
              ]),
            ),
            const SizedBox(width: 14),
            Line(ws[i], text),
          ]));
      // `display: grid; gap: 14px; justify-items: start; width: max-content`.
      final art = Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < 3; i++) ...[if (i > 0) const SizedBox(height: 14), row(i)],
      ]);
      return _col(c, art, pre: 'tt', font: 'grotesk', size: 48, gap: 36);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) _fadeUp('tt-row$i', i * 70, 280, 8),
      for (var i = 0; i < 3; i++) Moves.scaleIn('tt-fill$i', 200 + i * 130, from: .6, dur: 240),
      for (var i = 0; i < 3; i++) Moves.draw('tt-check$i', 250 + i * 130, 220, Ease.out),
      ..._nameIn('tt', 520),
    ],
  ),

  // 4 — Node Relay -------------------------------------------------------------
  SplashDef(
    id: 'ast-node-relay',
    cat: 'assistant',
    sub: 'aiagent',
    name: 'Node Relay',
    line: 'Three nodes join with a zig-zag line drawn in order; a pulse runs along it, lighting each node, down to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Relaywise', 'tagline': 'Hand it off, see it through', 'mark': 'knot', 'bg': '#17131f', 'ink': '#f3eefa', 'accent': '#c59cff', 'homeBg': '#f8f6fb', 'homeInk': '#17131f'},
    build: (c) {
      final node = hexMix(c.bg, c.ink, .45), halo = hexMix(c.bg, c.accent, .28);
      final art = SizedBox(
        width: 220,
        height: 206,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('nr-line',
                builder: (_, v) => _svg(220, 206, [SvgShape.path('M40 24L180 64L40 104L110 140', stroke: hexMix(c.bg, c.ink, .3), width: 3)], draw: v.draw)),
          ),
          for (var i = 0; i < _nrP.length; i++)
            _at(
              _nrP[i].$1 - 10,
              _nrP[i].$2 - 10,
              Part('nr-n$i',
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(child: _disc(20, node)),
                      Positioned.fill(child: Part('nr-lit$i', child: _disc(20, c.accent, shadow: [BoxShadow(color: halo, spreadRadius: 5)]))),
                    ]),
                  )),
            ),
          _at(-6, -6, Part('nr-pw', child: Part('nr-p', child: _disc(12, c.accent)))),
          _at(78, 142, Part('nr-mark', child: c.mark(size: 64, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'nr', size: 48, gap: 28);
    },
    intro: (c) {
      // The pulse at constant speed along the three segments (146, 146, 79 px).
      const pts = [(40.0, 24.0, 0.0), (180.0, 64.0, .393), (40.0, 104.0, .787), (110.0, 140.0, 1.0)];
      const pulse = 260, run = 360;
      return [
        for (var i = 0; i < 3; i++) Moves.scaleIn('nr-n$i', i * 60, from: .5, dur: 240),
        Moves.draw('nr-line', 100, 380, Ease.inOut),
        Tk('nr-p', [for (final (x, y, o) in pts) Kf(t: Tf(x: x, y: y), off: o)], dur: run, ease: Ease.linear, delay: pulse),
        _blink('nr-pw', pulse, run, .08, .85),
        // Delays 260, 401.48, 543.32 ms (computed, as the HTML).
        for (var i = 0; i < 3; i++) _fadeIn('nr-lit$i', pulse + pts[i].$3 * run, 180),
        Moves.scaleIn('nr-mark', 580, from: .85, dur: 300),
        ..._nameIn('nr', 560),
      ];
    },
  ),

  // 5 — Baton Handoff ----------------------------------------------------------
  SplashDef(
    id: 'ast-baton-handoff',
    cat: 'assistant',
    sub: 'aiagent',
    name: 'Baton Handoff',
    line: 'A dot carries a line along an L-shaped track, turns the corner and hands off to the logo, which takes over as the track fades.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Handoffy', 'tagline': 'You start it, it finishes', 'mark': 'monogram', 'bg': '#fff4ec', 'ink': '#2b1a12', 'accent': '#d94e26', 'homeBg': '#fffaf6', 'homeInk': '#2b1a12'},
    build: (c) {
      const d = 'M30 22H110V92';
      final art = SizedBox(
        width: 220,
        height: 166,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('bh-track', child: _svg(220, 166, [SvgShape.path(d, stroke: hexMix(c.bg, c.ink, .14), width: 6)]))),
          Positioned.fill(
            child: Part.builder('bh-trail',
                builder: (_, v) => _svg(220, 166, [SvgShape.path(d, stroke: c.accent, width: 6, dash: Moves.lineDash, dashOffset: v.v ?? 1.02, pathLength: 1)])),
          ),
          // The wrapper scales about its own box (30, 22); the dot moves inside it.
          _at(21, 13, Part('bh-dw', child: Part('bh-dot', child: _disc(18, c.accent))), w: 18, h: 18),
          _at(76, 98, Part('bh-mark', child: c.mark(size: 68, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'bh', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) {
      // 80 px across, 70 px down: the corner at 53 % of the run.
      const run = 460, at = 140;
      return [
        // The track shows, carries the run, and leaves once the mark has
        // taken over (one track per property): the end frame is centred.
        Tk('bh-track', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .27),
          Kf(o: 1, off: .7, ease: Ease.out),
          Kf(o: 0, off: 1),
        ], dur: 880, ease: Ease.linear),
        Tk('bh-trail', const [
          Kf(o: 1, off: 0),
          Kf(o: 1, off: .7, ease: Ease.out),
          Kf(o: 0, off: 1),
        ], dur: 880, ease: Ease.linear),
        Tk('bh-dot', const [
          Kf(t: Tf(), off: 0),
          Kf(t: Tf(x: 80), off: .533),
          Kf(t: Tf(x: 80, y: 70), off: 1),
        ], dur: run, ease: Ease.inOut, delay: at),
        Moves.dashMove('bh-trail', 1.02, 0, at, run, Ease.inOut),
        // The dot shows from the start, then gives itself up into the mark.
        Tk('bh-dw', const [
          Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .2),
          Kf(o: 1, t: Tf(s: 1), off: .86, ease: Ease.exit),
          Kf(o: 0, t: Tf(s: .5), off: 1),
        ], dur: 620, ease: Ease.linear, delay: 20),
        Tk('bh-mark', const [Kf(o: 0, t: Tf(y: -8, s: .88)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 560),
        ..._nameIn('bh', 560),
      ];
    },
  ),

  // 6 — Step Chips -------------------------------------------------------------
  SplashDef(
    id: 'ast-step-chips',
    cat: 'assistant',
    sub: 'aiagent',
    name: 'Step Chips',
    line: 'Three step chips slide in; a highlight passes from the first to the last and stays on it.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Stepwell',
      'tagline': 'Every step, taken care of',
      'mark': 'check',
      'bg': '#0f1f1c',
      'ink': '#eaf5f1',
      'accent': '#5fe0b4',
      'homeBg': '#f3f9f7',
      'homeInk': '#0f1f1c',
      'categories': ['Plan', 'Do', 'Done'],
    },
    build: (c) {
      final ws = c.a.wordsFill(3, const ['Plan', 'Do', 'Done']);
      final ring = hexMix(c.bg, c.ink, .3);
      final text = SplashFonts.sans(size: 16, weight: FontWeight.w600, height: 1, color: c.ink);
      // padding 12.5 19.5 round a 16 px line: 41 px tall, a full pill (radius 20.5).
      Widget chip(int i) => Part('st-chip$i',
          child: Stack(children: [
            Positioned.fill(child: InsetShadow(color: ring, spread: 1.5, radius: 20.5)),
            Positioned.fill(child: Part('st-hl$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(20.5))))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 19.5, vertical: 12.5),
              child: Part.builder('st-t$i', builder: (_, v) => Line(ws[i], text.copyWith(color: v.color ?? c.ink))),
            ),
          ]));
      final art = Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 3; i++) ...[if (i > 0) const SizedBox(width: 10), chip(i)],
      ]);
      return _col(c, art, pre: 'st', font: 'grotesk', size: 48, gap: 40);
    },
    intro: (c) {
      final ink = c.ink, bg = c.bg;
      Tk passO(String part, num delay) => Tk(part, const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: 1, off: .35),
            Kf(o: 1, off: .6, ease: Ease.out),
            Kf(o: 0, off: 1),
          ], dur: 340, ease: Ease.linear, delay: delay);
      Tk passC(String part, num delay) => Tk(part, [
            Kf(color: ink, off: 0, ease: Ease.out),
            Kf(color: bg, off: .35),
            Kf(color: bg, off: .6, ease: Ease.out),
            Kf(color: ink, off: 1),
          ], dur: 340, ease: Ease.linear, delay: delay);
      return [
        for (var i = 0; i < 3; i++) Tk('st-chip$i', const [Kf(o: 0, t: Tf(x: -14)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: i * 80),
        passO('st-hl0', 200), passC('st-t0', 200),
        passO('st-hl1', 370), passC('st-t1', 370),
        // The last one keeps it.
        Tk('st-hl2', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 540),
        Tk('st-t2', [Kf(color: ink), Kf(color: bg)], dur: 220, ease: Ease.out, delay: 540),
        ..._nameIn('st', 540),
      ];
    },
  ),

  // 7 — Pocket Card ------------------------------------------------------------
  SplashDef(
    id: 'ast-pocket-card',
    cat: 'assistant',
    sub: 'aiagent',
    name: 'Pocket Card',
    line: 'One rounded card slides up into place and two more settle in behind it, a small stack of jobs in hand.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pocketly', 'tagline': 'Errands, quietly handled', 'mark': 'check', 'bg': '#eef1fb', 'ink': '#1a1f3a', 'accent': '#4b5bdc', 'homeBg': '#f8f9fe', 'homeInk': '#1a1f3a'},
    build: (c) {
      final r20 = BorderRadius.circular(20);
      Widget card(String cls, double x, double y, double w, Color fill, [List<Widget> inner = const []]) => _at(
            x,
            y,
            Part(cls,
                child: SizedBox(
                  width: w,
                  height: 104,
                  child: DecoratedBox(decoration: BoxDecoration(color: fill, borderRadius: r20), child: Stack(clipBehavior: Clip.none, children: inner)),
                )),
          );
      final soft = hexMix(c.accent, c.bg, .55);
      final face = [
        _at(18, 18, c.mark(size: 40, color: c.bg)),
        _at(72, 24, _box(86, 9, soft, BorderRadius.circular(5))),
        _at(72, 44, _box(58, 9, soft, BorderRadius.circular(5))),
        _at(18, 76, _box(140, 8, hexMix(c.accent, c.bg, .3), BorderRadius.circular(4))),
      ];
      final art = SizedBox(
        width: 220,
        height: 148,
        child: Stack(clipBehavior: Clip.none, children: [
          card('pk-b2', 40, 20, 140, hexMix(c.bg, c.accent, .16)),
          card('pk-b1', 30, 32, 160, hexMix(c.bg, c.accent, .34)),
          card('pk-f', 20, 44, 180, c.accent, face),
        ]),
      );
      return _col(c, art, pre: 'pk', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeUp('pk-f', 0, 460, 56),
      // The stack rises out from behind it, the farther card a beat later.
      _fadeUp('pk-b1', 250, 360, 12),
      _fadeUp('pk-b2', 330, 380, 24),
      ..._nameIn('pk', 500),
    ],
  ),

  // 8 — Loop Close -------------------------------------------------------------
  SplashDef(
    id: 'ast-loop-close',
    cat: 'assistant',
    sub: 'aiagent',
    name: 'Loop Close',
    line: 'An open circle draws most of the way round, pauses, then closes into a full ring with the logo inside: done for you.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Loopdone', 'tagline': 'Consider it closed', 'mark': 'monogram', 'bg': '#1c1a17', 'ink': '#f6f1e7', 'accent': '#f4c34d', 'homeBg': '#faf8f3', 'homeInk': '#1c1a17'},
    build: (c) {
      final art = Part('lc-turn',
          child: SizedBox(
            width: 148,
            height: 148,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part.builder('lc-ring',
                    builder: (_, v) => _svg(148, 148, [
                          SvgShape.circle(74, 74, 66, stroke: c.accent, width: 8, start: -90, dash: Moves.lineDash, dashOffset: v.v ?? 1.02, pathLength: 1),
                        ])),
              ),
              _at(42, 42, Part('lc-mark', child: c.mark(size: 64, color: c.ink))),
            ]),
          ));
      return _col(c, art, pre: 'lc', size: 50, gap: 30);
    },
    intro: (c) => [
      Tk('lc-turn', const [Kf(t: Tf(rot: -40)), Kf(t: Tf(rot: 0))], dur: 700, ease: Ease.out),
      // Draw to 78 %, a short hold, then the gap closes.
      Tk('lc-ring', const [
        Kf(v: 1.02, off: 0, ease: Ease.out),
        Kf(v: .22, off: .46),
        Kf(v: .22, off: .56, ease: Ease.inOut),
        Kf(v: 0, off: 1),
      ], dur: 680, ease: Ease.linear),
      Moves.scaleIn('lc-mark', 560, from: .88, dur: 300),
      ..._nameIn('lc', 560),
    ],
  ),

  // 9 — Grid Fill --------------------------------------------------------------
  SplashDef(
    id: 'ast-grid-fill',
    cat: 'assistant',
    sub: 'aiagent',
    name: 'Grid Fill',
    line: 'A 3×3 grid of empty squares fills cell by cell, corner to corner, as each job gets done.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Gridwise', 'tagline': 'Nine jobs, zero fuss', 'mark': 'monogram', 'bg': '#f7f3fa', 'ink': '#26183a', 'accent': '#7c3aed', 'homeBg': '#fcfafd', 'homeInk': '#26183a'},
    build: (c) {
      const s0 = 38.0, g = 9.0;
      final edge = hexMix(c.bg, c.ink, .16);
      final art = Part('gf-grid',
          child: SizedBox(
            width: 3 * s0 + 2 * g,
            height: 3 * s0 + 2 * g,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 9; i++)
                _at(
                  (i % 3) * (s0 + g),
                  (i ~/ 3) * (s0 + g),
                  w: s0,
                  h: s0,
                  Stack(children: [
                    Positioned.fill(child: InsetShadow(color: edge, spread: 2, radius: 11)),
                    Positioned.fill(child: Part('gf-f$i', child: _box(s0, s0, c.accent, BorderRadius.circular(11)))),
                  ]),
                ),
            ]),
          ));
      return _col(c, art, pre: 'gf', font: 'sans', size: 48, gap: 34);
    },
    intro: (c) => [
      _fadeIn('gf-grid', 0, 240),
      // Diagonal order: top-left first, bottom-right last.
      for (var i = 0; i < 9; i++) Moves.scaleIn('gf-f$i', 120 + ((i ~/ 3) + i % 3) * 70 + (i ~/ 3) * 16, from: .6, dur: 260),
      ..._nameIn('gf', 500),
    ],
  ),

  // 10 — Cursor Pilot ----------------------------------------------------------
  SplashDef(
    id: 'ast-cursor-pilot',
    cat: 'assistant',
    sub: 'aiagent',
    name: 'Cursor Pilot',
    line: 'An arrow cursor glides in from the lower left and taps the logo tile, which dips and springs back.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pilotly', 'tagline': 'Clicks it for you', 'mark': 'monogram', 'bg': '#e9f4f7', 'ink': '#0f2a33', 'accent': '#0f7f99', 'homeBg': '#f6fbfc', 'homeInk': '#0f2a33'},
    build: (c) {
      final tile = Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: _box(96, 96, c.accent, BorderRadius.circular(28))),
        // `display: grid; place-items: center`: the 56 px mark at (20, 20).
        _at(20, 20, c.mark(size: 56, color: c.bg)),
      ]);
      final cursor = _svg(26, 34, [
        SvgShape.path('M2 2v26l7-6.5 4.6 10 4.4-2-4.6-9.8H23z', fill: c.ink, stroke: c.bg, width: 2, cap: StrokeCap.butt, join: StrokeJoin.round),
      ]);
      final art = SizedBox(
        width: 200,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          _at(52, 14, Part('cp-in', child: Part('cp-tile', child: tile)), w: 96, h: 96),
          _at(
            124,
            84,
            w: 26,
            h: 34,
            // transform-origin: 2px 2px (the arrow's tip).
            Part('cp-cw', child: Part('cp-cur', child: Part('cp-tap', origin: const Alignment(2 / 26 * 2 - 1, 2 / 34 * 2 - 1), child: cursor))),
          ),
        ]),
      );
      return _col(c, art, pre: 'cp', font: 'grotesk', size: 48, gap: 26);
    },
    intro: (c) {
      const tap = 560;
      return [
        Moves.scaleIn('cp-in', 0, from: .9, dur: 320),
        _fadeIn('cp-cw', 60, 200),
        // A steady glide (a gentle ease-out, so the pass reads before it settles).
        Tk('cp-cur', const [Kf(t: Tf(x: -140, y: 56)), Kf(t: Tf())], dur: 500, ease: Ease.cb(.3, .55, .3, 1), delay: 40),
        // The tap: cursor presses, the tile dips, both come back.
        Tk('cp-tap', const [
          Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(t: Tf(s: .84), off: .4, ease: Ease.out),
          Kf(t: Tf(s: 1), off: 1),
        ], dur: 280, ease: Ease.linear, delay: tap),
        Tk('cp-tile', const [
          Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(t: Tf(s: .93), off: .35, ease: Ease.out),
          Kf(t: Tf(s: 1), off: 1),
        ], dur: 340, ease: Ease.linear, delay: tap + 20),
        ..._nameIn('cp', 560),
      ];
    },
  ),
];

/// Node Relay's three nodes (centres in the 220 × 206 box).
const List<(double, double)> _nrP = [(40, 24), (180, 64), (40, 104)];
