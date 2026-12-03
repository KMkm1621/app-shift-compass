// Shopping splashes D (variants/shopping-d.js) — grocery (fresh, fast,
// friendly) and drops (bold, high-contrast hype).
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

/// Gravity: accelerates into the landing (only for things that fall).
const Curve _fall = Cubic(.55, 0, .85, .45);

/// `snapWord`: the name snaps up from below its clip.
Tk _snapWord(String part, int delay, [int dur = 240]) => Tk(part, const [Kf(t: Tf(yp: 1.3)), Kf(t: Tf())], dur: dur, ease: Ease.emphasized, delay: delay);

/// A clip box (`overflow:hidden` with padding) around a word.
Widget _clip(EdgeInsets pad, Widget child) => ClipRect(child: Padding(padding: pad, child: child));

const Color _white = Color(0xFFFFFFFF);
const Color _black = Color(0xFF000000);

/// The spin sprites (shop/v2/img/spin) by product.
const Map<String, String> _spin = {
  'phones': 'phonesSpin',
  'phonesSand': 'phonesSpinSand',
  'radio': 'radioSpin',
  'radioCream': 'radioSpinCream',
  'lamp': 'lampSpin',
  'lampClay': 'lampSpinClay',
  'lampInk': 'lampSpinInk',
  'kettle': 'kettleSpin',
  'kettleSage': 'kettleSpinSage',
  'chair': 'chairSpin',
  'chairSage': 'chairSpinSage',
};

