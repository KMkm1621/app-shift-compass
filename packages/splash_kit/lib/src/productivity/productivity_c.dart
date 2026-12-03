// Productivity splashes C (variants/prd-c.js) — docs, project management, AI.
// Speed and calm: 600–850 ms intros, ease-out curves, no bounce. Frame 0 is
// the background only; the name lands last and holds still.
import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the prd-c.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// prd-c.js `fadeUp` (default 320 ms, dy 10), `fadeIn` (300), `blurIn` (360, dy 10), `draw`.
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 10]) => Moves.blurIn(part, delay, dur, dy);
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// prd-c.js `growX`: scaleX 0 → 1 (default 360 ms, ease-out); the parts
/// carry `transform-origin: 0 50%`.
Tk _growX(String part, num delay, [int dur = 360, Curve ease = Ease.out]) => Moves.growX(part, delay, dur, ease);

/// A plain rounded box.
Widget _box(double w, double h, Color col, [double r = 0]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(r))));

/// `.sp-center > .sp-col` (gap 0): [kids] stacked and centred.
Widget _col(List<Widget> kids) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: kids));

/// The name (`margin-top: [mt]`) over the tagline (`margin-top: [tagMt]`).
List<Widget> _name(SplashCtx c, String pre, TextStyle word, double mt, [double tagMt = 10]) => [
      SizedBox(height: mt),
      Part('$pre-word', child: Line(c.a.brand, word)),
      SizedBox(height: tagMt),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ];

/// CSS `box-shadow: a, b` (a on top) as Flutter's list (first at the bottom).
List<BoxShadow> _shadows(List<BoxShadow> css) => css.reversed.toList();

/// `.tl-bar` / `.mc-ln` etc.: one left-anchored bar part.
Widget _bar(String part, double w, double h, Color col, double r) => Part(part, origin: Alignment.centerLeft, child: _box(w, h, col, r));

/// A face turned `rotateY(180deg)` inside a panel that turns: drawn as it
/// reads once the panel has turned over (pre-mirrored, so the panel's own
/// ±180° turns it back).
Widget _farFace(Widget face) => Transform.flip(flipX: true, child: face);

// prd-ring-done: four quarter arcs (r 58, 10° to 80° of each quarter from 12 o'clock).
const _rdArcs = ['M78.07 10.88A58 58 0 0 1 125.12 57.93', 'M125.12 78.07A58 58 0 0 1 78.07 125.12', 'M57.93 125.12A58 58 0 0 1 10.88 78.07', 'M10.88 57.93A58 58 0 0 1 57.93 10.88'];

