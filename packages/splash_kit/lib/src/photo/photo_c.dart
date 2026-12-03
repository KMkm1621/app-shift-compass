// Photo and video splashes C (variants/pho-c.js) — video editing, gallery &
// backup, filters. Photo & video is crafted and quiet, like a good camera:
// precise mechanics, warm film looks, no bounce-heavy springs, no flash.
// Every picture is drawn (a sun and a hill in the args colours), never a
// photo or a face; any number shown is the app's own value from `sale`.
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

// ---- Local helpers (the pho-c.js helpers) -----------------------------------

const _black = Color(0xFF000000);
const _paper = Color(0xFFFFFDF9);
const _tnum = [ui.FontFeature.tabularFigures()];

/// pho-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// pho-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// pho-c.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// pho-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `col(c, art, {pre, font, size, gap})`: the object, the name [gap] below
/// it, the tagline 12 px below that — centred on screen (`.sp-col`, gap 0).
/// [font] '' = Fraunces (`.sp-word`), 'sans'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) {
  final st = font == 'sans' ? SplashFonts.wordSans(c.ink, size: size) : SplashFonts.word(c.ink, size: size);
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

/// The name and tagline alone, centred (`.sp-center > .sp-col`, gap 0).
Widget _nameCol(SplashCtx c, String pre, double size) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(Color color, double r) => DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r)));

Widget _disc(Color color) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle));

/// `scene(w, h, k)`: a drawn picture (no photo) — a sun and a hill in tints
/// of the accent, every number `toFixed(1)` as the HTML writes it.
Widget _scene(SplashCtx c, double w, double h, [int k = 0]) {
  final i = k % 4;
  final sx = const [.7, .3, .62, .38][i] * w, sy = h * const [.32, .3, .36, .28][i];
  String f(double v) => v.toStringAsFixed(1);
  final hill = 'M0 ${_n(h)}V${f(h * .72)}L${f(w * .34)} ${f(h * .5)} ${f(w * .62)} ${f(h * .7)} ${f(w * .8)} ${f(h * .58)} ${_n(w)} ${f(h * .7)}V${_n(h)}Z';
  return SvgPaint(
    viewBox: Rect.fromLTWH(0, 0, w, h),
    width: w,
    height: h,
    shapes: [
      SvgShape.rect(0, 0, w, h, fill: cmix(c.accent, const [22, 30, 18, 26][i] / 100, c.bg)),
      SvgShape.circle(toFixed(sx), toFixed(sy), toFixed(h * .12), fill: cmix(c.accent, .7, c.bg)),
      SvgShape.path(hill, fill: cmix(c.accent, const [58, 48, 64, 52][i] / 100, c.bg)),
    ],
  );
}

/// A whole number written as JS does (`104`, not `104.0`).
String _n(double v) => v == v.roundToDouble() ? '${v.round()}' : '$v';

/// One rolling strip of `roller()`: its index among the strips, the rows it
/// runs ([k], `data-k`) and how many digits follow it ([r], `data-r`).
typedef _Strip = ({int k, int r});

/// `roller(value, H, cls)`: rolling digits — each digit of [value] runs up
/// from 0 to itself (the last one turns one more full round), the other
/// characters stay put. Returns the cells (one per character, [H] tall)
/// and the strips' data, in order; strip i is the part `<cls>i`.
(List<Widget>, List<_Strip>) _roller(String? value, double h, String cls, TextStyle st) {
  final chars = (value == null || value.isEmpty ? '0' : value).split('');
  final digit = RegExp(r'\d');
  final nd = chars.where(digit.hasMatch).length;
  var k = 0;
  final cells = <Widget>[];
  final strips = <_Strip>[];
  for (final ch in chars) {
    if (!digit.hasMatch(ch)) {
      cells.add(SizedBox(height: h, child: Line(ch, st)));
      continue;
    }
    final d = int.parse(ch), r = nd - 1 - k++;
    final steps = r == 0 ? 10 + d : d;
    // `clip-path: inset(0 -6px)`: a window [h] tall over the strip.
    cells.add(RollWindow(
      height: h,
      overflowX: 6,
      child: Part('$cls${strips.length}',
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (var j = 0; j <= steps; j++) SizedBox(height: h, child: Line('${j % 10}', st)),
          ])),
    ));
    strips.add((k: steps, r: r));
  }
  return (cells, strips);
}