final List<SplashDef> shoppingD = [
  // ===================== GROCERY =========================================

  // 1 — Frond pointer: a leaf hops across three products, nudging each one,
  // then swings round to point at the name.
  SplashDef(
    id: 'shop-frond-pointer',
    cat: 'shopping',
    sub: 'grocery',
    name: 'Frond pointer',
    line: 'A leaf hops across three products, nudging each one, then swings round to point at the name.',
    uses: const ['brand', 'tagline', 'products[3]', 'colours'],
    args: const {
      'brand': 'Sprig',
      'tagline': 'Fresh groceries, door to door',
      'products': ['carafe', 'bowls', 'mug'],
    },
    build: (c) => Stack(fit: StackFit.expand, children: [
      Positioned(
        left: 0,
        right: 0,
        top: 290,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Part('fp-p$i',
                child: Container(
                  width: 104,
                  height: 104,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: cmix(_white, .9, c.bg),
                    boxShadow: const [BoxShadow(offset: Offset(0, 10), blurRadius: 24, color: Color.fromRGBO(0, 0, 0, .14))],
                  ),
                  child: Part('fp-i$i', child: c.img(i, width: 80, height: 80)),
                )),
          ],
        ]),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 458,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Part('fp-leaf',
              child: SvgPaint(
                shapes: [
                  SvgShape.path('M4 26C14 8 34 6 50 26 34 46 14 44 4 26z', fill: c.accent),
                  SvgShape.path('M9 26H40', stroke: c.bg, width: 2.6),
                ],
                viewBox: const Rect.fromLTWH(0, 0, 52, 52),
                width: 52,
                height: 52,
              )),
          const SizedBox(width: 12),
          _clip(const EdgeInsets.fromLTRB(2, 4, 2, 8), Part('fp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52)))),
        ]),
      ),
      Positioned(left: 0, right: 0, top: 538, child: Part('fp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16)))),
    ]),
    intro: (c) {
      // centre(leaf): the leaf row (52 + 12 + the word box) is centred at
      // top 458; its 64-tall box centres the 52 leaf → offsetTop 6. Offsets
      // are whole pixels (offsetLeft rounds).
      final wordW = SplashFonts.measure(c.a.brand, size: 52, ls: -.02);
      final rowW = 52 + 12 + wordW + 4;
      final lx = ((390 - rowW) / 2).round() + 26.0, ly = 458.0 + 6 + 26;
      // Plate centres: 3 × 104 + 2 × 16 = 344 centred → 23, 143, 263; top 290.
      final ps = [for (final px in const [75.0, 195.0, 315.0]) Offset(px - lx, 342 - 74 - ly)];
      Tf at(Offset p, double r) => Tf(x: p.dx, y: p.dy, rot: r);
      Offset apex(Offset a, Offset b) => Offset((a.dx + b.dx) / 2, a.dy - 58);
      // Hop, hop, hop, swing: every segment eased on its own keyframe.
      final hops = Tk('fp-leaf', [
        Kf(t: at(Offset(ps[0].dx, ps[0].dy - 90), 90), off: 0, ease: _fall),
        Kf(t: at(ps[0], 90), off: .16, ease: Ease.out),
        Kf(t: at(apex(ps[0], ps[1]), 75), off: .29, ease: _fall),
        Kf(t: at(ps[1], 90), off: .42, ease: Ease.out),
        Kf(t: at(apex(ps[1], ps[2]), 75), off: .55, ease: _fall),
        Kf(t: at(ps[2], 90), off: .68, ease: Ease.inOut),
        const Kf(t: Tf(), off: 1),
      ], dur: 880, ease: Ease.linear, delay: 20);
      // Landings at 20 + .16/.42/.68 × 880 = 160.8 / 389.6 / 618.4 ms.
      final land = [for (final o in const [.16, .42, .68]) 20 + o * 880];
      return [
        for (var i = 0; i < 3; i++) Tk('fp-p$i', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: i * 50),
        Tk('fp-leaf', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out, delay: 20),
        hops,
        for (var i = 0; i < 3; i++)
          Tk('fp-i$i', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(y: 7, s: .95), off: .3, ease: Ease.out), Kf(t: Tf())], dur: 300, ease: Ease.linear, delay: land[i]),
        Tk('fp-tag', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 700),
        _snapWord('fp-word', 720, 280),
      ];
    },
  ),

  // 2 — Basket fill (a slatted crate, not a bag): a slatted basket rises;
  // four products drop in one after another and each bounces to rest.
  SplashDef(
    id: 'shop-basket-fill',
    cat: 'shopping',
    sub: 'grocery',
    name: 'Basket fill',
    line: 'A slatted basket rises; four products drop in one after another and each bounces to rest.',
    uses: const ['brand', 'tagline', 'products[4]', 'colours'],
    args: const {
      'brand': 'Pantri',
      'tagline': 'Your weekly shop, sorted',
      'bg': '#f5efe2',
      'ink': '#1f3a2a',
      'accent': '#e07a3f',
      'muted': '#6f7a66',
      'products': ['kettle', 'carafe', 'mug', 'bowls'],
      'homeBg': '#fbf8f1',
      'homeInk': '#1f3a2a',
    },
    build: (c) {
      // Back row first, front row overlapping; every item sits ~40 px deep in the basket.
      const pos = [(-6.0, 18.0, -8.0, 150.0), (142.0, 4.0, 6.0, 150.0), (56.0, 46.0, 3.0, 146.0), (150.0, 66.0, -6.0, 132.0)];
      double xl(double y) => 14 + (y - 150) / 110 * 20;
      double xr(double y) => 266 - (y - 150) / 110 * 20;
      const vb = Rect.fromLTWH(0, 0, 280, 270);
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('bk-basket',
                origin: Alignment.bottomCenter,
                child: SizedBox(
                  width: 280,
                  height: 270,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: SvgPaint(shapes: [SvgShape.path('M48 150C48 -6 232 -6 232 150', stroke: c.ink, width: 8)], viewBox: vb)),
                    for (var i = 0; i < 4; i++)
                      Positioned(
                        left: pos[i].$1,
                        top: pos[i].$2,
                        width: pos[i].$4,
                        height: pos[i].$4,
                        child: Part('bk-i$i', child: Transform.rotate(angle: pos[i].$3 * math.pi / 180, child: c.img(i, width: pos[i].$4, height: pos[i].$4))),
                      ),
                    Positioned.fill(
                      child: SvgPaint(viewBox: vb, shapes: [
                        SvgShape.path('M14 150H266L248 252Q246 262 234 262H46Q34 262 32 252z', fill: c.accent),
                        for (final y in const [182.0, 214.0, 244.0]) SvgShape.path('M${xl(y) + 4} ${y}H${xr(y) - 4}', stroke: c.ink, opacity: .3, width: 3.5),
                        for (final x in const [84, 140, 196]) SvgShape.path('M$x 158V250', stroke: c.ink, opacity: .16, width: 3.5),
                        SvgShape.path('M8 150H272', stroke: c.ink, width: 9),
                      ]),
                    ),
                  ]),
                )),
            const SizedBox(height: 30),
            _clip(const EdgeInsets.fromLTRB(2, 2, 2, 8), Part('bk-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48)))),
            const SizedBox(height: 10),
            Part('bk-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 16))),
          ]),
        ),
      );
    },
    intro: (c) => [
      Tk('bk-basket', const [Kf(o: 0, t: Tf(y: 40)), Kf(o: 1, t: Tf())], spring: Spring.snappy),
      for (var i = 0; i < 4; i++)
        Tk('bk-i$i', const [
          Kf(o: 0, t: Tf(y: -380), off: 0, ease: _fall),
          Kf(o: 1, t: Tf(sx: 1.04, sy: .94), off: .5, ease: Ease.out),
          Kf(o: 1, t: Tf(y: -18), off: .72, ease: _fall),
          Kf(o: 1, t: Tf(sx: 1.02, sy: .98), off: .88, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 500, ease: Ease.linear, delay: 110 + i * 85),
      Tk('bk-basket', const [Kf(t: Tf(sy: 1), ease: Ease.out), Kf(t: Tf(sy: .965), off: .3, ease: Ease.out), Kf(t: Tf(sy: 1))], dur: 300, ease: Ease.linear, delay: 640, add: true),
      Tk('bk-tag', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 700),
      _snapWord('bk-word', 700, 290),
    ],
  ),

  // 3 — Speed streak: the delivery mark zips in from the left on a streak,
  // brakes on its spot, and the delivery promise sticks to it.
  SplashDef(
    id: 'shop-speed-streak',
    cat: 'shopping',
    sub: 'grocery',
    name: 'Speed streak',
    line: 'The delivery mark zips in from the left on a streak, brakes on its spot, and the delivery promise sticks to it.',
    uses: const ['brand', 'mark', 'sale', 'colours'],
    args: const {
      'brand': 'Zipcart',
      'tagline': 'Groceries in 15 minutes',
      'mark': 'bag',
      'bg': '#5a35d1',
      'ink': '#ffffff',
      'accent': '#ffd23a',
      'sale': '15 min',
      'homeBg': '#f7f5ff',
      'homeInk': '#1b1240',
    },
    build: (c) {
      Widget line(double w) => DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .55, transparent), borderRadius: BorderRadius.circular(2)), child: SizedBox(width: w, height: 4));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('ss-move',
              child: SizedBox(
                width: 150,
                height: 150,
                child: Stack(clipBehavior: Clip.none, children: [
                  // right: 50% → its right edge at x 75; 380 wide.
                  Positioned(
                    left: 75 - 380,
                    top: 75 - 28,
                    width: 380,
                    height: 56,
                    child: Part('ss-streak',
                        origin: Alignment.centerRight,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            // CSS mixes through transparent premultiplied: the ink with alpha 0.
                            gradient: LinearGradient(colors: [c.ink.withValues(alpha: 0), cmix(c.ink, .42, transparent)]),
                          ),
                        )),
                  ),
                  // right: 62% → right edge at 150 − 93 = 57.
                  Positioned(left: 57 - 200, top: 16, child: Part('ss-line0', origin: Alignment.centerRight, child: line(200))),
                  Positioned(left: 57 - 150, top: 150 - 18 - 4, child: Part('ss-line1', origin: Alignment.centerRight, child: line(150))),
                  Positioned.fill(
                    child: Part('ss-disc',
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: c.accent,
                            boxShadow: const [BoxShadow(offset: Offset(0, 14), blurRadius: 30, color: Color.fromRGBO(0, 0, 0, .22))],
                          ),
                          child: c.mark(size: 82, color: c.bg),
                        )),
                  ),
                  Positioned(
                    left: 104,
                    top: -12,
                    child: Part('ss-pill',
                        origin: Alignment.bottomLeft,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(10, 8, 13, 8),
                          decoration: BoxDecoration(
                            color: c.ink,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: const [BoxShadow(offset: Offset(0, 8), blurRadius: 18, color: Color.fromRGBO(0, 0, 0, .18))],
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            SvgPaint(
                              shapes: [
                                SvgShape.circle(10, 10, 7.5, stroke: c.bg, width: 2.4),
                                SvgShape.path('M10 6v4l2.6 2', stroke: c.bg, width: 2.4, join: StrokeJoin.miter),
                              ],
                              viewBox: const Rect.fromLTWH(0, 0, 20, 20),
                              width: 20,
                              height: 20,
                            ),
                            const SizedBox(width: 6),
                            Line(c.a.sale ?? '', SplashFonts.grotesk(size: 19, weight: FontWeight.w700, color: c.bg, height: SplashFonts.normalHeight(SplashFace.grotesk, 19))),
                          ]),
                        )),
                  ),
                ]),
              )),
          const SizedBox(height: 34),
          _clip(const EdgeInsets.fromLTRB(2, 2, 2, 8), Part('ss-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 56)))),
        ]),
      );
    },
    intro: (c) => [
      Tk('ss-move', const [
        Kf(t: Tf(x: -460, skewX: -14), off: 0, ease: Ease.out),
        Kf(t: Tf(x: 12, skewX: 4), off: .72, ease: Ease.inOut),
        Kf(t: Tf(), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 30),
      Tk('ss-move', const [Kf(o: 0), Kf(o: 1)], dur: 60, ease: Ease.linear, delay: 30),
      Tk('ss-disc', const [Kf(blur: 6), Kf(blur: 0)], dur: 380, ease: Ease.out, delay: 30),
      Tk('ss-streak', const [
        Kf(o: 1, t: Tf(sx: .5), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sx: 1), off: .3, ease: Ease.out),
        Kf(o: 0, t: Tf(sx: .12), off: .8),
        Kf(o: 0, t: Tf(sx: .12), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 30),
      for (var i = 0; i < 2; i++)
        Tk('ss-line$i', const [
          Kf(o: 0, t: Tf(sx: .4), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: 1), off: .3, ease: Ease.out),
          Kf(o: 0, t: Tf(sx: .1), off: .78),
          Kf(o: 0, t: Tf(sx: .1), off: 1),
        ], dur: 560, ease: Ease.linear, delay: 50 + i * 30),
      Tk('ss-pill', const [Kf(o: 0, t: Tf(s: .8, rot: -8)), Kf(o: 1, t: Tf(s: 1, rot: -4))], spring: Spring.pop, delay: 470),
      _snapWord('ss-word', 600, 300),
    ],
  ),

  // 4 — Door countdown: a ring closes around the mark while the delivery time
  // counts down to the promise.
  SplashDef(
    id: 'shop-door-countdown',
    cat: 'shopping',
    sub: 'grocery',
    name: 'Door countdown',
    line: 'A ring closes around the mark while the delivery time counts down to the promise.',
    uses: const ['brand', 'mark', 'sale', 'colours'],
    args: const {
      'brand': 'Doorstep',
      'tagline': 'Groceries in 10 minutes',
      'mark': 'monogram',
      'bg': '#ffd84a',
      'ink': '#17150f',
      'accent': '#17150f',
      'muted': '#5b5134',
      'sale': '10 min',
      'homeBg': '#fffbea',
      'homeInk': '#17150f',
    },
    build: (c) {
      final (nums, unit) = _countdown(c.a.sale);
      const fs = 64.0;
      final numStyle = SplashFonts.grotesk(size: fs, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.03);
      final boxH = 1.08 * fs;
      final unitLine = Line(unit, SplashFonts.grotesk(size: nums.isEmpty ? 40 : 26, weight: FontWeight.w700, color: c.ink, height: 1));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('dc-ring',
              child: SizedBox(
                width: 200,
                height: 200,
                child: Stack(clipBehavior: Clip.none, children: [
                  // The svg is turned −90° so the arc starts at 12 o'clock.
                  Positioned.fill(
                    child: Transform.rotate(
                      angle: -math.pi / 2,
                      child: Stack(fit: StackFit.expand, children: [
                        Part('dc-track',
                            child: SvgPaint(shapes: [SvgShape.circle(100, 100, 92, stroke: c.ink, opacity: .14, width: 7)], viewBox: const Rect.fromLTWH(0, 0, 200, 200))),
                        Part.builder('dc-arc',
                            builder: (_, v) => SvgPaint(shapes: [SvgShape.circle(100, 100, 92, stroke: c.ink, width: 7)], viewBox: const Rect.fromLTWH(0, 0, 200, 200), draw: v.draw)),
                      ]),
                    ),
                  ),
                  Center(child: Part('dc-mark', child: c.mark(size: 96))),
                ]),
              )),
          const SizedBox(height: 20),
          // flex, align-items: baseline — the number box has no baseline of its
          // own (absolute children), so its bottom edge is the baseline.
          Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (nums.isNotEmpty) ...[
              SizedBox(
                width: '${nums.first}'.length * .62 * fs,
                height: boxH,
                child: ClipRect(
                  child: Stack(fit: StackFit.expand, children: [
                    for (var i = 0; i < nums.length; i++)
                      Part('dc-n$i', child: Align(alignment: Alignment.topRight, child: Line('${nums[i]}', numStyle, align: TextAlign.right))),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              Part('dc-unit', child: Baseline(baseline: boxH, baselineType: TextBaseline.alphabetic, child: unitLine)),
            ] else
              Part('dc-unit', child: unitLine),
          ]),
          const SizedBox(height: 20 - 6),
          _clip(const EdgeInsets.fromLTRB(2, 2, 2, 8), Part('dc-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44)))),
        ]),
      );
    },
    intro: (c) {
      final n = _countdown(c.a.sale).$1.length;
      const step = 170;
      return [
        Tk('dc-track', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out),
        Tk.draw('dc-arc', dur: 760, ease: Ease.inOut, delay: 40),
        Tk('dc-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: 60),
        Tk('dc-unit', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 120),
        for (var i = 0; i < n; i++)
          i == n - 1
              ? Tk('dc-n$i', const [Kf(o: 0, t: Tf(yp: 1)), Kf(o: 1, t: Tf())], dur: 160, ease: Ease.out, delay: 120 + i * step)
              : Tk('dc-n$i', const [
                  Kf(o: 0, t: Tf(yp: 1), off: 0, ease: Ease.out),
                  Kf(o: 1, t: Tf(), off: .36),
                  Kf(o: 1, t: Tf(), off: .62, ease: Ease.out),
                  Kf(o: 0, t: Tf(yp: -1), off: 1),
                ], dur: 260, ease: Ease.linear, delay: 120 + i * step),
        // The ring closes: one soft beat on the mark.
        Tk('dc-ring', const [Kf(t: Tf(s: 1), ease: Ease.out), Kf(t: Tf(s: 1.045), off: .35, ease: Ease.out), Kf(t: Tf(s: 1))], dur: 280, ease: Ease.linear, delay: 690),
        _snapWord('dc-word', 720, 280),
      ];
    },
  ),

  // 5 — Fresh ripple: a droplet falls, its ripple spreads from the centre and
  // washes the screen in a light fresh tone; the mark draws on it.
  SplashDef(
    id: 'shop-fresh-ripple',
    cat: 'shopping',
    sub: 'grocery',
    name: 'Fresh ripple',
    line: 'A droplet falls, its ripple spreads from the centre and washes the screen in a light fresh tone; the mark draws on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Dewy',
      'tagline': 'Picked this morning',
      'mark': 'leaf',
      'bg': '#138a5e',
      'ink': '#0c3b2b',
      'accent': '#e3f6e8',
      'muted': '#4f7a66',
      'homeBg': '#f4fbf6',
      'homeInk': '#0c3b2b',
    },
    build: (c) {
      Widget at(double w, double h, Widget child) => Positioned(left: 195 - w / 2, top: 390 - h / 2, width: w, height: h, child: child);
      return Stack(fit: StackFit.expand, children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 780,
          child: Stack(clipBehavior: Clip.none, children: [
            at(120, 120, Part('fr-fill', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)))),
            for (var i = 0; i < 2; i++)
              at(120, 120, Part('fr-ring$i', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 3))))),
            at(
                30,
                40,
                Part('fr-drop',
                    child: SvgPaint(shapes: [SvgShape.path('M15 2C15 2 3 17 3 26a12 12 0 0 0 24 0C27 17 15 2 15 2z', fill: c.accent)], viewBox: const Rect.fromLTWH(0, 0, 30, 40)))),
          ]),
        ),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('fr-mark', child: Part.builder('fr-mpath', builder: (_, v) => c.mark(size: 128, draw: v.draw))),
            const SizedBox(height: 18),
            Part('fr-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 62))),
            const SizedBox(height: 10),
            Part('fr-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 17))),
          ]),
        ),
      ]);
    },
    intro: (c) {
      // The ripple is centred where the mark sits: the column (128 + 18 + 62
      // + 10 + 17 × 1.3) is centred in 844; offsetTop rounds; the ripple's
      // own centre is at 390.
      const colH = 128 + 18 + 62 + 10 + 17 * 1.3;
      final dy = ((844 - colH) / 2).round() + 64.0 - 390;
      return [
        Tk('fr-drop', [
          Kf(o: 0, t: Tf(y: dy - 300, sy: 1.15), off: 0, ease: _fall),
          Kf(o: 1, t: Tf(y: dy - 6, sy: 1.1), off: .82, ease: Ease.out),
          Kf(o: 0, t: Tf(y: dy + 8, sx: 1.5, sy: .5), off: 1),
        ], dur: 300, ease: Ease.linear),
        for (var i = 0; i < 2; i++)
          Tk('fr-ring$i', [Kf(o: 0, t: Tf(y: dy, s: .5)), Kf(o: .95, t: Tf(y: dy, s: .6), off: .05), Kf(o: 0, t: Tf(y: dy, s: 4.2))], dur: 620, ease: Ease.out, delay: 250 + i * 110),
        Tk('fr-fill', [Kf(o: 0, t: Tf(y: dy, s: .5)), Kf(o: 1, t: Tf(y: dy, s: .6), off: .06), Kf(o: 1, t: Tf(y: dy, s: 9.8))], dur: 680, ease: Ease.cb(.3, .6, .2, 1), delay: 290),
        Tk.draw('fr-mpath', dur: 460, ease: Ease.inOut, delay: 420),
        Tk('fr-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 420),
        Tk('fr-tag', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 680),
        Tk('fr-word', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 640),
      ];
    },
  ),

  // 6 — Receipt print: a receipt prints line by line from a slot — four
  // categories, then the total, which is the brand name.
  SplashDef(
    id: 'shop-receipt-print',
    cat: 'shopping',
    sub: 'grocery',
    name: 'Receipt print',
    line: 'A receipt prints line by line from a slot — four categories, then the total, which is the brand name.',
    uses: const ['brand', 'tagline', 'mark', 'categories', 'colours'],
    args: const {
      'brand': 'Tally',
      'tagline': 'Groceries, totted up',
      'mark': 'leaf',
      'bg': '#1d6a49',
      'ink': '#ffffff',
      'accent': '#c6f36b',
      'homeBg': '#fffdf6',
      'homeInk': '#1b1d1a',
    },
    build: (c) {
      final cats = c.a.categories.take(4).toList();
      const counts = ['×2', '×1', '×3', '×1']; // item counts, not prices
      final ink = c.a.homeInk;
      final rowStyle = SplashFonts.grotesk(size: 16, weight: FontWeight.w500, color: ink, height: 1);
      Widget gap() => const SizedBox(height: 15);
      final paper = Container(
        width: 284,
        color: c.a.homeBg,
        padding: const EdgeInsets.fromLTRB(24, 30, 24, 34),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: c.mark(size: 30, color: ink)),
          const SizedBox(height: 4),
          for (var i = 0; i < cats.length; i++) ...[
            gap(),
            SizedBox(
              height: 16,
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(cats[i], style: rowStyle),
                const SizedBox(width: 12),
                Expanded(child: CustomPaint(painter: _DotsPainter(cmix(ink, .3, transparent)))),
                const SizedBox(width: 12),
                Text(counts[i], style: rowStyle),
              ]),
            ),
          ],
          gap(),
          const SizedBox(height: 4),
          SizedBox(height: 2, child: DashedBorder(color: cmix(ink, .35, transparent), width: 2, right: false, bottom: false, left: false)),
          gap(),
          ClipRect(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part('rp-word', child: Line(c.a.brand, SplashFonts.display(size: 54, weight: FontWeight.w600, color: ink, height: 1.05, ls: -.02))),
              const SizedBox(height: 6),
              Opacity(opacity: .6, child: Line(c.a.tagline, SplashFonts.sans(size: 13, color: ink, height: SplashFonts.normalHeight(SplashFace.sans, 13)))),
              const SizedBox(height: 4),
            ]),
          ),
        ]),
      );
      return Stack(fit: StackFit.expand, children: [
        Positioned(
          left: 0,
          right: 0,
          top: 236,
          child: Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
            // margin-top −7 under the 16 px slot (the slot sits above it).
            Padding(
              padding: const EdgeInsets.only(top: 16 - 7),
              child: Part('rp-clip', child: Part('rp-paper', child: ClipPath(clipper: _ZigClipper(), child: paper))),
            ),
            Part('rp-slot',
                child: Container(
                  width: 316,
                  height: 16,
                  decoration: BoxDecoration(color: cmix(c.bg, .55, _black), borderRadius: BorderRadius.circular(8)),
                )),
          ]),
        ),
      ]);
    },
    intro: (c) {
      // Print feed: the paper is revealed down to each line in a quick jog, then holds.
      const stops = [17, 29, 38, 47, 56, 66, 100];
      const seg = 1 / 7;
      double r3(double x) => double.parse(x.toStringAsFixed(3));
      ClipInset cut(int s) => ClipInset.pct(0, 0, (100 - s) / 100, 0);
      final kf = <Kf>[Kf(clip: cut(0), off: 0, ease: Ease.out)];
      for (var i = 0; i < stops.length; i++) {
        kf.add(Kf(clip: cut(stops[i]), off: r3(i * seg + seg * .65), ease: Ease.linear));
        kf.add(Kf(clip: cut(stops[i]), off: r3((i + 1) * seg), ease: Ease.out));
      }
      kf[kf.length - 1] = Kf(clip: cut(100), off: 1);
      return [
        Tk('rp-slot', const [Kf(o: 0, t: Tf(sx: .7)), Kf(o: 1, t: Tf(sx: 1))], dur: 240, ease: Ease.out),
        Tk('rp-clip', const [Kf(o: 0), Kf(o: 1)], dur: 40, ease: Ease.linear, delay: 110),
        Tk('rp-clip', kf, dur: 720, ease: Ease.linear, delay: 110),
        Tk('rp-paper', const [Kf(t: Tf(y: -26)), Kf(t: Tf())], dur: 720, ease: Ease.out, delay: 110),
        Tk('rp-word', const [Kf(o: 0, t: Tf(y: 16)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 720),
      ];
    },
  ),

  // ===================== DROPS / STREETWEAR =================================

  // 7 — Turntable: the drop product turns on its plinth, decelerating frame by
  // frame into profile; the name snaps up beneath it.
  SplashDef(
    id: 'shop-turntable',
    cat: 'shopping',
    sub: 'drop',
    name: 'Turntable',
    line: 'The drop product turns on its plinth, decelerating frame by frame into profile; the name snaps up beneath it.',
    uses: const ['brand', 'sale', 'products[0]', 'colours'],
    args: const {
      'brand': 'ORBIT',
      'tagline': 'Drops every Friday',
      'bg': '#ecebe7',
      'ink': '#0b0b0b',
      'accent': '#ff4b1f',
      'muted': '#6b6b66',
      'products': ['phones', 'speaker', 'radio', 'lamp'],
      'homeBg': '#f4f4f1',
      'homeInk': '#0b0b0b',
    },
    build: (c) {
      final id = c.a.products.map((p) => _spin[p]).firstWhere((x) => x != null, orElse: () => null) ?? 'phonesSpin';
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -14),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('tt-win',
                child: SizedBox(
                  width: 320,
                  height: 320,
                  child: ClipRect(
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(
                        left: 0,
                        top: 0,
                        width: 1600,
                        height: 1280,
                        child: Part('tt-strip',
                            child: Image.asset('assets/img/$id.webp', package: 'splash_kit', width: 1600, height: 1280, fit: BoxFit.fill, gaplessPlayback: true)),
                      ),
                    ]),
                  ),
                )),
            const SizedBox(height: 8),
            Part('tt-sale',
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(4)),
                  child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 14, weight: FontWeight.w700, color: _white, ls: .14, height: SplashFonts.normalHeight(SplashFace.grotesk, 14))),
                )),
            const SizedBox(height: 8 + 6),
            _clip(const EdgeInsets.fromLTRB(4, 4, 4, 2), Part('tt-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 74, ls: -.015)))),
          ]),
        ),
      );
    },
    intro: (c) {
      // 20 sprite frames (5 × 4), stepped (step-end); the hold times stretch
      // toward the end so the turn decelerates into the profile view.
      const n = 20;
      final kf = [
        for (var i = 0; i < n; i++)
          Kf(
            t: Tf(x: -(i % 5) * 320.0, y: -(i ~/ 5) * 320.0),
            off: i == n - 1 ? 1 : double.parse((1 - math.sqrt(1 - i / (n - 1))).toStringAsFixed(4)),
            ease: const Threshold(1),
          ),
      ];
      return [
        Tk('tt-win', const [Kf(o: 0, t: Tf(y: 18, s: .96)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out),
        Tk('tt-strip', kf, dur: 760, ease: Ease.linear, delay: 40),
        Tk('tt-sale', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 200, ease: Ease.out, delay: 620),
        _snapWord('tt-word', 720, 220),
      ];
    },
  ),

  // 8 — Drop countdown: 3 · 2 · 1 tick past, the mark stamps down with one
  // small jolt of the screen, and the name cuts in.
  SplashDef(
    id: 'shop-drop-countdown',
    cat: 'shopping',
    sub: 'drop',
    name: 'Drop countdown',
    line: '3 · 2 · 1 tick past, the mark stamps down with one small jolt of the screen, and the name cuts in.',
    uses: const ['brand', 'mark', 'sale', 'colours'],
    args: const {'brand': 'SOLE CLUB', 'tagline': 'Drops every Friday'},
    build: (c) => Part('dd-shake',
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 156,
              height: 156,
              child: Stack(clipBehavior: Clip.none, children: [
                for (var i = 0; i < 3; i++)
                  Positioned.fill(
                    child: OverflowBox(
                      maxWidth: double.infinity,
                      maxHeight: double.infinity,
                      child: Part('dd-n$i', child: Line('${3 - i}', SplashFonts.grotesk(size: 200, weight: FontWeight.w700, color: c.accent, height: 1, ls: -.05))),
                    ),
                  ),
                Positioned.fill(
                  child: Part('dd-mark',
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent),
                        child: c.mark(size: 92, color: c.bg),
                      )),
                ),
              ]),
            ),
            const SizedBox(height: 30),
            _clip(const EdgeInsets.symmetric(horizontal: 4, vertical: 2), Part('dd-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 60, ls: -.02)))),
            const SizedBox(height: 14),
            Part('dd-sale', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 15, weight: FontWeight.w700, color: c.accent, ls: .18, height: SplashFonts.normalHeight(SplashFace.grotesk, 15)))),
          ]),
        )),
    intro: (c) {
      const t = 125, hit = 30 + 3 * t + 120;
      return [
        for (var i = 0; i < 3; i++)
          Tk('dd-n$i', const [
            Kf(o: 0, t: Tf(s: 1.18), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1), off: .32),
            Kf(o: 1, t: Tf(s: .97), off: .8, ease: Ease.exit),
            Kf(o: 0, t: Tf(s: .92), off: 1),
          ], dur: t, ease: Ease.linear, delay: 30 + i * t),
        Tk('dd-mark', const [Kf(o: 0, t: Tf(s: 1.45), blur: 4), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 120, ease: Ease.cb(.5, 0, .9, .5), delay: hit - 120),
        Tk('dd-shake', const [
          Kf(t: Tf()),
          Kf(t: Tf(x: 4, y: -3), off: .2),
          Kf(t: Tf(x: -3, y: 2), off: .45),
          Kf(t: Tf(x: 2, y: -1), off: .7),
          Kf(t: Tf()),
        ], dur: 200, ease: Ease.linear, delay: hit),
        Tk('dd-sale', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: hit + 160),
        _snapWord('dd-word', hit + 100, 260),
      ];
    },
  ),

  // 9 — Box lid: a shoebox lid lifts and slides away; the mark sits on folded
  // tissue inside, and the name cuts in below.
  SplashDef(
    id: 'shop-box-lid',
    cat: 'shopping',
    sub: 'drop',
    name: 'Box lid',
    line: 'A shoebox lid lifts and slides away; the mark sits on folded tissue inside, and the name cuts in below.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'LACEBOX', 'tagline': 'Deadstock. Every Friday.', 'accent': '#ff6a14', 'homeBg': '#f2f1ec', 'homeInk': '#0a0a0a'},
    build: (c) {
      const k = Color(0xFF0A0A0A);
      const creases = [
        SvgShape.path('M0 0H146L118 188H0z', fill: Color.fromRGBO(0, 0, 0, .045)),
        SvgShape.path('M264 0H112L150 188H264z', fill: Color.fromRGBO(255, 255, 255, .5)),
        SvgShape.path('M112 0L150 188', stroke: Color.fromRGBO(0, 0, 0, .12), width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter),
        SvgShape.path('M0 40L70 0M180 188L264 120M20 188L60 120', stroke: Color.fromRGBO(0, 0, 0, .06), width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter),
      ];
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -10),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('bx-box',
                child: SizedBox(
                  width: 292,
                  height: 216,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .78, _black), borderRadius: BorderRadius.circular(14)))),
                    Positioned(
                      left: 14,
                      top: 14,
                      right: 14,
                      bottom: 14,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Stack(fit: StackFit.expand, children: [
                          ColoredBox(color: c.a.homeBg),
                          // inset 0 10px 16px rgba(0,0,0,.18) (under the content).
                          const InsetShadow(y: 10, blur: 16, color: Color.fromRGBO(0, 0, 0, .18), radius: 6),
                          const SvgPaint(shapes: creases, viewBox: Rect.fromLTWH(0, 0, 264, 188), width: 264, height: 188),
                          Center(child: Part('bx-mark', child: c.mark(size: 100, color: c.a.homeInk))),
                        ]),
                      ),
                    ),
                    Positioned(
                      left: -8,
                      top: -8,
                      right: -8,
                      bottom: -8,
                      child: Part('bx-lid',
                          origin: Alignment.bottomLeft,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: c.accent,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [BoxShadow(offset: Offset(0, 18), blurRadius: 34, color: Color.fromRGBO(0, 0, 0, .45))],
                            ),
                            child: Stack(children: [
                              // top 44% of the 232 lid.
                              const Positioned(left: 0, right: 0, top: 232 * .44, height: 30, child: ColoredBox(color: k)),
                              Positioned(right: 16, bottom: 16, child: Opacity(opacity: .9, child: c.mark(size: 30, color: k))),
                            ]),
                          )),
                    ),
                  ]),
                )),
            const SizedBox(height: 40),
            _clip(const EdgeInsets.symmetric(horizontal: 4, vertical: 2), Part('bx-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 58, ls: -.035)))),
            const SizedBox(height: 12),
            Part('bx-tag', child: Line(c.a.tagline, SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: c.muted, ls: .16, height: SplashFonts.normalHeight(SplashFace.grotesk, 13)), upper: true)),
          ]),
        ),
      );
    },
    intro: (c) => [
      Tk('bx-box', const [Kf(o: 0, t: Tf(y: 24, s: .96)), Kf(o: 1, t: Tf())], spring: Spring.snappy),
      Tk('bx-lid', const [
        Kf(t: Tf(), off: 0, ease: Ease.out),
        Kf(t: Tf(x: -4, y: -10, rot: -3, s: 1.02), off: .3, ease: Ease.inOut),
        Kf(t: Tf(x: 360, y: -60, rot: 14, s: 1.02), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 220),
      // scale(.9) translateY(6px): the translate is scaled (6 × .9).
      Tk('bx-mark', const [Kf(o: 0, t: Tf(y: 5.4, s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 470),
      Tk('bx-tag', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 700),
      _snapWord('bx-word', 660, 260),
    ],
  ),

  // 10 — Verified stamp: a verified seal stamps down, its tick draws, an ink
  // ring spreads from the impact, and the name follows.
  SplashDef(
    id: 'shop-verified-stamp',
    cat: 'shopping',
    sub: 'drop',
    name: 'Verified stamp',
    line: 'A verified seal stamps down, its tick draws, an ink ring spreads from the impact, and the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'TRUESOLE', 'tagline': 'Every pair verified'},
    build: (c) {
      final pts = [
        for (var i = 0; i < 32; i++)
          () {
            final r = i.isOdd ? 66 : 74, a = i / 32 * math.pi * 2;
            return '${(80 + r * math.cos(a)).toStringAsFixed(1)},${(80 + r * math.sin(a)).toStringAsFixed(1)}';
          }(),
      ];
      final poly = 'M${pts.join(' L')}z'.replaceAll(',', ' ');
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 184,
            height: 184,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 2; i++)
                Positioned(
                  left: 6,
                  top: 6,
                  right: 6,
                  bottom: 6,
                  child: Part('vs-ring$i', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 4)))),
                ),
              Positioned.fill(
                child: Part('vs-seal',
                    child: Part.builder('vs-tick',
                        builder: (_, v) => SvgPaint(
                              shapes: [
                                SvgShape.path(poly, fill: c.accent, stroke: c.accent, width: 6),
                                SvgShape.circle(80, 80, 52, stroke: c.bg, opacity: .25, width: 2),
                                SvgShape.path('M56 82l16 16 33-36', stroke: c.bg, width: 11),
                              ],
                              drawEach: [1, 1, v.draw],
                              viewBox: const Rect.fromLTWH(0, 0, 160, 160),
                            ))),
              ),
            ]),
          ),
          const SizedBox(height: 34),
          _clip(const EdgeInsets.symmetric(horizontal: 4, vertical: 2), Part('vs-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 60, ls: -.035)))),
          const SizedBox(height: 12),
          Part('vs-tag', child: Line(c.a.tagline, SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: c.muted, ls: .18, height: SplashFonts.normalHeight(SplashFace.grotesk, 13)), upper: true)),
        ]),
      );
    },
    intro: (c) {
      const hit = 240;
      return [
        Tk('vs-seal', [
          Kf(o: 0, t: const Tf(s: 1.6, rot: -14), off: 0, ease: Ease.cb(.5, 0, .9, .5)),
          const Kf(o: 1, t: Tf(s: 1.15, rot: -6), off: .55, ease: Ease.out),
          const Kf(o: 1, t: Tf(s: 1, rot: -6), off: 1),
        ], dur: 340, ease: Ease.linear, delay: 40),
        Tk.draw('vs-tick', dur: 260, ease: Ease.out, delay: hit + 60),
        for (var i = 0; i < 2; i++)
          Tk('vs-ring$i', [const Kf(o: 0, t: Tf(s: 1)), Kf(o: i > 0 ? .5 : .9, t: const Tf(s: 1.03), off: .05), Kf(o: 0, t: Tf(s: i > 0 ? 2.3 : 1.85))],
              dur: 560, ease: Ease.out, delay: hit - 20 + i * 90),
        Tk('vs-tag', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: 560),
        _snapWord('vs-word', 540, 260),
      ];
    },
  ),

  // 11 — Stencil spray: a can sweeps across: the name is sprayed on behind a
  // ragged, grainy edge that leaves soft overspray.
  SplashDef(
    id: 'shop-stencil-spray',
    cat: 'shopping',
    sub: 'drop',
    name: 'Stencil spray',
    line: 'A can sweeps across: the name is sprayed on behind a ragged, grainy edge that leaves soft overspray.',
    uses: const ['brand', 'sale', 'colours'],
    args: const {'brand': 'WILDSTYLE', 'tagline': 'Drops every Friday', 'bg': '#151515', 'accent': '#ff4fa3', 'sale': 'FRI 10:00'},
    build: (c) {
      const wordFs = 58.0;
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('sx-sale',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(border: Border.all(color: c.accent, width: 2), borderRadius: BorderRadius.circular(4)),
                child: Line(c.a.sale ?? c.a.tagline, SplashFonts.grotesk(size: 14, weight: FontWeight.w700, color: c.accent, ls: .18, height: SplashFonts.normalHeight(SplashFace.grotesk, 14))),
              )),
          const SizedBox(height: 20),
          Stack(clipBehavior: Clip.none, children: [
            Positioned(left: -26, top: -22, right: -26, bottom: -22, child: Part('sx-dust', child: CustomPaint(painter: _GrainPainter(c.accent, 3)))),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Part('sx-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: wordFs, ls: -.02))),
            ),
            // The can's part spans the wrap, so translateX(wrap width) is
            // xp: 1 (the HTML reads offsetWidth); the can itself sits at
            // left −75, top 50% − 85 of the 8 + 58 + 8 wrap.
            Positioned.fill(
              child: Part('sx-can',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(
                      left: -75,
                      top: (8 + wordFs + 8) / 2 - 85,
                      width: 150,
                      height: 170,
                      child: CustomPaint(painter: _GrainPainter(c.accent, 7)),
                    ),
                  ])),
            ),
          ]),
        ]),
      );
    },
    intro: (c) {
      const jag = [0.0, 5.0, -3.0, 6.0, 1.0, -4.0, 4.0, -2.0, 7.0, -1.0, 3.0, -5.0, 5.0, 0.0, -3.0, 4.0, 0.0];
      ClipPoly edge(double p) => ClipPoly([
            (const Len(-40), const Len(0)),
            for (var i = 0; i < jag.length; i++) (Len(jag[i], p / 100), Len.pct(i / (jag.length - 1))),
            (const Len(-40), const Len.pct(1)),
          ]);
      final sweep = Ease.cb(.45, .05, .3, 1);
      return [
        Tk('sx-sale', const [Kf(o: 0, t: Tf(y: -6)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: 20),
        Tk('sx-word', const [Kf(o: 0), Kf(o: 1)], dur: 30, ease: Ease.linear, delay: 110),
        Tk('sx-word', [Kf(clip: edge(-14)), Kf(clip: edge(114))], dur: 620, ease: sweep, delay: 110),
        // Overspray runs a little ahead of the paint and stays as a faint halo.
        Tk('sx-dust', [Kf(clip: edge(-6)), Kf(clip: edge(125))], dur: 620, ease: sweep, delay: 110),
        Tk('sx-dust', const [Kf(o: 0, off: 0), Kf(o: .85, off: .2), Kf(o: .85, off: .7), Kf(o: .4, off: 1)], dur: 760, ease: Ease.linear, delay: 110),
        Tk('sx-can', const [Kf(t: Tf()), Kf(t: Tf(xp: 1))], dur: 620, ease: sweep, delay: 110),
        Tk('sx-can', const [Kf(o: 0, off: 0), Kf(o: 1, off: .12), Kf(o: 1, off: .78), Kf(o: 0, off: 1)], dur: 700, ease: Ease.linear, delay: 110),
      ];
    },
  ),

  // 12 — Stroke draw: one bold brand stroke whips on at full speed and the
  // wordmark snaps in beside it.
  SplashDef(
    id: 'shop-stroke-draw',
    cat: 'shopping',
    sub: 'drop',
    name: 'Stroke draw',
    line: 'One bold brand stroke whips on at full speed and the wordmark snaps in beside it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'VELOX', 'tagline': 'Drops every Friday'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Part('sd-svg',
              child: Part.builder('sd-stroke',
                  builder: (_, v) => SvgPaint(
                        shapes: [SvgShape.path('M10 84L44 18L66 66L112 8', stroke: c.accent, width: 17)],
                        viewBox: const Rect.fromLTWH(0, 0, 120, 100),
                        width: 100,
                        height: 84,
                        draw: v.draw,
                      ))),
          const SizedBox(width: 16),
          _clip(const EdgeInsets.fromLTRB(2, 4, 6, 4), Part('sd-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 66, ls: -.03)))),
        ]),
        const SizedBox(height: 18),
        Part('sd-tag', child: Line(c.a.tagline, SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: c.muted, ls: .2, height: SplashFonts.normalHeight(SplashFace.grotesk, 13)), upper: true)),
      ]),
    ),
    intro: (c) => [
      Tk.draw('sd-stroke', dur: 380, ease: Ease.cb(.7, 0, .15, 1), delay: 40),
      Tk('sd-svg', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(x: -5), off: .3, ease: Ease.out), Kf(t: Tf())], dur: 260, ease: Ease.linear, delay: 430),
      Tk('sd-word', const [Kf(o: 0, t: Tf(xp: -.6, skewX: -12)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.emphasized, delay: 430),
      Tk('sd-tag', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: 400),
    ],
  ),
];

