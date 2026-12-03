// Social splashes D (variants/soc-d.js) — community, events and live audio.
// Frame 0 is background only, the name lands last and holds still. People
// are the three avatar photos; everything else is drawn in the args colours.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the soc-d.js helpers) ------------------------------------

const _white = Color(0xFFFFFFFF);

/// A round avatar on [under] (its background while it loads), with a
/// `box-shadow: 0 0 0 ring bg` halo cut out of what is behind it.
Widget _face(SplashCtx c, int i, Color under, double ring) => AvatarFrame(fill: under, ringColor: c.bg, ring: ring, outside: true, child: c.avatar(i));

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// `.sp-word` of [size] in the class [cls] ('', 'sans', 'grotesk').
TextStyle _word(SplashCtx c, String cls, double size) => switch (cls) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `nameBlock(c, top, {size = 48, cls, tagSize = 15, gap = 12})`: the name
/// (`sd-word`) over the tagline (`sd-tag`), its top edge at [top].
Widget _nameBlock(SplashCtx c, double top, {double size = 48, String cls = '', double gap = 12}) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('sd-word', child: Line(c.a.brand, _word(c, cls, size))),
        SizedBox(height: gap),
        Part('sd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `landName(c, delay = 620)`: the tagline rises 80 ms after the name.
List<Tk> _landName([num delay = 620]) => [
      Moves.fadeUp('sd-tag', delay + 80, 260, 6),
      Moves.fadeUp('sd-word', delay, 320, 12),
    ];

/// `{opacity: 0, transform: scale(.8)} → {opacity: 1, transform: none}` on a
/// spring (both properties ride the spring).
Tk _springIn(String part, Spring spring, {num delay = 0}) => Moves.scaleIn(part, delay, spring: spring);

// 1 — Constellation.
const List<(double, double, double, int?)> _cnPts = [(40, 42, 52, 0), (166, 16, 24, null), (262, 58, 52, 1), (30, 168, 28, null), (150, 206, 52, 2), (272, 176, 24, null)];
const (double, double) _cnHub = (150, 112);
const List<(int, int)> _cnEdges = [(0, 1), (1, 2), (2, 5), (5, 4), (4, 3), (3, 0), (0, -1), (1, -1), (2, -1), (3, -1), (4, -1), (5, -1)];

// 2 — Word rain.
const List<(double, double)> _wrPos = [(170, 8), (74, 46), (266, 46), (62, 122), (278, 122), (74, 198), (266, 198), (170, 236)];
const List<int> _wrOrder = [0, 4, 2, 6, 1, 7, 3, 5];

// 7 — RSVP check: (deg, r, kind, colour).
const List<(double, double, String, int)> _rcBits = [(-150, 106, 'r', 0), (-122, 96, 'd', 1), (-96, 120, 'r', 2), (-64, 100, 'd', 0), (-30, 114, 'r', 1), (-178, 96, 'd', 2), (-4, 96, 'r', 2), (-200, 112, 'd', 1)];

/// A bit's end pose: translate(x, y) (toFixed(1), as the HTML's data-x / y)
/// and rotate((deg + 90) % 360) (JS remainder keeps the sign).
(double, double, double) _rcEnd((double, double, String, int) b) {
  final a = b.$1 * math.pi / 180;
  return (toFixed(math.cos(a) * b.$2), toFixed(math.sin(a) * b.$2), (b.$1 + 90).remainder(360).toDouble());
}

// 8 — Waveform rise.
const List<double> _wfPeak = [.18, .32, .55, .4, .78, 1, .66, .88, .5, .94, .7, .42, .82, .58, .36, .24, .14];
const List<double> _wfRest = [.12, .18, .26, .2, .34, .42, .3, .46, .36, .44, .3, .22, .38, .26, .2, .14, .1];

/// `sale` split on whitespace (`String(c.a.sale || '').trim().split(/\s+/)`).
List<String> _saleWords(SplashCtx c) {
  final s = (c.a.sale ?? '').trim();
  return s.isEmpty ? const [''] : s.split(RegExp(r'\s+'));
}

/// A ticket notch: a 22 px circle of the background, centred on the edge.
Widget _notch(SplashCtx c, {required bool right, required double y}) => Positioned(
      left: right ? null : -11,
      right: right ? -11 : null,
      top: y - 11,
      width: 22,
      height: 22,
      child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.bg)),
    );

