// Learning splashes E (variants/lrn-e.js) — reading, exam prep, tutoring.
// Calm, adult tone: no bounce, slow ease-outs, one idea each. Frame 0 is the
// background only; intro ≤ 1000 ms; the name lands last and holds still.
import 'dart:math' as math;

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

// ---- Local helpers (the lrn-e.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// lrn-e.js `fadeUp` (default 320 ms, dy 10), `fadeIn` (300), `blurIn` (360, dy 10), `draw`.
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 10]) => Moves.blurIn(part, delay, dur, dy);
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// `.sp-center` moved by `top: [top]px` (its box is inset top..0).
Widget _center(double top, Widget child) => Stack(fit: StackFit.expand, children: [
      Positioned(left: 0, right: 0, top: top, bottom: 0, child: Center(child: child)),
    ]);

/// `.sp-col` gap [gap]: [kids] stacked and centred.
Widget _col(double gap, List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
    ]);

/// The name (`.sp-word`, [size]) over the tagline (`.sp-tag`), gap 12.
Widget _title(SplashCtx c, String pre, double size, {bool sans = false}) => _col(12, [
      Part('$pre-word', child: Line(c.a.brand, sans ? SplashFonts.wordSans(c.ink, size: size) : SplashFonts.word(c.ink, size: size))),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]);

/// `lines(n, w, col, gap, top)`: faint text lines, placed at ([x], [y]) in a
/// parent [Stack].
List<Widget> _lines(double x, double y, int n, double w, Color col, [double gap = 11, double top = 0]) => [
      for (var i = 0; i < n; i++)
        Positioned(
          left: x,
          top: y + top + i * gap,
          width: const [100, 92, 97, 84, 95, 70, 90, 60][i % 8] * w / 100,
          height: 3,
          child: DecoratedBox(decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(2))),
        ),
    ];

/// `border-radius: 3px 8px 8px 3px` (a right-hand leaf) and its mirror.
const _leafR = BorderRadius.only(topLeft: Radius.circular(3), topRight: Radius.circular(8), bottomRight: Radius.circular(8), bottomLeft: Radius.circular(3));
const _leafL = BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(3), bottomRight: Radius.circular(3), bottomLeft: Radius.circular(8));

/// `linear-gradient(90deg, a, b s)` (or 270deg with [rtl]).
LinearGradient _hGrad(Color a, Color b, double s, {bool rtl = false}) =>
    LinearGradient(begin: rtl ? Alignment.centerRight : Alignment.centerLeft, end: rtl ? Alignment.centerLeft : Alignment.centerRight, colors: [a, b], stops: [0, s]);

/// A face turned `rotateY(180deg)` inside a leaf that turns: drawn here as
/// it reads once the leaf has turned over (pre-mirrored, so the leaf's own
/// −180° turns it back).
Widget _farFace(Widget face) => Transform.flip(flipX: true, child: face);

// lrn-page-turn geometry.
const _pw = 236.0, _ph = 300.0, _off = 320.0;
double _ease3(double t) => t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

/// The page still lying flat when the fold line is x + y = k.
List<(double, double)> _keep(double k) => [
      (0.0, 0.0),
      (math.min(k, _pw), 0.0),
      (math.min(k, _pw), math.min(_ph, math.max(0.0, k - _pw))),
      (math.max(0.0, math.min(_pw, k - _ph)), math.min(_ph, k)),
      (0.0, math.min(k, _ph)),
    ].map((p) => (math.max(0.0, p.$1), math.max(0.0, p.$2))).toList();

/// The lifted flap: the cut corner reflected over the fold line.
List<(double, double)> _flap(double k) => [
      (math.min(k, _pw), math.max(0.0, k - _pw)),
      (_pw, math.max(0.0, k - _pw)),
      (_pw, _ph),
      (math.max(0.0, k - _ph), _ph),
      (math.max(0.0, k - _ph), math.min(_ph, k)),
    ].map((p) => k <= 0 ? (0.0, 0.0) : (k - p.$2, k - p.$1)).toList();

/// `poly(pts, o)`: `polygon()` in px, every number toFixed(1).
ClipPoly _poly(List<(double, double)> pts, [double o = 0]) => ClipPoly.px([for (final p in pts) (toFixed(p.$1 + o), toFixed(p.$2 + o))]);

/// lrn-waveform-speak bar heights.
const _wsH = [18, 30, 46, 34, 58, 76, 52, 88, 64, 40, 70, 96, 80, 58, 90, 66, 44, 72, 54, 36, 60, 42, 28, 38, 20];

