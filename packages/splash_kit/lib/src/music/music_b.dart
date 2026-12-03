// Music and audio splashes B (variants/mus-b.js) — podcasts and radio.
// Podcasts and radio are calm and warm: silent splashes, motion damps to
// rest, nothing strobes or flickers (the ON AIR lamp glows up once), and
// broadcast rings are full circles. Every object is drawn in the args colours.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the mus-b.js helpers) ---------------------------------------

const _white = Color(0xFFFFFFFF);

/// mus-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// mus-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// mus-b.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// mus-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for turns and sweeps.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// `settle`: fast start, long damped landing.
const Curve _settle = Cubic(.2, .7, .2, 1);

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

/// `nameIn(c, pre, d)`.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `bezierTimeAt(x1, y1, x2, y2, p)`: the time fraction at which a
/// cubic-bezier easing reaches progress [p] (40 bisection steps, as the JS).
double _bezierTimeAt(double x1, double y1, double x2, double y2, double p) {
  double b(double a1, double a2, double s) => 3 * a1 * s * math.pow(1 - s, 2) + 3 * a2 * s * s * (1 - s) + math.pow(s, 3);
  var lo = 0.0, hi = 1.0;
  for (var i = 0; i < 40; i++) {
    final m = (lo + hi) / 2;
    if (b(y1, y2, m) < p) {
      lo = m;
    } else {
      hi = m;
    }
  }
  return b(x1, x2, (lo + hi) / 2);
}

/// `fmOf(v)`: a station frequency from the app's value ("98.4 FM" → 98.4),
/// or null (JS `parseFloat` of the digits and dots, 87.5 … 108).
double? _fmOf(String? v) {
  final s = (v ?? '').replaceAll(RegExp(r'[^\d.]'), '');
  final m = RegExp(r'^(\d+\.?\d*|\.\d+)').firstMatch(s);
  if (m == null) return null;
  final f = double.parse(m.group(0)!);
  return f >= 87.5 && f <= 108 ? f : null;
}

Widget _box(Color color, double r) => DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r)));
Widget _disc(Color color) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle));
Widget _ring(Color color, double w) => DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: w)));

// ---- Wave Scrub geometry (computed as build() does) ------------------------------

const int _wsN = 25;
const double _wsStep = 9, _wsW = _wsN * _wsStep - 3, _wsH = 80;

/// The column heights, `Math.round(14 + 58·|sin(1.7i + .4)|·(.45 + .55·sin(πi/(N−1))))`.
final List<int> _wsHs = [
  for (var i = 0; i < _wsN; i++) jsRound(14 + 58 * math.sin(i * 1.7 + 0.4).abs() * (0.45 + 0.55 * math.sin((i / (_wsN - 1)) * math.pi))),
];

// ---- Tuning Needle dial ------------------------------------------------------------

/// 88–108 MHz across 240 px.
double _tnX(num f) => 14 + (f - 88) * 12;

// ---- Knob Turn ticks ---------------------------------------------------------------

/// Tick [i]'s line, r 82 → 94 about (100, 100), every number toFixed(1).
String _ktTick(int i) {
  final a = ((-135 + i * 27) * math.pi) / 180;
  String f(double v) => v.toStringAsFixed(1);
  return 'M${f(100 + math.sin(a) * 82)} ${f(100 - math.cos(a) * 82)}L${f(100 + math.sin(a) * 94)} ${f(100 - math.cos(a) * 94)}';
}

