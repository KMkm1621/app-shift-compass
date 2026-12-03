// Games splashes A (variants/gam-a.js) — puzzle and word games. Clever and
// satisfying: juicy where it fits (squash, overshoot), finished and still by
// ~850 ms; a "clear" is a soft colour wash, never a white-out. Frame 0 is
// background only, the name lands last and holds still.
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

// ---- Local helpers (the gam-a.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// gam-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// gam-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// gam-a.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// gam-a.js `blurIn` (default 340 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// gam-a.js `pop`: in small, a touch past full size, back to rest.
Tk _pop(String part, num delay, [int dur = 300, double from = .6]) => Tk(part, [
      Kf(o: 0, t: Tf(s: from), off: 0, ease: Ease.out),
      const Kf(o: 1, t: Tf(s: 1.12), off: .55, ease: Ease.inOut),
      const Kf(o: 1, t: Tf(), off: 1),
    ], dur: dur, ease: Ease.linear, delay: delay);

/// gam-a.js `col`: an object, the name (margin-top [gap]), the tagline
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

/// gam-a.js `nameIn`: the name blurs in, the tagline rises 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 320), _fadeUp('$pre-tag', d + 80, 280, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

/// A name spelt in pieces (`data-role="name"`): engine.js `fitName` zooms
/// it down as one piece (CSS `zoom`, margins too) when an app's name other
/// than the design's [sample] would be wider than 358 ([w] = its extent).
double _zoomFor(SplashCtx c, String sample, double w) => nameZoom(c.a.brand, sample, w);

/// CSS `zoom: k` on [child] laid out at [w] × [h].
Widget _zoom(Widget child, double k, double w, double h) => CssZoom(k: k, width: w, height: h, child: child);

/// The letters of the name as `tileRow` lays them out: a tile per letter
/// (index among tiles) or a gap for a space.
List<String> _letters(String brand) => brand.characters.toList();

/// The row's width: each tile [w] + [gap] (its two half margins), a space
/// `Math.round(w * .45)`.
double _rowWidth(String brand, double w, double gap) =>
    _letters(brand).fold(0.0, (s, ch) => s + (ch == ' ' ? jsRound(w * .45) : w + gap));

/// gam-a.js `tileRow`: one tile per letter; [tile] builds tile n's box.
Widget _tileRow(SplashCtx c, {required double w, required double h, required double gap, required Widget Function(int n, String ch) tile}) {
  final kids = <Widget>[];
  var n = 0;
  for (final ch in _letters(c.a.brand)) {
    if (ch == ' ') {
      kids.add(SizedBox(width: jsRound(w * .45).toDouble(), height: h));
      continue;
    }
    kids.add(Padding(padding: EdgeInsets.symmetric(horizontal: gap / 2), child: SizedBox(width: w, height: h, child: tile(n, ch))));
    n++;
  }
  return Row(mainAxisSize: MainAxisSize.min, children: kids);
}

int _tileCount(String brand) => _letters(brand).where((ch) => ch != ' ').length;

// ---- Piece Click ------------------------------------------------------------

const _jig = 'M20 20H40C40 12 44 8 50 8S60 12 60 20H80V80H20V60C12 60 8 56 8 50S12 40 20 40Z';
const _jigBox = Rect.fromLTWH(0, 0, 100, 100);

// ---- Crossword ----------------------------------------------------------------

/// The crossword's words: across (the name's letters), down (the first
/// category, no spaces, ≤ 6 letters), the shared letter's index in each
/// ([di] −1: no shared letter, the middle cell [ai] lights alone).
({List<String> across, List<String> down, int di, int ai}) _cw(SplashArgs a) {
  final across = _letters(a.brand);
  final cats = a.categories;
  final first = cats.isEmpty ? '' : cats.first.replaceAll(RegExp(r'\s+'), '');
  final down = first.characters.take(6).toList();
  var di = -1, ai = -1;
  for (var j = down.length - 1; j >= 0 && di < 0; j--) {
    final k = across.indexWhere((ch) => ch != ' ' && ch.toLowerCase() == down[j].toLowerCase());
    if (k >= 0) {
      di = j;
      ai = k;
    }
  }
  if (ai < 0) ai = (across.length - 1) ~/ 2;
  return (across: across, down: down, di: di, ai: ai);
}