final List<SplashDef> productivityC = [
  // ===================== DOCS =================================================

  // 1 — Text lines --------------------------------------------------------------
  SplashDef(
    id: 'prd-text-lines',
    cat: 'productivity',
    sub: 'docs',
    name: 'Text lines',
    line: 'Four text lines grow left to right like a fresh page; the bold title line wipes into the name and the next line into the tagline.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Paperline', 'tagline': 'Write it down, together', 'bg': '#fcfcfa', 'ink': '#1a1c21', 'accent': '#3b6cf0', 'mark': 'book'},
    build: (c) {
      final soft = cmix(c.ink, .14, transparent);
      // The HTML measures the name and the tagline (getBoundingClientRect,
      // rounded) and sizes the two top bars to them: the same numbers here.
      var w0 = 220.0, w1 = 200.0;
      final m0 = jsRound(SplashFonts.measure(c.a.brand, face: SplashFace.sans, size: 50, weight: FontWeight.w700, ls: -.03)) + 4.0;
      final m1 = jsRound(SplashFonts.measure(c.a.tagline, face: SplashFace.sans, size: 15, weight: FontWeight.w400)).toDouble();
      if (m0 > 20) w0 = m0;
      if (m1 > 20) w1 = m1;
      Widget row(double h, List<Widget> kids) => SizedBox(width: 300, height: h, child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: kids));
      return _col([
        row(58, [
          _bar('tl-b0', w0, 26, c.ink, 7),
          Part('tl-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 50))),
        ]),
        const SizedBox(height: 8),
        row(24, [
          _bar('tl-b1', w1, 10, cmix(c.ink, .26, transparent), 5),
          Part('tl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
        const SizedBox(height: 22),
        row(10, [_bar('tl-b2', 236, 10, soft, 5)]),
        const SizedBox(height: 12),
        row(10, [_bar('tl-b3', 164, 10, soft, 5)]),
      ]);
    },
    intro: (c) {
      Tk wipeIn(String p, num delay, int dur) =>
          Tk(p, [Kf(clip: ClipInset.pct(-.2, 1, -.2, 0)), Kf(clip: ClipInset.pct(-.2, 0, -.2, 0))], dur: dur, ease: Ease.inOut, delay: delay);
      Tk wipeOut(String p, num delay, int dur) =>
          Tk(p, [Kf(clip: ClipInset.pct(0, 0, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 1))], dur: dur, ease: Ease.inOut, delay: delay);
      return [
        for (var i = 0; i < 4; i++) _growX('tl-b$i', i * 50, 340),
        // The title bar turns into the name, the first body line into the tagline.
        wipeOut('tl-b0', 380, 360), wipeIn('tl-word', 380, 360), _fadeIn('tl-word', 380, 80),
        wipeOut('tl-b1', 500, 320), wipeIn('tl-tag', 500, 320), _fadeIn('tl-tag', 500, 80),
      ];
    },
  ),

  // 2 — Fold-out ------------------------------------------------------------------
  SplashDef(
    id: 'prd-fold-out',
    cat: 'productivity',
    sub: 'docs',
    name: 'Fold-out',
    line: 'A folded sheet rises, opens its left panel then its right, and the name settles under the open page.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Foldnote', 'tagline': 'Docs that open up', 'bg': '#eef1f6', 'ink': '#16202e', 'accent': '#e8613c', 'mark': 'book'},
    build: (c) {
      const paper = _white, back = Color(0xFFE3E8F0), sh = Color.fromRGBO(22, 32, 46, 1);
      final shadow = _shadows([cssShadow(0, 14, 30, sh.withValues(alpha: .12)), cssShadow(0, 1, 2, sh.withValues(alpha: .08))]);
      final lineCol = cmix(c.ink, .16, transparent);
      List<Widget> lines(List<double> ws, double y0) => [
            for (var i = 0; i < ws.length; i++) Positioned(left: 14, top: y0 + i * 14, child: _box(ws[i], 6, lineCol, 3)),
          ];
      Widget face(BorderRadius r, List<Widget> inner) =>
          DecoratedBox(decoration: BoxDecoration(color: paper, borderRadius: r, boxShadow: shadow), child: Stack(clipBehavior: Clip.none, children: inner));
      Widget backFace(BorderRadius r) => _farFace(DecoratedBox(decoration: BoxDecoration(color: back, borderRadius: r, boxShadow: shadow)));
      const left = BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12));
      const right = BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12));
      Widget panel(String name, Alignment origin, Widget front, Widget far) =>
          Part.builder(name, origin: origin, builder: (_, v) => Backface(t: v.t, back: far, child: front));
      return _col([
        Part('fo-sheet',
            child: Perspective(
              depth: 900,
              child: SizedBox(
                width: 240,
                height: 168,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 80,
                    top: 0,
                    width: 80,
                    height: 168,
                    child: face(BorderRadius.zero, [
                      Positioned(
                        left: 14,
                        top: 16,
                        width: 40,
                        height: 40,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: cmix(c.accent, .16, paper), borderRadius: BorderRadius.circular(10)),
                          child: Center(child: c.mark(size: 24, color: c.accent)),
                        ),
                      ),
                      ...lines(const [52, 44, 52, 30], 72),
                    ]),
                  ),
                  Positioned(
                    left: 160,
                    top: 0,
                    width: 80,
                    height: 168,
                    child: panel(
                      'fo-r',
                      Alignment.centerLeft,
                      face(right, [Positioned(left: 14, top: 16, child: _box(52, 46, cmix(c.accent, .7, paper), 8)), ...lines(const [52, 40, 52, 46], 76)]),
                      backFace(left),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    width: 80,
                    height: 168,
                    child: panel(
                      'fo-l',
                      Alignment.centerRight,
                      face(left, [Positioned(left: 14, top: 18, child: _box(46, 9, c.ink, 4)), ...lines(const [52, 52, 36, 52, 44], 42)]),
                      backFace(right),
                    ),
                  ),
                ]),
              ),
            )),
        ..._name(c, 'fo', SplashFonts.word(c.ink, size: 48), 34),
      ]);
    },
    intro: (c) => [
      _fadeUp('fo-sheet', 0, 340, 14),
      Tk('fo-l', const [Kf(t: Tf(rotY: 180)), Kf(t: Tf(rotY: 0))], dur: 440, ease: Ease.drawer, delay: 170),
      Tk('fo-r', const [Kf(t: Tf(rotY: -180)), Kf(t: Tf(rotY: 0))], dur: 440, ease: Ease.drawer, delay: 310),
      _fadeUp('fo-word', 520, 340),
      _fadeUp('fo-tag', 620, 300, 6),
    ],
  ),

  // 3 — Cursor select -------------------------------------------------------------
  SplashDef(
    id: 'prd-cursor-select',
    cat: 'productivity',
    sub: 'docs',
    name: 'Cursor select',
    line: 'A caret blinks once, a selection sweeps across a pale word with its handles, and the word turns into the inked brand name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Selecta', 'tagline': 'Words, beautifully organised', 'bg': '#f5f6fa', 'ink': '#151a2b', 'accent': '#3d63f2', 'mark': 'book'},
    build: (c) {
      Widget stem() => DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)));
      Widget dot() => DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle));
      Widget word(Color col) => Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: Line(c.a.brand, SplashFonts.word(col, size: 60)));
      return _col([
        Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 8,
            right: 8,
            top: 6,
            bottom: 6,
            child: Part('cs-hl',
                origin: Alignment.centerLeft,
                child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .18, transparent), borderRadius: BorderRadius.circular(5)))),
          ),
          Padding(padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10), child: Part('cs-pale', child: word(cmix(c.ink, .3, c.bg)))),
          Positioned(left: 10, top: 6, child: Part('cs-word', child: word(c.ink))),
          // The caret / left handle (left 7, top 6 → bottom 6; its dot 9 px above).
          Positioned(
            left: 7,
            top: 6,
            bottom: 6,
            width: 2.5,
            child: Part('cs-l',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: stem()),
                  Positioned(left: 1.25 - 5.5, top: -9, width: 11, height: 11, child: Part('cs-ld', child: dot())),
                ])),
          ),
          // The track (left 7, right 9.5) carries the right handle; it slides in from −100 %.
          Positioned(
            left: 7,
            right: 9.5,
            top: 0,
            bottom: 0,
            child: Part('cs-track',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    right: -2.5,
                    top: 6,
                    bottom: 6,
                    width: 2.5,
                    child: Part('cs-r',
                        child: Stack(clipBehavior: Clip.none, children: [
                          Positioned.fill(child: stem()),
                          Positioned(left: 1.25 - 5.5, bottom: -9, width: 11, height: 11, child: dot()),
                        ])),
                  ),
                ])),
          ),
        ]),
        const SizedBox(height: 18),
        Part('cs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) => [
      // The caret: on, one blink, on — then it becomes the left handle.
      Tk('cs-l', const [Kf(o: 0, off: 0), Kf(o: 1, off: .25), Kf(o: 1, off: .5), Kf(o: 0, off: .62), Kf(o: 0, off: .8), Kf(o: 1, off: 1)],
          dur: 400, ease: Ease.linear, delay: 20),
      Tk('cs-pale', const [Kf(o: 0), Kf(o: 1)], dur: 280, ease: Ease.out, delay: 60),
      _fadeIn('cs-ld', 420, 160),
      _growX('cs-hl', 430, 380, Ease.inOut),
      Tk('cs-track', const [Kf(t: Tf(xp: -1)), Kf(t: Tf())], dur: 380, ease: Ease.inOut, delay: 430),
      _fadeIn('cs-r', 430, 120),
      // The inked name is revealed exactly under the moving selection.
      Tk('cs-word', [Kf(clip: ClipInset.pct(-.1, 1, -.1, 0)), Kf(clip: ClipInset.pct(-.1, 0, -.1, 0))], dur: 380, ease: Ease.inOut, delay: 430),
      _fadeIn('cs-word', 430, 60),
      _fadeUp('cs-tag', 620, 300, 6),
    ],
  ),

  // 4 — Margin comment ------------------------------------------------------------
  SplashDef(
    id: 'prd-margin-comment',
    cat: 'productivity',
    sub: 'docs',
    name: 'Margin comment',
    line: 'A page draws its lines, one line is highlighted, a teammate’s comment bubble eases in beside it, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Redline', 'tagline': 'Review drafts as a team', 'bg': '#faf8f4', 'ink': '#1d1e22', 'accent': '#f0b429', 'mark': 'chat'},
    build: (c) {
      final soft = cmix(c.ink, .16, transparent);
      const sh = Color.fromRGBO(29, 30, 34, 1);
      Widget ln(int i, double w, double top, [Color? col, double h = 7]) => Positioned(left: 18, top: top, child: _bar('mc-ln$i', w, h, col ?? soft, 4));
      return _col([
        SizedBox(
          width: 300,
          height: 156,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 0,
              top: 0,
              width: 214,
              height: 156,
              child: Part('mc-page',
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: _shadows([cssShadow(0, 14, 34, sh.withValues(alpha: .10)), cssShadow(0, 0, 0, sh.withValues(alpha: .05), spread: 1)]),
                    ),
                    child: Stack(clipBehavior: Clip.none, children: [
                      ln(0, 96, 20, c.ink, 10),
                      Positioned(left: 12, top: 57, child: _bar('mc-hl', 166, 17, cmix(c.accent, .55, _white), 5)),
                      ln(1, 170, 44),
                      ln(2, 154, 62),
                      ln(3, 172, 80),
                      ln(4, 120, 98),
                      ln(5, 160, 124),
                    ]),
                  )),
            ),
            Positioned(
              left: 170,
              top: 36,
              width: 130,
              child: Part('mc-bubble',
                  origin: const Alignment(-1, .4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: _white,
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomRight: Radius.circular(16), bottomLeft: Radius.circular(6)),
                      boxShadow: _shadows([cssShadow(0, 12, 28, sh.withValues(alpha: .14)), cssShadow(0, 0, 0, sh.withValues(alpha: .05), spread: 1)]),
                    ),
                    child: Row(children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        // The ring is outside the photo; its transparent pixels show the bubble.
                        child: Stack(fit: StackFit.expand, children: [OuterShadow(shadows: [cssShadow(0, 0, 0, c.accent, spread: 2)], oval: true), ClipOval(child: c.avatar(1, 32))]),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                          _box(64, 6, cmix(c.ink, .55, transparent), 3),
                          const SizedBox(height: 6),
                          _box(44, 6, soft, 3),
                        ]),
                      ),
                    ]),
                  )),
            ),
          ]),
        ),
        ..._name(c, 'mc', SplashFonts.wordSans(c.ink, size: 48), 36),
      ]);
    },
    intro: (c) => [
      _fadeUp('mc-page', 0, 320, 12),
      for (var i = 0; i < 6; i++) _growX('mc-ln$i', 80 + i * 35, 300),
      _growX('mc-hl', 360, 300, Ease.inOut),
      Tk('mc-bubble', const [Kf(o: 0, t: Tf(x: -10, y: 6, s: .9)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 480),
      _fadeUp('mc-word', 560, 320),
      _fadeUp('mc-tag', 640, 300, 6),
    ],
  ),

  // ===================== PROJECT MANAGEMENT ===================================

  // 5 — Kanban slide --------------------------------------------------------------
  SplashDef(
    id: 'prd-kanban-slide',
    cat: 'productivity',
    sub: 'pm',
    name: 'Kanban slide',
    line: 'A board fills in; one card lifts and slides along its row across three columns, lands in Done and ticks; the name settles below.',
    uses: const ['brand', 'tagline', 'categories[3]', 'colours'],
    args: const {
      'brand': 'Swimlane',
      'tagline': 'Every task, moving forward',
      'bg': '#111318',
      'ink': '#f2f3f7',
      'accent': '#4fd18b',
      'mark': 'check',
      'categories': ['To do', 'Doing', 'Done'],
    },
    build: (c) {
      final lane = cmix(c.ink, .06, transparent), card = cmix(c.ink, .13, transparent);
      final cats = c.a.categories;
      var k = 0;
      Widget cardEl() => Part('kb-card${k++}', child: SizedBox(height: 28, child: DecoratedBox(decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(8)))));
      final move = Part('kb-move',
          child: SizedBox(
            height: 28,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: cmix(c.accent, .2, c.bg),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [cssShadow(0, 8, 18, const Color.fromRGBO(0, 0, 0, .35))],
              ),
              child: Stack(fit: StackFit.expand, children: [
                InsetShadow(color: c.accent, spread: 1.5, radius: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned.fill(child: Part('kb-dot', child: SvgPaint(shapes: [SvgShape.circle(8, 8, 8, fill: c.accent)], viewBox: const Rect.fromLTWH(0, 0, 16, 16)))),
                        Positioned.fill(
                          child: Part.builder('kb-tick',
                              builder: (_, v) => SvgPaint(
                                    shapes: [SvgShape.path('M4.6 8.2l2.2 2.2 4.4-4.6', stroke: c.bg, width: 2)],
                                    viewBox: const Rect.fromLTWH(0, 0, 16, 16),
                                    draw: v.draw,
                                  )),
                        ),
                      ]),
                    ),
                    const SizedBox(width: 7),
                    Expanded(child: _box(double.infinity, 5, cmix(c.ink, .55, transparent), 3)),
                  ]),
                ),
              ]),
            ),
          ));
      final lanes = [
        for (var i = 0; i < 3; i++)
          Part('kb-lane$i',
              child: Container(
                width: 90,
                height: 114,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 9),
                decoration: BoxDecoration(color: lane, borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Part('kb-h$i',
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(2, 2, 2, 4),
                        child: Text(i < cats.length ? cats[i] : '',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.clip,
                            style: SplashFonts.sans(size: 12, weight: FontWeight.w600, color: c.muted, height: 1)),
                      )),
                  const SizedBox(height: 8),
                  cardEl(),
                  if (i == 2) ...[const SizedBox(height: 8), move],
                ]),
              )),
      ];
      return _col([
        Row(mainAxisSize: MainAxisSize.min, children: [lanes[0], const SizedBox(width: 14), lanes[1], const SizedBox(width: 14), lanes[2]]),
        ..._name(c, 'kb', SplashFonts.wordSans(c.ink, size: 46), 34),
      ]);
    },
    intro: (c) {
      const step = 104.0; // one lane + gap
      return [
        for (var i = 0; i < 3; i++) _fadeIn('kb-lane$i', i * 40, 260),
        for (var i = 0; i < 3; i++) _fadeIn('kb-h$i', 60 + i * 40, 260),
        for (var i = 0; i < 3; i++) _fadeUp('kb-card$i', 80 + i * 30, 260, 6),
        // The card appears in the first lane's free row, lifts, slides along
        // that row through Doing, and sets down in Done.
        Tk('kb-move', const [
          Kf(o: 0, t: Tf(x: -2 * step, y: 6, s: 1), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(x: -2 * step, y: 0, s: 1), off: .2, ease: Ease.out),
          Kf(o: 1, t: Tf(x: -2 * step, y: -3, s: 1.04), off: .3, ease: Ease.inOut),
          Kf(o: 1, t: Tf(x: -step, y: -3, s: 1.04), off: .58, ease: Ease.inOut),
          Kf(o: 1, t: Tf(x: 0, y: -3, s: 1.04), off: .86, ease: Ease.out),
          Kf(o: 1, t: Tf(x: 0, y: 0, s: 1), off: 1),
        ], dur: 680, ease: Ease.linear, delay: 120),
        Tk('kb-dot', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 200, ease: Ease.out, delay: 700),
        _draw('kb-tick', 760, 200, Ease.out),
        _fadeUp('kb-word', 600, 320),
        _fadeUp('kb-tag', 680, 300, 6),
      ];
    },
  ),

  // 6 — Gantt bars ----------------------------------------------------------------
  SplashDef(
    id: 'prd-gantt-bars',
    cat: 'productivity',
    sub: 'pm',
    name: 'Gantt bars',
    line: 'Five timeline bars grow in a staircase cascade, a today line drops through them, a milestone diamond lands, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sequent', 'tagline': 'Projects, on schedule', 'bg': '#f4f3fb', 'ink': '#1b1745', 'accent': '#6b5cf0', 'mark': 'wave'},
    build: (c) {
      final soft = cmix(c.accent, .62, c.bg);
      final rows = [(0.0, 104.0, c.accent), (56.0, 96.0, soft), (116.0, 78.0, c.accent), (150.0, 92.0, soft), (196.0, 58.0, c.ink)];
      return _col([
        SizedBox(
          width: 280,
          height: 128,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 6; i++)
              Positioned(left: i * 56.0, top: 0, bottom: 0, width: 1, child: Part('gb-grid$i', child: ColoredBox(color: cmix(c.ink, .09, transparent)))),
            for (final (i, (x, w, col)) in rows.indexed) Positioned(left: x, top: 8 + i * 24.0, child: _bar('gb-bar$i', w, 14, col, 7)),
            // left 168, margin-left −1; top / bottom −6 (140 px tall).
            Positioned(
              left: 167,
              top: -6,
              width: 2,
              height: 140,
              child: Part('gb-today',
                  origin: Alignment.topCenter,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(1)))),
                    Positioned(left: -3, top: -3, width: 8, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
                  ])),
            ),
            // Its static rotate(45deg) is in every keyframe of its track.
            Positioned(left: 262, top: 105, width: 14, height: 14, child: Part('gb-ms', child: _box(14, 14, c.ink, 3))),
          ]),
        ),
        ..._name(c, 'gb', SplashFonts.wordSans(c.ink, size: 48), 36),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 6; i++) _fadeIn('gb-grid$i', i * 20, 260),
      for (var i = 0; i < 5; i++) _growX('gb-bar$i', 40 + i * 70, 380),
      Tk('gb-today', const [Kf(o: 0, t: Tf(sy: .2)), Kf(o: 1, t: Tf(sy: 1))], dur: 420, ease: Ease.out, delay: 220),
      Tk('gb-ms', const [Kf(o: 0, t: Tf(rot: 45, s: .8)), Kf(o: 1, t: Tf(rot: 45, s: 1))], dur: 280, ease: Ease.out, delay: 560),
      _fadeUp('gb-word', 560, 320),
      _fadeUp('gb-tag', 640, 300, 6),
    ],
  ),

  // 7 — Light streak --------------------------------------------------------------
  SplashDef(
    id: 'prd-light-streak',
    cat: 'productivity',
    sub: 'pm',
    name: 'Light streak',
    line: 'The app icon rises out of the dark, its mark draws, a single diagonal light streak glides across it, and the name sharpens in.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Brightline', 'tagline': 'Ship work that matters', 'bg': '#09090d', 'ink': '#f4f4f7', 'accent': '#7b6dff', 'mark': 'spark'},
    build: (c) {
      const black = Color(0xFF000000);
      // `.ls-mark path`: only the mark's paths draw on (circles / the monogram's square stay).
      final shapes = Mark.shapes(c.a.mark, _white);
      return _col([
        SizedBox(
          width: 116,
          height: 116,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: -70,
              top: -70,
              right: -70,
              bottom: -70,
              child: Part('ls-glow', child: RadialGlow(colors: [cmix(c.accent, .3, transparent), c.accent.withValues(alpha: 0)])),
            ),
            Positioned.fill(
              child: Part('ls-tile',
                  child: DecoratedBox(
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(30), boxShadow: [cssShadow(0, 22, 50, cmix(c.accent, .28, transparent))]),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                        DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(150, const Size(116, 116), [cmix(c.accent, .88, _white), cmix(c.accent, .62, black)]))),
                        const InsetShadow(color: Color.fromRGBO(255, 255, 255, .14), spread: 1, radius: 30),
                        Center(
                          child: Part.builder('ls-mark',
                              builder: (_, v) => c.mark(size: 60, color: _white, drawEach: [for (final s in shapes) s.isPath ? v.draw : 1.0])),
                        ),
                        // top −40 %, height 180 % of the 116 px tile.
                        const Positioned(
                          left: 0,
                          top: -46.4,
                          width: 60,
                          height: 208.8,
                          child: Part('ls-streak',
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [Color.fromRGBO(255, 255, 255, 0), Color.fromRGBO(255, 255, 255, .3), Color.fromRGBO(255, 255, 255, 0)]),
                                ),
                              )),
                        ),
                      ]),
                    ),
                  )),
            ),
          ]),
        ),
        ..._name(c, 'ls', SplashFonts.wordSans(c.ink, size: 44), 34),
      ]);
    },
    intro: (c) => [
      Tk('ls-glow', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 700, ease: Ease.out),
      Tk('ls-tile', const [Kf(o: 0, t: Tf(y: 12, s: .94)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 40),
      _draw('ls-mark', 160, 420, Ease.out),
      Tk('ls-streak', const [Kf(t: Tf(x: -120, rot: 22)), Kf(t: Tf(x: 200, rot: 22))], dur: 460, ease: Ease.inOut, delay: 400),
      _blurIn('ls-word', 480, 340),
      _fadeUp('ls-tag', 580, 300, 6),
    ],
  ),

  // 8 — Ring to done --------------------------------------------------------------
  SplashDef(
    id: 'prd-ring-done',
    cat: 'productivity',
    sub: 'pm',
    name: 'Ring to done',
    line: 'A ring of four stages fills one quarter at a time as it turns into place, then a finish flag is planted in its centre; the name settles below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Closeout', 'tagline': 'Finish what you start', 'bg': '#eef8f2', 'ink': '#0d2a1d', 'accent': '#16995c', 'mark': 'check'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 136, 136);
      Widget layer(Widget w) => Positioned.fill(child: w);
      return _col([
        SizedBox(
          width: 136,
          height: 136,
          child: Stack(clipBehavior: Clip.none, children: [
            // `.rd-spin` turns the track and the four stage arcs together.
            layer(Part('rd-spin',
                child: Stack(clipBehavior: Clip.none, children: [
                  layer(Part('rd-track', child: SvgPaint(shapes: [SvgShape.circle(68, 68, 58, stroke: cmix(c.accent, .16, transparent), width: 10)], viewBox: vb))),
                  for (var i = 0; i < 4; i++)
                    layer(Part.builder('rd-arc$i',
                        builder: (_, v) => SvgPaint(shapes: [SvgShape.path(_rdArcs[i], stroke: c.accent, width: 10)], viewBox: vb, draw: v.draw))),
                ]))),
            layer(Part.builder('rd-pole', builder: (_, v) => SvgPaint(shapes: [SvgShape.path('M50 38V98', stroke: c.ink, width: 6)], viewBox: vb, draw: v.draw))),
            // transform-origin 50px 53px of the 136 px box.
            layer(Part('rd-cloth',
                origin: const Alignment(50 / 68 - 1, 53 / 68 - 1),
                child: SvgPaint(shapes: [SvgShape.path('M50 40H86L78 53L86 66H50Z', fill: c.accent, stroke: c.accent, width: 2)], viewBox: vb))),
          ]),
        ),
        ..._name(c, 'rd', SplashFonts.wordSans(c.ink, size: 48), 34),
      ]);
    },
    intro: (c) => [
      _fadeIn('rd-track', 0, 220),
      // The ring turns a little into place while its stages fill in steps.
      Tk('rd-spin', const [Kf(t: Tf(rot: -24)), Kf(t: Tf(rot: 0))], dur: 620, ease: Ease.out),
      for (var i = 0; i < 4; i++) _draw('rd-arc$i', 40 + i * 130, 150, Ease.out),
      _draw('rd-pole', 520, 180, Ease.out),
      Tk('rd-cloth', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 300, ease: Ease.out, delay: 600),
      _fadeUp('rd-word', 620, 320),
      _fadeUp('rd-tag', 700, 300, 6),
    ],
  ),

  // 9 — Team stack ----------------------------------------------------------------
  SplashDef(
    id: 'prd-team-stack',
    cat: 'productivity',
    sub: 'pm',
    name: 'Team stack',
    line: 'Three teammate avatars slide in from the left and tuck into an overlapping stack, an add-member chip joins, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Crewboard', 'tagline': 'Your team, in sync', 'bg': '#16122b', 'ink': '#ffffff', 'accent': '#ffb547', 'mark': 'monogram'},
    build: (c) {
      final ring = [cssShadow(0, 0, 0, c.bg, spread: 4)];
      Widget face(int i) => i < 3
          ? Stack(fit: StackFit.expand, children: [OuterShadow(shadows: ring, oval: true), ClipOval(child: c.avatar(i, 76))])
          : Container(
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: ring),
              child: Stack(alignment: Alignment.center, children: [_box(22, 3, c.bg), _box(3, 22, c.bg)]),
            );
      return _col([
        // 76 px faces, margin-left −18 (58 px apart); z-index 4 − i puts the first on top.
        SizedBox(
          width: 76 * 4 - 18 * 3,
          height: 76,
          child: Stack(clipBehavior: Clip.none, children: [
            for (final i in const [3, 2, 1, 0]) Positioned(left: i * 58.0, top: 0, width: 76, height: 76, child: Part('ts-av$i', child: face(i))),
          ]),
        ),
        ..._name(c, 'ts', SplashFonts.wordSans(c.ink, size: 46), 34),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('ts-av$i', const [Kf(o: 0, t: Tf(x: -40)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: i * 80),
      _fadeUp('ts-word', 480, 320),
      _fadeUp('ts-tag', 560, 300, 6),
    ],
  ),

  // ===================== AI ===================================================

  // 10 — Command bar --------------------------------------------------------------
  SplashDef(
    id: 'prd-command-bar',
    cat: 'productivity',
    sub: 'ai',
    name: 'Command bar',
    line: 'A prompt bar drops in, its caret blinks once, and the app name types itself letter by letter inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Wisp', 'tagline': 'Ask, and it’s done', 'bg': '#f1effa', 'ink': '#17152b', 'accent': '#6b4eff', 'mark': 'spark'},
    build: (c) {
      const sh = Color.fromRGBO(23, 21, 43, 1);
      final letters = c.a.brand.runes.map(String.fromCharCode).toList();
      final style = SplashFonts.wordGrotesk(c.ink, size: 40);
      // A caret: top 14 %, bottom 10 % of the 40 px letter box; 2 px outside it.
      Widget caret(int k, {required bool left}) => Positioned(
            left: left ? -2 : null,
            right: left ? null : -2,
            top: 5.6,
            bottom: 4,
            width: 2.5,
            child: Part('cb-k$k', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)))),
          );
      return _col([
        Part('cb-bar',
            child: Container(
              width: 310,
              height: 72,
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(36),
                boxShadow: _shadows([cssShadow(0, 8, 20, sh.withValues(alpha: .08)), cssShadow(0, 0, 0, sh.withValues(alpha: .06), spread: 1)]),
              ),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 22, top: 22, child: Part('cb-ic', child: c.mark(size: 28, color: c.accent))),
                Center(
                  child: FitWidth(child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var k = 0; k < letters.length; k++)
                      Stack(clipBehavior: Clip.none, children: [
                        Part('cb-g$k', child: Line(letters[k] == ' ' ? ' ' : letters[k], style)),
                        if (k == 0) caret(0, left: true),
                        caret(k + 1, left: false),
                      ]),
                  ])),
                ),
                Positioned(
                  right: 14,
                  top: 15,
                  width: 42,
                  height: 42,
                  child: Part('cb-go',
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                        child: const Center(
                          child: SvgPaint(
                            shapes: [SvgShape.path('M12 19V5M6 11l6-6 6 6', stroke: _white, width: 2.6)],
                            viewBox: Rect.fromLTWH(0, 0, 24, 24),
                            width: 20,
                            height: 20,
                          ),
                        ),
                      )),
                ),
              ]),
            )),
        const SizedBox(height: 20),
        Part('cb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]);
    },
    intro: (c) {
      final n = c.a.brand.runes.length;
      // Typing: one letter every 60 ms from 560 ms (long names type faster).
      final gap = n < 1 ? 60.0 : (300 / n < 60 ? 300 / n : 60.0);
      double t(int k) => 560 + k * gap;
      // A step track for one caret: visible between [on, off) (off = null: stays).
      List<Kf> steps(List<(double, double?)> pairs, double end) {
        final f = <Kf>[const Kf(o: 0, off: 0)];
        for (final (on, off) in pairs) {
          f.addAll([Kf(o: 0, off: on / end), Kf(o: 1, off: on / end)]);
          if (off != null) f.addAll([Kf(o: 1, off: off / end), Kf(o: 0, off: off / end)]);
        }
        if (f.last.off! < 1) f.add(Kf(o: f.last.o, off: 1));
        return f;
      }

      // Lengths round as engine.js does (a fractional gap for long names).
      int ms(double x) => x.round();
      final out = <Tk>[
        Tk('cb-bar', const [Kf(o: 0, t: Tf(y: -28)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
        _fadeIn('cb-ic', 140, 240),
        _fadeIn('cb-go', 180, 240),
        // cb-k0 is the caret before the first letter: on, one blink, on, then it moves.
        Tk('cb-k0', steps([(300, 420), (500, t(0))], t(0)), dur: ms(t(0)), ease: Ease.linear),
      ];
      for (var k = 0; k < n; k++) {
        final last = k == n - 1, end = last ? t(k) + 1 : t(k + 1);
        out.add(Tk('cb-k${k + 1}', steps([(t(k), last ? null : t(k + 1))], end), dur: ms(end), ease: Ease.linear));
        out.add(Tk('cb-g$k', const [Kf(o: 0), Kf(o: 1)], dur: 50, ease: Ease.out, delay: t(k)));
      }
      out.add(_fadeUp('cb-tag', t(n - 1) - 60, 300, 6));
      return out;
    },
  ),
];
