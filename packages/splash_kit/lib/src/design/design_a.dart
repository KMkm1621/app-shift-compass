// Design and art splashes A (variants/dsn-a.js) — drawing & painting,
// graphic design. Frame 0 is background only, intro ≤ 1000 ms, one idea
// each, the name lands last and holds still. Every colour comes from the
// args (accent, bg, ink or mixes of them).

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

// ---- Local helpers (the dsn-a.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);

/// dsn-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// dsn-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// dsn-a.js `draw` (dasharray `1 1` → the engine's `1 2`, offset 1.02 → 0).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// dsn-a.js `drawWide`: dasharray `1 3`, offset 1.3 → 0 (the long gap keeps
/// a wide round cap off the path on frame 0). Carried by `Kf(v:)`; read it
/// with [_wideDash].
Tk _drawWide(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.dashMove(part, 1.3, 0, delay, dur, ease);

/// The stroke [_drawWide] moves: dash `1 3` on pathLength 1, offset [v]
/// (1.3 at rest = not drawn yet).
SvgShape _wideDash(String d, PartValues v, {required Color stroke, required double width}) =>
    SvgShape.path(d, stroke: stroke, width: width, join: StrokeJoin.miter, dash: const [1, 3], dashOffset: v.v ?? 1.3, pathLength: 1);

/// dsn-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// dsn-a.js `flash`: a fade that comes and goes on one opacity track.
Tk _flash(String part, num delay, int dur, [double peak = 1, double inAt = .2, double outAt = .7]) => Tk(
    part,
    [
      const Kf(o: 0, off: 0, ease: Ease.out),
      Kf(o: peak, off: inAt),
      Kf(o: peak, off: outAt, ease: Ease.exit),
      const Kf(o: 0, off: 1),
    ],
    dur: dur,
    ease: Ease.linear,
    delay: delay);

/// dsn-a.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font] '' =
/// Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) {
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

/// dsn-a.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// dsn-a.js `markW(c, w, {size, color})`: the app's mark with every stroke
/// [w] wide (`c.mark(strokeWidth:)`). With [pre] each piece is its own part
/// (`c.markPieces`: `<pre><i>`, read for its draw), so `.x [pathLength]` can
/// be drawn in turn; the monogram's letter (no stroke-width) is left as it is.
Widget _markW(SplashCtx c, double w, {required double size, required Color color, String? pre}) =>
    pre == null ? c.mark(size: size, color: color, strokeWidth: w) : c.markPieces(pre, size: size, color: color, strokeWidth: w);

Widget _box(double w, double h, Color color, {BorderRadius r = BorderRadius.zero, List<BoxShadow>? shadow}) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r, boxShadow: shadow)));

// ---- Shapes -----------------------------------------------------------------

const _bsMain = 'M30 58C82 42 142 40 196 44S258 52 272 40';
const _bsDry1 = 'M44 30C102 22 164 20 232 26';
const _bsDry2 = 'M66 80C124 74 192 72 252 64';
const _ssLine = 'M6 18C26 6 48 2 52 12S38 27 37 17 82 13 132 18 238 21 274 6';
const _bhCurve = 'M10 12C80 -22 180 40 250 8';

/// Ink Bloom's blob: `border-radius: 52% 48% 46% 54% / 50% 56% 44% 50%` on a
/// [d] square.
BorderRadius _blob(double d) => cssEllipticalRadii(d, d, [.52 * d, .48 * d, .46 * d, .54 * d], [.50 * d, .56 * d, .44 * d, .50 * d]);