final List<SplashDef> gamesA = [
  // ===================== PUZZLE ===============================================

  // 1 — Line Clear -------------------------------------------------------------
  SplashDef(
    id: 'gam-line-clear',
    cat: 'games',
    sub: 'puzzle',
    name: 'Line Clear',
    line: 'Five blocks drop into a row and squash as they land; the full row clears under a soft accent wash and leaves the logo behind.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rowbreak', 'tagline': 'Clear a line, then another', 'mark': 'monogram', 'bg': '#1b2a4a', 'ink': '#ffffff', 'accent': '#ff9f6e', 'homeBg': '#f5f6fa', 'homeInk': '#1b2a4a'},
    build: (c) {
      const tint = [62, 82, 100, 82, 62];
      final r14 = BorderRadius.circular(14);
      final art = SizedBox(
        width: 224,
        height: 84,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: -8, right: -8, top: 14, height: 56, child: Part('lc-well', child: _box(240, 56, cmix(c.ink, .07, transparent), r14))),
          Positioned(left: -8, right: -8, top: 14, height: 56, child: Part('lc-wash', child: _box(240, 56, cmix(c.accent, .42, transparent), r14))),
          for (var i = 0; i < tint.length; i++)
            Positioned(
              left: i * 46.0,
              top: 22,
              width: 40,
              height: 40,
              child: Part('lc-b$i',
                  origin: Alignment.bottomCenter,
                  child: Part('lc-i$i',
                      child: Stack(children: [
                        _box(40, 40, cmix(c.accent, tint[i] / 100, c.bg), BorderRadius.circular(9)),
                        const Positioned.fill(child: InsetShadow(y: -4, color: Color.fromRGBO(0, 0, 0, .14), radius: 9)),
                      ]))),
            ),
          Positioned(left: 78, top: 8, child: Part('lc-mark', child: c.mark(size: 68, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'lc', font: 'grotesk', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('lc-well', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .3), Kf(o: 1, off: .68, ease: Ease.out), Kf(o: 0, off: 1)], dur: 820, ease: Ease.linear),
      for (var i = 0; i < 5; i++) ...[
        // Drops in, squashes on landing, settles.
        Tk('lc-b$i', const [
          Kf(o: 0, t: Tf(y: -110), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: 1.08, sy: .86), off: .62, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: .97, sy: 1.03), off: .82, ease: Ease.inOut),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 300, ease: Ease.linear, delay: 20 + i * 50),
        // The row clears (inner tile, so the drop's fill does not fight it).
        Tk('lc-i$i', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(s: .55))], dur: 200, ease: Ease.out, delay: 480 + (i - 2).abs() * 30),
      ],
      // The wash: sweeps across once, then fades (a colour change, not a flash).
      Tk('lc-wash', const [
        Kf(o: 0, clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 14), off: 0, ease: Ease.inOut),
        Kf(o: 1, clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 14), off: .5, ease: Ease.out),
        Kf(o: 0, clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 14), off: 1),
      ], dur: 380, ease: Ease.linear, delay: 380),
      _pop('lc-mark', 540, 300, .7),
      ..._nameIn('lc', 520),
    ],
  ),

  // 2 — Sudoku Fill ------------------------------------------------------------
  SplashDef(
    id: 'gam-sudoku-fill',
    cat: 'games',
    sub: 'puzzle',
    name: 'Sudoku Fill',
    line: 'A three-by-three grid draws in, digits pop into the cells one at a time, and the last cell fills with the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ninefold', 'tagline': 'A calm grid every day', 'mark': 'monogram', 'bg': '#f6f2ea', 'ink': '#1f2a36', 'accent': '#3f6fd8', 'homeBg': '#fbf9f4', 'homeInk': '#1f2a36'},
    build: (c) {
      const C = 48.0, digits = ['5', '3', '7', '6', null, '1', '9', '8', '2'];
      // Fill order: a fixed walk around the centre; the centre (the logo) last.
      const order = [0, 1, 2, 5, 8, 7, 6, 3];
      const vb = Rect.fromLTWH(0, 0, 144, 144);
      // No stroke-linecap on the grid: SVG's butt / miter.
      SvgShape line(String d) => SvgShape.path(d, stroke: c.ink, opacity: .35, width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter);
      const lines = ['M48 4V140', 'M96 4V140', 'M4 48H140', 'M4 96H140'];
      final art = SizedBox(
        width: C * 3,
        height: C * 3,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part.builder('sf-frame',
                  builder: (_, v) => SvgPaint(
                      viewBox: vb, draw: v.draw, shapes: [SvgShape.rect(1.5, 1.5, 141, 141, rx: 12, stroke: c.ink, width: 3, cap: StrokeCap.butt, join: StrokeJoin.miter)]))),
          for (var i = 0; i < lines.length; i++) Positioned.fill(child: Part.builder('sf-l$i', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [line(lines[i])]))),
          for (var i = 0; i < digits.length; i++)
            if (digits[i] == null)
              Positioned(
                left: (i % 3) * C + 3,
                top: (i ~/ 3) * C + 3,
                width: C - 6,
                height: C - 6,
                child: Part('sf-logo',
                    child: DecoratedBox(
                        decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(9)), child: Center(child: c.mark(size: 34, color: c.bg)))),
              )
            else
              Positioned(
                left: (i % 3) * C,
                top: (i ~/ 3) * C,
                width: C,
                height: C,
                child: Part('sf-d${order.indexOf(i)}',
                    child: Center(
                        child: Line(digits[i]!, SplashFonts.grotesk(size: 24, weight: FontWeight.w600, height: 1, color: i == 0 || i == 8 ? c.accent : c.ink)))),
              ),
        ]),
      );
      return _col(c, art, pre: 'sf', size: 46, gap: 28);
    },
    intro: (c) => [
      _draw('sf-frame', 0, 340, Ease.out),
      for (var i = 0; i < 4; i++) _draw('sf-l$i', 60 + i * 40, 260, Ease.out),
      for (var n = 0; n < 8; n++) _pop('sf-d$n', 160 + n * 42, 240, .5),
      _pop('sf-logo', 500, 320, .5),
      ..._nameIn('sf', 520),
    ],
  ),

  // 3 — Piece Click ------------------------------------------------------------
  SplashDef(
    id: 'gam-piece-click',
    cat: 'games',
    sub: 'puzzle',
    name: 'Piece Click',
    line: 'A jigsaw piece slides in, overshoots its gap a little, snaps into place, and its shadow settles under it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Snapfit', 'tagline': 'Every piece has a place', 'mark': 'monogram', 'bg': '#2b2140', 'ink': '#ffffff', 'accent': '#ffc65c', 'homeBg': '#f7f5fb', 'homeInk': '#2b2140'},
    build: (c) {
      Widget svg(SvgShape s) => SvgPaint(viewBox: _jigBox, width: 110, height: 110, shapes: [s]);
      // The gap's dashed outline: no stroke-linecap, SVG's butt / miter.
      final gap = SvgShape.path(_jig,
          fill: cmix(c.bg, .7, _black), stroke: cmix(c.ink, .22, transparent), width: 1.5, dash: const [4, 4], cap: StrokeCap.butt, join: StrokeJoin.miter);
      final art = SizedBox(
        width: 170,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('pc-board', child: _box(170, 150, cmix(c.ink, .09, transparent), BorderRadius.circular(18)))),
          Positioned(left: 30, top: 20, child: Part('pc-gap', child: svg(gap))),
          // filter: blur(5px) is on the shadow's track (both keyframes).
          Positioned(left: 30, top: 20, child: Part('pc-sx', child: Part('pc-sh', child: svg(const SvgShape.path(_jig, fill: Color.fromRGBO(0, 0, 0, .55)))))),
          Positioned(
            left: 30,
            top: 20,
            child: Part('pc-x',
                child: Part('pc-p',
                    child: SizedBox(
                      width: 110,
                      height: 110,
                      child: Stack(clipBehavior: Clip.none, children: [
                        svg(SvgShape.path(_jig, fill: c.accent)),
                        Positioned(left: 38, top: 38, child: c.mark(size: 42, color: c.bg)),
                      ]),
                    ))),
          ),
        ]),
      );
      return _col(c, art, pre: 'pc', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) {
      // Slide in from the right, overshoot left, a small rebound, home.
      const slide = [
        Kf(o: 0, t: Tf(x: 170, rot: 10), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: -9, rot: -2), off: .6, ease: Ease.inOut),
        Kf(o: 1, t: Tf(x: 3, rot: .5), off: .82, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ];
      return [
        _fadeIn('pc-board', 0, 260),
        _fadeIn('pc-gap', 60, 260),
        Tk('pc-x', slide, dur: 520, ease: Ease.linear, delay: 100),
        Tk('pc-sx', slide, dur: 520, ease: Ease.linear, delay: 100),
        // The click: a tiny press as it seats.
        Tk('pc-p', const [
          Kf(t: Tf(s: 1.06), off: 0),
          Kf(t: Tf(s: 1.06), off: .55, ease: Ease.out),
          Kf(t: Tf(s: .97), off: .75, ease: Ease.inOut),
          Kf(t: Tf(), off: 1),
        ], dur: 640, ease: Ease.linear, delay: 100),
        // The lifted shadow drops under the piece and fades to a contact shadow.
        Tk('pc-sh', const [Kf(o: .5, t: Tf(x: 10, y: 16), blur: 5), Kf(o: .22, t: Tf(y: 3), blur: 5)], dur: 320, ease: Ease.out, delay: 480),
        ..._nameIn('pc', 520),
      ];
    },
  ),

  // 4 — Slide Merge ------------------------------------------------------------
  SplashDef(
    id: 'gam-slide-merge',
    cat: 'games',
    sub: 'puzzle',
    name: 'Slide Merge',
    line: 'Two tiles slide together from the sides and merge with a squash-pop into one bigger tile that shows the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Mergely', 'tagline': 'Slide, match, grow', 'mark': 'monogram', 'bg': '#fbefe1', 'ink': '#3a2a1e', 'accent': '#e8613c', 'homeBg': '#fffaf4', 'homeInk': '#3a2a1e'},
    build: (c) {
      Widget tile(String cls) => Positioned(
            left: 24,
            top: 24,
            width: 64,
            height: 64,
            child: Part(cls,
                child: Part('$cls-i',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: cmix(c.accent, .55, c.bg), borderRadius: BorderRadius.circular(14)),
                      child: Center(child: SizedBox(width: 16, height: 16, child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle)))),
                    ))),
          );
      final art = SizedBox(
        width: 112,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          tile('sm-l'),
          tile('sm-r'),
          Positioned.fill(
            child: Part('sm-m',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: c.accent, borderRadius: BorderRadius.circular(24), boxShadow: [cssShadow(0, 10, 24, cmix(c.accent, .7, transparent), spread: -10)]),
                  child: Center(child: c.mark(size: 64, color: c.bg)),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'sm', font: 'grotesk', size: 46, gap: 28);
    },
    intro: (c) {
      Tk slide(String part, double dx) => Tk(part, [Kf(o: 0, t: Tf(x: dx)), const Kf(o: 1, t: Tf(), off: .2), const Kf(o: 1, t: Tf())], dur: 320, ease: Ease.inOut, delay: 40);
      return [
        slide('sm-l', -120),
        slide('sm-r', 120),
        // On contact the two tiles go (inner, so the slide fill does not fight it).
        Tk('sm-l-i', const [Kf(o: 1), Kf(o: 0)], dur: 90, ease: Ease.out, delay: 350),
        Tk('sm-r-i', const [Kf(o: 1), Kf(o: 0)], dur: 90, ease: Ease.out, delay: 350),
        // …and the merged tile squash-pops out of the contact point.
        Tk('sm-m', const [
          Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: 1.16, sy: .88), off: .35, ease: Ease.inOut),
          Kf(o: 1, t: Tf(sx: .94, sy: 1.06), off: .62, ease: Ease.inOut),
          Kf(o: 1, t: Tf(sx: 1.02, sy: .99), off: .82, ease: Ease.inOut),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 440, ease: Ease.linear, delay: 340),
        ..._nameIn('sm', 520),
      ];
    },
  ),

  // 5 — Iso Turn ---------------------------------------------------------------
  SplashDef(
    id: 'gam-iso-turn',
    cat: 'games',
    sub: 'puzzle',
    name: 'Iso Turn',
    line: 'An isometric block rises gently; the tile on its top turns a quarter and the path across it joins up.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stillpath', 'tagline': 'Turn the world, find the way', 'mark': 'monogram', 'bg': '#e9e4f2', 'ink': '#2c2540', 'accent': '#d9826a', 'homeBg': '#f7f5fb', 'homeInk': '#2c2540'},
    build: (c) {
      // Top face: a 120 square seen isometrically (rotateX 60, rotateZ 45) →
      // a 170 × 85 diamond; the two side faces are drawn to meet it.
      const W = 170.0, H = 85.0, D = 44.0, cx = 100.0, top = 20.0;
      const lx = cx - W / 2, rx = cx + W / 2, my = top + H / 2, by = top + H, hh = top + H + D + 10;
      const path = 'M0 60H40M80 60H120';
      // No stroke-linecap on the tile's own strip: SVG's butt.
      const butt = StrokeCap.butt, miter = StrokeJoin.miter;
      final face = Transform(
        alignment: Alignment.center,
        transform: Matrix4.rotationX(60 * math.pi / 180)..rotateZ(45 * math.pi / 180),
        child: SizedBox(
          width: 120,
          height: 120,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: ColoredBox(color: cmix(c.ink, .14, c.bg))),
            Positioned.fill(
                child: SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 0, 120, 120), shapes: [SvgShape.path(path, stroke: c.ink, opacity: .4, width: 18, cap: butt, join: miter)])),
            Positioned.fill(
                child: Part('it-on',
                    child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 120, 120), shapes: [SvgShape.path(path, stroke: c.accent, width: 18, cap: butt, join: miter)]))),
            Positioned(
              left: 40,
              top: 40,
              width: 40,
              height: 40,
              child: Part('it-tile',
                  child: Stack(clipBehavior: Clip.none, children: [
                    SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 40, 40), width: 40, height: 40, shapes: [
                      SvgShape.rect(1, 1, 38, 38, rx: 5, stroke: cmix(c.ink, .35, transparent), width: 2, cap: butt, join: miter),
                      SvgShape.path('M0 20H40', stroke: c.ink, opacity: .45, width: 18, cap: butt, join: miter),
                    ]),
                    Positioned.fill(
                        child: Part('it-on2',
                            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 40, 40), shapes: [SvgShape.path('M0 20H40', stroke: c.accent, width: 18, cap: butt, join: miter)]))),
                  ])),
            ),
          ]),
        ),
      );
      final art = Part('it-blk',
          child: SizedBox(
            width: 200,
            height: hh,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, hh), shapes: [
                  SvgShape.path('M$lx ${my}L$cx ${by}V${by + D}L$lx ${my + D}Z', fill: cmix(c.ink, .72, c.bg)),
                  SvgShape.path('M$rx ${my}L$cx ${by}V${by + D}L$rx ${my + D}Z', fill: cmix(c.ink, .52, c.bg)),
                ]),
              ),
              Positioned(left: cx - 60, top: my - 60, width: 120, height: 120, child: face),
            ]),
          ));
      return _col(c, art, pre: 'it', size: 46, gap: 24);
    },
    intro: (c) {
      final calm = Ease.cb(.45, 0, .25, 1);
      return [
        Tk('it-blk', const [Kf(o: 0, t: Tf(y: 14)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
        // The tile turns a quarter (it started pointing the wrong way).
        Tk('it-tile', const [Kf(t: Tf(rot: -90)), Kf(t: Tf())], dur: 480, ease: calm, delay: 200),
        // The joined path lights up from end to end.
        Tk('it-on', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 640),
        Tk('it-on2', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 640),
        ..._nameIn('it', 500),
      ];
    },
  ),

  // 6 — Dot Link ---------------------------------------------------------------
  SplashDef(
    id: 'gam-dot-link',
    cat: 'games',
    sub: 'puzzle',
    name: 'Dot Link',
    line: 'A grid of dots appears; a line links the six accent dots into a closed loop, which fills softly and settles.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Looply', 'tagline': 'Link the dots, close the loop', 'mark': 'monogram', 'bg': '#10202b', 'ink': '#f2f5f7', 'accent': '#4fd1c5', 'homeBg': '#f4f8f9', 'homeInk': '#10202b'},
    build: (c) {
      const G = 44.0, R = 9.0, cols = 4, rows = 3;
      const o = R, x1 = G + o, x2 = 2 * G + o, y0 = o, y2 = 2 * G + o;
      const w = 3 * G + 2 * R, h = 2 * G + 2 * R;
      const vb = Rect.fromLTWH(0, 0, w, h);
      bool on(int x) => x == 1 || x == 2;
      final art = Part('dl-art',
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(clipBehavior: Clip.none, children: [
              // The rect's opacity (.18) comes from its track.
              Positioned.fill(child: Part('dl-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(x1, y0, G, 2 * G, rx: 4, fill: c.accent)]))),
              Positioned.fill(
                  child: Part.builder('dl-line',
                      builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M$x1 ${y0}H${x2}V${y2}H${x1}Z', stroke: c.accent, width: 7)]))),
              for (var y = 0; y < rows; y++)
                for (var x = 0; x < cols; x++)
                  Positioned(
                    left: x * G,
                    top: y * G,
                    width: R * 2,
                    height: R * 2,
                    child: Part('dl-d${y * cols + x}',
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: on(x)
                                    ? c.accent
                                    : (x + y).isOdd
                                        ? cmix(c.ink, .3, transparent)
                                        : cmix(c.ink, .18, transparent)))),
                  ),
            ]),
          ));
      return _col(c, art, pre: 'dl', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      for (var y = 0; y < 3; y++)
        for (var x = 0; x < 4; x++) Tk('dl-d${y * 4 + x}', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: (x + y) * 45),
      _draw('dl-line', 260, 380, Ease.inOut),
      Tk('dl-fill', const [Kf(o: 0), Kf(o: .18)], dur: 240, ease: Ease.out, delay: 600),
      // The loop closes with one small settle of the whole board.
      Tk('dl-art', const [Kf(t: Tf(), off: 0), Kf(t: Tf(s: 1.05), off: .4, ease: Ease.out), Kf(t: Tf(), off: 1)], dur: 280, ease: Ease.linear, delay: 600),
      ..._nameIn('dl', 520),
    ],
  ),

  // 7 — Pipe Flow --------------------------------------------------------------
  SplashDef(
    id: 'gam-pipe-flow',
    cat: 'games',
    sub: 'puzzle',
    name: 'Pipe Flow',
    line: 'Five pipe tiles turn into place one after another, then colour flows along the pipe and down to the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Flowtap', 'tagline': 'Turn the pipes, start the flow', 'mark': 'monogram', 'bg': '#0f2f3a', 'ink': '#eaf6f8', 'accent': '#5ec8f2', 'homeBg': '#f3f9fb', 'homeInk': '#0f2f3a'},
    build: (c) {
      const T = 48.0;
      const vb = Rect.fromLTWH(0, 0, 48, 48);
      final art = SizedBox(
        width: 3 * T,
        height: 2 * T + 14,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 2, top: T + 2, child: Part('pf-empty', child: _box(44, 44, cmix(c.ink, .08, transparent), BorderRadius.circular(9)))),
          for (var i = 0; i < _pipes.length; i++)
            Positioned(
              left: _pipes[i].$1 * T,
              top: _pipes[i].$2 * T,
              width: T,
              height: T,
              child: Part('pf-t$i',
                  child: SvgPaint(viewBox: vb, width: 48, height: 48, shapes: [
                    SvgShape.rect(2, 2, 44, 44, rx: 9, fill: cmix(c.ink, .08, transparent)),
                    // No stroke-linecap: SVG's butt.
                    SvgShape.path(_pipes[i].$3, stroke: cmix(c.ink, .3, transparent), width: 14, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  ])),
            ),
          Positioned(
            left: 0,
            top: 0,
            width: 144,
            height: 110,
            child: Part.builder('pf-flow',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 144, 110), draw: v.draw, shapes: [
                      SvgShape.path('M0 24H96A24 24 0 0 1 120 48A24 24 0 0 1 96 72A24 24 0 0 0 72 96V110', stroke: c.accent, width: 8, cap: StrokeCap.round, join: StrokeJoin.miter),
                    ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'pf', font: 'grotesk', size: 46, gap: 20);
    },
    intro: (c) => [
      _fadeIn('pf-empty', 0, 240),
      for (var i = 0; i < _pipes.length; i++)
        Tk('pf-t$i', [
          Kf(o: 0, t: Tf(rot: _pipes[i].$4, s: .85), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(rot: _pipes[i].$4 > 0 ? -6 : 6), off: .7, ease: Ease.inOut),
          const Kf(o: 1, t: Tf(), off: 1),
        ], dur: 300, ease: Ease.linear, delay: 20 + i * 60),
      _draw('pf-flow', 400, 400, Ease.inOut),
      ..._nameIn('pf', 520),
    ],
  ),

  // ===================== WORD =================================================

  // 8 — Tile Flip --------------------------------------------------------------
  SplashDef(
    id: 'gam-tile-flip',
    cat: 'games',
    sub: 'word',
    name: 'Tile Flip',
    line: 'One letter tile per letter flips down on its top edge, a tenth of a second apart, to spell the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Vowly', 'tagline': 'A new word every morning', 'mark': 'monogram', 'bg': '#14161c', 'ink': '#ffffff', 'accent': '#e9b949', 'homeBg': '#f6f6f4', 'homeInk': '#14161c'},
    build: (c) {
      final style = SplashFonts.grotesk(size: 34, weight: FontWeight.w700, height: 1, color: c.bg);
      final row = _tileRow(c,
          w: 54,
          h: 62,
          gap: 8,
          tile: (n, ch) => Part('tf-t$n',
              child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(9)), child: Center(child: Line(ch, style, upper: true)))));
      final w = _rowWidth(c.a.brand, 54, 8);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // data-role="name"; the row's perspective: 600px (origin its centre).
          _zoom(Perspective(depth: 600, child: row), _zoomFor(c, 'Vowly', w), w, 62),
          const SizedBox(height: 22),
          Part('tf-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < _tileCount(c.a.brand); i++)
        Tk('tf-t$i', const [
          Kf(o: 0, t: Tf(rotX: -90), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(rotX: 14), off: .65, ease: Ease.inOut),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 340, ease: Ease.linear, delay: 40 + i * 100),
      _fadeUp('tf-tag', 560, 280, 6),
    ],
  ),

  // 9 — Letter Rack ------------------------------------------------------------
  SplashDef(
    id: 'gam-letter-rack',
    cat: 'games',
    sub: 'word',
    name: 'Letter Rack',
    line: 'A wooden rack draws out, then letter tiles slide up onto it one by one and settle with a small bounce.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tilery', 'tagline': 'Make words, score big', 'mark': 'monogram', 'bg': '#f1ece2', 'ink': '#2b2418', 'accent': '#a6612f', 'homeBg': '#fbf8f2', 'homeInk': '#2b2418'},
    build: (c) {
      final style = SplashFonts.grotesk(size: 28, weight: FontWeight.w700, height: 1, color: c.ink);
      final r7 = BorderRadius.circular(7);
      final row = _tileRow(c,
          w: 42,
          h: 48,
          gap: 6,
          tile: (n, ch) => Part('lr-t$n',
              child: Stack(children: [
                Positioned.fill(
                    child: DecoratedBox(
                        decoration: BoxDecoration(color: const Color(0xFFFFFAF0), borderRadius: r7, boxShadow: const [BoxShadow(offset: Offset(0, 2), color: Color.fromRGBO(0, 0, 0, .08))]))),
                const Positioned.fill(child: InsetShadow(y: -4, color: Color.fromRGBO(0, 0, 0, .1), radius: 7)),
                Center(child: Line(ch, style, upper: true)),
              ])));
      const rackR = BorderRadius.only(topLeft: Radius.circular(5), topRight: Radius.circular(5), bottomRight: Radius.circular(9), bottomLeft: Radius.circular(9));
      final w = _rowWidth(c.a.brand, 42, 6);
      final name = Stack(clipBehavior: Clip.none, children: [
        Positioned(
          left: -12,
          right: -12,
          bottom: 0,
          height: 18,
          child: Part('lr-rack',
              child: Stack(children: [
                Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: rackR))),
                const Positioned.fill(child: InsetShadow(y: 4, color: Color.fromRGBO(255, 255, 255, .18), radii: rackR)),
              ])),
        ),
        // The tiles are painted over the rack (their transforms make them
        // stacking contexts after it in DOM order).
        Padding(padding: const EdgeInsets.only(bottom: 10), child: row),
      ]);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // data-role="name": the rack spills 12 px a side (in its extent).
          _zoom(name, _zoomFor(c, 'Tilery', w + 24), w, 58),
          const SizedBox(height: 20),
          Part('lr-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('lr-rack', const [Kf(o: 0, t: Tf(sx: .3)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      for (var i = 0; i < _tileCount(c.a.brand); i++)
        Tk('lr-t$i', const [
          Kf(o: 0, t: Tf(y: 56), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(y: -7), off: .6, ease: Ease.inOut),
          Kf(o: 1, t: Tf(y: 2), off: .82, ease: Ease.inOut),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 340, ease: Ease.linear, delay: 100 + i * 60),
      _fadeUp('lr-tag', 560, 280, 6),
    ],
  ),

  // 10 — Crossword -------------------------------------------------------------
  SplashDef(
    id: 'gam-crossword',
    cat: 'games',
    sub: 'word',
    name: 'Crossword',
    line: 'The name types across a row of cells; a second word drops down through a shared letter, and that cell lights.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Crosswise',
      'tagline': 'The daily crossword',
      'mark': 'monogram',
      'bg': '#f7f5f0',
      'ink': '#1c1c1c',
      'accent': '#e0a526',
      'homeBg': '#fbfaf7',
      'homeInk': '#1c1c1c',
      'categories': ['Daily', 'Archive', 'Stats', 'Friends'],
    },
    build: (c) {
      const C = 38.0;
      final (:across, :down, :di, :ai) = _cw(c.a);
      final above = di < 0 ? 0 : di, below = di < 0 ? 0 : down.length - 1 - di;
      final style = SplashFonts.grotesk(size: 28, weight: FontWeight.w700, height: 1, color: c.ink);
      final ring = cmix(c.ink, .22, transparent);
      // A cell: 34 × 34 with a 2 px margin, white, a 1.5 px ring.
      Widget cellBox() => Positioned(
          left: 2,
          top: 2,
          width: C - 4,
          height: C - 4,
          child: DecoratedBox(decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(5), boxShadow: [BoxShadow(color: ring, spreadRadius: 1.5)])));
      Widget letter(String ch) => Positioned(left: 2, top: 2, width: C - 4, height: C - 4, child: Center(child: Line(ch, style, upper: true)));
      final cells = <Widget>[];
      var n = 0;
      var hitLeft = 0.0, w = 0.0;
      for (var i = 0; i < across.length; i++) {
        if (across[i] == ' ') {
          cells.add(const SizedBox(width: C * .5, height: C));
          w += C * .5;
          continue;
        }
        // hit.offsetLeft: the shared cell's left in the row (spaces 19 px).
        if (i == ai) hitLeft = w;
        cells.add(Part('cw-a$n',
            child: SizedBox(
              width: C,
              height: C,
              child: Stack(clipBehavior: Clip.none, children: [
                cellBox(),
                // The lit square sits over the white cell, under its letter (z-index 1 / 2).
                if (i == ai) Positioned(left: 2, top: 2, width: C - 4, height: C - 4, child: Part('cw-lit', child: _box(C - 4, C - 4, c.accent, BorderRadius.circular(5)))),
                letter(across[i]),
              ]),
            )));
        w += C;
        n++;
      }
      var m = 0;
      final downs = <Widget>[
        if (di >= 0)
          for (var j = 0; j < down.length; j++)
            if (j != di)
              Positioned(
                left: 0,
                top: (j - di) * C,
                width: C,
                height: C,
                child: Part('cw-d${m++}', child: Stack(clipBehavior: Clip.none, children: [cellBox(), letter(down[j])])),
              ),
      ];
      final name = Stack(clipBehavior: Clip.none, children: [
        Row(mainAxisSize: MainAxisSize.min, children: cells),
        Positioned(left: hitLeft, top: 0, width: C, height: C, child: Stack(clipBehavior: Clip.none, children: downs)),
      ]);
      // data-role="name": the zoom scales its margins too.
      final k = _zoomFor(c, 'Crosswise', w);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(height: above * C * k),
          _zoom(name, k, w, C),
          SizedBox(height: below * C * k),
          const SizedBox(height: 20),
          Part('cw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final (:across, :down, :di, ai: _) = _cw(c.a);
      final nA = across.where((ch) => ch != ' ').length, nD = di < 0 ? 0 : down.length - 1;
      const t0 = 30, step = 55;
      final typed = t0 + (nA - 1) * step + 160;
      return [
        // Types across: each cell appears with its letter.
        for (var i = 0; i < nA; i++) Tk('cw-a$i', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 180, ease: Ease.out, delay: t0 + i * step),
        // The second word drops down through the shared cell, top to bottom.
        for (var j = 0; j < nD; j++)
          Tk('cw-d$j', const [
            Kf(o: 0, t: Tf(y: -26), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(y: 3), off: .7, ease: Ease.inOut),
            Kf(o: 1, t: Tf(), off: 1),
          ], dur: 260, ease: Ease.linear, delay: math.min(typed, 420) + j * 45),
        // The shared letter lights.
        Tk('cw-lit', const [
          Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1.08), off: .6, ease: Ease.inOut),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 260, ease: Ease.linear, delay: 600),
        _fadeUp('cw-tag', 560, 280, 6),
      ];
    },
  ),
];

/// Pipe Flow's tiles: [col, row, path in the tile, start turn].
const _pipes = <(double, double, String, double)>[
  (0, 0, 'M0 24H48', 90),
  (1, 0, 'M0 24H48', -90),
  (2, 0, 'M0 24A24 24 0 0 1 24 48', 180),
  (2, 1, 'M24 0A24 24 0 0 1 0 24', -90),
  (1, 1, 'M48 24A24 24 0 0 0 24 48', 90),
];
