// Entertainment splashes D (variants/ent-d.js) — kids TV and watchlists &
// reviews. Kids TV is soft springs and round, friendly shapes; watchlists are
// calm film-lover's craft. Everything is drawn: no posters, no stills. Frame 0
// is background only, the name lands last and holds still.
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

// ---- Local helpers (the ent-d.js helpers) ---------------------------------------

const Color _white = Color(0xFFFFFFFF);

/// ent-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// ent-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// ent-d.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// ent-d.js `blurIn` (default 340 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `nameIn(c, pre, d, dur)`: the name blurs in, the tagline follows 80 ms on.
List<Tk> _nameIn(String pre, num d, [int dur = 340]) => [_blurIn('$pre-word', d, dur), _fadeUp('$pre-tag', d + 80, 280, 6)];

/// `.sp-word` ('' = Fraunces) / `.sp-word.sans`.
Widget _word(SplashCtx c, String font, double size) => Line(c.a.brand, font == 'sans' ? SplashFonts.wordSans(c.ink, size: size) : SplashFonts.word(c.ink, size: size));

Widget _tag(SplashCtx c, String pre) => Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)));

/// `col(c, art, {pre, font, size, gap})`: an object, the name ([gap] under
/// it), the tagline 12 px under that — centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: _word(c, font, size)),
        const SizedBox(height: 12),
        _tag(c, pre),
      ]),
    );

/// `row(c, art, {pre, font, size, gap, tagGap})`: an object beside the name
/// (flex, centred, [gap] apart), the tagline under the pair. [under] are
/// absolutely placed children of the row, painted under the flex items.
Widget _row(SplashCtx c, Widget art, {required String pre, String font = 'sans', double size = 44, double gap = 16, double tagGap = 14, List<Widget> under = const []}) {
  final row = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
    art,
    SizedBox(width: gap),
    Part('$pre-word', child: _word(c, font, size)),
  ]);
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      under.isEmpty ? row : Stack(clipBehavior: Clip.none, children: [...under, row]),
      SizedBox(height: tagGap),
      _tag(c, pre),
    ]),
  );
}

/// ent-d.js `rating(v)`: a number out of 5 (`8/10` and anything over 5 are
/// halved); 4 when the value holds no number (JS `parseFloat`).
double _rating(String? v) {
  final s = (v ?? '').replaceFirst(',', '.');
  final m = RegExp(r'^\s*([+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)').firstMatch(s);
  if (m == null) return 4;
  final n = double.tryParse(m.group(1)!.replaceFirst(RegExp(r'\.$'), '')) ?? double.nan;
  if (!n.isFinite) return 4;
  return math.max(0, math.min(5, RegExp(r'/\s*10').hasMatch(s) || n > 5 ? n / 2 : n)).toDouble();
}

Color _hex(int rgb, [double a = 1]) => Color(0xFF000000 | rgb).withValues(alpha: a);