final List<SplashDef> learningE = [
  // 1 — Book open --------------------------------------------------------------
  SplashDef(
    id: 'lrn-book-open',
    cat: 'learning',
    sub: 'reading',
    name: 'Book open',
    line: 'A closed book slides to the centre as its cover swings open on Y, three pages fan after it, and the logo is waiting on the right-hand page.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Quire',
      'tagline': 'A shelf that fits in your pocket',
      'mark': 'book',
      'bg': '#1f2d27',
      'ink': '#f3ecdf',
      'accent': '#d98a5f',
      'homeBg': '#f7f3ea',
      'homeInk': '#1f2d27',
      'categories': ['Reading', 'Listening', 'Saved', 'Finished'],
      'sale': 'Ch. 7',
    },
    build: (c) {
      const paper = Color(0xFFF6EFE2), paper2 = Color(0xFFECE3D2), line = Color.fromRGBO(31, 45, 39, .16);
      Widget page(int i) => Part.builder('bo-p$i',
          origin: Alignment.centerLeft,
          builder: (_, v) => Backface(
                t: v.t,
                back: _farFace(DecoratedBox(decoration: BoxDecoration(borderRadius: _leafL, gradient: _hGrad(paper2, paper, .18, rtl: true)))),
                child: DecoratedBox(decoration: BoxDecoration(borderRadius: _leafR, gradient: _hGrad(paper2, paper, .18))),
              ));
      final front = ClipRRect(
        borderRadius: _leafR,
        child: Stack(fit: StackFit.expand, children: [
          ColoredBox(color: c.accent),
          // box-shadow: inset 6px 0 0 rgba(0,0,0,.14) (the left strip).
          const InsetShadow(color: Color.fromRGBO(0, 0, 0, .14), x: 6, radii: _leafR),
          for (final y in const [66.0, 118.0])
            Positioned(left: 30, right: 22, top: y, height: 1.5, child: const ColoredBox(color: Color.fromRGBO(255, 255, 255, .55))),
        ]),
      );
      final back = _farFace(Stack(fit: StackFit.expand, children: [
        DecoratedBox(decoration: BoxDecoration(borderRadius: _leafL, gradient: _hGrad(paper2, paper, .16, rtl: true))),
        ..._lines(24, 34, 8, 84, line, 14),
      ]));
      final cover = Part.builder('bo-cover', origin: Alignment.centerLeft, builder: (_, v) => Backface(t: v.t, back: back, child: front));
      // (left, top, width, height) of pages 0..2, then the cover.
      final boxes = [for (var i = 0; i < 3; i++) (130.0, 2.0 + i, 128.0 - i, 172.0 - i * 2), (130.0, -4.0, 134.0, 184.0)];
      final leaves = [page(0), page(1), page(2), cover];
      final names = ['bo-p0', 'bo-p1', 'bo-p2', 'bo-cover'];
      return _center(
        -36,
        _col(44, [
          Part('bo-book',
              child: SizedBox(
                width: 260,
                height: 176,
                child: Perspective(
                  depth: 1100,
                  child: Stack(clipBehavior: Clip.none, children: [
                    const Positioned(
                      left: 10,
                      right: 10,
                      bottom: -16,
                      height: 18,
                      child: RadialGlow(colors: [Color.fromRGBO(0, 0, 0, .35), Color.fromRGBO(0, 0, 0, 0)]),
                    ),
                    Positioned.fill(
                      // preserve-3d: Chrome paints the leaves by depth (each
                      // turns on the same spine); ties keep DOM order.
                      child: Part('bo-slide',
                          child: DepthStack(
                            under: [
                              Positioned(
                            left: 130,
                            top: 0,
                            width: 130,
                            height: 176,
                            child: DecoratedBox(
                              decoration: BoxDecoration(borderRadius: _leafR, gradient: _hGrad(paper2, paper, .16)),
                              // grid place-items centre, margin-left 6: (130 − 70) / 2 + 6.
                              child: Stack(children: [Positioned(left: 36, top: 56, child: Part('bo-mark', child: c.mark(size: 64, color: const Color(0xFF1F2D27))))]),
                            ),
                          ),
                            ],
                            children: [
                              for (var i = 0; i < 4; i++)
                                DepthChild(names[i], Rect.fromLTWH(boxes[i].$1, boxes[i].$2, boxes[i].$3, boxes[i].$4), leaves[i], origin: Alignment.centerLeft),
                            ],
                          )),
                    ),
                  ]),
                ),
              )),
          _col(12, [
            Part('bo-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
            Part('bo-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('bo-book', 0, 340, 14),
      // The closed book sits on the centre line, then slides right as it opens.
      Tk('bo-slide', const [Kf(t: Tf(x: -65)), Kf(t: Tf())], dur: 620, ease: Ease.inOut, delay: 160),
      Tk('bo-cover', const [Kf(t: Tf(rotY: 0)), Kf(t: Tf(rotY: -180))], dur: 620, ease: Ease.inOut, delay: 160),
      for (var i = 0; i < 3; i++) Tk('bo-p$i', const [Kf(t: Tf(rotY: 0)), Kf(t: Tf(rotY: -180))], dur: 560, ease: Ease.inOut, delay: 250 + i * 60),
      _fadeIn('bo-mark', 560, 320),
      _blurIn('bo-word', 600, 380),
      _fadeUp('bo-tag', 690, 300, 6),
    ],
  ),

  // 2 — Page turn (corner peel) ------------------------------------------------
  SplashDef(
    id: 'lrn-page-turn',
    cat: 'learning',
    sub: 'reading',
    name: 'Page turn',
    line: 'The corner of a printed page curls up and the whole page peels away, uncovering the brand on the page beneath.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {
      'brand': 'Dogear',
      'tagline': 'Pick up where you left off',
      'mark': 'book',
      'bg': '#e7dfd0',
      'ink': '#2a2118',
      'accent': '#b5532f',
      'homeBg': '#faf6ef',
      'homeInk': '#2a2118',
      'categories': ['Reading', 'Listening', 'Saved', 'Finished'],
      'sale': 'Ch. 1',
    },
    build: (c) {
      const paper = Color(0xFFFBF7EF), line = Color.fromRGBO(42, 33, 24, .14);
      const shade = Color.fromRGBO(60, 40, 20, 1);
      return StageBox(children: [
        Positioned(
          left: 195 - _pw / 2,
          top: 228,
          width: _pw,
          height: _ph,
          child: Part('pt2-wrap',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: paper,
                      borderRadius: BorderRadius.circular(4),
                      // CSS lists the top shadow first; Flutter paints the first at the bottom.
                      boxShadow: [cssShadow(0, 2, 6, shade.withValues(alpha: .08)), cssShadow(0, 18, 40, shade.withValues(alpha: .16))],
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Part('pt2-mark', child: c.mark(size: 44, color: c.accent)),
                      const SizedBox(height: 18),
                      Part('pt2-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
                      const SizedBox(height: 12),
                      Part('pt2-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 13))),
                    ]),
                  ),
                ),
                Positioned.fill(
                  child: Part('pt2-top',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: ColoredBox(
                          color: paper,
                          child: Stack(children: [
                            Positioned(
                              left: 30,
                              top: 34,
                              child: Line(c.a.sale ?? '',
                                  SplashFonts.sans(size: 12, weight: FontWeight.w600, color: c.accent, ls: .14, height: SplashFonts.normalHeight(SplashFace.sans, 12)),
                                  upper: true),
                            ),
                            ..._lines(30, 64, 16, _pw - 60, line, 13),
                          ]),
                        ),
                      )),
                ),
                Positioned(
                  left: -_off,
                  top: -_off,
                  width: _pw + 2 * _off,
                  height: _ph + 2 * _off,
                  child: DropShadow(
                    x: -6,
                    y: 8,
                    blur: 10,
                    color: shade.withValues(alpha: .22),
                    child: Part('pt2-flap',
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: cssLinear(135, const Size(_pw + 2 * _off, _ph + 2 * _off), const [Color(0xFFE9E0CF), Color(0xFFF7F1E6)], const [0, .6]),
                          ),
                        )),
                  ),
                ),
              ])),
        ),
      ]);
    },
    intro: (c) {
      const n = 28, dur = 700, delay = 150;
      final ks = List.generate(n + 1, (i) => (_pw + _ph) * (1 - _ease3(i / n)));
      double off(int i) => toFixed(i / n, 4);
      // Flap fades once the fold passes the middle (before it could reach an edge).
      double fo(double k) => ((k / (_pw + _ph) - .36) / .22).clamp(0.0, 1.0);
      return [
        _fadeUp('pt2-wrap', 0, 320, 12),
        Tk('pt2-top', [for (var i = 0; i <= n; i++) Kf(clip: _poly(_keep(ks[i])), o: i == n ? 0 : 1, off: off(i), ease: Ease.linear)], dur: dur, ease: Ease.linear, delay: delay),
        Tk('pt2-flap', [for (var i = 0; i <= n; i++) Kf(clip: _poly(_flap(ks[i]), _off), o: i == 0 ? 0 : fo(ks[i]), off: off(i), ease: Ease.linear)],
            dur: dur, ease: Ease.linear, delay: delay),
        _fadeUp('pt2-mark', 420, 360, 8),
        _blurIn('pt2-word', 540, 400, 8),
        _fadeUp('pt2-tag', 660, 320, 6),
      ];
    },
  ),

  // 3 — Waveform speak ---------------------------------------------------------
  SplashDef(
    id: 'lrn-waveform-speak',
    cat: 'learning',
    sub: 'reading',
    name: 'Waveform speak',
    line: 'A narrator’s waveform draws in left to right, then flattens into a dotted baseline and the name rises off it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Narra',
      'tagline': 'Great books, read aloud',
      'mark': 'wave',
      'bg': '#15171f',
      'ink': '#f3eee6',
      'accent': '#e9a35a',
      'homeBg': '#f8f5f0',
      'homeInk': '#15171f',
      'categories': ['Listening', 'Reading', 'Saved', 'Finished'],
      'sale': 'Ch. 3',
    },
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // .ws-mask: overflow hidden, padding 20 12 6, margin-top −20 (it takes
        // 82 − 20 px in the column and clips from 20 px above).
        SizedBox(
          height: 62,
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: 82,
            maxHeight: 82,
            child: ClipRect(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 20, 12, 6),
                child: Part('ws-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 56))),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: _wsH.length * 8 - 3,
          height: 4,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < _wsH.length; i++)
              Positioned(
                left: i * 8.0,
                top: -2,
                width: 5,
                height: 4,
                child: Part('ws-b$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)))),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Part('ws-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) {
      const end = 840, lift = -58.0;
      return [
        for (var i = 0; i < _wsH.length; i++)
          () {
            final d = i * 9, dur = end - d, s = _wsH[i] / 4;
            final grow = 260 / dur, hold = (520 - d) / dur;
            return Tk('ws-b$i', [
              Kf(o: 0, t: Tf(y: lift, sy: toFixed(s * .25, 2)), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(y: lift, sy: s), off: toFixed(grow, 3), ease: Ease.linear),
              Kf(o: 1, t: Tf(y: lift, sy: s), off: toFixed(hold, 3), ease: Ease.inOut),
              const Kf(o: 1, t: Tf(), off: 1),
            ], dur: dur, ease: Ease.linear, delay: d);
          }(),
        Tk('ws-word', const [Kf(t: Tf(yp: 1.35)), Kf(t: Tf())], dur: 420, ease: Ease.drawer, delay: 570),
        _fadeUp('ws-tag', 690, 300, 6),
      ];
    },
  ),

  // 4 — Key-idea cards ---------------------------------------------------------
  SplashDef(
    id: 'lrn-key-ideas',
    cat: 'learning',
    sub: 'reading',
    name: 'Key-idea cards',
    line: 'Three short key-idea strips slide up one after another and stack into a tidy list; the name settles beneath them.',
    uses: const ['brand', 'tagline', 'categories[3]', 'colours'],
    args: const {
      'brand': 'Gist',
      'tagline': 'The big ideas in fifteen minutes',
      'mark': 'spark',
      'bg': '#ebeee7',
      'ink': '#16211b',
      'accent': '#2f7d5b',
      'homeBg': '#f7f8f4',
      'homeInk': '#16211b',
      'categories': ['Habits that stick', 'Deep focus', 'Money, simply', 'Sleep'],
      'sale': 'Day 4',
    },
    build: (c) {
      final ws = c.a.categories.take(3).toList();
      const shade = Color.fromRGBO(22, 33, 27, 1);
      Widget strip(String w, int i) => Part('ki-s$i',
          child: Container(
            width: 262,
            height: 58,
            decoration: BoxDecoration(
              color: _white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [cssShadow(0, 1, 2, shade.withValues(alpha: .06)), cssShadow(0, 10, 24, shade.withValues(alpha: .08))],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(fit: StackFit.expand, children: [
                Positioned(left: 0, top: 0, bottom: 0, width: 5, child: Part('ki-tab$i', origin: Alignment.topCenter, child: ColoredBox(color: c.accent))),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(children: [
                    SizedBox(
                      width: 20,
                      child: Text((i + 1).toString().padLeft(2, '0'),
                          textAlign: TextAlign.center,
                          style: SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: c.accent, height: SplashFonts.normalHeight(SplashFace.grotesk, 13))),
                    ),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(w, style: SplashFonts.sans(size: 15, weight: FontWeight.w600, color: c.ink, height: SplashFonts.normalHeight(SplashFace.sans, 15))),
                      const SizedBox(height: 7),
                      SizedBox(
                        width: const [120.0, 96.0, 108.0][i],
                        height: 3,
                        child: const DecoratedBox(decoration: BoxDecoration(color: Color.fromRGBO(22, 33, 27, .14), borderRadius: BorderRadius.all(Radius.circular(2)))),
                      ),
                    ]),
                    const Spacer(),
                    const SvgPaint(
                      viewBox: Rect.fromLTWH(0, 0, 16, 16),
                      width: 16,
                      height: 16,
                      shapes: [SvgShape.path('M6 3l5 5-5 5', stroke: Color.fromRGBO(22, 33, 27, .38), width: 2)],
                    ),
                  ]),
                ),
              ]),
            ),
          ));
      return _center(
        -20,
        _col(40, [
          Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < ws.length; i++) ...[if (i > 0) const SizedBox(height: 10), strip(ws[i], i)],
          ]),
          _title(c, 'ki', 54),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Tk('ki-s$i', const [Kf(o: 0, t: Tf(y: 56)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.drawer, delay: i * 100),
      for (var i = 0; i < 3; i++) Tk('ki-tab$i', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 320, ease: Ease.out, delay: 260 + i * 100),
      _blurIn('ki-word', 580, 380),
      _fadeUp('ki-tag', 680, 300, 6),
    ],
  ),

  // 5 — Bookmark ---------------------------------------------------------------
  SplashDef(
    id: 'lrn-bookmark',
    cat: 'learning',
    sub: 'reading',
    name: 'Bookmark',
    line: 'A page settles, a ribbon bookmark slides down its edge and hangs below it, and the name settles underneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Keepsake',
      'tagline': 'Never lose your place',
      'mark': 'book',
      'bg': '#162033',
      'ink': '#f4efe6',
      'accent': '#c4483e',
      'homeBg': '#f7f4ee',
      'homeInk': '#162033',
      'categories': ['Reading', 'Highlights', 'Saved', 'Finished'],
      'sale': 'p. 112',
    },
    build: (c) => _center(
      -24,
      _col(74, [
        Part('bm-page',
            child: SizedBox(
              width: 196,
              height: 250,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4EFE6),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [cssShadow(0, 24, 50, const Color.fromRGBO(0, 0, 0, .35))],
                    ),
                  ),
                ),
                Positioned(left: 28, top: 34, child: c.mark(size: 34, color: const Color(0xFF162033))),
                ..._lines(28, 94, 9, 140, const Color.fromRGBO(22, 32, 51, .16), 14),
                Positioned(
                  left: 136,
                  top: -10,
                  width: 26,
                  height: 306,
                  child: Part('bm-rib',
                      child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 26, 306), shapes: [
                        SvgShape.path('M0 0H26V306L13 292 0 306Z', fill: c.accent),
                        const SvgShape.path('M0 0H26V10H0Z', fill: Color.fromRGBO(0, 0, 0, .25)),
                      ])),
                ),
              ]),
            )),
        _title(c, 'bm', 50),
      ]),
    ),
    intro: (c) => [
      _fadeUp('bm-page', 0, 380, 14),
      Tk('bm-rib', [
        Kf(clip: ClipInset.pct(0, 0, 1, 0), t: const Tf(y: -16)),
        Kf(clip: ClipInset.pct(0, 0, 0, 0), t: const Tf()),
      ], dur: 560, ease: Ease.out, delay: 240),
      Tk('bm-word', const [Kf(o: 0, t: Tf(y: -10), blur: 6), Kf(o: 1, t: Tf(), blur: 0)], dur: 400, ease: Ease.out, delay: 560),
      _fadeUp('bm-tag', 680, 300, 6),
    ],
  ),

  // 6 — Stopwatch --------------------------------------------------------------
  SplashDef(
    id: 'lrn-stopwatch',
    cat: 'learning',
    sub: 'exam',
    name: 'Stopwatch',
    line: 'A stopwatch face draws, its hand sweeps one full lap, the crown clicks, and the face becomes the check-mark logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Tickmark',
      'tagline': 'Practise against the clock',
      'mark': 'check',
      'bg': '#0f1b2d',
      'ink': '#ffffff',
      'accent': '#5ad1b4',
      'homeBg': '#f6f8fb',
      'homeInk': '#0f1b2d',
      'categories': ['Timed tests', 'Topics', 'Mocks', 'Scores'],
      'sale': '12 days left',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 128, 128);
      // 12 ticks: (64, 26) → (64, 31 | 34), turned i·30° about (64, 64).
      String tick(int i) {
        final a = i * 30 * math.pi / 180, y2 = i % 3 != 0 ? 31.0 : 34.0;
        String pt(double y) => '${64 + (64 - y) * math.sin(a)} ${64 - (64 - y) * math.cos(a)}';
        return 'M${pt(26)}L${pt(y2)}';
      }

      // The mark's first path is restroked in the accent (the check).
      final shapes = Mark.shapes(c.a.mark, c.ink);
      final pi = shapes.indexWhere((s) => s.isPath), ri = shapes.indexWhere((s) => s.circle != null);
      if (pi >= 0) {
        final s = shapes[pi];
        shapes[pi] = SvgShape.fromPath(s.path, stroke: c.accent, width: s.width, opacity: s.opacity, fill: s.fill, cap: s.cap, join: s.join, fillFollowsDraw: s.fillFollowsDraw, asPath: true);
      }
      final face = Mark.isMonogram(c.a.mark)
          ? c.mark(size: 128)
          : Part.builder('sw-ring',
              builder: (_, vr) => Part.builder('sw-check',
                  builder: (_, vc) => SvgPaint(width: 128, height: 128, shapes: shapes, drawEach: [
                        // An app logo's other pieces draw with the ring (a kit mark's are static).
                        for (var i = 0; i < shapes.length; i++) i == ri ? vr.draw : (i == pi ? vc.draw : (shapes[i].asPath ? (ri >= 0 ? vr.draw : vc.draw) : 1)),
                      ])));
      return _center(
        -24,
        _col(30, [
          SizedBox(
            width: 128,
            height: 128,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 52,
                top: -22,
                width: 24,
                height: 22,
                child: Part('sw-crown',
                    child: Part('sw-crown-svg',
                        child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 24, 22), shapes: [
                          SvgShape.rect(2, 0, 20, 7, rx: 3.5, fill: c.ink),
                          SvgShape.rect(9, 6, 6, 14, fill: c.ink),
                        ]))),
              ),
              Positioned.fill(
                child: Part('sw-ticks',
                    child: SvgPaint(viewBox: vb, shapes: [
                      for (var i = 0; i < 12; i++) SvgShape.path(tick(i), stroke: c.ink, opacity: i % 3 != 0 ? .35 : .7, width: 2),
                    ])),
              ),
              Positioned.fill(child: face),
              Positioned.fill(
                child: Part('sw-hand',
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path('M64 72L64 30', stroke: c.accent, width: 4),
                      SvgShape.circle(64, 64, 5, fill: c.accent),
                    ])),
              ),
            ]),
          ),
          _title(c, 'sw', 46, sans: true),
        ]),
      );
    },
    intro: (c) {
      final drawn = !Mark.isMonogram(c.a.mark);
      final shapes = drawn ? Mark.shapes(c.a.mark, c.ink) : const <SvgShape>[];
      return [
        if (shapes.any((s) => s.circle != null)) _draw('sw-ring', 0, 420, Ease.out),
        _fadeUp('sw-crown', 80, 300, 8),
        Tk('sw-ticks', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .3), Kf(o: 1, off: .75, ease: Ease.out), Kf(o: 0, off: 1)], dur: 780, ease: Ease.linear, delay: 140),
        Tk('sw-hand', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .15), Kf(o: 1, off: .85, ease: Ease.exit), Kf(o: 0, off: 1)], dur: 700, ease: Ease.linear, delay: 160),
        Tk('sw-hand', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 360))], dur: 560, ease: Ease.inOut, delay: 180),
        Tk('sw-crown-svg', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(y: 4), off: .4, ease: Ease.out), Kf(t: Tf())], dur: 220, ease: Ease.linear, delay: 730),
        if (shapes.any((s) => s.isPath)) _draw('sw-check', 740, 220, Ease.out),
        _blurIn('sw-word', 600, 380),
        _fadeUp('sw-tag', 680, 300, 6),
      ];
    },
  ),

  // 7 — Answer sheet -----------------------------------------------------------
  SplashDef(
    id: 'lrn-answer-sheet',
    cat: 'learning',
    sub: 'exam',
    name: 'Answer sheet',
    line: 'Four answer bubbles appear; a pencil shade passes A to D, then the right answer fills in the accent colour and stays.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Gradewise',
      'tagline': 'Know it before exam day',
      'mark': 'check',
      'bg': '#f6f7fb',
      'ink': '#141a2e',
      'accent': '#4f46e5',
      'homeBg': '#ffffff',
      'homeInk': '#141a2e',
      'categories': ['Practice', 'Mocks', 'Topics', 'Scores'],
      'sale': '18 days left',
    },
    build: (c) {
      const right = 2;
      Widget bub(String l, int i) => Part('as-b$i',
          child: SizedBox(
            width: 56,
            height: 56,
            child: Stack(fit: StackFit.expand, children: [
              // box-shadow: inset 0 0 0 2px (under the fill and the letter).
              const DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.fromBorderSide(BorderSide(color: Color.fromRGBO(20, 26, 46, .28), width: 2)))),
              Padding(
                padding: const EdgeInsets.all(6),
                child: Part('as-shade$i', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle))),
              ),
              if (i == right) Part('as-fill', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
              Center(
                child: Part.builder('as-l$i',
                    builder: (_, v) => Text(l,
                        style: SplashFonts.grotesk(size: 18, weight: FontWeight.w600, color: v.color2 ?? c.ink, height: SplashFonts.normalHeight(SplashFace.grotesk, 18)))),
              ),
            ]),
          ));
      return _center(
        -16,
        _col(48, [
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < 4; i++) ...[if (i > 0) const SizedBox(width: 18), bub(const ['A', 'B', 'C', 'D'][i], i)],
          ]),
          _title(c, 'as', 50),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Tk('as-b$i', const [Kf(o: 0, t: Tf(y: 12, s: .9)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: i * 40),
      // One soft pencil pass, A → D (each bubble shades once, lightly).
      for (var i = 0; i < 4; i++)
        Tk('as-shade$i', const [Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out), Kf(o: .14, t: Tf(s: 1), off: .45, ease: Ease.out), Kf(o: 0, t: Tf(s: 1), off: 1)],
            dur: 260, ease: Ease.linear, delay: 260 + i * 80),
      Tk('as-fill', const [Kf(o: 0, t: Tf(s: .7)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 620),
      Tk('as-l2', [Kf(color2: c.ink), const Kf(color2: _white)], dur: 240, ease: Ease.out, delay: 660),
      _blurIn('as-word', 600, 380),
      _fadeUp('as-tag', 680, 300, 6),
    ],
  ),

  // 8 — Countdown page ---------------------------------------------------------
  SplashDef(
    id: 'lrn-countdown-page',
    cat: 'learning',
    sub: 'exam',
    name: 'Countdown page',
    line: 'A tear-off calendar shows tomorrow’s count; the sheet tears away to the days left (args sale), then the logo and name settle below.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {
      'brand': 'Revisely',
      'tagline': 'Revise a little every day',
      'mark': 'check',
      'bg': '#f8f1e8',
      'ink': '#1d1b2f',
      'accent': '#c93c35',
      'homeBg': '#fffaf5',
      'homeInk': '#1d1b2f',
      'categories': ['Plan', 'Practice', 'Mocks', 'Scores'],
      'sale': '21 days left',
    },
    build: (c) {
      final sale = c.a.sale ?? '';
      final m = RegExp(r'(\d+)').firstMatch(sale);
      final n = m == null ? null : int.parse(m.group(1)!);
      final label = m == null ? sale : (sale.replaceFirst(m.group(1)!, '').trim().isEmpty ? 'days left' : sale.replaceFirst(m.group(1)!, '').trim());
      Widget sheet(String num) => DecoratedBox(
            decoration: const BoxDecoration(color: _white, borderRadius: BorderRadius.vertical(bottom: Radius.circular(14))),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Line(num, SplashFonts.display(size: 88, weight: FontWeight.w600, color: c.ink, height: 1, ls: -.03)),
                const SizedBox(height: 2),
                Line(label,
                    SplashFonts.sans(size: 14, weight: FontWeight.w500, color: const Color(0xFF5B5866), ls: .06, height: SplashFonts.normalHeight(SplashFace.sans, 14)),
                    upper: true),
              ]),
            ),
          );
      return _center(
        -24,
        _col(40, [
          Part('cd-pad',
              child: SizedBox(
                width: 184,
                height: 206,
                child: Stack(clipBehavior: Clip.none, children: [
                  const Positioned(
                    left: 4,
                    right: 4,
                    top: 40,
                    bottom: -6,
                    child: DecoratedBox(decoration: BoxDecoration(color: Color(0xFFE9E2D8), borderRadius: BorderRadius.vertical(bottom: Radius.circular(14)))),
                  ),
                  // The shadow box has no background: its shadow only shows outside it.
                  Positioned.fill(
                    child: OuterShadow(shadows: [cssShadow(0, 22, 44, const Color.fromRGBO(29, 27, 47, .14))], radius: BorderRadius.circular(14)),
                  ),
                  Positioned(left: 0, right: 0, top: 34, bottom: 0, child: sheet(n == null ? '' : '$n')),
                  if (n != null) Positioned(left: 0, right: 0, top: 34, bottom: 0, child: Part('cd-top', origin: Alignment.topLeft, child: sheet('${n + 1}'))),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: 40,
                    child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.vertical(top: Radius.circular(14)))),
                  ),
                  for (final x in const [52.0, 132.0])
                    Positioned(
                      left: x - 4,
                      top: -8,
                      width: 8,
                      height: 22,
                      child: const DecoratedBox(decoration: BoxDecoration(color: Color(0xFF2B2838), borderRadius: BorderRadius.all(Radius.circular(4)))),
                    ),
                ]),
              )),
          _col(12, [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Part('cd-mark', child: c.mark(size: 40)),
              const SizedBox(width: 12),
              Part('cd-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
            ]),
            Part('cd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('cd-pad', 0, 360, 14),
      if (RegExp(r'\d').hasMatch(c.a.sale ?? ''))
        Tk('cd-top', const [
          Kf(t: Tf(), o: 1, off: 0, ease: Ease.inOut),
          Kf(t: Tf(rot: 7), o: 1, off: .35, ease: Ease.exit),
          Kf(t: Tf(x: 36, y: 150, rot: 24), o: 0, off: 1),
        ], dur: 560, ease: Ease.linear, delay: 300),
      _fadeUp('cd-mark', 600, 340, 8),
      _blurIn('cd-word', 620, 360),
      _fadeUp('cd-tag', 690, 300, 6),
    ],
  ),

  // 9 — Two avatars -------------------------------------------------------------
  SplashDef(
    id: 'lrn-two-avatars',
    cat: 'learning',
    sub: 'tutoring',
    name: 'Two avatars',
    line: 'A student and a tutor appear; a line draws between them, a pulse travels in from each side and blooms into the logo where they meet.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'avatars'],
    args: const {
      'brand': 'Alongside',
      'tagline': 'A tutor who knows how you learn',
      'mark': 'chat',
      'bg': '#eef2fb',
      'ink': '#172042',
      'accent': '#3557d4',
      'homeBg': '#ffffff',
      'homeInk': '#172042',
      'categories': ['Maths', 'English', 'Science', 'Music'],
      'sale': 'Next: 4 pm',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 310, 80);
      final line = c.ink;
      // avatar2 (the student) and avatar3 (the tutor).
      Widget av(int img, String part, double x) => Positioned(
            left: x - 40,
            top: 0,
            width: 80,
            height: 80,
            child: Part(part,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(color: _white, shape: BoxShape.circle, boxShadow: [cssShadow(0, 10, 24, const Color.fromRGBO(23, 32, 66, .14))]),
                  child: ClipOval(child: c.avatar(img, 74)),
                )),
          );
      Widget dot(String part, double x) => Positioned(
          left: x, top: 34, width: 12, height: 12, child: Part(part, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))));
      Widget path(String part, String d) => Positioned.fill(
          child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: line, opacity: .28, width: 2.5)])));
      return _center(
        -24,
        _col(34, [
          SizedBox(
            width: 310,
            height: 80,
            child: Stack(clipBehavior: Clip.none, children: [
              path('ta-l', 'M86 40H155'),
              path('ta-r', 'M224 40H155'),
              av(1, 'ta-s', 40),
              av(2, 'ta-t', 270),
              dot('ta-pl', 80),
              dot('ta-pr', 218),
              Positioned(
                left: 119,
                top: 4,
                width: 72,
                height: 72,
                child: Part('ta-logo',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [cssShadow(0, 12, 26, cmix(c.accent, .35, transparent))]),
                      child: Center(child: c.mark(size: 38, color: _white)),
                    )),
              ),
            ]),
          ),
          _title(c, 'ta', 48),
        ]),
      );
    },
    intro: (c) {
      Tk travel(String part, double dx, num delay) => Tk(part, [
            const Kf(o: 0, t: Tf(x: 0, s: .6), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: dx * .15, s: 1), off: .2, ease: Ease.inOut),
            Kf(o: 1, t: Tf(x: dx, s: 1), off: .8, ease: Ease.out),
            Kf(o: 0, t: Tf(x: dx, s: 1.4), off: 1),
          ], dur: 400, ease: Ease.linear, delay: delay);
      return [
        _fadeUp('ta-s', 0, 380, 10),
        _fadeUp('ta-t', 70, 380, 10),
        _draw('ta-l', 200, 340, Ease.out),
        _draw('ta-r', 200, 340, Ease.out),
        travel('ta-pl', 69, 260),
        travel('ta-pr', -69, 260),
        Tk('ta-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 540),
        _blurIn('ta-word', 610, 370),
        _fadeUp('ta-tag', 690, 300, 6),
      ];
    },
  ),

  // 10 — Crest build ------------------------------------------------------------
  SplashDef(
    id: 'lrn-crest-build',
    cat: 'learning',
    sub: 'tutoring',
    name: 'Crest build',
    line: 'A collegiate crest draws in gold line by line, the motto fades up, and the name settles between them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Fellows',
      'tagline': 'Taught well, learned for life',
      'mark': 'shield',
      'bg': '#102a24',
      'ink': '#f1ead8',
      'accent': '#c9a45c',
      'homeBg': '#f8f5ee',
      'homeInk': '#102a24',
      'categories': ['Maths', 'English', 'Science', 'Music'],
      'sale': 'Next: 4 pm',
    },
    build: (c) {
      final b = c.a.brand.trim();
      final initial = (b.isEmpty ? 'F' : b[0]).toUpperCase();
      const vb = Rect.fromLTWH(0, 0, 132, 156);
      Widget path(String part, String d, double w) =>
          Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: w)])));
      return _center(
        -20,
        _col(34, [
          SizedBox(
            width: 150,
            height: 177,
            child: Stack(clipBehavior: Clip.none, children: [
              path('cb-o', 'M66 4 124 18V74c0 38-24 62-58 78C32 136 8 112 8 74V18Z', 3),
              path('cb-i', 'M66 14 114 26V74c0 32-20 53-48 67C38 127 18 106 18 74V26Z', 1.4),
              path('cb-c0', 'M28 104 66 82 104 104', 2),
              path('cb-c1', 'M38 118 66 102 94 118', 2),
              Positioned(
                left: 0,
                right: 0,
                top: 36,
                child: Part('cb-ini', child: Text(initial, textAlign: TextAlign.center, style: SplashFonts.display(size: 48, weight: FontWeight.w600, color: c.accent, height: 1))),
              ),
            ]),
          ),
          _col(14, [
            Part('cb-word',
                child: Padding(
                  padding: const EdgeInsets.only(left: 42 * .08),
                  child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42, weight: FontWeight.w400, ls: .08), upper: true),
                )),
            Part('cb-tag',
                child: Padding(
                  padding: const EdgeInsets.only(left: 12 * .18),
                  child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 12, ls: .18), upper: true),
                )),
          ]),
        ]),
      );
    },
    intro: (c) => [
      _draw('cb-o', 0, 560),
      _draw('cb-i', 120, 520),
      for (var i = 0; i < 2; i++) _draw('cb-c$i', 340 + i * 80, 340, Ease.out),
      _fadeUp('cb-ini', 420, 380, 6),
      _fadeUp('cb-tag', 540, 340, 8),
      _blurIn('cb-word', 620, 370, 8),
    ],
  ),
];
