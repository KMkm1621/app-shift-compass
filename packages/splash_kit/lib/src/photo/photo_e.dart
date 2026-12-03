// Photo and video splashes E (variants/pho-e.js) — collage & stories, prints
// & photo books. Same engine and rules as every set: frame 0 is background
// only, intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Crafted and quiet, like a good camera: precise mechanics, warm paper and
// film tones, no confetti and no bouncy springs. Every picture is drawn (flat
// shapes in the args colours), never a photo; the one number shown (a print
// size) is the app's `sale`.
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

// ---- Local helpers (the pho-e.js helpers) ---------------------------------------

/// pho-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pho-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pho-e.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'grotesk'.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) {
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

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius? r]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

// ---- The drawn picture (`scene(w, h, {sky, sun, far, near})`) -----------------

/// A small drawn picture (sky, sun, two hills) for prints and pages, [w] × [h]
/// px (`preserveAspectRatio="none"` on a viewBox of the same size).
class _Scene extends StatelessWidget {
  const _Scene(this.w, this.h, {required this.sky, required this.sun, required this.far, required this.near});
  final double w, h;
  final Color sky, sun, far, near;

  @override
  Widget build(BuildContext context) => SizedBox(width: w, height: h, child: CustomPaint(painter: _ScenePainter(w, h, sky, sun, far, near)));
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.w, this.h, this.sky, this.sun, this.far, this.near);
  final double w, h;
  final Color sky, sun, far, near;

  @override
  void paint(Canvas canvas, Size size) {
    // Every coordinate rounded to one decimal, as the HTML's toFixed(1).
    double f(double v) => toFixed(v, 1);
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = sky);
    canvas.drawCircle(Offset(f(w * .7), f(h * .34)), f(math.min(w, h) * .12), Paint()..color = sun);
    // M0 .72h C .25w .5h .45w .56h .62w .66h S .9w .58h w .62h V h H0 Z — the
    // S's first control point is the reflection of the C's second.
    final c2x = f(w * .45), c2y = f(h * .56), ex = f(w * .62), ey = f(h * .66);
    final farPath = Path()
      ..moveTo(0, f(h * .72))
      ..cubicTo(f(w * .25), f(h * .5), c2x, c2y, ex, ey)
      ..cubicTo(2 * ex - c2x, 2 * ey - c2y, f(w * .9), f(h * .58), w, f(h * .62))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(farPath, Paint()..color = far);
    final nearPath = Path()
      ..moveTo(0, f(h * .86))
      ..cubicTo(f(w * .3), f(h * .74), f(w * .6), f(h * .8), w, f(h * .76))
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(nearPath, Paint()..color = near);
  }

  @override
  bool shouldRepaint(_ScenePainter o) => o.w != w || o.h != h || o.sky != sky || o.sun != sun || o.far != far || o.near != near;
}

/// `warmScene(w, h)`: the scene in the app's colours.
Widget _warmScene(SplashCtx c, double w, double h) => _Scene(
      w,
      h,
      sky: cmix(c.accent, .22, const Color(0xFFFFFAF2)),
      sun: c.accent,
      far: cmix(c.accent, .55, c.ink),
      near: cmix(c.ink, .70, c.accent),
    );

// ---- Layout Morph geometry ------------------------------------------------------

/// `cellClip(x, y, w, h)`: a cell's rect in the 200 × 200 box as an inset.
ClipInset _cellClip(double x, double y, double w, double h, [double bw = 200, double bh = 200]) =>
    ClipInset(Len(y), Len(toFixed(bw - x - w, 2)), Len(toFixed(bh - y - h, 2)), Len(x), radius: 8);

