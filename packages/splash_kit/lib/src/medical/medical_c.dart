// Medical & pharmacy splashes C (variants/med-c.js) — clinics, dental and lab
// tests.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Medical is calm, warm and practical — a clinic you trust, not an emergency
// room: one beat, then still; overshoot ≤ 1.08, no loops, no red plus on
// white, no readings, no numbers on the decorative shapes. Every object is
// drawn flat in the args colours.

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

// ---- Local helpers (the med-c.js helpers) ------------------------------------

/// med-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// med-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// med-c.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// med-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `col(c, art, {pre, size, gap})`: an object, the name (Fraunces, margin-top
/// [gap]) and the tagline (12 px under it), centred on screen. Every splash
/// here uses the default (Fraunces) face.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// The tooth contour (the engine's 'tooth' mark, 64 × 64 box).
const _tooth = 'M20 9c-7 0-11 6-10 14 1 7 4 11 5 18 1 6 2 13 6 13s4-12 11-12 7 12 11 12 5-7 6-13c1-7 4-11 5-18 1-8-3-14-10-14-5 0-8 3-12 3s-7-3-12-3z';

/// `scaled(d, k)`: the same path with every number × k, `toFixed(2)` (no
/// arcs in it, so every number scales).
String _scaled(String d, double k) => d.replaceAllMapped(RegExp(r'-?\d*\.?\d+'), (m) => '${toFixed(double.parse(m[0]!) * k, 2)}');

/// A small four-point sparkle (16 × 16 box).
const _twinkle = 'M8 0C8.9 5 11 7.1 16 8 11 8.9 8.9 11 8 16 7.1 11 5 8.9 0 8 5 7.1 7.1 5 8 0Z';

const _white = Color(0xFFFFFFFF);

/// Polish Sweep's tooth at k = 2.25, parsed once.
final Path _toothClip = parseSvgPath(_scaled(_tooth, 2.25));

/// One of a keyframed "in, hold, out" opacity track (offsets [a], [b]).
List<Kf> _inHoldOut(double a, double b) => [
      const Kf(o: 0, off: 0, ease: Ease.out),
      Kf(o: 1, off: a),
      Kf(o: 1, off: b, ease: Ease.exit),
      const Kf(o: 0, off: 1),
    ];