/// Count Up's `sale` split as the HTML does: the number and what follows it.
(String, String) _countParts(String? sale) {
  final s = sale == null || sale.isEmpty ? '0' : sale;
  final m = RegExp(r'^([\d.,:]+)\s*(.*)$').firstMatch(s);
  if (m == null) return (sale ?? '', '');
  return (m.group(1)!, m.group(2)!);
}

/// Record Dot's clock: 600 30px/1 Space Grotesk, tabular, .02em, ink; each
/// cell 34 px tall with a 34 px line.
TextStyle _rdStyle(SplashCtx c) => SplashFonts.grotesk(size: 30, weight: FontWeight.w600, color: c.ink, height: 34 / 30, ls: .02).copyWith(fontFeatures: _tnum);

/// Count Up's number: 700 48px Space Grotesk, tabular, accent; 52 px cells.
TextStyle _cuStyle(SplashCtx c) => SplashFonts.grotesk(size: 48, weight: FontWeight.w700, color: c.accent, height: 52 / 48).copyWith(fontFeatures: _tnum);

/// Date Rails' month labels (generic, the same for every app).
const _months = ['March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'Today'];

const _cloudD = 'M19 48h27a11 11 0 0 0 1-22 15 15 0 0 0-28 4 9 9 0 0 0 0 18z';
const _checkD = 'M26 37.5l5 5 10-10';

/// Cloud Sync's `<g transform="translate(80 84) scale(1.7) translate(-33.5 -31.5)">`.
final _cloudG = const SvgXf(x: 80, y: 84, s: 1.7).nest(const SvgXf(x: -33.5, y: -31.5));

final List<SplashDef> photoC = [
  // ===================== VIDEO EDITING ========================================

  // 1 — Audio Flatten ----------------------------------------------------------
  SplashDef(
    id: 'pho-audio-flatten',
    cat: 'photo',
    sub: 'videoedit',
    name: 'Audio Flatten',
    line: 'A row of audio bars rises and falls once like a waveform, then lies flat as one thin line under the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Quietcut', 'tagline': 'Clean sound for every clip', 'mark': 'wave', 'bg': '#14161c', 'ink': '#f1efe9', 'accent': '#7fc8b8', 'homeBg': '#f5f6f4', 'homeInk': '#14161c'},
    build: (c) {
      const n = 19, step = 10.0, w = n * step - 4;
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('af-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          const SizedBox(height: 12),
          SizedBox(
            width: w,
            height: 3,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < n; i++) Positioned(left: i * step, top: -38.5, width: 6, height: 80, child: Part('af-bar$i', child: _box(c.accent, 3))),
              Positioned(left: 0, top: 0, width: w, height: 3, child: Part('af-line', child: _box(c.accent, 1.5))),
            ]),
          ),
          const SizedBox(height: 12),
          Part('af-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const n = 19, flat = Tf(sy: .0375);
      const k7 = [.95, .7, 1.0, .6, .85, .75, .9];
      return [
        // One waveform: a soft envelope, a little irregular, rising then falling.
        for (var i = 0; i < n; i++)
          Tk('af-bar$i', [
            const Kf(o: 0, t: flat, off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(sy: toFixed(math.max(.2, math.sin(math.pi * (i + .5) / n) * k7[i % 7]), 3)), off: .42, ease: Ease.inOut),
            const Kf(o: 1, t: flat, off: 1),
          ], dur: 560, ease: Ease.linear, delay: i * 16),
        // The dashes close into one continuous line as the last bars lie down.
        Tk('af-line', const [Kf(o: 0, t: Tf(sx: .6)), Kf(o: 1, t: Tf(sx: 1))], dur: 300, ease: Ease.out, delay: 560),
        ..._nameIn('af', 540),
      ];
    },
  ),

  // 2 — Record Dot -------------------------------------------------------------
  SplashDef(
    id: 'pho-record-dot',
    cat: 'photo',
    sub: 'videoedit',
    name: 'Record Dot',
    line: 'A record dot fades in large, the clip length counts up beside it, and the dot settles small as the name arrives.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Takewell', 'tagline': 'Shoot, cut, share', 'mark': 'play', 'sale': '0:15', 'bg': '#121212', 'ink': '#f7f1ec', 'accent': '#ff6b4a', 'homeBg': '#f8f6f4', 'homeInk': '#121212'},
    build: (c) {
      const h = 34.0;
      final (cells, _) = _roller(c.a.sale, h, 'rd-strip', _rdStyle(c));
      final art = SizedBox(
        height: h,
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
          SizedBox.square(dimension: 16, child: Part('rd-dot', child: _disc(c.accent))),
          const SizedBox(width: 14),
          Part('rd-time', child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: cells)),
        ]),
      );
      return _col(c, art, pre: 'rd', size: 48, gap: 26);
    },
    intro: (c) {
      const h = 34.0;
      final (_, strips) = _roller(c.a.sale, h, 'rd-strip', const TextStyle());
      return [
        // Fades in large, holds a breath, then settles small: the mark.
        Tk('rd-dot', const [
          Kf(o: 0, t: Tf(s: 1.8), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1.8), off: .3, ease: Ease.inOut),
          Kf(o: 1, t: Tf(s: 1), off: 1),
        ], dur: 680, ease: Ease.linear),
        _fadeIn('rd-time', 80, 220),
        // Counts up from 0:00; the last digit runs a full round and lands last.
        for (var i = 0; i < strips.length; i++)
          Tk('rd-strip$i', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -h * strips[i].k))],
              dur: strips[i].r == 0 ? 640 : 460, ease: strips[i].r == 0 ? Ease.cb(.3, .5, .25, 1) : Ease.out, delay: 100),
        ..._nameIn('rd', 520),
      ];
    },
  ),

  // ===================== GALLERY & BACKUP =====================================

  // 3 — Grid Fill --------------------------------------------------------------
  SplashDef(
    id: 'pho-grid-fill',
    cat: 'photo',
    sub: 'gallery',
    name: 'Grid Fill',
    line: 'A camera roll of tiles fades in corner to corner in a diagonal wave, then softens back to a faint grid behind the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pictile', 'tagline': 'Every photo, in its place', 'mark': 'lens', 'bg': '#f4efe6', 'ink': '#2b2118', 'accent': '#c8643b', 'homeBg': '#faf7f2', 'homeInk': '#2b2118'},
    build: (c) {
      const t = 70.0, g = 6.0, cols = 4, rows = 6;
      const ps = [34, 52, 22, 44, 60, 28, 48, 38];
      return Stack(children: [
        Positioned.fill(
          child: Center(
            child: SizedBox(
              width: cols * t + (cols - 1) * g,
              height: rows * t + (rows - 1) * g,
              child: Stack(children: [
                for (var i = 0; i < cols * rows; i++)
                  Positioned(
                    left: (i % cols) * (t + g),
                    top: (i ~/ cols) * (t + g),
                    width: t,
                    height: t,
                    child: Part('gf-t$i', child: _box(cmix(c.accent, ps[((i ~/ cols) * 3 + (i % cols) * 5) % 8] / 100, c.bg), 8)),
                  ),
              ]),
            ),
          ),
        ),
        Positioned.fill(child: _nameCol(c, 'gf', 52)),
      ]);
    },
    intro: (c) => [
      // One opacity track per tile: in with the wave, then back to faint.
      for (var i = 0; i < 24; i++)
        Tk('gf-t$i', const [
          Kf(o: 0, t: Tf(s: .92), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .42, ease: Ease.inOut),
          Kf(o: .08, t: Tf(s: 1), off: 1),
        ], dur: 520, ease: Ease.linear, delay: (i ~/ 4 + i % 4) * 34),
      ..._nameIn('gf', 480),
    ],
  ),

  // 4 — Cloud Sync -------------------------------------------------------------
  SplashDef(
    id: 'pho-cloud-sync',
    cat: 'photo',
    sub: 'gallery',
    name: 'Cloud Sync',
    line: 'A cloud outline draws, a short arc travels once round it like a sync, and a check draws inside the cloud.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Skyvault', 'tagline': 'Your library, backed up', 'mark': 'cloud', 'bg': '#0f1d2e', 'ink': '#eef4fb', 'accent': '#6cb6ff', 'homeBg': '#f3f7fc', 'homeInk': '#0f1d2e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 160);
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          // stroke-dasharray .2 .8 on pathLength 1, its offset moved.
          Positioned.fill(
              child: Part.builder('cs-arc',
                  builder: (_, v) => SvgPaint(viewBox: vb, shapes: [
                        SvgShape.circle(80, 80, 74, stroke: c.accent, width: 4, start: -90, dash: const [.2, .8], dashOffset: v.v ?? .2, pathLength: 1),
                      ]))),
          Positioned.fill(
              child: Part.builder('cs-cloud',
                  builder: (_, v) => SvgPaint(viewBox: vb, transform: _cloudG, draw: v.draw, shapes: [SvgShape.path(_cloudD, stroke: c.ink, width: 3)]))),
          Positioned.fill(
              child: Part.builder('cs-check',
                  builder: (_, v) => SvgPaint(viewBox: vb, transform: _cloudG, draw: v.draw, shapes: [SvgShape.path(_checkD, stroke: c.accent, width: 3.4)]))),
        ]),
      );
      return _col(c, art, pre: 'cs', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) => [
      _draw('cs-cloud', 0, 440, Ease.inOut),
      // A short arc runs once round the cloud (one track: shown, then gone).
      Tk('cs-arc', const [
        Kf(v: .2, o: 0, off: 0, ease: Ease.out),
        Kf(v: -.1, o: 1, off: .2, ease: Ease.inOut),
        Kf(v: -.75, o: 1, off: .8, ease: Ease.out),
        Kf(v: -.85, o: 0, off: 1),
      ], dur: 680, ease: Ease.linear, delay: 80),
      _draw('cs-check', 600, 280, Ease.out),
      ..._nameIn('cs', 500),
    ],
  ),

  // 5 — Stack Fan --------------------------------------------------------------
  SplashDef(
    id: 'pho-stack-fan',
    cat: 'photo',
    sub: 'gallery',
    name: 'Stack Fan',
    line: 'Four photo cards fan out from one point like a hand of prints, then square up into one neat stack.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fanfold', 'tagline': 'Albums that sort themselves', 'mark': 'lens', 'bg': '#f6f1ea', 'ink': '#2a2320', 'accent': '#8a4f7d', 'homeBg': '#fbf8f4', 'homeInk': '#2a2320'},
    build: (c) {
      Widget card(int k) => DecoratedBox(
            decoration: BoxDecoration(
              color: _paper,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [cssShadow(0, 6, 16, const Color.fromRGBO(42, 35, 32, .14))],
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(borderRadius: BorderRadius.circular(7), child: _scene(c, 104, 110, 3 - k)),
                const SizedBox(height: 9),
                SizedBox(width: 46, height: 5, child: _box(cmix(c.ink, .18, _paper), 3)),
              ]),
            ),
          );
      final art = SizedBox(
        width: 140,
        height: 162,
        child: Stack(clipBehavior: Clip.none, children: [
          // transform-origin: 60px 190px of the 120 × 150 card.
          for (var k = 0; k < 4; k++) Positioned(left: 10, top: 6, width: 120, height: 150, child: Part('sf-card$k', origin: const Alignment(0, 2 * 190 / 150 - 1), child: card(k))),
        ]),
      );
      return _col(c, art, pre: 'sf', size: 48, gap: 30);
    },
    intro: (c) {
      const fan = [-26.0, -9.0, 9.0, 26.0], end = [(0.0, -9.0), (0.0, -6.0), (0.0, -3.0), (0.0, 0.0)];
      return [
        for (var i = 0; i < 4; i++)
          Tk('sf-card$i', [
            const Kf(o: 0, t: Tf(x: 0, y: 14, rot: 0), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(x: 0, y: 0, rot: 0), off: .2, ease: Ease.inOut),
            Kf(o: 1, t: Tf(x: 0, y: 0, rot: fan[i]), off: .55, ease: Ease.out),
            Kf(o: 1, t: Tf(x: end[i].$1, y: end[i].$2, rot: 0), off: 1),
          ], dur: 760, ease: Ease.linear, delay: i * 24),
        ..._nameIn('sf', 520),
      ];
    },
  ),

  // 6 — Memory Zoom ------------------------------------------------------------
  SplashDef(
    id: 'pho-memory-zoom',
    cat: 'photo',
    sub: 'gallery',
    name: 'Memory Zoom',
    line: 'A small grid of tiles appears; the middle one, a drawn picture, zooms up over the grid into one large photo, and the name lands under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Glimpsed', 'tagline': 'Step back into the moment', 'mark': 'lens', 'bg': '#132520', 'ink': '#eef5ef', 'accent': '#9fd4a6', 'homeBg': '#f3f8f4', 'homeInk': '#132520'},
    build: (c) {
      const t = 64.0, g = 8.0, w = 3 * t + 2 * g; // 208: the grid, and the photo it becomes
      const ps = [26, 40, 20, 34, 0, 30, 18, 44, 24];
      final art = SizedBox(
        width: w,
        height: w,
        child: Stack(clipBehavior: Clip.none, children: [
          // The other tiles in their own layer, which fades once the photo
          // has covered them.
          Positioned.fill(
            child: Part('mz-grid',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < 9; i++)
                    if (i != 4)
                      Positioned(
                        left: (i % 3) * (t + g),
                        top: (i ~/ 3) * (t + g),
                        width: t,
                        height: t,
                        child: Part('mz-t$i', child: _box(cmix(c.accent, ps[i] / 100, c.bg), 10)),
                      ),
                ])),
          ),
          // The middle tile is the whole photo, clipped to its tile and its
          // picture scaled to fit it; last in paint order.
          Positioned(
            left: 0,
            top: 0,
            width: w,
            height: w,
            child: Part('mz-hero',
                child: ClipRRect(borderRadius: BorderRadius.circular(18), child: Part('mz-pic', child: _scene(c, w, w, 0)))),
          ),
        ]),
      );
      return _col(c, art, pre: 'mz', size: 52, gap: 28);
    },
    intro: (c) => [
      for (var i = 0; i < 9; i++)
        if (i != 4) Tk('mz-t$i', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 40 + ((i ~/ 3 - 1).abs() + (i % 3 - 1).abs()) * 40),
      Tk('mz-hero', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out),
      // The tile's window opens to the whole grid while its picture zooms
      // with it (same curve), so the small tile grows into one large photo.
      Tk('mz-hero', const [Kf(clip: ClipInset(Len(72), Len(72), Len(72), Len(72), radius: 10)), Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 18))],
          dur: 560, ease: Ease.inOut, delay: 240),
      Tk('mz-pic', const [Kf(t: Tf(s: 64 / 208)), Kf(t: Tf())], dur: 560, ease: Ease.inOut, delay: 240),
      Tk('mz-grid', const [Kf(o: 1), Kf(o: 0)], dur: 240, ease: Ease.out, delay: 600),
      ..._nameIn('mz', 560),
    ],
  ),

  // 7 — Count Up ---------------------------------------------------------------
  SplashDef(
    id: 'pho-count-up',
    cat: 'photo',
    sub: 'gallery',
    name: 'Count Up',
    line: 'The photo count rolls up digit by digit in even figures, a rule draws under it, and then the name lands.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Tallyroll', 'tagline': 'Every shot, counted and kept', 'mark': 'lens', 'sale': '2,318 photos', 'bg': '#eef2f8', 'ink': '#18223a', 'accent': '#3d5bd9', 'homeBg': '#f7f9fc', 'homeInk': '#18223a'},
    build: (c) {
      const h = 52.0;
      final (figs, unit) = _countParts(c.a.sale);
      final (cells, _) = _roller(figs, h, 'cu-strip', _cuStyle(c));
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('cu-num', child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: cells)),
        const SizedBox(height: 10),
        Part.builder('cu-rule',
            builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 120, 4), width: 120, height: 4, draw: v.draw, shapes: [
                  SvgShape.path('M2 2H118', stroke: c.accent, width: 2.5, opacity: .5),
                ])),
        if (unit.isNotEmpty) ...[
          const SizedBox(height: 10),
          Part('cu-unit', child: Line(unit, SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: c.muted, height: 1, ls: .16), upper: true)),
        ],
      ]);
      return _col(c, art, pre: 'cu', size: 46, gap: 30);
    },
    intro: (c) {
      const h = 52.0;
      final (figs, unit) = _countParts(c.a.sale);
      final (_, strips) = _roller(figs, h, 'cu-strip', const TextStyle());
      return [
        _fadeIn('cu-num', 0, 200),
        // Left digits land first, the units digit turns one round more and lands last.
        for (var i = 0; i < strips.length; i++)
          Tk('cu-strip$i', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -h * strips[i].k))],
              dur: 380 + math.min(strips[i].r, 3) * -40 + (strips[i].r == 0 ? 300 : 120), ease: Ease.cb(.25, .6, .2, 1), delay: 30),
        _draw('cu-rule', 300, 380, Ease.inOut),
        if (unit.isNotEmpty) _fadeUp('cu-unit', 380, 280, 4),
        ..._nameIn('cu', 560),
      ];
    },
  ),

  // 8 — Date Rails -------------------------------------------------------------
  SplashDef(
    id: 'pho-date-rails',
    cat: 'photo',
    sub: 'gallery',
    name: 'Date Rails',
    line: 'A column of month labels scrolls between two rails and slows to a stop on “Today”.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Monthline', 'tagline': 'Your years, scrolled in a second', 'mark': 'lens', 'bg': '#f3f0f8', 'ink': '#231c33', 'accent': '#6a4bc4', 'homeBg': '#faf9fc', 'homeInk': '#231c33'},
    build: (c) {
      const r = 38.0, w = 220.0, n = 9;
      final rail = _box(cmix(c.ink, .22, c.bg), 1);
      Widget tick() => Opacity(opacity: .3, child: _box(c.ink, 1));
      final art = Part('dr-box',
          child: SizedBox(
            width: w,
            height: r * 3,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: 0, bottom: 0, width: 2, child: rail),
              Positioned(right: 0, top: 0, bottom: 0, width: 2, child: rail),
              // clip-path: inset(0) — the box.
              Positioned.fill(
                child: ClipRect(
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      width: w,
                      height: r * n,
                      child: Part('dr-strip',
                          child: Stack(clipBehavior: Clip.none, children: [
                            for (var i = 0; i < n; i++)
                              Positioned(
                                left: 0,
                                top: i * r,
                                width: w,
                                height: r,
                                child: Opacity(
                                  opacity: i == n - 1 ? 1 : .42,
                                  child: Center(
                                      child: Line(_months[i],
                                          SplashFonts.grotesk(size: i == n - 1 ? 24 : 20, weight: FontWeight.w600, color: i == n - 1 ? c.accent : c.ink, height: r / (i == n - 1 ? 24 : 20)))),
                                ),
                              ),
                            // The ticks: one column at left 1 px, one at right 1 px, each left −4 px.
                            for (var i = 0; i < n; i++) ...[
                              Positioned(left: 1 - 4, top: i * r + r / 2 - 1, width: 8, height: 2, child: tick()),
                              Positioned(left: w - 1 - 4, top: i * r + r / 2 - 1, width: 8, height: 2, child: tick()),
                            ],
                          ])),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      width: w,
                      height: r * 1.6,
                      child: DecoratedBox(
                          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.bg, c.bg.withValues(alpha: 0)]))),
                    ),
                  ]),
                ),
              ),
              Positioned(left: -4, top: r * 2.5 - 5, width: 10, height: 10, child: Part('dr-dot', child: _disc(c.accent))),
              Positioned(left: w - 6, top: r * 2.5 - 5, width: 10, height: 10, child: Part('dr-dot2', child: _disc(c.accent))),
            ]),
          ));
      return _col(c, art, pre: 'dr', size: 48, gap: 26);
    },
    intro: (c) {
      const r = 38.0, n = 9;
      return [
        _fadeIn('dr-box', 0, 220),
        // A fast flick that slows to a stop with "Today" on the bottom row.
        Tk('dr-strip', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: -(n - 3) * r))], dur: 760, ease: Ease.cb(.2, .7, .15, 1), delay: 40),
        Tk('dr-dot', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 620),
        Tk('dr-dot2', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 260, ease: Ease.out, delay: 620),
        ..._nameIn('dr', 540),
      ];
    },
  ),

  // 9 — Private Lock -----------------------------------------------------------
  SplashDef(
    id: 'pho-private-lock',
    cat: 'photo',
    sub: 'gallery',
    name: 'Private Lock',
    line: 'A photo tile appears, a lock outline draws round it as its body, and the shackle draws and clicks shut on top.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hushfolio', 'tagline': 'Private photos stay private', 'mark': 'shield', 'bg': '#201a22', 'ink': '#f4edf3', 'accent': '#e892a8', 'homeBg': '#faf7f9', 'homeInk': '#201a22'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 140, 168);
      final art = SizedBox(
        width: 140,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 24, top: 76, width: 92, height: 70, child: Part('pl-tile', child: ClipRRect(borderRadius: BorderRadius.circular(9), child: _scene(c, 92, 70, 1)))),
          // SVG defaults: butt caps, miter joins.
          Positioned.fill(
              child: Part.builder('pl-body',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                        SvgShape.rect(12, 64, 116, 94, rx: 18, stroke: c.ink, width: 5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                      ]))),
          Positioned.fill(
              child: Part('pl-shk',
                  child: Part.builder('pl-shackle',
                      builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                            SvgShape.path('M38 64V42a32 32 0 0 1 64 0v22', stroke: c.ink, width: 7),
                          ])))),
        ]),
      );
      return _col(c, art, pre: 'pl', size: 48, gap: 24);
    },
    intro: (c) => [
      Tk('pl-tile', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out),
      _draw('pl-body', 120, 480, Ease.inOut),
      _draw('pl-shackle', 360, 340, Ease.out),
      // The click: the shackle sits a few px high and drops home.
      Tk('pl-shk', const [
        Kf(t: Tf(y: -7), off: 0),
        Kf(t: Tf(y: -7), off: .55, ease: Ease.out),
        Kf(t: Tf(y: 0), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 360),
      ..._nameIn('pl', 560),
    ],
  ),

  // ===================== FILTERS & FILM =======================================

  // 10 — Film Advance ----------------------------------------------------------
  SplashDef(
    id: 'pho-film-advance',
    cat: 'photo',
    sub: 'filters',
    name: 'Film Advance',
    line: 'A sprocketed film strip winds one frame to the left and stops; the name appears in the frame at the centre.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Halfframe', 'tagline': 'Warm film looks, one tap', 'mark': 'lens', 'bg': '#2a1d14', 'ink': '#f6e9d7', 'accent': '#e8a24a', 'homeBg': '#faf5ee', 'homeInk': '#2a1d14'},
    build: (c) {
      const fw = 270.0, step = 290.0, bh = 186.0, nFrames = 5, x0 = 60 - step * 2; // frame 2 ends centred
      const l = x0 - 10, wd = step * nFrames + 20;
      final film = cmix(c.bg, .45, _black);
      final nHoles = (wd / 22).ceil();
      final strip = SvgPaint(
        viewBox: const Rect.fromLTWH(0, 0, wd, bh),
        width: wd,
        height: bh,
        shapes: [
          SvgShape.rect(0, 0, wd, bh, fill: film),
          for (final y in const [10.0, bh - 19])
            for (var i = 0; i < nHoles; i++) SvgShape.rect(i * 22.0 + 6, y, 12, 9, rx: 2, fill: c.bg),
          for (var i = 0; i < nFrames; i++) SvgShape.rect(10 + i * step, 30, fw, 126, rx: 6, fill: cmix(c.accent, (i == 2 ? 20 : 13) / 100, film)),
        ],
      );
      return Center(
        child: SizedBox(
          width: 390,
          height: bh,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(left: l, top: 0, width: wd, height: bh, child: Part('fa-strip', child: strip)),
            Positioned(
              left: 60,
              top: 30,
              width: fw,
              height: 126,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Part('fa-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42))),
                  const SizedBox(height: 10),
                  Part('fa-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                ]),
              ),
            ),
          ]),
        ),
      );
    },
    intro: (c) => [
      _fadeIn('fa-strip', 0, 220),
      // One frame advance: a firm start, a soft stop on the centre frame.
      Tk('fa-strip', const [Kf(t: Tf(x: 290)), Kf(t: Tf(x: 0))], dur: 640, ease: Ease.cb(.55, 0, .2, 1), delay: 60),
      Tk('fa-word', const [Kf(o: 0, t: Tf(s: .97)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 600),
      _fadeUp('fa-tag', 680, 280, 4),
    ],
  ),
];
