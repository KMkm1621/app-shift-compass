// Social splashes C (variants/soc-c.js) — messaging, dating, community.
// Dating is inclusive: neutral colours, no assumed couples, no fake counts;
// avatars only as soft round portraits. Every mark is drawn for the concept.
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

// ---- Local helpers (the soc-c.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

double _rad(double d) => d * math.pi / 180;

/// `arc(cx, cy, r, a0, a1)`: an SVG arc path, points toFixed(2) as the HTML.
String _arc(double cx, double cy, double r, double a0, double a1) {
  String p(double a) => '${(cx + r * math.cos(_rad(a))).toStringAsFixed(2)} ${(cy + r * math.sin(_rad(a))).toStringAsFixed(2)}';
  return 'M${p(a0)}A$r $r 0 ${a1 - a0 > 180 ? 1 : 0} 1 ${p(a1)}';
}

/// A rounded heart (own drawing), 64-unit box.
const _heart = 'M32 55C14 43 6 33 6 22.5 6 14 12.5 8 20.5 8 25.5 8 29.5 10.5 32 14.5 34.5 10.5 38.5 8 43.5 8 51.5 8 58 14 58 22.5 58 33 50 43 32 55z';


/// `.sp-col` gap [gap]: [kids] stacked and centred.
Widget _col(double gap, List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
    ]);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// `lockup(c, cls, size)` in its own `.sp-col` (gap 10): the name over the
/// tagline.
Widget _lockup(SplashCtx c, {SplashFace face = SplashFace.display, double size = 42}) {
  final style = switch (face) {
    SplashFace.display => SplashFonts.word(c.ink, size: size),
    SplashFace.sans => SplashFonts.wordSans(c.ink, size: size),
    SplashFace.grotesk => SplashFonts.wordGrotesk(c.ink, size: size),
  };
  return _col(10, [
    Part('x-word', child: Line(c.a.brand, style)),
    Part('x-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
  ]);
}

/// `nameIn(c, delay)`: the name rises, the tagline 70 ms after.
List<Tk> _nameIn(num delay) => [
      Moves.fadeUp('x-word', delay, 320, 10),
      Moves.fadeUp('x-tag', delay + 70, 280, 6),
    ];

Widget _box(Color color, double r, {List<BoxShadow>? shadow}) => DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r), boxShadow: shadow));


