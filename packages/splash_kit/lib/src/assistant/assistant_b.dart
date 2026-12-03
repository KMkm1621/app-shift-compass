// AI assistant splashes B (variants/ast-b.js) — voice assistant and AI
// search. Frame 0 is background only, intro ≤ 1000 ms, one idea each, the
// name lands last and holds still. Every colour comes from the args (bg,
// ink, accent and mixes of them).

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

// ---- Local helpers (the ast-b.js helpers) -----------------------------------

/// ast-b.js `fadeUp` (default 300 ms, dy 8).
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// ast-b.js `blurIn` (default 340 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// ast-b.js `draw` (dasharray `1 1` → the engine's `1 2`, offset 1.02 → 0).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// ast-b.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen. [font] '' =
/// Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) {
  final st = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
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

/// ast-b.js `nameIn`: the name blurs in, the tagline rises 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 340), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// ast-b.js `bezier`: progress of a cubic-bezier curve at time t (0–1),
/// by 30 bisection steps on x — the same maths, so the passes land on the
/// same rounded ms.
double Function(double) _bezier(double x1, double y1, double x2, double y2) {
  double at(double a, double b, double s) => 3 * a * s * (1 - s) * (1 - s) + 3 * b * s * s * (1 - s) + s * s * s;
  return (t) {
    var lo = 0.0, hi = 1.0;
    for (var i = 0; i < 30; i++) {
      final m = (lo + hi) / 2;
      if (at(x1, x2, m) < t) {
        lo = m;
      } else {
        hi = m;
      }
    }
    return at(y1, y2, (lo + hi) / 2);
  };
}

final _inOut = _bezier(.77, 0, .175, 1);

/// ast-b.js `whenInOut`: the time (0–1) at which an in-out move reaches
/// progress [p].
double _whenInOut(double p) {
  var lo = 0.0, hi = 1.0;
  for (var i = 0; i < 30; i++) {
    final m = (lo + hi) / 2;
    if (_inOut(m) < p) {
      lo = m;
    } else {
      hi = m;
    }
  }
  return (lo + hi) / 2;
}

Widget _ring(Color color, double w) => DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: w)));

Widget _dot(double d, Color color) => SizedBox.square(dimension: d, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: color)));

// ---- Shapes -----------------------------------------------------------------

const _muBody = 'M60 8a18 18 0 0 1 18 18v32a18 18 0 0 1-36 0V26a18 18 0 0 1 18-18z';
const _muStand = 'M30 56a30 30 0 0 0 60 0M60 88v24M42 124h36';
const _muSlash = 'M24 16 96 124';

/// Hum Line's sine: `'M0 12q10-20 20 0' + 't20 0'.repeat(11)`.
final _hlSine = 'M0 12q10-20 20 0${'t20 0' * 11}';