final List<SplashDef> musicB = [
  // ===================== PODCASTS =============================================

  // 1 — Wave Scrub -------------------------------------------------------------
  SplashDef(
    id: 'mus-wave-scrub',
    cat: 'music',
    sub: 'podcasts',
    name: 'Wave Scrub',
    line: 'Waveform columns rise from a centre line, then a playhead sweeps across once and colours what it has played.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Longform', 'tagline': 'Conversations that take their time', 'mark': 'wave', 'bg': '#1f1530', 'ink': '#f6efe6', 'accent': '#f0a86a', 'homeBg': '#faf6f1', 'homeInk': '#1f1530'},
    build: (c) {
      Widget cols(String pre, Color color) => Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < _wsN; i++)
              Positioned(
                left: i * _wsStep,
                top: (_wsH - _wsHs[i]) / 2,
                width: 6,
                height: _wsHs[i].toDouble(),
                child: Part('$pre$i', child: _box(color, 3)),
              ),
          ]);
      // margin-left:-6px on a grid item centred by justify-items: its margin
      // box (216) is centred, so the box sits 3 px left of centre.
      final art = Transform.translate(
        offset: const Offset(-3, 0),
        child: SizedBox(
          width: _wsW,
          height: _wsH,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: cols('ws-b', cmix(c.ink, .26, transparent))),
            Positioned.fill(child: Part('ws-played', child: cols('ws-h', c.accent))),
            Positioned(
              left: -1,
              top: -12,
              width: 2,
              height: _wsH + 24,
              child: Part('ws-head',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: _box(c.ink, 1)),
                    Positioned(left: -5, top: -6, width: 12, height: 12, child: _disc(c.ink)),
                  ])),
            ),
          ]),
        ),
      );
      return _col(c, art, pre: 'ws', size: 48, gap: 40);
    },
    intro: (c) {
      List<Tk> rise(String pre) => [
            for (var i = 0; i < _wsN; i++)
              Tk('$pre$i', const [Kf(o: 0, t: Tf(sy: .12)), Kf(o: 1, t: Tf(sy: 1))], dur: 300, ease: Ease.out, delay: jsRound(i * (200 / _wsN))),
          ];
      return [
        ...rise('ws-b'),
        ...rise('ws-h'),
        Tk('ws-played', const [Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0))), Kf(clip: ClipInset(Len(0), Len.pct(0), Len(0), Len(0)))], dur: 480, ease: Ease.inOut, delay: 280),
        Tk('ws-head', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: 240),
        Tk('ws-head', const [Kf(t: Tf(x: 0)), Kf(t: Tf(x: _wsW))], dur: 480, ease: Ease.inOut, delay: 280),
        ..._nameIn('ws', 480),
      ];
    },
  ),

  // 2 — Headphones -------------------------------------------------------------
  SplashDef(
    id: 'mus-headphones',
    cat: 'music',
    sub: 'podcasts',
    name: 'Headphones',
    line: 'Two ear cups slide in from the sides, the band arcs over them, and the logo sits between.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hushcast', 'tagline': 'Listen in, slow down', 'mark': 'wave', 'bg': '#f3ebe0', 'ink': '#2a1d17', 'accent': '#c2553a', 'homeBg': '#fbf7f1', 'homeInk': '#2a1d17'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 160);
      Widget cup(String cls, double x) => Positioned(
            left: x,
            top: 94,
            width: 40,
            height: 64,
            child: Part(cls,
                child: Stack(children: [
                  Positioned.fill(child: _box(c.accent, 16)),
                  Positioned(left: x < 100 ? 26 : 4, top: 12, width: 10, height: 40, child: _box(cmix(c.accent, .6, c.ink), 5)),
                ])),
          );
      final art = SizedBox(
        width: 200,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part.builder('hp-band',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M34 104V92a66 66 0 0 1 132 0v12', stroke: c.ink, width: 8)]))),
          cup('hp-l', 14),
          cup('hp-r', 146),
          Positioned(left: 72, top: 92, child: Part('hp-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'hp', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('hp-l', const [Kf(o: 0, t: Tf(x: -44)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out),
      Tk('hp-r', const [Kf(o: 0, t: Tf(x: 44)), Kf(o: 1, t: Tf())], dur: 460, ease: Ease.out, delay: 40),
      _draw('hp-band', 200, 460, Ease.inOut),
      Moves.scaleIn('hp-mark', 380, from: .88, dur: 380, ease: Ease.out),
      ..._nameIn('hp', 460),
    ],
  ),

  // 3 — Skip 15 ----------------------------------------------------------------
  SplashDef(
    id: 'mus-skip-15',
    cat: 'music',
    sub: 'podcasts',
    name: 'Skip 15',
    line: 'A circular skip arrow draws as it turns once, a "15" settles inside it, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Skiplane', 'tagline': 'Every episode, your pace', 'mark': 'play', 'bg': '#0e2a2f', 'ink': '#effaf6', 'accent': '#6fe0c0', 'homeBg': '#f3faf7', 'homeInk': '#0e2a2f'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 160);
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('sk-turn',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                      child: Part.builder('sk-arc',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M117.3 35.6A58 58 0 1 1 80 22', stroke: c.accent, width: 9)]))),
                  // An SVG element's transform-origin is the viewBox's 0 0
                  // (transform-box: view-box): it scales from the top left.
                  Positioned.fill(
                    child: Part('sk-head',
                        origin: Alignment.topLeft,
                        child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M78 8L98 22L78 36Z', fill: c.accent, stroke: c.accent, width: 3)])),
                  ),
                ])),
          ),
          // display:grid; place-items:center; padding-top:4px.
          Positioned.fill(
            child: Part('sk-num',
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Center(child: Line('15', SplashFonts.sans(size: 46, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.02))),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'sk', font: 'sans', size: 46, gap: 32);
    },
    intro: (c) => [
      Tk('sk-turn', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
      Tk('sk-turn', const [Kf(t: Tf(rot: -360)), Kf(t: Tf(rot: 0))], dur: 720, ease: Ease.cb(.3, .1, .15, 1)),
      _draw('sk-arc', 0, 560, Ease.out),
      Tk('sk-head', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out, delay: 360),
      Tk('sk-num', const [Kf(o: 0, t: Tf(y: 8, s: .92)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 340),
      ..._nameIn('sk', 480),
    ],
  ),

  // 4 — On Air -----------------------------------------------------------------
  SplashDef(
    id: 'mus-on-air',
    cat: 'music',
    sub: 'podcasts',
    name: 'On Air',
    line: 'An unlit ON AIR sign fades in, glows up once, softly, and stays lit as the name lands.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Nightdesk', 'tagline': 'Late talk, warm voices', 'mark': 'wave', 'bg': '#1b1210', 'ink': '#f7ece2', 'accent': '#ff6a4d', 'homeBg': '#fbf5f0', 'homeInk': '#1b1210'},
    build: (c) {
      // 700 30px/1 Space Grotesk, .16em apart, padding-left .16em.
      Widget txt(Color color) => Padding(
            padding: const EdgeInsets.only(left: 30 * .16),
            child: Line('ON AIR', SplashFonts.grotesk(size: 30, weight: FontWeight.w700, color: color, height: 1, ls: .16)),
          );
      final art = SizedBox(
        width: 200,
        height: 72,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset: -20px -40px.
          Positioned(
            left: -40,
            top: -20,
            width: 280,
            height: 112,
            child: Part('oa-halo', child: RadialGlow(colors: [cmix(c.accent, .38, transparent), transparent], premul: true)),
          ),
          Positioned.fill(
            child: Part('oa-dim',
                child: DecoratedBox(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: cmix(c.ink, .3, transparent), width: 2)),
                  child: Center(child: txt(cmix(c.ink, .38, transparent))),
                )),
          ),
          Positioned.fill(
            child: Part('oa-lit',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(14), boxShadow: [cssShadow(0, 0, 26, cmix(c.accent, .55, transparent))]),
                  child: Center(child: txt(c.bg)),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'oa', size: 50, gap: 44);
    },
    intro: (c) => [
      _fadeUp('oa-dim', 0, 300, 6),
      // One soft glow-up, no flicker: the lamp warms and stays lit.
      Tk('oa-lit', const [Kf(o: 0), Kf(o: 1)], dur: 520, ease: _calm, delay: 200),
      Tk('oa-halo', const [
        Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1.04), off: .55, ease: Ease.inOut),
        Kf(o: .6, t: Tf(s: 1), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 220),
      ..._nameIn('oa', 460),
    ],
  ),

  // ===================== RADIO ================================================

  // 5 — Tuning Needle ----------------------------------------------------------
  SplashDef(
    id: 'mus-tuning-needle',
    cat: 'music',
    sub: 'radio',
    name: 'Tuning Needle',
    line: 'A needle sweeps along a radio dial, runs a little past and settles on the station; the frequency reads above it.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {'brand': 'Dialtone', 'tagline': 'Find your frequency', 'mark': 'globe', 'bg': '#f4e9d8', 'ink': '#2b2118', 'accent': '#d6452b', 'homeBg': '#fbf6ee', 'homeInk': '#2b2118', 'sale': '98.4 FM'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 268, 54);
      final tick = cmix(c.ink, .5, transparent);
      final label = SplashFonts.sans(size: 12, weight: FontWeight.w600, color: cmix(c.ink, .72, transparent));
      final sale = c.a.sale ?? '';
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        // An empty div has no line box: no height.
        if (sale.isNotEmpty) Part('tn-read', child: Line(sale, SplashFonts.grotesk(size: 26, weight: FontWeight.w700, color: c.ink, height: 1, ls: .02))),
        const SizedBox(height: 18),
        SizedBox(
          width: 268,
          height: 54,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('tn-dial',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(
                      child: SvgPaint(viewBox: vb, shapes: [
                        SvgShape.path('M4 6H264', stroke: cmix(c.ink, .3, transparent), width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                        for (var f = 88; f <= 108; f++) SvgShape.path('M${_tnX(f)} 6V${f % 4 == 0 ? 28 : 18}', stroke: tick, width: f % 4 == 0 ? 2.5 : 1.5),
                      ]),
                    ),
                    for (var f = 88; f <= 108; f += 4) SvgText('$f', x: _tnX(f), y: 46, style: label),
                  ])),
            ),
            Positioned(
              left: -1.5,
              top: -6,
              width: 3,
              height: 42,
              child: Part('tn-needle',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: _box(c.accent, 2)),
                    Positioned(left: -3.5, top: -4, width: 10, height: 10, child: _disc(c.accent)),
                  ])),
            ),
          ]),
        ),
      ]);
      return _col(c, art, pre: 'tn', size: 48, gap: 34);
    },
    intro: (c) {
      // build() stores the needle's x (dataset.nx): the app's station, or 98.4.
      final f = _fmOf(c.a.sale);
      final t = f == null ? _tnX(98.4) : _tnX(f);
      const x0 = 14.0;
      return [
        Tk('tn-dial', const [
          Kf(o: 0, clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0))),
          Kf(o: 1, clip: ClipInset(Len(0), Len.pct(0), Len(0), Len(0))),
        ], dur: 420, ease: Ease.out),
        Tk('tn-needle', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: 80),
        // Sweep, run a little past the station, then settle back onto it.
        Tk('tn-needle', [
          Kf(t: const Tf(x: x0), off: 0, ease: Ease.cb(.35, .1, .3, 1)),
          Kf(t: Tf(x: toFixed(t + 12)), off: .7, ease: Ease.inOut),
          Kf(t: Tf(x: toFixed(t)), off: 1),
        ], dur: 620, ease: Ease.linear, delay: 90),
        _fadeUp('tn-read', 480, 300, 6),
        ..._nameIn('tn', 520),
      ];
    },
  ),

  // 6 — Broadcast Rings --------------------------------------------------------
  SplashDef(
    id: 'mus-broadcast-rings',
    cat: 'music',
    sub: 'radio',
    name: 'Broadcast Rings',
    line: 'A mast draws up, its tip lights, and three full rings spread out from the tip and fade, once.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Skywave', 'tagline': 'Live from everywhere', 'mark': 'globe', 'bg': '#14213d', 'ink': '#f5f1e8', 'accent': '#ffb547', 'homeBg': '#f6f4ee', 'homeInk': '#14213d'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 196);
      final art = SizedBox(
        width: 200,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++) Positioned(left: 20, top: -8, width: 160, height: 160, child: Part('br-ring$i', child: _ring(c.accent, 2.5))),
          Positioned.fill(
              child: Part.builder('br-mast',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M66 192 100 86 134 192', stroke: c.ink, width: 6)]))),
          Positioned.fill(
              child: Part.builder('br-brace',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M79 152H121M88 124H112', stroke: c.ink, width: 4)]))),
          Positioned(
            left: 90,
            top: 62,
            width: 20,
            height: 20,
            child: Part('br-tip',
                child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: cmix(c.accent, .26, transparent), spreadRadius: 6)]))),
          ),
        ]),
      );
      return _col(c, art, pre: 'br', size: 48, gap: 30);
    },
    intro: (c) => [
      _draw('br-mast', 0, 380, Ease.out),
      _draw('br-brace', 140, 300, Ease.out),
      Tk('br-tip', const [
        Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1.1), off: .6, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 360, ease: Ease.linear, delay: 220),
      // Three full circles leave the tip in turn and fade out, once.
      for (var i = 0; i < 3; i++)
        Tk('br-ring$i', const [
          Kf(o: 0, t: Tf(s: .16), off: 0, ease: Ease.out),
          Kf(o: .7, t: Tf(s: .42), off: .25, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1), off: 1),
        ], dur: 520, ease: Ease.linear, delay: 260 + i * 100),
      ..._nameIn('br', 480),
    ],
  ),

  // 7 — Speaker Cone -----------------------------------------------------------
  SplashDef(
    id: 'mus-speaker-cone',
    cat: 'music',
    sub: 'radio',
    name: 'Speaker Cone',
    line: 'A round speaker appears, its cone pushes out once and settles back, the logo in its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lowend', 'tagline': 'Radio with real warmth', 'mark': 'note', 'bg': '#2a1a12', 'ink': '#f6e8d8', 'accent': '#e89a4c', 'homeBg': '#fbf4ec', 'homeInk': '#2a1a12'},
    build: (c) {
      // radial-gradient(circle at 50% 50%, …): a circle out to the farthest
      // corner, r = 63·√2 of the 126 box (`RadialGlow.circleAt`).
      final art = SizedBox(
        width: 184,
        height: 184,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('sc-ring', child: _ring(c.accent, 2))),
          Positioned.fill(
            child: Part('sc-frame',
                child: Stack(children: [
                  Positioned.fill(child: _disc(cmix(c.ink, .1, c.bg))),
                  Positioned.fill(child: InsetShadow(spread: 2, color: cmix(c.ink, .16, transparent), oval: true)),
                ])),
          ),
          Positioned(
            left: 16,
            top: 16,
            right: 16,
            bottom: 16,
            child: Part('sc-cone',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.accent, .45, c.bg), shape: BoxShape.circle),
                  child: Center(
                    child: SizedBox(
                      width: 126,
                      height: 126,
                      child: ClipOval(
                        child: Stack(children: [
                          Positioned.fill(child: RadialGlow.circleAt(colors: [c.accent, cmix(c.accent, .7, c.bg)], stops: const [.3, 1])),
                          Center(
                            child: SizedBox(
                              width: 72,
                              height: 72,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: cmix(c.accent, .82, _white), shape: BoxShape.circle),
                                child: Center(child: c.mark(size: 42, color: c.bg)),
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'sc', size: 48, gap: 32);
    },
    intro: (c) => [
      Moves.scaleIn('sc-frame', 0, from: .94, dur: 360, ease: Ease.out),
      // One push out, a small give back, then rest.
      Tk('sc-cone', const [
        Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .3, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1.08), off: .55, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: .985), off: .8, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 760, ease: Ease.linear, delay: 60),
      Tk('sc-ring', const [
        Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(o: .45, t: Tf(s: 1.06), off: .2, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.22), off: 1),
      ], dur: 500, ease: Ease.linear, delay: 330),
      ..._nameIn('sc', 480),
    ],
  ),

  // 8 — Knob Turn --------------------------------------------------------------
  SplashDef(
    id: 'mus-knob-turn',
    cat: 'music',
    sub: 'radio',
    name: 'Knob Turn',
    line: 'A volume knob turns three quarters of the way round; the ticks around it light up one by one as it passes.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Warmdial', 'tagline': 'Turn it up, gently', 'mark': 'monogram', 'bg': '#e9e4da', 'ink': '#23262b', 'accent': '#e2572b', 'homeBg': '#f7f5f0', 'homeInk': '#23262b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      // radial-gradient(circle at 40% 32%, …): a circle out to the farthest
      // corner of the 128 box, from (51.2, 40.96) to (128, 128) (`RadialGlow.circleAt`).
      final art = SizedBox(
        width: 200,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('kt-dim',
                child: SvgPaint(viewBox: vb, shapes: [for (var i = 0; i < 11; i++) SvgShape.path(_ktTick(i), stroke: cmix(c.ink, .2, transparent), width: 4)])),
          ),
          for (var i = 0; i < 11; i++) Positioned.fill(child: Part('kt-lit$i', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_ktTick(i), stroke: c.accent, width: 5)]))),
          Positioned(
            left: 36,
            top: 36,
            width: 128,
            height: 128,
            child: Part('kt-knob',
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [cssShadow(0, 10, 24, cmix(c.ink, .28, transparent))]),
                  child: ClipOval(
                      child: RadialGlow.circleAt(colors: [cmix(c.ink, .72, _white), c.ink], stops: const [0, .7], at: const Offset(.4, .32))),
                )),
          ),
          Positioned(
            left: 36,
            top: 36,
            width: 128,
            height: 128,
            child: Part('kt-turn',
                child: Stack(children: [
                  Positioned(left: 59, top: 12, width: 10, height: 30, child: _box(c.accent, 5)),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'kt', size: 48, gap: 30);
    },
    intro: (c) {
      const dur = 700, delay = 140;
      const ease = [.45, 0.0, .25, 1.0];
      return [
        Moves.scaleIn('kt-knob', 0, from: .94, dur: 320, ease: Ease.out),
        Tk('kt-turn', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 40),
        _fadeIn('kt-dim', 40, 260),
        Tk('kt-turn', const [Kf(t: Tf(rot: -135)), Kf(t: Tf(rot: 135))], dur: dur, ease: Ease.cb(ease[0], ease[1], ease[2], ease[3]), delay: delay),
        // Each tick lights the moment the indicator reaches it.
        for (var i = 0; i < 11; i++)
          Tk('kt-lit$i', const [Kf(o: 0), Kf(o: 1)],
              dur: 140, ease: Ease.out, delay: jsRound(delay + dur * _bezierTimeAt(ease[0], ease[1], ease[2], ease[3], i / 10)) - 30),
        ..._nameIn('kt', 520),
      ];
    },
  ),

  // 9 — Frequency Roll ---------------------------------------------------------
  SplashDef(
    id: 'mus-frequency-roll',
    cat: 'music',
    sub: 'radio',
    name: 'Frequency Roll',
    line: 'Digital digits roll up one after another and come to rest on the station frequency.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {'brand': 'Signal North', 'tagline': 'Your city, on air', 'mark': 'globe', 'bg': '#0b1f1a', 'ink': '#eaf7ef', 'accent': '#7cf0a8', 'homeBg': '#f2faf5', 'homeInk': '#0b1f1a', 'sale': '104.7 FM'},
    build: (c) {
      final v = c.a.sale ?? '';
      final m = RegExp(r'^([\d.,]+)\s*(.*)$').firstMatch(v);
      final numStr = m != null ? m.group(1)! : '', unit = m != null ? m.group(2)! : v;
      const lh = 64.0, fs = 56.0;
      // 700 56px/64px Space Grotesk, tabular figures; every cell 64 tall, so
      // its baseline is the line's (the row's baseline for the unit beside it).
      final st = SplashFonts.grotesk(size: fs, weight: FontWeight.w700, color: c.accent, height: lh / fs).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);
      final chars = <Widget>[];
      var d = 0, s = 0;
      for (final ch in numStr.split('')) {
        if (!RegExp(r'\d').hasMatch(ch)) {
          chars.add(SizedBox(width: .3 * fs, height: lh, child: Part('fr-sep${s++}', child: Line(ch, st))));
          continue;
        }
        final n = int.parse(ch);
        final seq = [for (var k = 0; k < 7; k++) (n + 4 + k) % 10];
        chars.add(RollWindow(
          width: .62 * fs,
          height: lh,
          child: Part('fr-strip${d++}',
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                for (final q in seq) SizedBox(width: .62 * fs, height: lh, child: Line('$q', st)),
              ])),
        ));
      }
      final art = Part('fr-panel',
          child: Stack(children: [
            Positioned.fill(child: _box(cmix(c.ink, .07, transparent), 18)),
            Positioned.fill(child: InsetShadow(spread: 1.5, color: cmix(c.ink, .14, transparent), radius: 18)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              // display:flex; align-items:baseline; gap:10px.
              child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                if (chars.isNotEmpty) Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: chars),
                if (chars.isNotEmpty && unit.isNotEmpty) const SizedBox(width: 10),
                if (unit.isNotEmpty) Part('fr-unit', child: Line(unit, SplashFonts.grotesk(size: 24, weight: FontWeight.w700, color: c.ink, height: 1, ls: .06))),
              ]),
            ),
          ]));
      return _col(c, art, pre: 'fr', size: 48, gap: 36);
    },
    intro: (c) {
      const lh = 64.0;
      final v = c.a.sale ?? '';
      final numStr = RegExp(r'^([\d.,]+)\s*(.*)$').firstMatch(v)?.group(1) ?? '';
      final digits = RegExp(r'\d').allMatches(numStr).length, seps = numStr.length - digits;
      return [
        _fadeIn('fr-panel', 0, 260),
        for (var i = 0; i < digits; i++) ...[
          Tk('fr-strip$i', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 40 + i * 70),
          Tk('fr-strip$i', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: -6 * lh))], dur: 620, ease: _settle, delay: 40 + i * 70),
        ],
        for (var i = 0; i < seps; i++) _fadeIn('fr-sep$i', 200, 240),
        Tk('fr-unit', const [Kf(o: 0, t: Tf(x: -6)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 380),
        ..._nameIn('fr', 520),
      ];
    },
  ),

  // 10 — Antenna ---------------------------------------------------------------
  SplashDef(
    id: 'mus-antenna',
    cat: 'music',
    sub: 'radio',
    name: 'Antenna',
    line: 'Telescoping antenna segments slide up out of their base one after another, then a signal dot pops at the tip.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Uplink', 'tagline': 'Radio that reaches', 'mark': 'globe', 'bg': '#f6efe3', 'ink': '#1d2a3a', 'accent': '#2f7ae5', 'homeBg': '#fbf8f2', 'homeInk': '#1d2a3a'},
    build: (c) {
      const segs = [(14.0, 152.0), (10.0, 108.0), (7.0, 64.0), (4.0, 20.0)]; // width, top (each 48 tall)
      final art = SizedBox(
        width: 160,
        height: 224,
        child: Stack(clipBehavior: Clip.none, children: [
          // inset: 0 0 24px 0; clip-path: inset(-40px -40px 0 -40px) — only
          // the bottom edge clips (the segments hide below it).
          Positioned(
            left: 0,
            top: 0,
            width: 160,
            height: 200,
            child: ShapeClip(
              const ClipInset(Len(-40), Len(-40), Len(0), Len(-40)),
              child: Stack(clipBehavior: Clip.none, children: [
                // z-index 4 − i: the widest segment on top.
                for (var i = segs.length - 1; i >= 0; i--)
                  Positioned(
                    left: 80 - segs[i].$1 / 2,
                    top: segs[i].$2,
                    width: segs[i].$1,
                    height: 48,
                    child: Part('an-seg$i', child: _box(cmix(c.ink, (88 - i * 10) / 100, c.bg), segs[i].$1 / 2)),
                  ),
              ]),
            ),
          ),
          Positioned(left: 52, top: 196, width: 56, height: 24, child: Part('an-base', child: _box(c.ink, 12))),
          Positioned(left: 70, top: 2, width: 20, height: 20, child: Part('an-ring', child: _ring(c.accent, 2.5))),
          Positioned(left: 70, top: 2, width: 20, height: 20, child: Part('an-dot', child: _disc(c.accent))),
        ]),
      );
      return _col(c, art, pre: 'an', size: 48, gap: 30);
    },
    intro: (c) {
      const tops = [152.0, 108.0, 64.0, 20.0];
      return [
        Tk('an-base', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 280, ease: Ease.out),
        // Each segment rises out of the base (hidden below it by the clip).
        for (var i = 0; i < 4; i++) Tk('an-seg$i', [Kf(t: Tf(y: 204 - tops[i])), const Kf(t: Tf(y: 0))], dur: 400, ease: Ease.out, delay: 60 + i * 90),
        Tk('an-dot', const [
          Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1.18), off: .55, ease: Ease.inOut),
          Kf(o: 1, t: Tf(s: 1), off: 1),
        ], dur: 340, ease: Ease.linear, delay: 500),
        Tk('an-ring', const [
          Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(o: .6, t: Tf(s: 1.5), off: .25, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 2.6), off: 1),
        ], dur: 400, ease: Ease.linear, delay: 560),
        ..._nameIn('an', 500),
      ];
    },
  ),
];
