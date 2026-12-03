// Dating splashes C (variants/dat-c.js) — Matchmaking (2), Video dating (7),
// Voice & slow dating (1). Same engine and rules as every set: frame 0 is
// background only, intro ≤ 1000 ms, one idea each, the name lands last and
// holds still. Warm, sincere and inclusive: matchmaking quietly premium,
// video dates friendly and clear, voice calm. Pairs are two equal shapes; no
// faces, no bodies, no promises or percentages; the only readout is the
// app's `sale`.

import 'dart:math' as math;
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

// ---- Local helpers (the dat-c.js helpers) -------------------------------------

/// dat-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// dat-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// dat-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// dat-c.js `tint(p)`: `color-mix(in srgb, ink p%, bg)`.
Color _tint(SplashCtx c, double p) => cmix(c.ink, p / 100, c.bg);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap, after})`: an object, the name
/// (margin-top [gap]), the tagline (12 px under it) and [after], centred on
/// screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28, List<Widget> after = const []}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ...after,
      ]),
    );

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 6 px
/// 80 ms later (280 ms).
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// `saleChip(c, cls, dot)`: the `sale` readout as a quiet pill, 20 px under
/// the tagline — inline-flex, height 34 (border-box), padding 0 14, border
/// 1.5 px ink 24 %, gap 8, an 8 px accent dot first when [dot]. The
/// Container already adds the border to its padding.
List<Widget> _saleChip(SplashCtx c, String cls, {bool dot = false}) => [
      const SizedBox(height: 20),
      Part(
        cls,
        child: Builder(
          builder: (context) => Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17),
              border: Border.all(color: cmix(c.ink, .24, transparent), width: cssBorderWidth(context, 1.5)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (dot) ...[
                Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)),
                const SizedBox(width: 8),
              ],
              Line(c.a.sale ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w600, height: 1, color: c.ink)),
            ]),
          ),
        ),
      ),
    ];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, double radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))));

/// A dot (`border-radius: 50%` on a square).
Widget _dot(double size, Color color) => Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));

/// One SVG shape painted over the whole [w] × [h] box (viewBox the same).
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1}) =>
    SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, shapes: shapes, draw: draw);

/// Viewfinder's corner bracket: a 20 × 20 box with a 3 px border on its two
/// outer sides and that one corner rounded 6 px (the inner edge 6 − 3 = 3 px,
/// as CSS). [corner] 0 = top left, 1 = top right, 2 = bottom right,
/// 3 = bottom left.
class _CornerPainter extends CustomPainter {
  const _CornerPainter(this.color, this.corner);
  final Color color;
  final int corner;
  @override
  void paint(Canvas canvas, Size size) {
    const s = 20.0, w = 3.0, r = 6.0;
    final outer = Path()..addRRect(RRect.fromLTRBAndCorners(0, 0, s, s, topLeft: const Radius.circular(r)));
    final inner = Path()..addRRect(RRect.fromLTRBAndCorners(w, w, s + 1, s + 1, topLeft: const Radius.circular(r - w)));
    final shape = Path.combine(PathOperation.difference, outer, inner);
    canvas.save();
    // Mirror the top-left bracket into place.
    final fx = corner == 1 || corner == 2, fy = corner == 2 || corner == 3;
    canvas.translate(fx ? s : 0, fy ? s : 0);
    canvas.scale(fx ? -1 : 1, fy ? -1 : 1);
    canvas.drawPath(shape, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color || old.corner != corner;
}

final List<SplashDef> datingC = [
  // ===================== MATCHMAKING ============================================

  // 1 — Daily Dial --------------------------------------------------------------
  SplashDef(
    id: 'dat-daily-dial',
    cat: 'dating',
    sub: 'matchmaking',
    name: 'Daily Dial',
    line: 'A small sun travels along a half dial and stops at its “today” spot, the arc behind it filling in gold; the day’s picks show under the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Dayward',
      'tagline': 'One careful introduction a day',
      'mark': 'star',
      'sale': 'Today’s 3 picks',
      'bg': '#15121c',
      'ink': '#f6efe4',
      'accent': '#d9b26f',
      'homeBg': '#faf6ef',
      'homeInk': '#15121c'
    },
    build: (c) {
      // Half dial: centre (110,112), radius 96. Seven ticks just outside it.
      String p(double a, double r) => '${(110 + r * math.cos(a)).toStringAsFixed(1)} ${(112 - r * math.sin(a)).toStringAsFixed(1)}';
      const arc = 'M14 112A96 96 0 0 1 206 112';
      final ticks = List.generate(7, (i) {
        final a = math.pi - i * math.pi / 6;
        return Positioned.fill(
          child: Part('dd-tick$i', child: _svg(220, 124, [SvgShape.path('M${p(a, 106)}L${p(a, 114)}', stroke: c.ink, opacity: .4, width: 2.5)])),
        );
      });
      final art = SizedBox(
        width: 220,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('dd-track', child: _svg(220, 124, [SvgShape.path(arc, stroke: c.ink, opacity: .16, width: 4)]))),
          Positioned.fill(
            child: Part.builder(
              'dd-fill',
              builder: (_, v) => _svg(220, 124, [SvgShape.path(arc, stroke: c.accent, width: 4, dash: Moves.lineDash, dashOffset: v.v ?? .36, pathLength: 1)]),
            ),
          ),
          ...ticks,
          // The sun (22 × 22 at 3, 101) turns about 107px 11px: the dial's
          // centre (110, 112) — Alignment(107 / 22 × 2 − 1, 0).
          Positioned(
            left: 3,
            top: 101,
            child: Part(
              'dd-sun',
              origin: const Alignment(107 / 11 - 1, 0),
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accent,
                  boxShadow: [BoxShadow(spreadRadius: 6, color: cmix(c.accent, .22, transparent))],
                ),
              ),
            ),
          ),
          Positioned(left: 82, top: 54, child: Part('dd-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'dd', size: 46, gap: 26, after: _saleChip(c, 'dd-chip'));
    },
    intro: (c) => [
      _fadeIn('dd-track', 0, 260),
      for (var i = 0; i < 7; i++) _fadeIn('dd-tick$i', 40 + i * 35, 220),
      // The sun rises over the left end and sweeps to "today" (0.64 of the arc).
      _fadeIn('dd-sun', 60, 160),
      Tk('dd-sun', const [Kf(t: Tf()), Kf(t: Tf(rot: 115.2))], dur: 600, ease: Ease.inOut, delay: 100),
      Moves.dashMove('dd-fill', 1.02, .36, 100, 600),
      Moves.scaleIn('dd-mark', 320, from: .92, dur: 380),
      ..._nameIn('dd', 540),
      _fadeUp('dd-chip', 700, 280, 6),
    ],
  ),

  // 2 — Ribbon Knot -------------------------------------------------------------
  SplashDef(
    id: 'dat-ribbon-knot',
    cat: 'dating',
    sub: 'matchmaking',
    name: 'Ribbon Knot',
    line: 'Two equal ribbon strokes draw in from opposite sides, cross at the centre and pull snug into a neat bow.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Lacemere', 'tagline': 'Introductions, tied with care', 'mark': 'knot', 'bg': '#f3ede4', 'ink': '#26202b', 'accent': '#7a4a8c', 'homeBg': '#fffaf4', 'homeInk': '#26202b'},
    build: (c) {
      Widget ribbon(String cls, String d, Color stroke, double opacity) => Positioned.fill(
            child: Part.builder(cls, builder: (_, v) => _svg(200, 124, [SvgShape.path(d, stroke: stroke, opacity: opacity, width: 9)], draw: v.draw)),
          );
      final art = Part(
        'rk-bow',
        child: SizedBox(
          width: 200,
          height: 124,
          child: Stack(clipBehavior: Clip.none, children: [
            ribbon('rk-a', 'M62 114L100 58C120 26 174 24 174 58S120 90 100 58', c.accent, 1),
            ribbon('rk-b', 'M138 114L100 58C80 26 26 24 26 58S80 90 100 58', c.ink, .82),
            Positioned(left: 89, top: 46, child: Part('rk-knot', child: _box(22, 24, c.accent, 8))),
          ]),
        ),
      );
      return _col(c, art, pre: 'rk', size: 46, gap: 30);
    },
    intro: (c) => [
      Moves.draw('rk-a', 0, 520),
      Moves.draw('rk-b', 80, 520),
      // The bow pulls snug: wide, then in to its size.
      Tk('rk-bow', const [Kf(t: Tf(sx: 1.16, sy: .94)), Kf(t: Tf())], spring: Spring.soft, delay: 440),
      Moves.scaleIn('rk-knot', 500, from: .5, spring: Spring.pop),
      ..._nameIn('rk', 600),
    ],
  ),

  // ===================== VIDEO DATING ===========================================

  // 3 — Lens Focus --------------------------------------------------------------
  SplashDef(
    id: 'dat-lens-focus',
    cat: 'dating',
    sub: 'videodate',
    name: 'Lens Focus',
    line: 'A segmented aperture ring turns and closes in while the logo inside goes from soft blur to sharp.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glassmeet', 'tagline': 'See each other, then decide', 'mark': 'spark', 'bg': '#0f0b26', 'ink': '#ffffff', 'accent': '#8b6cff', 'homeBg': '#f6f4ff', 'homeInk': '#0f0b26'},
    build: (c) {
      final art = SizedBox(
        width: 176,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('lf-inner', child: _svg(176, 176, [SvgShape.circle(88, 88, 66, stroke: c.ink, opacity: .2, width: 2)]))),
          // The ring's `transform-origin: 88px 88px` (SVG view-box) = the box centre.
          Positioned.fill(
            child: Part(
              'lf-ring',
              child: _svg(176, 176, [SvgShape.circle(88, 88, 82, stroke: c.accent, width: 6, dash: const [.12, .0467], pathLength: 1)]),
            ),
          ),
          Positioned.fill(child: Center(child: Part('lf-mark', child: c.mark(size: 84, color: c.ink)))),
        ]),
      );
      return _col(c, art, pre: 'lf', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('lf-ring', const [Kf(o: 0, t: Tf(s: 1.4, rot: -60)), Kf(o: 1, t: Tf())], dur: 640, ease: Ease.out),
      _fadeIn('lf-inner', 200, 360),
      Tk('lf-mark', const [Kf(o: 0, blur: 12, t: Tf(s: 1.08)), Kf(o: 1, blur: 0, t: Tf())], dur: 560, ease: Ease.out, delay: 80),
      ..._nameIn('lf', 520),
    ],
  ),

  // 4 — Split Tiles -------------------------------------------------------------
  SplashDef(
    id: 'dat-split-tiles',
    cat: 'dating',
    sub: 'videodate',
    name: 'Split Tiles',
    line: 'Two equal video tiles slide in from either side and meet; a line draws between them and the logo settles on the seam.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pairpane', 'tagline': 'Your first date, on camera', 'mark': 'play', 'bg': '#101a2c', 'ink': '#eef3ff', 'accent': '#4cc3ff', 'homeBg': '#f3f7ff', 'homeInk': '#101a2c'},
    build: (c) {
      // Mirror images: each tile's camera dot sits in its outer top corner.
      Widget tile(String cls, double x, bool left) => Positioned(
            left: x,
            top: 0,
            child: Part(
              cls,
              child: SizedBox(
                width: 96,
                height: 128,
                child: Stack(children: [
                  Positioned.fill(child: _box(96, 128, _tint(c, 14), 20)),
                  Positioned(left: left ? 12 : null, right: left ? null : 12, top: 12, child: _dot(8, c.accent)),
                ]),
              ),
            ),
          );
      final art = SizedBox(
        width: 206,
        height: 128,
        child: Stack(clipBehavior: Clip.none, children: [
          tile('st-l', 0, true),
          tile('st-r', 110, false),
          Positioned(left: 102, top: 6, child: Part('st-line', child: _box(2, 116, c.accent, 1))),
          Positioned(
            left: 75,
            top: 36,
            child: Part(
              'st-badge',
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.bg, border: Border.all(color: c.accent, width: 2)),
                child: c.mark(size: 32, color: c.ink),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'st', font: 'sans', size: 46, gap: 28);
    },
    intro: (c) => [
      Tk('st-l', const [Kf(o: 0, t: Tf(x: -64)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out),
      Tk('st-r', const [Kf(o: 0, t: Tf(x: 64)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out, delay: 60),
      Tk('st-line', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 300, ease: Ease.inOut, delay: 340),
      Moves.scaleIn('st-badge', 480, from: .6, spring: Spring.soft),
      ..._nameIn('st', 600),
    ],
  ),

  // 5 — Live Dot ----------------------------------------------------------------
  SplashDef(
    id: 'dat-live-dot',
    cat: 'dating',
    sub: 'videodate',
    name: 'Live Dot',
    line: 'A small live dot by the corner pulses twice; then a camera frame’s four corners draw in round the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hellocast', 'tagline': 'Live video dates, tonight', 'mark': 'heart', 'bg': '#1b0f24', 'ink': '#fff4fb', 'accent': '#ff5c8a', 'homeBg': '#fff6fa', 'homeInk': '#1b0f24'},
    build: (c) {
      const corners = ['M4 34V12a8 8 0 0 1 8-8h22', 'M106 4h22a8 8 0 0 1 8 8v22', 'M136 106v22a8 8 0 0 1-8 8h-22', 'M34 136H12a8 8 0 0 1-8-8v-22'];
      final art = SizedBox(
        width: 140,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 4; i++)
            Positioned.fill(
              child: Part.builder('ldt-corner$i', builder: (_, v) => _svg(140, 140, [SvgShape.path(corners[i], stroke: c.ink, width: 4)], draw: v.draw)),
            ),
          Positioned(left: 112, top: 18, child: Part('ldt-dot', child: _dot(12, c.accent))),
          Positioned(left: 30, top: 32, child: Part('ldt-mark', child: c.mark(size: 80, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'ldt', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      _fadeIn('ldt-dot', 0, 140),
      // Two pulses on one transform track, resting at full size.
      Tk('ldt-dot', const [
        Kf(t: Tf(s: .5), off: 0, ease: Ease.out),
        Kf(t: Tf(s: 1), off: .2, ease: Ease.inOut),
        Kf(t: Tf(s: 1.5), off: .4, ease: Ease.inOut),
        Kf(t: Tf(s: 1), off: .6, ease: Ease.inOut),
        Kf(t: Tf(s: 1.5), off: .8, ease: Ease.out),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 640, ease: Ease.linear),
      for (var i = 0; i < 4; i++) Moves.draw('ldt-corner$i', 380 + i * 50, 300),
      Moves.scaleIn('ldt-mark', 440, from: .9, dur: 360),
      ..._nameIn('ldt', 600),
    ],
  ),

  // 6 — Room Grid ---------------------------------------------------------------
  SplashDef(
    id: 'dat-room-grid',
    cat: 'dating',
    sub: 'videodate',
    name: 'Room Grid',
    line: 'Four rounded video tiles pop in one after another; one of them lights up as the live room, and the opening time shows under the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Meetsquare',
      'tagline': 'Group video mixers',
      'mark': 'play',
      'sale': 'Room opens 20:00',
      'bg': '#0e1f1c',
      'ink': '#effaf6',
      'accent': '#3fd6a4',
      'homeBg': '#f3fbf8',
      'homeInk': '#0e1f1c'
    },
    build: (c) {
      const pos = [(0.0, 0.0), (82.0, 0.0), (0.0, 82.0), (82.0, 82.0)];
      Widget tile(int i) => Positioned(
            left: pos[i].$1,
            top: pos[i].$2,
            child: Part(
              'rg-tile$i',
              child: SizedBox(
                width: 72,
                height: 72,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: _box(72, 72, _tint(c, 14), 16)),
                  if (i == 1) ...[
                    // inset −6, radius 21, a static `filter: blur(10px)` (σ 10).
                    Positioned(
                      left: -6,
                      top: -6,
                      right: -6,
                      bottom: -6,
                      child: Part(
                        'rg-glow',
                        child: ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10, tileMode: TileMode.decal),
                          child: _box(84, 84, c.accent, 21),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: Part(
                        'rg-live',
                        child: Builder(
                          builder: (context) => Container(
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _tint(c, 14),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: c.accent, width: cssBorderWidth(context, 2.5)),
                            ),
                            child: c.mark(size: 34, color: c.accent),
                          ),
                        ),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          );
      final art = SizedBox(width: 154, height: 154, child: Stack(clipBehavior: Clip.none, children: [for (var i = 0; i < 4; i++) tile(i)]));
      return _col(c, art, pre: 'rg', font: 'sans', size: 46, gap: 28, after: _saleChip(c, 'rg-chip', dot: true));
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Moves.scaleIn('rg-tile$i', const [0, 70, 140, 210][i], from: .7, spring: Spring.soft),
      // The live tile: border lights, one soft glow that settles low.
      _fadeIn('rg-live', 360, 260),
      Tk('rg-glow', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: .7, off: .45, ease: Ease.inOut),
        Kf(o: .32, off: 1),
      ], dur: 560, ease: Ease.linear, delay: 380),
      ..._nameIn('rg', 520),
      _fadeUp('rg-chip', 680, 280, 6),
    ],
  ),

  // 7 — Signal Bars -------------------------------------------------------------
  SplashDef(
    id: 'dat-signal-bars',
    cat: 'dating',
    sub: 'videodate',
    name: 'Signal Bars',
    line: 'Beside the logo, three signal bars spring up one after another to full strength and settle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Clearcall', 'tagline': 'Video dates without the lag', 'mark': 'play', 'bg': '#f2f0ff', 'ink': '#1d1840', 'accent': '#5b45e0', 'homeBg': '#ffffff', 'homeInk': '#1d1840'},
    build: (c) {
      const hs = [22.0, 40.0, 58.0];
      // The bars' box: left 104, bottom 12, 44 × 58 → top 88 − 12 − 58 = 18;
      // each bar sits on its bottom (origin 50 % 100 %).
      final art = SizedBox(
        width: 148,
        height: 88,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, top: 0, child: Part('sg-mark', child: c.mark(size: 88, color: c.ink))),
          for (var i = 0; i < 3; i++)
            Positioned(
              left: 104 + i * 16.0,
              top: 18 + 58 - hs[i],
              child: Part('sg-bar$i', origin: Alignment.bottomCenter, child: _box(11, hs[i], c.accent, 5.5)),
            ),
        ]),
      );
      return _col(c, art, pre: 'sg', font: 'grotesk', size: 46, gap: 28);
    },
    intro: (c) => [
      Tk('sg-mark', const [Kf(o: 0, t: Tf(x: 12)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      for (var i = 0; i < 3; i++) _fadeIn('sg-bar$i', 180 + i * 90, 120),
      for (var i = 0; i < 3; i++) Tk('sg-bar$i', const [Kf(t: Tf(sy: .1)), Kf(t: Tf(sy: 1))], spring: Spring.pop, delay: 180 + i * 90),
      ..._nameIn('sg', 560),
    ],
  ),

  // 8 — Viewfinder --------------------------------------------------------------
  SplashDef(
    id: 'dat-viewfinder',
    cat: 'dating',
    sub: 'videodate',
    name: 'Viewfinder',
    line: 'Four corner brackets appear wide, then snap in tight to frame the space where the name lands.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cornerly', 'tagline': 'Say hello on video', 'mark': 'lens', 'bg': '#1c1712', 'ink': '#fbf3e8', 'accent': '#ffb547', 'homeBg': '#fdf8f1', 'homeInk': '#1c1712'},
    build: (c) {
      Widget corner(int i) {
        final right = i == 1 || i == 2, bottom = i == 2 || i == 3;
        return Positioned(
          left: right ? null : 0,
          right: right ? 0 : null,
          top: bottom ? null : 0,
          bottom: bottom ? 0 : null,
          child: Part('vf-corner$i', child: CustomPaint(size: const Size(20, 20), painter: _CornerPainter(c.accent, i))),
        );
      }

      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('vf-mark', child: c.mark(size: 56, color: c.accent)),
          const SizedBox(height: 18),
          // The frame grows with the name. engine.js fits the whole frame
          // (its text is only the name) inside the 358 px margins, so the
          // name keeps to 358 − 2 × 24 px of padding.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 358),
            child: Stack(children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                child: Part('vf-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
              ),
              for (var i = 0; i < 4; i++) corner(i),
            ]),
          ),
          const SizedBox(height: 10),
          Part('vf-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const xy = [(-26.0, -16.0), (26.0, -16.0), (26.0, 16.0), (-26.0, 16.0)];
      return [
        Moves.scaleIn('vf-mark', 0, from: .9, dur: 360),
        // Each corner: shows wide, holds a beat, then snaps tight (one track).
        for (var i = 0; i < 4; i++)
          Tk('vf-corner$i', [
            Kf(o: 0, t: Tf(x: xy[i].$1, y: xy[i].$2), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: xy[i].$1, y: xy[i].$2), off: .4, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 540, ease: Ease.linear, delay: 80),
        ..._nameIn('vf', 540),
      ];
    },
  ),

  // 9 — Picture in Picture ------------------------------------------------------
  SplashDef(
    id: 'dat-pip-fly',
    cat: 'dating',
    sub: 'videodate',
    name: 'Picture in Picture',
    line: 'A large video tile holding the logo fades up, and a small tile flies in and tucks into its top corner.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Insetly', 'tagline': 'Two screens, one conversation', 'mark': 'heart', 'bg': '#0d1630', 'ink': '#f2f5ff', 'accent': '#ff7a9c', 'homeBg': '#f5f7ff', 'homeInk': '#0d1630'},
    build: (c) {
      final art = SizedBox(
        width: 168,
        height: 188,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'pp-big',
              child: Stack(children: [
                Positioned.fill(child: _box(168, 188, _tint(c, 12), 24)),
                // Grid-centred with margin-top 40: top 40 + (188 − 40 − 72) / 2
                // = 78, left (168 − 72) / 2 = 48.
                Positioned(left: 48, top: 78, child: Part('pp-mark', child: c.mark(size: 72, color: c.accent))),
              ]),
            ),
          ),
          Positioned(
            left: 104,
            top: 10,
            child: Part(
              'pp-small',
              child: Container(
                width: 52,
                height: 66,
                decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(13), border: Border.all(color: c.bg, width: 3)),
                // The dot at 8, 8 of the padding box (inside the 3 px border).
                child: Stack(children: [Positioned(left: 8, top: 8, child: _dot(7, c.bg))]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'pp', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      Moves.scaleIn('pp-big', 0, from: .92, dur: 440),
      Moves.scaleIn('pp-mark', 140, from: .9, dur: 380),
      Tk('pp-small', const [Kf(o: 0, t: Tf(x: -120, y: 150, s: .6, rot: -10)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 240),
      ..._nameIn('pp', 600),
    ],
  ),

  // ===================== VOICE & SLOW DATING ====================================

  // 10 — Waveform ---------------------------------------------------------------
  SplashDef(
    id: 'dat-wave-draw',
    cat: 'dating',
    sub: 'voicedate',
    name: 'Waveform',
    line: 'A thin centre line draws across, and voice bars grow out of it from the middle outwards, each to its own height, and stay.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Murmurly', 'tagline': 'Hear a voice before a face', 'mark': 'wave', 'bg': '#f5efe6', 'ink': '#2a2033', 'accent': '#6a58c9', 'homeBg': '#fffaf3', 'homeInk': '#2a2033'},
    build: (c) {
      const hs = [14.0, 22.0, 34.0, 26.0, 44.0, 58.0, 40.0, 70.0, 52.0, 66.0, 36.0, 48.0, 30.0, 38.0, 20.0, 26.0, 12.0];
      final art = SizedBox(
        width: 214,
        height: 80,
        child: Stack(clipBehavior: Clip.none, children: [
          // `opacity: .25` in the CSS; the line's track ends there and holds.
          Positioned(left: -8, top: 39, child: Part('wd-line', child: _box(230, 2, c.ink, 1))),
          for (var i = 0; i < hs.length; i++) Positioned(left: i * 13.0, top: 40 - hs[i] / 2, child: Part('wd-bar$i', child: _box(6, hs[i], c.accent, 3))),
        ]),
      );
      return _col(c, art, pre: 'wd', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('wd-line', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: .25, t: Tf(sx: 1))], dur: 360, ease: Ease.inOut),
      // Middle bar first, then outwards both ways, 30 ms a step.
      for (var i = 0; i < 17; i++) Tk('wd-bar$i', const [Kf(o: 0, t: Tf(sy: 0)), Kf(o: 1, t: Tf(sy: 1))], dur: 380, ease: Ease.out, delay: 100 + (i - 8).abs() * 30),
      ..._nameIn('wd', 560),
    ],
  ),
];