// Three cells (a tall left, two right) → four (the left splits) → the
// dividers slide to a two-thirds layout.
const _lmA = [(0.0, 0.0, 97.0, 200.0), (103.0, 0.0, 97.0, 97.0), (103.0, 103.0, 97.0, 97.0), (0.0, 200.0, 97.0, 0.0)];
const _lmB = [(0.0, 0.0, 97.0, 97.0), (103.0, 0.0, 97.0, 97.0), (103.0, 103.0, 97.0, 97.0), (0.0, 103.0, 97.0, 97.0)];
const _lmC = [(0.0, 0.0, 124.0, 124.0), (130.0, 0.0, 70.0, 124.0), (130.0, 130.0, 70.0, 70.0), (0.0, 130.0, 124.0, 70.0)];
ClipInset _lmClip((double, double, double, double) r) => _cellClip(r.$1, r.$2, r.$3, r.$4);

// ---- Text Stack -----------------------------------------------------------------

/// `stackLines(t)`: the tagline split into up to three stacked lines.
List<String> _stackLines(String t, [int n = 3]) {
  final w = t.split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
  if (w.length <= n) return w;
  final per = (w.length / n).ceil();
  return [for (var i = 0; i < w.length; i += per) w.sublist(i, math.min(i + per, w.length)).join(' ')];
}

const _tsTilt = [-3.0, 2.5, -2.0];

