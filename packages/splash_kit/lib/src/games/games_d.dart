// Games splashes D (variants/gam-d.js) — board & card, strategy. Board &
// card is classic and calm (solitaire, chess, checkers; never casino), strategy
// is epic but measured. No randomness: every pattern is fixed. Card and board
// colours are mixed from the args palette. Frame 0 is background only, the
// name lands last and holds still.
import 'dart:math' as math;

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

// ---- Local helpers (the gam-d.js helpers) -----------------------------------

const _black = Color(0xFF000000);
const _cardShadow = Color.fromRGBO(0, 0, 0, .22);

/// gam-d.js `fadeUp` (default 300 ms, dy 8).
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// gam-d.js `fadeIn` (default 260 ms).
Tk _fadeIn(String part, num delay, [int dur = 260]) => Moves.fadeIn(part, delay, dur);

/// gam-d.js `blurIn` (default 340 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// gam-d.js `col`: an object, [above] (optional), the name (margin-top 18
/// under [above], else [gap]), the tagline (margin-top 12) — `.sp-col` with
/// gap 0, centred on screen. [font] '' = Fraunces, 'grotesk'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 46, double gap = 28, Widget? above}) {
  final st = font == 'grotesk' ? SplashFonts.wordGrotesk(c.ink, size: size) : SplashFonts.word(c.ink, size: size);
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      art,
      ?above,
      SizedBox(height: above != null ? 18 : gap),
      Part('$pre-word', child: Line(c.a.brand, st)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// gam-d.js `nameIn`: the name blurs in, the tagline rises 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 340), _fadeUp('$pre-tag', d + 80, 280, 6)];

Widget _circle(Color color) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle));

// A playing card: back (accent panel in an ink border) and a face.
const double _cw = 76, _ch = 106;

/// gam-d.js `cardBack`: ink, radius 9, padding 5, a soft shadow; inside, the
/// accent panel (radius 5) with an inset 2 px ring of ink 45 % over accent.
Widget _cardBack(SplashCtx c) => DecoratedBox(
      decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(9), boxShadow: [cssShadow(0, 3, 10, _cardShadow)]),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Stack(fit: StackFit.expand, children: [
          DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(5))),
          InsetShadow(color: cmix(c.ink, .45, c.accent), spread: 2, radius: 5),
        ]),
      ),
    );

/// gam-d.js `cardFace`: ink, radius 9, the soft shadow plus an inset 1.5 px
/// ring of bg 18 % over ink; [inner] centred.
Widget _cardFace(SplashCtx c, Widget inner) => DecoratedBox(
      decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(9), boxShadow: [cssShadow(0, 3, 10, _cardShadow)]),
      child: Stack(fit: StackFit.expand, children: [
        InsetShadow(color: cmix(c.bg, .18, c.ink), spread: 1.5, radius: 9),
        Center(child: inner),
      ]),
    );

/// gam-d.js `flip`: a flip faked in 2D — the back narrows to an edge, then
/// the face widens.
List<Tk> _flip(String back, String face, num d) => [
      Tk(back, const [Kf(t: Tf(sx: 1)), Kf(t: Tf(sx: 0))], dur: 110, ease: Ease.inOut, delay: d),
      Tk(face, const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 160, ease: Ease.out, delay: d + 110),
    ];

// ---- Hex Claim: the tiles (fixed, as the HTML builds them) -------------------

const double _hexS = 24, _hexCx = 105, _hexCy = 98;
final double _hexW = math.sqrt(3) * _hexS;
final double _hexTw = _hexW - 3, _hexTh = 2 * _hexS - 3.4;

/// One tile: its centre offset (x, y), its ring, and the `data-x` / `data-y`
/// the intro reads (toFixed(1)).
typedef _Hex = ({double x, double y, int ring, double dx, double dy});

final List<_Hex> _hexTiles = () {
  final tiles = <({double x, double y, int ring, double ang})>[];
  for (var q = -2; q <= 2; q++) {
    for (var r = -2; r <= 2; r++) {
      final ring = math.max(q.abs(), math.max(r.abs(), (q + r).abs()));
      if (ring > 2) continue;
      final x = _hexW * (q + r / 2), y = 1.5 * _hexS * r;
      tiles.add((x: x, y: y, ring: ring, ang: math.atan2(y, x)));
    }
  }
  // Fixed order inside each ring: clockwise from the top (a stable sort).
  double key(double a) => (a + math.pi * 2.5) % (math.pi * 2);
  final idx = List.generate(tiles.length, (i) => i);
  idx.sort((a, b) {
    final ta = tiles[a], tb = tiles[b];
    final d = ta.ring - tb.ring != 0 ? (ta.ring - tb.ring).toDouble() : key(ta.ang) - key(tb.ang);
    return d != 0 ? d.sign.toInt() : a - b;
  });
  return [for (final i in idx) (x: tiles[i].x, y: tiles[i].y, ring: tiles[i].ring, dx: toFixed(tiles[i].x, 1), dy: toFixed(tiles[i].y, 1))];
}();

final _hexClip = ClipPoly.pct(const [(.5, 0), (1, .25), (1, .75), (.5, 1), (0, .75), (0, .25)]);