final List<SplashDef> medicalC = [
  // ===================== CLINICS & HOSPITALS ==================================

  // 1 — Ward Dots --------------------------------------------------------------
  SplashDef(
    id: 'med-ward-dots',
    cat: 'medical',
    sub: 'clinic',
    name: 'Ward Dots',
    line: 'Four dots fill one after another, left to right, and each lights a service word under the name.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Kindward',
      'tagline': 'Your hospital, close at hand',
      'mark': 'cross',
      'bg': '#12303f',
      'ink': '#eef7fb',
      'accent': '#5cc8e4',
      'homeBg': '#f3f9fb',
      'homeInk': '#12303f',
      'categories': ['Appointments', 'Results', 'Wards', 'Directions'],
    },
    build: (c) {
      // `(c.a.categories || []).slice(0, 4)`.
      final words = c.a.ownCategories.take(4).toList();
      final label = SplashFonts.sans(size: 15, weight: FontWeight.w500, color: c.ink, height: 1.2);
      Widget cell(int i) => Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 18,
              height: 18,
              child: Stack(children: [
                Positioned.fill(
                    child: Part('wd-ring$i',
                        child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.ink, .4, transparent), width: 2))))),
                Positioned.fill(child: Part('wd-fill$i', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)))),
              ]),
            ),
            const SizedBox(width: 10),
            // The cell is at most 160 wide: the label ellipsised past 160 − 18 − 10.
            Part('wd-label$i',
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 132),
                  child: Text(words[i], maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: label),
                )),
          ]);
      // `grid-template-columns: repeat(2, max-content); gap: 14px 32px`:
      // two columns as wide as their widest cell, 32 apart (the gap stays
      // with one word), rows 14 apart.
      final rows = (words.length + 1) ~/ 2;
      final grid = Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        columnWidths: const {1: FixedColumnWidth(32)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          for (var r = 0; r < rows; r++)
            TableRow(children: [
              for (final col in [0, -1, 1])
                Padding(
                  padding: EdgeInsets.only(bottom: r < rows - 1 ? 14 : 0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: 1,
                    child: col < 0 || r * 2 + col >= words.length ? const SizedBox.shrink() : cell(r * 2 + col),
                  ),
                ),
            ]),
        ],
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('wd-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 12),
          Part('wd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 40),
          grid,
        ]),
      );
    },
    intro: (c) {
      final n = c.a.ownCategories.take(4).length;
      return [
        for (var i = 0; i < n; i++) _fadeIn('wd-ring$i', i * 30, 240),
        for (var i = 0; i < n; i++) Tk('wd-fill$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 120 + i * 110),
        for (var i = 0; i < n; i++) Tk('wd-label$i', const [Kf(o: 0, t: Tf(x: -6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 150 + i * 110),
        ..._nameIn('wd', 440),
      ];
    },
  ),

  // ===================== DENTAL ===============================================

  // 2 — Tooth Draw -------------------------------------------------------------
  SplashDef(
    id: 'med-tooth-draw',
    cat: 'medical',
    sub: 'dental',
    name: 'Tooth Draw',
    line: 'A tooth outline draws itself in one stroke, then fills softly with the app colour.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Toothway', 'tagline': 'Check-ups without the wait', 'mark': 'tooth', 'bg': '#e9f6f8', 'ink': '#0f3440', 'accent': '#0f8fab', 'homeBg': '#f7fcfd', 'homeInk': '#0f3440'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 64, 64);
      final art = SizedBox(
        width: 140,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('td-fill', child: SvgPaint(viewBox: vb, width: 140, height: 140, shapes: [SvgShape.path(_tooth, fill: c.accent)]))),
          const Positioned.fill(
              child: Part('td-shine',
                  child: SvgPaint(viewBox: vb, width: 140, height: 140, shapes: [SvgShape.path('M19 16c-3 1-4.5 4-4 8', stroke: _white, opacity: .7, width: 3)]))),
          Positioned.fill(
              child: Part.builder('td-line',
                  builder: (_, v) => SvgPaint(viewBox: vb, width: 140, height: 140, draw: v.draw, shapes: [SvgShape.path(_tooth, stroke: c.accent, width: 3.4)]))),
        ]),
      );
      return _col(c, art, pre: 'td', size: 50, gap: 26);
    },
    intro: (c) => [
      _draw('td-line', 0, 520),
      Tk('td-fill', const [Kf(o: 0), Kf(o: 1)], dur: 360, ease: Ease.out, delay: 400),
      Tk('td-shine', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 520),
      ..._nameIn('td', 450),
    ],
  ),

  // 3 — Polish Sweep -----------------------------------------------------------
  SplashDef(
    id: 'med-polish-sweep',
    cat: 'medical',
    sub: 'dental',
    name: 'Polish Sweep',
    line: 'A bright band glides across a white tooth, like a polish, and one small star twinkles once at its edge.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Polishbay', 'tagline': 'Cleanings, booked in a tap', 'mark': 'tooth', 'bg': '#0f3a47', 'ink': '#effafc', 'accent': '#7fe0ef', 'homeBg': '#f4fbfc', 'homeInk': '#0f3a47'},
    build: (c) {
      const box = 64 * 2.25; // 144
      const size = Size(box, box);
      final art = SizedBox(
        width: box,
        height: box,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ps-tooth',
                child: ShapeClip(ClipSvg(_toothClip),
                    child: DecoratedBox(
                        decoration: BoxDecoration(gradient: cssLinear(170, size, [cmix(c.accent, .36, _white), cmix(c.accent, .66, _white)]))))),
          ),
          Positioned.fill(
            child: ShapeClip(ClipSvg(_toothClip),
                child: const ClipRect(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      width: 52,
                      height: box,
                      child: Part('ps-band',
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [Color(0x00FFFFFF), _white, Color(0x00FFFFFF)], stops: [0, .5, 1])))),
                    ),
                  ]),
                )),
          ),
          Positioned(
            left: box - 30,
            top: 6,
            width: 22,
            height: 22,
            child: Part('ps-star', child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 16, 16), width: 22, height: 22, shapes: [SvgShape.path(_twinkle, fill: c.accent)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'ps', size: 50, gap: 26);
    },
    intro: (c) => [
      Tk('ps-tooth', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      // The band crosses once at an even, gentle pace and leaves on the right.
      Tk('ps-band', const [Kf(t: Tf(x: -70, skewX: -18)), Kf(t: Tf(x: 170, skewX: -18))], dur: 520, ease: Ease.inOut, delay: 160),
      Tk('ps-band', _inHoldOut(.15, .8), dur: 520, ease: Ease.linear, delay: 160),
      // One twinkle: a single opacity track up and back down.
      Tk('ps-star', _inHoldOut(.35, .6), dur: 560, ease: Ease.linear, delay: 380),
      Tk('ps-star', const [Kf(t: Tf(s: .7, rot: -30)), Kf(t: Tf(s: 1, rot: 0))], dur: 420, ease: Ease.out, delay: 380),
      ..._nameIn('ps', 440),
    ],
  ),

  // 4 — Brush Wipe -------------------------------------------------------------
  SplashDef(
    id: 'med-brush-wipe',
    cat: 'medical',
    sub: 'dental',
    name: 'Brush Wipe',
    line: 'A rounded brush head sweeps once across the name from left to right, uncovering it as it goes.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bristlebay', 'tagline': 'Your dentist, one tap away', 'mark': 'tooth', 'bg': '#f4f7fb', 'ink': '#142838', 'accent': '#2f7fd6', 'homeBg': '#ffffff', 'homeInk': '#142838'},
    build: (c) {
      final head = SizedBox(
        width: 32,
        height: 82,
        child: Stack(children: [
          Positioned.fill(child: _box(32, 82, c.accent, BorderRadius.circular(16))),
          for (var i = 0; i < 5; i++)
            Positioned(left: 7, right: 7, top: 12.0 + i * 13, height: 4, child: Opacity(opacity: .55, child: DecoratedBox(decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(2))))),
        ]),
      );
      // `.bw-row` is as wide as the name; the track fills it and carries the
      // head on its right edge (right −16, centred: top 50 %, margin-top −41).
      final row = Stack(clipBehavior: Clip.none, children: [
        Part('bw-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
        Positioned.fill(
          child: Part('bw-track',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(right: -16, top: 0, bottom: 0, width: 32, child: OverflowBox(minHeight: 82, maxHeight: 82, child: Part('bw-head', child: head))),
              ])),
        ),
      ]);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('bw-mark', child: c.mark(size: 60, color: c.accent)),
          const SizedBox(height: 24),
          row,
          const SizedBox(height: 12),
          Part('bw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const d = 140, dur = 520;
      return [
        _fadeUp('bw-mark', 0, 320, 8),
        Tk('bw-word', [Kf(clip: ClipInset.pct(-.1, 1, -.1, 0)), Kf(clip: ClipInset.pct(-.1, 0, -.1, 0))], dur: dur, ease: Ease.inOut, delay: d),
        Tk('bw-track', const [Kf(t: Tf(xp: -1)), Kf(t: Tf())], dur: dur, ease: Ease.inOut, delay: d),
        // The head shows for the pass only (one opacity track: in, hold, out).
        Tk('bw-head', _inHoldOut(.15, .7), dur: dur + 160, ease: Ease.linear, delay: d),
        _fadeUp('bw-tag', 560, 300, 6),
      ];
    },
  ),

  // 5 — Smile Arc --------------------------------------------------------------
  SplashDef(
    id: 'med-smile-arc',
    cat: 'medical',
    sub: 'dental',
    name: 'Smile Arc',
    line: 'The logo settles, a soft smile curve draws beneath it, and the name fades in above them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Grinwell', 'tagline': 'Family dental care, simply booked', 'mark': 'tooth', 'bg': '#fff4ec', 'ink': '#3a1f12', 'accent': '#c9622a', 'homeBg': '#fffaf6', 'homeInk': '#3a1f12'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('sm-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
        const SizedBox(height: 12),
        Part('sm-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        const SizedBox(height: 36),
        Part('sm-mark', child: c.mark(size: 76, color: c.ink)),
        const SizedBox(height: 6),
        Part.builder('sm-arc',
            builder: (_, v) => SvgPaint(
                viewBox: const Rect.fromLTWH(0, 0, 160, 40),
                width: 160,
                height: 40,
                draw: v.draw,
                shapes: [SvgShape.path('M12 8C44 40 116 40 148 8', stroke: c.accent, width: 7)])),
      ]),
    ),
    intro: (c) => [
      Tk('sm-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      _draw('sm-arc', 160, 480),
      ..._nameIn('sm', 440),
    ],
  ),

  // 6 — Floss Line -------------------------------------------------------------
  SplashDef(
    id: 'med-floss-line',
    cat: 'medical',
    sub: 'dental',
    name: 'Floss Line',
    line: 'A thin line threads over one circle and under the other, then draws them together into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Flossway', 'tagline': 'Gentle care, gentle reminders', 'mark': 'tooth', 'bg': '#f2f0fa', 'ink': '#241d4a', 'accent': '#6352d0', 'homeBg': '#fbfaff', 'homeInk': '#241d4a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 100);
      final art = SizedBox(
        width: 220,
        height: 100,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('fl-pair',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                      child: SvgPaint(viewBox: vb, width: 220, height: 100, shapes: [
                    SvgShape.circle(70, 50, 22, stroke: c.accent, width: 4),
                    SvgShape.circle(150, 50, 22, stroke: c.accent, width: 4),
                  ])),
                  Positioned.fill(
                      child: Part.builder('fl-line',
                          builder: (_, v) => SvgPaint(
                              viewBox: vb,
                              width: 220,
                              height: 100,
                              draw: v.draw,
                              shapes: [SvgShape.path('M8 50C34 50 44 18 70 18S106 82 150 82 190 50 212 50', stroke: c.ink, width: 2.5)]))),
                ])),
          ),
          Positioned(left: 72, top: 12, child: Part('fl-mark', child: c.mark(size: 76, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'fl', size: 50, gap: 24);
    },
    intro: (c) => [
      _draw('fl-line', 0, 400),
      // The pair shows, then tightens toward the middle and gives way (one opacity track).
      Tk('fl-pair', _inHoldOut(.2, .55), dur: 720, ease: Ease.linear),
      Tk('fl-pair', const [Kf(t: Tf(sx: 1)), Kf(t: Tf(sx: .3))], dur: 360, ease: Ease.inOut, delay: 360),
      Tk('fl-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 470),
      ..._nameIn('fl', 440),
    ],
  ),

  // 7 — Mint Pop ---------------------------------------------------------------
  SplashDef(
    id: 'med-mint-pop',
    cat: 'medical',
    sub: 'dental',
    name: 'Mint Pop',
    line: 'The logo pops up on a mint tile with a small fresh burst of six dots that drift out and fade.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Mintmolar', 'tagline': 'Fresh smiles, on schedule', 'mark': 'tooth', 'bg': '#e6f6ef', 'ink': '#0e3226', 'accent': '#138a66', 'homeBg': '#f6fcf9', 'homeInk': '#0e3226'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 6; i++)
            Positioned(
                left: 54,
                top: 54,
                width: 12,
                height: 12,
                child: Part('mp-dot$i', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)))),
          Positioned(
            left: 0,
            top: 0,
            width: 120,
            height: 120,
            child: Part('mp-tile',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.accent, .16, _white), borderRadius: BorderRadius.circular(36)),
                  child: Center(child: c.mark(size: 72, color: c.accent)),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'mp', size: 50, gap: 34);
    },
    intro: (c) => [
      Moves.scaleIn('mp-tile', 0, from: .9, spring: Spring.soft),
      // Each dot: one track that moves out and fades in, then away.
      for (var i = 0; i < 6; i++) _mintDot(i),
      ..._nameIn('mp', 440),
    ],
  ),

  // 8 — Chair Slot -------------------------------------------------------------
  SplashDef(
    id: 'med-chair-slot',
    cat: 'medical',
    sub: 'dental',
    name: 'Chair Slot',
    line: 'A rounded band slides into its slot carrying the next visit, then the name settles beneath it.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Chairtime', 'tagline': 'Never miss a check-up', 'mark': 'tooth', 'bg': '#f5f1ea', 'ink': '#1e2a33', 'accent': '#276a89', 'homeBg': '#fffdf9', 'homeInk': '#1e2a33', 'sale': 'Due in 2 weeks'},
    build: (c) {
      final band = Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(27)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          c.mark(size: 26, color: _white),
          const SizedBox(width: 10),
          Line(c.a.sale ?? '', SplashFonts.sans(size: 17, weight: FontWeight.w600, color: _white, height: 1)),
        ]),
      );
      final slot = Part('cs-slot',
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(color: cmix(c.ink, .08, c.bg), borderRadius: BorderRadius.circular(32)),
            child: ClipRRect(borderRadius: BorderRadius.circular(27), child: Part('cs-band', child: band)),
          ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          slot,
          const SizedBox(height: 34),
          Part('cs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 12),
          Part('cs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('cs-slot', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
      Tk('cs-band', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 120),
      Tk('cs-band', const [Kf(t: Tf(xp: -1.02)), Kf(t: Tf())], dur: 520, ease: Ease.out, delay: 120),
      ..._nameIn('cs', 440),
    ],
  ),

  // ===================== LAB TESTS ============================================

  // 9 — Vial Fill --------------------------------------------------------------
  SplashDef(
    id: 'med-vial-fill',
    cat: 'medical',
    sub: 'labtests',
    name: 'Vial Fill',
    line: 'A rounded vial outline draws itself, then a calm level of colour rises halfway up inside it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Vialbright', 'tagline': 'Home tests, clear next steps', 'mark': 'check', 'bg': '#eef2fa', 'ink': '#18213d', 'accent': '#4a5fe0', 'homeBg': '#f8faff', 'homeInk': '#18213d'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 96, 176);
      // Tube: 56 wide inside, 132 tall, round bottom; cap on top.
      final art = SizedBox(
        width: 96,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 24,
            top: 34,
            width: 48,
            height: 128,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
              child: Stack(children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 62,
                  child: Part('vf-level',
                      child: ColoredBox(
                        color: c.accent,
                        child: Stack(children: [
                          Positioned(left: 8, top: 10, width: 6, height: 30, child: Opacity(opacity: .35, child: _box(6, 30, _white, BorderRadius.circular(3)))),
                        ]),
                      )),
                ),
              ]),
            ),
          ),
          Positioned.fill(
              child: Part.builder('vf-glass',
                  builder: (_, v) => SvgPaint(viewBox: vb, width: 96, height: 176, draw: v.draw, shapes: [SvgShape.path('M20 30V142a28 28 0 0 0 56 0V30', stroke: c.ink, width: 5)]))),
          Positioned.fill(child: Part('vf-cap', child: SvgPaint(viewBox: vb, width: 96, height: 176, shapes: [SvgShape.rect(12, 8, 72, 20, rx: 8, fill: c.ink)]))),
        ]),
      );
      return _col(c, art, pre: 'vf', size: 50, gap: 26);
    },
    intro: (c) => [
      _draw('vf-glass', 0, 440),
      Tk('vf-cap', const [Kf(o: 0, t: Tf(y: -8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 200),
      Tk('vf-level', const [Kf(t: Tf(yp: 1)), Kf(t: Tf())], dur: 460, ease: Ease.out, delay: 340),
      ..._nameIn('vf', 440),
    ],
  ),

  // 10 — Bar Settle ------------------------------------------------------------
  SplashDef(
    id: 'med-bar-settle',
    cat: 'medical',
    sub: 'labtests',
    name: 'Bar Settle',
    line: 'Four plain bars grow one after another, then fold together into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Panelwise', 'tagline': 'Your lab visit, made simple', 'mark': 'check', 'bg': '#16213a', 'ink': '#eef2fb', 'accent': '#8fb4ff', 'homeBg': '#f5f7fc', 'homeInk': '#16213a'},
    build: (c) {
      final art = SizedBox(
        width: 164,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 4; i++)
            Positioned(
              left: 28.0 + i * 30,
              bottom: 8,
              width: 20,
              height: _barH[i],
              child: Part('bs-bar$i', child: _box(20, _barH[i], cmix(c.ink, .3, c.bg), BorderRadius.circular(10))),
            ),
          Positioned(left: 38, top: 16, child: Part('bs-mark', child: c.mark(size: 88, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'bs', size: 50, gap: 26);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++)
        Tk('bs-bar$i', [
          Kf(clip: ClipInset.pct(1, 0, 0, 0, radius: 10)),
          Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 10)),
        ], dur: 300, ease: Ease.out, delay: i * 70),
      // Fold: each bar slides to the middle and shortens, then gives way.
      for (var i = 0; i < 4; i++) Tk('bs-bar$i', [const Kf(t: Tf()), Kf(t: Tf(x: (1.5 - i) * 30, sy: .4))], dur: 300, ease: Ease.inOut, delay: 460),
      for (var i = 0; i < 4; i++)
        Tk('bs-bar$i', const [Kf(o: 1, off: 0), Kf(o: 1, off: .62, ease: Ease.exit), Kf(o: 0, off: 1)], dur: 760, ease: Ease.linear),
      Tk('bs-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 560),
      ..._nameIn('bs', 460),
    ],
  ),
];

/// Bar Settle's bar heights.
const _barH = [58.0, 92.0, 72.0, 104.0];

/// Mint Pop dot [i]: at angle i / 6 turn from 12 o'clock, out from r 54 via
/// 72 to 92 (`toFixed(1)` px), fading in then away.
Tk _mintDot(int i) {
  final a = (i / 6) * math.pi * 2 - math.pi / 2;
  Tf p(double r, double s) => Tf(x: toFixed(math.cos(a) * r), y: toFixed(math.sin(a) * r), s: s);
  return Tk('mp-dot$i', [
    Kf(o: 0, t: p(54, .6), off: 0, ease: Ease.out),
    Kf(o: 1, t: p(54 + 18, 1), off: .3, ease: Ease.out),
    Kf(o: 0, t: p(92, .7), off: 1),
  ], dur: 560, ease: Ease.linear, delay: 120 + i * 20);
}
