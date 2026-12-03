// Finance splashes E (variants/fin-e.js) — insurance, lending, business
// finance, remittance. Finance is a calm category: no bounce, no balances,
// no real flags — only drawn, abstract shapes in each brand's own palette.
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

// ---- Local helpers (the fin-e.js helpers) ------------------------------------

const _white = Color(0xFFFFFFFF);

/// A colour faded out (a CSS gradient stop to `transparent` interpolates
/// premultiplied, i.e. towards the neighbour at alpha 0).
Color _clear(Color c) => c.withValues(alpha: 0);

/// `.sp-col` gap [gap]: [kids] stacked and centred.
Widget _col(double gap, List<Widget> kids) => Column(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < kids.length; i++) ...[if (i > 0) SizedBox(height: gap), kids[i]],
    ]);

/// `title(c, pre, {size, cls, gap})`: the name over the tagline.
Widget _title(SplashCtx c, String pre, {double size = 44, SplashFace face = SplashFace.display, double gap = 10}) {
  final style = switch (face) {
    SplashFace.display => SplashFonts.word(c.ink, size: size),
    SplashFace.sans => SplashFonts.wordSans(c.ink, size: size),
    SplashFace.grotesk => SplashFonts.wordGrotesk(c.ink, size: size),
  };
  return _col(gap, [
    Part('$pre-word', child: Line(c.a.brand, style)),
    Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
  ]);
}

/// `finale(c, pre, delay)`: the name rises, the tagline 60 ms after.
List<Tk> _finale(String pre, num delay) => [
      Moves.fadeUp('$pre-word', delay, 320, 10),
      Moves.fadeUp('$pre-tag', delay + 60, 280, 6),
    ];

Widget _box(Color color, double r) => DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r)));
Widget _dot(Color color, {List<BoxShadow>? shadow}) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow));