final List<SplashDef> socialD = [
  // ===================== COMMUNITY ===========================================

  // 1 — Constellation: six people place themselves around the badge; lines
  // join them into a net.
  SplashDef(
    id: 'soc-constellation',
    cat: 'social',
    sub: 'community',
    name: 'Constellation',
    line: 'Six people place themselves around the badge and lines join them into one network; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Kindred',
      'tagline': 'Find your people',
      'mark': 'chat',
      'bg': '#102a43',
      'ink': '#f0f4f8',
      'accent': '#f7c948',
      'categories': ['Nearby', 'Groups', 'Events', 'Saved'],
      'sale': null,
    },
    build: (c) {
      (double, double) pt(int i) => i < 0 ? _cnHub : (_cnPts[i].$1, _cnPts[i].$2);
      const vb = Rect.fromLTWH(0, 0, 300, 232);
      final line = c.ink;
      final tints = [c.accent, const Color(0xFF7FB7E6), const Color(0xFFF29E7A)];
      return StageBox(children: [
        _at(
          45,
          206,
          300,
          232,
          Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < _cnEdges.length; i++)
              Positioned.fill(
                child: Part.builder('cn-line$i', builder: (_, v) {
                  final p = pt(_cnEdges[i].$1), r = pt(_cnEdges[i].$2);
                  return SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M${p.$1} ${p.$2}L${r.$1} ${r.$2}', stroke: line, width: 1.6, opacity: .38)]);
                }),
              ),
            for (var i = 0; i < _cnPts.length; i++)
              () {
                final (x, y, d, photo) = _cnPts[i];
                return _at(
                  x - d / 2,
                  y - d / 2,
                  d,
                  d,
                  Part('cn-dot$i',
                      child: photo == null
                          ? DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: tints[i % 3], boxShadow: [BoxShadow(color: c.bg, spreadRadius: 3)]))
                          : _face(c, photo, const Color(0xFFD9D4CC), 3)),
                );
              }(),
            _at(
              _cnHub.$1 - 40,
              _cnHub.$2 - 40,
              80,
              80,
              Part('cn-hub',
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: [BoxShadow(color: c.bg, spreadRadius: 6)]),
                    child: c.mark(size: 44, color: c.bg),
                  )),
            ),
          ]),
        ),
        _nameBlock(c, 470, size: 50),
      ]);
    },
    intro: (c) => [
      _springIn('cn-hub', Spring.soft),
      for (var i = 0; i < _cnPts.length; i++)
        () {
          final (x, y, _, photo) = _cnPts[i];
          final dx = (_cnHub.$1 - x) * .35, dy = (_cnHub.$2 - y) * .35;
          return Tk('cn-dot$i', [Kf(o: 0, t: Tf(x: dx, y: dy, s: photo == null ? .6 : .8)), const Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 70 + i * 45);
        }(),
      for (var i = 0; i < _cnEdges.length; i++) Moves.draw('cn-line$i', 340 + (i < 6 ? i * 30 : 180 + (i - 6) * 30), 240, Ease.out),
      ..._landName(640),
    ],
  ),

  // 2 — Word rain: the community's interests fall in and settle as a loose
  // cloud round the badge.
  SplashDef(
    id: 'soc-word-rain',
    cat: 'social',
    sub: 'community',
    name: 'Word rain',
    line: 'Interest words fall from above and settle into a cloud around the badge, then the name.',
    uses: const ['brand', 'tagline', 'categories', 'mark', 'colours'],
    args: const {
      'brand': 'Nichely',
      'tagline': 'Every interest has a crowd',
      'mark': 'star',
      'bg': '#fdf3e4',
      'ink': '#2b1a12',
      'accent': '#d9481f',
      'categories': ['Climbing', 'Film photo', 'Vinyl', 'Chess', 'Sourdough', 'Trail runs', 'Sci-fi', 'Pottery'],
      'sale': null,
    },
    build: (c) {
      final words = c.a.categories;
      final soft = cmix(c.accent, .14, c.bg);
      return StageBox(children: [
        _at(
          25,
          192,
          340,
          244,
          Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < _wrPos.length; i++)
              Positioned(
                left: _wrPos[i].$1,
                top: _wrPos[i].$2,
                // translate(-50%, -50%) on the wrapper.
                child: FractionalTranslation(
                  translation: const Offset(-.5, -.5),
                  child: Part('wr-chip$i',
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 14),
                        decoration: BoxDecoration(color: i % 3 == 0 ? c.ink : soft, borderRadius: BorderRadius.circular(999)),
                        child: Line(
                          words.isEmpty ? '' : words[i % words.length],
                          SplashFonts.sans(size: const [15.0, 14.0, 13.0][i % 3], weight: FontWeight.w600, height: 1.1, color: i % 3 == 0 ? c.bg : c.ink),
                        ),
                      )),
                ),
              ),
            _at(
              126,
              78,
              88,
              88,
              Part('wr-hub',
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent),
                    child: c.mark(size: 46, color: _white),
                  )),
            ),
          ]),
        ),
        _nameBlock(c, 470, size: 48, cls: 'sans'),
      ]);
    },
    intro: (c) => [
      _springIn('wr-hub', Spring.soft),
      for (var i = 0; i < _wrPos.length; i++)
        Tk('wr-chip$i', const [
          Kf(o: 0, t: Tf(y: -120), ease: Ease.fall),
          Kf(off: .68, o: 1, t: Tf(y: 5), ease: Ease.out),
          Kf(o: 1, t: Tf()),
        ], dur: 500, ease: Ease.linear, delay: 60 + _wrOrder.indexOf(i) * 48),
      ..._landName(620),
    ],
  ),

  // 3 — Reply branch: a comment at the badge, its thread branching into
  // indented replies.
  SplashDef(
    id: 'soc-reply-branch',
    cat: 'social',
    sub: 'community',
    name: 'Reply branch',
    line: 'A comment line grows from the badge and branches into indented replies, each with its person; then the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Threadly',
      'tagline': 'Talk it through',
      'mark': 'chat',
      'bg': '#eef1f6',
      'ink': '#141a2e',
      'accent': '#4651c8',
      'categories': ['Threads', 'Following', 'Topics', 'Saved'],
      'sale': null,
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 260, 244);
      final stroke = cmix(c.ink, .3, c.bg);
      // A grid of two bars: its box is as wide as the longer bar.
      Widget bars(double x, double y, double w1, double w2, String name) => Positioned(
            left: x,
            top: y,
            width: math.max(w1, w2),
            height: 24,
            child: Part(name,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: w1, height: 9, child: DecoratedBox(decoration: BoxDecoration(color: c.ink.withValues(alpha: .82), borderRadius: BorderRadius.circular(5)))),
                  const SizedBox(height: 8),
                  SizedBox(width: w2, height: 7, child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .22, c.bg), borderRadius: BorderRadius.circular(4)))),
                ])),
          );
      Widget av(double x, double y, int i, String name) => _at(x - 17, y - 17, 34, 34, Part(name, child: _face(c, i, const Color(0xFFD6D9E2), 3)));
      Widget path(String name, String d) => Positioned.fill(
            child: Part.builder(name, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(d, stroke: stroke, width: 2.5)])),
          );
      return StageBox(children: [
        _at(
          65,
          198,
          260,
          244,
          Stack(clipBehavior: Clip.none, children: [
            path('rb-main', 'M26 58V206Q26 224 44 224H52'),
            path('rb-b1', 'M26 86Q26 104 44 104H52'),
            path('rb-b2', 'M70 124V146Q70 164 88 164H96'),
            _at(
              0,
              0,
              52,
              52,
              Part('rb-root',
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(16)),
                    child: c.mark(size: 30, color: _white),
                  )),
            ),
            bars(68, 10, 112, 176, 'rb-t0'),
            av(70, 104, 1, 'rb-a1'),
            bars(98, 95, 96, 150, 'rb-t1'),
            av(114, 164, 2, 'rb-a2'),
            bars(142, 155, 84, 118, 'rb-t2'),
            av(70, 224, 0, 'rb-a3'),
            bars(98, 215, 104, 132, 'rb-t3'),
          ]),
        ),
        _nameBlock(c, 474, size: 48, cls: 'sans'),
      ]);
    },
    intro: (c) {
      Tk wipe(String p, num delay) => Tk(p, [Kf(o: 0, clip: ClipInset.pct(0, 1, 0, 0)), Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0))], dur: 280, ease: Ease.out, delay: delay);
      Tk pop(String p, num delay) => _springIn(p, Spring.snappy, delay: delay);
      return [
        _springIn('rb-root', Spring.soft),
        wipe('rb-t0', 110),
        Moves.draw('rb-main', 220, 380, Ease.inOut),
        Moves.draw('rb-b1', 280, 160, Ease.out),
        pop('rb-a1', 400),
        wipe('rb-t1', 430),
        Moves.draw('rb-b2', 450, 160, Ease.out),
        pop('rb-a2', 560),
        wipe('rb-t2', 590),
        pop('rb-a3', 560),
        wipe('rb-t3', 590),
        ..._landName(640),
      ];
    },
  ),

  // ===================== EVENTS ==============================================

  // 4 — Date flip: a calendar tile with the date flips over to the badge.
  SplashDef(
    id: 'soc-date-flip',
    cat: 'social',
    sub: 'events',
    name: 'Date flip',
    line: 'A calendar tile with the date lands, then flips over to the badge; the name follows.',
    uses: const ['brand', 'tagline', 'sale', 'mark', 'colours'],
    args: const {
      'brand': 'Outings',
      'tagline': 'Plans worth leaving home for',
      'mark': 'star',
      'bg': '#e9f1ff',
      'ink': '#0b2545',
      'accent': '#d8352a',
      'sale': 'Sat 14 June',
      'categories': ['Tonight', 'Music', 'Food', 'Outdoors'],
    },
    build: (c) {
      final w = _saleWords(c);
      final band = w[0], big = w.length > 1 ? w[1] : '', rest = w.length > 2 ? w.sublist(2).join(' ') : '';
      Widget card(Color color, Widget child) => DecoratedBox(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: [cssShadow(0, 16, 34, const Color.fromRGBO(11, 37, 69, .16))]),
            child: ClipRRect(borderRadius: BorderRadius.circular(28), child: ColoredBox(color: color, child: SizedBox.expand(child: child))),
          );
      return StageBox(children: [
        _at(
          115,
          236,
          160,
          170,
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('df-front',
                  child: card(
                    _white,
                    Column(children: [
                      SizedBox(
                        height: 46,
                        width: double.infinity,
                        child: ColoredBox(
                          color: c.accent,
                          child: Center(child: Line(band, SplashFonts.grotesk(size: 15, weight: FontWeight.w700, height: 1, ls: .14, color: _white), upper: true)),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Line(big, SplashFonts.grotesk(size: 62, weight: FontWeight.w700, height: .9, ls: -.03, color: c.ink)),
                            if (rest.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Line(rest, SplashFonts.grotesk(size: 13, weight: FontWeight.w600, height: 1, ls: .12, color: c.ink.withValues(alpha: .7)), upper: true),
                            ],
                          ]),
                        ),
                      ),
                    ]),
                  )),
            ),
            Positioned.fill(
              child: Part('df-backwrap',
                  child: Part('df-back', child: card(c.accent, Center(child: c.mark(size: 84, color: _white))))),
            ),
          ]),
        ),
        _nameBlock(c, 434, size: 48, cls: 'grotesk'),
      ]);
    },
    intro: (c) => [
      Tk('df-front', const [
        Kf(o: 0, t: Tf(persp: 700, y: 14, s: .9), ease: Ease.out),
        Kf(off: .5, o: 1, t: Tf(persp: 700), ease: Ease.inOut),
        Kf(off: .97, o: 1, t: Tf(persp: 700, rotY: -90), ease: Ease.linear),
        Kf(o: 0, t: Tf(persp: 700, rotY: -90)),
      ], dur: 620, ease: Ease.linear),
      Tk('df-backwrap', const [Kf(o: 0), Kf(o: 1)], dur: 20, ease: Ease.linear, delay: 600),
      Tk('df-back', const [Kf(t: Tf(persp: 700, rotY: 90)), Kf(t: Tf(persp: 700))], dur: 300, ease: Ease.out, delay: 600),
      ..._landName(640),
    ],
  ),

  // 5 — Pin ripple: a map pin drops, lands with one ripple ring on the
  // ground, then the name.
  SplashDef(
    id: 'soc-pin-ripple',
    cat: 'social',
    sub: 'events',
    name: 'Pin ripple',
    line: 'A map pin drops, lands with one ripple ring on the ground, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Popup',
      'tagline': 'What’s on near you',
      'mark': 'pin',
      'bg': '#0d3b3e',
      'ink': '#ffffff',
      'accent': '#ffcf56',
      'sale': null,
      'categories': ['Tonight', 'Markets', 'Music', 'Outdoors'],
    },
    build: (c) => StageBox(children: [
      _at(
        125,
        362,
        140,
        40,
        Part('pr-ring',
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border.all(color: c.accent, width: 2), borderRadius: const BorderRadius.all(Radius.elliptical(70, 20))),
            )),
      ),
      _at(
        173,
        375,
        44,
        14,
        Part('pr-shadow',
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2, tileMode: TileMode.decal),
              child: const DecoratedBox(
                decoration: BoxDecoration(color: Color.fromRGBO(0, 0, 0, .32), borderRadius: BorderRadius.all(Radius.elliptical(22, 7))),
              ),
            )),
      ),
      _at(
        153,
        276,
        84,
        108,
        Part('pr-drop',
            child: Part('pr-pin',
                origin: Alignment.bottomCenter,
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 84, 108), width: 84, height: 108, shapes: [
                  SvgShape.path('M42 104C42 104 6 66 6 40a36 36 0 0 1 72 0c0 26-36 64-36 64z', fill: c.accent),
                  SvgShape.circle(42, 40, 14, fill: c.bg),
                ]))),
      ),
      _nameBlock(c, 432, size: 50, cls: 'grotesk'),
    ]),
    intro: (c) => [
      Tk('pr-drop', const [
        Kf(o: 0, t: Tf(y: -150), ease: Ease.fall),
        Kf(off: .15, o: 1, t: Tf(y: -138), ease: Ease.fall),
        Kf(off: .62, o: 1, t: Tf(), ease: Ease.out),
        Kf(off: .82, o: 1, t: Tf(y: -9), ease: Ease.inOut),
        Kf(o: 1, t: Tf()),
      ], dur: 600, ease: Ease.linear),
      Tk('pr-pin', const [
        Kf(t: Tf(), ease: Ease.out),
        Kf(off: .35, t: Tf(sx: 1.07, sy: .9), ease: Ease.inOut),
        Kf(t: Tf()),
      ], dur: 260, ease: Ease.linear, delay: 372),
      Tk('pr-shadow', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.fall),
      Tk('pr-ring', const [
        Kf(o: 0, t: Tf(s: .4), ease: Ease.linear),
        Kf(off: .08, o: .9, t: Tf(s: .5), ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.5)),
      ], dur: 520, ease: Ease.linear, delay: 380),
      ..._landName(600),
    ],
  ),

  // 6 — Ticket tear: a ticket arrives, its stub tears off along the
  // perforation, and the badge draws on what is left.
  SplashDef(
    id: 'soc-ticket-tear',
    cat: 'social',
    sub: 'events',
    name: 'Ticket tear',
    line: 'A ticket arrives, its stub tears off along the perforation, and the badge draws on what is left; then the name.',
    uses: const ['brand', 'tagline', 'sale', 'mark', 'colours'],
    args: const {
      'brand': 'Turnstile',
      'tagline': 'Your night, sorted',
      'mark': 'star',
      'bg': '#f6efe4',
      'ink': '#1d1b2f',
      'accent': '#c53d22',
      'sale': 'Fri 8 pm',
      'categories': ['Tonight', 'Gigs', 'Comedy', 'Theatre'],
    },
    build: (c) {
      final w = _saleWords(c);
      // `.tt-mark path`: only the mark's <path>s draw on (circles, rects stay).
      final kinds = Mark.shapes(c.a.mark, _white);
      return StageBox(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 252,
          height: 132,
          child: Part('tt-in',
              child: Stack(clipBehavior: Clip.none, children: [
                _at(
                  45,
                  0,
                  92,
                  132,
                  Part('tt-stub',
                      origin: Alignment.topRight,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                        child: ColoredBox(
                          color: c.accent,
                          child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                            _notch(c, right: true, y: 0),
                            _notch(c, right: true, y: 132),
                            const Positioned(
                              right: 0,
                              top: 16,
                              bottom: 16,
                              width: 2,
                              child: DashedBorder(color: Color.fromRGBO(255, 255, 255, .55), width: 2, top: false, bottom: false, left: false),
                            ),
                            Center(
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Line(w[0], SplashFonts.grotesk(size: 20, weight: FontWeight.w700, height: 1, ls: .06, color: _white), upper: true),
                                const SizedBox(height: 4),
                                Line(w.skip(1).join(' '), SplashFonts.grotesk(size: 15, weight: FontWeight.w600, height: 1, ls: .04, color: _white)),
                              ]),
                            ),
                          ]),
                        ),
                      )),
                ),
                _at(
                  91,
                  0,
                  208,
                  132,
                  Part('tt-main',
                      child: ClipRRect(
                        borderRadius: const BorderRadius.horizontal(right: Radius.circular(16)),
                        child: ColoredBox(
                          color: c.accent,
                          child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                            _notch(c, right: false, y: 0),
                            _notch(c, right: false, y: 132),
                            Positioned(
                              left: 22,
                              top: 12,
                              right: 14,
                              bottom: 12,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color.fromRGBO(255, 255, 255, .3), width: 1.5),
                                ),
                              ),
                            ),
                            Center(
                              child: Part.builder('tt-mark',
                                  builder: (_, v) => c.mark(size: 64, color: _white, drawEach: [for (final s in kinds) s.isPath ? v.draw : 1])),
                            ),
                          ]),
                        ),
                      )),
                ),
              ])),
        ),
        _nameBlock(c, 430, size: 48, cls: 'grotesk'),
      ]);
    },
    intro: (c) => [
      Moves.fadeUp('tt-in', 0, 320, 16),
      Tk('tt-stub', const [
        Kf(o: 1, t: Tf(), ease: Ease.inOut),
        Kf(off: .3, o: 1, t: Tf(rot: -5), ease: Ease.fall),
        Kf(o: 0, t: Tf(x: -24, y: 120, rot: -20)),
      ], dur: 440, ease: Ease.linear, delay: 330),
      Tk('tt-main', const [Kf(t: Tf(x: 46)), Kf(t: Tf())], dur: 380, ease: Ease.out, delay: 470),
      Moves.draw('tt-mark', 500, 360, Ease.inOut),
      ..._landName(640),
    ],
  ),

  // 7 — RSVP check: a tick draws in the badge, a few pieces of confetti pop
  // out once and settle.
  SplashDef(
    id: 'soc-rsvp-check',
    cat: 'social',
    sub: 'events',
    name: 'RSVP check',
    line: 'A tick draws in the badge, a few pieces of confetti pop out once and settle, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Going',
      'tagline': 'Say yes to plans',
      'mark': 'check',
      'bg': '#fff8ec',
      'ink': '#20124d',
      'accent': '#6c4cf0',
      'sale': null,
      'categories': ['Invites', 'Going', 'Friends', 'Past'],
    },
    build: (c) {
      final cols = [c.accent, const Color(0xFFFF9F43), const Color(0xFF22B8A5)];
      return StageBox(children: [
        Positioned(
          left: 195,
          top: 322,
          width: 0,
          height: 0,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < _rcBits.length; i++)
              () {
                final (_, _, kind, col) = _rcBits[i];
                final r = kind == 'r';
                // left 0, top 0, margin −7px 0 0 −4px.
                return _at(
                  -4,
                  -7,
                  r ? 7 : 9,
                  r ? 14 : 9,
                  Part('rc-bit$i',
                      child: DecoratedBox(
                        decoration: r
                            ? BoxDecoration(color: cols[col], borderRadius: BorderRadius.circular(2))
                            : BoxDecoration(color: cols[col], shape: BoxShape.circle),
                      )),
                );
              }(),
            _at(
              -58,
              -58,
              116,
              116,
              Part('rc-badge',
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent),
                    child: Part.builder('rc-tick',
                        builder: (_, v) => SvgPaint(width: 64, height: 64, draw: v.draw, shapes: const [SvgShape.path('M17 33l10 10 20-22', stroke: _white, width: 6)])),
                  )),
            ),
          ]),
        ),
        _nameBlock(c, 420, size: 52),
      ]);
    },
    intro: (c) => [
      _springIn('rc-badge', Spring.soft),
      Moves.draw('rc-tick', 230, 300, Ease.inOut),
      for (var i = 0; i < _rcBits.length; i++)
        () {
          final (x, y, r) = _rcEnd(_rcBits[i]);
          return Tk('rc-bit$i', [const Kf(o: 0, t: Tf(s: .5)), Kf(o: .9, t: Tf(x: x, y: y, rot: r))], dur: 440, ease: Ease.out, delay: 470 + (i % 3) * 25);
        }(),
      ..._landName(620),
    ],
  ),

  // ===================== AUDIO ===============================================

  // 8 — Waveform rise: flat bars rise into the shape of a voice, then calm and
  // slide under the name as it lands.
  SplashDef(
    id: 'soc-waveform-rise',
    cat: 'social',
    sub: 'audio',
    name: 'Waveform rise',
    line: 'Flat bars rise into the shape of a voice, then calm and slide under the name as it lands.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Earshot',
      'tagline': 'Live conversations',
      'mark': 'wave',
      'bg': '#10131c',
      'ink': '#f3efe6',
      'accent': '#ff6b4a',
      'sale': null,
      'categories': ['Live', 'Topics', 'Hosts', 'Clips'],
    },
    build: (c) => StageBox(children: [
      _nameBlock(c, 352, size: 52, cls: 'sans'),
      Positioned(
        left: 0,
        right: 0,
        top: 448,
        height: 96,
        child: Part('wf-row',
            child: Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < _wfPeak.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Part('wf-bar$i',
                      child: SizedBox(
                        width: 6,
                        height: 96,
                        child: DecoratedBox(decoration: BoxDecoration(color: i % 4 == 1 ? c.ink : c.accent, borderRadius: BorderRadius.circular(3))),
                      )),
                ],
              ]),
            )),
      ),
    ]),
    intro: (c) => [
      Tk('wf-row', const [Kf(t: Tf(y: -96)), Kf(t: Tf())], dur: 420, ease: Ease.inOut, delay: 500),
      for (var i = 0; i < _wfPeak.length; i++)
        Tk('wf-bar$i', [
          const Kf(o: 0, t: Tf(sy: .06), ease: Ease.out),
          const Kf(off: .08, o: 1, t: Tf(sy: .06), ease: Ease.out),
          Kf(off: .55, o: 1, t: Tf(sy: _wfPeak[i]), ease: Ease.inOut),
          Kf(o: 1, t: Tf(sy: _wfRest[i])),
        ], dur: 820, ease: Ease.linear, delay: (i - 8).abs() * 12),
      ..._landName(620),
    ],
    wait: (c) => [
      for (var i = 0; i < _wfPeak.length; i++)
        Tk('wf-bar$i', [Kf(t: Tf(sy: _wfRest[i])), Kf(t: Tf(sy: math.min(.6, _wfRest[i] * 1.5)))],
            dur: 700 + (i % 5) * 90, ease: Ease.inOut, iterations: double.infinity, alternate: true),
    ],
  ),

  // 9 — Speaking ring: a host's photo appears and a soft ring breathes
  // around it, the cue that they are speaking.
  SplashDef(
    id: 'soc-speaking-ring',
    cat: 'social',
    sub: 'audio',
    name: 'Speaking ring',
    line: 'A host’s photo appears and a soft ring breathes around it, the cue that they are speaking; then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Hearsay',
      'tagline': 'Pull up a chair and listen',
      'mark': 'chat',
      'bg': '#f4ede4',
      'ink': '#2a1c17',
      'accent': '#c9420c',
      'sale': null,
      'categories': ['Live', 'Rooms', 'Hosts', 'Replays'],
    },
    build: (c) => StageBox(children: [
      _at(
        135,
        246,
        120,
        120,
        Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -30,
            top: -30,
            right: -30,
            bottom: -30,
            child: Part('sr-halo', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.accent, .16, c.bg)))),
          ),
          Positioned(
            left: -12,
            top: -12,
            right: -12,
            bottom: -12,
            child: Part('sr-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 3)))),
          ),
          Positioned.fill(
            child: Part('sr-photo',
                child: ClipOval(child: ColoredBox(color: const Color(0xFFDDD2C4), child: SizedBox.expand(child: c.avatar(0))))),
          ),
          Positioned(
            right: -6,
            bottom: -6,
            width: 38,
            height: 38,
            child: Part('sr-badge',
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: [BoxShadow(color: c.bg, spreadRadius: 4)]),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 0; i < 3; i++) ...[
                      if (i > 0) const SizedBox(width: 3),
                      Part('sr-eq$i',
                          child: SizedBox(
                            width: 4,
                            height: const [10.0, 18.0, 13.0][i],
                            child: DecoratedBox(decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(2))),
                          )),
                    ],
                  ]),
                )),
          ),
        ]),
      ),
      _nameBlock(c, 442, size: 50),
    ]),
    intro: (c) => [
      Tk('sr-photo', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
      Tk('sr-ring', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 160),
      Tk('sr-halo', const [
        Kf(o: 0, t: Tf(s: .85), ease: Ease.out),
        Kf(off: .6, o: 1, t: Tf(s: 1.06), ease: Ease.inOut),
        Kf(o: 1, t: Tf()),
      ], dur: 760, ease: Ease.linear, delay: 200),
      _springIn('sr-badge', Spring.snappy, delay: 420),
      ..._landName(620),
    ],
    wait: (c) => [
      Tk('sr-halo', const [Kf(t: Tf(s: 1)), Kf(t: Tf(s: 1.07))], dur: 1400, ease: Ease.inOut, iterations: double.infinity, alternate: true),
      for (var i = 0; i < 3; i++)
        Tk('sr-eq$i', const [Kf(t: Tf(sy: 1)), Kf(t: Tf(sy: .55))], dur: 420 + i * 110, ease: Ease.inOut, iterations: double.infinity, alternate: true),
    ],
  ),

  // 10 — Mic ripple: a microphone draws inside the badge and sends out one
  // ripple ring.
  SplashDef(
    id: 'soc-mic-ripple',
    cat: 'social',
    sub: 'audio',
    name: 'Mic ripple',
    line: 'A microphone draws inside the badge and sends out one ripple ring; then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Openmic',
      'tagline': 'Take the stage',
      'mark': 'wave',
      'bg': '#2b0f22',
      'ink': '#fbeef2',
      'accent': '#ff7aa2',
      'sale': null,
      'categories': ['Live', 'Stages', 'Hosts', 'Clips'],
    },
    build: (c) {
      final parts = [
        SvgShape.rect(23, 6, 18, 32, rx: 9, stroke: c.bg, width: 4.5),
        SvgShape.path('M14 30a18 18 0 0 0 36 0', stroke: c.bg, width: 4.5),
        SvgShape.path('M32 48v9M23 58h18', stroke: c.bg, width: 4.5),
      ];
      return StageBox(children: [
        _at(
          137,
          258,
          116,
          116,
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('mr-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2))))),
            Positioned.fill(
              child: Part('mr-badge',
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent),
                    child: SizedBox(
                      width: 62,
                      height: 62,
                      child: Stack(children: [
                        for (var i = 0; i < parts.length; i++)
                          Positioned.fill(child: Part.builder('mr-p$i', builder: (_, v) => SvgPaint(draw: v.draw, shapes: [parts[i]]))),
                      ]),
                    ),
                  )),
            ),
          ]),
        ),
        _nameBlock(c, 416, size: 50, cls: 'grotesk'),
      ]);
    },
    intro: (c) => [
      _springIn('mr-badge', Spring.soft),
      for (var i = 0; i < 3; i++) Moves.draw('mr-p$i', 150 + i * 90, 300, Ease.inOut),
      Tk('mr-ring', const [
        Kf(o: 0, t: Tf(s: 1), ease: Ease.linear),
        Kf(off: .06, o: .9, t: Tf(s: 1.04), ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.9)),
      ], dur: 480, ease: Ease.linear, delay: 440),
      ..._landName(620),
    ],
  ),
];