final List<SplashDef> assistantB = [
  // ===================== VOICE ASSISTANT ======================================

  // 1 — Ripple Hello -----------------------------------------------------------
  SplashDef(
    id: 'ast-ripple-hello',
    cat: 'assistant',
    sub: 'voiceai',
    name: 'Ripple Hello',
    line: 'Three thin rings ripple out from the centre one after another; the last one stays and becomes the outline around the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ripplo', 'tagline': 'Just say hello', 'mark': 'chat', 'bg': '#0f2a2e', 'ink': '#eaf6f4', 'accent': '#5fd0c0', 'homeBg': '#f3f9f8', 'homeInk': '#0f2a2e'},
    build: (c) {
      final art = SizedBox(
        width: 148,
        height: 148,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final r in const ['rh-1', 'rh-2', 'rh-3']) Positioned.fill(child: Part(r, child: _ring(c.accent, 2.5))),
          Positioned(left: 38, top: 38, child: Part('rh-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'rh', size: 50, gap: 30);
    },
    intro: (c) {
      // A passing ripple: one track out from the centre, in and gone.
      Tk pass(String part, int delay) => Tk(
          part,
          const [
            Kf(o: 0, t: Tf(s: .2), off: 0, ease: Ease.out),
            Kf(o: .7, t: Tf(s: .6), off: .3, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.22), off: 1),
          ],
          dur: 640,
          ease: Ease.linear,
          delay: delay);
      return [
        pass('rh-1', 0),
        pass('rh-2', 130),
        // The last ripple slows and stays: the logo's outline.
        Tk('rh-3', const [Kf(o: 0, t: Tf(s: .2)), Kf(o: 1, t: Tf(s: 1))], dur: 560, ease: Ease.out, delay: 260),
        Tk('rh-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 400),
        ..._nameIn('rh', 500),
      ];
    },
  ),

  // 2 — Mic Unmute -------------------------------------------------------------
  SplashDef(
    id: 'ast-mic-unmute',
    cat: 'assistant',
    sub: 'voiceai',
    name: 'Mic Unmute',
    line: 'A microphone outline draws with a slash across it; the slash pulls back out and the mic takes the brand colour.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Unmuted', 'tagline': 'Speak when you are ready', 'mark': 'wave', 'bg': '#f5f1ea', 'ink': '#1e1b2e', 'accent': '#c2452f', 'homeBg': '#fbf9f5', 'homeInk': '#1e1b2e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 140);
      // The slash parks at offset 1.1 on dasharray `1 1.3` (no dash, no cap
      // on the path) before and after its track.
      Widget slash(String part, Color stroke, double w) => Positioned.fill(
          child: Part.builder(part,
              builder: (_, v) => SvgPaint(viewBox: vb, shapes: [
                    SvgShape.path(_muSlash, stroke: stroke, width: w, dash: const [1, 1.3], dashOffset: v.v ?? 1.1, pathLength: 1),
                  ])));
      final art = SizedBox(
        width: 120,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          // The body: butt caps (SVG default), round joins.
          Positioned.fill(
              child: Part.builder('mu-body',
                  builder: (_, v) =>
                      SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(_muBody, stroke: v.color ?? c.ink, width: 6, cap: StrokeCap.butt, join: StrokeJoin.round)]))),
          // The stand: round caps, miter joins (SVG default).
          Positioned.fill(
              child: Part.builder('mu-stand',
                  builder: (_, v) =>
                      SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(_muStand, stroke: v.color ?? c.ink, width: 6, cap: StrokeCap.round, join: StrokeJoin.miter)]))),
          slash('mu-cut', c.bg, 16),
          slash('mu-slash', c.ink, 6),
        ]),
      );
      return _col(c, art, pre: 'mu', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      // The slash draws in, holds, then retracts toward where it started
      // (parked a little past its start so no round cap is left as a dot).
      Tk slash(String part) => Tk(
          part,
          const [
            Kf(v: 1.1, off: 0, ease: Ease.out),
            Kf(v: 0, off: .36),
            Kf(v: 0, off: .56, ease: Ease.inOut),
            Kf(v: 1.1, off: 1),
          ],
          dur: 640,
          ease: Ease.linear,
          delay: 120);
      Tk lit(String part) => Tk(part, [Kf(color: c.ink), Kf(color: c.accent)], dur: 300, ease: Ease.out, delay: 620);
      return [
        _draw('mu-body', 0, 420, Ease.out),
        _draw('mu-stand', 90, 420, Ease.out),
        slash('mu-cut'),
        slash('mu-slash'),
        lit('mu-body'),
        lit('mu-stand'),
        ..._nameIn('mu', 560),
      ];
    },
  ),

  // 3 — Hum Line ---------------------------------------------------------------
  SplashDef(
    id: 'ast-hum-line',
    cat: 'assistant',
    sub: 'voiceai',
    name: 'Hum Line',
    line: 'A soft sine wave draws across once under where the name will be, then flattens into a quiet underline as the name lands.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Humwell', 'tagline': 'Talk the way you think', 'mark': 'wave', 'bg': '#1c1630', 'ink': '#f3effa', 'accent': '#ff8fb1', 'homeBg': '#f8f6fc', 'homeInk': '#1c1630'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 240, 24);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Part('hl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
            // The 240 × 24 box hangs 4 px under the word (top: 100 % of its
            // 52 px line box + margin-top 4), centred on it.
            Positioned(
              left: 0,
              right: 0,
              top: 56,
              height: 24,
              child: OverflowBox(
                minWidth: 240,
                maxWidth: 240,
                child: Stack(clipBehavior: Clip.none, children: [
                  // `.hl-sine` is the outer <svg> (a CSS box: origin its centre).
                  Positioned.fill(
                    child: Part('hl-sine',
                        child: Part.builder('hl-wave',
                            builder: (_, v) => SvgPaint(viewBox: vb, width: 240, height: 24, draw: v.draw, shapes: [SvgShape.path(_hlSine, stroke: c.accent, width: 3)]))),
                  ),
                  // `.hl-flat` is the <path> inside its <svg>: an SVG element's
                  // transform-origin is 0 0 of the viewBox (= the box's top left).
                  Positioned.fill(
                    child: Part('hl-flat',
                        origin: Alignment.topLeft,
                        child: SvgPaint(viewBox: vb, width: 240, height: 24, shapes: [SvgShape.path('M60 12H180', stroke: c.accent, width: 3, join: StrokeJoin.miter)])),
                  ),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 30),
          Part('hl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      _draw('hl-wave', 0, 520, Ease.inOut),
      // The wave calms: its height eases down while it hands over to a flat line.
      Tk('hl-sine', const [Kf(t: Tf(sy: 1)), Kf(t: Tf(sy: .12))], dur: 360, ease: Ease.out, delay: 460),
      Tk('hl-sine', const [Kf(o: 1), Kf(o: 0)], dur: 300, ease: Ease.out, delay: 540),
      Tk('hl-flat', const [Kf(o: 0, t: Tf(sx: 1.6)), Kf(o: 1, t: Tf(sx: 1))], dur: 340, ease: Ease.out, delay: 520),
      _blurIn('hl-word', 440, 360),
      _fadeUp('hl-tag', 540, 280, 6),
    ],
  ),

  // 4 — Edge Tint --------------------------------------------------------------
  SplashDef(
    id: 'ast-edge-tint',
    cat: 'assistant',
    sub: 'voiceai',
    name: 'Edge Tint',
    line: 'The four edges of the screen tint softly in the brand colour, then fade away as the logo and name settle in the middle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sayso', 'tagline': 'Ask out loud', 'mark': 'chat', 'bg': '#0e1a24', 'ink': '#eef4f8', 'accent': '#ffb36b', 'homeBg': '#f5f8fa', 'homeInk': '#0e1a24'},
    build: (c) {
      // `linear-gradient(dir, color-mix(accent 46%, transparent), transparent)`
      // — mixed premultiplied, as CSS.
      final tint = [cmix(c.accent, .46, transparent), c.accent.withValues(alpha: 0)];
      Widget strip(String part, double deg, Alignment origin) =>
          Part(part, origin: origin, child: CssBackground([CssLinearLayer(deg, tint, const [0, 1], premul: true)]));
      return Stack(fit: StackFit.expand, children: [
        Positioned(left: 0, right: 0, top: 0, height: 120, child: strip('et-t', 180, Alignment.topCenter)),
        Positioned(left: 0, right: 0, bottom: 0, height: 120, child: strip('et-b', 0, Alignment.bottomCenter)),
        Positioned(left: 0, top: 0, bottom: 0, width: 72, child: strip('et-l', 90, Alignment.centerLeft)),
        Positioned(right: 0, top: 0, bottom: 0, width: 72, child: strip('et-r', 270, Alignment.centerRight)),
        Positioned.fill(child: _col(c, Part('et-mark', child: c.mark(size: 64, color: c.accent)), pre: 'et', size: 54, gap: 24)),
      ]);
    },
    intro: (c) {
      // One opacity track per strip (in, gone) plus a short reach in from its edge.
      List<Tk> edge(String part, bool y, int delay) => [
            Tk(
                part,
                const [
                  Kf(o: 0, off: 0, ease: Ease.out),
                  Kf(o: 1, off: .32, ease: Ease.inOut),
                  Kf(o: 0, off: 1),
                ],
                dur: 860,
                ease: Ease.linear,
                delay: delay),
            Tk(part, y ? const [Kf(t: Tf(sy: .35)), Kf(t: Tf(sy: 1))] : const [Kf(t: Tf(sx: .35)), Kf(t: Tf(sx: 1))], dur: 420, ease: Ease.out, delay: delay),
          ];
      return [
        ...edge('et-t', true, 0),
        ...edge('et-l', false, 50),
        ...edge('et-r', false, 50),
        ...edge('et-b', true, 100),
        Tk('et-mark', const [Kf(o: 0, t: Tf(y: 6, s: .92)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 280),
        ..._nameIn('et', 440),
      ];
    },
  ),

  // ===================== AI SEARCH ============================================

  // 5 — Lens Sweep -------------------------------------------------------------
  SplashDef(
    id: 'ast-lens-sweep',
    cat: 'assistant',
    sub: 'aisearch',
    name: 'Lens Sweep',
    line: 'A magnifier glides left to right along a row of faint dots; each dot it passes brightens into the brand colour.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Seekwise', 'tagline': 'Find it, plainly put', 'mark': 'globe', 'bg': '#fff8e8', 'ink': '#2b2416', 'accent': '#c47f00', 'homeBg': '#fffcf5', 'homeInk': '#2b2416'},
    build: (c) {
      const n = 9, step = 26.0;
      final faint = cmix(c.ink, .20, c.bg);
      final art = SizedBox(
        width: (n - 1) * step + 18,
        height: 52,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < n; i++)
            Positioned(left: i * step + 3, top: 20, child: Part.builder('ls-d$i', builder: (_, v) => _dot(12, v.color ?? faint))),
          Positioned(
            left: -15,
            top: -2,
            child: Part('ls-lens',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 48, 48), width: 48, height: 48, shapes: [
                  SvgShape.circle(24, 28, 17, stroke: c.ink, width: 4, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  SvgShape.path('M36 40 46 50', stroke: c.ink, width: 5, join: StrokeJoin.miter),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'ls', font: 'grotesk', size: 50, gap: 30);
    },
    intro: (c) {
      const n = 9, span = (n - 1) * 26.0;
      const t0 = 140, dur = 620;
      final faint = cmix(c.ink, .20, c.bg);
      return [
        Tk('ls-lens', const [Kf(t: Tf()), Kf(t: Tf(x: span))], dur: dur, ease: Ease.inOut, delay: t0),
        Tk(
            'ls-lens',
            const [
              Kf(o: 0, off: 0, ease: Ease.out),
              Kf(o: 1, off: .18),
              Kf(o: 1, off: .8, ease: Ease.out),
              Kf(o: 0, off: 1),
            ],
            dur: 900,
            ease: Ease.linear,
            delay: 0),
        for (var i = 0; i < n; i++) ...() {
          // The ms at which the lens (an in-out move) passes dot i.
          final pass = (t0 + _whenInOut(i / (n - 1)) * dur).round();
          return [
            Tk('ls-d$i', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: i * 14),
            // From a `color-mix()` value: the browser blends in Oklab.
            Tk('ls-d$i', [Kf(color: faint), Kf(color: c.accent)], dur: 200, ease: Ease.out, delay: pass - 40, oklab: true),
            Tk(
                'ls-d$i',
                const [
                  Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
                  Kf(t: Tf(s: 1.45), off: .4, ease: Ease.inOut),
                  Kf(t: Tf(s: 1), off: 1),
                ],
                dur: 300,
                ease: Ease.linear,
                delay: pass - 80),
          ];
        }(),
        ..._nameIn('ls', 560),
      ];
    },
  ),

  // 6 — Source Stack -----------------------------------------------------------
  SplashDef(
    id: 'ast-source-stack',
    cat: 'assistant',
    sub: 'aisearch',
    name: 'Source Stack',
    line: 'Four blank cards fan in from both sides and stack neatly into one, the front card on top.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stackfind', 'tagline': 'Many pages, one answer', 'mark': 'globe', 'bg': '#f4f1fb', 'ink': '#251f3d', 'accent': '#6a4fd8', 'homeBg': '#faf9fe', 'homeInk': '#251f3d'},
    build: (c) {
      final fills = [cmix(c.accent, .16, c.bg), cmix(c.accent, .26, c.bg), cmix(c.accent, .38, c.bg)];
      final r16 = BorderRadius.circular(16);
      final barInk = cmix(c.ink, .18, c.bg);
      // Bars are placed in the card's padding box (inside its 2 px border).
      Widget bar(double w, double top, Color col) => Positioned(
          left: 18,
          top: top,
          width: w,
          height: 9,
          child: DecoratedBox(decoration: BoxDecoration(color: col, borderRadius: BorderRadius.circular(5))));
      final art = SizedBox(
        width: 156,
        height: 124,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var k = 0; k < 3; k++)
            Positioned(
                left: 0,
                top: 24,
                width: 156,
                height: 100,
                child: Part('ss-c$k', child: DecoratedBox(decoration: BoxDecoration(color: fills[k], borderRadius: r16)))),
          Positioned(
            left: 0,
            top: 24,
            width: 156,
            height: 100,
            child: Part('ss-c3',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.bg, borderRadius: r16, border: Border.all(color: cmix(c.accent, .50, c.bg), width: 2)),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Stack(clipBehavior: Clip.none, children: [bar(40, 22, c.accent), bar(112, 44, barInk), bar(84, 64, barInk)]),
                  ),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'ss', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      // Back to front: each card arrives from a side and settles a step lower.
      // `translate rotate scale` → `translate scale rotate`: the lists differ
      // after the translate, so the browser blends the rest as matrices — a
      // uniform scale and a turn, i.e. both lerped (Tf's rotate · scale).
      const from = [(-150.0, -16.0), (150.0, 14.0), (-120.0, -9.0), (120.0, 8.0)];
      return [
        for (var k = 0; k < 4; k++) ...[
          Tk('ss-c$k', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: k * 80),
          Tk('ss-c$k', [Kf(t: Tf(x: from[k].$1, y: 30, rot: from[k].$2, s: .94)), Kf(t: Tf(y: (k - 3) * 8.0, s: 1 - (3 - k) * .06))], dur: 520, ease: Ease.out, delay: k * 80),
        ],
        ..._nameIn('ss', 540),
      ];
    },
  ),

  // 7 — Footnote Pop -----------------------------------------------------------
  SplashDef(
    id: 'ast-footnote-pop',
    cat: 'assistant',
    sub: 'aisearch',
    name: 'Footnote Pop',
    line: 'The name settles first; then three small numbered markers, 1, 2, 3, pop in one by one at its top right like footnotes.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tracewell', 'tagline': 'Answers you can check', 'mark': 'globe', 'bg': '#14161c', 'ink': '#eef0f4', 'accent': '#9ccf6a', 'homeBg': '#f6f7f9', 'homeInk': '#14161c'},
    build: (c) {
      Widget chip(int n) => Part('fp-c${n - 1}',
          child: SizedBox.square(
            dimension: 20,
            child: Stack(fit: StackFit.expand, children: [
              _ring(c.accent, 1.5),
              Center(child: Line('$n', SplashFonts.sans(size: 11, weight: FontWeight.w700, color: c.accent, height: 1))),
            ]),
          ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Part('fp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(mainAxisSize: MainAxisSize.min, children: [chip(1), const SizedBox(width: 4), chip(2), const SizedBox(width: 4), chip(3)]),
            ),
          ]),
          const SizedBox(height: 14),
          Part('fp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      // The name holds still once it lands; the markers arrive after it.
      _blurIn('fp-word', 0, 380),
      _fadeUp('fp-tag', 120, 300, 6),
      for (var i = 0; i < 3; i++)
        Tk(
            'fp-c$i',
            const [
              Kf(o: 0, t: Tf(y: 4, s: .6), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(s: 1.08), off: .55, ease: Ease.inOut),
              Kf(o: 1, t: Tf(s: 1), off: 1),
            ],
            dur: 300,
            ease: Ease.linear,
            delay: 440 + i * 100),
    ],
  ),

  // 8 — Converge ---------------------------------------------------------------
  SplashDef(
    id: 'ast-converge',
    cat: 'assistant',
    sub: 'aisearch',
    name: 'Converge',
    line: 'Small dots drift in from all around the screen to one centre point and gather there into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gatherly', 'tagline': 'All of it, in one place', 'mark': 'globe', 'bg': '#1a1423', 'ink': '#f4eefb', 'accent': '#e7b75d', 'homeBg': '#faf8fc', 'homeInk': '#1a1423'},
    build: (c) {
      final art = SizedBox(
        width: 120,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 10; i++) Positioned(left: 55, top: 55, child: Part('cv-d$i', child: _dot(10, i.isOdd ? c.ink : c.accent))),
          Positioned(left: 20, top: 20, child: Part('cv-mark', child: c.mark(size: 80, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'cv', size: 50, gap: 30);
    },
    intro: (c) {
      const order = [0, 5, 2, 7, 4, 9, 1, 6, 3, 8];
      return [
        for (var i = 0; i < 10; i++) ...() {
          final a = (i / 10) * math.pi * 2 + .3, r = 150.0 + (i % 3) * 14;
          // `x.toFixed(1)`, `y.toFixed(1)` in the HTML's transform string.
          final x = toFixed(math.cos(a) * math.min(r, 168)), y = toFixed(math.sin(a) * r * 1.25);
          final delay = order[i] * 24;
          return [
            Tk('cv-d$i', [Kf(t: Tf(x: x, y: y, s: 1)), const Kf(t: Tf(s: .4))], dur: 520, ease: Ease.inOut, delay: delay),
            Tk(
                'cv-d$i',
                const [
                  Kf(o: 0, off: 0, ease: Ease.out),
                  Kf(o: 1, off: .25),
                  Kf(o: 1, off: .82, ease: Ease.out),
                  Kf(o: 0, off: 1),
                ],
                dur: 560,
                ease: Ease.linear,
                delay: delay),
          ];
        }(),
        Tk('cv-mark', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 520),
        ..._nameIn('cv', 580),
      ];
    },
  ),

  // 9 — Query Pill -------------------------------------------------------------
  SplashDef(
    id: 'ast-query-pill',
    cat: 'assistant',
    sub: 'aisearch',
    name: 'Query Pill',
    line: 'A round search button stretches open into a pill holding a short prompt, then closes back to the button as the name appears under it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Askline', 'tagline': 'Search by simply asking', 'mark': 'globe', 'sale': 'Plan my trip', 'bg': '#e9f3fb', 'ink': '#0f2638', 'accent': '#1a6fb4', 'homeBg': '#f6fafd', 'homeInk': '#0f2638'},
    build: (c) {
      final art = Part('qp-pill',
          child: SizedBox(
            width: 264,
            height: 56,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part('qp-box',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(
                          child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .12, c.bg), borderRadius: BorderRadius.circular(28)))),
                      Positioned.fill(child: InsetShadow(color: cmix(c.accent, .45, c.bg), spread: 2, radius: 28)),
                      // left 62, right 22, line-height 56; nowrap + ellipsis;
                      // centred (`.sp-col` sets `text-align: center`).
                      Positioned(
                        left: 62,
                        right: 22,
                        top: 0,
                        height: 56,
                        child: Part('qp-q',
                            child: Align(
                              alignment: Alignment.center,
                              child: Text(c.a.sale ?? '',
                                  maxLines: 1,
                                  softWrap: false,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: SplashFonts.sans(size: 17, weight: FontWeight.w600, color: c.ink, height: 56 / 17)),
                            )),
                      ),
                    ])),
              ),
              Positioned(
                left: 104,
                top: 0,
                width: 56,
                height: 56,
                child: Part('qp-icon',
                    child: Center(
                      child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 24, 24), width: 24, height: 24, shapes: [
                        SvgShape.circle(10, 10, 7, stroke: c.accent, width: 2.6, cap: StrokeCap.butt, join: StrokeJoin.miter),
                        SvgShape.path('M15.5 15.5 21 21', stroke: c.accent, width: 2.8, join: StrokeJoin.miter),
                      ]),
                    )),
              ),
            ]),
          ));
      return _col(c, art, pre: 'qp', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      // One track each: open (E.out), hold, close (in-out) back to the button.
      List<Kf> k({ClipShape? closedClip, ClipShape? openClip, Tf? closedT, Tf? openT}) => [
            Kf(clip: closedClip, t: closedT, off: 0, ease: Ease.out),
            Kf(clip: openClip, t: openT, off: .42),
            Kf(clip: openClip, t: openT, off: .68, ease: Ease.inOut),
            Kf(clip: closedClip, t: closedT, off: 1),
          ];
      const closed = ClipInset(Len(0), Len(104), Len(0), Len(104), radius: 28), open = ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 28);
      return [
        Tk('qp-pill', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out),
        Tk('qp-box', k(closedClip: closed, openClip: open), dur: 860, ease: Ease.linear, delay: 60),
        Tk('qp-icon', k(closedT: const Tf(), openT: const Tf(x: -104)), dur: 860, ease: Ease.linear, delay: 60),
        Tk(
            'qp-q',
            const [
              Kf(o: 0, t: Tf(x: -8), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(), off: .3),
              Kf(o: 1, t: Tf(), off: .62, ease: Ease.out),
              Kf(o: 0, t: Tf(), off: 1),
            ],
            dur: 560,
            ease: Ease.linear,
            delay: 220),
        ..._nameIn('qp', 600),
      ];
    },
  ),

  // 10 — Orbit Index -----------------------------------------------------------
  SplashDef(
    id: 'ast-orbit-index',
    cat: 'assistant',
    sub: 'aisearch',
    name: 'Orbit Index',
    line: 'Three dots set off together around the logo, orbit it once and come to rest evenly spaced, a third of a turn apart.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Indexa', 'tagline': 'Everything, neatly found', 'mark': 'monogram', 'bg': '#e9f0ec', 'ink': '#17302a', 'accent': '#2c7a63', 'homeBg': '#f6f9f7', 'homeInk': '#17302a'},
    build: (c) {
      final art = SizedBox(
        width: 168,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          // `rotate(-90 84 84)`: the track starts at 12 o'clock (butt caps).
          Positioned.fill(
              child: Part.builder('oi-track',
                  builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 168, 168), draw: v.draw, shapes: [
                        SvgShape.circle(84, 84, 70, stroke: cmix(c.ink, .18, c.bg), width: 2, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter),
                      ]))),
          Positioned(left: 48, top: 48, child: Part('oi-mark', child: c.mark(size: 72, color: c.ink))),
          // Each orbit fills the box (origin 84 84 = its centre).
          for (var i = 0; i < 3; i++)
            Positioned.fill(
                child: Part('oi-o$i',
                    child: Stack(clipBehavior: Clip.none, children: [Positioned(left: 77, top: 7, child: Part('oi-d$i', child: _dot(14, c.accent)))]))),
        ]),
      );
      return _col(c, art, pre: 'oi', size: 48, gap: 28);
    },
    intro: (c) => [
      _draw('oi-track', 0, 520, Ease.out),
      Tk('oi-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 80),
      for (var i = 0; i < 3; i++) ...[
        // All start at the top; each goes once round plus its own third.
        Tk('oi-o$i', [const Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 360.0 + i * 120))], dur: 820, ease: Ease.inOut, delay: 100),
        Tk('oi-d$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: 100),
      ],
      ..._nameIn('oi', 520),
    ],
  ),
];