final List<SplashDef> designA = [
  // ===================== DRAWING & PAINTING ===================================

  // 1 — Brush Swash ------------------------------------------------------------
  SplashDef(
    id: 'dsn-brush-swash',
    cat: 'design',
    sub: 'drawing',
    name: 'Brush Swash',
    line: 'One thick brush stroke sweeps across the screen with two dry-brush streaks beside it, then the name lands on the paint.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Swashery', 'tagline': 'Paint without the mess', 'mark': 'leaf', 'bg': '#faf5ec', 'ink': '#1f1a16', 'accent': '#f2a541', 'homeBg': '#fdfaf4', 'homeInk': '#1f1a16'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 300, 96);
      Widget dry(String part, String d, double op) => Positioned.fill(
          child: Part.builder(part,
              builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: c.accent, width: 3, opacity: op, join: StrokeJoin.miter)])));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 300,
            height: 96,
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
              Positioned.fill(child: Part.builder('bs-main', builder: (_, v) => SvgPaint(viewBox: vb, shapes: [_wideDash(_bsMain, v, stroke: c.accent, width: 42)]))),
              dry('bs-dry1', _bsDry1, .6),
              dry('bs-dry2', _bsDry2, .45),
              Part('bs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
            ]),
          ),
          const SizedBox(height: 10),
          Part('bs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _drawWide('bs-main', 0, 480, Ease.inOut),
      _draw('bs-dry1', 90, 420, Ease.out),
      _draw('bs-dry2', 150, 420, Ease.out),
      Tk('bs-word', const [Kf(o: 0, t: Tf(y: 6, s: .97)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 420),
      _fadeUp('bs-tag', 530, 300, 6),
    ],
  ),

  // 2 — Pencil Trace -----------------------------------------------------------
  SplashDef(
    id: 'dsn-pencil-trace',
    cat: 'design',
    sub: 'drawing',
    name: 'Pencil Trace',
    line: 'The logo is sketched in a pencil-thin line, then a broad colour fill fades in under it, a touch off-register like hand colouring.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Leadline', 'tagline': 'Sketch first, then colour', 'mark': 'leaf', 'bg': '#f4f1ea', 'ink': '#2a2a2e', 'accent': '#8cbf8f', 'homeBg': '#faf8f3', 'homeInk': '#2a2a2e'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 4, top: 4, child: Part('pt-fill', child: _markW(c, 8, size: 120, color: c.accent))),
          Positioned(left: 0, top: 0, child: _markW(c, 1.1, size: 120, color: c.ink, pre: 'pt-l')),
        ]),
      );
      return _col(c, art, pre: 'pt', size: 48, gap: 30);
    },
    intro: (c) {
      // `.pt-line [pathLength]`: every piece that draws on, 80 ms apart.
      final slots = Mark.isImageLogo(c.a.mark) ? const <int?>[] : Mark.drawSlots(c.a.mark);
      return [
        for (var i = 0; i < slots.length; i++)
          if (slots[i] != null) _draw('pt-l$i', slots[i]! * 80, 560, Ease.inOut),
        Tk('pt-fill', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 400),
        ..._nameIn('pt', 520),
      ];
    },
  ),

  // 3 — Ink Bloom --------------------------------------------------------------
  SplashDef(
    id: 'dsn-ink-bloom',
    cat: 'design',
    sub: 'drawing',
    name: 'Ink Bloom',
    line: 'A drop of ink lands, holds a beat, then blooms out into a soft blob that sharpens and carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inkmere', 'tagline': 'Ink that moves like ink', 'mark': 'spark', 'bg': '#f6f2ea', 'ink': '#1c2240', 'accent': '#2b3a8c', 'homeBg': '#fbf9f4', 'homeInk': '#1c2240'},
    build: (c) {
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          // inset: -14px → a 178 square.
          Positioned(
            left: -14,
            top: -14,
            width: 178,
            height: 178,
            child: Part('ib-bleed',
                child: ClipRRect(
                    borderRadius: _blob(178),
                    child: RadialGlow(colors: [cmix(c.accent, .26, transparent), c.accent.withValues(alpha: 0)], stops: const [.78, 1]))),
          ),
          Positioned.fill(
            child: Part('ib-blob',
                child: ClipRRect(
                    borderRadius: _blob(150),
                    child: RadialGlow.circleAt(colors: [cmix(c.accent, .78, c.bg), c.accent], stops: const [0, .62], at: const Offset(.42, .38)))),
          ),
          Part('ib-mark', child: c.mark(size: 70, color: c.bg)),
        ]),
      );
      return _col(c, art, pre: 'ib', size: 50, gap: 34);
    },
    intro: (c) {
      // The drop (to 9 %), a short hold, then the bloom out to the full blob.
      Tk bloom(String part, int delay) => Tk(
          part,
          const [
            Kf(clip: ClipCircle(Len.pct(0)), off: 0, ease: Ease.out),
            Kf(clip: ClipCircle(Len.pct(.09)), off: .18),
            Kf(clip: ClipCircle(Len.pct(.09)), off: .28, ease: Ease.out),
            Kf(clip: ClipCircle(Len.pct(.75)), off: 1),
          ],
          dur: 700,
          ease: Ease.linear,
          delay: delay);
      return [
        bloom('ib-blob', 0),
        bloom('ib-bleed', 70),
        Tk('ib-blob', const [Kf(blur: 7, t: Tf(s: .94)), Kf(blur: 0, t: Tf(s: 1))], dur: 560, ease: Ease.out, delay: 160),
        Tk('ib-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 420),
        ..._nameIn('ib', 540),
      ];
    },
  ),

  // 4 — Watercolour Wash -------------------------------------------------------
  SplashDef(
    id: 'dsn-watercolour-wash',
    cat: 'design',
    sub: 'drawing',
    name: 'Watercolour Wash',
    line: 'Three soft, see-through washes drift together from three sides; where they overlap the colour deepens into the accent.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Washbrook', 'tagline': 'Wet edges, every time', 'mark': 'leaf', 'bg': '#fbf8f3', 'ink': '#2a2433', 'accent': '#d9577a', 'homeBg': '#fdfbf8', 'homeInk': '#2a2433'},
    build: (c) {
      // Each wash: a 132 circle, `mix-blend-mode: multiply`, a radial
      // gradient (circle = farthest-corner) of the accent at 62 % → 44 % (52 %)
      // → 0 (71 %). The art box is `isolation: isolate` (the BlendGroup).
      const centres = [(90.0, 70.0), (142.0, 70.0), (116.0, 114.0)];
      final colors = [cmix(c.accent, .62, transparent), cmix(c.accent, .44, transparent), c.accent.withValues(alpha: 0)];
      final art = SizedBox(
        width: 232,
        height: 184,
        child: BlendGroup(
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < centres.length; i++)
              Positioned(
                left: centres[i].$1 - 66,
                top: centres[i].$2 - 66,
                width: 132,
                height: 132,
                child: Builder(builder: (ctx) {
                  final v = Part.valuesOf(ctx, 'ww-blob$i');
                  return BlendLayer(
                    mode: BlendMode.multiply,
                    values: v,
                    child: ClipOval(child: RadialGlow.circleAt(colors: colors, stops: const [0, .52, .71])), // the blur: BlendLayer applies it
                  );
                }),
              ),
          ]),
        ),
      );
      return _col(c, art, pre: 'ww', font: 'sans', size: 44, gap: 20);
    },
    intro: (c) {
      const from = [Tf(x: -42, y: -18, s: .9), Tf(x: 42, y: -18, s: .9), Tf(x: 0, y: 44, s: .9)];
      return [
        for (var i = 0; i < 3; i++)
          Tk('ww-blob$i', [Kf(o: 0, t: from[i], blur: 5), const Kf(o: 1, t: Tf(), blur: 0)], dur: 680, ease: Ease.out, delay: i * 70),
        ..._nameIn('ww', 500),
      ];
    },
  ),

  // 5 — Layer Stack ------------------------------------------------------------
  SplashDef(
    id: 'dsn-layer-stack',
    cat: 'design',
    sub: 'drawing',
    name: 'Layer Stack',
    line: 'Four paper layers slide up one after another, turning straight as they settle into a neat deck; the name sits on the top sheet.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Plystack', 'tagline': 'Every layer, in order', 'mark': 'paper', 'bg': '#e8e4dc', 'ink': '#1e2230', 'accent': '#3e6ae0', 'homeBg': '#f6f4f0', 'homeInk': '#1e2230'},
    build: (c) {
      final fills = [cmix(c.accent, .30, c.bg), cmix(c.accent, .58, c.bg), c.accent, cmix(c.bg, .25, _white)];
      final shadow = [cssShadow(0, 2, 10, cmix(c.ink, .10, transparent))];
      // `.sp-center` > a 264 × 168 box with margin-top 27 (the margin box is
      // centred, so the box sits 13.5 px below the middle).
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 27),
          child: SizedBox(
            width: 264,
            height: 168,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < fills.length; i++)
                Positioned(
                  left: 0,
                  top: (3 - i) * -9.0,
                  width: 264,
                  height: 168,
                  child: Part('ls-sheet$i', child: _box(264, 168, fills[i], r: BorderRadius.circular(14), shadow: shadow)),
                ),
              Positioned.fill(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Part('ls-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 40))),
                    const SizedBox(height: 10),
                    Part('ls-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      );
    },
    intro: (c) {
      const turn = [-7.0, 5.0, -4.0, 3.0];
      return [
        for (var i = 0; i < 4; i++)
          Tk('ls-sheet$i', [Kf(o: 0, t: Tf(y: 70.0 + i * 10, rot: turn[i])), const Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: i * 70),
        ..._nameIn('ls', 500),
      ];
    },
  ),

  // 6 — Smudge Reveal ----------------------------------------------------------
  SplashDef(
    id: 'dsn-smudge-reveal',
    cat: 'design',
    sub: 'drawing',
    name: 'Smudge Reveal',
    line: 'A soft charcoal smudge passes left to right; behind it the logo is wiped clear and sharpens, like a finger clearing the paper.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Smudgery', 'tagline': 'Charcoal, chalk and pastel', 'mark': 'star', 'bg': '#ece8e1', 'ink': '#24211e', 'accent': '#7a4a8c', 'homeBg': '#f6f4f0', 'homeInk': '#24211e'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('sm-mark', child: c.mark(size: 120, color: c.accent))),
          // A 72 × 152 oval (border-radius 50 %; the closest-side gradient
          // is clear at its edge already).
          Positioned(
            left: -36,
            top: -16,
            width: 72,
            height: 152,
            child: Part('sm-band', child: RadialGlow(colors: [cmix(c.ink, .26, transparent), c.ink.withValues(alpha: 0)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'sm', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('sm-mark', [Kf(clip: ClipInset.pct(-.1, 1.1, -.1, -.1)), Kf(clip: ClipInset.pct(-.1, -.1, -.1, -.1))], dur: 580, ease: Ease.inOut),
      Tk('sm-mark', const [Kf(blur: 6), Kf(blur: 0)], dur: 640, ease: Ease.out),
      // The smudge rides the wipe's edge (same curve), on one opacity track.
      Tk('sm-band', const [Kf(t: Tf()), Kf(t: Tf(x: 132))], dur: 580, ease: Ease.inOut),
      _flash('sm-band', 0, 640, 1, .15, .6),
      ..._nameIn('sm', 540),
    ],
  ),

  // 7 — Signature Swash --------------------------------------------------------
  SplashDef(
    id: 'dsn-signature-swash',
    cat: 'design',
    sub: 'drawing',
    name: 'Signature Swash',
    line: 'A flowing script line with one small loop writes itself left to right under where the name will be, then the name settles onto it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Loopscript', 'tagline': 'Lettering by hand', 'mark': 'leaf', 'bg': '#17212b', 'ink': '#f3ede3', 'accent': '#e2b46c', 'homeBg': '#f8f5ef', 'homeInk': '#17212b'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(clipBehavior: Clip.none, children: [
          // The 280 × 28 line hangs from the word's bottom (top: 100 % of the
          // 52 px line box), centred on it (left 50 %, margin-left −140).
          Positioned(
            left: 0,
            right: 0,
            top: 52,
            height: 28,
            child: OverflowBox(
              minWidth: 280,
              maxWidth: 280,
              child: Part.builder('ss-line',
                  builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 280, 28), width: 280, height: 28, draw: v.draw, shapes: [SvgShape.path(_ssLine, stroke: c.accent, width: 3)])),
            ),
          ),
          Part('ss-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
        ]),
        const SizedBox(height: 30),
        Part('ss-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) => [
      _draw('ss-line', 0, 640, Ease.inOut),
      _fadeUp('ss-word', 460, 400, 12),
      _fadeUp('ss-tag', 580, 320, 6),
    ],
  ),

  // ===================== GRAPHIC DESIGN =======================================

  // 8 — Bezier Handles ---------------------------------------------------------
  SplashDef(
    id: 'dsn-bezier-handles',
    cat: 'design',
    sub: 'graphics',
    name: 'Bezier Handles',
    line: 'A curve draws while its two handles swing into place on their anchors; the handles fade and the curve stays as the name’s underline.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tangentry', 'tagline': 'Vector work, made calm', 'mark': 'wave', 'bg': '#101522', 'ink': '#eef1f7', 'accent': '#7c9cff', 'homeBg': '#f4f6fb', 'homeInk': '#101522'},
    build: (c) {
      // Anchors A(10,12), B(250,8); control points C1(80,-22), C2(180,40).
      const vb = Rect.fromLTWH(0, 0, 260, 18);
      Widget handle(String part, double ax, double ay, double px, double py) => Positioned.fill(
            child: Part(part,
                // transform-origin: ax ay (px of the 260 × 18 box).
                origin: Alignment(ax / 130 - 1, ay / 9 - 1),
                child: SvgPaint(viewBox: vb, width: 260, height: 18, shapes: [
                  SvgShape.path('M$ax ${ay}L$px $py', stroke: c.ink, width: 1.5, opacity: .55, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  SvgShape.circle(px, py, 5, fill: c.bg, stroke: c.accent, width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ])),
          );
      SvgShape anchor(double x, double y) => SvgShape.rect(x - 4.5, y - 4.5, 9, 9, fill: c.accent);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('bh-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 48))),
          const SizedBox(height: 6),
          SizedBox(
            width: 260,
            height: 18,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                  child: Part.builder('bh-curve',
                      builder: (_, v) =>
                          SvgPaint(viewBox: vb, width: 260, height: 18, draw: v.draw, shapes: [SvgShape.path(_bhCurve, stroke: c.accent, width: 4, join: StrokeJoin.miter)]))),
              Positioned.fill(
                child: Part('bh-tools',
                    child: Stack(clipBehavior: Clip.none, children: [
                      handle('bh-h1', 10, 12, 80, -22),
                      handle('bh-h2', 250, 8, 180, 40),
                      Positioned.fill(child: SvgPaint(viewBox: vb, width: 260, height: 18, shapes: [anchor(10, 12), anchor(250, 8)])),
                    ])),
              ),
            ]),
          ),
          const SizedBox(height: 6),
          Part('bh-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _flash('bh-tools', 0, 780, 1, .12, .72),
      Tk('bh-h1', const [Kf(t: Tf(rot: -48)), Kf(t: Tf(rot: 0))], spring: Spring.soft, delay: 40),
      Tk('bh-h2', const [Kf(t: Tf(rot: 48)), Kf(t: Tf(rot: 0))], spring: Spring.soft, delay: 110),
      _draw('bh-curve', 60, 560, Ease.inOut),
      ..._nameIn('bh', 560),
    ],
  ),

  // 9 — Artboard Snap ----------------------------------------------------------
  SplashDef(
    id: 'dsn-artboard-snap',
    cat: 'design',
    sub: 'graphics',
    name: 'Artboard Snap',
    line: 'An artboard outline draws with its size label, four corner brackets snap onto it with a small overshoot, and the logo appears inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Boardline', 'tagline': 'Layouts that line up', 'mark': 'arch', 'sale': '1080 × 1350', 'bg': '#1b1d22', 'ink': '#f2f2f0', 'accent': '#9be8c4', 'homeBg': '#f5f5f3', 'homeInk': '#1b1d22'},
    build: (c) {
      const w = 148.0, h = 185.0, l = 18.0;
      const vb = Rect.fromLTWH(0, 0, w, h);
      String corner(int i) {
        final x = i.isOdd ? w : 0.0, y = i > 1 ? h : 0.0, sx = i.isOdd ? -1 : 1, sy = i > 1 ? -1 : 1;
        return 'M$x ${y + sy * l}V${y}H${x + sx * l}';
      }

      final art = SizedBox(
        width: w,
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: -24,
            child: Part('ab-label', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 12, weight: FontWeight.w500, color: c.muted, height: 16 / 12), align: TextAlign.left)),
          ),
          Positioned.fill(child: Part('ab-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(0, 0, w, h, fill: c.ink, opacity: .05)]))),
          // A `<rect>` (butt caps, miter joins) drawn with dasharray `1 2`:
          // even when drawn its start corner is a dash end, not a join.
          Positioned.fill(
              child: Part.builder('ab-frame',
                  builder: (_, v) => SvgPaint(viewBox: vb, shapes: [
                        SvgShape.rect(0, 0, w, h,
                            stroke: c.ink, width: 1.5, opacity: .4, cap: StrokeCap.butt, join: StrokeJoin.miter, dash: Moves.lineDash, dashOffset: 1 - v.draw, pathLength: 1),
                      ]))),
          for (var i = 0; i < 4; i++) Positioned.fill(child: Part('ab-c$i', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(corner(i), stroke: c.accent, width: 3.5)]))),
          Positioned(left: (w - 72) / 2, top: (h - 72) / 2, child: Part('ab-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ab', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      const out = [(-12.0, -12.0), (12.0, -12.0), (-12.0, 12.0), (12.0, 12.0)];
      return [
        _draw('ab-frame', 0, 440, Ease.inOut),
        _fadeIn('ab-fill', 360, 260),
        _fadeIn('ab-label', 120, 280),
        for (var i = 0; i < 4; i++) Tk('ab-c$i', [Kf(o: 0, t: Tf(x: out[i].$1, y: out[i].$2)), const Kf(o: 1, t: Tf())], dur: 380, ease: Ease.pop, delay: 300 + i * 40),
        Tk('ab-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 440),
        ..._nameIn('ab', 560),
      ];
    },
  ),

  // 10 — Grid to Layout --------------------------------------------------------
  SplashDef(
    id: 'dsn-grid-layout',
    cat: 'design',
    sub: 'graphics',
    name: 'Grid to Layout',
    line: 'A six-column grid fades in, three blocks slide onto it and snap to its columns, then the grid fades and leaves a clean layout above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Guttermark', 'tagline': 'Grids that do the work', 'mark': 'paper', 'bg': '#f2f0eb', 'ink': '#1b1b1f', 'accent': '#e0573b', 'homeBg': '#faf9f6', 'homeInk': '#1b1b1f'},
    build: (c) {
      final r6 = BorderRadius.circular(6);
      final art = SizedBox(
        width: 240,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 6; i++) Positioned(left: i * 42.0, top: -10, child: Part('gl-col$i', child: _box(30, 170, cmix(c.accent, .14, transparent)))),
          Positioned(left: 0, top: 0, child: Part('gl-b0', child: _box(240, 32, c.ink, r: r6))),
          Positioned(left: 0, top: 44, child: Part('gl-b1', child: _box(156, 106, c.accent, r: r6))),
          Positioned(left: 168, top: 44, child: Part('gl-b2', child: _box(72, 106, cmix(c.ink, .16, c.bg), r: r6))),
        ]),
      );
      return _col(c, art, pre: 'gl', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      const from = [Tf(y: -18), Tf(x: -22), Tf(x: 22)];
      return [
        for (var i = 0; i < 6; i++) _flash('gl-col$i', i * 30, 760, 1, .2, .62),
        for (var i = 0; i < 3; i++) Tk('gl-b$i', [Kf(o: 0, t: from[i]), const Kf(o: 1, t: Tf())], spring: Spring.snappy, delay: 160 + i * 70),
        ..._nameIn('gl', 540),
      ];
    },
  ),
];
