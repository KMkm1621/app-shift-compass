// Dating splashes B (variants/dat-b.js) — Relationship (5), Matchmaking (5).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Warm, sincere and inclusive: relationship apps are calm (no bounce, soft
// in-out curves), matchmaking is quietly premium (a fine frame, a seal, one
// glint). Pairs are two equal shapes; no faces, bodies, gendered colours,
// promises or percentages; the only readout is the app's `sale`.

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the dat-b.js helpers) --------------------------------------

/// dat-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// dat-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// dat-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// dat-b.js `initial(c)`: the brand's first letter, upper case.
String _initial(SplashCtx c) {
  final b = c.a.brand.trim();
  return (b.isEmpty ? 'S' : b.substring(0, 1)).toUpperCase();
}

/// dat-b.js `tint(p)`: `color-mix(in srgb, ink p%, bg)`.
Color _tint(SplashCtx c, double p) => cmix(c.ink, p / 100, c.bg);

/// `col(c, art, {pre, size, gap})`: an object, the name (margin-top [gap])
/// and the tagline (12 px under it), centred on screen. [art] may be several
/// grid items (Three Picks' frames and chip).
Widget _col(SplashCtx c, List<Widget> art, {String pre = 'x', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ...art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d, dur)`: the name blurs in, the tagline rises 6 px 80 ms later.
List<Tk> _nameIn(String pre, num d, [int dur = 360]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, [BorderRadius radius = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// An SVG of a [w] × [h] viewBox at its own size.
Widget _svg(double w, double h, List<SvgShape> shapes, {double draw = 1, SvgXf? transform}) =>
    SvgPaint(viewBox: Rect.fromLTWH(0, 0, w, h), width: w, height: h, draw: draw, transform: transform, shapes: shapes);

// Quote Open: one opening quote mark (two commas); the closing one is the
// same shape turned.
const _quote = 'M13 2.5C6.6 4.6 1.5 9.8 1.5 17.2a6.8 6.8 0 1 0 7.6-6.8c.5-2.7 2.4-4.9 5.2-6.3z';

/// The name's room in Quote Open: engine.js `fitName` measures the name's box
/// with both quotes in it (40 px + 10 px margin a side), so the name keeps
/// to 358 − 100.
const double _quoteRoom = kNameMax - 100;

/// `quoteSvg(cls, side)`: a 34 × 26 viewBox drawn at 40 × 31, 8 px above the
/// name, 10 px off its [left] or right edge; the closing one turned 180°.
Widget _quoteSvg(SplashCtx c, String part, {required bool left}) {
  final svg = _svg(34, 26, [SvgShape.path(_quote, fill: c.accent), SvgShape.path(_quote, fill: c.accent, xf: const SvgXf(x: 18))],
      transform: left ? null : const SvgXf.rotate(180, 17, 13));
  // left: `right:100%; margin-right:10px` → its right edge 10 px left of the name.
  return Positioned(left: left ? -50 : null, right: left ? null : -50, top: -8, width: 40, height: 31, child: Part(part, child: SizedBox(width: 40, height: 31, child: svg)));
}

/// A chip's box: [height] tall (border-box), [px] padding a side, a
/// [border]-wide border, text [text] px tall in the middle.
EdgeInsets _chipPad(double height, double px, double border, double text) => EdgeInsets.symmetric(horizontal: px, vertical: (height - 2 * border - text) / 2);

final List<SplashDef> datingB = [
  // ===================== RELATIONSHIP ==========================================

  // 1 — Quote Open --------------------------------------------------------------
  SplashDef(
    id: 'dat-quote-open',
    cat: 'dating',
    sub: 'relationship',
    name: 'Quote Open',
    line: 'Two quote marks appear side by side, then part to make room, and the name appears between them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Saywell', 'tagline': 'Start with what matters', 'mark': 'knot', 'bg': '#eef0e8', 'ink': '#23291f', 'accent': '#6f8a4e', 'homeBg': '#fafbf7', 'homeInk': '#23291f'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Stack(clipBehavior: Clip.none, children: [
          _quoteSvg(c, 'qo-open', left: true),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _quoteRoom),
            child: Part('qo-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
          ),
          _quoteSvg(c, 'qo-close', left: false),
        ]),
        const SizedBox(height: 14),
        Part('qo-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) {
      // Measured after the engine fits the name (`offsetWidth`, whole px): the
      // quotes start touching at its centre.
      final w = jsRound(math.min(SplashFonts.measure(c.a.brand, size: 46, ls: -.02), _quoteRoom)).toDouble();
      final d = w / 2 + 6;
      Tk part(String p, double dx) => Tk(p, [
            Kf(t: Tf(x: dx, s: .6), off: 0, ease: Ease.out),
            Kf(t: Tf(x: dx, s: 1), off: .34, ease: Ease.inOut),
            const Kf(t: Tf(x: 0, s: 1), off: 1),
          ], dur: 700, ease: Ease.linear);
      return [
        part('qo-open', d),
        part('qo-close', -d),
        _fadeIn('qo-open', 0, 220),
        _fadeIn('qo-close', 0, 220),
        ..._nameIn('qo', 440),
      ];
    },
  ),

  // 2 — Thread Stitch -----------------------------------------------------------
  SplashDef(
    id: 'dat-thread-stitch',
    cat: 'dating',
    sub: 'relationship',
    name: 'Thread Stitch',
    line: 'Two equal dots appear apart, a dashed stitch runs from one to the other, and the thread draws them a little closer.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stitchwell', 'tagline': 'Where two stories join', 'mark': 'knot', 'bg': '#2b2233', 'ink': '#f6eef0', 'accent': '#e7a977', 'homeBg': '#fbf7f8', 'homeInk': '#2b2233'},
    build: (c) {
      Widget dot(String p, double x) => Positioned(
          left: x,
          top: 22,
          child: Part(p, child: SizedBox(width: 24, height: 24, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)))));
      final art = SizedBox(
        width: 220,
        height: 68,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('ts-stitch', child: _svg(220, 68, [SvgShape.path('M38 34C78 6 142 62 182 34', stroke: c.ink, width: 3, dash: const [7, 8])])),
          ),
          dot('ts-a', 12),
          dot('ts-b', 184),
        ]),
      );
      return _col(c, [art], pre: 'ts', size: 46, gap: 30);
    },
    intro: (c) {
      Tk dot(String p, double dx, int delay) => Tk(p, [
            const Kf(o: 0, t: Tf(s: .5), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(s: 1), off: .36),
            const Kf(o: 1, t: Tf(s: 1), off: .7, ease: Ease.inOut),
            Kf(o: 1, t: Tf(x: dx, s: 1), off: 1),
          ], dur: 720, ease: Ease.linear, delay: delay);
      return [
        dot('ts-a', 5, 0),
        dot('ts-b', -5, 60),
        // The stitch runs left to right from the first dot to the second.
        Tk('ts-stitch', const [
          Kf(clip: ClipInset(Len(-10), Len.pct(.83), Len(-10), Len.pct(.12))),
          Kf(clip: ClipInset(Len(-10), Len.pct(.12), Len(-10), Len.pct(.12))),
        ], dur: 440, ease: Ease.inOut, delay: 160),
        ..._nameIn('ts', 480),
      ];
    },
  ),

  // 3 — Paper Unfold ------------------------------------------------------------
  SplashDef(
    id: 'dat-paper-unfold',
    cat: 'dating',
    sub: 'relationship',
    name: 'Paper Unfold',
    line: 'A folded card opens from half to full with a soft shadow beneath it; the logo is printed across the fold.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Unfoldly', 'tagline': 'Say more than hello', 'mark': 'heart', 'bg': '#e9e4f2', 'ink': '#2a2340', 'accent': '#7d5ba6', 'homeBg': '#faf8fd', 'homeInk': '#2a2340'},
    build: (c) {
      final paper = cmix(c.bg, .25, const Color(0xFFFFFFFF));
      // `half(cls, top)`: 148 × 92, clipped to its rounded corners, the logo
      // printed across the fold (its top half on the top, the rest below).
      Widget half(String p, bool top) => Positioned(
            left: 0,
            top: top ? 0 : 92,
            child: Part(
              p,
              origin: Alignment.topCenter,
              child: ClipRRect(
                borderRadius: top ? const BorderRadius.vertical(top: Radius.circular(12)) : const BorderRadius.vertical(bottom: Radius.circular(12)),
                child: SizedBox(
                  width: 148,
                  height: 92,
                  child: ColoredBox(
                    color: paper,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(left: 30, top: top ? 48 : -44, child: c.mark(size: 88, color: c.accent)),
                      if (!top) Positioned.fill(child: Part('pu-shade', child: ColoredBox(color: c.ink))),
                    ]),
                  ),
                ),
              ),
            ),
          );
      final art = Perspective(
        depth: 520,
        child: SizedBox(
          width: 148,
          height: 184,
          child: Stack(clipBehavior: Clip.none, children: [
            // inset: 6px 4px -4px — a shadow under a box with no background.
            Positioned(
              left: 4,
              right: 4,
              top: 6,
              bottom: -4,
              child: Part('pu-shadow',
                  child: OuterShadow(shadows: [cssShadow(0, 14, 30, cmix(c.ink, .22, transparent))], radius: const BorderRadius.all(Radius.circular(14)))),
            ),
            half('pu-top', true),
            half('pu-bot', false),
            // Its inline opacity .1 is overridden by its fade (0 → 1), so it ends full ink.
            Positioned(left: 8, right: 8, top: 91, height: 1, child: Part('pu-crease', child: ColoredBox(color: cmix(c.ink, .10, transparent)))),
          ]),
        ),
      );
      return _col(c, [art], pre: 'pu', size: 46, gap: 30);
    },
    intro: (c) => [
      _fadeUp('pu-top', 0, 300, 12),
      // The lower half swings down open from edge-on.
      Tk('pu-bot', const [
        Kf(o: 0, t: Tf(y: 12, rotX: -88), off: 0),
        Kf(o: 1, t: Tf(y: 0, rotX: -70), off: .2, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0, rotX: 0), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 100),
      Tk('pu-shade', const [Kf(o: .3), Kf(o: 0)], dur: 460, ease: Ease.out, delay: 200),
      _fadeIn('pu-shadow', 300, 400),
      _fadeIn('pu-crease', 420, 300),
      ..._nameIn('pu', 480),
    ],
  ),

  // 4 — Answer Chips ------------------------------------------------------------
  SplashDef(
    id: 'dat-answer-chips',
    cat: 'dating',
    sub: 'relationship',
    name: 'Answer Chips',
    line: 'Three answer chips slide in one after another; the middle one fills with the accent as the chosen answer.',
    uses: const ['brand', 'tagline', 'colours', 'categories'],
    args: const {
      'brand': 'Answerbee',
      'tagline': 'Answers that start a conversation',
      'mark': 'chat',
      'categories': ['Sunday markets', 'Long walks', 'Board games'],
      'bg': '#f4f1ea',
      'ink': '#24302e',
      'accent': '#2f7d77',
      'homeBg': '#fbfaf6',
      'homeInk': '#24302e'
    },
    build: (c) {
      final words = c.a.ownCategories.take(3).toList();
      final line = _tint(c, 30);
      // The chosen chip's colours follow its fill (v 0 → 1): background
      // transparent → accent, text ink → bg, border tint(30) → accent.
      Widget chip(String w, double v) => Builder(builder: (context) {
            final b = cssBorderWidth(context, 1.5);
            return Container(
              padding: _chipPad(38, 18, b, 15),
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: c.accent.a * v),
                borderRadius: BorderRadius.circular(19),
                border: Border.all(color: Color.lerp(line, c.accent, v)!, width: b),
              ),
              child: Text(w,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: SplashFonts.sans(size: 15, weight: FontWeight.w600, color: Color.lerp(c.ink, c.bg, v), height: 1)),
            );
          });
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < words.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          i == 1 ? Part.builder('ac-chip$i', builder: (_, v) => chip(words[i], v.v ?? 1)) : Part('ac-chip$i', child: chip(words[i], 0)),
        ],
      ]);
      return _col(c, [art], pre: 'ac', size: 46, gap: 32);
    },
    intro: (c) {
      final n = math.min(3, c.a.ownCategories.length);
      return [
        for (var i = 0; i < n; i++) Tk('ac-chip$i', [Kf(o: 0, t: Tf(x: i.isOdd ? 24 : -24)), const Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: i * 70),
        if (n > 1) Tk('ac-chip1', const [Kf(v: 0), Kf(v: 1)], dur: 260, ease: Ease.out, delay: 400),
        ..._nameIn('ac', 480),
      ];
    },
  ),

  // 5 — Calm Arc ----------------------------------------------------------------
  SplashDef(
    id: 'dat-calm-arc',
    cat: 'dating',
    sub: 'relationship',
    name: 'Calm Arc',
    line: 'A soft arc fills most of the way round the logo and eases to rest, leaving a small gap open.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Steadily', 'tagline': 'Dating at your own pace', 'mark': 'knot', 'bg': '#e8eef0', 'ink': '#1f2d33', 'accent': '#4f8a9c', 'homeBg': '#f7fafb', 'homeInk': '#1f2d33'},
    build: (c) {
      final art = SizedBox(
        width: 164,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part('ca-track',
                  child: _svg(164, 164, [SvgShape.circle(82, 82, 74, stroke: c.ink.withValues(alpha: .12), width: 6, cap: StrokeCap.butt, join: StrokeJoin.miter)]))),
          Positioned.fill(
            child: Part.builder('ca-arc',
                builder: (_, v) => _svg(164, 164, [
                      // rotate(-54 82 82): the arc starts 54° above 3 o'clock.
                      SvgShape.circle(82, 82, 74, stroke: c.accent, width: 6, start: -54, dash: const [.8, 2], dashOffset: v.v ?? 0, pathLength: 1),
                    ])),
          ),
          Center(child: Part('ca-mark', child: c.mark(size: 84, color: c.ink))),
        ]),
      );
      return _col(c, [art], pre: 'ca', size: 46, gap: 28);
    },
    intro: (c) => [
      _fadeIn('ca-track', 0, 300),
      Tk('ca-arc', const [Kf(v: .84, o: 0), Kf(v: .5, o: 1, off: .25), Kf(v: 0, o: 1)], dur: 760, ease: Ease.out, delay: 40),
      Tk('ca-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 460, ease: Ease.out, delay: 140),
      ..._nameIn('ca', 460),
    ],
  ),

  // ===================== MATCHMAKING ===========================================

  // 6 — Wax Seal ----------------------------------------------------------------
  SplashDef(
    id: 'dat-wax-seal',
    cat: 'dating',
    sub: 'matchmaking',
    name: 'Wax Seal',
    line: 'An envelope appears, its flap swings closed, and a round seal with the logo presses down on the tip.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ardent House', 'tagline': 'Introductions, made with care', 'mark': 'spark', 'bg': '#f3ede4', 'ink': '#2a1f22', 'accent': '#9c3546', 'homeBg': '#fbf8f3', 'homeInk': '#2a1f22'},
    build: (c) {
      final art = Perspective(
        depth: 560,
        child: SizedBox(
          width: 176,
          height: 128,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('ws-body', child: Builder(builder: (context) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    color: _tint(c, 8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _tint(c, 24), width: cssBorderWidth(context, 1.5)),
                  ),
                );
              })),
            ),
            Positioned(
              left: 0,
              top: 0,
              child: Part('ws-flap',
                  origin: Alignment.topCenter,
                  child: ShapeClip(ClipPoly.pct(const [(0, 0), (1, 0), (.5, 1)]), child: _box(176, 78, _tint(c, 17)))),
            ),
            Positioned(
              left: 58,
              top: 48,
              child: Part(
                'ws-seal',
                child: Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [cssShadow(0, 4, 10, cmix(c.ink, .2, transparent))]),
                  child: c.mark(size: 34, color: c.bg),
                ),
              ),
            ),
          ]),
        ),
      );
      return _col(c, [art], pre: 'ws', size: 44, gap: 30);
    },
    intro: (c) => [
      _fadeUp('ws-body', 0, 320, 12),
      // The flap starts open (turned up above the envelope) and swings closed.
      Tk('ws-flap', const [
        Kf(o: 0, t: Tf(rotX: 180), off: 0),
        Kf(o: 1, t: Tf(rotX: 170), off: .15, ease: Ease.inOut),
        Kf(o: 1, t: Tf(rotX: 0), off: 1),
      ], dur: 480, ease: Ease.linear, delay: 60),
      // The seal presses down: from a touch larger to its size, no bounce.
      Tk('ws-seal', const [Kf(o: 0, t: Tf(s: 1.3)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 460),
      ..._nameIn('ws', 540),
    ],
  ),

  // 7 — Three Picks -------------------------------------------------------------
  SplashDef(
    id: 'dat-three-picks',
    cat: 'dating',
    sub: 'matchmaking',
    name: 'Three Picks',
    line: 'Three tall arched frames rise in turn, the middle one lifts a little higher, and a chip shows today’s picks.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {
      'brand': 'Pickwell',
      'tagline': 'Three introductions a day',
      'mark': 'star',
      'sale': 'Today’s 3 picks',
      'bg': '#13202a',
      'ink': '#eef3f6',
      'accent': '#8fc3d9',
      'homeBg': '#f5f8fa',
      'homeInk': '#13202a'
    },
    build: (c) {
      Widget frame(String p, double w, double h, bool mid) => Part(p, child: Builder(builder: (context) {
            return Container(
              width: w,
              height: h,
              decoration: BoxDecoration(
                color: mid ? cmix(c.accent, .14, c.bg) : null,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(w / 2), topRight: Radius.circular(w / 2), bottomLeft: const Radius.circular(12), bottomRight: const Radius.circular(12)),
                border: Border.all(color: mid ? c.accent : _tint(c, 34), width: cssBorderWidth(context, mid ? 2.5 : 2)),
              ),
            );
          }));
      final frames = SizedBox(
        height: 132,
        child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          frame('tp-l', 62, 98, false),
          const SizedBox(width: 14),
          frame('tp-m', 76, 118, true),
          const SizedBox(width: 14),
          frame('tp-r', 62, 98, false),
        ]),
      );
      final chip = Part('tp-chip', child: Builder(builder: (context) {
        final b = cssBorderWidth(context, 1.5);
        return Container(
          padding: _chipPad(32, 14, b, 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: cmix(c.accent, .6, transparent), width: b)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: 7, height: 7, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
            const SizedBox(width: 8),
            Text(c.a.sale ?? '', maxLines: 1, softWrap: false, overflow: TextOverflow.visible, style: SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.ink, height: 1)),
          ]),
        );
      }));
      return _col(c, [frames, const SizedBox(height: 22), chip], pre: 'tp', size: 46, gap: 22);
    },
    intro: (c) {
      Tk rise(String p, int delay) => Tk(p, const [Kf(o: 0, t: Tf(y: 34)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: delay);
      return [
        rise('tp-l', 0),
        Tk('tp-m', const [
          Kf(o: 0, t: Tf(y: 34), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(y: 0), off: .5),
          Kf(o: 1, t: Tf(y: 0), off: .6, ease: Ease.inOut),
          Kf(o: 1, t: Tf(y: -12), off: 1),
        ], dur: 680, ease: Ease.linear, delay: 80),
        rise('tp-r', 160),
        _fadeUp('tp-chip', 380, 300, 8),
        ..._nameIn('tp', 500),
      ];
    },
  ),

  // 8 — Foil Sweep --------------------------------------------------------------
  SplashDef(
    id: 'dat-foil-sweep',
    cat: 'dating',
    sub: 'matchmaking',
    name: 'Foil Sweep',
    line: 'The logo and name settle, then one slanted gold glint sweeps across the name like foil catching the light.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gildmere', 'tagline': 'Matchmaking, in confidence', 'mark': 'monogram', 'bg': '#0e1a17', 'ink': '#f2ede3', 'accent': '#d8b26a', 'homeBg': '#f8f6f1', 'homeInk': '#0e1a17'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('fs-mark', child: c.mark(size: 80, color: c.accent)),
        const SizedBox(height: 28),
        // `data-name-outer` on a box with no padding: nothing to port. The
        // gold copy fills the name's own box, so both fit the same.
        Stack(children: [
          Part('fs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 50))),
          Positioned.fill(child: Part('fs-gold', child: Line(c.a.brand, SplashFonts.word(c.accent, size: 50)))),
        ]),
        const SizedBox(height: 12),
        Part('fs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) {
      // A slanted band (18% wide, 10% lean) crosses the gold copy of the name once.
      ClipPoly band(double p) => ClipPoly.pct([(p / 100, -.2), ((p + 18) / 100, -.2), ((p + 8) / 100, 1.2), ((p - 10) / 100, 1.2)]);
      return [
        Tk('fs-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 400, ease: Ease.out),
        ..._nameIn('fs', 160, 380),
        Tk('fs-gold', [Kf(clip: band(-18)), Kf(clip: band(110))], dur: 420, ease: Ease.inOut, delay: 500),
        Tk('fs-gold', const [Kf(o: 0, off: 0), Kf(o: 1, off: .12), Kf(o: 1, off: .88), Kf(o: 0, off: 1)], dur: 420, ease: Ease.linear, delay: 500),
      ];
    },
  ),

  // 9 — Monogram Ink ------------------------------------------------------------
  SplashDef(
    id: 'dat-monogram-ink',
    cat: 'dating',
    sub: 'matchmaking',
    name: 'Monogram Ink',
    line: 'A fine frame draws round the app’s initial; the letter is inked from top to bottom as an outline, then fills.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Maison Rowe', 'tagline': 'Personal introductions', 'mark': 'monogram', 'bg': '#f5f0e6', 'ink': '#1f1a17', 'accent': '#8a6a3a', 'homeBg': '#fbf9f4', 'homeInk': '#1f1a17'},
    build: (c) {
      final base = SplashFonts.display(size: 92, weight: FontWeight.w600);
      // `<text x=60 y=100 text-anchor=middle>`: the outline (stroke 1.6, no
      // fill) and the filled letter, each its own 120 × 144 SVG.
      Widget letter(String p, bool fill) => Positioned.fill(
            child: Part(
              p,
              child: Stack(clipBehavior: Clip.none, children: [
                SvgText(_initial(c),
                    x: 60,
                    y: 100,
                    style: fill
                        ? base.copyWith(color: c.accent)
                        : base.copyWith(
                            foreground: Paint()
                              ..style = PaintingStyle.stroke
                              ..strokeWidth = 1.6
                              ..color = c.accent)),
              ]),
            ),
          );
      final art = SizedBox(
        width: 120,
        height: 144,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('mi-frame',
                builder: (_, v) => _svg(120, 144, [SvgShape.rect(1, 1, 118, 142, rx: 4, stroke: c.ink, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter)], draw: v.draw)),
          ),
          Positioned.fill(
            child: Part('mi-inner',
                child: _svg(120, 144, [SvgShape.rect(7, 7, 106, 130, rx: 2, stroke: c.ink.withValues(alpha: .35), width: 1, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          letter('mi-line', false),
          letter('mi-fill', true),
        ]),
      );
      return _col(c, [art], pre: 'mi', size: 44, gap: 30);
    },
    intro: (c) => [
      Moves.draw('mi-frame', 0, 520),
      _fadeIn('mi-inner', 240, 300),
      Tk('mi-line', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 420, ease: Ease.inOut, delay: 160),
      _fadeIn('mi-fill', 520, 300),
      ..._nameIn('mi', 500),
    ],
  ),

  // 10 — Curtain Part -----------------------------------------------------------
  SplashDef(
    id: 'dat-curtain-part',
    cat: 'dating',
    sub: 'matchmaking',
    name: 'Curtain Part',
    line: 'Two soft panels meet in the middle of a window, then gather to the sides to reveal the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cordelle', 'tagline': 'An introduction, unhurried', 'mark': 'heart', 'bg': '#1d1430', 'ink': '#f6eefa', 'accent': '#c7a2e6', 'homeBg': '#faf7fc', 'homeInk': '#1d1430'},
    build: (c) {
      final cloth = cmix(c.accent, .55, c.bg);
      final fold = cmix(c.accent, .35, c.bg);
      // `panel(cls, left)`: half the 144 × 164 window, gathered toward its own side.
      Widget panel(String p, bool left) => Positioned(
            top: 0,
            bottom: 0,
            left: left ? 0 : null,
            right: left ? null : 0,
            width: 72,
            child: Part(p,
                origin: left ? Alignment.centerLeft : Alignment.centerRight,
                child: DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(90, const Size(72, 164), [cloth, fold, cloth, fold, cloth], const [0, .25, .5, .75, 1])))),
          );
      const inner = BorderRadius.only(topLeft: Radius.circular(72), topRight: Radius.circular(72), bottomLeft: Radius.circular(10), bottomRight: Radius.circular(10));
      final art = SizedBox(
        width: 152,
        height: 172,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('cp-window', child: Builder(builder: (context) {
              return DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(76), topRight: Radius.circular(76), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14)),
                  border: Border.all(color: cmix(c.accent, .5, transparent), width: cssBorderWidth(context, 1.5)),
                ),
              );
            })),
          ),
          Positioned(
            left: 4,
            top: 4,
            width: 144,
            height: 164,
            child: ClipRRect(
              borderRadius: inner,
              child: Stack(children: [
                // place-items: center with margin-top 14: the 94 px margin box
                // centred in 164 → the 80 px logo at (32, 49).
                Positioned(left: 32, top: 49, child: Part('cp-mark', child: c.mark(size: 80, color: c.ink))),
                panel('cp-l', true),
                panel('cp-r', false),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, [art], pre: 'cp', size: 46, gap: 28);
    },
    intro: (c) {
      Tk gather(String p) => Tk(p, const [
            Kf(t: Tf(sx: 1), off: 0),
            Kf(t: Tf(sx: 1), off: .28, ease: Ease.inOut),
            Kf(t: Tf(sx: .14), off: 1),
          ], dur: 680, ease: Ease.linear);
      return [
        _fadeIn('cp-window', 0, 300),
        _fadeIn('cp-l', 0, 180),
        _fadeIn('cp-r', 0, 180),
        gather('cp-l'),
        gather('cp-r'),
        Tk('cp-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 440, ease: Ease.out, delay: 260),
        ..._nameIn('cp', 500),
      ];
    },
  ),
];
