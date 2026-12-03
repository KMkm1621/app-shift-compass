// Finance splashes B (variants/fin-b.js) — payments, neobank, lending.
// Finance trust rules: never a balance, a person's name or a card number; no
// card-network marks; the currency glyph comes from args and is never an
// amount. Cards are drawn as plain, premium shapes.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the fin-b.js helpers) -------------------------------------

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// fin-b.js `fadeUp(c, el, delay, dur = 320, dy = 10)`.
Tk _fadeUp(String p, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(p, delay, dur, dy);

/// fin-b.js `fadeIn(c, el, delay, dur = 300)`.
Tk _fadeIn(String p, num delay, [int dur = 300]) => Moves.fadeIn(p, delay, dur);

/// `.sp-center > .sp-col` with [gap].
Widget _col(double gap, List<Widget> kids) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
      ]),
    );

/// The inner `.sp-col` (gap 10 by default): the name over the tagline.
Widget _words(Widget word, Widget tag, [double gap = 10]) => Column(mainAxisSize: MainAxisSize.min, children: [word, SizedBox(height: gap), tag]);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// `initial(a)`: the brand's first letter.
String _initial(SplashCtx c) {
  final b = c.a.brand.trim();
  return b.isEmpty ? 'S' : b[0].toUpperCase();
}

/// Tap waves: two mirrored arcs of radius r around (cx, cy) (`arcPair`).
String _arcPair(double cx, double cy, double r, [double deg = 34]) {
  final t = deg * math.pi / 180, dx = r * math.cos(t), dy = r * math.sin(t);
  String f(double v) => v.toStringAsFixed(1);
  final rs = r.toStringAsFixed(0);
  return 'M${f(cx + dx)} ${f(cy - dy)}A$rs $rs 0 0 1 ${f(cx + dx)} ${f(cy + dy)}M${f(cx - dx)} ${f(cy - dy)}A$rs $rs 0 0 0 ${f(cx - dx)} ${f(cy + dy)}';
}

/// QR assemble's modules: the same seeded generator as fin-b.js (seed 7), so
/// the same cells are on, with the same scatter offsets and delays.
final List<({int r, int k, int dx, int dy, int rot, int d})> _qrMods = () {
  const n = 9;
  var seed = 7;
  double rnd() {
    seed = (seed * 9301 + 49297) % 233280;
    return seed / 233280;
  }

  bool inFinder(int r, int k) => (r < 4 && k < 4) || (r < 4 && k > 4) || (r > 4 && k < 4);
  bool inCentre(int r, int k) => r >= 3 && r <= 5 && k >= 3 && k <= 5;
  final out = <({int r, int k, int dx, int dy, int rot, int d})>[];
  for (var r = 0; r < n; r++) {
    for (var k = 0; k < n; k++) {
      final on = rnd() < .72;
      if (!on || inFinder(r, k) || inCentre(r, k)) continue;
      final dx = jsRound((rnd() - .5) * 260), dy = jsRound((rnd() - .5) * 300), rot = jsRound((rnd() - .5) * 180), d = jsRound(rnd() * 220);
      out.add((r: r, k: k, dx: dx, dy: dy, rot: rot, d: d));
    }
  }
  return out;
}();

/// Ragged ribbon: the torn polygon (`torn(w, h)`), deterministic.
List<(double, double)> _torn(double w, double h) {
  final top = <(double, double)>[], bot = <(double, double)>[];
  for (var x = 0; x <= w; x += 9) {
    double j(int n) => math.sin(x * .37 + n) * 2.2 + math.sin(x * 1.31 + n * 2) * 1.6;
    top.add((x.toDouble(), toFixed(3.5 + j(1))));
    bot.insert(0, (x.toDouble(), toFixed(h - 3.5 - j(4))));
  }
  return [...top, (w, 4), (w, h - 4), ...bot];
}