// ---- Map Path: the dotted route (fixed, as the HTML samples it) --------------

const _mpN = [(24.0, 132.0), (98.0, 62.0), (176.0, 116.0), (244.0, 40.0)];
const _mpC = [(36.0, 70.0), (150.0, 44.0), (236.0, 128.0)];

/// The dots (cx, cy toFixed(1); f = where along the route, toFixed(3)) and
/// where the first three nodes sit along it.
final ({List<(double, double, double)> dots, List<double> nodeAt}) _mp = () {
  // Sample the three curves by length, one dot every 11 px.
  final pts = <(double, double)>[];
  for (var s = 0; s < 3; s++) {
    final a = _mpN[s], b = _mpN[s + 1], k = _mpC[s];
    for (var i = 0; i <= 200; i++) {
      final t = i / 200, u = 1 - t;
      pts.add((u * u * a.$1 + 2 * u * t * k.$1 + t * t * b.$1, u * u * a.$2 + 2 * u * t * k.$2 + t * t * b.$2));
    }
  }
  double hyp(double x, double y) => math.sqrt(x * x + y * y);
  var len = 0.0;
  final acc = <double>[0];
  for (var i = 1; i < pts.length; i++) {
    len += hyp(pts[i].$1 - pts[i - 1].$1, pts[i].$2 - pts[i - 1].$2);
    acc.add(len);
  }
  // No dot under a node (the last, larger node keeps a wider berth).
  bool clear((double, double) p) {
    for (var i = 0; i < _mpN.length; i++) {
      if (hyp(p.$1 - _mpN[i].$1, p.$2 - _mpN[i].$2) < (i == 3 ? 32 : 13)) return false;
    }
    return true;
  }

  final dots = <(double, double, double)>[];
  var j = 0;
  for (var l = 6.0; l < len; l += 11) {
    while (acc[j] < l) {
      j++;
    }
    final p = pts[j];
    if (clear(p)) dots.add((toFixed(p.$1, 1), toFixed(p.$2, 1), toFixed(l / len, 3)));
  }
  final nodeAt = [
    for (var n = 0; n < 3; n++)
      () {
        final nx = _mpN[n].$1, ny = _mpN[n].$2;
        var best = 0;
        for (var i = 0; i < pts.length; i++) {
          if (hyp(pts[i].$1 - nx, pts[i].$2 - ny) < hyp(pts[best].$1 - nx, pts[best].$2 - ny)) best = i;
        }
        return toFixed(acc[best] / len, 3);
      }(),
  ];
  return (dots: dots, nodeAt: nodeAt);
}();

// ---- Shield Forge paths ------------------------------------------------------

const _shieldD = 'M75 4 144 26V82C144 128 114 158 75 172 36 158 6 128 6 82V26Z';
const _shieldInnerD = 'M75 22 128 39V82C128 118 106 142 75 154 44 142 22 118 22 82V39Z';
const _shieldClipD = 'M79 4 151 27V86C151 134 120 166 79 181 38 166 5 134 5 86V27Z';