final List<SplashDef> socialC = [
  // 1 — Weave: four strokes slide in and lock into a woven ring.
  SplashDef(
    id: 'soc-weave-ring',
    cat: 'social',
    sub: 'messaging',
    name: 'Weave',
    line: 'Four coloured strokes slide in from four sides and lock into a woven ring around the chat mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Plait', 'tagline': 'Every group, woven together', 'mark': 'chat', 'bg': '#141a33', 'ink': '#ffffff', 'accent': '#ffc857', 'categories': ['Chats', 'Groups', 'Calls', 'Status']},
    build: (c) {
      const cols = [Color(0xFFFF7A6B), Color(0xFFFFC857), Color(0xFF4FD1A5), Color(0xFF6AA9FF)];
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      Widget seg(String d, Color col, {StrokeCap cap = StrokeCap.round}) => SvgPaint(viewBox: vb, shapes: [
            SvgShape.path(d, stroke: c.bg, width: 22, cap: cap),
            SvgShape.path(d, stroke: col, width: 14, cap: cap),
          ]);
      final arcs = [
        for (var i = 0; i < 4; i++)
          () {
            final m = -90.0 + i * 90, cx = 100 + 30 * math.cos(_rad(m)), cy = 100 + 30 * math.sin(_rad(m));
            return seg(_arc(cx, cy, 58, m - 88, m + 88), cols[i]);
          }(),
        // Arc 0's first stretch drawn again on top, so it passes over arc 3.
        seg(_arc(100, 70, 58, -178, -135), cols[0], cap: StrokeCap.butt),
      ];
      return Center(
        child: _col(18, [
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part('wv-ring',
                    child: Stack(clipBehavior: Clip.none, children: [
                      for (var k = 0; k < arcs.length; k++) Positioned.fill(child: Part('wv-a$k', child: arcs[k])),
                    ])),
              ),
              _at(70, 70, 60, 60, Part('wv-mark', child: c.mark(size: 60))),
            ]),
          ),
          _lockup(c, face: SplashFace.sans, size: 44),
        ]),
      );
    },
    intro: (c) {
      const dir = [-90.0, 0.0, 90.0, 180.0, -90.0];
      return [
        for (var k = 0; k < 5; k++)
          Tk('wv-a$k', [Kf(o: 0, t: Tf(x: toFixed(math.cos(_rad(dir[k])) * 54), y: toFixed(math.sin(_rad(dir[k])) * 54))), const Kf(o: 1, t: Tf())],
              dur: 460, ease: Ease.drawer, delay: (k == 4 ? 0 : k) * 70),
        Tk('wv-ring', const [Kf(t: Tf(rot: -14)), Kf(t: Tf())], dur: 720, ease: Ease.out),
        Moves.scaleIn('wv-mark', 420, spring: Spring.soft),
        ..._nameIn(560),
      ];
    },
  ),

  // 2 — Tail wag: the bubble's tail winks once.
  SplashDef(
    id: 'soc-tail-wag',
    cat: 'social',
    sub: 'messaging',
    name: 'Tail Wag',
    line: 'A chat bubble lands, its two lines type in, the tail wiggles once like a wink and the name settles.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Nudge', 'tagline': 'Say hi in a second', 'mark': 'chat', 'bg': '#4527c9', 'ink': '#ffffff', 'accent': '#ffd166', 'categories': ['Chats', 'Groups', 'Calls', 'Status']},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 170, 150);
      return Center(
        child: _col(26, [
          Part('tw-b',
              child: SizedBox(
                width: 170,
                height: 150,
                child: Stack(clipBehavior: Clip.none, children: [
                  // transform-origin 54px 104px of the 170 × 150 svg.
                  Positioned.fill(
                    child: Part('tw-tail',
                        origin: const Alignment(54 / 170 * 2 - 1, 104 / 150 * 2 - 1),
                        child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M42 100 33 140 84 106z', fill: c.ink, stroke: c.ink, width: 8)])),
                  ),
                  Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.rect(5, 5, 160, 108, rx: 38, fill: c.ink)])),
                  Positioned.fill(
                    child: Part.builder('tw-l1', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M42 46H128', stroke: c.bg, width: 12)])),
                  ),
                  Positioned.fill(
                    child: Part.builder('tw-l2', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M42 74H98', stroke: c.accent, width: 12)])),
                  ),
                ]),
              )),
          _lockup(c, face: SplashFace.sans, size: 44),
        ]),
      );
    },
    intro: (c) {
      Kf k(double deg, double off, [Curve? ease]) => Kf(t: Tf(rot: deg), off: off, ease: ease);
      return [
        Tk('tw-b', const [Kf(o: 0, t: Tf(y: 14, s: .85)), Kf(o: 1, t: Tf())], spring: Spring.soft),
        Moves.draw('tw-l1', 200, 260, Ease.out),
        Moves.draw('tw-l2', 300, 220, Ease.out),
        Tk('tw-tail', [k(0, 0, Ease.inOut), k(-20, .3, Ease.inOut), k(9, .62, Ease.inOut), k(0, 1)], dur: 420, ease: Ease.linear, delay: 440),
        ..._nameIn(600),
      ];
    },
  ),

  // 3 — Swipe fan: three profile cards fan, one flicks right.
  SplashDef(
    id: 'soc-swipe-fan',
    cat: 'social',
    sub: 'dating',
    name: 'Swipe Fan',
    line: 'Three profile cards fan out, the top one flicks right and the spark mark takes its place.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ember', 'tagline': 'Meet someone real', 'mark': 'spark', 'bg': '#2a0f30', 'ink': '#fff6f8', 'accent': '#ff7096'},
    build: (c) {
      const plum = Color(0xFF2A0F30);
      Widget card(String part, int av) => _at(
            42 - 66,
            42 - 118,
            132,
            176,
            Part(part,
                origin: Alignment.bottomCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFAF8),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [cssShadow(0, 18, 40, const Color.fromRGBO(0, 0, 0, .28))],
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                    const SizedBox(height: 22),
                    ClipOval(child: ColoredBox(color: const Color(0xFFF1E9E6), child: c.avatar(av, 76))),
                    const SizedBox(height: 18),
                    SizedBox(width: 72, height: 10, child: _box(plum.withValues(alpha: .85), 5)),
                    const SizedBox(height: 9),
                    SizedBox(width: 48, height: 8, child: _box(plum.withValues(alpha: .3), 4)),
                  ]),
                )),
          );
      return Center(
        child: _col(22, [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(clipBehavior: Clip.none, children: [
              // DOM order card(0), card(2), card(1) → l, r, top; AV([1, 0, 2][i]).
              card('sf-l', 1),
              card('sf-r', 2),
              card('sf-top', 0),
              Positioned.fill(child: Part('sf-mark', child: c.mark(size: 84, color: c.accent))),
            ]),
          ),
          _lockup(c, size: 46),
        ]),
      );
    },
    intro: (c) {
      Tk side(String part, double s) => Tk(
          part,
          [
            const Kf(o: 0, t: Tf(y: 18, s: .94), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: s * 64, rot: s * 11), off: .36),
            Kf(o: 1, t: Tf(x: s * 64, rot: s * 11), off: .6, ease: Ease.inOut),
            Kf(o: 0, t: Tf(x: s * 14, rot: s * 3, s: .9), off: 1),
          ],
          dur: 860,
          ease: Ease.linear);
      return [
        side('sf-l', -1),
        side('sf-r', 1),
        Tk(
            'sf-top',
            const [
              Kf(o: 0, t: Tf(y: 18, s: .94), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(y: -6), off: .36),
              Kf(o: 1, t: Tf(y: -6), off: .5, ease: Ease.inOut),
              Kf(o: 1, t: Tf(x: 120, y: -14, rot: 12), off: .8, ease: Ease.out),
              Kf(o: 0, t: Tf(x: 190, y: -20, rot: 18), off: 1),
            ],
            dur: 800,
            ease: Ease.linear),
        Moves.scaleIn('sf-mark', 560, spring: Spring.pop),
        ..._nameIn(640),
      ];
    },
  ),

  // 4 — Two beats: the heart pulses lub-dub, once.
  SplashDef(
    id: 'soc-two-beats',
    cat: 'social',
    sub: 'dating',
    name: 'Two Beats',
    line: 'A soft heart appears and pulses a single double beat; one quiet ring leaves it, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Dearly', 'tagline': 'Slow dating, real conversations', 'mark': 'spark', 'bg': '#fdf0ec', 'ink': '#3a1420', 'accent': '#d94a70'},
    build: (c) => Center(
      child: _col(24, [
        SizedBox(
          width: 112,
          height: 112,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(4, 4, 104, 104, Part('tb-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2))))),
            Positioned.fill(
              child: Part('tb-in',
                  child: Part('tb-beat',
                      child: SvgPaint(width: 112, height: 112, shapes: [SvgShape.path(_heart, fill: c.accent)]))),
            ),
          ]),
        ),
        _lockup(c, size: 46),
      ]),
    ),
    intro: (c) {
      Kf b(double s, double off, [Curve? ease]) => Kf(t: Tf(s: s), off: off, ease: ease);
      return [
        Moves.scaleIn('tb-in', 0, from: .9, dur: 320),
        Tk('tb-beat', [b(1, 0, Ease.out), b(1.1, .17, Ease.inOut), b(1, .36, Ease.out), b(1.055, .5, Ease.inOut), b(1, 1)], dur: 620, ease: Ease.linear, delay: 260),
        Tk(
            'tb-ring',
            const [
              Kf(o: 0, t: Tf(s: .95), off: 0, ease: Ease.out),
              Kf(o: .45, t: Tf(s: 1), off: .1, ease: Ease.out),
              Kf(o: 0, t: Tf(s: 1.6), off: 1),
            ],
            dur: 580,
            ease: Ease.linear,
            delay: 280),
        ..._nameIn(600),
      ];
    },
  ),

  // 5 — Two dots meet halfway along a path; their overlap glows.
  SplashDef(
    id: 'soc-dots-meet',
    cat: 'social',
    sub: 'dating',
    name: 'Two Dots Meet',
    line: 'Two different dots set off from either end of a path, meet at its midpoint with a soft bump, and their overlap glows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Halfway', 'tagline': 'Meet someone halfway', 'mark': 'spark', 'bg': '#17143a', 'ink': '#ffffff', 'accent': '#ff8a7a'},
    build: (c) {
      // A 240 × 60 strip: a thin path, a stop at each end, two 44 px dots
      // whose centres end 15 px either side of the middle (14 px overlap),
      // and the lens where they overlap, drawn in the accent.
      Widget circle(Color col) => DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: col));
      final h = toFixed(math.sqrt(22 * 22 - 15 * 15), 2);
      return Center(
        child: _col(30, [
          SizedBox(
            width: 240,
            height: 60,
            child: Stack(clipBehavior: Clip.none, children: [
              _at(0, 29, 240, 2, Part('dm-path', child: _box(c.ink, 1))),
              _at(-4, 26, 8, 8, Part('dm-e1', child: circle(c.ink))),
              _at(236, 26, 8, 8, Part('dm-e2', child: circle(c.ink))),
              _at(120 - 15 - 22, 8, 44, 44, Part('dm-l', child: circle(const Color(0xFFFFC56B)))),
              _at(120 + 15 - 22, 8, 44, 44, Part('dm-r', child: circle(const Color(0xFF8FD0FF)))),
              _at(98, 0, 44, 60,
                  Part('dm-lens',
                      child: SvgPaint(viewBox: const Rect.fromLTWH(-22, -30, 44, 60), shapes: [
                        SvgShape.path('M0 -${h}A22 22 0 0 1 0 ${h}A22 22 0 0 1 0 -${h}z', fill: c.accent),
                      ]))),
            ]),
          ),
          _lockup(c, face: SplashFace.sans, size: 44),
        ]),
      );
    },
    intro: (c) {
      // Both dots travel the path (ease out), touch, squash a little against
      // each other and recover; the lens lights where they overlap.
      Tk dot(String part, double s) => Tk(
          part,
          [
            Kf(o: 0, t: Tf(x: s * 90, s: .7), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: s * 78), off: .14, ease: Ease.out),
            Kf(o: 1, t: Tf(x: s * -3, sx: .88, sy: 1.06), off: .66, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: 1),
          ],
          dur: 820,
          ease: Ease.linear,
          delay: 20);
      return [
        Tk('dm-path', const [Kf(o: 0, t: Tf(sx: .3)), Kf(o: .22, t: Tf())], dur: 420, ease: Ease.out),
        for (final e in ['dm-e1', 'dm-e2']) Tk(e, const [Kf(o: 0, t: Tf(s: .5)), Kf(o: .45, t: Tf())], dur: 300, ease: Ease.out, delay: 160),
        dot('dm-l', -1),
        dot('dm-r', 1),
        Tk('dm-lens', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 560),
        ..._nameIn(640),
      ];
    },
  ),

  // 6 — Match burst: two portraits overlap, small hearts burst once.
  SplashDef(
    id: 'soc-match-burst',
    cat: 'social',
    sub: 'dating',
    name: 'Match Burst',
    line: 'Two round portraits slide in and overlap; a small ring of hearts bursts once from where they meet.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mutual', 'tagline': 'When it’s mutual, say hi', 'mark': 'spark', 'bg': '#0f2a2c', 'ink': '#f2fffb', 'accent': '#ffb48f'},
    build: (c) {
      Widget av(String part, int i, double x) => _at(
            70 + x - 40,
            0,
            80,
            80,
            Part(part,
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFE9F3F1), boxShadow: [BoxShadow(color: c.bg, spreadRadius: 4)]),
                  child: ClipOval(child: c.avatar(i, 80)),
                )),
          );
      return Center(
        child: _col(26, [
          SizedBox(
            width: 140,
            height: 80,
            child: Stack(clipBehavior: Clip.none, children: [
              av('mb-a', 1, -30),
              av('mb-b', 2, 30),
              for (var i = 0; i < 7; i++) _at(70 - 11, 40 - 11, 22, 22, Part('mb-h$i', child: SvgPaint(width: 22, height: 22, shapes: [SvgShape.path(_heart, fill: c.accent)]))),
            ]),
          ),
          _lockup(c, size: 46),
        ]),
      );
    },
    intro: (c) {
      const ds = [62.0, 78.0, 70.0, 86.0, 70.0, 78.0, 62.0];
      return [
        Tk('mb-a', const [Kf(o: 0, t: Tf(x: -56)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.drawer),
        Tk('mb-b', const [Kf(o: 0, t: Tf(x: 56)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.drawer, delay: 40),
        for (var i = 0; i < 7; i++)
          () {
            // A fountain over the crease where the two portraits meet.
            final a = _rad(-165.0 + i * 25), d = ds[i];
            final x = math.cos(a) * d * 1.2, y = math.sin(a) * d;
            return Tk(
                'mb-h$i',
                [
                  const Kf(o: 0, t: Tf(y: -22, s: .5), off: 0, ease: Ease.out),
                  Kf(o: 1, t: Tf(x: toFixed(x * .6), y: toFixed(y * .6 - 22), s: 1), off: .4, ease: Ease.out),
                  Kf(o: 1, t: Tf(x: toFixed(x * .85), y: toFixed(y * .85 - 22), s: .95), off: .7, ease: Ease.out),
                  Kf(o: 0, t: Tf(x: toFixed(x), y: toFixed(y - 22), s: .8), off: 1),
                ],
                dur: 560,
                ease: Ease.linear,
                delay: 380 + (i % 2) * 30);
          }(),
        ..._nameIn(600),
      ];
    },
  ),

  // 7 — Hex build: hexagons tile in, the centre one becomes the logo.
  SplashDef(
    id: 'soc-hex-build',
    cat: 'social',
    sub: 'dating',
    name: 'Hex Build',
    line: 'Six hexagons tile in around an empty cell; the centre one fills with colour and becomes the mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Nectar', 'tagline': 'Meet people who get you', 'mark': 'spark', 'bg': '#fff7e6', 'ink': '#3a2a05', 'accent': '#f0a21a'},
    build: (c) {
      const r = 33.0;
      final hex = StringBuffer();
      for (var k = 0; k < 6; k++) {
        final a = _rad(-90.0 + k * 60);
        hex.write('${k == 0 ? 'M' : 'L'}${(r * math.cos(a)).toStringAsFixed(2)} ${(r * math.sin(a)).toStringAsFixed(2)}');
      }
      hex.write('Z');
      final d = hex.toString();
      // Each cell: an 80 × 80 box centred on the cell (scale about its centre,
      // `transform-box: fill-box`), the svg's −100…100 viewBox shifted by 100.
      Widget cell(String part, double x, double y, Color fill) => _at(
            100 + x - 40,
            100 + y - 40,
            80,
            80,
            Part(part, child: SvgPaint(viewBox: const Rect.fromLTWH(-40, -40, 80, 80), shapes: [SvgShape.path(d, fill: fill, stroke: fill, width: 6)])),
          );
      final pale = cmix(c.accent, .24, c.bg);
      return Center(
        child: _col(20, [
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var k = 0; k < 6; k++)
                () {
                  final a = _rad(-60.0 + k * 60);
                  return cell('hx-o$k', toFixed(66 * math.cos(a), 2), toFixed(66 * math.sin(a), 2), pale);
                }(),
              cell('hx-c0', 0, 0, pale),
              cell('hx-c', 0, 0, c.accent),
              _at(76, 76, 48, 48, Part.builder('hx-m', builder: (_, v) => c.mark(size: 48, color: c.ink, draw: v.draw))),
            ]),
          ),
          _lockup(c, size: 46),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 6; i++) Moves.scaleIn('hx-o$i', i * 55),
      Moves.scaleIn('hx-c0', 120),
      Moves.scaleIn('hx-c', 400, spring: Spring.pop),
      // The spark mark is one path: `.hx-m path` → one draw at 480.
      Moves.draw('hx-m', 480, 360),
      ..._nameIn(620),
    ],
  ),

  // 8 — Prompt flip: a question card turns over to the logo.
  SplashDef(
    id: 'soc-prompt-flip',
    cat: 'social',
    sub: 'dating',
    name: 'Prompt Flip',
    line: 'A profile prompt card rises with its question, flips over and shows the logo on the back.',
    uses: const ['brand', 'tagline', 'mark', 'categories[0]', 'prompt', 'colours'],
    args: const {
      'brand': 'Openly',
      'tagline': 'Start with a good question',
      'mark': 'chat',
      'bg': '#f2ede3',
      'ink': '#1e1b2e',
      'accent': '#5b3fe0',
      'categories': ['Prompts', 'Discover', 'Likes', 'Chats'],
      'prompt': 'My ideal Sunday is…',
    },
    build: (c) {
      final cats = c.a.categories;
      final prompt = (c.a['prompt'] as String?) ?? c.a.tagline;
      return Center(
        child: _col(24, [
          Part('pf-card',
              child: SizedBox(
                width: 264,
                height: 156,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: Part('pf-front',
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(24), boxShadow: [cssShadow(0, 14, 34, const Color.fromRGBO(30, 27, 46, .12))]),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 26),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Line(cats.isEmpty ? 'Prompts' : cats[0],
                                  SplashFonts.grotesk(size: 12, weight: FontWeight.w600, ls: .12, color: c.accent, height: SplashFonts.normalHeight(SplashFace.grotesk, 12)),
                                  align: TextAlign.left, upper: true),
                              const SizedBox(height: 10),
                              Line(prompt, SplashFonts.display(size: 22, weight: FontWeight.w500, height: 1.2, ls: -.01, color: c.ink), align: TextAlign.left),
                            ]),
                          ),
                        )),
                  ),
                  Positioned.fill(
                    child: Part('pf-back',
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(24), boxShadow: [cssShadow(0, 14, 34, const Color.fromRGBO(30, 27, 46, .16))]),
                          child: Center(child: c.mark(size: 72, color: _white)),
                        )),
                  ),
                ]),
              )),
          _lockup(c, size: 46),
        ]),
      );
    },
    intro: (c) => [
      Tk('pf-card', const [Kf(o: 0, t: Tf(y: 16)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      Tk('pf-front', const [Kf(t: Tf(persp: 700)), Kf(t: Tf(persp: 700, rotY: 90))], dur: 220, ease: Ease.inOut, delay: 360),
      Tk('pf-back', const [Kf(o: 0), Kf(o: 1)], dur: 1, ease: Ease.linear, delay: 580),
      Tk('pf-back', const [Kf(t: Tf(persp: 700, rotY: -90)), Kf(t: Tf(persp: 700))], dur: 300, ease: Ease.out, delay: 580),
      ..._nameIn(640),
    ],
  ),

  // 9 — Upvote: an arrow ticks up three times, the logo bounces.
  SplashDef(
    id: 'soc-upvote-tick',
    cat: 'social',
    sub: 'community',
    name: 'Upvote',
    line: 'An arrow ticks upward three times, a tile lands behind it and the logo bounces softly once.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Upbeat', 'tagline': 'Find your people', 'mark': 'globe', 'bg': '#15171d', 'ink': '#ffffff', 'accent': '#ff6b2c', 'categories': ['Hot', 'New', 'Groups', 'Saved']},
    build: (c) => Center(
      child: _col(24, [
        Part('uv-logo',
            child: SizedBox(
              width: 100,
              height: 100,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: Part('uv-tile', child: _box(c.accent, 30))),
                _at(
                  22,
                  20,
                  56,
                  56,
                  Part.builder('uv-arrow', builder: (_, v) {
                    final col = v.color ?? c.accent;
                    return SvgPaint(width: 56, height: 56, shapes: [SvgShape.path('M32 9 55 34H42v20H22V34H9z', fill: col, stroke: col, width: 6)]);
                  }),
                ),
              ]),
            )),
        _lockup(c, face: SplashFace.grotesk, size: 46),
      ]),
    ),
    intro: (c) {
      Kf t(double y, double off, [Curve? ease, double o = 1]) => Kf(o: o, t: Tf(y: y), off: off, ease: ease);
      Kf bounce(double s, double off, [Curve? ease]) => Kf(t: Tf(s: s), off: off, ease: ease);
      return [
        Tk('uv-arrow', [t(30, 0, Ease.out, 0), t(30, .12, Ease.pop), t(20, .3, Ease.linear), t(20, .4, Ease.pop), t(10, .58, Ease.linear), t(10, .68, Ease.pop), t(0, .86, Ease.linear), t(0, 1)],
            dur: 640, ease: Ease.linear),
        Tk('uv-arrow', [Kf(color: c.accent), Kf(color: c.ink)], dur: 200, ease: Ease.out, delay: 560),
        Moves.scaleIn('uv-tile', 540, dur: 220),
        Tk('uv-logo', [bounce(1, 0, Ease.out), bounce(1.07, .35, Ease.inOut), bounce(.98, .7, Ease.out), bounce(1, 1)], dur: 400, ease: Ease.linear, delay: 560),
        ..._nameIn(620),
      ];
    },
  ),

  // 10 — Server rail: rounded squares slide down a rail; the last becomes the logo.
  SplashDef(
    id: 'soc-server-rail',
    cat: 'social',
    sub: 'community',
    name: 'Server Rail',
    line: 'Rounded group icons slide down a left rail; the last one glides to the centre and grows into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Moot', 'tagline': 'Your groups, all in one place', 'mark': 'globe', 'bg': '#1c1e2b', 'ink': '#ffffff', 'accent': '#6f7dff', 'categories': ['Hot', 'New', 'Groups', 'Saved']},
    build: (c) {
      const sq = [Color(0xFFF2A65A), Color(0xFF4FC6A0), Color(0xFFE8708C)];
      return StageBox(children: [
        Positioned.fill(
          child: Part('sr-rail',
              child: Stack(clipBehavior: Clip.none, children: [
                _at(24, 262, 64, 270, Part('sr-bg', child: _box(cmix(c.ink, .07, c.bg), 24))),
                for (var i = 0; i < 3; i++) _at(34, 276.0 + i * 64, 44, 44, Part('sr-s$i', child: _box(sq[i], 14))),
              ])),
        ),
        Positioned.fill(
          child: Center(
            child: _col(16, [
              Part('sr-logo',
                  child: SizedBox(
                    width: 88,
                    height: 88,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(28)),
                      child: Center(child: c.mark(size: 50, color: _white)),
                    ),
                  )),
              Part('x-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 42))),
              Part('x-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
            ]),
          ),
        ),
      ]);
    },
    intro: (c) {
      // The HTML measures the logo: the column (88 + 16 + 42 + 16 + 19.5 =
      // 181.5) is centred in 844, so the logo's centre is (195, 375.25). Rail
      // slot 4's centre is (56, 490): dx = −139.0, dy = 114.75 → toFixed 114.8.
      const dx = -139.0, dy = 114.8;
      Kf at(double y, double s, double o, double off, [Curve? ease]) => Kf(o: o, t: Tf(x: dx, y: toFixed(dy + y), s: s), off: off, ease: ease);
      return [
        Moves.fadeIn('sr-bg', 0, 200),
        for (var i = 0; i < 3; i++) Tk('sr-s$i', const [Kf(o: 0, t: Tf(y: -36)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.drawer, delay: 40 + i * 70),
        Tk('sr-logo', [at(-36, .5, 0, 0, Ease.drawer), at(0, .5, 1, .34, Ease.linear), at(0, .5, 1, .42, Ease.inOut), const Kf(o: 1, t: Tf(), off: 1)], dur: 760, ease: Ease.linear, delay: 200),
        Tk('sr-rail', const [Kf(o: 1), Kf(o: 0)], dur: 260, ease: Ease.exit, delay: 600),
        ..._nameIn(640),
      ];
    },
  ),
];
