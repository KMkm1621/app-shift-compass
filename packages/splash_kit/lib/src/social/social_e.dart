// Social splashes E (variants/soc-e.js) — audio, creators, professional
// networks and the feed. Creators may be a little playful; the professional
// set stays calm (ease-out, no bounce). Every mark here is drawn for this kit.
import 'dart:math' as math;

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

// ---- Local helpers (the soc-e.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// `../../shop/v2/img/avatarN.webp` → the package's avatars.

/// `.sp-col` gap [gap]: [kids] stacked and centred.
Widget _col(double gap, List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
    ]);

/// The name (`.sp-word`, [size]) over the tagline, gap 12.
Widget _title(SplashCtx c, String pre, double size) => _col(12, [
      Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]);

/// soc-e.js `blurIn` (default 360 ms, dy 10) and `fadeUp` (default 300, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 10]) => Moves.blurIn(part, delay, dur, dy);
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

final List<SplashDef> socialE = [
  // 1 — Disc spin-up [audio] ---------------------------------------------------
  SplashDef(
    id: 'soc-disc-spin',
    cat: 'social',
    sub: 'audio',
    name: 'Disc spin-up',
    line: 'A record spins up, turns twice and eases to a calm stop on its label; the name rises beneath it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sidetrack', 'tagline': 'Shows worth staying up for', 'mark': 'wave', 'bg': '#221f2a', 'ink': '#f6efe3', 'accent': '#e8693c', 'muted': '#b9b0a4'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      const black = Color(0xFF111015);
      return Center(
        child: _col(30, [
          Part('ds-disc',
              child: SizedBox(
                width: 212,
                height: 212,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 6,
                    top: 6,
                    width: 200,
                    height: 200,
                    child: OuterShadow(oval: true, shadows: [cssShadow(0, 22, 44, const Color.fromRGBO(0, 0, 0, .45))]),
                  ),
                  Positioned(
                    left: 6,
                    top: 6,
                    width: 200,
                    height: 200,
                    child: Part('ds-rot',
                        child: Stack(clipBehavior: Clip.none, children: [
                          SvgPaint(viewBox: vb, width: 200, height: 200, shapes: [
                            const SvgShape.circle(100, 100, 99, fill: black),
                            for (final r in const [90.0, 83.0, 76.0, 69.0, 62.0, 55.0, 48.0]) SvgShape.circle(100, 100, r, stroke: _white, width: 1, opacity: r % 2 == 1 ? .05 : .09),
                            SvgShape.circle(100, 100, 38, fill: c.accent),
                          ]),
                          Positioned(left: 78, top: 78, child: c.mark(size: 44, color: const Color(0xFF221F2A))),
                          const Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(100, 100, 3.5, fill: black)])),
                        ])),
                  ),
                  const Positioned(
                    left: 6,
                    top: 6,
                    width: 200,
                    height: 200,
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path('M100 100 L30 30 A99 99 0 0 1 72 6 Z', fill: _white, opacity: .06),
                      SvgShape.path('M100 100 L170 170 A99 99 0 0 1 128 194 Z', fill: _white, opacity: .05),
                    ]),
                  ),
                ]),
              )),
          _title(c, 'ds', 48),
        ]),
      );
    },
    intro: (c) => [
      Tk('ds-disc', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      // Spins up (slow start), turns twice, eases out to rest: 720°, upright.
      Tk('ds-rot', const [Kf(t: Tf()), Kf(t: Tf(rot: 720))], dur: 900, ease: Ease.cb(.5, 0, .16, 1)),
      _blurIn('ds-word', 560, 380),
      _fadeUp('ds-tag', 640, 300, 6),
    ],
  ),

  // 2 — Spotlight [creators] ---------------------------------------------------
  SplashDef(
    id: 'soc-spotlight',
    cat: 'social',
    sub: 'creators',
    name: 'Spotlight',
    line: 'A soft pool of stage light sweeps in from the left and uncovers the star mark and the name as it passes.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Encore', 'tagline': 'Front row with the creators you love', 'mark': 'star', 'bg': '#100b20', 'ink': '#ffffff', 'accent': '#ffb547', 'muted': '#b9b2cc'},
    build: (c) => Stack(fit: StackFit.expand, children: [
      StageBox(children: [
        Positioned(
          left: 5,
          top: 228,
          width: 380,
          height: 380,
          child: Part('sl-light',
              child: RadialGlow(
                colors: [cmix(c.accent, .24, transparent), cmix(c.accent, .08, transparent), c.accent.withValues(alpha: 0)],
                stops: const [0, .6, 1],
              )),
        ),
      ]),
      Center(
        child: Part('sl-lock',
            child: _col(20, [
              Part('sl-mark', child: c.mark(size: 72, color: c.accent)),
              _title(c, 'sl', 54),
            ])),
      ),
    ]),
    intro: (c) {
      final sweep = Ease.cb(.3, .6, .25, 1);
      return [
        Tk('sl-light', [
          const Kf(o: 0, t: Tf(x: -300, s: .9), off: 0, ease: Ease.out),
          Kf(o: 1, t: const Tf(x: -200, s: .94), off: .18, ease: sweep),
          const Kf(o: 1, t: Tf(), off: 1),
        ], dur: 860, ease: Ease.linear),
        // The lockup is uncovered left to right just behind the light's centre.
        Tk('sl-lock', const [
          Kf(clip: ClipInset(Len(-20), Len.pct(1), Len(-20), Len(0))),
          Kf(clip: ClipInset(Len(-20), Len.pct(0), Len(-20), Len(0))),
        ], dur: 620, ease: sweep, delay: 150),
        Tk('sl-word', const [Kf(blur: 5, o: 0), Kf(blur: 0, o: 1)], dur: 520, ease: Ease.out, delay: 300),
        Tk('sl-mark', const [Kf(t: Tf(rot: -18, s: .9)), Kf(t: Tf())], dur: 620, ease: Ease.out, delay: 200),
        _fadeUp('sl-tag', 620, 320, 6),
      ];
    },
  ),

  // 3 — Badge unlock [creators] ------------------------------------------------
  SplashDef(
    id: 'soc-badge-unlock',
    cat: 'social',
    sub: 'creators',
    name: 'Badge unlock',
    line: 'A gold tier badge turns in on its axis, one light shimmer crosses it, and the name settles below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Fanhall', 'tagline': 'Members get closer', 'mark': 'star', 'bg': '#1c1338', 'ink': '#ffffff', 'accent': '#c6a2ff', 'muted': '#bdb3d6', 'gold': '#e3a945'},
    build: (c) {
      const hex = 'M70 4 132 40V112L70 148 8 112V40Z', inner = 'M70 20 118 48V104L70 132 22 104V48Z';
      final gold = c.a.color('gold') ?? const Color(0xFFF2C46D);
      const brown = Color(0xFF5A3300);
      return Center(
        child: _col(30, [
          Part('bu-badge',
              child: SizedBox(
                width: 140,
                height: 152,
                child: Stack(clipBehavior: Clip.none, children: [
                  SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 140, 152), width: 140, height: 152, shapes: [
                    SvgShape.path(hex,
                        gradient: SvgGradient([cmix(gold, .7, _white), gold, cmix(gold, .72, const Color(0xFF6B3D00))], stops: const [0, .55, 1], x2: 1, y2: 1),
                        stroke: cmix(gold, .6, brown),
                        width: 2),
                    SvgShape.path(inner, stroke: cmix(gold, .55, brown), opacity: .55, width: 2),
                  ]),
                  Positioned(left: 40, top: 46, child: c.mark(size: 60, color: const Color(0xFF4A2D05))),
                  Positioned.fill(
                    child: ShapeClip(
                      ClipPoly.pct(const [(.5, .026), (.943, .263), (.943, .737), (.5, .974), (.057, .737), (.057, .263)]),
                      child: ClipRect(
                        child: Stack(clipBehavior: Clip.none, children: [
                          Positioned(
                            left: 0,
                            width: 140,
                            top: -15.2,
                            bottom: -15.2,
                            child: Part('bu-shine',
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: cssLinear(105, const Size(140, 182.4), [_white.withValues(alpha: 0), _white.withValues(alpha: .3), _white.withValues(alpha: 0)], const [.34, .5, .66]),
                                  ),
                                )),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ]),
              )),
          _title(c, 'bu', 50),
        ]),
      );
    },
    intro: (c) => [
      // The parent's perspective: 700px (origin at the badge's centre).
      Tk('bu-badge', const [
        Kf(o: 0, t: Tf(persp: 700, rotY: -110, rot: -10, s: .86), off: 0, ease: Ease.linear),
        Kf(o: 1, t: Tf(persp: 700, rotY: -70, rot: -7, s: .9), off: .18, ease: Ease.out),
        Kf(o: 1, t: Tf(persp: 700), off: 1),
      ], dur: 680, ease: Ease.linear),
      Tk('bu-shine', const [Kf(t: Tf(xp: -1.1)), Kf(t: Tf(xp: 1.1))], dur: 440, ease: Ease.inOut, delay: 540),
      _blurIn('bu-word', 520, 380),
      _fadeUp('bu-tag', 600, 300, 6),
    ],
  ),

  // 4 — Signature [creators] ---------------------------------------------------
  SplashDef(
    id: 'soc-signature',
    cat: 'social',
    sub: 'creators',
    name: 'Signature',
    line: 'A pen scrawls a quick signature; it melts into the name in the brand font and leaves its swash underneath.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Signed', 'tagline': 'Notes straight from the creators you follow', 'mark': 'spark', 'bg': '#f6f0e6', 'ink': '#1f1a2e', 'accent': '#c8432b', 'muted': '#6b6375'},
    build: (c) {
      const scrawl = 'M22 84C34 30 62 22 58 62S44 108 76 74C96 50 104 42 112 64S124 96 146 62C158 44 168 48 170 68S182 94 204 60C216 42 230 46 232 66S246 90 276 58';
      const vb = Rect.fromLTWH(0, 0, 300, 130);
      return StageBox(children: [
        Positioned(
          left: 45,
          top: 344,
          width: 300,
          height: 130,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part.builder('sg-scrawl', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(scrawl, stroke: c.ink, width: 3.2)]))),
            Positioned.fill(
              child: Part.builder('sg-swash', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M52 112C122 100 196 98 252 90', stroke: c.accent, width: 3.2)])),
            ),
          ]),
        ),
        Positioned(left: 0, right: 0, top: 384, child: Part('sg-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 56)))),
        Positioned(left: 24, right: 24, top: 472, child: Part('sg-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
      ]);
    },
    intro: (c) {
      final write = Ease.cb(.45, .05, .55, .95);
      return [
        Moves.draw('sg-scrawl', 0, 560, write),
        Tk('sg-scrawl', const [Kf(o: 1, blur: 0), Kf(o: 0, blur: 4)], dur: 260, ease: Ease.out, delay: 520),
        Moves.draw('sg-swash', 480, 300, Ease.out),
        // The name writes on behind the pen, then sharpens into the brand font.
        Tk('sg-word', const [
          Kf(o: 0, clip: ClipInset(Len(-10), Len.pct(1), Len(-14), Len(0)), blur: 5),
          Kf(o: 1, clip: ClipInset(Len(-10), Len.pct(0), Len(-14), Len(0)), blur: 0),
        ], dur: 420, ease: Ease.out, delay: 470),
        _fadeUp('sg-tag', 640, 300, 6),
      ];
    },
  ),

  // 5 — Token drop [creators] --------------------------------------------------
  SplashDef(
    id: 'soc-token-drop',
    cat: 'social',
    sub: 'creators',
    name: 'Token drop',
    line: 'A star token falls into a glass jar of tokens, lands with a small squash, and the name rises below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cheerjar', 'tagline': 'Back the creators you love', 'mark': 'star', 'bg': '#fff1e3', 'ink': '#2b1533', 'accent': '#ff6b3d', 'muted': '#6e5a6e'},
    build: (c) {
      const rim = Color(0xFF7A1D00);
      Widget coin(double r) => Transform.rotate(
            angle: r * math.pi / 180,
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
              child: Stack(fit: StackFit.expand, children: [
                // CSS order: the first inset shadow is on top.
                Positioned.fill(child: InsetShadow(color: cmix(c.accent, .8, rim), y: -6, oval: true)),
                Positioned.fill(child: InsetShadow(color: cmix(c.accent, .7, rim), spread: 4, oval: true)),
                Center(child: c.mark(size: 24, color: const Color(0xFFFFF7EF))),
              ]),
            ),
          );
      Widget token(double x, double y, double r, [String? part]) => Positioned(
            left: x,
            top: y,
            width: 46,
            height: 46,
            child: part == null ? coin(r) : Part(part, origin: Alignment.bottomCenter, child: coin(r)),
          );
      const glass = 'M30 36Q30 28 38 28H142Q150 28 150 36V170Q150 196 124 196H56Q30 196 30 170Z';
      const vb = Rect.fromLTWH(0, 0, 180, 200);
      return Center(
        child: _col(28, [
          Part('tj-jar',
              origin: Alignment.bottomCenter,
              child: SizedBox(
                width: 180,
                height: 200,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(glass, fill: cmix(c.ink, .06, transparent))])),
                  token(44, 146, -12),
                  token(90, 148, 8),
                  token(66, 112, 18),
                  token(72, 66, 0, 'tj-drop'),
                  Positioned.fill(
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path(glass, stroke: c.ink, width: 4),
                      SvgShape.rect(22, 18, 136, 14, rx: 7, fill: c.ink),
                      const SvgShape.path('M46 52V150', stroke: _white, opacity: .75, width: 5),
                    ]),
                  ),
                ]),
              )),
          _title(c, 'tj', 50),
        ]),
      );
    },
    intro: (c) => [
      _fadeUp('tj-jar', 0, 320, 14),
      Tk('tj-drop', const [Kf(o: 0), Kf(o: 1)], dur: 90, ease: Ease.linear, delay: 150),
      // Falls from above the jar, squashes once on the pile, and settles.
      Tk('tj-drop', const [
        Kf(t: Tf(y: -250, rot: -30), off: 0, ease: Ease.fall),
        Kf(t: Tf(), off: .62, ease: Ease.out),
        Kf(t: Tf(y: 2, sx: 1.12, sy: .86), off: .76, ease: Ease.out),
        Kf(t: Tf(), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 150),
      Tk('tj-jar', const [Kf(t: Tf(), off: 0, ease: Ease.out), Kf(t: Tf(sx: 1.02, sy: .975), off: .4, ease: Ease.out), Kf(t: Tf(), off: 1)],
          dur: 300, ease: Ease.linear, delay: 545, add: true),
      _blurIn('tj-word', 600, 360),
      _fadeUp('tj-tag', 680, 290, 6),
    ],
  ),

  // 6 — Chain link [pro] -------------------------------------------------------
  SplashDef(
    id: 'soc-chain-link',
    cat: 'social',
    sub: 'pro',
    name: 'Chain link',
    line: 'Two chain links slide in from either side and interlock in the centre; the name settles calmly beneath.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Linkfield', 'tagline': 'Work with people you trust', 'mark': 'monogram', 'bg': '#0e2a44', 'ink': '#ffffff', 'accent': '#7cc4ff', 'muted': '#a9bed3'},
    build: (c) {
      const vb = Rect.fromLTWH(-130, -50, 260, 100);
      Widget link(double x, Color col) => SvgPaint(viewBox: vb, width: 260, height: 100, shapes: [SvgShape.rect(x, -32, 120, 64, rx: 32, stroke: col, width: 12)]);
      return Center(
        child: _col(40, [
          SizedBox(
            width: 260,
            height: 100,
            child: Stack(clipBehavior: Clip.none, children: [
              Part('cl-a', child: link(-98, c.ink)),
              Part('cl-b', child: link(-22, c.accent)),
              // clipPath circle (0, -30) r 16 in the viewBox = (130, 20) here;
              // the clip stays put while the link inside it slides.
              ShapeClip(const ClipCircle(Len(16), cx: Len(130), cy: Len(20)), child: Part('cl-a2', child: link(-98, c.ink))),
            ]),
          ),
          _title(c, 'cl', 50),
        ]),
      );
    },
    intro: (c) {
      Tk slide(String part, double dx, num delay) => Tk(part, [
            Kf(o: 0, t: Tf(x: dx), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: dx * .55), off: .25, ease: Ease.drawer),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 640, ease: Ease.linear, delay: delay);
      return [
        slide('cl-a', -90, 0),
        slide('cl-a2', -90, 0),
        slide('cl-b', 90, 40),
        _blurIn('cl-word', 540, 380),
        _fadeUp('cl-tag', 620, 300, 6),
      ];
    },
  ),

  // 7 — Org grow [pro] ---------------------------------------------------------
  SplashDef(
    id: 'soc-org-grow',
    cat: 'social',
    sub: 'pro',
    name: 'Org grow',
    line: 'An org chart branches downward level by level, then folds into its centre and becomes the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Rootline', 'tagline': 'Your whole team, mapped', 'mark': 'monogram', 'bg': '#f2f5f9', 'ink': '#13263f', 'accent': '#2f6fde', 'muted': '#56657a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 300, 200);
      final line = cmix(c.ink, .32, transparent);
      Widget node(String part, double x, double y, double r, Color fill) => Positioned(
            left: x - r,
            top: y - r,
            width: 2 * r,
            height: 2 * r,
            child: Part(part,
                child: SvgPaint(viewBox: Rect.fromLTWH(0, 0, 2 * r, 2 * r), shapes: [SvgShape.circle(r, r, r, fill: fill, stroke: c.accent, width: 3.5)])),
          );
      return StageBox(children: [
        Positioned(
          left: 45,
          top: 250,
          width: 300,
          height: 260,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 0,
              top: 0,
              width: 300,
              height: 200,
              child: Part('og-lines',
                  child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                    Part.builder('og-l1',
                        builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M150 34V57M80 57H220M80 57V82M220 57V82', stroke: line, width: 2.5)])),
                    Part.builder('og-l2',
                        builder: (_, v) => SvgPaint(
                              viewBox: vb,
                              draw: v.draw,
                              shapes: [SvgShape.path('M80 108V132M40 132H120M40 132V159M120 132V159M220 108V132M180 132H260M180 132V159M260 132V159', stroke: line, width: 2.5)],
                            )),
                  ])),
            ),
            node('og-root', 150, 20, 14, c.accent),
            for (var i = 0; i < _ogL2.length; i++) node('og-2-$i', _ogL2[i].$1, _ogL2[i].$2, 12, _white),
            for (var i = 0; i < _ogL3.length; i++) node('og-3-$i', _ogL3[i].$1, _ogL3[i].$2, 10, _white),
            Positioned(left: 104, top: 49, child: Part('og-mark', child: c.mark(size: 92, color: c.accent))),
            Positioned(left: 0, right: 0, top: 166, child: _title(c, 'og', 48)),
          ]),
        ),
      ]);
    },
    intro: (c) {
      const cx = 150.0, cy = 95.0, end = 840;
      Tk nodeAnim(String part, (double, double) at0, int at) {
        final dx = cx - at0.$1, dy = cy - at0.$2;
        const s = 620;
        double o(num t) => toFixed(t / (end - at), 3);
        return Tk(part, [
          const Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: 1, t: const Tf(), off: o(140), ease: Ease.linear),
          Kf(o: 1, t: const Tf(), off: o(math.max(140, s - at)), ease: Ease.inOut),
          Kf(o: 0, t: Tf(x: dx, y: dy, s: .5), off: 1),
        ], dur: end - at, ease: Ease.linear, delay: at);
      }

      return [
        nodeAnim('og-root', (150, 20), 0),
        Moves.draw('og-l1', 90, 220, Ease.out),
        for (var i = 0; i < _ogL2.length; i++) nodeAnim('og-2-$i', _ogL2[i], 240),
        Moves.draw('og-l2', 300, 220, Ease.out),
        for (var i = 0; i < _ogL3.length; i++) nodeAnim('og-3-$i', _ogL3[i], 430 + i * 25),
        Tk('og-lines', const [Kf(o: 1), Kf(o: 0)], dur: 200, ease: Ease.out, delay: 600),
        Tk('og-mark', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 680),
        _fadeUp('og-word', 700, 280),
        _fadeUp('og-tag', 740, 250, 6),
      ];
    },
  ),

  // 8 — Profile card [pro] -----------------------------------------------------
  SplashDef(
    id: 'soc-profile-card',
    cat: 'social',
    sub: 'pro',
    name: 'Profile card',
    line: 'A profile card slides up; the photo appears, its completion ring closes and the details fill in line by line.',
    uses: const ['brand', 'tagline', 'colours', 'avatar'],
    args: const {'brand': 'Folio', 'tagline': 'Your work, in one place', 'mark': 'monogram', 'bg': '#1d3a33', 'ink': '#ffffff', 'accent': '#86e3c3', 'muted': '#a9c4bb'},
    build: (c) {
      Widget bar(String part, double w, double h, Color bg) => Part(part,
          origin: Alignment.centerLeft,
          child: SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(h / 2)))));
      const ringVb = Rect.fromLTWH(0, 0, 76, 76);
      const pill = Color(0xFFD6F3E8);
      return Center(
        child: _col(36, [
          Part('pc-card',
              child: Container(
                width: 280,
                height: 156,
                decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(22), boxShadow: [cssShadow(0, 24, 48, const Color.fromRGBO(0, 0, 0, .3))]),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 22,
                    top: 22,
                    width: 76,
                    height: 76,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(left: 6, top: 6, width: 64, height: 64, child: Part('pc-av', child: ClipOval(child: c.avatar(0, 64)))),
                      // The SVG is turned −90°: both circles start at 12 o'clock.
                      const Positioned.fill(child: SvgPaint(viewBox: ringVb, shapes: [SvgShape.circle(38, 38, 36, stroke: Color(0xFFE3ECE8), width: 3.5, start: -90)])),
                      Positioned.fill(
                        child: Part.builder('pc-ring',
                            builder: (_, v) => SvgPaint(viewBox: ringVb, draw: v.draw, shapes: const [SvgShape.circle(38, 38, 36, stroke: Color(0xFF1F8F6C), width: 3.5, start: -90)])),
                      ),
                    ]),
                  ),
                  Positioned(
                    left: 116,
                    top: 34,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      bar('pc-b1', 120, 14, const Color(0xFF1B2A26)),
                      const SizedBox(height: 12),
                      bar('pc-b2', 88, 10, const Color(0xFFC5D2CD)),
                    ]),
                  ),
                  Positioned(
                    left: 22,
                    right: 22,
                    bottom: 20,
                    child: Row(mainAxisSize: MainAxisSize.max, children: [
                      bar('pc-p0', 72, 24, pill),
                      const SizedBox(width: 8),
                      bar('pc-p1', 60, 24, pill),
                      const SizedBox(width: 8),
                      bar('pc-p2', 82, 24, pill),
                    ]),
                  ),
                ]),
              )),
          _title(c, 'pc', 52),
        ]),
      );
    },
    intro: (c) {
      Tk grow(String part, num delay, [int dur = 280]) => Tk(part, const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: dur, ease: Ease.out, delay: delay);
      return [
        Tk('pc-card', const [Kf(o: 0, t: Tf(y: 56)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.drawer),
        Tk('pc-av', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 200),
        Moves.draw('pc-ring', 260, 460, Ease.out),
        grow('pc-b1', 320),
        grow('pc-b2', 380),
        for (var i = 0; i < 3; i++) grow('pc-p$i', 440 + i * 50, 260),
        _blurIn('pc-word', 580, 360),
        _fadeUp('pc-tag', 660, 300, 6),
      ];
    },
  ),

  // 9 — Degrees [pro] ----------------------------------------------------------
  SplashDef(
    id: 'soc-degrees',
    cat: 'social',
    sub: 'pro',
    name: 'Degrees',
    line: 'Three rings ripple out from the logo, labelled 1st, 2nd and 3rd, with a person on each; then the name.',
    uses: const ['brand', 'tagline', 'mark', 'degrees', 'colours', 'avatar'],
    args: const {
      'brand': 'Circlework',
      'tagline': 'Meet people through people',
      'mark': 'monogram',
      'bg': '#f4f1ea',
      'ink': '#1d2433',
      'accent': '#3555c8',
      'muted': '#5d6271',
      'degrees': ['1st', '2nd', '3rd'],
    },
    build: (c) {
      const rs = [64.0, 100.0, 136.0], cx = 195.0, cy = 326.0;
      const lab = -52 * math.pi / 180;
      final avA = [for (final d in const [158, 38, 212]) d * math.pi / 180];
      final deg = ((c.a['degrees'] as List?) ?? const ['1st', '2nd', '3rd']).map((e) => '$e').toList();
      const ringPct = [.70, .42, .26];
      return StageBox(children: [
        for (var i = 0; i < 3; i++)
          Positioned(
            left: cx - rs[i],
            top: cy - rs[i],
            width: 2 * rs[i],
            height: 2 * rs[i],
            child: Part('dg-ring$i',
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.accent, ringPct[i], transparent), width: i > 0 ? 1.5 : 2)),
                )),
          ),
        for (var i = 0; i < 3; i++)
          Positioned(
            left: cx + rs[i] * math.cos(avA[i]) - 17,
            top: cy + rs[i] * math.sin(avA[i]) - 17,
            width: 34,
            height: 34,
            child: Part('dg-av$i',
                child: DecoratedBox(
                  decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: c.bg, spreadRadius: 3)]),
                  child: ClipOval(child: c.avatar(i, 34)),
                )),
          ),
        for (var i = 0; i < 3; i++)
          Positioned(
            left: cx + rs[i] * math.cos(lab) - 20,
            top: cy + rs[i] * math.sin(lab) - 11,
            width: 40,
            height: 22,
            child: Part('dg-lab$i',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(11)),
                  child: Center(child: Line(i < deg.length ? deg[i] : '', SplashFonts.sans(size: 12, weight: FontWeight.w600, color: _white, height: 22 / 12))),
                )),
          ),
        Positioned(left: cx - 38, top: cy - 38, child: Part('dg-mark', child: c.mark(size: 76))),
        Positioned(left: 0, right: 0, top: cy + 136 + 28, child: _title(c, 'dg', 46)),
      ]);
    },
    intro: (c) => [
      Tk('dg-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
      for (var i = 0; i < 3; i++) ...[
        Tk('dg-ring$i', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 110 + i * 120),
        Tk('dg-av$i', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 110 + i * 120 + 180),
        Tk('dg-lab$i', const [Kf(o: 0, t: Tf(y: 4)), Kf(o: 1, t: Tf())], dur: 280, ease: Ease.out, delay: 110 + i * 120 + 220),
      ],
      _blurIn('dg-word', 620, 360),
      _fadeUp('dg-tag', 700, 280, 6),
    ],
  ),

  // 10 — Mention ring [feed] ---------------------------------------------------
  SplashDef(
    id: 'soc-mention-ring',
    cat: 'social',
    sub: 'feed',
    name: 'Mention ring',
    line: 'A ring draws round the initial and finishes in a small tail, like a mention bubble; a dot lands, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mentio', 'tagline': 'Hear it from your people first', 'mark': 'chat', 'bg': '#fbfaf6', 'ink': '#15171c', 'accent': '#5b54e8', 'muted': '#5c5f68'},
    build: (c) {
      // Circle centre (80,70) r 54; the tail leaves between 115° and 155°.
      String p(double deg) => [80 + 54 * math.cos(deg * math.pi / 180), 70 + 54 * math.sin(deg * math.pi / 180)].map((v) => v.toStringAsFixed(1)).join(' ');
      final ring = 'M${p(115)}A54 54 0 1 0 ${p(155)}L22 134Z';
      final b = c.a.brand.trim();
      final letter = b.isEmpty ? '' : b.characters.first.toUpperCase();
      final dx = toFixed(80 + 54 * math.cos(-45 * math.pi / 180)), dy = toFixed(70 + 54 * math.sin(-45 * math.pi / 180));
      return Center(
        child: _col(30, [
          SizedBox(
            width: 160,
            height: 150,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part.builder('mr-ring',
                    builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 160, 150), draw: v.draw, shapes: [SvgShape.path(ring, stroke: c.accent, width: 7)])),
              ),
              // <text x=80 y=90 text-anchor=middle>, scaled about its own box
              // (transform-box: fill-box).
              SvgText(letter, x: 80, y: 90, style: SplashFonts.display(size: 58, weight: FontWeight.w600, color: c.ink), wrap: (t) => Part('mr-l', child: t)),
              Positioned(
                left: dx - 11,
                top: dy - 11,
                width: 22,
                height: 22,
                child: Part('mr-dot',
                    child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 22, 22), shapes: [SvgShape.circle(11, 11, 11, fill: c.accent, stroke: c.bg, width: 4)])),
              ),
            ]),
          ),
          _title(c, 'mr', 52),
        ]),
      );
    },
    intro: (c) => [
      Moves.draw('mr-ring', 0, 560, Ease.cb(.5, 0, .25, 1)),
      Tk('mr-l', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 220),
      Tk('mr-dot', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 520),
      _blurIn('mr-word', 580, 360),
      _fadeUp('mr-tag', 660, 300, 6),
    ],
  ),
];

/// soc-org-grow's second and third levels (x, y in the 300 × 200 tree).
const _ogL2 = [(80.0, 95.0), (220.0, 95.0)];
const _ogL3 = [(40.0, 170.0), (120.0, 170.0), (180.0, 170.0), (260.0, 170.0)];
