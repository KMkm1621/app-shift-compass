// Events & tickets splashes D (variants/evt-d.js) — event planning (6) and
// nightlife (4). Same engine and rules as every set: frame 0 is background
// only, intro ≤ 1000 ms, one idea each, the name lands last and holds still.
// Planning is warm and a little festive; nightlife is moody but never edgy:
// every glow fades in once and slowly (no strobe, no pulse, no flicker), no
// glasses or bottles, no pressure. The only number or date is the app's
// `sale`. Overshoot ≤ 1.08, no loops.

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the evt-d.js helpers) -------------------------------------

/// evt-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// evt-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// evt-d.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// evt-d.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// evt-d.js `popIn` (default 340 ms, from .9): opacity and scale in one track.
Tk _popIn(String part, num delay, [int dur = 340, double from = .9]) => Moves.scaleIn(part, delay, from: from, dur: dur);

/// evt-d.js `calm`: a soft in-out for slow glows and widening rings.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// `col(c, art, {pre, size, gap})`: an object, the name (margin-top [gap])
/// and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d, dur = 380)`: the name blurs in, the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d, [int dur = 380]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// A round dot.
Widget _dot(double size, Color color) => SizedBox.square(dimension: size, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// Wax Seal's rim: 16 soft bumps round a circle (R 70, bump 3.5), 64
/// segments, each point `toFixed(1)` as the HTML writes its `d`.
Path _sealRim() {
  const n = 16, rBig = 70.0, r = 7.0;
  final p = Path();
  for (var i = 0; i <= n * 4; i++) {
    final t = (i / (n * 4)) * math.pi * 2, rr = rBig + math.cos(t * n) * r * .5;
    final x = toFixed(80 + math.cos(t) * rr), y = toFixed(80 + math.sin(t) * rr);
    if (i == 0) {
      p.moveTo(x, y);
    } else {
      p.lineTo(x, y);
    }
  }
  return p..close();
}

final List<SplashDef> eventsD = [
  // ===================== EVENT PLANNING =======================================

  // 1 — Wax Seal ---------------------------------------------------------------
  SplashDef(
    id: 'evt-wax-seal',
    cat: 'events',
    sub: 'eventplan',
    name: 'Wax Seal',
    line: 'A round wax seal grows, presses down a touch and settles, carrying the logo pressed into it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sealmere', 'tagline': 'Invitations, sealed with care', 'mark': 'heart', 'bg': '#f6efe6', 'ink': '#2d2321', 'accent': '#8c3a52', 'homeBg': '#fffaf4', 'homeInk': '#2d2321'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 160);
      final art = Part(
        'ws-seal',
        child: SizedBox(
          width: 160,
          height: 160,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.fromPath(_sealRim(), fill: c.accent)])),
            // rotate(-90 80 80): drawn on from 12 o'clock; no linecap → butt.
            Positioned.fill(
              child: Part.builder('ws-ring',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                        SvgShape.circle(80, 80, 52, stroke: c.bg, width: 2, opacity: .45, start: -90, cap: StrokeCap.butt),
                      ])),
            ),
            Positioned(left: 50, top: 50, child: Part('ws-mark', child: c.mark(size: 60, color: c.bg))),
          ]),
        ),
      );
      return _col(c, art, pre: 'ws');
    },
    intro: (c) => [
      Tk('ws-seal', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out),
      // Grows, presses to 0.96, settles at 1.
      Tk('ws-seal', const [
        Kf(t: Tf(s: .5), off: 0, ease: Ease.out),
        Kf(t: Tf(s: 1.02), off: .5, ease: Ease.inOut),
        Kf(t: Tf(s: .96), off: .75, ease: Ease.out),
        Kf(t: Tf(s: 1), off: 1),
      ], dur: 620, ease: Ease.linear),
      _draw('ws-ring', 360, 380),
      _popIn('ws-mark', 380, 320, .92),
      ..._nameIn('ws', 500),
    ],
  ),

  // 2 — Ribbon Bow -------------------------------------------------------------
  SplashDef(
    id: 'evt-ribbon-bow',
    cat: 'events',
    sub: 'eventplan',
    name: 'Ribbon Bow',
    line: 'One ribbon line draws up from a tail, loops into a bow and runs out the other tail; the name settles under it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Bowtied', 'tagline': 'Every detail, tied together', 'mark': 'heart', 'bg': '#fdf3f4', 'ink': '#3a2430', 'accent': '#c4506f', 'homeBg': '#fffafa', 'homeInk': '#3a2430'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 110);
      final art = SizedBox(
        width: 200,
        height: 110,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('rb-line',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      SvgShape.path('M78 104 100 56C82 26 48 26 52 54 56 78 88 68 100 56 112 68 144 78 148 54 152 26 118 26 100 56L122 104', stroke: c.accent, width: 7),
                    ])),
          ),
          // The knot: r 8 at (100, 56), turned about its own centre.
          Positioned(left: 92, top: 48, child: Part('rb-knot', child: _dot(16, c.accent))),
        ]),
      );
      return _col(c, art, pre: 'rb', gap: 30);
    },
    intro: (c) => [
      _draw('rb-line', 0, 640),
      Moves.scaleIn('rb-knot', 420, from: .6, spring: Spring.soft),
      ..._nameIn('rb', 480),
    ],
  ),

  // 3 — Date Tile --------------------------------------------------------------
  SplashDef(
    id: 'evt-date-tile',
    cat: 'events',
    sub: 'eventplan',
    name: 'Date Tile',
    line: 'A calendar tile turns over once, top to bottom, and lands showing the date.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Savedate', 'tagline': 'Plans everyone can find', 'mark': 'check', 'bg': '#eef1f7', 'ink': '#1f2a44', 'accent': '#4a6bd4', 'homeBg': '#f8f9fc', 'homeInk': '#1f2a44', 'sale': 'Sat 14 Jun'},
    build: (c) {
      // A longer date gets a smaller size so the tile stays inside the screen.
      final sale = c.a.sale ?? '';
      final n = sale.length;
      final fs = n <= 13 ? 28.0 : math.max(16, jsRound(28 * 13 / n)).toDouble();
      final r18 = BorderRadius.circular(18);
      // Both faces: radius 18, white-ish, a soft shadow under, clipped,
      // backface hidden.
      Widget face(Widget child) => DecoratedBox(
            decoration: BoxDecoration(borderRadius: r18, boxShadow: [cssShadow(0, 10, 24, cmix(c.ink, .45, transparent), spread: -14)]),
            child: ClipRRect(
              borderRadius: r18,
              child: ColoredBox(color: cmix(c.bg, .25, const Color(0xFFFFFFFF)), child: child),
            ),
          );
      // The accent strip: 30 tall, two 9 px rings 56 apart, centred.
      final top = SizedBox(
        height: 30,
        child: ColoredBox(
          color: c.accent,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [_dot(9, c.bg), const SizedBox(width: 56), _dot(9, c.bg)]),
        ),
      );
      // The date face (in flow: it sizes the tile), at least 170 wide,
      // padding 22 24 24, Inter 600 fs/1.
      final front = face(IntrinsicWidth(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 170),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            top,
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
              child: Line(sale, SplashFonts.sans(size: fs, weight: FontWeight.w600, color: c.ink, height: 1)),
            ),
          ]),
        ),
      ));
      // The blank back (inset 0 over the date face): the strip and the mark
      // centred in what is left.
      final back = face(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        top,
        Expanded(child: Center(child: c.mark(size: 34, color: c.accent))),
      ]));
      // The tile's `perspective: 700px` written on each face's turn (both
      // faces fill the tile, so its centre is their transform origin).
      final art = Part(
        'dt-tile',
        child: Stack(children: [
          Part.builder('dt-front', builder: (_, v) => Backface(t: v.t, child: front)),
          Positioned.fill(child: Part.builder('dt-back', builder: (_, v) => Backface(t: v.t, child: back))),
        ]),
      );
      return _col(c, art, pre: 'dt', gap: 34);
    },
    intro: (c) => [
      _fadeUp('dt-tile', 0, 260, 10),
      // One turn over the horizontal axis: back face away, date face in.
      Tk('dt-back', const [Kf(t: Tf(persp: 700, rotX: 0)), Kf(t: Tf(persp: 700, rotX: -180))], dur: 600, ease: Ease.inOut, delay: 120),
      Tk('dt-front', const [Kf(t: Tf(persp: 700, rotX: 180)), Kf(t: Tf(persp: 700, rotX: 0))], dur: 600, ease: Ease.inOut, delay: 120),
      ..._nameIn('dt', 520),
    ],
  ),

  // 4 — Balloons ---------------------------------------------------------------
  SplashDef(
    id: 'evt-balloons',
    cat: 'events',
    sub: 'eventplan',
    name: 'Balloons',
    line: 'Four simple balloons float up past the centre and fade as the logo fades in where they started.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Loftly', 'tagline': 'Parties, planned with ease', 'mark': 'star', 'bg': '#fff6e9', 'ink': '#33261b', 'accent': '#e0823a', 'homeBg': '#fffbf4', 'homeInk': '#33261b'},
    build: (c) {
      final tints = [c.accent, cmix(c.accent, .55, c.bg), cmix(c.accent, .75, c.ink), cmix(c.accent, .35, c.bg)];
      const spots = [(18.0, 70.0), (64.0, 96.0), (112.0, 66.0), (150.0, 92.0)];
      Widget balloon(int i) => Positioned(
            left: spots[i].$1,
            top: spots[i].$2,
            child: Part(
              'bl-b$i',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 40, 78), width: 40, height: 78, shapes: [
                SvgShape.ellipse(20, 24, 19, 23, fill: tints[i]),
                SvgShape.path('M17 47h6l-3 4z', fill: tints[i]),
                SvgShape.path('M20 51c-4 8 4 14 0 26', stroke: c.ink, opacity: .3, width: 1.5),
              ]),
            ),
          );
      final art = SizedBox(
        width: 200,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 4; i++) balloon(i),
          Positioned(left: 58, top: 33, child: Part('bl-mark', child: c.mark(size: 84, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'bl');
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) ...[
        Tk('bl-b$i', [const Kf(t: Tf(x: 0, y: 70)), Kf(t: Tf(x: i.isOdd ? -8 : 8, y: -130))], dur: 780, ease: Ease.cb(.3, .4, .35, 1), delay: i * 60),
        // One opacity track: in, hold, out.
        Tk('bl-b$i', const [Kf(o: 0, off: 0), Kf(o: 1, off: .22), Kf(o: 1, off: .55), Kf(o: 0, off: 1)], dur: 780, ease: Ease.linear, delay: i * 60),
      ],
      _popIn('bl-mark', 380, 380, .9),
      ..._nameIn('bl', 520),
    ],
  ),

  // 5 — RSVP Tick --------------------------------------------------------------
  SplashDef(
    id: 'evt-rsvp-tick',
    cat: 'events',
    sub: 'eventplan',
    name: 'RSVP Tick',
    line: 'A circle draws, a tick draws inside it like a reply coming in, then the tick turns into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Yesly', 'tagline': 'Replies, all in one place', 'mark': 'heart', 'bg': '#f1f6f2', 'ink': '#1e3328', 'accent': '#2c8457', 'homeBg': '#f9fcfa', 'homeInk': '#1e3328'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 150, 150);
      final art = SizedBox(
        width: 150,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          // rotate(-90 75 75): drawn on from 12 o'clock.
          Positioned.fill(
            child: Part.builder('rv-ring',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(75, 75, 68, stroke: c.accent, width: 5, start: -90)])),
          ),
          Positioned.fill(
            child: Part.builder('rv-tick', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M46 77 66 97 106 55', stroke: c.accent, width: 8)])),
          ),
          Positioned(left: 39, top: 39, child: Part('rv-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'rv');
    },
    intro: (c) => [
      _draw('rv-ring', 0, 420, Ease.out),
      _draw('rv-tick', 300, 280, Ease.out),
      // The tick fades as the logo takes its place (one opacity track).
      Tk('rv-tick', const [Kf(o: 1, off: 0), Kf(o: 1, off: .8), Kf(o: 0, off: 1)], dur: 720, ease: Ease.linear),
      _popIn('rv-mark', 640, 320, .88),
      ..._nameIn('rv', 540),
    ],
  ),

  // 6 — Table Rings ------------------------------------------------------------
  SplashDef(
    id: 'evt-table-rings',
    cat: 'events',
    sub: 'eventplan',
    name: 'Table Rings',
    line: 'A place setting widens softly ring by ring — charger, plate, rim — with the logo in the middle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Placeset', 'tagline': 'Seating, sorted', 'mark': 'monogram', 'bg': '#f4f0ea', 'ink': '#2a2622', 'accent': '#a87a4c', 'homeBg': '#fbf9f5', 'homeInk': '#2a2622'},
    build: (c) {
      // Each ring is centred in the 190 square (border-box: a border is inside it).
      Widget ring(String name, double s, BoxDecoration Function(BuildContext) deco) => Positioned(
            left: (190 - s) / 2,
            top: (190 - s) / 2,
            child: Part(name, child: Builder(builder: (context) => SizedBox.square(dimension: s, child: DecoratedBox(decoration: deco(context))))),
          );
      final art = SizedBox(
        width: 190,
        height: 190,
        child: Stack(clipBehavior: Clip.none, children: [
          ring('tb-r0', 190, (context) => BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.ink, .22, c.bg), width: cssBorderWidth(context, 1.5)))),
          ring('tb-r1', 152, (_) => BoxDecoration(shape: BoxShape.circle, color: cmix(c.accent, .14, c.bg))),
          ring('tb-r2', 108, (_) => BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2))),
          Positioned(left: 67, top: 67, child: Part('tb-mark', child: c.mark(size: 56, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'tb', gap: 26);
    },
    intro: (c) {
      Tk widen(String part, num d) => Tk(part, const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf(s: 1))], dur: 560, ease: Ease.out, delay: d);
      return [
        widen('tb-r2', 0),
        widen('tb-r1', 90),
        widen('tb-r0', 180),
        _popIn('tb-mark', 300, 340, .92),
        ..._nameIn('tb', 460),
      ];
    },
  ),

  // ===================== NIGHTLIFE ============================================

  // 7 — List Scroll ------------------------------------------------------------
  SplashDef(
    id: 'evt-list-scroll',
    cat: 'events',
    sub: 'nightlife',
    name: 'List Scroll',
    line: 'Guest-list lines slide up one after another; the line with tonight’s time gets an accent underline.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {'brand': 'Nightroll', 'tagline': 'Your name is on the list', 'mark': 'spark', 'bg': '#0b0a14', 'ink': '#f4f2ff', 'accent': '#b58cff', 'homeBg': '#14121f', 'homeInk': '#f4f2ff', 'sale': 'Guest list · 22:30'},
    build: (c) {
      final barColor = cmix(c.ink, .2, c.bg);
      Widget bar(int i, double w) => Part('ls-row$i', child: _box(w, 10, barColor, BorderRadius.circular(5)));
      // The time line and its underline (100 % of the line's width), 7 apart;
      // the underline grows from its left end.
      final timeRow = Part(
        'ls-row2',
        child: IntrinsicWidth(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Line(c.a.sale ?? '', SplashFonts.sans(size: 19, weight: FontWeight.w600, color: c.ink, height: 1)),
            const SizedBox(height: 7),
            Part('ls-under', origin: Alignment.centerLeft, child: _box(double.infinity, 3, c.accent, BorderRadius.circular(2))),
          ]),
        ),
      );
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        bar(0, 150),
        const SizedBox(height: 16),
        bar(1, 112),
        const SizedBox(height: 16),
        timeRow,
        const SizedBox(height: 16),
        bar(3, 132),
      ]);
      return _col(c, art, pre: 'ls', gap: 36);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) _fadeUp('ls-row$i', i * 70, 380, 16),
      Tk('ls-under', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 380, ease: Ease.inOut, delay: 360),
      ..._nameIn('ls', 500),
    ],
  ),

  // 8 — Velvet Rope ------------------------------------------------------------
  SplashDef(
    id: 'evt-velvet-rope',
    cat: 'events',
    sub: 'nightlife',
    name: 'Velvet Rope',
    line: 'A rope draws between two posts, then drops away to open the way to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ropeline', 'tagline': 'Tonight, your way in', 'mark': 'star', 'bg': '#120a12', 'ink': '#f8eef4', 'accent': '#c8487a', 'homeBg': '#1c121b', 'homeInk': '#f8eef4'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 240, 142);
      // A post: a rod, a round cap and a foot, each at fill-opacity .62.
      List<SvgShape> post(double x) => [
            SvgShape.rect(x - 4, 40, 8, 98, rx: 4, fill: c.ink, opacity: .62),
            SvgShape.circle(x, 34, 9, fill: c.ink, opacity: .62),
            SvgShape.rect(x - 16, 136, 32, 6, rx: 3, fill: c.ink, opacity: .62),
          ];
      final art = SizedBox(
        width: 240,
        height: 142,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('vr-posts', child: SvgPaint(viewBox: vb, shapes: [...post(26), ...post(214)]))),
          Positioned.fill(
            child: Part(
              'vr-rope',
              child: Part.builder('vr-line',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M30 44Q120 118 210 44', stroke: c.accent, width: 7)])),
            ),
          ),
          Positioned(left: 88, top: 52, child: Part('vr-mark', child: c.mark(size: 64, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'vr');
    },
    intro: (c) => [
      _fadeUp('vr-posts', 0, 300, 8),
      _draw('vr-line', 40, 400),
      // Unclipped, it drops and fades: one track each for transform and opacity.
      Tk('vr-rope', const [Kf(t: Tf(y: 0), off: 0), Kf(t: Tf(y: 0), off: .64, ease: Ease.out), Kf(t: Tf(y: 30), off: 1)], dur: 720, ease: Ease.linear),
      Tk('vr-rope', const [Kf(o: 1, off: 0), Kf(o: 1, off: .66), Kf(o: 0, off: 1)], dur: 720, ease: Ease.linear),
      _popIn('vr-mark', 600, 340, .9),
      ..._nameIn('vr', 590),
    ],
  ),

  // 9 — Night Skyline ----------------------------------------------------------
  SplashDef(
    id: 'evt-night-skyline',
    cat: 'events',
    sub: 'nightlife',
    name: 'Night Skyline',
    line: 'A city roofline draws across in one thin line and a pale moon carrying the logo rises above it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Moonrow', 'tagline': 'The city after dark', 'mark': 'pin', 'bg': '#0a1022', 'ink': '#eef2ff', 'accent': '#f1d68e', 'homeBg': '#121a30', 'homeInk': '#eef2ff'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 280, 180);
      const wins = [(48.0, 116.0), (88.0, 124.0), (130.0, 130.0), (182.0, 118.0), (228.0, 112.0), (252.0, 140.0)];
      // The moon: an 80 px disc, a farthest-corner radial from 40 % 36 %, a
      // 44 px glow spread 4 round it, the mark centred.
      final moon = SizedBox.square(
        dimension: 80,
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [cssShadow(0, 0, 44, cmix(c.accent, .32, transparent), spread: 4)]),
          child: ClipOval(
            child: Stack(fit: StackFit.expand, children: [
              RadialGlow.circleAt(colors: [cmix(c.accent, .55, const Color(0xFFFFFFFF)), c.accent], stops: const [0, 1], at: const Offset(.4, .36)),
              Center(child: c.mark(size: 42, color: c.bg)),
            ]),
          ),
        ),
      );
      final art = SizedBox(
        width: 280,
        height: 180,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 100, top: 2, child: Part('ns-moon', child: moon)),
          // No linecap → butt ends; the joins are round.
          Positioned.fill(
            child: Part.builder('ns-line',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      SvgShape.path('M0 178H18V128H40V104H58V140H80V112H104V146H122V118H158V146H176V108H200V136H222V100H244V132H262V122H280V178',
                          stroke: c.ink, opacity: .75, width: 2.5, cap: StrokeCap.butt),
                    ])),
          ),
          Positioned.fill(
            child: Part('ns-wins', child: SvgPaint(viewBox: vb, shapes: [for (final (x, y) in wins) SvgShape.rect(x, y, 5, 7, rx: 1, fill: c.accent, opacity: .7)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'ns', gap: 26);
    },
    intro: (c) => [
      _draw('ns-line', 0, 620),
      _fadeIn('ns-wins', 420, 420),
      _fadeUp('ns-moon', 260, 560, 16),
      ..._nameIn('ns', 520),
    ],
  ),

  // 10 — Glow Outline ----------------------------------------------------------
  SplashDef(
    id: 'evt-glow-outline',
    cat: 'events',
    sub: 'nightlife',
    name: 'Glow Outline',
    line: 'A neon sign frame traces itself from the bottom, both sides meeting at the top; a soft glow fades up round it and the logo lights inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glowmere', 'tagline': 'Find the night that fits', 'mark': 'note', 'bg': '#08070f', 'ink': '#ffffff', 'accent': '#57d6c8', 'homeBg': '#12111c', 'homeInk': '#ffffff'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 132);
      // The frame as two halves from the bottom middle up to the top middle.
      const halves = ['M110 130H32A28 28 0 0 1 4 102V30A28 28 0 0 1 32 2H110', 'M110 130H188A28 28 0 0 0 216 102V30A28 28 0 0 0 188 2H110'];
      final art = SizedBox(
        width: 220,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          // Both halves, 6 wide, under `filter: blur(8px)` (σ 8).
          Positioned.fill(
            child: Part(
              'go-glow',
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8, tileMode: TileMode.decal),
                child: SvgPaint(viewBox: vb, width: 220, height: 132, shapes: [for (final d in halves) SvgShape.path(d, stroke: c.accent, width: 6)]),
              ),
            ),
          ),
          for (var i = 0; i < 2; i++)
            Positioned.fill(
              child: Part.builder('go-half$i',
                  builder: (_, v) => SvgPaint(viewBox: vb, width: 220, height: 132, draw: v.draw, shapes: [SvgShape.path(halves[i], stroke: c.accent, width: 4)])),
            ),
          Positioned(left: 78, top: 34, child: Part('go-mark', child: c.mark(size: 64, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'go', gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++) _draw('go-half$i', 0, 560),
      Tk('go-glow', const [Kf(o: 0), Kf(o: .8)], dur: 600, ease: _calm, delay: 320),
      _popIn('go-mark', 440, 360, .92),
      ..._nameIn('go', 560),
    ],
  ),
];