final List<SplashDef> photoE = [
  // ===================== COLLAGE & STORIES ====================================

  // 1 — Layout Morph -----------------------------------------------------------
  // Cells are full-size layers clipped to their rect (clip-path inset), so a
  // layout change is one clip track per cell and nothing stretches.
  SplashDef(
    id: 'pho-layout-morph',
    cat: 'photo',
    sub: 'collage',
    name: 'Layout Morph',
    line: 'A three-cell collage splits into four, then its dividers slide to a final layout; the name lands under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Cellwork', 'tagline': 'Layouts that fit your shots', 'bg': '#f4efe8', 'ink': '#22302e', 'accent': '#2f7d78', 'homeBg': '#fbf8f4', 'homeInk': '#22302e'},
    build: (c) {
      final fills = [c.accent, cmix(c.accent, .55, c.bg), cmix(c.ink, .22, c.bg), cmix(c.accent, .32, c.bg)];
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(children: [
          for (var i = 0; i < 4; i++) Positioned.fill(child: Part('lm-$i', child: ColoredBox(color: fills[i]))),
        ]),
      );
      return _col(c, art, pre: 'lm', size: 48, gap: 30);
    },
    intro: (c) => [
      // Every rect moves in step, so the 6 px gutters never close.
      for (var i = 0; i < 4; i++) ...[
        Tk('lm-$i', [
          Kf(clip: _lmClip(_lmA[i]), off: 0, ease: Ease.linear),
          Kf(clip: _lmClip(_lmA[i]), off: .3, ease: Ease.inOut),
          Kf(clip: _lmClip(_lmB[i]), off: .6, ease: Ease.linear),
          Kf(clip: _lmClip(_lmB[i]), off: .66, ease: Ease.inOut),
          Kf(clip: _lmClip(_lmC[i]), off: 1),
        ], dur: 860, ease: Ease.linear),
        Tk('lm-$i', const [Kf(o: 0), Kf(o: 1)], dur: 280, ease: Ease.out, delay: i < 3 ? i * 60 : 280),
      ],
      ..._nameIn('lm', 540),
    ],
  ),

  // 2 — Text Stack -------------------------------------------------------------
  SplashDef(
    id: 'pho-text-stack',
    cat: 'photo',
    sub: 'collage',
    name: 'Text Stack',
    line: 'The tagline drops in word by word, stacked on soft labels like a story post, and the name lands last below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stackpost', 'tagline': 'Post your day', 'bg': '#1b1a2e', 'ink': '#f5f1ea', 'accent': '#f0b54a', 'homeBg': '#f8f6f1', 'homeInk': '#1b1a2e'},
    build: (c) {
      final lines = _stackLines(c.a.tagline);
      final style = SplashFonts.sans(size: 24, weight: FontWeight.w700, height: 1.12, ls: -.01, color: c.ink);
      // A label: inline-block, max-width 300 (border-box: 276 of text),
      // padding 5 12 6, font 700 24px/1.12 (a 26.88 px line box).
      Widget label(String t) {
        final w = SplashFonts.measure(t, face: SplashFace.sans, size: 24, weight: FontWeight.w700, ls: -.01);
        final text = w <= 276
            ? SizedBox(width: w, height: 24 * 1.12, child: OverflowBox(maxHeight: double.infinity, maxWidth: double.infinity, child: Line(t, style)))
            : ConstrainedBox(constraints: const BoxConstraints(maxWidth: 276), child: Text(t, style: style, textAlign: TextAlign.center));
        return DecoratedBox(
          decoration: BoxDecoration(color: cmix(c.accent, .24, c.bg), borderRadius: BorderRadius.circular(8)),
          child: Padding(padding: const EdgeInsets.fromLTRB(12, 5, 12, 6), child: text),
        );
      }

      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // data-role="tagline": the tagline, in up to three pieces.
          Column(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < lines.length; i++) ...[if (i > 0) const SizedBox(height: 6), Part('ts-line$i', child: label(lines[i]))],
          ]),
          const SizedBox(height: 24),
          Part('ts-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < _stackLines(c.a.tagline).length; i++)
        Tk('ts-line$i', [Kf(o: 0, t: Tf(y: -16, rot: _tsTilt[i % 3])), const Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: i * 120),
      _blurIn('ts-word', 480, 400),
    ],
  ),

  // 3 — Story Card -------------------------------------------------------------
  SplashDef(
    id: 'pho-story-card',
    cat: 'photo',
    sub: 'collage',
    name: 'Story Card',
    line: 'A tall 9:16 story card slides up, its colour warms to the accent and the logo settles inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Talecard', 'tagline': 'Stories, one frame at a time', 'mark': 'spark', 'bg': '#fbf3ec', 'ink': '#3a1f1a', 'accent': '#c4552f', 'homeBg': '#fffaf6', 'homeInk': '#3a1f1a'},
    build: (c) {
      final art = Part.builder('sc2-card',
          builder: (_, v) => SizedBox(
                width: 112,
                height: 199,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: v.color ?? cmix(c.ink, .12, c.bg), borderRadius: BorderRadius.circular(16)),
                  child: Stack(clipBehavior: Clip.none, children: [
                    // Its static opacity .7 is overridden by the fade-in, which
                    // holds at 1 (fill: both), as in the HTML.
                    Positioned(left: 12, right: 12, top: 10, height: 3, child: Part('sc2-line', child: _box(88, 3, c.bg, BorderRadius.circular(2)))),
                    Positioned(left: 28, top: 71, child: Part('sc2-mark', child: c.mark(size: 56, color: c.bg))),
                  ]),
                ),
              ));
      return _col(c, art, pre: 'sc2', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('sc2-card', const [Kf(o: 0, t: Tf(y: 64)), Kf(o: 1, t: Tf())], dur: 540, ease: Ease.out),
      // color-mix() → accent: the browser interpolates in Oklab.
      Tk('sc2-card', [Kf(color: cmix(c.ink, .12, c.bg)), Kf(color: c.accent)], dur: 420, ease: Ease.inOut, delay: 260, oklab: true),
      _fadeIn('sc2-line', 380, 260),
      Tk('sc2-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 480),
      ..._nameIn('sc2', 540),
    ],
  ),

  // ===================== PRINTS & PHOTO BOOKS =================================

  // 4 — Print Eject ------------------------------------------------------------
  SplashDef(
    id: 'pho-print-eject',
    cat: 'photo',
    sub: 'prints',
    name: 'Print Eject',
    line: 'A print with an even white border slides out of a printer slot and stops, the picture fully out.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Printmill', 'tagline': 'Prints, straight from your roll', 'mark': 'paper', 'bg': '#3a2e2a', 'ink': '#f7efe6', 'accent': '#e39a5b', 'homeBg': '#faf5ef', 'homeInk': '#3a2e2a'},
    build: (c) {
      final art = SizedBox(
        width: 204,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 34,
            top: 22,
            width: 136,
            height: 170,
            child: Part('pe-print',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: const Color(0xFFFBF6EE), borderRadius: BorderRadius.circular(3)),
                  child: Padding(padding: const EdgeInsets.all(10), child: _warmScene(c, 116, 150)),
                )),
          ),
          Positioned(
            left: 0,
            top: 0,
            width: 204,
            height: 30,
            child: Part('pe-body',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.ink, .16, c.bg), borderRadius: BorderRadius.circular(10)),
                  child: Stack(children: [
                    Positioned(left: 24, right: 24, top: 19, height: 5, child: _box(156, 5, cmix(const Color(0xFF000000), .45, c.bg), BorderRadius.circular(3))),
                    Positioned(
                        right: 14,
                        top: 9,
                        child: Part('pe-led', child: SizedBox(width: 7, height: 7, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))))),
                  ]),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'pe', size: 48, gap: 28);
    },
    intro: (c) => [
      // The print starts inside the slot: it moves down while a clip of the
      // same size uncovers it, so only the part past the slot ever shows.
      _fadeUp('pe-body', 0, 300, 6),
      _fadeIn('pe-led', 120, 240),
      Tk('pe-print', const [
        Kf(t: Tf(y: -170), clip: ClipInset(Len(170), Len(0), Len(0), Len(0))),
        Kf(t: Tf(), clip: ClipInset(Len(0), Len(0), Len(0), Len(0))),
      ], dur: 640, ease: Ease.drawer, delay: 160),
      ..._nameIn('pe', 540),
    ],
  ),

  // 5 — Book Cover -------------------------------------------------------------
  SplashDef(
    id: 'pho-book-cover',
    cat: 'photo',
    sub: 'prints',
    name: 'Book Cover',
    line: 'A closed photo book opens: its cover swings round a fixed spine and lies open beside the first page.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hardleaf', 'tagline': 'Photo books, bound to last', 'mark': 'book', 'bg': '#203a33', 'ink': '#f1ece0', 'accent': '#d9b26a', 'homeBg': '#f7f4ec', 'homeInk': '#203a33'},
    build: (c) {
      const paper = Color(0xFFF4EEE2);
      const rightR = BorderRadius.only(topRight: Radius.circular(6), bottomRight: Radius.circular(6));
      const leftR = BorderRadius.only(topLeft: Radius.circular(6), bottomLeft: Radius.circular(6));
      final page = DecoratedBox(
        decoration: const BoxDecoration(color: paper, borderRadius: rightR),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(borderRadius: BorderRadius.circular(3), child: _warmScene(c, 108, 104)),
            const SizedBox(height: 14),
            _box(64, 6, cmix(c.bg, .30, paper), BorderRadius.circular(3)),
            const SizedBox(height: 8),
            _box(42, 6, cmix(c.bg, .18, paper), BorderRadius.circular(3)),
          ]),
        ),
      );
      final front = DecoratedBox(
        decoration: BoxDecoration(color: c.accent, borderRadius: rightR),
        child: Center(child: c.mark(size: 52, color: c.bg)),
      );
      // The inside of the cover (`rotateY(180deg)` in the HTML): pre-flipped,
      // so the cover's own turn to −180° shows it the right way round.
      final back = Transform.flip(
        flipX: true,
        child: DecoratedBox(
          decoration: BoxDecoration(color: cmix(c.accent, .30, paper), borderRadius: leftR),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: DecoratedBox(
                decoration: BoxDecoration(border: Border.all(color: cmix(c.accent, .70, paper), width: 1.5), borderRadius: BorderRadius.circular(3)),
                child: const SizedBox.expand()),
          ),
        ),
      );
      final art = Part('bc-book',
          child: SizedBox(
            width: 280,
            height: 180,
            // The book's own `perspective: 900px`, origin its centre (the spine).
            child: Perspective(
              depth: 900,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 140, top: 0, width: 136, height: 180, child: page),
                Positioned(
                  left: 140,
                  top: 0,
                  width: 136,
                  height: 180,
                  child: Part.builder('bc-cover', origin: Alignment.centerLeft, builder: (_, v) => Backface(t: v.t, back: back, child: front)),
                ),
                Positioned(left: 136, top: -3, width: 8, height: 186, child: _box(8, 186, cmix(c.accent, .62, const Color(0xFF000000)), BorderRadius.circular(3))),
              ]),
            ),
          ));
      return _col(c, art, pre: 'bc', size: 48, gap: 30);
    },
    intro: (c) => [
      // The closed book sits centred, then drifts left as the cover opens so
      // the open spread ends centred.
      Tk('bc-book', const [Kf(o: 0), Kf(o: 1)], dur: 280, ease: Ease.out),
      Tk('bc-book', const [
        Kf(t: Tf(x: -68, y: 10), off: 0, ease: Ease.out),
        Kf(t: Tf(x: -68, y: 0), off: .3, ease: Ease.inOut),
        Kf(t: Tf(x: 0, y: 0), off: 1),
      ], dur: 860, ease: Ease.linear),
      Tk('bc-cover', const [Kf(t: Tf(rotY: 0)), Kf(t: Tf(rotY: -180))], dur: 600, ease: Ease.inOut, delay: 258),
      ..._nameIn('bc', 540),
    ],
  ),

  // 6 — Instant Develop --------------------------------------------------------
  SplashDef(
    id: 'pho-instant-develop',
    cat: 'photo',
    sub: 'prints',
    name: 'Instant Develop',
    line: 'A square print with an even border develops: its cool grey-blue picture warms into the app\'s colours.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mellowprint', 'tagline': 'Watch your prints come alive', 'mark': 'paper', 'bg': '#ece7df', 'ink': '#2a2622', 'accent': '#de6f45', 'homeBg': '#f8f5f0', 'homeInk': '#2a2622'},
    build: (c) {
      const grey = _Scene(148, 148, sky: Color(0xFFA9B3BF), sun: Color(0xFF8D99A8), far: Color(0xFF78869A), near: Color(0xFF606D80));
      final art = Part('id-print',
          child: Container(
            width: 172,
            height: 172,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFDF9),
              borderRadius: BorderRadius.circular(3),
              // `0 10px 24px …, 0 1px 3px …` in CSS order (the first on top);
              // Flutter paints the first at the bottom, so the list is reversed.
              boxShadow: [cssShadow(0, 1, 3, const Color.fromRGBO(42, 38, 34, .12)), cssShadow(0, 10, 24, const Color.fromRGBO(42, 38, 34, .14))],
            ),
            child: Stack(children: [
              _warmScene(c, 148, 148),
              const Positioned.fill(child: Part('id-grey', child: grey)),
            ]),
          ));
      return _col(c, art, pre: 'id', size: 46, gap: 32);
    },
    intro: (c) => [
      Tk('id-print', const [Kf(o: 0, t: Tf(y: 14, rot: -2)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out),
      // Developing: the cool layer gives way to the warm picture underneath.
      Tk('id-grey', const [Kf(o: 1), Kf(o: 0)], dur: 620, ease: Ease.inOut, delay: 220),
      ..._nameIn('id', 560),
    ],
  ),

  // 7 — Frame Hang -------------------------------------------------------------
  SplashDef(
    id: 'pho-frame-hang',
    cat: 'photo',
    sub: 'prints',
    name: 'Frame Hang',
    line: 'A framed print drops onto its nail and swings a little either side before it hangs straight.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hangwell', 'tagline': 'Framed prints for your walls', 'mark': 'paper', 'bg': '#e9e1d4', 'ink': '#2e2723', 'accent': '#8a5a3c', 'homeBg': '#f8f4ee', 'homeInk': '#2e2723'},
    build: (c) {
      // The frame: 140 × 148, a 9 px border, 14 px padding — its content box
      // is 94 × 102, so the 104 × 112 picture spills 10 px into the right
      // and bottom padding (overflow visible), short of the border.
      final frame = SizedBox(
        width: 140,
        height: 148,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFFBF7F0),
                border: Border.all(color: c.accent, width: 9),
                borderRadius: BorderRadius.circular(2),
                boxShadow: [cssShadow(0, 8, 18, const Color.fromRGBO(46, 39, 35, .18))],
              ),
            ),
          ),
          Positioned(left: 23, top: 23, child: _warmScene(c, 104, 112)),
        ]),
      );
      final art = SizedBox(
        width: 180,
        height: 198,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            // transform-origin: 90px 5px (the nail) of 180 × 198.
            child: Part('fh-swing',
                origin: const Alignment(0, 5 / 198 * 2 - 1),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: SvgPaint(
                      shapes: [SvgShape.path('M40 54 90 5 140 54', stroke: c.ink.withValues(alpha: .55), width: 1.6, cap: StrokeCap.butt)],
                      viewBox: const Rect.fromLTWH(0, 0, 180, 60),
                      width: 180,
                      height: 60,
                    ),
                  ),
                  Positioned(left: 20, top: 50, child: frame),
                ])),
          ),
          Positioned(
              left: 85,
              top: 0,
              child: Part('fh-nail', child: SizedBox(width: 10, height: 10, child: DecoratedBox(decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle))))),
        ]),
      );
      return _col(c, art, pre: 'fh', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('fh-nail', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out),
      Tk('fh-swing', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 60),
      // Drops onto the nail, then a small swing that damps out (4° → 0).
      Tk('fh-swing', const [
        Kf(t: Tf(y: -26, rot: 0), off: 0, ease: Ease.out),
        Kf(t: Tf(y: 0, rot: 4), off: .3, ease: Ease.inOut),
        Kf(t: Tf(y: 0, rot: -2.2), off: .56, ease: Ease.inOut),
        Kf(t: Tf(y: 0, rot: .8), off: .8, ease: Ease.inOut),
        Kf(t: Tf(y: 0, rot: 0), off: 1),
      ], dur: 820, ease: Ease.linear, delay: 60),
      ..._nameIn('fh', 540),
    ],
  ),

  // 8 — Mailer Slide -----------------------------------------------------------
  SplashDef(
    id: 'pho-mailer-slide',
    cat: 'photo',
    sub: 'prints',
    name: 'Mailer Slide',
    line: 'A print slides down into an envelope, the flap folds shut over it and a small seal sets on the tip.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inkpost', 'tagline': 'Prints in the post this week', 'mark': 'paper', 'bg': '#d9e4ea', 'ink': '#1d2b36', 'accent': '#b8403a', 'homeBg': '#f4f7f9', 'homeInk': '#1d2b36'},
    build: (c) {
      const paper = Color(0xFFF8F4EC);
      final inner = cmix(c.ink, .14, paper);
      // A flap: 200 × 74 at the top, transform-origin 50% 0.
      Widget tri(String part, Color fill, [Color? stroke]) => Positioned(
            left: 0,
            top: 0,
            child: Part(part,
                origin: Alignment.topCenter,
                child: SvgPaint(
                  shapes: [SvgShape.path('M3 1H197L108 70Q100 76 92 70Z', fill: fill, stroke: stroke, width: stroke == null ? 0 : 1.5)],
                  viewBox: const Rect.fromLTWH(0, 0, 200, 74),
                  width: 200,
                  height: 74,
                )),
          );
      final art = SizedBox(
        width: 200,
        height: 128,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ms-env',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: inner, borderRadius: BorderRadius.circular(6)))),
                  tri('ms-flap-in', inner),
                ])),
          ),
          Positioned(
            left: 24,
            top: 10,
            child: Part('ms-print',
                child: Container(
                  width: 152,
                  height: 108,
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDF9),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [cssShadow(0, 4, 10, const Color.fromRGBO(29, 43, 54, .14))],
                  ),
                  child: _warmScene(c, 138, 94),
                )),
          ),
          Positioned.fill(
            child: Part('ms-front',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: paper,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [cssShadow(0, 10, 24, const Color.fromRGBO(29, 43, 54, .14))],
                  ),
                  child: SvgPaint(
                    shapes: [SvgShape.path('M4 124 84 66M196 124 116 66', stroke: c.ink.withValues(alpha: .14), width: 1.5)],
                    viewBox: const Rect.fromLTWH(0, 0, 200, 128),
                    width: 200,
                    height: 128,
                  ),
                )),
          ),
          tri('ms-flap', paper, cmix(c.ink, .16, paper)),
          Positioned(
            left: 84,
            top: 52,
            child: Part('ms-seal',
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                  child: c.mark(size: 18, color: paper),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'ms', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('ms-env', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      Tk('ms-front', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      // The inner flap stands open from the start (scaleY −1 points it up).
      Tk('ms-flap-in', [
        const Kf(t: Tf(sy: -1), off: 0, ease: Ease.linear),
        Kf(t: const Tf(sy: -1), off: .65, ease: Ease.cb(.5, 0, .9, .5)),
        const Kf(t: Tf(sy: 0), off: 1),
      ], dur: 600, ease: Ease.linear, delay: 20),
      // The print hangs above, then slides in behind the front.
      Tk('ms-print', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 40),
      Tk('ms-print', const [Kf(t: Tf(y: -118)), Kf(t: Tf())], dur: 360, ease: Ease.inOut, delay: 100),
      // …the flap passes edge-on and folds down over the front.
      Tk('ms-flap', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 220, ease: Ease.cb(.1, .5, .3, 1), delay: 620),
      Tk('ms-seal', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: 720),
      ..._nameIn('ms', 560),
    ],
  ),

  // 9 — Size Steps -------------------------------------------------------------
  SplashDef(
    id: 'pho-size-steps',
    cat: 'photo',
    sub: 'prints',
    name: 'Size Steps',
    line: 'Three print-size outlines grow out of one corner, each nesting the last; the biggest is labelled with its size.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Sizewise', 'tagline': 'Every print size, one tap', 'mark': 'paper', 'sale': '8×10', 'bg': '#121417', 'ink': '#eef0f2', 'accent': '#7fc4b0', 'homeBg': '#f4f6f7', 'homeInk': '#121417'},
    build: (c) {
      Widget box(String part, double w, double h, Color stroke, Color? fill) => Positioned(
            left: 0,
            bottom: 0,
            child: Part(part,
                origin: Alignment.bottomLeft,
                child: Container(
                  width: w,
                  height: h,
                  decoration: BoxDecoration(color: fill, border: Border.all(color: stroke, width: 2), borderRadius: BorderRadius.circular(4)),
                )),
          );
      final art = SizedBox(
        width: 160,
        height: 128,
        child: Stack(clipBehavior: Clip.none, children: [
          box('ss-l', 160, 128, c.accent, cmix(c.accent, .08, c.bg)),
          box('ss-m', 110, 88, cmix(c.ink, .55, c.bg), null),
          box('ss-s', 66, 52, cmix(c.ink, .35, c.bg), cmix(c.ink, .10, c.bg)),
          Positioned(
            right: 10,
            top: 9,
            child: Part('ss-label', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 15, weight: FontWeight.w600, height: 1, ls: .02, color: c.accent))),
          ),
        ]),
      );
      return _col(c, art, pre: 'ss', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      // Each outline grows from the one before it (shared corner): small,
      // then medium from small, then large from medium. Scales as the HTML's
      // toFixed(3): .6, 66 / 110 = .600, 110 / 160 = .688.
      const steps = [('ss-s', .6, 0), ('ss-m', .6, 140), ('ss-l', .688, 280)];
      return [
        for (final (s, k, d) in steps) ...[
          Tk(s, [Kf(t: Tf(s: k)), const Kf(t: Tf(s: 1))], dur: 440, ease: Ease.out, delay: d),
          Tk(s, const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: d),
        ],
        _fadeUp('ss-label', 520, 280, 4),
        ..._nameIn('ss', 540),
      ];
    },
  ),

  // 10 — Spread Open -----------------------------------------------------------
  SplashDef(
    id: 'pho-spread-open',
    cat: 'photo',
    sub: 'prints',
    name: 'Spread Open',
    line: 'A photo book\'s two pages part from the spine and lie flat in an open spread.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Leafbound', 'tagline': 'Your year, in one album', 'mark': 'book', 'bg': '#efe8f1', 'ink': '#2b2133', 'accent': '#7a5ea8', 'homeBg': '#faf7fb', 'homeInk': '#2b2133'},
    build: (c) {
      const paper = Color(0xFFFFFCF8);
      const shade = Color.fromRGBO(43, 33, 51, .14), clear = Color.fromRGBO(43, 33, 51, 0);
      // The shade along the spine: 26 px, darkest at the spine.
      Widget gutter(bool right) => Positioned(
            top: 0,
            bottom: 0,
            left: right ? null : 0,
            right: right ? 0 : null,
            width: 26,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: right ? Alignment.centerRight : Alignment.centerLeft, end: right ? Alignment.centerLeft : Alignment.centerRight, colors: const [shade, clear]),
              ),
            ),
          );
      Widget tile(double x, double y, double w, double h, double p) =>
          Positioned(left: x, top: y, child: _box(w, h, cmix(c.accent, p / 100, paper), BorderRadius.circular(2)));
      Widget leaf(String part, double left, BorderRadius r, Alignment origin, List<Widget> children) => Positioned(
            left: left,
            top: 4,
            child: Part(part,
                origin: origin,
                child: ClipRRect(
                  borderRadius: r,
                  child: SizedBox(width: 130, height: 168, child: ColoredBox(color: paper, child: Stack(children: children))),
                )),
          );
      final art = SizedBox(
        width: 268,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('so-board', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(6))))),
          leaf('so-l', 4, const BorderRadius.only(topLeft: Radius.circular(3), bottomLeft: Radius.circular(3)), Alignment.centerRight, [
            Positioned(left: 14, top: 16, child: ClipRRect(borderRadius: BorderRadius.circular(2), child: _warmScene(c, 100, 96))),
            tile(14, 124, 46, 30, 30),
            tile(66, 124, 48, 30, 48),
            gutter(true),
          ]),
          leaf('so-r', 134, const BorderRadius.only(topRight: Radius.circular(3), bottomRight: Radius.circular(3)), Alignment.centerLeft, [
            tile(16, 16, 100, 62, 40),
            tile(16, 86, 48, 68, 62),
            tile(70, 86, 46, 68, 24),
            gutter(false),
          ]),
        ]),
      );
      return _col(c, art, pre: 'so', size: 48, gap: 30);
    },
    intro: (c) {
      Tk page(String part, int d) => Tk(part, const [
            Kf(t: Tf(y: -5, sx: 0), off: 0, ease: Ease.out),
            Kf(t: Tf(y: -3, sx: .96), off: .7, ease: Ease.inOut),
            Kf(t: Tf(y: 0, sx: 1), off: 1),
          ], dur: 640, ease: Ease.linear, delay: d);
      return [
        Tk('so-board', const [Kf(o: 0, t: Tf(sx: .06)), Kf(o: 1, t: Tf(sx: 1))], dur: 560, ease: Ease.out),
        page('so-l', 80),
        page('so-r', 80),
        Tk('so-l', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 80),
        Tk('so-r', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 80),
        ..._nameIn('so', 540),
      ];
    },
  ),
];