/// Door countdown: `sale` "10 min" → the numbers [40, 30, 20, 10] and "min";
/// no number → no countdown, the whole sale as the unit.
(List<int>, String) _countdown(String? sale) {
  final m = RegExp(r'(\d+)\s*(.*)').firstMatch(sale ?? '');
  if (m == null) return (const [], sale ?? '');
  final n = int.parse(m.group(1)!);
  return ([n + 30, n + 20, n + 10, n], m.group(2)!);
}

/// The receipt's torn bottom edge: `polygon(0 0, 100% 0, 100% calc(100% −
/// 8px), 17 teeth…, 0 calc(100% − 8px))`.
class _ZigClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    final h = s.height;
    return Path()
      ..addPolygon([
        Offset.zero,
        Offset(s.width, 0),
        Offset(s.width, h - 8),
        for (var i = 0; i < 17; i++) Offset(s.width * (100 - (i + .5) * 100 / 17) / 100, i.isOdd ? h - 8 : h),
        Offset(0, h - 8),
      ], true);
  }

  @override
  bool shouldReclip(_ZigClipper old) => false;
}

/// `border-bottom: 2px dotted` on a flex spacer (16 tall, moved up 4 px):
/// 2 px dots on a 4 px pitch, at y 10–12.
class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    final n = (size.width / 4).floor();
    if (n <= 0) return;
    final pitch = size.width / n;
    for (var i = 0; i < n; i++) {
      canvas.drawRect(Rect.fromLTWH(i * pitch + (pitch - 2) / 2, size.height - 6, 2, 2), p);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter o) => o.color != color;
}