final List<SplashDef> financeE = [
  // ===================== INSURANCE ============================================

  // 1 — Lifeline: a heartbeat traces across, calms into a flat line, and the
  // shield settles in its centre.
  SplashDef(
    id: 'fin-lifeline',
    cat: 'finance',
    sub: 'insurance',
    name: 'Lifeline',
    line: 'A heartbeat traces across the screen, calms into a flat line, and the shield settles in its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Evenkeel', 'tagline': 'Cover that keeps you steady', 'mark': 'shield', 'bg': '#e9f2ef', 'ink': '#0f2f2b', 'accent': '#1d8574', 'muted': '#48655f', 'homeBg': '#f7fbfa', 'homeInk': '#0f2f2b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 342, 120);
      const beat = 'M0 60H92L104 60L116 24L130 98L142 34L154 60H186L194 48L202 72L208 60H342';
      return Center(
        child: _col(34, [
          SizedBox(
            width: 342,
            height: 120,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: Part('ll-flat', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M0 60H128M214 60H342', stroke: c.accent, width: 3)]))),
              Positioned.fill(
                child: Part.builder('ll-beat', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(beat, stroke: c.accent, width: 3)])),
              ),
              Positioned(
                left: 171 - 36,
                top: 60 - 36,
                width: 72,
                height: 72,
                child: Part('ll-mark',
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: c.bg, border: Border.all(color: c.accent, width: 3)),
                      child: c.mark(size: 40, color: c.accent),
                    )),
              ),
            ]),
          ),
          _title(c, 'll'),
        ]),
      );
    },
    intro: (c) => [
      Moves.draw('ll-beat', 0, 600, Ease.cb(.35, 0, .45, 1)),
      // The beat calms: it flattens and hands over to the still line.
      Tk('ll-beat', const [Kf(o: 1, t: Tf(sy: 1)), Kf(o: 0, t: Tf(sy: .15))], dur: 320, ease: Ease.out, delay: 560),
      Moves.fadeIn('ll-flat', 580, 300),
      Tk('ll-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 600),
      ..._finale('ll', 660),
    ],
  ),

  // ===================== LENDING ==============================================

  // 2 — Four slices: one pill splits into four instalments that fill with
  // colour one after another.
  SplashDef(
    id: 'fin-four-slices',
    cat: 'finance',
    sub: 'lending',
    name: 'Four slices',
    line: 'One pill splits into four instalments that fill with colour one after another.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fourfold', 'tagline': 'Pay in four parts', 'mark': 'tag', 'bg': '#f5efe6', 'ink': '#1f1a33', 'accent': '#6247ea', 'muted': '#5b566d', 'homeBg': '#fffaf3', 'homeInk': '#1f1a33'},
    build: (c) {
      const w = 64.0, g = 8.0;
      final track = cmix(c.ink, .11, c.bg);
      return Center(
        child: _col(40, [
          SizedBox(
            width: 4 * w + 3 * g,
            height: 48,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 4; i++)
                Positioned(
                  left: i * (w + g),
                  top: 0,
                  width: w,
                  height: 48,
                  child: Part('fs-seg$i',
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(fit: StackFit.expand, children: [
                          ColoredBox(color: track),
                          Part('fs-fill$i', child: ColoredBox(color: c.accent)),
                        ]),
                      )),
                ),
              Positioned(left: 12, top: 0, width: 4 * w, height: 48, child: Part('fs-pill', child: _box(track, 24))),
            ]),
          ),
          _title(c, 'fs', face: SplashFace.grotesk),
        ]),
      );
    },
    intro: (c) {
      const shifts = [12.0, 4.0, -4.0, -12.0];
      return [
        // The single pill arrives, then hands over to the four pieces.
        Tk('fs-pill', const [
          Kf(o: 0, t: Tf(sx: .88), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: 1), off: .7, ease: Ease.linear),
          Kf(o: 0, t: Tf(sx: 1), off: 1),
        ], dur: 420, ease: Ease.linear),
        for (var i = 0; i < 4; i++) ...[
          Tk('fs-seg$i', const [Kf(o: 0), Kf(o: 1)], dur: 40, ease: Ease.linear, delay: 290),
          Tk('fs-seg$i', [Kf(t: Tf(x: shifts[i])), const Kf(t: Tf())], dur: 380, ease: Ease.out, delay: 300),
        ],
        for (var i = 0; i < 4; i++)
          Tk('fs-fill$i', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 220, ease: Ease.inOut, delay: 440 + i * 85),
        ..._finale('fs', 640),
      ];
    },
  ),

  // 3 — Key handover: an open ring draws; a key slides in through its gap and
  // the ring closes around it.
  SplashDef(
    id: 'fin-key-handover',
    cat: 'finance',
    sub: 'lending',
    name: 'Key handover',
    line: 'An open ring draws; a key slides in through its gap and the ring closes around it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Keyfold', 'tagline': 'Home loans, handed over', 'mark': 'monogram', 'bg': '#12302e', 'ink': '#f4efe4', 'accent': '#e6b45e', 'muted': '#a9bdb8', 'homeBg': '#f8f6f0', 'homeInk': '#12302e'},
    build: (c) => Center(
      child: _col(36, [
        SizedBox(
          width: 180,
          height: 180,
          child: Stack(clipBehavior: Clip.none, children: [
            // The circle turned 201.6° (CSS rotate about its centre): its open
            // end faces the key coming in from the left.
            Positioned.fill(
              child: Part.builder('kh-ring',
                  builder: (_, v) => SvgPaint(
                        viewBox: const Rect.fromLTWH(0, 0, 180, 180),
                        draw: v.draw,
                        shapes: [SvgShape.ellipse(90, 90, 78, 78, rot: 201.6, stroke: c.accent, width: 5)],
                      )),
            ),
            Positioned(
              left: 90 - 56,
              top: 90 - 20,
              width: 112,
              height: 40,
              child: Part('kh-key',
                  child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 112, 40), width: 112, height: 40, shapes: [
                    SvgShape.circle(20, 20, 14, stroke: c.ink, width: 5),
                    SvgShape.circle(20, 20, 4, fill: c.ink),
                    SvgShape.path('M34 20H104M90 20V31M78 20V28', stroke: c.ink, width: 5),
                  ])),
            ),
          ]),
        ),
        _title(c, 'kh'),
      ]),
    ),
    intro: (c) => [
      // The ring draws open, waits for the key, then closes around it. Dash
      // '1 2' at offset o shows the first 1 − o of the path: 1.02 → .12 → 0.
      Tk('kh-ring', const [
        Kf(draw: -.02, off: 0, ease: Ease.out),
        Kf(draw: .88, off: .52, ease: Ease.linear),
        Kf(draw: .88, off: .7, ease: Ease.out),
        Kf(draw: 1, off: 1),
      ], dur: 880, ease: Ease.linear),
      Tk('kh-key', const [Kf(t: Tf(x: -150)), Kf(t: Tf())], dur: 560, ease: Ease.drawer, delay: 110),
      Moves.fadeIn('kh-key', 110, 200),
      ..._finale('kh', 660),
    ],
  ),

  // 4 — Stepping stones: five blocks build up like a score climbing; a marker
  // steps onto the highest one.
  SplashDef(
    id: 'fin-stepping-stones',
    cat: 'finance',
    sub: 'lending',
    name: 'Stepping stones',
    line: 'Five blocks build up like a score climbing; a marker steps onto the highest one.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Ascent', 'tagline': 'Build your credit, step by step', 'mark': 'spark', 'bg': '#eef2ea', 'ink': '#15291e', 'accent': '#2a8754', 'muted': '#52665a', 'homeBg': '#f8faf6', 'homeInk': '#15291e'},
    build: (c) {
      const hs = [36.0, 58.0, 80.0, 102.0, 124.0], w = 38.0, g = 10.0;
      return Center(
        child: _col(38, [
          SizedBox(
            width: 5 * w + 4 * g,
            height: 150,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 5; i++)
                Positioned(
                  left: i * (w + g),
                  top: 150 - hs[i],
                  width: w,
                  height: hs[i],
                  child: Part('ss-b$i', child: _box(cmix(c.accent, (32 + i * 17) / 100, c.bg), 9)),
                ),
              Positioned(left: 4 * (w + g) + w / 2 - 8, top: 150 - 124 - 22, width: 16, height: 16, child: Part('ss-dot', child: _dot(c.ink))),
            ]),
          ),
          _title(c, 'ss'),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) ...[
        Tk('ss-b$i', [Kf(clip: ClipInset.pct(1, 0, 0, 0, radius: 9)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 9))], dur: 340, ease: Ease.out, delay: i * 85),
        Moves.fadeIn('ss-b$i', i * 85, 60),
      ],
      Tk('ss-dot', const [Kf(o: 0, t: Tf(y: -26, s: .6)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 520),
      ..._finale('ss', 640),
    ],
  ),

  // ===================== BUSINESS FINANCE =====================================

  // 5 — Invoice stamp: an invoice slides up; a stamp presses down on it once
  // and the name follows.
  SplashDef(
    id: 'fin-invoice-stamp',
    cat: 'finance',
    sub: 'bizfin',
    name: 'Invoice stamp',
    line: 'An invoice slides up; a stamp presses down on it once and the name follows.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Tallybook', 'tagline': 'Invoices, sent and tracked', 'mark': 'book', 'bg': '#e8e6df', 'ink': '#1b1d23', 'accent': '#1d7449', 'muted': '#5a5d64', 'sale': 'Paid', 'homeBg': '#f7f6f2', 'homeInk': '#1b1d23'},
    build: (c) {
      const docInk = Color(0xFF1B1D23);
      Widget bar(double w, double top, {double left = 22, double o = 12, double h = 7}) =>
          Positioned(left: left, top: top, width: w, height: h, child: _box(cmix(docInk, o / 100, _white), 4));
      final sale = c.a.sale;
      return Center(
        child: _col(26, [
          Part('is-doc',
              child: Container(
                width: 204,
                height: 244,
                decoration: BoxDecoration(
                  color: _white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [cssShadow(0, 2, 6, const Color.fromRGBO(27, 29, 35, .06)), cssShadow(0, 18, 40, const Color.fromRGBO(27, 29, 35, .14))],
                ),
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 22, top: 22, width: 24, height: 24, child: _box(c.ink, 7)),
                  bar(70, 27, left: 56, o: 22),
                  bar(44, 52),
                  bar(160, 84),
                  bar(132, 100),
                  bar(148, 116),
                  bar(110, 132),
                  Positioned(left: 22, right: 22, top: 160, height: 1.5, child: ColoredBox(color: cmix(docInk, .14, _white))),
                  bar(52, 176, o: 22),
                  bar(58, 174, left: 124, o: 40, h: 11),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 156,
                    child: Center(
                      child: Transform.rotate(
                        angle: -11 * math.pi / 180,
                        child: Part('is-stamp',
                            child: Container(
                              padding: const EdgeInsets.fromLTRB(16, 5, 16, 6),
                              decoration: BoxDecoration(
                                color: cmix(_white, .82, transparent),
                                border: Border.all(color: c.accent, width: 3),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Line(sale == null || sale.isEmpty ? 'Paid' : sale,
                                  SplashFonts.grotesk(size: 28, weight: FontWeight.w700, color: c.accent, height: 1, ls: .14),
                                  upper: true),
                            )),
                      ),
                    ),
                  ),
                ]),
              )),
          _title(c, 'is'),
        ]),
      );
    },
    intro: (c) => [
      Tk('is-doc', const [Kf(o: 0, t: Tf(y: 48)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.drawer),
      Tk('is-stamp', const [Kf(o: 0, t: Tf(s: 1.4)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.cb(.5, 0, .6, 1), delay: 400),
      // The paper gives a little under the stamp.
      Tk('is-doc', const [Kf(t: Tf(), ease: Ease.out), Kf(t: Tf(s: .975), off: .3, ease: Ease.out), Kf(t: Tf())], dur: 300, ease: Ease.linear, delay: 610, add: true),
      ..._finale('is', 660),
    ],
  ),

  // 6 — Gradient mesh: soft colour fields drift in from the corners behind a
  // still logo, and keep drifting while the app starts.
  SplashDef(
    id: 'fin-gradient-mesh',
    cat: 'finance',
    sub: 'bizfin',
    name: 'Gradient mesh',
    line: 'Soft colour fields drift in from the corners behind a still logo, and keep drifting while the app starts.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Meridian', 'tagline': 'The finance stack for growing teams', 'mark': 'spark', 'bg': '#120d36', 'ink': '#ffffff', 'accent': '#ff7a59', 'muted': '#cbc6ee', 'homeBg': '#f7f6fd', 'homeInk': '#120d36'},
    build: (c) {
      Widget blob(int i, double x, double y, double s, Color col, double a) => Positioned(
            left: x - s / 2,
            top: y - s / 2,
            width: s,
            height: s,
            child: Part('gm-b$i', child: RadialGlow(colors: [cmix(col, a / 100, transparent), _clear(col)])),
          );
      return Stack(fit: StackFit.expand, children: [
        StageBox(children: [
          blob(0, 40, 120, 520, const Color(0xFF6A4DFF), 85),
          blob(1, 360, 60, 460, c.accent, 70),
          blob(2, 30, 790, 480, const Color(0xFF00A8C2), 70),
          blob(3, 350, 760, 520, const Color(0xFFFF4F9E), 72),
        ]),
        Center(
          child: _col(26, [
            Part('gm-mark',
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(22), boxShadow: [cssShadow(0, 16, 36, const Color.fromRGBO(0, 0, 0, .28))]),
                  child: c.mark(size: 42, color: c.bg),
                )),
            _title(c, 'gm', face: SplashFace.sans),
          ]),
        ),
      ]);
    },
    intro: (c) {
      const from = [(-60.0, -40.0), (60.0, -50.0), (-60.0, 50.0), (60.0, 40.0)];
      return [
        for (var i = 0; i < 4; i++)
          Tk('gm-b$i', [Kf(o: 0, t: Tf(x: from[i].$1, y: from[i].$2, s: .9)), const Kf(o: 1, t: Tf())], dur: 900, ease: Ease.out, delay: i * 30),
        Tk('gm-mark', const [Kf(o: 0, t: Tf(y: 10, s: .9)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.out, delay: 300),
        Moves.blurIn('gm-word', 480, 420, 10),
        Moves.fadeUp('gm-tag', 600, 340, 6),
      ];
    },
    wait: (c) {
      const drift = [(34.0, 26.0), (-30.0, 30.0), (28.0, -24.0), (-34.0, -22.0)];
      return [
        for (var i = 0; i < 4; i++)
          Tk('gm-b$i', [const Kf(t: Tf()), Kf(t: Tf(x: drift[i].$1, y: drift[i].$2))],
              dur: 3200 + i * 500, ease: Ease.inOut, iterations: double.infinity, alternate: true),
      ];
    },
  ),

  // 7 — Grid ledger: spreadsheet cells light up in a diagonal wave; the totals
  // row fills and the logo appears in it.
  SplashDef(
    id: 'fin-grid-ledger',
    cat: 'finance',
    sub: 'bizfin',
    name: 'Grid ledger',
    line: 'Spreadsheet cells light up in a diagonal wave; the totals row fills and the logo appears in it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Columnar', 'tagline': 'Books that balance themselves', 'mark': 'monogram', 'bg': '#f3f2ee', 'ink': '#17181d', 'accent': '#3550cf', 'muted': '#5a5c65', 'homeBg': '#fbfaf8', 'homeInk': '#17181d'},
    build: (c) {
      const cols = 5, rows = 4, w = 52.0, h = 30.0, g = 4.0;
      const gw = cols * w + (cols - 1) * g, gh = rows * h + (rows - 1) * g;
      final cell = cmix(c.ink, .07, c.bg);
      final side = BorderSide(color: c.ink, width: 1.5);
      return Center(
        child: Transform.translate(
          offset: const Offset(0, -20),
          child: _col(38, [
            SizedBox(
              width: gw,
              height: gh + 66,
              child: Stack(clipBehavior: Clip.none, children: [
                for (var r = 0; r < rows; r++)
                  for (var k = 0; k < cols; k++)
                    Positioned(
                      left: k * (w + g),
                      top: r * (h + g),
                      width: w,
                      height: h,
                      child: Part('gl-c$r$k',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5),
                            child: Stack(fit: StackFit.expand, children: [
                              ColoredBox(color: cell),
                              Part('gl-h$r$k', child: ColoredBox(color: c.accent)),
                            ]),
                          )),
                    ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: gh + 8,
                  height: 5,
                  child: Part('gl-rule', child: DecoratedBox(decoration: BoxDecoration(border: Border(top: side, bottom: side)))),
                ),
                Positioned(left: 0, right: 0, top: gh + 20, height: 46, child: Part('gl-tot', child: _box(c.accent, 8))),
                Positioned(left: 0, right: 0, top: gh + 20, height: 46, child: Part('gl-mark', child: Center(child: c.mark(size: 34, color: _white)))),
              ]),
            ),
            _title(c, 'gl'),
          ]),
        ),
      );
    },
    intro: (c) => [
      for (var r = 0; r < 4; r++)
        for (var k = 0; k < 5; k++) Moves.fadeIn('gl-c$r$k', (r + k) * 28, 200),
      // One diagonal wave of light per cell, settling to a faint tint.
      for (var r = 0; r < 4; r++)
        for (var k = 0; k < 5; k++)
          Tk('gl-h$r$k', const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: .8, off: .35, ease: Ease.out),
            Kf(o: .1, off: 1),
          ], dur: 420, ease: Ease.linear, delay: (r + k) * 42),
      Tk('gl-rule', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 300, ease: Ease.out, delay: 360),
      Tk('gl-tot', [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: 8)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 8))], dur: 320, ease: Ease.inOut, delay: 480),
      Moves.fadeIn('gl-tot', 480, 60),
      Tk('gl-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 640),
      ..._finale('gl', 660),
    ],
  ),

  // 8 — Monolith: a dark slab rises out of the ground, a rim light runs along
  // its edge and the name is etched into it.
  SplashDef(
    id: 'fin-monolith',
    cat: 'finance',
    sub: 'bizfin',
    name: 'Monolith',
    line: 'A dark slab rises out of the ground, a rim light runs along its edge and the name is etched into it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Basalt', 'tagline': 'Treasury for serious companies', 'mark': 'monogram', 'bg': '#0a0b0e', 'ink': '#eef0f5', 'accent': '#b4bdff', 'muted': '#9ca1b0', 'homeBg': '#f6f7fa', 'homeInk': '#0a0b0e'},
    build: (c) {
      const etch = Color(0xFFD6D9E3);
      const top6 = BorderRadius.vertical(top: Radius.circular(6));
      final groundInk = cmix(c.ink, .4, transparent);
      return Center(
        child: _col(30, [
          SizedBox(
            width: 260,
            height: 322,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: (260 - 184) / 2,
                top: 0,
                width: 184,
                height: 320,
                child: ClipRect(
                  child: Part('mo-slab',
                      child: ClipRRect(
                        borderRadius: top6,
                        child: Stack(fit: StackFit.expand, clipBehavior: Clip.none, children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF22252E), Color(0xFF121419)], stops: [0, .7]),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            height: 2,
                            child: Part('mo-rim',
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [_clear(c.accent), c.accent, _white, _clear(_white)], stops: const [0, .4, .6, 1]),
                                  ),
                                )),
                          ),
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            width: 1.5,
                            child: Part('mo-edge',
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.accent, _clear(c.accent)], stops: const [0, .7]),
                                  ),
                                )),
                          ),
                          Positioned(
                            left: 0,
                            top: -40,
                            bottom: -40,
                            width: 90,
                            child: Part('mo-sheen',
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [_clear(_white), _white.withValues(alpha: .12), _clear(_white)]),
                                  ),
                                )),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 94,
                            child: _col(20, [
                              Part('mo-mark', child: c.mark(size: 36, color: etch)),
                              Part('mo-etch',
                                  child: Line(
                                    c.a.brand,
                                    SplashFonts.word(etch, size: 38).copyWith(
                                      shadows: cssTextShadows(const [(0, 1, 0, Color.fromRGBO(255, 255, 255, .07)), (0, -1, 0, Color.fromRGBO(0, 0, 0, .7))]),
                                    ),
                                  )),
                            ]),
                          ),
                        ]),
                      )),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 2,
                child: Part('mo-ground',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1),
                        gradient: LinearGradient(colors: [_clear(groundInk), groundInk, _clear(groundInk)]),
                      ),
                    )),
              ),
            ]),
          ),
          Part('mo-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Tk('mo-ground', const [Kf(o: 0, t: Tf(sx: .6)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
      Tk('mo-slab', const [Kf(t: Tf(yp: 1)), Kf(t: Tf())], dur: 620, ease: Ease.drawer, delay: 60),
      Tk('mo-rim', const [Kf(o: 0, t: Tf(xp: -1)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 420),
      Moves.fadeIn('mo-edge', 480, 360),
      Tk('mo-sheen', const [Kf(t: Tf(x: -120, skewX: -12)), Kf(t: Tf(x: 220, skewX: -12))], dur: 600, ease: Ease.inOut, delay: 400),
      Tk('mo-mark', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 560),
      Tk('mo-etch', [Kf(clip: ClipInset.pct(-.1, 1, -.1, 0)), Kf(clip: ClipInset.pct(-.1, 0, -.1, 0))], dur: 380, ease: Ease.inOut, delay: 600),
      Moves.fadeUp('mo-tag', 700, 280, 6),
    ],
  ),

  // ===================== REMITTANCE ===========================================

  // 9 — Globe arc: a globe draws; a dotted arc travels from one dot to another
  // and lands as the logo.
  SplashDef(
    id: 'fin-globe-arc',
    cat: 'finance',
    sub: 'remit',
    name: 'Globe arc',
    line: 'A globe draws; a dotted arc travels from one dot to another and lands as the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Homeline', 'tagline': 'Send money home with care', 'mark': 'pin', 'bg': '#0c2c27', 'ink': '#ffffff', 'accent': '#f5c451', 'muted': '#a9c8be', 'homeBg': '#f5faf8', 'homeInk': '#0c2c27'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 280, 280);
      final line = cmix(c.ink, .22, transparent);
      // Dots along the quadratic arc (48,196) → (140,140), control (74,64),
      // at the HTML's toFixed(1) positions.
      const n = 13;
      final dots = [
        for (var i = 0; i < n; i++)
          () {
            final t = i / n, u = 1 - t;
            return (toFixed(u * u * 48 + 2 * u * t * 74 + t * t * 140), toFixed(u * u * 196 + 2 * u * t * 64 + t * t * 140));
          }(),
      ];
      return Center(
        child: _col(30, [
          SizedBox(
            width: 280,
            height: 280,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part.builder('ga-globe',
                    builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(140, 140, 120, stroke: line, width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
              ),
              Positioned.fill(
                child: Part('ga-lines',
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.ellipse(140, 140, 46, 120, stroke: line, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                      SvgShape.ellipse(140, 140, 92, 120, stroke: line, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                      SvgShape.path('M20 140H260M36 80H244M36 200H244', stroke: line, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                    ])),
              ),
              for (var i = 0; i < n; i++) Positioned(left: dots[i].$1 - 3, top: dots[i].$2 - 3, width: 6, height: 6, child: Part('ga-dot$i', child: _dot(c.accent))),
              Positioned(
                left: 48 - 8,
                top: 196 - 8,
                width: 16,
                height: 16,
                child: Part('ga-from', child: _dot(c.ink, shadow: [BoxShadow(color: cmix(c.ink, .18, transparent), spreadRadius: 5)])),
              ),
              Positioned(
                left: 140 - 34,
                top: 140 - 34,
                width: 68,
                height: 68,
                child: Part('ga-logo',
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent, boxShadow: [BoxShadow(color: cmix(c.accent, .2, transparent), spreadRadius: 8)]),
                      child: c.mark(size: 38, color: c.bg),
                    )),
              ),
            ]),
          ),
          _title(c, 'ga'),
        ]),
      );
    },
    intro: (c) => [
      Moves.draw('ga-globe', 0, 560, Ease.out),
      Moves.fadeIn('ga-lines', 120, 440),
      Tk('ga-from', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 200),
      // The dotted arc travels out from the first dot, one dot at a time.
      for (var i = 0; i < 13; i++) Tk('ga-dot$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], dur: 160, ease: Ease.out, delay: 320 + i * 26),
      Tk('ga-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.snappy, delay: 620),
      ..._finale('ga', 650),
    ],
  ),

  // 10 — Flag dash: an abstract pennant dashes in on speed lines, leans, and
  // settles upright as the mark.
  SplashDef(
    id: 'fin-flag-dash',
    cat: 'finance',
    sub: 'remit',
    name: 'Flag dash',
    line: 'An abstract pennant dashes in on speed lines, leans, and settles upright as the mark.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Swiftsend', 'tagline': 'Money home, made simple', 'mark': 'monogram', 'bg': '#2133c0', 'ink': '#ffffff', 'accent': '#ffd447', 'muted': '#ccd2ff', 'homeBg': '#f6f7ff', 'homeInk': '#14206f'},
    build: (c) {
      final b = c.a.brand.trim();
      final letter = b.isEmpty ? '' : b.characters.first.toUpperCase();
      const lines = [(-118.0, 22.0, 96.0), (-150.0, 40.0, 124.0), (-104.0, 58.0, 70.0)];
      final lineInk = cmix(c.ink, .55, transparent);
      return Center(
        child: _col(34, [
          SizedBox(
            width: 112,
            height: 100,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 3; i++)
                Positioned(
                  left: lines[i].$1,
                  top: lines[i].$2,
                  width: lines[i].$3,
                  height: 4,
                  child: Part('fd-l$i', origin: Alignment.centerRight, child: _box(lineInk, 2)),
                ),
              Positioned.fill(
                // transform-origin: 8px 100%.
                child: Part('fd-flag',
                    origin: const Alignment(8 / 112 * 2 - 1, 1),
                    child: Stack(clipBehavior: Clip.none, children: [
                      SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 112, 100), width: 112, height: 100, shapes: [
                        SvgShape.rect(4, 4, 7, 94, rx: 3.5, fill: c.ink),
                        SvgShape.path('M11 6H108L90 36L108 66H11Z', fill: c.accent, stroke: c.accent, width: 4),
                      ]),
                      // <text x=48 y=48 text-anchor=middle>.
                      SvgText(letter, x: 48, y: 48, style: SplashFonts.display(size: 34, weight: FontWeight.w700, color: c.bg, height: 1)),
                    ])),
              ),
            ]),
          ),
          _title(c, 'fd'),
        ]),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++)
        Tk('fd-l$i', const [
          Kf(o: 0, t: Tf(x: -90, sx: .3), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(x: -10, sx: 1), off: .5, ease: Ease.out),
          Kf(o: 0, t: Tf(x: 20, sx: .2), off: 1),
        ], dur: 620, ease: Ease.linear, delay: 20 + i * 40),
      Tk('fd-flag', const [
        Kf(o: 0, t: Tf(x: -200, skewX: -16), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: -60, skewX: -14), off: .25, ease: Ease.out),
        Kf(o: 1, t: Tf(x: 6, skewX: 5), off: .7, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 640, ease: Ease.linear, delay: 40),
      ..._finale('fd', 620),
    ],
  ),
];