final List<SplashDef> gamesD = [
  // ===================== BOARD & CARD =========================================

  // 1 — Solitaire Fan ----------------------------------------------------------
  SplashDef(
    id: 'gam-solitaire-fan',
    cat: 'games',
    sub: 'board',
    name: 'Solitaire Fan',
    line: 'A deck of cards fans out into an arc, gathers back into one stack, and the top card turns over to show the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Quietdeck', 'tagline': 'Patience, one card at a time', 'mark': 'monogram', 'bg': '#1d3a2c', 'ink': '#f4eedc', 'accent': '#a9483b', 'homeBg': '#f6f2e6', 'homeInk': '#1d3a2c'},
    build: (c) {
      const n = 7;
      final art = SizedBox(
        width: 200,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < n; i++)
            Positioned(
              left: (200 - _cw) / 2,
              top: 46,
              width: _cw,
              height: _ch,
              // transform-origin: 50% 150%.
              child: Part('sf-card$i',
                  origin: const Alignment(0, 2),
                  child: i == n - 1
                      ? Stack(fit: StackFit.expand, children: [
                          Part('sf-topback', child: _cardBack(c)),
                          Part('sf-face', child: _cardFace(c, c.mark(size: 48, color: c.bg))),
                        ])
                      : _cardBack(c)),
            ),
        ]),
      );
      return _col(c, art, pre: 'sf', gap: 20);
    },
    intro: (c) {
      const angles = [-48.0, -32.0, -16.0, 0.0, 16.0, 32.0, 48.0];
      return [
        for (var i = 0; i < angles.length; i++) _fadeIn('sf-card$i', 0, 160),
        // Fan open, a short hold, then gather back: the last card (on top)
        // swings the furthest and ends square over the stack.
        for (var i = 0; i < angles.length; i++)
          Tk('sf-card$i', [
            const Kf(t: Tf(rot: 0), off: 0, ease: Ease.out),
            Kf(t: Tf(rot: angles[i]), off: .46),
            Kf(t: Tf(rot: angles[i]), off: .54, ease: Ease.inOut),
            const Kf(t: Tf(rot: 0), off: 1),
          ], dur: 600, ease: Ease.linear, delay: 40 + i * 8),
        ..._flip('sf-topback', 'sf-face', 660),
        ..._nameIn('sf', 600),
      ];
    },
  ),

  // 2 — Deal Out ---------------------------------------------------------------
  SplashDef(
    id: 'gam-deal-out',
    cat: 'games',
    sub: 'board',
    name: 'Deal Out',
    line: 'Three cards are dealt in from the top, land side by side and flip face-up; the middle one shows the brand mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Parlour', 'tagline': 'Card games for quiet evenings', 'mark': 'star', 'bg': '#2b2118', 'ink': '#f5ecd9', 'accent': '#2f6b5a', 'homeBg': '#f7f1e4', 'homeInk': '#2b2118'},
    build: (c) {
      final art = SizedBox(
        width: 264,
        height: 122,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++)
            Positioned(
              left: (264 - _cw) / 2,
              top: 8,
              width: _cw,
              height: _ch,
              child: Part('do-card$i',
                  child: Stack(fit: StackFit.expand, children: [
                    Part('do-back$i', child: _cardBack(c)),
                    Part('do-face$i', child: _cardFace(c, i == 1 ? c.mark(size: 46, color: c.bg) : c.mark(size: 24, color: c.accent))),
                  ])),
            ),
        ]),
      );
      return _col(c, art, pre: 'do', gap: 30);
    },
    intro: (c) {
      const spots = [(-88.0, -5.0), (0.0, 0.0), (88.0, 5.0)];
      return [
        for (var i = 0; i < 3; i++)
          Tk('do-card$i', [
            const Kf(o: 0, t: Tf(x: 0, y: -380, rot: -24), off: 0),
            const Kf(o: 1, t: Tf(x: 0, y: -300, rot: -18), off: .15),
            Kf(o: 1, t: Tf(x: spots[i].$1, y: 0, rot: spots[i].$2), off: 1),
          ], dur: 420, ease: Ease.out, delay: i * 90),
        for (var i = 0; i < 3; i++) ..._flip('do-back$i', 'do-face$i', 400 + i * 80),
        ..._nameIn('do', 630),
      ];
    },
  ),

  // 3 — Die Roll ---------------------------------------------------------------
  SplashDef(
    id: 'gam-die-roll',
    cat: 'games',
    sub: 'board',
    name: 'Die Roll',
    line: 'One die tumbles in from the left, bounces twice and lands showing the logo on its top face.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Pipwell', 'tagline': 'Board games with family', 'mark': 'monogram', 'bg': '#f1ead9', 'ink': '#2a2320', 'accent': '#b9502f', 'homeBg': '#fbf8f1', 'homeInk': '#2a2320'},
    build: (c) {
      Widget pip(double x, double y) => Positioned(left: x - 7, top: y - 7, width: 14, height: 14, child: _circle(c.bg));
      Widget face(List<Widget> inner) => DecoratedBox(
            decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(20)),
            child: Stack(fit: StackFit.expand, children: inner),
          );
      const five = [(24.0, 24.0), (68.0, 24.0), (46.0, 46.0), (24.0, 68.0), (68.0, 68.0)];
      const two = [(26.0, 66.0), (66.0, 26.0)];
      final art = SizedBox(
        width: 200,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          // Its opacity (.16) comes from its track.
          Positioned(
            left: 58,
            top: 110,
            width: 84,
            height: 14,
            child: Part('dr-shadow', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: const BorderRadius.all(Radius.elliptical(42, 7))))),
          ),
          Positioned(
            left: 54,
            top: 10,
            width: 92,
            height: 92,
            child: Part('dr-die',
                child: Part('dr-squash',
                    origin: Alignment.bottomCenter,
                    child: Stack(fit: StackFit.expand, children: [
                      Part('dr-f5', child: face([for (final p in five) pip(p.$1, p.$2)])),
                      Part('dr-f2', child: face([for (final p in two) pip(p.$1, p.$2)])),
                      Part('dr-fl', child: face([Center(child: c.mark(size: 56, color: c.bg))])),
                    ]))),
          ),
        ]),
      );
      return _col(c, art, pre: 'dr', font: 'grotesk', gap: 14);
    },
    intro: (c) {
      const t = 640;
      // Which face is up: a hard swap at fixed points of the tumble.
      Tk faceTrack(String part, double from, double to) => Tk(part, [
            Kf(o: from == 0 ? 1 : 0, off: 0),
            if (from > 0) ...[Kf(o: 0, off: from - .01), Kf(o: 1, off: from)],
            if (to < 1) ...[Kf(o: 1, off: to), Kf(o: 0, off: to + .01)],
            Kf(o: to < 1 ? 0 : 1, off: 1),
          ], dur: t, ease: Ease.linear);
      return [
        _fadeIn('dr-die', 0, 120),
        Tk('dr-die', const [
          Kf(t: Tf(x: -150, y: -70, rot: -220), off: 0, ease: Ease.inOut),
          Kf(t: Tf(x: -60, y: 0, rot: -100), off: .4, ease: Ease.out),
          Kf(t: Tf(x: -30, y: -26, rot: -46), off: .6, ease: Ease.inOut),
          Kf(t: Tf(x: -10, y: 0, rot: -12), off: .8, ease: Ease.out),
          Kf(t: Tf(x: 0, y: 0, rot: 0), off: 1),
        ], dur: t, ease: Ease.linear),
        faceTrack('dr-f5', 0, .4),
        faceTrack('dr-f2', .4, .78),
        faceTrack('dr-fl', .78, 1),
        Tk('dr-squash', const [Kf(t: Tf(sx: 1, sy: 1)), Kf(t: Tf(sx: 1.06, sy: .94), off: .35), Kf(t: Tf(sx: 1, sy: 1))], dur: 260, ease: Ease.out, delay: t - 30),
        Tk('dr-shadow', const [Kf(o: 0, t: Tf(sx: .5)), Kf(o: .16, t: Tf(sx: 1))], dur: t, ease: Ease.out),
        ..._nameIn('dr', 600),
      ];
    },
  ),

  // 4 — Checker Crown ----------------------------------------------------------
  SplashDef(
    id: 'gam-checker-crown',
    cat: 'games',
    sub: 'board',
    name: 'Checker Crown',
    line: 'A checker jumps over another piece, a second checker stacks on it to make a king, and the crown on top is the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Kingrow', 'tagline': 'Checkers with friends', 'mark': 'star', 'bg': '#2a1d16', 'ink': '#f2e6cf', 'accent': '#c4442f', 'homeBg': '#f8f2e6', 'homeInk': '#2a1d16'},
    build: (c) {
      const q = 40.0;
      // A piece: a disc with a hard 4 px drop under it and an inset 4 px ring.
      Widget piece(Color col, [Widget? inner]) => SizedBox(
            width: 32,
            height: 32,
            child: DecoratedBox(
              decoration: BoxDecoration(color: col, shape: BoxShape.circle, boxShadow: [BoxShadow(offset: const Offset(0, 4), color: cmix(col, .62, _black))]),
              child: Stack(fit: StackFit.expand, children: [
                InsetShadow(color: cmix(col, .78, _black), spread: 4, oval: true),
                if (inner != null) Center(child: inner),
              ]),
            ),
          );
      final art = SizedBox(
        width: 160,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 0,
            width: 160,
            height: 160,
            child: Part('cc-board',
                child: DecoratedBox(
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), boxShadow: [BoxShadow(spreadRadius: 5, color: cmix(c.ink, .28, c.bg))]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Stack(children: [
                      for (var i = 0; i < 16; i++)
                        Positioned(
                          left: (i % 4) * q,
                          top: (i ~/ 4) * q,
                          width: q,
                          height: q,
                          child: ColoredBox(color: (i % 4 + i ~/ 4).isOdd ? cmix(c.ink, .16, c.bg) : cmix(c.ink, .46, c.bg)),
                        ),
                    ]),
                  ),
                )),
          ),
          Positioned(left: 1 * q + 4, top: 2 * q + 2, child: Part('cc-foe', child: piece(c.ink))),
          Positioned(left: 0 * q + 4, top: 3 * q + 2, child: Part('cc-me', child: piece(c.accent))),
          Positioned(left: 2 * q + 4, top: 1 * q - 4, child: Part('cc-king', child: piece(c.accent, Part('cc-crown', child: c.mark(size: 20, color: c.ink))))),
        ]),
      );
      return _col(c, art, pre: 'cc', gap: 30);
    },
    intro: (c) => [
      Tk('cc-board', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out),
      _fadeIn('cc-me', 70, 200),
      // The jump: up and over in an arc (bigger at the top), down two squares on.
      Tk('cc-me', const [
        Kf(t: Tf(x: 0, y: 0, s: 1), off: 0, ease: Ease.inOut),
        Kf(t: Tf(x: 40, y: -40, s: 1.28), off: .5, ease: Ease.inOut),
        Kf(t: Tf(x: 80, y: -80, s: 1), off: 1),
      ], dur: 360, ease: Ease.linear, delay: 200),
      // The jumped piece: in, then taken (one opacity track).
      Tk('cc-foe', const [
        Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: .28),
        Kf(o: 1, t: Tf(s: 1), off: .62, ease: Ease.out),
        Kf(o: 0, t: Tf(s: .7), off: 1),
      ], dur: 600, ease: Ease.linear, delay: 70),
      // Kinged: a second checker drops onto it, the crown (logo) shows.
      Tk('cc-king', const [Kf(o: 0, t: Tf(y: -60)), Kf(o: 1, t: Tf(y: 0))], dur: 300, ease: Ease.out, delay: 540),
      Tk('cc-crown', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: 700),
      ..._nameIn('cc', 620),
    ],
  ),

  // 5 — Board Unfold -----------------------------------------------------------
  SplashDef(
    id: 'gam-board-unfold',
    cat: 'games',
    sub: 'board',
    name: 'Board Unfold',
    line: 'A folded game board opens like a book, its squares tile in corner to corner, and the name prints on a plate at the board\'s edge.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Oakboard', 'tagline': 'Chess, slow and classic', 'mark': 'monogram', 'bg': '#1f1915', 'ink': '#f6ecd6', 'accent': '#7a4f2c', 'homeBg': '#f8f3ea', 'homeInk': '#1f1915'},
    build: (c) {
      const q = 36.0, cols = 6, rows = 4;
      Widget half(bool left) {
        const r10 = Radius.circular(10);
        final r = left ? const BorderRadius.only(topLeft: r10, bottomLeft: r10) : const BorderRadius.only(topRight: r10, bottomRight: r10);
        return Positioned(
          left: left ? 0 : null,
          right: left ? null : 0,
          top: 0,
          width: 120,
          height: 236,
          // transform-origin: 100% 50% (left) / 0 50% (right): the spine.
          child: Part(left ? 'bu-l' : 'bu-r',
              origin: left ? Alignment.centerRight : Alignment.centerLeft,
              child: Stack(fit: StackFit.expand, children: [
                DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: r)),
                InsetShadow(x: left ? -1 : 1, color: cmix(c.bg, .4, c.accent), radii: r),
              ])),
        );
      }

      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 240,
            height: 236,
            child: Stack(clipBehavior: Clip.none, children: [
              half(true),
              half(false),
              for (var i = 0; i < cols * rows; i++)
                Positioned(
                  left: 12 + (i % cols) * q,
                  top: 12 + (i ~/ cols) * q,
                  width: q,
                  height: q,
                  child: Part('bu-sq$i', child: ColoredBox(color: (i % cols + i ~/ cols).isOdd ? cmix(c.ink, .14, c.accent) : cmix(c.ink, .78, c.accent))),
                ),
              Positioned(
                left: 0,
                right: 0,
                top: 160,
                height: 76,
                // data-fit-box (12 px padding a side): the plate and its name
                // keep inside the board, the name in 240 − 24 − 28 px.
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: Part('bu-print',
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 5),
                          decoration: BoxDecoration(color: cmix(c.bg, .38, c.accent), borderRadius: BorderRadius.circular(7)),
                          child: Part('bu-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 34))),
                        )),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Part('bu-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _fadeIn('bu-l', 0, 160),
      // The right half lies folded over the left and opens on its spine.
      Tk('bu-r', const [Kf(o: 0, off: 0), Kf(o: 1, off: .25), Kf(o: 1, off: 1)], dur: 400, ease: Ease.out),
      Tk('bu-r', const [Kf(t: Tf(persp: 700, rotY: -178)), Kf(t: Tf(persp: 700, rotY: 0))], dur: 420, ease: Ease.inOut, delay: 40),
      // Squares tile in along the diagonals, corner to corner.
      for (var i = 0; i < 24; i++) Tk('bu-sq$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: 380 + (i % 6 + i ~/ 6) * 25),
      // The name prints left to right on the board's edge.
      Tk('bu-print', const [Kf(clip: ClipInset(Len(-8), Len.pct(1), Len(-8), Len(-8))), Kf(clip: ClipInset(Len(-8), Len(-8), Len(-8), Len(-8)))], dur: 360, ease: Ease.inOut, delay: 580),
      Tk('bu-word', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 580),
      _fadeUp('bu-tag', 680, 280, 6),
    ],
  ),

  // ===================== STRATEGY =============================================

  // 6 — Hex Claim --------------------------------------------------------------
  SplashDef(
    id: 'gam-hex-claim',
    cat: 'games',
    sub: 'strategy',
    name: 'Hex Claim',
    line: 'Hex tiles spread out ring by ring from a capital in the centre, and the logo sits on the capital.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hexhold', 'tagline': 'Claim the map, tile by tile', 'mark': 'monogram', 'bg': '#0f2420', 'ink': '#eaf5ee', 'accent': '#e9a23b', 'homeBg': '#f2f7f4', 'homeInk': '#0f2420'},
    build: (c) {
      final tw = _hexTw, th = _hexTh;
      // Positions and sizes as the HTML writes them (toFixed(1)).
      final w = toFixed(tw, 1), h = toFixed(th, 1);
      final ring = Path()..addPolygon([Offset(tw / 2, 0), Offset(tw, th / 4), Offset(tw, th * .75), Offset(tw / 2, th), Offset(0, th * .75), Offset(0, th / 4)], true);
      final art = SizedBox(
        width: 210,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < _hexTiles.length; i++)
            Positioned(
              left: toFixed(_hexCx + _hexTiles[i].x - tw / 2, 1),
              top: toFixed(_hexCy + _hexTiles[i].y - th / 2, 1),
              width: w,
              height: h,
              child: Part('hx-t$i',
                  child: ShapeClip(_hexClip,
                      child: ColoredBox(
                        color: switch (_hexTiles[i].ring) { 0 => c.accent, 1 => cmix(c.ink, .24, c.bg), _ => cmix(c.ink, .12, c.bg) },
                        child: _hexTiles[i].ring == 0 ? Center(child: c.mark(size: 28, color: c.bg)) : const SizedBox.expand(),
                      ))),
            ),
          Positioned(
            left: toFixed(_hexCx - tw / 2, 1),
            top: toFixed(_hexCy - th / 2, 1),
            width: w,
            height: h,
            child: Part('hx-claim',
                child: SvgPaint(viewBox: Rect.fromLTWH(0, 0, tw, th), shapes: [SvgShape.fromPath(ring, stroke: c.accent, width: 2, join: StrokeJoin.round, cap: StrokeCap.butt)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'hx', font: 'grotesk', gap: 24);
    },
    intro: (c) {
      var n1 = 0, n2 = 0;
      return [
        Tk('hx-t0', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out),
        // Ring 1, then ring 2 (document order), each from a little inward.
        for (var i = 1; i < _hexTiles.length; i++)
          () {
            final t = _hexTiles[i];
            final d = t.ring == 2 ? 300 + (n2++) * 14 : 110 + (n1++) * 22;
            return Tk('hx-t$i', [Kf(o: 0, t: Tf(x: -t.dx * .45, y: -t.dy * .45, s: .85)), const Kf(o: 1, t: Tf(x: 0, y: 0, s: 1))], dur: 340, ease: Ease.out, delay: d);
          }(),
        // The capital is claimed: one ring leaves it, once.
        Tk('hx-claim', const [
          Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(o: .7, t: Tf(s: 1.25), off: .3, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1.9), off: 1),
        ], dur: 420, ease: Ease.linear, delay: 540),
        ..._nameIn('hx', 600),
      ];
    },
  ),

  // 7 — Fog Lift ---------------------------------------------------------------
  SplashDef(
    id: 'gam-fog-lift',
    cat: 'games',
    sub: 'strategy',
    name: 'Fog Lift',
    line: 'A soft fog hangs over the screen and clears outward from the centre, revealing a ridge of hills with a keep, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mistvale', 'tagline': 'Scout, settle, hold the valley', 'mark': 'shield', 'bg': '#14201f', 'ink': '#eef3ec', 'accent': '#c9a35a', 'homeBg': '#f3f6f1', 'homeInk': '#14201f'},
    build: (c) {
      final terrain = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 320, 150), width: 320, height: 150, shapes: [
        SvgShape.path('M0 112 46 72 78 92 124 46 168 86 204 62 252 98 290 74 320 92V150H0Z', fill: cmix(c.ink, .14, c.bg)),
        SvgShape.path('M150 64h8v-8h6v8h6v-8h6v8h8v-8h6v40h-40z', fill: c.accent),
        SvgShape.path('M0 132 58 104 108 120 160 84 214 116 262 100 320 122V150H0Z', fill: cmix(c.ink, .26, c.bg)),
        SvgShape.path('M0 150 70 134 140 142 210 128 270 138 320 132V150Z', fill: cmix(c.ink, .38, c.bg)),
      ]);
      return Stack(fit: StackFit.expand, children: [
        Positioned.fill(
            child: Part('fl-sky', child: RadialGlow(colors: [cmix(c.accent, .16, c.bg), c.bg], stops: const [0, 1], at: const Offset(.5, .42), size: const Size(.7, .4)))),
        Positioned.fill(
            child: Part('fl-fog',
                child: RadialGlow(colors: [cmix(c.ink, .2, c.bg), cmix(c.ink, .08, c.bg), c.bg], stops: const [0, .6, 1], at: const Offset(.5, .44), size: const Size(.8, .55)))),
        _col(c, SizedBox(width: 320, height: 150, child: Part('fl-art', child: terrain)), pre: 'fl', size: 48, gap: 26),
      ]);
    },
    intro: (c) => [
      // The fog: in quickly, then thins away as the view opens.
      Tk('fl-fog', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .2),
        Kf(o: 1, off: .32, ease: Ease.inOut),
        Kf(o: 0, off: 1),
      ], dur: 820, ease: Ease.linear),
      // The clearing: a circle opening from the centre over the soft sky and
      // the land (no mask; a slight blur keeps the edge soft).
      Tk('fl-sky', const [Kf(clip: ClipCircle(Len(0), cy: Len.pct(.44))), Kf(clip: ClipCircle(Len(620), cy: Len.pct(.44)))], dur: 680, ease: Ease.inOut, delay: 120),
      _fadeIn('fl-sky', 120, 240),
      Tk('fl-art', const [
        Kf(clip: ClipCircle(Len.pct(0), cy: Len.pct(.6)), o: .3, blur: 5),
        Kf(clip: ClipCircle(Len.pct(.8), cy: Len.pct(.6)), o: 1, blur: 0),
      ], dur: 600, ease: Ease.inOut, delay: 140),
      ..._nameIn('fl', 560),
    ],
  ),

  // 8 — Banner Plant -----------------------------------------------------------
  SplashDef(
    id: 'gam-banner-plant',
    cat: 'games',
    sub: 'strategy',
    name: 'Banner Plant',
    line: 'A banner on its pole drops in and plants in the ground with a small puff of dust, then unrolls to show the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Banneret', 'tagline': 'Raise your colours', 'mark': 'shield', 'bg': '#102423', 'ink': '#eef4ee', 'accent': '#d9963a', 'homeBg': '#f2f6f2', 'homeInk': '#102423'},
    build: (c) {
      const puffs = [-34.0, -14.0, 14.0, 34.0];
      final pole = cmix(c.ink, .7, c.bg);
      return Center(
        child: SizedBox(
          width: 260,
          height: 276,
          child: Stack(clipBehavior: Clip.none, children: [
            // Its inline opacity (.28) is replaced by its fade-in (0 → 1), as
            // in the HTML: the ground ends at full ink.
            Positioned(
                left: 60,
                top: 268,
                width: 140,
                height: 3,
                child: Part('bp-ground', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(2))))),
            for (var i = 0; i < puffs.length; i++)
              Positioned(left: 130 + puffs[i] - 8, top: 254, width: 16, height: 16, child: Part('bp-puff$i', child: _circle(cmix(c.ink, .4, c.bg)))),
            Positioned.fill(
              child: Part('bp-flag',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: 126, top: 10, width: 8, height: 260, child: DecoratedBox(decoration: BoxDecoration(color: pole, borderRadius: BorderRadius.circular(3)))),
                    Positioned(left: 122, top: 0, width: 16, height: 16, child: _circle(c.accent)),
                    Positioned(left: 8, top: 18, width: 244, height: 8, child: DecoratedBox(decoration: BoxDecoration(color: pole, borderRadius: BorderRadius.circular(4)))),
                    Positioned(
                      left: 15,
                      top: 24,
                      width: 230,
                      height: 150,
                      child: Part('bp-cloth',
                          child: Stack(clipBehavior: Clip.none, children: [
                            Positioned.fill(child: ShapeClip(ClipPoly.pct(const [(0, 0), (1, 0), (1, 1), (.5, .86), (0, 1)]), child: ColoredBox(color: c.accent))),
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 28,
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Part('bp-word', child: Line(c.a.brand, SplashFonts.word(c.bg, size: 38))),
                                const SizedBox(height: 10),
                                Part('bp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.bg, weight: FontWeight.w500))),
                              ]),
                            ),
                          ])),
                    ),
                  ])),
            ),
          ]),
        ),
      );
    },
    intro: (c) {
      const dxs = [-22.0, -10.0, 10.0, 22.0];
      return [
        // The drop, with a small sink as the pole bites into the ground.
        Tk('bp-flag', const [
          Kf(o: 0, t: Tf(y: -440), off: 0),
          Kf(o: 1, t: Tf(y: -360), off: .1),
          Kf(o: 1, t: Tf(y: 5), off: .78, ease: Ease.out),
          Kf(o: 1, t: Tf(y: 0), off: 1),
        ], dur: 420, ease: Ease.out),
        _fadeIn('bp-ground', 60, 260),
        for (var i = 0; i < dxs.length; i++)
          Tk('bp-puff$i', [
            const Kf(o: 0, t: Tf(x: 0, y: 0, s: .5), off: 0, ease: Ease.out),
            Kf(o: .55, t: Tf(x: dxs[i] * .4, y: -4, s: .9), off: .3, ease: Ease.out),
            Kf(o: 0, t: Tf(x: dxs[i], y: -12, s: 1.4), off: 1),
          ], dur: 440, ease: Ease.linear, delay: 320),
        // The cloth unrolls down from the crossbar; the name follows.
        Tk('bp-cloth', [const Kf(clip: ClipInset(Len(0), Len(0), Len.pct(1), Len(0))), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 380, ease: Ease.out, delay: 400),
        _fadeUp('bp-word', 600, 320, 6),
        _fadeIn('bp-tag', 690, 260),
      ];
    },
  ),

  // 9 — Shield Forge -----------------------------------------------------------
  SplashDef(
    id: 'gam-shield-forge',
    cat: 'games',
    sub: 'strategy',
    name: 'Shield Forge',
    line: 'Two halves of a shield slide together, one soft shine sweeps across its rim, and the crest in the middle is the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ironward', 'tagline': 'Defend the realm', 'mark': 'monogram', 'bg': '#151a24', 'ink': '#eef0f5', 'accent': '#c9a45c', 'homeBg': '#f4f5f8', 'homeInk': '#151a24'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 150, 176);
      // The outer path: round joins, SVG's butt caps; the inner one: SVG's
      // own butt / miter.
      final shield = SvgPaint(viewBox: vb, width: 150, height: 176, shapes: [
        SvgShape.path(_shieldD, fill: cmix(c.ink, .14, c.bg), stroke: c.accent, width: 7, cap: StrokeCap.butt, join: StrokeJoin.round),
        SvgShape.path(_shieldInnerD, stroke: c.accent, width: 2, opacity: .35, cap: StrokeCap.butt, join: StrokeJoin.miter),
      ]);
      final shine = cmix(c.ink, .4, transparent);
      final art = SizedBox(
        width: 150,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('sf2-l', child: ShapeClip(const ClipInset(Len(-6), Len.pct(.5), Len(-6), Len(-6)), child: shield))),
          Positioned.fill(child: Part('sf2-r', child: ShapeClip(const ClipInset(Len(-6), Len(-6), Len(-6), Len.pct(.5)), child: shield))),
          Positioned(
            left: -4,
            top: -4,
            right: -4,
            bottom: -4,
            child: ClipRect(
              child: ShapeClip(ClipSvg(svgPath(_shieldClipD)),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: 0,
                      top: -30,
                      width: 44,
                      height: 240,
                      // transparent → ink 40 % → transparent (premultiplied:
                      // the clear ends keep the ink's hue).
                      child: Part('sf2-shine',
                          child: DecoratedBox(
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: [shine.withValues(alpha: 0), shine, shine.withValues(alpha: 0)])))),
                    ),
                  ])),
            ),
          ),
          Positioned(left: 43, top: 52, child: Part('sf2-crest', child: c.mark(size: 64, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sf2', size: 46, gap: 28);
    },
    intro: (c) {
      List<Tk> slide(String part, double x) => [
            Tk(part, [Kf(t: Tf(x: x)), const Kf(t: Tf(x: 0))], dur: 440, ease: Ease.out),
            _fadeIn(part, 0, 150),
          ];
      return [
        ...slide('sf2-l', -70),
        ...slide('sf2-r', 70),
        // One shine across the joined shield (low, no flash).
        Tk('sf2-shine', const [
          Kf(o: 0, t: Tf(x: -80, rot: 18), off: 0),
          Kf(o: 1, t: Tf(x: -50, rot: 18), off: .15),
          Kf(o: 1, t: Tf(x: 150, rot: 18), off: .85),
          Kf(o: 0, t: Tf(x: 180, rot: 18), off: 1),
        ], dur: 480, ease: Ease.inOut, delay: 420),
        Tk('sf2-crest', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 460),
        ..._nameIn('sf2', 600),
      ];
    },
  ),

  // 10 — Map Path --------------------------------------------------------------
  SplashDef(
    id: 'gam-map-path',
    cat: 'games',
    sub: 'strategy',
    name: 'Map Path',
    line: 'A dotted path walks from node to node across a campaign map; the last node pops into the logo, with the season above the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {
      'brand': 'Wayfront',
      'tagline': 'March the long campaign',
      'mark': 'shield',
      'sale': 'Season 4',
      'bg': '#0f1f2b',
      'ink': '#eef3f6',
      'accent': '#f0a646',
      'homeBg': '#f2f5f8',
      'homeInk': '#0f1f2b'
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 268, 164);
      final dot = c.ink.withValues(alpha: c.ink.a * .6);
      final art = SizedBox(
        width: 268,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          // Contours: round caps, SVG's miter joins.
          Positioned.fill(
              child: Part('mp-map',
                  child: SvgPaint(viewBox: vb, shapes: [
                    SvgShape.path('M10 40C60 20 110 30 150 14M120 160C160 140 210 150 262 132M0 92C40 84 60 100 72 120',
                        stroke: c.ink, width: 1.5, opacity: .1, cap: StrokeCap.round, join: StrokeJoin.miter),
                  ]))),
          // The dots (r 2.6, fill-opacity .6), one element each.
          for (var i = 0; i < _mp.dots.length; i++)
            Positioned(left: _mp.dots[i].$1 - 2.6, top: _mp.dots[i].$2 - 2.6, width: 5.2, height: 5.2, child: Part('mp-dot$i', child: _circle(dot))),
          for (var i = 0; i < 3; i++)
            Positioned(
              left: _mpN[i].$1 - 9,
              top: _mpN[i].$2 - 9,
              width: 18,
              height: 18,
              child: Part('mp-node$i',
                  child: Stack(fit: StackFit.expand, children: [
                    _circle(c.bg),
                    InsetShadow(color: i == 0 ? c.accent : c.ink, spread: 4, oval: true),
                  ])),
            ),
          Positioned(
            left: _mpN[3].$1 - 26,
            top: _mpN[3].$2 - 26,
            width: 52,
            height: 52,
            child: Part('mp-cap',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [BoxShadow(spreadRadius: 6, color: cmix(c.accent, .22, c.bg))]),
                  child: Center(child: c.mark(size: 30, color: c.bg)),
                )),
          ),
        ]),
      );
      final above = Padding(
        padding: const EdgeInsets.only(top: 26),
        child: Part('mp-sale', child: Line(c.a.sale ?? '', SplashFonts.sans(size: 13, weight: FontWeight.w600, height: 1, ls: .14, color: c.accent), upper: true)),
      );
      return _col(c, art, pre: 'mp', font: 'grotesk', size: 46, above: above);
    },
    intro: (c) {
      double at(double f) => 100 + f * 420;
      return [
        _fadeIn('mp-map', 0, 300),
        for (var i = 0; i < _mp.dots.length; i++) Tk('mp-dot$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: at(_mp.dots[i].$3)),
        for (var i = 0; i < 3; i++) Tk('mp-node$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 240, ease: Ease.out, delay: i == 0 ? 40 : at(_mp.nodeAt[i]) - 30),
        Moves.scaleIn('mp-cap', 530, from: .7, spring: Spring.soft),
        _fadeUp('mp-sale', 560, 280, 6),
        ..._nameIn('mp', 620),
      ];
    },
  ),
];