final List<SplashDef> financeB = [
  // ===================== PAYMENTS =============================================

  // 1 — Tap waves: the logo lands; contactless arcs pulse out of it three
  // times, staggered, and the name settles under the resting arcs.
  SplashDef(
    id: 'fin-tap-waves',
    cat: 'finance',
    sub: 'payments',
    name: 'Tap waves',
    line: 'The logo lands; contactless arcs pulse out of it three times, staggered, and the name settles under the resting arcs.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tapline', 'tagline': 'Tap, pay, done', 'mark': 'wave', 'bg': '#17165a', 'ink': '#ffffff', 'accent': '#7fe6f5'},
    build: (c) {
      const radii = [70.0, 90.0, 110.0], rest = [.95, .62, .34];
      const vb = Rect.fromLTWH(0, 0, 260, 160);
      Widget arc(int k, double op) => SvgPaint(
            width: 260,
            height: 160,
            viewBox: vb,
            shapes: [SvgShape.path(_arcPair(130, 80, radii[k]), stroke: c.accent, width: 7, opacity: op)],
          );
      return _col(30, [
        SizedBox(
          width: 260,
          height: 160,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 3; i++)
              for (var k = 0; k < 3; k++) Positioned(left: 0, top: 0, child: Part('tw-a$i$k', child: arc(k, 1))),
            for (var k = 0; k < 3; k++) Positioned(left: 0, top: 0, child: Part('tw-r$k', child: arc(k, rest[k]))),
            _at(
                78,
                28,
                104,
                104,
                Part('tw-logo',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                      child: Center(child: c.mark(size: 58, color: c.bg)),
                    ))),
          ]),
        ),
        _words(
          Part('tw-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
          Part('tw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ),
      ]);
    },
    intro: (c) => [
      Tk('tw-logo', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft),
      for (var i = 0; i < 3; i++)
        for (var k = 0; k < 3; k++)
          Tk('tw-a$i$k', const [
            Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1), off: .35, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.14), off: 1),
          ], dur: 340, ease: Ease.linear, delay: 100 + i * 180 + k * 50),
      for (var k = 0; k < 3; k++) _fadeIn('tw-r$k', 620 + k * 50, 240),
      _fadeUp('tw-word', 520, 380),
      _fadeUp('tw-tag', 600, 320, 6),
    ],
  ),

  // 2 — QR assemble: QR-like modules scatter in and lock into a grid; the
  // centre square becomes the logo.
  SplashDef(
    id: 'fin-qr-assemble',
    cat: 'finance',
    sub: 'payments',
    name: 'QR assemble',
    line: 'QR-like modules scatter in and lock into a grid; the centre square becomes the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Quadra', 'tagline': 'Scan to pay, anywhere', 'bg': '#0f131b', 'ink': '#f3f5fa', 'accent': '#5ee3a6'},
    build: (c) {
      const n = 9, p = 20.0, m = 16.0;
      Widget finder(int i, int r, int k) => _at(
          k * p,
          r * p,
          56,
          56,
          Part('qa-f$i',
              child: Container(
                decoration: BoxDecoration(border: Border.all(color: c.ink, width: 6), borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: Container(width: 20, height: 20, decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(6))),
              )));
      return _col(30, [
        SizedBox(
          width: n * p - 4,
          height: n * p - 4,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < _qrMods.length; i++)
              _at(_qrMods[i].k * p, _qrMods[i].r * p, m, m,
                  Part('qa-m$i', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(4))))),
            finder(0, 0, 0),
            finder(1, 0, 6),
            finder(2, 6, 0),
            _at(
                3 * p - 2,
                3 * p - 2,
                60,
                60,
                Part('qa-logo',
                    child: Container(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(16)),
                      alignment: Alignment.center,
                      child: Text(_initial(c), style: SplashFonts.grotesk(size: 32, weight: FontWeight.w700, color: c.bg, height: 1)),
                    ))),
          ]),
        ),
        _words(
          Part('qa-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 44))),
          Part('qa-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Tk('qa-f$i', const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.snappy, delay: 120 + i * 60),
      for (var i = 0; i < _qrMods.length; i++)
        Tk('qa-m$i', [
          Kf(o: 0, t: Tf(x: _qrMods[i].dx.toDouble(), y: _qrMods[i].dy.toDouble(), rot: _qrMods[i].rot.toDouble(), s: .6)),
          const Kf(o: 1, t: Tf()),
        ], dur: 500, ease: Ease.drawer, delay: 30 + _qrMods[i].d),
      Tk('qa-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 560),
      _fadeUp('qa-word', 600, 340),
      _fadeUp('qa-tag', 680, 300, 6),
    ],
  ),

  // 3 — Wallet slot: a plain card slides down into a wallet pocket, the flap
  // folds shut and the logo snaps on top.
  SplashDef(
    id: 'fin-wallet-slot',
    cat: 'finance',
    sub: 'payments',
    name: 'Wallet slot',
    line: 'A plain card slides down into a wallet pocket, the flap folds shut and the logo snaps on top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Foldwell', 'tagline': 'Every card, one wallet', 'mark': 'monogram', 'bg': '#f4ece0', 'ink': '#251a12', 'accent': '#b4532c'},
    build: (c) {
      final deep = cmix(c.accent, .62, _black), flap = cmix(c.accent, .88, _white);
      return _col(30, [
        // The wallet's `perspective: 600px` (origin its centre) for the flap.
        Perspective(
          depth: 600,
          child: SizedBox(
            width: 208,
            height: 156,
            child: Stack(clipBehavior: Clip.none, children: [
              _at(
                  24,
                  152,
                  160,
                  16,
                  Part('ws-shadow',
                      child: DecoratedBox(
                          decoration: BoxDecoration(color: cmix(c.ink, .12, transparent), borderRadius: const BorderRadius.all(Radius.elliptical(80, 8)))))),
              _at(0, 20, 208, 136, Part('ws-back', child: DecoratedBox(decoration: BoxDecoration(color: deep, borderRadius: BorderRadius.circular(24))))),
              _at(
                  20,
                  32,
                  168,
                  106,
                  Part('ws-card',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ColoredBox(
                          color: c.ink,
                          child: Stack(children: [
                            _at(16, 18, 30, 22,
                                DecoratedBox(decoration: BoxDecoration(color: cmix(c.bg, .7, c.accent), borderRadius: BorderRadius.circular(5)))),
                            Positioned(left: 0, right: 0, top: 56, height: 8, child: ColoredBox(color: cmix(c.accent, .6, c.ink))),
                          ]),
                        ),
                      ))),
              _at(
                  0,
                  70,
                  208,
                  86,
                  Part('ws-pocket',
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: c.accent,
                              borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(6), topRight: Radius.circular(6), bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)))))),
              _at(14, 80, 180, 2, Part('ws-seam', child: DashedBorder(color: cmix(c.bg, .45, transparent), width: 2, right: false, bottom: false, left: false))),
              _at(
                  0,
                  20,
                  208,
                  76,
                  Part.builder('ws-flap',
                      origin: Alignment.topCenter,
                      // backface-visibility: hidden — gone while it faces away.
                      builder: (_, v) => Backface(
                            t: v.t,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: flap,
                                borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(24), topRight: Radius.circular(24), bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
                                boxShadow: [cssShadow(0, 6, 12, cmix(c.ink, .18, transparent))],
                              ),
                            ),
                          ))),
              _at(
                  78,
                  54,
                  52,
                  52,
                  Part('ws-logo',
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle, boxShadow: [cssShadow(0, 2, 6, cmix(c.ink, .2, transparent))]),
                        child: Center(child: c.mark(size: 36, color: deep)),
                      ))),
            ]),
          ),
        ),
        _words(
          Part('ws-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
          Part('ws-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ),
      ]);
    },
    intro: (c) => [
      _fadeUp('ws-back', 0, 320, 14),
      _fadeUp('ws-pocket', 0, 320, 14),
      _fadeUp('ws-seam', 0, 320, 14),
      _fadeIn('ws-shadow', 0, 320),
      Tk('ws-card', const [
        Kf(o: 0, t: Tf(y: -150), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: -110), off: .25, ease: Ease.drawer),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 460, ease: Ease.linear, delay: 100),
      Tk('ws-flap', const [
        Kf(o: 0, t: Tf(rotX: -178), off: 0, ease: Ease.linear),
        Kf(o: 1, t: Tf(rotX: -150), off: .1, ease: Ease.inOut),
        Kf(o: 1, t: Tf(rotX: 0), off: 1),
      ], dur: 300, ease: Ease.linear, delay: 440),
      Tk('ws-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 600),
      _fadeUp('ws-word', 600, 340),
      _fadeUp('ws-tag', 680, 300, 6),
    ],
  ),

  // 4 — Swipe check: a card swipes through a reader line, the line lights up
  // and gives way to a check that draws itself.
  SplashDef(
    id: 'fin-swipe-check',
    cat: 'finance',
    sub: 'payments',
    name: 'Swipe check',
    line: 'A card swipes through a reader line, the line lights up and gives way to a check that draws itself.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Settle', 'tagline': 'Paid in a heartbeat', 'mark': 'check', 'bg': '#0b3a2c', 'ink': '#ffffff', 'accent': '#b9f19d'},
    build: (c) {
      final from = cmix(_white, .35, transparent);
      final check = Mark.shapes('check', c.accent);
      return _col(30, [
        SizedBox(
          width: 300,
          height: 132,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(
                148,
                2,
                4,
                128,
                Part.builder('sc-line',
                    builder: (_, v) => DecoratedBox(
                        decoration: BoxDecoration(
                            color: v.v == null ? cmix(c.ink, .35, transparent) : oklabLerp(from, c.accent, v.v!), borderRadius: BorderRadius.circular(2))))),
            _at(
                94,
                30,
                112,
                72,
                Part('sc-card',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: ColoredBox(
                        color: c.accent,
                        child: Stack(children: [
                          Positioned(left: 0, right: 0, top: 14, height: 12, child: ColoredBox(color: cmix(c.accent, .45, c.bg))),
                          Positioned(
                              left: 12,
                              bottom: 12,
                              width: 36,
                              height: 6,
                              child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .55, c.bg), borderRadius: BorderRadius.circular(3)))),
                        ]),
                      ),
                    ))),
            for (var i = 0; i < 2; i++)
              _at(100, 16, 100, 100,
                  Part.builder(i == 0 ? 'sc-ring' : 'sc-tick', builder: (_, v) => SvgPaint(shapes: [check[i]], draw: v.draw, width: 100, height: 100))),
          ]),
        ),
        _words(
          Part('sc-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
          Part('sc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ),
      ]);
    },
    intro: (c) => [
      // The colour runs color-mix(#fff 35%) → accent; `v` is its progress.
      Tk('sc-line', const [
        Kf(o: 0, t: Tf(sy: .4), v: 0, off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sy: 1), v: 0, off: .3, ease: Ease.out),
        Kf(o: 1, t: Tf(sy: 1), v: 1, off: .55, ease: Ease.exit),
        Kf(o: 0, t: Tf(sy: .5), v: 1, off: 1),
      ], dur: 620, ease: Ease.linear),
      Tk('sc-card', const [
        Kf(o: 0, t: Tf(x: -112, rot: -4), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: -72, rot: -2), off: .2, ease: Ease.inOut),
        Kf(o: 1, t: Tf(x: 72, rot: 2), off: .8, ease: Ease.out),
        Kf(o: 0, t: Tf(x: 112, rot: 3), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 60),
      Moves.draw('sc-ring', 430, 380),
      Moves.draw('sc-tick', 620, 280, Ease.out),
      _fadeUp('sc-word', 600, 340),
      _fadeUp('sc-tag', 680, 300, 6),
    ],
  ),

  // 5 — Currency spring: the currency glyph drops in big on a spring, then
  // shrinks into a coloured tile that becomes the logo.
  SplashDef(
    id: 'fin-currency-spring',
    cat: 'finance',
    sub: 'payments',
    name: 'Currency spring',
    line: 'The currency glyph drops in big on a spring, then shrinks into a coloured tile that becomes the logo.',
    uses: const ['brand', 'tagline', 'currency', 'colours'],
    args: const {'brand': 'Pennant', 'tagline': 'Send money like a message', 'currency': '€', 'bg': '#fbf2e2', 'ink': '#1e1a3c', 'accent': '#5a3cf0'},
    build: (c) => _col(28, [
      SizedBox(
        width: 104,
        height: 104,
        child: Stack(children: [
          Positioned.fill(child: Part('cs-tile', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(30))))),
          Positioned.fill(
            child: Part('cs-drop',
                child: Center(
                  child: Part.builder('cs-glyph',
                      builder: (_, v) => Text(c.a.currency, style: SplashFonts.display(size: 56, weight: FontWeight.w600, color: v.color ?? _white, height: 1))),
                )),
          ),
        ]),
      ),
      _words(
        Part('cs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
        Part('cs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ),
    ]),
    intro: (c) => [
      Tk('cs-drop', const [Kf(o: 0, t: Tf(y: -70)), Kf(o: 1, t: Tf())], spring: Spring.pop),
      Tk('cs-glyph', [
        Kf(t: const Tf(s: 2.3), color: c.ink, off: 0, ease: Ease.linear),
        Kf(t: const Tf(s: 2.3), color: c.ink, off: .45, ease: Ease.inOut),
        const Kf(t: Tf(s: 1), color: _white, off: 1),
      ], dur: 720, ease: Ease.linear),
      Tk('cs-tile', const [Kf(o: 0, t: Tf(s: .82)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: 400),
      _fadeUp('cs-word', 580, 340),
      _fadeUp('cs-tag', 660, 300, 6),
    ],
  ),

  // 6 — Split bill: one rounded bar divides into three pills that bounce
  // apart and regroup into the logo row above the name.
  SplashDef(
    id: 'fin-split-bill',
    cat: 'finance',
    sub: 'payments',
    name: 'Split bill',
    line: 'One rounded bar divides into three pills that bounce apart and regroup into the logo row above the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Thirds', 'tagline': 'Split anything, fairly', 'bg': '#edf7f0', 'ink': '#0f2a1c', 'accent': '#14975a'},
    build: (c) {
      final shades = [cmix(c.accent, .7, c.ink), c.accent, cmix(c.accent, .55, c.bg)];
      const xs = [-72.0, 0.0, 72.0];
      return _col(30, [
        Part('sb-row',
            child: SizedBox(
              width: 208,
              height: 44,
              child: Stack(children: [
                for (var i = 0; i < 3; i++)
                  _at(104 + xs[i] - 32, 0, 64, 44,
                      Part('sb-p$i', child: DecoratedBox(decoration: BoxDecoration(color: shades[i], borderRadius: BorderRadius.circular(22))))),
                _at(8, 0, 192, 44, Part('sb-bar', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(22))))),
              ]),
            )),
        _words(
          Part('sb-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 46))),
          Part('sb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ),
      ]);
    },
    intro: (c) {
      const start = [8.0, 0.0, -8.0], spread = [-26.0, 0.0, 26.0], lift = [-14.0, 10.0, -8.0];
      return [
        Tk('sb-row', const [Kf(o: 0, t: Tf(sx: .86)), Kf(o: 1, t: Tf(sx: 1))], dur: 320, ease: Ease.out),
        Tk('sb-bar', const [Kf(o: 1), Kf(o: 0)], dur: 120, ease: Ease.out, delay: 330),
        for (var i = 0; i < 3; i++)
          Tk('sb-p$i', [
            Kf(t: Tf(x: start[i]), off: 0, ease: Ease.out),
            Kf(t: Tf(x: spread[i], y: lift[i]), off: .42, ease: Ease.inOut),
            const Kf(t: Tf(), off: 1),
          ], dur: 520, ease: Ease.linear, delay: 330),
        _fadeUp('sb-word', 600, 340),
        _fadeUp('sb-tag', 680, 300, 6),
      ];
    },
  ),

  // 7 — Titanium glint: a matte metal card tilts up out of the dark and
  // catches one soft diagonal sweep of light.
  SplashDef(
    id: 'fin-titanium-glint',
    cat: 'finance',
    sub: 'payments',
    name: 'Titanium glint',
    line: 'A matte metal card tilts up out of the dark and catches one soft diagonal sweep of light.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tessel', 'tagline': 'The card, refined', 'mark': 'spark', 'bg': '#0e0e10', 'ink': '#ecebe7', 'accent': '#a7abb3'},
    build: (c) {
      Color w(double a) => _white.withValues(alpha: a);
      return _col(36, [
        // The wrapper's `perspective: 900px` (origin the card's centre).
        Perspective(
          depth: 900,
          child: Part('tg-card',
              child: Container(
                width: 256,
                height: 162,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), boxShadow: [cssShadow(0, 24, 48, _black.withValues(alpha: .55))]),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(
                      child: CssBackground([
                        CssLinearLayer(90, [w(.018), w(.018), w(0), w(0)], const [0, 1, 1, 3], period: 3),
                        const CssLinearLayer(145, [Color(0xFF3A3B40), Color(0xFF27282C), Color(0xFF1A1B1E)], [0, .48, 1]),
                      ]),
                    ),
                    Positioned.fill(child: InsetShadow(color: w(.08), spread: 1, radius: 16)),
                    _at(
                        22,
                        52,
                        38,
                        28,
                        DecoratedBox(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                gradient: cssLinear(135, const Size(38, 28), const [Color(0xFFC9CCD2), Color(0xFF8A8E96)])))),
                    Positioned(right: 20, top: 18, child: Opacity(opacity: .75, child: c.mark(size: 26, color: c.accent))),
                    _at(22, 135, 64, 3, DecoratedBox(decoration: BoxDecoration(color: w(.14), borderRadius: BorderRadius.circular(2)))),
                    _at(
                        0,
                        -40,
                        120,
                        242,
                        Part('tg-glint',
                            child: DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(90, const Size(120, 242), [w(0), w(.2), w(0)], const [0, .5, 1]))))),
                  ]),
                ),
              )),
        ),
        _words(
          Part('tg-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42, weight: FontWeight.w400, ls: .01))),
          Part('tg-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, ls: .04))),
          12,
        ),
      ]);
    },
    intro: (c) => [
      Tk('tg-card', const [Kf(o: 0, t: Tf(y: 28, rotX: 22)), Kf(o: 1, t: Tf())], dur: 720, ease: Ease.out),
      Tk('tg-glint', const [Kf(t: Tf(x: -160, rot: 18)), Kf(t: Tf(x: 330, rot: 18))], dur: 600, ease: Ease.inOut, delay: 300),
      Moves.blurIn('tg-word', 520, 420, 8),
      _fadeIn('tg-tag', 640, 320),
    ],
  ),

  // ===================== NEOBANK ==============================================

  // 8 — Ragged ribbon: a brand ribbon with torn-paper edges unrolls across
  // the screen and the name appears printed on it.
  SplashDef(
    id: 'fin-ragged-ribbon',
    cat: 'finance',
    sub: 'neobank',
    name: 'Ragged ribbon',
    line: 'A brand ribbon with torn-paper edges unrolls across the screen and the name appears printed on it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Juniper', 'tagline': 'A bank that talks like you', 'bg': '#f7f0e3', 'ink': '#221f5a', 'accent': '#3a31c4'},
    build: (c) => _col(16, [
      SizedBox(
        width: 322,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('rr-clip',
                child: Stack(children: [
                  Positioned.fill(
                    child: ShapeClip(
                      ClipPoly.px(_torn(322, 112)),
                      child: ColoredBox(
                        color: c.accent,
                        child: CssBackground([
                          CssLinearLayer(100, [_white.withValues(alpha: .035), _white.withValues(alpha: .035), _white.withValues(alpha: 0), _white.withValues(alpha: 0)], const [0, 2, 2, 7],
                              period: 7),
                        ]),
                      ),
                    ),
                  ),
                  Positioned.fill(child: Center(child: Part('rr-word', child: Line(c.a.brand, SplashFonts.word(_white, size: 48))))),
                ])),
          ),
          _at(
              -9,
              -4,
              18,
              120,
              Part('rr-roll',
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          gradient: cssLinear(90, const Size(18, 120), [cmix(c.accent, .7, _black), c.accent, cmix(c.accent, .75, _white)], const [0, .55, 1]))))),
        ]),
      ),
      Part('rr-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
    intro: (c) => [
      Tk('rr-clip', [
        Kf(clip: ClipInset.pct(0, 1, 0, 0), o: 0, off: 0, ease: Ease.linear),
        Kf(clip: ClipInset.pct(0, .99, 0, 0), o: 1, off: .04, ease: Ease.inOut),
        Kf(clip: ClipInset.pct(0, 0, 0, 0), o: 1, off: 1),
      ], dur: 560, ease: Ease.linear, delay: 60),
      Tk('rr-roll', const [
        Kf(o: 0, t: Tf(), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(), off: .08, ease: Ease.inOut),
        Kf(o: 1, t: Tf(x: 322), off: .82, ease: Ease.out),
        Kf(o: 0, t: Tf(x: 330, sx: .6), off: 1),
      ], dur: 680, ease: Ease.linear),
      Tk('rr-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 560),
      _fadeUp('rr-tag', 640, 300, 6),
    ],
  ),

  // 9 — Soft squash: the logo drops in as a soft blob, squashes and
  // stretches like jelly, then settles; the name follows.
  SplashDef(
    id: 'fin-soft-squash',
    cat: 'finance',
    sub: 'neobank',
    name: 'Soft squash',
    line: 'The logo drops in as a soft blob, squashes and stretches like jelly, then settles; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mello', 'tagline': 'Money that feels easy', 'bg': '#ffe25a', 'ink': '#1a1814', 'accent': '#1a1814'},
    build: (c) => _col(40, [
      SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          _at(
              14,
              122,
              92,
              12,
              Part('ss-shadow',
                  child: DecoratedBox(
                      decoration: BoxDecoration(color: cmix(c.ink, .16, transparent), borderRadius: const BorderRadius.all(Radius.elliptical(46, 6)))))),
          Positioned.fill(
            child: Part('ss-drop',
                child: Part('ss-blob',
                    origin: Alignment.bottomCenter,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(42)),
                      // margin-top: -4px in a centred grid cell: 2 px above centre.
                      child: Center(
                        child: Transform.translate(
                          offset: const Offset(0, -2),
                          child: Text(_initial(c), style: SplashFonts.display(size: 62, weight: FontWeight.w700, color: c.bg, height: 1)),
                        ),
                      ),
                    ))),
          ),
        ]),
      ),
      _words(
        Part('ss-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
        Part('ss-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ),
    ]),
    intro: (c) => [
      Tk('ss-drop', [
        const Kf(o: 0, t: Tf(y: -110), off: 0, ease: Ease.linear),
        Kf(o: 1, t: const Tf(y: -90), off: .15, ease: Ease.cb(.5, 0, .75, .4)),
        const Kf(o: 1, t: Tf(), off: 1),
      ], dur: 300, ease: Ease.linear),
      Tk('ss-blob', const [
        Kf(t: Tf(sx: .9, sy: 1.12), off: 0, ease: Ease.out),
        Kf(t: Tf(sx: 1.24, sy: .76), off: .2, ease: Ease.inOut),
        Kf(t: Tf(sx: .9, sy: 1.1), off: .45, ease: Ease.inOut),
        Kf(t: Tf(sx: 1.06, sy: .95), off: .66, ease: Ease.inOut),
        Kf(t: Tf(sx: .98, sy: 1.02), off: .84, ease: Ease.inOut),
        Kf(t: Tf(), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 230),
      Tk('ss-shadow', const [
        Kf(o: 0, t: Tf(sx: .5), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1.25), off: .3, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 120),
      _fadeUp('ss-word', 580, 340),
      _fadeUp('ss-tag', 660, 300, 6),
    ],
  ),

  // ===================== LENDING ==============================================

  // 10 — Button press: the logo is a pill button: it rises, gets pushed down
  // onto its base and springs back up.
  SplashDef(
    id: 'fin-button-press',
    cat: 'finance',
    sub: 'lending',
    name: 'Button press',
    line: 'The logo is a pill button: it rises, gets pushed down onto its base and springs back up.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pennyline', 'tagline': 'Pay in parts, simply', 'bg': '#efe6ff', 'ink': '#1d0f38', 'accent': '#1d0f38'},
    build: (c) => _col(18, [
      Part('bp-in',
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: 14,
                child: Part('bp-ring',
                    child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: c.accent, width: 2), borderRadius: BorderRadius.circular(999))))),
            Positioned(
                left: 0,
                right: 0,
                top: 14,
                bottom: 0,
                child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .45, const Color(0xFF7A5CFF)), borderRadius: BorderRadius.circular(999)))),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Part('bp-pill',
                  child: Container(
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(999)),
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 44),
                    child: Line(c.a.brand, SplashFonts.wordSans(_white, size: 44)),
                  )),
            ),
          ])),
      Part('bp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
    intro: (c) => [
      Tk('bp-in', const [Kf(o: 0, t: Tf(y: 18)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      Tk('bp-pill', const [
        Kf(t: Tf(), off: 0, ease: Ease.inOut),
        Kf(t: Tf(y: 12), off: .22, ease: Ease.out),
        Kf(t: Tf(y: -4), off: .55, ease: Ease.inOut),
        Kf(t: Tf(y: 1), off: .78, ease: Ease.inOut),
        Kf(t: Tf(), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 340),
      Tk('bp-ring', const [
        Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
        Kf(o: .4, t: Tf(s: 1.04), off: .2, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.16), off: 1),
      ], dur: 460, ease: Ease.linear, delay: 440),
      _fadeUp('bp-tag', 640, 300, 6),
    ],
  ),
];