final List<SplashDef> entertainmentD = [
  // ===================== KIDS TV ==============================================

  // 1 — Crayon Scribble --------------------------------------------------------
  SplashDef(
    id: 'ent-crayon-scribble',
    cat: 'entertainment',
    sub: 'kidstv',
    name: 'Crayon Scribble',
    line: 'A thick crayon line draws the logo on a gently wobbling path, a waxy second pass follows it, then the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Scribbletown', 'tagline': 'Shows to giggle along to', 'mark': 'star', 'bg': '#fff5da', 'ink': '#2c2152', 'accent': '#ef5a3c', 'homeBg': '#fffaf0', 'homeInk': '#2c2152'},
    build: (c) {
      // .cs-art 132 × 132, transform-origin 66px 80px.
      final art = Part('cs-art',
          origin: const Alignment(0, 80 / 66 - 1),
          child: SizedBox.square(
            dimension: 132,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 4, top: 3, child: Opacity(opacity: .34, child: c.markPieces('cs-wax', size: 132, color: c.accent))),
              Positioned(left: 0, top: 0, child: c.markPieces('cs-line', size: 132, color: c.accent)),
            ]),
          ));
      return _col(c, art, pre: 'cs', font: 'sans', size: 46);
    },
    intro: (c) {
      Kf k(double r, double x, double y, double o, [Curve ease = Ease.inOut]) => Kf(t: Tf(x: x, y: y, rot: r), off: o, ease: ease);
      return [
        // The hand's wobble while it draws: small, slow, settling to still.
        Tk('cs-art', [k(-5, -3, 2, 0), k(3, 2, -1, .3), k(-2, -1, 1, .6), k(1, 0, 0, .82, Ease.out), const Kf(t: Tf(), off: 1)], dur: 720, ease: Ease.linear),
        ...c.drawMarkPieces('cs-line', 0, 520, step: 110),
        ...c.drawMarkPieces('cs-wax', 120, 500, step: 110),
        ..._nameIn('cs', 580),
      ];
    },
  ),

  // 2 — Peekaboo ---------------------------------------------------------------
  SplashDef(
    id: 'ent-peekaboo',
    cat: 'entertainment',
    sub: 'kidstv',
    name: 'Peekaboo',
    line: 'A round, friendly blob peeks up from the bottom edge, waves once, then hops up to sit beside the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Peeky', 'tagline': 'Little shows, big smiles', 'mark': 'spark', 'bg': '#cdeeff', 'ink': '#13305a', 'accent': '#ff8ab3', 'homeBg': '#f4fbff', 'homeInk': '#13305a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 88, 96);
      final blob = Part('pk-rise',
          child: SizedBox(
            width: 88,
            height: 96,
            child: Part('pk-peek',
                child: Stack(clipBehavior: Clip.none, children: [
                  // The arm (behind the body), turned about 18px 30px.
                  Positioned(
                    left: 0,
                    top: 22,
                    width: 22,
                    height: 34,
                    child: Part('pk-arm',
                        origin: const Alignment(18 / 11 - 1, 30 / 17 - 1),
                        child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 22, 34), shapes: [SvgShape.path('M17 30 6 6', stroke: c.accent, width: 12)])),
                  ),
                  Positioned.fill(
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.path('M44 6C70 6 84 30 84 58c0 24-14 34-40 34S4 82 4 58C4 30 18 6 44 6Z', fill: c.accent),
                      const SvgShape.ellipse(30, 26, 9, 6, rot: -24, fill: _white, opacity: .35),
                      SvgShape.circle(32, 46, 5.5, fill: c.ink),
                      SvgShape.circle(56, 46, 5.5, fill: c.ink),
                      const SvgShape.circle(33.6, 44.4, 1.6, fill: _white),
                      const SvgShape.circle(57.6, 44.4, 1.6, fill: _white),
                      SvgShape.path('M36 60q8 7 16 0', stroke: c.ink, width: 3.5),
                      const SvgShape.ellipse(24, 58, 5, 3, fill: _white, opacity: .4),
                      const SvgShape.ellipse(64, 58, 5, 3, fill: _white, opacity: .4),
                    ]),
                  ),
                ])),
          ));
      return _row(c, blob, pre: 'pk', size: 48, tagGap: 8);
    },
    intro: (c) {
      // From its seat beside the name down to just below the screen's edge:
      // 844 − 62 − the blob's top. The row is 96 tall (the blob), the tagline
      // 8 under it (15 px / 1.3 = 19.5), the column centred on the stage:
      // top = (844 − 123.5) / 2 = 360.25 → drop 422.
      const top = (844 - (96 + 8 + 15 * 1.3)) / 2;
      final drop = jsRound(844 - 62 - top).toDouble();
      Kf w(double deg, double o, [Curve ease = Ease.inOut]) => Kf(t: Tf(rot: deg), off: o, ease: ease);
      return [
        // Peek: the top of its head comes up over the bottom edge.
        Tk('pk-peek', const [Kf(t: Tf(y: 110)), Kf(t: Tf())], dur: 260, ease: Ease.out),
        // One wave, then the hop up to its seat on a soft spring.
        Tk('pk-arm', [w(0, 0), w(-34, .3), w(10, .62), w(-8, .84, Ease.out), const Kf(t: Tf(), off: 1)], dur: 360, ease: Ease.linear, delay: 150),
        Tk('pk-rise', [Kf(t: Tf(y: drop)), const Kf(t: Tf())], spring: Spring.soft, delay: 470),
        ..._nameIn('pk', 600),
      ];
    },
  ),

  // 3 — Rainbow Arc ------------------------------------------------------------
  SplashDef(
    id: 'ent-rainbow-arc',
    cat: 'entertainment',
    sub: 'kidstv',
    name: 'Rainbow Arc',
    line: 'Five pastel bands draw a rainbow arc one after another; the logo drops softly onto its top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Puddlejump', 'tagline': 'Bright shows for small days', 'mark': 'spark', 'bg': '#fdf4e8', 'ink': '#3b2a55', 'accent': '#7a5af5', 'homeBg': '#fffaf3', 'homeInk': '#3b2a55'},
    build: (c) {
      const bands = [0xffb4b4, 0xffd49e, 0xfff0a0, 0xb9e7b1, 0xa9d3ff];
      const vb = Rect.fromLTWH(0, 0, 232, 120);
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        Part('ra-mark', child: c.mark(size: 58, color: c.accent)),
        const SizedBox(height: 2),
        SizedBox(
          width: 232,
          height: 120,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < bands.length; i++)
              Positioned.fill(
                child: Part.builder('ra-band$i', builder: (_, v) {
                  final r = 107.0 - i * 14;
                  return SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M${116 - r} 116A$r $r 0 0 1 ${116 + r} 116', stroke: _hex(bands[i]), width: 14.5)]);
                }),
              ),
          ]),
        ),
      ]);
      return _col(c, art, pre: 'ra', font: 'sans', size: 44, gap: 24);
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) _draw('ra-band$i', i * 60, 440),
      Tk('ra-mark', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 440),
      Tk('ra-mark', const [Kf(t: Tf(y: -26, s: .9)), Kf(t: Tf())], spring: Spring.soft, delay: 440),
      ..._nameIn('ra', 560),
    ],
  ),

  // 4 — Jelly TV ---------------------------------------------------------------
  SplashDef(
    id: 'ent-jelly-tv',
    cat: 'entertainment',
    sub: 'kidstv',
    name: 'Jelly TV',
    line: 'A round little TV bounces in and jiggles like jelly; its screen switches on to show the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Jiggle', 'tagline': 'Cartoons, songs and naps', 'mark': 'play', 'bg': '#ffe4ec', 'ink': '#3a1840', 'accent': '#4fbfae', 'homeBg': '#fff7f9', 'homeInk': '#3a1840'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 184, 174);
      Widget svg(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = Part('jt-pop',
          child: SizedBox(
            width: 184,
            height: 174,
            child: Part('jt-jig',
                origin: const Alignment(0, 170 / 87 - 1),
                child: Stack(clipBehavior: Clip.none, children: [
                  svg('jt-ant0', SvgShape.path('M80 38 62 10', stroke: c.ink, width: 5)),
                  svg('jt-ant1', SvgShape.path('M104 38 122 10', stroke: c.ink, width: 5)),
                  svg('jt-ball0', SvgShape.circle(62, 9, 7, fill: c.accent)),
                  svg('jt-ball1', SvgShape.circle(122, 9, 7, fill: c.accent)),
                  Positioned.fill(
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.rect(38, 152, 28, 18, rx: 9, fill: c.ink),
                      SvgShape.rect(118, 152, 28, 18, rx: 9, fill: c.ink),
                      SvgShape.rect(6, 36, 172, 124, rx: 40, fill: c.accent),
                      SvgShape.rect(24, 52, 136, 92, rx: 26, fill: c.ink, opacity: .9),
                      const SvgShape.ellipse(40, 48, 12, 5, fill: _white, opacity: .3),
                    ]),
                  ),
                  Positioned(
                    left: 24,
                    top: 52,
                    width: 136,
                    height: 92,
                    child: Part('jt-screen',
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: _hex(0xfffaf3), borderRadius: BorderRadius.circular(26)),
                          child: Center(child: Part('jt-mark', child: c.mark(size: 54, color: c.ink))),
                        )),
                  ),
                ])),
          ));
      return _col(c, art, pre: 'jt', font: 'sans', size: 46, gap: 26);
    },
    intro: (c) {
      Kf j(double sx, double sy, double o, [Curve ease = Ease.inOut]) => Kf(t: Tf(sx: sx, sy: sy), off: o, ease: ease);
      final thin = ClipInset.pct(.46, .08, .46, .08, radius: 26);
      return [
        Tk('jt-pop', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
        Tk('jt-pop', const [Kf(t: Tf(y: 34, s: .82)), Kf(t: Tf())], spring: Spring.pop),
        // The jelly: squash, stretch, a smaller squash, still.
        Tk('jt-jig', [j(1, 1, 0), j(1.09, .91, .24), j(.95, 1.05, .5), j(1.02, .98, .76, Ease.out), const Kf(t: Tf(), off: 1)], dur: 560, ease: Ease.linear, delay: 230),
        for (var i = 0; i < 2; i++) _draw('jt-ant$i', 180 + i * 50, 260, Ease.out),
        for (var i = 0; i < 2; i++) Tk('jt-ball$i', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 380 + i * 50),
        // The screen switches on: a soft line opening to the full picture.
        Tk('jt-screen', [Kf(clip: thin, o: 0), Kf(clip: thin, o: 1, off: .2), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 26), o: 1)], dur: 340, ease: Ease.out, delay: 400),
        Moves.scaleIn('jt-mark', 520, from: .9, dur: 300),
        ..._nameIn('jt', 600),
      ];
    },
  ),

  // 5 — Sticker Peel -----------------------------------------------------------
  SplashDef(
    id: 'ent-sticker-peel',
    cat: 'entertainment',
    sub: 'kidstv',
    name: 'Sticker Peel',
    line: 'A puffy star sticker lifts off its backing card at one corner and floats down to stick beside the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stickaboo', 'tagline': 'Collect a show, earn a star', 'mark': 'star', 'bg': '#e6f3ff', 'ink': '#1f2a5c', 'accent': '#ffb21f', 'homeBg': '#f6faff', 'homeInk': '#1f2a5c'},
    build: (c) {
      const star = 'M32 5.5l7.6 16.2 17.7 2.1-13 12.2 3.4 17.5L32 44.8l-15.7 8.7 3.4-17.5-13-12.2 17.7-2.1z';
      // The backing card: absolute in the row, left calc(50% − 60px), top −156.
      final back = Positioned(
        left: 0,
        right: 0,
        top: -156,
        height: 120,
        child: Center(
          child: Part('sk-back',
              child: SizedBox.square(
                dimension: 120,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(24), boxShadow: [cssShadow(0, 2, 0, _hex(0x1f2a5c, .08))]),
                  child: Stack(children: [
                    Positioned(
                      left: 16,
                      top: 16,
                      width: 88,
                      height: 88,
                      // opacity .1 on the whole path (fill and its .1 stroke).
                      child: Opacity(
                        opacity: .1,
                        child: SvgPaint(shapes: [SvgShape.path(star, fill: c.ink, stroke: c.ink.withValues(alpha: .1), width: 7)]),
                      ),
                    ),
                  ]),
                ),
              )),
        ),
      );
      final slot = SizedBox.square(
        dimension: 66,
        child: Part('sk-travel',
            child: Part('sk-lift',
                origin: const Alignment(58 / 33 - 1, 58 / 33 - 1),
                child: DropShadow(
                  y: 3,
                  blur: 4,
                  color: _hex(0x1f2a5c, .22),
                  child: SvgPaint(width: 66, height: 66, shapes: [
                    const SvgShape.path(star, fill: _white, stroke: _white, width: 7),
                    SvgShape.path(star, fill: c.accent, stroke: c.accent, width: 2),
                    const SvgShape.path('M24 22l4.6-1', stroke: _white, width: 3, opacity: .7),
                    SvgShape.circle(26.5, 33, 2.6, fill: c.ink),
                    SvgShape.circle(37.5, 33, 2.6, fill: c.ink),
                    SvgShape.path('M28 39q4 3.5 8 0', stroke: c.ink, width: 2.4),
                  ]),
                ))),
      );
      return _row(c, slot, pre: 'sk', size: 44, gap: 14, under: [back]);
    },
    intro: (c) {
      // From the backing's centre to the slot beside the name (layout px):
      // the row's offsetWidth = slot 66 + gap 14 + the name; its height the
      // slot's 66 (the 44 px name is shorter).
      final rw = jsRound(66 + 14 + SplashFonts.measure(c.a.brand, face: SplashFace.sans, size: 44, weight: FontWeight.w700, ls: -.03));
      const rh = 66;
      final dx = rw / 2 - 33, dy = -96 - rh / 2;
      Kf l(double rot, double s, double o, [Curve ease = Ease.out]) => Kf(t: Tf(rot: rot, s: s), off: o, ease: ease);
      return [
        Tk('sk-back', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .18), Kf(o: 1, off: .62, ease: Ease.out), Kf(o: 0, off: 1)], dur: 860, ease: Ease.linear),
        Tk('sk-lift', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
        // The peel: a corner lifts (turn + grow), then it lays flat as it sticks.
        Tk('sk-lift', [l(0, 1, 0, Ease.inOut), l(-16, 1.12, .32), l(5, 1.04, .72), const Kf(t: Tf(), off: 1)], dur: 780, ease: Ease.linear, delay: 80),
        Tk('sk-travel', [Kf(t: Tf(x: dx, y: dy)), const Kf(t: Tf())], spring: Spring.soft, delay: 330),
        ..._nameIn('sk', 580),
      ];
    },
  ),

  // ===================== WATCHLISTS & REVIEWS =================================

  // 6 — Star Rating ------------------------------------------------------------
  SplashDef(
    id: 'ent-star-rating',
    cat: 'entertainment',
    sub: 'watchlist',
    name: 'Star Rating',
    line: 'Five outlined stars fill with gold from left to right up to the rating (half stars too), then the name.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Reelnote', 'tagline': 'Every film you have loved', 'mark': 'star', 'bg': '#16171d', 'ink': '#f3f1ea', 'accent': '#f2b84b', 'sale': '4.5 ★', 'homeBg': '#f7f5ef', 'homeInk': '#16171d'},
    build: (c) {
      const p = 'M12 2.4l2.9 6 6.6.8-4.9 4.6 1.3 6.5L12 17.1l-5.9 3.2 1.3-6.5-4.9-4.6 6.6-.8z';
      const vb = Rect.fromLTWH(0, 0, 24, 24);
      final r = _rating(c.a.sale);
      Widget star(int i) => Part('sr-s$i',
          child: SizedBox.square(
            dimension: 34,
            child: Stack(children: [
              Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(p, stroke: c.ink.withValues(alpha: c.ink.a * .32), width: 1.4)])),
              // clip-path inset(0 100% 0 0) at rest: only the stars the
              // rating reaches are ever shown (their track holds it before).
              if (r - i > 0) Positioned.fill(child: Part('sr-f$i', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(p, fill: c.accent, stroke: c.accent, width: 1.4)]))),
            ]),
          ));
      final art = Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 5; i++) ...[if (i > 0) const SizedBox(width: 8), star(i)],
        const SizedBox(width: 8 + 8),
        Part('sr-val', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 17, weight: FontWeight.w600, height: 1, color: c.ink))),
      ]);
      return _col(c, art, pre: 'sr', size: 48, gap: 26);
    },
    intro: (c) {
      final r = _rating(c.a.sale);
      final out = <Tk>[
        for (var i = 0; i < 5; i++) Moves.scaleIn('sr-s$i', i * 45, from: .86, dur: 260),
      ];
      // One continuous sweep: each star fills in turn, as far as the rating.
      var t = 160;
      for (var i = 0; i < 5; i++) {
        final part = math.max(0.0, math.min(1.0, r - i));
        if (part == 0) continue;
        final dur = jsRound(50 + part * 60);
        out.add(Tk('sr-f$i', [const Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0))), Kf(clip: ClipInset(const Len(0), Len.pct(toFixed((1 - part) * 100, 1) / 100), const Len(0), const Len(0)))],
            dur: dur, ease: part < 1 ? Ease.out : Ease.linear, delay: t));
        t += dur;
      }
      out.add(_fadeIn('sr-val', math.min(t, 560), 240));
      out.addAll(_nameIn('sr', 460));
      return out;
    },
  ),

  // 7 — Diary Page -------------------------------------------------------------
  SplashDef(
    id: 'ent-diary-page',
    cat: 'entertainment',
    sub: 'watchlist',
    name: 'Diary Page',
    line: 'A notebook page turns over to a fresh, dated diary entry; the logo and the name are written on it.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Slowreel', 'tagline': 'A diary for every film', 'mark': 'play', 'bg': '#e9e1d2', 'ink': '#2a2420', 'accent': '#b2452f', 'sale': 'Fri 13 Nov', 'homeBg': '#f8f5ef', 'homeInk': '#2a2420'},
    build: (c) {
      const w = 300.0, h = 360.0;
      const radius = BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(16), bottomRight: Radius.circular(16), bottomLeft: Radius.circular(4));
      final ink = _hex(0x2a2420);
      // SVG lines: no stroke-linecap → butt.
      Widget lines(double op) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, w, h), width: w, height: h, shapes: [
            for (var i = 0; i < 10; i++) SvgShape.path('M20 ${64 + i * 30}H${w - 20}', stroke: c.ink, width: 1, opacity: op, cap: StrokeCap.butt),
            SvgShape.path('M40 0V$h', stroke: c.accent, width: 1.2, opacity: .32, cap: StrokeCap.butt),
          ]);
      final sale = c.a.sale ?? '';
      final page = DecoratedBox(
        decoration: BoxDecoration(
          color: _hex(0xfbf7ee),
          borderRadius: radius,
          // CSS order (first on top) reversed for Flutter.
          boxShadow: [cssShadow(0, 14, 30, ink.withValues(alpha: .12)), cssShadow(0, 1, 0, ink.withValues(alpha: .08))],
        ),
        child: Stack(children: [
          Positioned.fill(child: lines(.09)),
          Positioned.fill(
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                // An empty date div is 0 px tall.
                Part('dp-date',
                    child: sale.isEmpty ? const SizedBox.shrink() : Line(sale, SplashFonts.grotesk(size: 12.5, weight: FontWeight.w600, height: 1, ls: .14, color: c.accent), upper: true)),
                const SizedBox(height: 22),
                Part('dp-mark', child: c.mark(size: 54, color: c.ink)),
                const SizedBox(height: 20),
                Part('dp-word', child: _word(c, '', 42)),
                const SizedBox(height: 12),
                _tag(c, 'dp'),
              ]),
            ),
          ),
        ]),
      );
      final turn = Part.builder('dp-turn',
          origin: Alignment.centerLeft,
          builder: (_, v) => Backface(
                t: v.t,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [_hex(0xefe8da), _hex(0xf8f3e8), _hex(0xf1ebde)], stops: const [0, .7, 1]),
                    borderRadius: radius,
                    boxShadow: [cssShadow(0, 1, 0, ink.withValues(alpha: .08))],
                  ),
                  child: lines(.12),
                ),
              ));
      return Center(
        child: Part('dp-book',
            child: SizedBox(
              width: w,
              height: h,
              // perspective: 1100px (origin 50% 50%) for the turning page.
              child: Perspective(
                depth: 1100,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(child: page),
                  Positioned.fill(child: turn),
                  Positioned(
                    left: 0,
                    top: 0,
                    bottom: 0,
                    width: 9,
                    child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), bottomLeft: Radius.circular(4)))),
                  ),
                ]),
              ),
            )),
      );
    },
    intro: (c) => [
      _fadeUp('dp-book', 0, 300, 10),
      // The old page turns away on its spine (in-out, like a hand).
      Tk('dp-turn', const [Kf(t: Tf()), Kf(t: Tf(rotY: -180))], dur: 520, ease: Ease.inOut, delay: 120),
      Tk('dp-turn', const [Kf(o: 1, off: 0, ease: Ease.out), Kf(o: 1, off: .7, ease: Ease.out), Kf(o: 0, off: 1)], dur: 640, ease: Ease.linear),
      _fadeIn('dp-date', 400, 260),
      _fadeUp('dp-mark', 440, 300, 6),
      ..._nameIn('dp', 460, 320),
    ],
  ),

  // 8 — Clapper Snap -----------------------------------------------------------
  SplashDef(
    id: 'ent-clapper-snap',
    cat: 'entertainment',
    sub: 'watchlist',
    name: 'Clapper Snap',
    line: 'A clapperboard arm snaps shut with one small bounce; the slate below it carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Slatehouse', 'tagline': 'Log every film you watch', 'mark': 'play', 'bg': '#101216', 'ink': '#f1efe9', 'accent': '#e9c46a', 'homeBg': '#f6f4ef', 'homeInk': '#101216'},
    build: (c) {
      final slate = _hex(0x2a2e37);
      // Seven slanted stripes (skewX −32° about their centres) on an ink bar.
      Widget bar(BorderRadius r) => ClipRRect(
            borderRadius: r,
            child: ColoredBox(
              color: c.ink,
              child: Stack(clipBehavior: Clip.none, children: [
                for (var i = 0; i < 7; i++)
                  Positioned(
                    left: i * 36.0 - 6,
                    top: -6,
                    width: 18,
                    height: 40,
                    child: Transform(alignment: Alignment.center, transform: Matrix4.skewX(-32 * math.pi / 180), child: ColoredBox(color: slate)),
                  ),
              ]),
            ),
          );
      final art = Part('cl-board',
          child: SizedBox(
            width: 204,
            height: 176,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 0,
                top: 0,
                width: 204,
                height: 28,
                child: Part('cl-arm', origin: const Alignment(6 / 102 - 1, 1), child: bar(BorderRadius.circular(6))),
              ),
              Positioned(
                left: 0,
                top: 32,
                width: 204,
                height: 144,
                child: Part('cl-body',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Positioned(left: 0, top: 0, width: 204, height: 28, child: bar(const BorderRadius.vertical(top: Radius.circular(6)))),
                      Positioned(
                        left: 0,
                        top: 28,
                        width: 204,
                        height: 116,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: slate, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12))),
                          child: Stack(clipBehavior: Clip.none, children: [
                            Positioned.fill(
                              child: SvgPaint(
                                  viewBox: const Rect.fromLTWH(0, 0, 204, 116),
                                  shapes: [SvgShape.path('M14 80H190M102 80V104', stroke: c.ink, width: 1.5, opacity: .28, cap: StrokeCap.butt, join: StrokeJoin.miter)]),
                            ),
                            Positioned(left: 76, top: 14, child: c.mark(size: 52, color: c.accent)),
                          ]),
                        ),
                      ),
                    ])),
              ),
            ]),
          ));
      return _col(c, art, pre: 'cl', size: 46, gap: 28);
    },
    intro: (c) {
      Kf a(double deg, double o, Curve? ease) => Kf(t: Tf(rot: deg), off: o, ease: ease);
      return [
        _fadeUp('cl-board', 0, 280, 12),
        // Open, then shut fast, one small bounce, rest.
        Tk('cl-arm', [a(-30, 0, Ease.inOut), a(0, .4, Ease.out), a(-7, .64, Ease.out), const Kf(t: Tf(), off: 1)], dur: 440, ease: Ease.linear, delay: 240),
        // The board takes the hit: a 3 px nudge down and back.
        Tk('cl-body', const [Kf(t: Tf(), off: 0), Kf(t: Tf(), off: .4, ease: Ease.out), Kf(t: Tf(y: 3), off: .55, ease: Ease.out), Kf(t: Tf(), off: 1)], dur: 440, ease: Ease.linear, delay: 240),
        ..._nameIn('cl', 480),
      ];
    },
  ),

  // 9 — Film Strip -------------------------------------------------------------
  SplashDef(
    id: 'ent-film-strip',
    cat: 'entertainment',
    sub: 'watchlist',
    name: 'Film Strip',
    line: 'A sprocketed film strip glides sideways and slows to a stop on the one frame that holds the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Spoolbox', 'tagline': 'Your watchlist, frame by frame', 'mark': 'play', 'bg': '#0f1115', 'ink': '#f4f2ec', 'accent': '#ff7a59', 'homeBg': '#f6f4ef', 'homeInk': '#0f1115'},
    build: (c) {
      const n = 11, p = 110.0, t = 5, sw = n * p, win = 358.0;
      final shapes = <SvgShape>[
        SvgShape.rect(0, 0, sw, 132, fill: _hex(0x1b1e25)),
        for (var i = 0; i < sw ~/ 22; i++) ...[
          SvgShape.rect(i * 22.0 + 5, 9, 12, 11, rx: 3, fill: c.bg),
          SvgShape.rect(i * 22.0 + 5, 112, 12, 11, rx: 3, fill: c.bg),
        ],
        for (var i = 0; i < n; i++) SvgShape.rect(i * p + 7, 28, 96, 76, rx: 6, fill: _hex(i == t ? 0x343946 : 0x262a33)),
      ];
      final clear = c.bg.withValues(alpha: 0);
      final art = Part('fs-win',
          child: SizedBox(
            width: win,
            height: 132,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: win / 2 - (t * p + p / 2),
                  top: 0,
                  width: sw,
                  height: 132,
                  child: Part('fs-strip',
                      child: Stack(clipBehavior: Clip.none, children: [
                        Positioned.fill(child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, sw, 132), shapes: shapes)),
                        Positioned(
                          left: t * p + 7,
                          top: 28,
                          width: 96,
                          height: 76,
                          child: Part('fs-lit',
                              child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .16, _hex(0x343946)), borderRadius: BorderRadius.circular(6)))),
                        ),
                        Positioned(left: t * p + 7 + 24, top: 28 + 14, child: Part('fs-mark', child: c.mark(size: 48, color: c.accent))),
                      ])),
                ),
                Positioned(left: 0, top: 0, bottom: 0, width: 64, child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [c.bg, clear])))),
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 64,
                  child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft, colors: [c.bg, clear]))),
                ),
              ]),
            ),
          ));
      return _col(c, art, pre: 'fs', size: 46, gap: 30);
    },
    intro: (c) => [
      _fadeIn('fs-win', 0, 220),
      // Six frames' travel, decelerating to a stop on the logo's frame.
      Tk('fs-strip', const [Kf(t: Tf(x: 660)), Kf(t: Tf())], dur: 700, ease: Ease.out),
      _fadeIn('fs-lit', 520, 260),
      Moves.scaleIn('fs-mark', 520, from: .92, dur: 280),
      ..._nameIn('fs', 480),
    ],
  ),

  // 10 — Heart to Check --------------------------------------------------------
  SplashDef(
    id: 'ent-heart-check',
    cat: 'entertainment',
    sub: 'watchlist',
    name: 'Heart to Check',
    line: 'A heart outline draws, then the same line unwinds into a check mark — added to the list — and the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Listwell', 'tagline': 'Saved for movie night', 'mark': 'check', 'bg': '#1b1420', 'ink': '#f6eef3', 'accent': '#ff5c8a', 'homeBg': '#faf6f8', 'homeInk': '#1b1420'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 140, 132);
      const heart = 'M70 116C34 92 12 70 12 46 12 28 26 15 42 15c12 0 22 7 28 18 6-11 16-18 28-18 16 0 30 13 30 31 0 24-22 46-58 70Z';
      return _col(
        c,
        SizedBox(
          width: 140,
          height: 132,
          child: Stack(clipBehavior: Clip.none, children: [
            // The heart's dash '1 2' at an animated offset (v): 1.02 → 0
            // draws it, 0 → −1.03 runs the line off its end. At rest (no
            // track) it has run off.
            Positioned.fill(
              child: Part.builder('hc-heart',
                  builder: (_, v) => SvgPaint(viewBox: vb, shapes: [SvgShape.path(heart, stroke: c.accent, width: 8, dash: Moves.lineDash, dashOffset: v.v ?? -1.03, pathLength: 1)])),
            ),
            Positioned.fill(child: Part.builder('hc-check', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M34 68 60 94 108 40', stroke: c.accent, width: 10)]))),
          ]),
        ),
        pre: 'hc',
        size: 48,
        gap: 28,
      );
    },
    intro: (c) => [
      // One stroke track: the heart draws, holds a beat, then its line runs
      // off its end as the check draws in its place.
      Moves.drawErase('hc-heart', 660, holdFrom: .576, holdTo: .606, end: -1.03),
      _draw('hc-check', 500, 280, Ease.out),
      ..._nameIn('hc', 480),
    ],
  ),
];
