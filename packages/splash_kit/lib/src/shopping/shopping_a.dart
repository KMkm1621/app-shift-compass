// Shopping splashes A — the reference set (variants/shopping-a.js).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/ease.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

final List<SplashDef> shoppingA = [
  // 1 — Hairline wordmark: a 1 px line draws, the name rises from behind it
  // and its letters close in.
  SplashDef(
    id: 'shop-hairline',
    cat: 'shopping',
    sub: 'luxury',
    name: 'Hairline',
    line: 'A 1 px line draws, the name rises from behind it and its letters close in.',
    uses: const ['brand', 'tagline', 'colours'],
    build: (c) {
      final letters = c.a.brand.toUpperCase().characters.toList();
      final style = SplashFonts.word(c.ink, weight: FontWeight.w400, ls: .06);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ClipRect(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Part('hl-word', child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < letters.length; i++) Part('hl-l$i', child: Text(letters[i] == ' ' ? ' ' : letters[i], style: style)),
              ])),
            ),
          ),
          const SizedBox(height: 14),
          Part('hl-line', child: SizedBox(width: 180, height: 1, child: ColoredBox(color: c.ink))),
          const SizedBox(height: 14),
          Part('hl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 12, ls: .14), upper: true)),
        ]),
      );
    },
    intro: (c) {
      final n = c.a.brand.characters.length;
      final mid = (n - 1) / 2;
      return [
        Tk('hl-line', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 420, ease: Ease.out),
        Tk('hl-word', const [Kf(t: Tf(yp: 1.35)), Kf(t: Tf())], dur: 640, ease: Ease.drawer, delay: 120),
        for (var i = 0; i < n; i++) Tk('hl-l$i', [Kf(t: Tf(x: (i - mid) * 5)), const Kf(t: Tf())], dur: 820, ease: Ease.out, delay: 120),
        Tk('hl-tag', const [Kf(o: 0, t: Tf(y: -4)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 560),
      ];
    },
  ),

  // 2 — Runway: one product glides up into the light; the name settles in
  // front of it.
  SplashDef(
    id: 'shop-runway',
    cat: 'shopping',
    sub: 'luxury',
    name: 'Runway',
    line: 'One product glides up into the light; the name settles in front of it.',
    uses: const ['brand', 'products[1]', 'colours'],
    build: (c) => Center(
      child: SizedBox(
        width: 300,
        height: 420,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Positioned(
            left: 40,
            top: 40,
            right: 40,
            bottom: 40,
            child: Part('rw-glow', child: RadialGlow(colors: [cmix(c.accent, .38, transparent), transparent])),
          ),
          Part('rw-img', child: c.img(0, width: 260, height: 300)),
          Positioned(bottom: -6, child: Part('rw-word', child: Line(c.a.brand, SplashFonts.word(c.ink, weight: FontWeight.w400, ls: .02)))),
        ]),
      ),
    ),
    intro: (c) => [
      Tk('rw-glow', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 900, ease: Ease.out),
      Tk('rw-img', const [Kf(o: 0, t: Tf(y: 70, s: .96)), Kf(o: 1, t: Tf())], dur: 760, ease: Ease.drawer, delay: 40),
      Tk('rw-word', const [Kf(o: 0, t: Tf(y: 10), blur: 6), Kf(o: 1, t: Tf(), blur: 0)], dur: 480, ease: Ease.out, delay: 460),
    ],
  ),

  // 3 — Grid gather: six products tile in, then gather into the centre where
  // the logo pops.
  SplashDef(
    id: 'shop-grid-gather',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Grid gather',
    line: 'Six products tile in, then gather into the centre where the logo pops.',
    uses: const ['brand', 'mark', 'products[6]', 'colours'],
    build: (c) => Stack(fit: StackFit.expand, children: [
      Center(
        child: SizedBox(
          width: 96 * 3 + 24,
          child: Wrap(spacing: 12, runSpacing: 12, children: [
            for (var i = 0; i < 6; i++)
              Part('gg-t$i',
                  child: Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(color: const Color(0xFFFFFFFF), borderRadius: BorderRadius.circular(18)),
                    alignment: Alignment.center,
                    child: c.img(i, width: 96 * .78, height: 96 * .78),
                  )),
          ]),
        ),
      ),
      Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('gg-mark', child: c.mark(size: 84)),
          const SizedBox(height: 16),
          Part('gg-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink))),
        ]),
      ),
    ]),
    intro: (c) => [
      for (var i = 0; i < 6; i++)
        Tk('gg-t$i', [
          const Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(s: 1), off: .4),
          const Kf(o: 1, t: Tf(s: 1), off: .58, ease: Ease.inOut),
          Kf(o: 0, t: Tf(x: (1 - i % 3) * 108.0, y: (.5 - (i ~/ 3)) * 108, s: .35), off: 1),
        ], dur: 820, ease: Ease.linear, delay: i * 30),
      Tk('gg-mark', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.pop, delay: 560),
      Tk('gg-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 680),
    ],
  ),

  // 4 — Tag swing: the logo lands and a tag hanging from it swings once,
  // twice, and settles.
  SplashDef(
    id: 'shop-tag-swing',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Tag swing',
    line: 'The logo lands and a tag hanging from it swings once, twice, and settles.',
    uses: const ['brand', 'mark', 'sale', 'colours'],
    args: const {'sale': 'New in'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('ts-mark', child: c.mark(size: 96)),
        Transform.translate(
          offset: const Offset(0, -6),
          child: Part('ts-tag',
              origin: Alignment.topCenter,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(width: 2, height: 34, child: ColoredBox(color: c.ink)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8), topRight: Radius.circular(8), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14))),
                  child: Line(c.a.sale ?? 'New in', SplashFonts.grotesk(size: 18, weight: FontWeight.w700, color: const Color(0xFF1B1205), height: 1.45)),
                ),
              ])),
        ),
        const SizedBox(height: 22 - 6),
        Part('ts-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink))),
      ]),
    ),
    intro: (c) {
      // Damped pendulum: θ(t) = A·e^(−ζωt)·cos(ωt), 22° → 0 over 760 ms.
      final frames = List.generate(25, (i) {
        final t = i / 24 * .76;
        final th = 22 * math.exp(-5.2 * t) * math.cos(13 * t);
        return Kf(t: Tf(rot: i == 24 ? 0 : double.parse(th.toStringAsFixed(2))));
      });
      return [
        Tk('ts-mark', const [Kf(o: 0, t: Tf(y: -12)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
        Tk('ts-tag', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: 200),
        Tk('ts-tag', frames, dur: 760, ease: Ease.linear, delay: 200, add: true),
        Tk('ts-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 480),
      ];
    },
  ),

  // 5 — Bag fill: the bag draws and fills with colour, three products drop in
  // and peek out, the bag tugs, the name rises.
  SplashDef(
    id: 'shop-bag-fill',
    cat: 'shopping',
    sub: 'retail',
    name: 'Bag fill',
    line: 'The bag draws and fills with colour, three products drop in and peek out, the bag tugs, the name rises.',
    uses: const ['brand', 'products[3]', 'colours'],
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 220);
      Widget path(String part, SvgShape s) => Positioned.fill(
            child: Part.builder(part, builder: (_, v) => SvgPaint(shapes: [s], viewBox: vb, draw: v.draw)),
          );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('bf-bag',
              origin: Alignment.bottomCenter,
              child: SizedBox(
                width: 200,
                height: 220,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 18,
                    right: 18,
                    top: 16,
                    height: 120,
                    child: Stack(clipBehavior: Clip.none, children: [
                      for (var i = 0; i < 3; i++)
                        Positioned(left: -18.0 + i * 52, top: const [6.0, -14.0, 10.0][i], width: 96, height: 96, child: Part('bf-i$i', child: c.img(i, width: 96, height: 96))),
                    ]),
                  ),
                  path('bf-fill', SvgShape.path('M16 70h168l-14 146H30z', fill: c.accent)),
                  path('bf-body', SvgShape.path('M16 70h168l-14 146H30z', stroke: c.ink, width: 5)),
                  path('bf-handle', SvgShape.path('M66 70V54a34 34 0 0 1 68 0v16', stroke: c.ink, width: 5)),
                ]),
              )),
          const SizedBox(height: 26),
          Part('bf-word', child: Line(c.a.brand, SplashFonts.word(c.ink))),
        ]),
      );
    },
    intro: (c) {
      Tk draw(String p, int delay, int dur) => Tk.draw(p, dur: dur, delay: delay);
      return [
        draw('bf-body', 0, 380),
        draw('bf-handle', 140, 320),
        Tk('bf-fill', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 260),
        for (var i = 0; i < 3; i++)
          Tk('bf-i$i', [const Kf(o: 0, t: Tf(y: -170, rot: -6)), Kf(o: 1, t: Tf(rot: const [-4.0, 2.0, 5.0][i]))], dur: 360, ease: Ease.drawer, delay: 300 + i * 70),
        Tk('bf-bag', const [Kf(t: Tf(sy: 1), ease: Ease.out), Kf(t: Tf(sy: .95), off: .35, ease: Ease.out), Kf(t: Tf(sy: 1))], dur: 360, ease: Ease.linear, delay: 600),
        Tk('bf-word', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 640),
      ];
    },
  ),
];