/// The spray grain: the HTML thresholds SVG fractal noise (feTurbulence,
/// baseFrequency 1.3 — about one cell per pixel) into accent specks, under a
/// `radial-gradient(closest-side, #000 35%, transparent)` mask. Here: fixed
/// per-pixel noise with the same threshold (alpha = 4.2·n − 2.15 on a noise
/// value n around .5) and the same mask, drawn as 1 px points in alpha bands.
class _GrainPainter extends CustomPainter {
  _GrainPainter(this.color, this.seed);
  final Color color;
  final int seed;

  static const _bands = 12;
  static const _sd = .12;
  static final Map<String, List<Float32List>> _cache = {};

  static List<Float32List> _build(int w, int h, int seed) {
    final rnd = math.Random(seed);
    final bands = List.generate(_bands, (_) => <double>[]);
    final rx = w / 2, ry = h / 2;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        // A noise value around .5 (sum of three uniforms → near-normal).
        final n = .5 + (rnd.nextDouble() + rnd.nextDouble() + rnd.nextDouble() - 1.5) * (_sd / .5);
        var a = (4.2 * n - 2.15).clamp(0.0, 1.0);
        if (a <= 0) continue;
        final dx = (x + .5 - rx) / rx, dy = (y + .5 - ry) / ry;
        final d = math.sqrt(dx * dx + dy * dy);
        final m = d <= .35 ? 1.0 : (d >= 1 ? 0.0 : 1 - (d - .35) / .65);
        a *= m;
        if (a <= .5 / _bands) continue;
        final b = math.min(_bands - 1, (a * _bands).floor());
        bands[b]
          ..add(x + .5)
          ..add(y + .5);
      }
    }
    return [for (final b in bands) Float32List.fromList(b)];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width.round(), h = size.height.round();
    if (w <= 0 || h <= 0) return;
    final bands = _cache.putIfAbsent('$seed:$w:$h', () => _build(w, h, seed));
    for (var b = 0; b < _bands; b++) {
      if (bands[b].isEmpty) continue;
      canvas.drawRawPoints(
          ui.PointMode.points,
          bands[b],
          Paint()
            ..color = color.withValues(alpha: color.a * (b + .5) / _bands)
            ..strokeWidth = 1
            ..strokeCap = StrokeCap.butt);
    }
  }

  @override
  bool shouldRepaint(_GrainPainter o) => o.color != color || o.seed != seed;
}
