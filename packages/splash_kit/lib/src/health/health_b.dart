// Health splashes B (variants/hlt-b.js) — running and yoga.
// Running may move with energy (still no big spins or zooms); yoga is calm:
// ease-out only, no bounce, no overshoot. Goals and metrics come from `sale`.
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

// ---- Local helpers (the hlt-b.js helpers) -------------------------------------

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// hlt-b.js `fadeUp(c, el, delay, dur = 320, dy = 10)`.
Tk _fadeUp(String p, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(p, delay, dur, dy);

/// hlt-b.js `fadeIn(c, el, delay, dur = 300)`.
Tk _fadeIn(String p, num delay, [int dur = 300]) => Moves.fadeIn(p, delay, dur);

/// hlt-b.js `blurIn(c, el, delay, dur = 360, dy = 10)`.
Tk _blurIn(String p, num delay, [int dur = 360, double dy = 10]) => Moves.blurIn(p, delay, dur, dy);

/// hlt-b.js `draw(c, el, delay, dur, ease = E.inOut)`.
Tk _draw(String p, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(p, delay, dur, ease);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// A full-width row at [top] (`left:0;right:0`), its content centred.
Widget _row(double top, Widget child) => Positioned(left: 0, right: 0, top: top, child: Center(child: child));

/// `.sp-word` of [size] in the class [cls] ('', 'sans', 'grotesk').
TextStyle _word(SplashCtx c, String cls, double size, [Color? color]) => switch (cls) {
      'sans' => SplashFonts.wordSans(color ?? c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(color ?? c.ink, size: size),
      _ => SplashFonts.word(color ?? c.ink, size: size),
    };

/// `nameBlock(c, top, {cls, size = 48, gap = 12})`: a centred name
/// (`hb-word`) over the tagline (`hb-tag`), its top at [top].
Widget _nameBlock(SplashCtx c, double top, {String cls = '', double size = 48, double gap = 12}) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('hb-word', child: Line(c.a.brand, _word(c, cls, size))),
        SizedBox(height: gap),
        Part('hb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// Elevation's soft fill: the profile closed to the base, filled with a
/// top → bottom gradient over the path's own box (objectBoundingBox: y 22 →
/// 140), accent .34 → 0.
class _ElevFillPaint extends CustomPainter {
  _ElevFillPaint(this.path, this.accent);
  final Path path;
  final Color accent;
  @override
  void paint(Canvas canvas, Size size) {
    final b = path.getBounds();
    final shader = ui.Gradient.linear(Offset(0, b.top), Offset(0, b.bottom), [accent.withValues(alpha: .34), accent.withValues(alpha: 0)]);
    canvas.drawPath(path, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_ElevFillPaint o) => o.accent != accent || o.path != path;
}

/// Spine line: the curve stroked with `vector-effect: non-scaling-stroke` —
/// the bend transform (about 140, 30 of the 280 × 60 box) moves the path
/// but the stroke stays 3 px wide; drawn on to [draw].
class _SpinePaint extends CustomPainter {
  _SpinePaint(this.tf, this.draw, this.color);
  final Tf tf;
  final double draw;
  final Color color;
  static final Path _path = parseSvgPath('M8 30C52 30 78 14 140 30S228 46 272 30');
  @override
  void paint(Canvas canvas, Size size) {
    final p = drawnPath(tfPath(_path, tf, origin: const Offset(140, 30), size: const Size(280, 60)), draw);
    canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = color);
  }

  @override
  bool shouldRepaint(_SpinePaint o) => o.tf != tf || o.draw != draw || o.color != color;
}

// Wheel spokes: 8 lines from the hub to radius 25 (toFixed(2), as the HTML).
final List<String> _spokes = [
  for (var i = 0; i < 8; i++) 'M32 32L${toFixed(32 + 25 * math.cos(i * math.pi / 4), 2)} ${toFixed(32 + 25 * math.sin(i * math.pi / 4), 2)}',
];

// Elevation points.
const List<(double, double)> _elevPts = [(0, 128), (28, 112), (54, 118), (88, 84), (116, 94), (150, 54), (174, 66), (206, 22), (232, 46), (262, 38), (292, 80), (320, 96)];
final String _elevLine = 'M${_elevPts.map((p) => '${p.$1} ${p.$2}').join(' L')}';

// Sun rays: radii 78 → 96 around (130, 100), toFixed(1) as the HTML.
final List<String> _rays = [
  for (var i = 0; i < 7; i++)
    () {
      final t = math.pi + (i + 1) * (math.pi / 8);
      return 'M${toFixed(130 + 78 * math.cos(t))} ${toFixed(100 + 78 * math.sin(t))}L${toFixed(130 + 96 * math.cos(t))} ${toFixed(100 + 96 * math.sin(t))}';
    }(),
];

const List<double> _lotusAngles = [-66, 66, -44, 44, -22, 22, 0];
const String _petal = 'M110 118C92 92 92 52 110 24C128 52 128 92 110 118Z';

const List<String> _defaultZones = ['#4fb3ff', '#3fd6a6', '#f5d046', '#ff9d3c', '#ff5a4f'];

List<Color> _zones(SplashCtx c) {
  final z = (c.a['zones'] as List?)?.cast<String>() ?? _defaultZones;
  return [for (final s in z) SplashArgs.parseHex(s) ?? c.accent];
}

/// Step counter: the sale split into the number and the rest.
(String, String) _steps(SplashCtx c) {
  final s = c.a.sale ?? '10,000';
  final m = RegExp(r'^([\d.,]+)\s*(.*)$').firstMatch(s);
  return m == null ? (s, '') : (m.group(1)!, m.group(2)!);
}

final List<SplashDef> healthB = [
  // ===================== RUNNING =============================================

  // 1 — Wheel spin-up.
  SplashDef(
    id: 'hlt-wheel-spin',
    cat: 'health',
    sub: 'run',
    name: 'Wheel spin-up',
    line: 'Two small spoked wheels roll in and spin up, then stop; the name appears between them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Spinwell',
      'tagline': 'Ride it, run it, log it',
      'mark': 'wave',
      'bg': '#0f1f1c',
      'ink': '#f4f1ea',
      'accent': '#ffb547',
      'sale': '42 km this week',
      'categories': ['Ride', 'Run', 'Recover', 'Routes'],
    },
    build: (c) {
      Widget wheel(int k) => Part(
            'ws-w$k',
            child: SizedBox(
              width: 64,
              height: 64,
              child: Part(
                'ws-r$k',
                child: SvgPaint(width: 64, height: 64, shapes: [
                  SvgShape.circle(32, 32, 28, stroke: c.accent, width: 4),
                  for (final d in _spokes) SvgShape.path(d, stroke: c.ink, width: 1.6, opacity: .55),
                  SvgShape.circle(32, 32, 4.5, fill: c.ink),
                ]),
              ),
            ),
          );
      return StageBox(children: [
        _row(
          364,
          SizedBox(
            height: 64,
            child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
              wheel(0),
              const SizedBox(width: 20),
              Part('ws-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 42))),
              const SizedBox(width: 20),
              wheel(1),
            ]),
          ),
        ),
        _row(446, Part('ws-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++) ...[
        Tk('ws-w$i', const [Kf(o: 0, t: Tf(x: -28)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: i * 60),
        // Spin up (accelerate), then brake to a stop: one and a half turns.
        Tk('ws-r$i', const [Kf(t: Tf(rot: -540)), Kf(t: Tf())], dur: 760, ease: Ease.cb(.45, 0, .2, 1), delay: i * 60),
      ],
      _blurIn('ws-word', 520, 360, 0),
      _fadeUp('ws-tag', 640, 280, 6),
    ],
  ),

  // 2 — Elevation profile.
  SplashDef(
    id: 'hlt-elevation',
    cat: 'health',
    sub: 'run',
    name: 'Elevation profile',
    line: 'A trail’s elevation line draws left to right with a soft fill under it; the summit is marked, then the name.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Ridgeline',
      'tagline': 'Trail runs, mapped',
      'mark': 'pin',
      'bg': '#f4efe6',
      'ink': '#1d2b24',
      'accent': '#3f7d5a',
      'sale': '1,240 m',
      'categories': ['Trails', 'Climbs', 'Long run', 'Recovery'],
    },
    build: (c) {
      final fill = parseSvgPath('$_elevLine L320 140 L0 140 Z');
      const vb = Rect.fromLTWH(0, 0, 320, 140);
      return StageBox(children: [
        _at(
          35,
          258,
          320,
          140,
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('el-fill', child: CustomPaint(painter: _ElevFillPaint(fill, c.accent)))),
            Positioned.fill(
              child: Part.builder('el-base',
                  builder: (_, v) => SvgPaint(
                      viewBox: vb,
                      width: 320,
                      height: 140,
                      draw: v.draw,
                      shapes: [SvgShape.path('M0 139.5H320', stroke: c.ink, width: 1, opacity: .18, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
            ),
            Positioned.fill(
              child: Part.builder('el-line',
                  builder: (_, v) => SvgPaint(viewBox: vb, width: 320, height: 140, draw: v.draw, shapes: [SvgShape.path(_elevLine, stroke: c.accent, width: 3)])),
            ),
            _at(
                199,
                15,
                14,
                14,
                Part('el-dot',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle, border: Border.all(color: c.accent, width: 3.5)),
                    ))),
            Positioned(
              left: 156,
              width: 100,
              top: -14,
              child: Part(
                'el-peak',
                child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 13, weight: FontWeight.w600, height: 1, color: c.muted)),
              ),
            ),
          ]),
        ),
        _nameBlock(c, 440, size: 50),
      ]);
    },
    intro: (c) => [
      _draw('el-base', 0, 420, Ease.out),
      _draw('el-line', 40, 700, Ease.cb(.4, 0, .2, 1)),
      Tk('el-fill', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 700, ease: Ease.cb(.4, 0, .2, 1), delay: 40),
      Tk('el-dot', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 480),
      _fadeUp('el-peak', 540, 300, 6),
      _blurIn('hb-word', 560, 380),
      _fadeUp('hb-tag', 660, 300, 6),
    ],
  ),

  // 3 — Step counter.
  SplashDef(
    id: 'hlt-step-counter',
    cat: 'health',
    sub: 'run',
    name: 'Step counter',
    line: 'The daily goal rolls up digit by digit while a ring closes around it; the name settles below.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Stepwise',
      'tagline': 'Every step, counted',
      'mark': 'check',
      'bg': '#0e1a2b',
      'ink': '#ffffff',
      'accent': '#4be3a0',
      'sale': '10,000 steps',
      'categories': ['Walk', 'Run', 'Hike', 'Recovery'],
    },
    build: (c) {
      final (num, rest) = _steps(c);
      // font: 700 40px/1 grotesk, −.02em, tabular figures.
      final st = SplashFonts.grotesk(size: 40, weight: FontWeight.w700, height: 1, ls: -.02, color: c.ink).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);
      var di = 0;
      final cells = <Widget>[];
      for (final ch in num.split('')) {
        if (RegExp(r'\d').hasMatch(ch)) {
          final i = di++;
          // A 1em-high window (clip-path inset(0 -12px)) over a strip of
          // 0–9, 0–9 that rolls up to the digit.
          cells.add(RollWindow(
            height: 40,
            overflowX: 12,
            child: Part(
              'sc-strip$i',
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (var k = 0; k < 20; k++) SizedBox(height: 40, child: Line('${k % 10}', st)),
              ]),
            ),
          ));
        } else {
          cells.add(SizedBox(height: 40, child: Line(ch, st)));
        }
      }
      return StageBox(children: [
        _at(
          95,
          226,
          200,
          200,
          Stack(children: [
            Positioned.fill(
              child: Part('sc-track', child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 200, 200), shapes: [SvgShape.circle(100, 100, 88, stroke: c.ink, width: 10, opacity: .12)])),
            ),
            Positioned.fill(
              // circle r 88 turned −90°: starts at 12 o'clock, clockwise.
              child: Part.builder('sc-ring',
                  builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 200, 200),
                      draw: v.draw,
                      shapes: [SvgShape.path('M100 12A88 88 0 1 1 100 188A88 88 0 1 1 100 12', stroke: c.accent, width: 10)])),
            ),
            Positioned.fill(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('sc-num', child: Row(mainAxisSize: MainAxisSize.min, children: cells)),
                  if (rest.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Part('sc-unit', child: Line(rest, SplashFonts.sans(size: 13, weight: FontWeight.w500, height: 1, ls: .04, color: c.muted))),
                  ],
                ]),
              ),
            ),
          ]),
        ),
        _nameBlock(c, 462, cls: 'grotesk', size: 46),
      ]);
    },
    intro: (c) {
      final (num, rest) = _steps(c);
      final ds = [for (final ch in num.split('')) if (RegExp(r'\d').hasMatch(ch)) int.parse(ch)];
      final n = ds.length;
      return [
        _fadeIn('sc-track', 0, 260),
        _draw('sc-ring', 40, 780, Ease.cb(.4, 0, .2, 1)),
        _fadeIn('sc-num', 60, 200),
        for (var i = 0; i < n; i++)
          Tk('sc-strip$i', [const Kf(t: Tf()), Kf(t: Tf(y: -(10 + ds[i]) * 40.0))], dur: 560 + (n - 1 - i) * 50, ease: Ease.cb(.3, 0, .15, 1), delay: 80 + i * 30),
        if (rest.isNotEmpty) _fadeUp('sc-unit', 420, 300, 4),
        _blurIn('hb-word', 560, 380),
        _fadeUp('hb-tag', 660, 300, 6),
      ];
    },
  ),

  // 4 — Footprints.
  SplashDef(
    id: 'hlt-footprints',
    cat: 'health',
    sub: 'run',
    name: 'Footprints',
    line: 'Four shoe prints step in from the left, each fading behind the next; where the last lands, the logo appears and the name settles under it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Trailmark',
      'tagline': 'Walk more, every day',
      'mark': 'wave',
      'bg': '#fff4ec',
      'ink': '#2b1b14',
      'accent': '#e8582c',
      'sale': '8,200 steps',
      'categories': ['Walk', 'Run', 'Hike', 'Rest'],
    },
    build: (c) {
      Widget print(int i) {
        final x = 46.0 + i * 30, y = i.isOdd ? 346.0 : 314.0;
        Widget shoe = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 44, 22), width: 40, height: 20, shapes: [
          SvgShape.path('M6 11c0-4.6 2.6-8 6-8s5 3.2 5 8-1.6 8-5 8-6-3.4-6-8z', fill: c.accent),
          SvgShape.path('M20 11c0-5.6 4.6-9 11-9 6.8 0 11 4 11 8.6 0 4.8-4.6 9.4-11 9.4-6.4 0-11-3.4-11-9z', fill: c.accent),
        ]);
        if (i.isOdd) shoe = Transform.flip(flipY: true, child: shoe);
        return _at(x - 20, y - 10, 40, 20, Part('fp-p$i', child: shoe));
      }

      return StageBox(children: [
        for (var i = 0; i < 4; i++) print(i),
        _at(163, 298, 64, 64, Part('fp-mark', child: c.mark(size: 64, color: c.accent))),
        _nameBlock(c, 386, cls: 'sans', size: 46),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++)
        Tk('fp-p$i', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .2),
          Kf(o: 1, off: .55, ease: Ease.exit),
          Kf(o: 0, off: 1),
        ], dur: 560, ease: Ease.linear, delay: 20 + i * 110),
      Tk('fp-mark', const [Kf(o: 0, t: Tf(x: -12)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 400),
      _blurIn('hb-word', 540, 380),
      _fadeUp('hb-tag', 640, 300, 6),
    ],
  ),

  // 5 — Heart-rate zone bar.
  SplashDef(
    id: 'hlt-zone-bar',
    cat: 'health',
    sub: 'run',
    name: 'Heart zone bar',
    line: 'Five heart-rate zone segments light up in turn from cool to warm under the logo; the name settles beneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Zonely',
      'tagline': 'Train in the right zone',
      'mark': 'wave',
      'bg': '#111214',
      'ink': '#f5f5f7',
      'accent': '#ff6b4a',
      'sale': 'Zone 2 · 42 min',
      'zones': ['#4fb3ff', '#3fd6a6', '#f5d046', '#ff9d3c', '#ff5a4f'],
      'categories': ['Easy', 'Tempo', 'Threshold', 'Max'],
    },
    build: (c) {
      final zs = _zones(c);
      const r = BorderRadius.all(Radius.circular(5));
      return StageBox(children: [
        _at(163, 262, 64, 64, Part('zb-mark', child: c.mark(size: 64, color: zs[4]))),
        _row(
          350,
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < zs.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Part(
                'zb-t$i',
                child: SizedBox(
                  width: 52,
                  height: 10,
                  child: Stack(children: [
                    Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .12, transparent), borderRadius: r))),
                    Positioned.fill(child: Part('zb-f$i', child: DecoratedBox(decoration: BoxDecoration(color: zs[i], borderRadius: r)))),
                  ]),
                ),
              ),
            ],
          ]),
        ),
        _nameBlock(c, 392, cls: 'grotesk', size: 46),
      ]);
    },
    intro: (c) {
      final n = _zones(c).length;
      return [
        for (var i = 0; i < n; i++) _fadeIn('zb-t$i', i * 30, 240),
        for (var i = 0; i < n; i++)
          Tk('zb-f$i', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 5)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 5))], dur: 200, ease: Ease.out, delay: 120 + i * 90),
        Tk('zb-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 470),
        _blurIn('hb-word', 560, 380),
        _fadeUp('hb-tag', 660, 300, 6),
      ];
    },
  ),

  // ===================== YOGA ================================================

  // 6 — Sun salutation.
  SplashDef(
    id: 'hlt-sun-salutation',
    cat: 'health',
    sub: 'yoga',
    name: 'Sun salutation',
    line: 'A half sun rises along a gentle arc over a horizon line, its rays fade in one by one, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Sunward',
      'tagline': 'Morning flow, every day',
      'mark': 'spark',
      'bg': '#fbeee0',
      'ink': '#3a2a20',
      'accent': '#e07a3f',
      'sale': '20 min',
      'categories': ['Morning', 'Flow', 'Stretch', 'Restore'],
    },
    build: (c) {
      // Sun centre on the horizon at (195, 388); rays on radii 78 → 96.
      return StageBox(children: [
        for (var i = 0; i < _rays.length; i++)
          _at(
              65,
              288,
              260,
              100,
              Part.builder('ss-ray$i',
                  builder: (_, v) => SvgPaint(
                      viewBox: const Rect.fromLTWH(0, 0, 260, 100), width: 260, height: 100, draw: v.draw, shapes: [SvgShape.path(_rays[i], stroke: c.accent, width: 3.5)]))),
        _at(
          95,
          318,
          200,
          70,
          ClipRect(
            child: Stack(clipBehavior: Clip.none, children: [
              _at(
                  40,
                  10,
                  120,
                  120,
                  Part('ss-x',
                      child: Part('ss-y', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle), child: const SizedBox.expand())))),
            ]),
          ),
        ),
        // The static opacity .28 is overridden by the fade (0 → 1, fill both).
        _at(55, 387, 280, 2, Part('ss-hz', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: const BorderRadius.all(Radius.circular(1)))))),
        _nameBlock(c, 418, size: 52),
      ]);
    },
    intro: (c) => [
      Tk('ss-hz', [Kf(o: 0, clip: ClipInset.pct(0, .5, 0, .5)), Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0))], dur: 560, ease: Ease.out),
      // Two curves on two axes make the rise an arc: up fast, across slow.
      Tk('ss-x', const [Kf(t: Tf(x: -46)), Kf(t: Tf())], dur: 760, ease: Ease.out, delay: 60),
      Tk('ss-y', const [Kf(t: Tf(y: 72)), Kf(t: Tf())], dur: 640, ease: Ease.cb(.2, .75, .25, 1), delay: 60),
      for (var i = 0; i < _rays.length; i++)
        Tk('ss-ray$i', const [Kf(o: 0, draw: -.02), Kf(o: 1, draw: 1)], dur: 320, ease: Ease.out, delay: 420 + (i - 3).abs() * 60),
      _blurIn('hb-word', 560, 400, 8),
      _fadeUp('hb-tag', 670, 300, 6),
    ],
  ),

  // 7 — Lotus unfold.
  SplashDef(
    id: 'hlt-lotus',
    cat: 'health',
    sub: 'yoga',
    name: 'Lotus unfold',
    line: 'A closed bud opens: seven petals turn out from the centre, the outer ones last, and the name settles under the flower.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Unfold',
      'tagline': 'Yoga for every body',
      'mark': 'leaf',
      'bg': '#2c2438',
      'ink': '#f7eef2',
      'accent': '#e9a6b8',
      'sale': '15 min',
      'categories': ['Flow', 'Yin', 'Breath', 'Restore'],
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 124);
      // transform-origin 110px 118px of the 220 × 124 view box.
      const origin = Alignment(0, 118 / 124 * 2 - 1);
      return StageBox(children: [
        for (var i = 0; i < _lotusAngles.length; i++)
          _at(
            85,
            270,
            220,
            124,
            Part(
              'lt-p$i',
              origin: origin,
              child: SvgPaint(viewBox: vb, width: 220, height: 124, shapes: [
                SvgShape.path(_petal,
                    fill: cmix(c.accent, (100 - _lotusAngles[i].abs() / 22 * 16) / 100, c.bg), stroke: c.bg, width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter),
              ]),
            ),
          ),
        _at(
            85,
            270,
            220,
            124,
            Part.builder('lt-base',
                builder: (_, v) => SvgPaint(viewBox: vb, width: 220, height: 124, draw: v.draw, shapes: [SvgShape.path('M60 121H160', stroke: c.accent, width: 2, opacity: .5)]))),
        _nameBlock(c, 420, size: 52),
      ]);
    },
    intro: (c) => [
      _draw('lt-base', 0, 480, Ease.out),
      for (var i = 0; i < _lotusAngles.length; i++)
        Tk('lt-p$i', [const Kf(o: 0, t: Tf(rot: 0, s: .86)), Kf(o: 1, t: Tf(rot: _lotusAngles[i], s: 1))], dur: 640, ease: Ease.out, delay: 60 + _lotusAngles[i].abs() / 22 * 70),
      _blurIn('hb-word', 560, 400, 8),
      _fadeUp('hb-tag', 670, 300, 6),
    ],
  ),

  // 8 — Spine line.
  SplashDef(
    id: 'hlt-spine-line',
    cat: 'health',
    sub: 'yoga',
    name: 'Spine line',
    line: 'One flowing line draws in a deep bend and slowly relaxes into a calm curve under the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Align',
      'tagline': 'Posture, gently',
      'mark': 'leaf',
      'bg': '#e7efe9',
      'ink': '#1f3a33',
      'accent': '#4f8574',
      'sale': '12 min',
      'categories': ['Back', 'Hips', 'Neck', 'Restore'],
    },
    build: (c) {
      Widget dot(int i, double l) => _at(
          l, 473, 10, 10, Part('sl-d$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle), child: const SizedBox.expand())));
      return StageBox(children: [
        _nameBlock(c, 336, size: 56),
        // The draw is on `sl-line`, the bend (a transform on the same SVG
        // path) on `sl-bend`, read here: non-scaling-stroke keeps 3 px.
        _at(
            55,
            448,
            280,
            60,
            Part.builder('sl-line',
                builder: (ctx, v) => CustomPaint(painter: _SpinePaint(Part.valuesOf(ctx, 'sl-bend').t, v.draw, c.accent), size: const Size(280, 60)))),
        dot(0, 58),
        dot(1, 322),
      ]);
    },
    intro: (c) => [
      _draw('sl-line', 0, 620, Ease.out),
      // The bend relaxes: amplitude 2.6× → 1×, a slight tilt levels out.
      Tk('sl-bend', const [Kf(t: Tf(rot: -4, sy: 2.6)), Kf(t: Tf(rot: 0, sy: 1))], dur: 900, ease: Ease.out),
      for (var i = 0; i < 2; i++) Tk('sl-d$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 500 + i * 40),
      _blurIn('hb-word', 540, 400, 8),
      _fadeUp('hb-tag', 660, 300, 6),
    ],
  ),

  // 9 — Mat unroll.
  SplashDef(
    id: 'hlt-mat-unroll',
    cat: 'health',
    sub: 'yoga',
    name: 'Mat unroll',
    line: 'A yoga mat unrolls from a curled edge across the screen; the logo and name appear on the mat.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Grounded',
      'tagline': 'Your practice, at home',
      'mark': 'leaf',
      'bg': '#f1ebe3',
      'ink': '#2f2a26',
      'accent': '#5b7350',
      'sale': '25 min',
      'categories': ['Flow', 'Strength', 'Balance', 'Restore'],
    },
    build: (c) {
      final mat = c.accent;
      const shade = Color.fromRGBO(40, 30, 20, 1);
      return StageBox(children: [
        _at(
          35,
          322,
          320,
          156,
          Part(
            'mu-mat',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: mat,
                borderRadius: const BorderRadius.all(Radius.circular(14)),
                boxShadow: [cssShadow(0, 14, 30, shade.withValues(alpha: .45), spread: -18)],
              ),
              child: Stack(children: [
                Positioned(
                  left: 14,
                  right: 14,
                  top: 12,
                  bottom: 12,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                      border: Border.all(color: _white.withValues(alpha: .16), width: 1),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
        _at(
          23,
          316,
          28,
          168,
          Part(
            'mu-roll',
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(14)),
                gradient: cssLinear(90, const Size(28, 168), [cmix(mat, .7, _black), mat, cmix(mat, .7, _white), mat], const [0, .45, .7, 1]),
                boxShadow: [cssShadow(2, 6, 14, shade.withValues(alpha: .5), spread: -6)],
              ),
            ),
          ),
        ),
        _at(
          35,
          322,
          320,
          156,
          Center(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Part('mu-mark', child: c.mark(size: 34, color: _white)),
              const SizedBox(width: 10),
              Part('mu-word', child: Line(c.a.brand, SplashFonts.word(_white, size: 42))),
            ]),
          ),
        ),
        _row(500, Part('mu-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
      ]);
    },
    intro: (c) {
      final t = (dur: 720, ease: Ease.cb(.3, .6, .2, 1), delay: 40);
      return [
        Tk('mu-mat', const [Kf(clip: ClipInset(Len(0), Len.pct(1), Len(-40), Len(0), radius: 14)), Kf(clip: ClipInset(Len(0), Len.pct(0), Len(-40), Len(0), radius: 14))],
            dur: t.dur, ease: t.ease, delay: t.delay),
        _fadeIn('mu-mat', 40, 120),
        // The curled edge travels with the unrolling edge and thins as it empties.
        Tk('mu-roll', const [Kf(t: Tf(x: 0, sx: 1)), Kf(t: Tf(x: 318, sx: .6))], dur: t.dur, ease: t.ease, delay: t.delay),
        Tk('mu-roll', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .14),
          Kf(o: 1, off: .74, ease: Ease.out),
          Kf(o: 0, off: 1),
        ], dur: 860, ease: Ease.linear),
        _fadeIn('mu-mark', 560, 340),
        _blurIn('mu-word', 580, 380, 6),
        _fadeUp('mu-tag', 670, 300, 6),
      ];
    },
  ),

  // 10 — Balance dot.
  SplashDef(
    id: 'hlt-balance-dot',
    cat: 'health',
    sub: 'yoga',
    name: 'Balance dot',
    line: 'A dot settles onto a level line, which tips softly side to side until both come to rest; then the name appears.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Stillpoint',
      'tagline': 'Find your centre',
      'mark': 'knot',
      'bg': '#1e2a2a',
      'ink': '#eef3ef',
      'accent': '#d8b98a',
      'sale': '10 min',
      'categories': ['Balance', 'Breath', 'Flow', 'Rest'],
    },
    build: (c) {
      final grey = cmix(c.ink, .45, transparent);
      return StageBox(children: [
        _at(
          85,
          352,
          220,
          22,
          // transform-origin 110px 20px of the 220 × 22 beam.
          Part(
            'bd-beam',
            origin: const Alignment(0, 20 / 22 * 2 - 1),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                  left: 0,
                  right: 0,
                  top: 19,
                  height: 3,
                  child: Part('bd-line', child: DecoratedBox(decoration: BoxDecoration(color: grey, borderRadius: const BorderRadius.all(Radius.circular(2)))))),
              _at(101, 1, 18, 18, Part('bd-dot', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle), child: const SizedBox.expand()))),
            ]),
          ),
        ),
        _at(187, 376, 16, 12,
            Part('bd-pivot', child: ShapeClip(ClipPoly.pct(const [(.5, 0), (1, 1), (0, 1)]), child: ColoredBox(color: grey, child: const SizedBox.expand())))),
        _nameBlock(c, 410, size: 52),
      ]);
    },
    intro: (c) {
      // A damped, slow oscillation (in-out each swing, no overshoot past rest).
      const tilt = [0.0, -4.0, 2.6, -1.4, .6, 0.0], at = [0.0, .22, .44, .64, .82, 1.0];
      List<Kf> k(Tf Function(double) f) => [for (var i = 0; i < tilt.length; i++) Kf(t: f(tilt[i]), off: at[i], ease: Ease.inOut)];
      return [
        Tk('bd-line', [Kf(o: 0, clip: ClipInset.pct(0, .5, 0, .5)), Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0))], dur: 420, ease: Ease.out),
        _fadeIn('bd-pivot', 60, 300),
        Tk('bd-dot', const [Kf(o: 0, t: Tf(y: -26)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 100),
        Tk('bd-beam', k((v) => Tf(rot: v)), dur: 620, ease: Ease.linear, delay: 300),
        // The dot rolls toward the low end: x follows the tilt.
        Tk('bd-dot', k((v) => Tf(x: v * 9)), dur: 620, ease: Ease.linear, delay: 300, add: true),
        _blurIn('hb-word', 600, 360, 8),
        _fadeUp('hb-tag', 680, 280, 6),
      ];
    },
  ),
];
