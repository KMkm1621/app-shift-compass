// Entertainment splashes A (variants/ent-a.js) — streaming and live TV.
// Cinematic and calm: dark rooms, soft light, slow in-out moves; nothing
// flashes. Posters and stills are abstract tint blocks only. Frame 0 is
// background only, the name lands last and holds still.
import 'dart:ui' as ui;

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

// ---- Local helpers (the ent-a.js helpers) ---------------------------------------

/// ent-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// ent-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// ent-a.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for sweeps and fills.
const Curve _calm = Cubic(.45, 0, .25, 1);

/// The name style for `col`'s `font` ('' = Fraunces, 'sans', 'grotesk').
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]), the tagline (margin-top 12) — centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A rounded box of one colour.
Widget _fill(Color color, double r) => DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r)));

final List<SplashDef> entertainmentA = [
  // ===================== STREAMING ===========================================

  // 1 — Screen Glow Wake ------------------------------------------------------
  SplashDef(
    id: 'ent-screen-glow-wake',
    cat: 'entertainment',
    sub: 'streaming',
    name: 'Screen Glow Wake',
    line: 'A dark screen warms from its centre outward like a TV turning on; the logo appears inside it and the name below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Duskreel', 'tagline': 'Films for the late hours', 'mark': 'play', 'bg': '#09090d', 'ink': '#f6f2ea', 'accent': '#ffb35c', 'homeBg': '#111117', 'homeInk': '#f6f2ea'},
    build: (c) {
      final art = Part('gw-screen',
          child: SizedBox(
            width: 250,
            height: 156,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(child: ColoredBox(color: cmix(c.ink, .05, c.bg))),
                // The inset ring paints under the children (the glow covers it).
                Positioned.fill(child: InsetShadow(spread: 1.5, color: cmix(c.ink, .16, transparent), radius: 18)),
                Positioned.fill(
                  child: Part('gw-glow',
                      child: RadialGlow(
                        size: const Size(.7, .75),
                        colors: [cmix(c.accent, .62, c.bg), cmix(c.accent, .26, c.bg), cmix(c.accent, .08, c.bg)],
                        stops: const [0, .48, 1],
                      )),
                ),
                Positioned(left: 93, top: 46, child: Part('gw-mark', child: c.mark(size: 64, color: c.ink))),
              ]),
            ),
          ));
      return _col(c, art, pre: 'gw', font: 'grotesk', size: 46);
    },
    intro: (c) => [
      _fadeIn('gw-screen', 0, 280),
      // The picture warms from the centre out (a circle opening, 560 ms).
      Tk('gw-glow', const [Kf(o: 0, clip: ClipCircle(Len.pct(0))), Kf(o: 1, clip: ClipCircle(Len.pct(.75)))], dur: 560, ease: Ease.out, delay: 90),
      Tk('gw-mark', const [Kf(o: 0, t: Tf(s: .92), blur: 4), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 400, ease: Ease.out, delay: 320),
      ..._nameIn('gw', 500),
    ],
  ),

  // 2 — Spotlight Sweep -------------------------------------------------------
  SplashDef(
    id: 'ent-spotlight-sweep',
    cat: 'entertainment',
    sub: 'streaming',
    name: 'Spotlight Sweep',
    line: 'A soft spotlight glides across a dark stage from the left and comes to rest on the logo; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stagelight', 'tagline': 'Every show, front row', 'mark': 'play', 'bg': '#0b0a0f', 'ink': '#fff6e8', 'accent': '#f2c46b', 'homeBg': '#121118', 'homeInk': '#fff6e8'},
    build: (c) {
      final art = SizedBox(
        width: 96,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -152,
            top: -152,
            width: 400,
            height: 400,
            child: Part('ss-light',
                child: ClipOval(
                  // radial-gradient(circle, …): the default farthest-corner circle.
                  child: RadialGlow(
                    farthestCorner: true,
                    premul: true,
                    colors: [cmix(c.accent, .34, transparent), cmix(c.accent, .12, transparent), c.accent.withValues(alpha: 0)],
                    stops: const [0, .34, .62],
                  ),
                )),
          ),
          Positioned(left: 8, top: 8, child: Part('ss-mark', child: c.mark(size: 80, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ss', size: 48, gap: 34);
    },
    intro: (c) => [
      _fadeIn('ss-light', 0, 260),
      // One unhurried sweep, in-out, that settles on the logo.
      Tk('ss-light', const [Kf(t: Tf(x: -230, s: .9)), Kf(t: Tf(s: 1))], dur: 680, ease: _calm),
      Tk('ss-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 360),
      ..._nameIn('ss', 520),
    ],
  ),

  // 3 — Poster Wall Pull-back -------------------------------------------------
  SplashDef(
    id: 'ent-poster-wall-pullback',
    cat: 'entertainment',
    sub: 'streaming',
    name: 'Poster Wall Pull-back',
    line: 'A wall of blurred tint tiles pulls back from close up and settles behind the logo, dimmed so the name reads.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bingeworth', 'tagline': 'Something new every night', 'mark': 'play', 'bg': '#0c0e16', 'ink': '#ffffff', 'accent': '#7c8cff', 'homeBg': '#12141e', 'homeInk': '#ffffff'},
    build: (c) {
      const mix = [('accent', .28), ('ink', .09), ('accent', .15), ('ink', .13), ('accent', .21), ('ink', .06)];
      // A 336 × 560 grid, 4 × 6, gap 10: tiles 76.5 × 85.
      const tw = (336 - 30) / 4, th = (560 - 50) / 6;
      final tiles = [
        for (var i = 0; i < 24; i++)
          Positioned(
            left: (i % 4) * (tw + 10),
            top: (i ~/ 4) * (th + 10),
            width: tw,
            height: th,
            child: _fill(cmix(mix[(i * 5 + (i >> 2)) % mix.length].$1 == 'accent' ? c.accent : c.ink, mix[(i * 5 + (i >> 2)) % mix.length].$2, c.bg), 10),
          ),
      ];
      return Stack(fit: StackFit.expand, children: [
        Center(
          child: Part('pw-wall',
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5, tileMode: TileMode.decal),
                child: SizedBox(width: 336, height: 560, child: Stack(children: tiles)),
              )),
        ),
        Positioned.fill(
          child: Part('pw-scrim',
              child: LayoutBuilder(
                builder: (_, k) => RadialGlow(
                  // ellipse 260px 220px at 50% 50% (radii in px of the stage).
                  size: Size(260 / k.maxWidth, 220 / k.maxHeight),
                  premul: true,
                  colors: [c.bg, c.bg, cmix(c.bg, .85, transparent), c.bg.withValues(alpha: 0)],
                  stops: const [0, .4, .7, 1],
                ),
              )),
        ),
        _col(c, Part('pw-mark', child: c.mark(size: 72, color: c.ink)), pre: 'pw', font: 'grotesk', size: 46, gap: 24),
      ]);
    },
    intro: (c) => [
      _fadeIn('pw-wall', 0, 240),
      // Pull back: from close on the wall to the whole wall, one long ease-out.
      Tk('pw-wall', const [Kf(t: Tf(s: 1.9)), Kf(t: Tf(s: 1))], dur: 820, ease: Ease.out),
      _fadeIn('pw-scrim', 220, 420),
      Tk('pw-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 360),
      ..._nameIn('pw', 500),
    ],
  ),

  // 4 — Play Unfold -----------------------------------------------------------
  SplashDef(
    id: 'ent-play-unfold',
    cat: 'entertainment',
    sub: 'streaming',
    name: 'Play Unfold',
    line: 'A play triangle turns from edge-on to face front, then rises whole above the name as it lands.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Playloft', 'tagline': 'Press play on tonight', 'mark': 'play', 'bg': '#0b0b10', 'ink': '#ffffff', 'accent': '#e5484d', 'homeBg': '#131319', 'homeInk': '#ffffff'},
    build: (c) {
      // One whole triangle, 84 × 102 (viewBox 112 × 136), nudged 8 px right
      // (position: relative; left: 8px) so its weight sits over the name.
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Transform.translate(
            offset: const Offset(8, 0),
            child: Part('pu-play',
                child: SvgPaint(
                  viewBox: const Rect.fromLTWH(0, 0, 112, 136),
                  width: 84,
                  height: 102,
                  shapes: [SvgShape.path('M6 6L106 68L6 130Z', fill: c.accent, stroke: c.accent, width: 10, join: StrokeJoin.round)],
                )),
          ),
          const SizedBox(height: 28),
          Part('pu-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
          const SizedBox(height: 12),
          Part('pu-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      // It turns face front a little large in the middle of the screen (56 px
      // below its place), then rises and settles above the name.
      // translateY(y) perspective(700px) rotateY(a) scale(s).
      Tk('pu-play', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out),
      Tk(
          'pu-play',
          const [
            Kf(t: Tf(y: 56, persp: 700, rotY: 86, s: 1.2), off: 0, ease: _calm),
            Kf(t: Tf(y: 56, persp: 700, rotY: 0, s: 1.2), off: .52, ease: Ease.inOut),
            Kf(t: Tf(persp: 700), off: 1),
          ],
          dur: 820,
          ease: Ease.linear),
      Tk('pu-word', const [Kf(o: 0, t: Tf(s: .94), blur: 6), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 340, ease: Ease.out, delay: 600),
      _fadeUp('pu-tag', 690, 300, 6),
    ],
  ),

  // 5 — Next Up ---------------------------------------------------------------
  SplashDef(
    id: 'ent-next-up',
    cat: 'entertainment',
    sub: 'streaming',
    name: 'Next Up',
    line: 'A thin ring fills once around the logo like an "up next" countdown, then the name lands.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Queuewell', 'tagline': 'The next episode is ready', 'mark': 'play', 'bg': '#110f18', 'ink': '#f4f1fb', 'accent': '#a58bff', 'homeBg': '#18161f', 'homeInk': '#f4f1fb'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 160);
      final art = SizedBox(
        width: 160,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('nu-track', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(80, 80, 74, stroke: c.ink, width: 4, opacity: .14, cap: StrokeCap.butt)])),
          ),
          Positioned.fill(
            child: Part.builder('nu-arc', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(80, 80, 74, stroke: c.accent, width: 4, start: -90)])),
          ),
          Positioned(left: 44, top: 44, child: Part('nu-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'nu', font: 'sans', size: 44);
    },
    intro: (c) => [
      _fadeIn('nu-track', 0, 260),
      Tk('nu-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 80),
      // The countdown: one even fill, clockwise from 12 o'clock.
      Moves.draw('nu-arc', 120, 600, _calm),
      ..._nameIn('nu', 540),
    ],
  ),

  // 6 — Episode Card Flip -----------------------------------------------------
  SplashDef(
    id: 'ent-episode-card-flip',
    cat: 'entertainment',
    sub: 'streaming',
    name: 'Episode Card Flip',
    line: 'An abstract still card turns over to show the episode label and the logo on its back; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Serialbox', 'tagline': 'Pick up where you left off', 'mark': 'play', 'bg': '#130f1b', 'ink': '#fbf7ff', 'accent': '#ff8a5c', 'sale': 'S2 · E4', 'homeBg': '#1a1622', 'homeInk': '#fbf7ff'},
    build: (c) {
      const w = 168.0, h = 216.0;
      // The still's top band: 58 % of the card.
      const bandH = h * .58;
      final front = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(children: [
          Positioned.fill(child: ColoredBox(color: cmix(c.accent, .22, c.bg))),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: bandH,
            child: DecoratedBox(
                decoration: BoxDecoration(gradient: cssLinear(160, const Size(w, bandH), [cmix(c.accent, .55, c.bg), cmix(c.ink, .14, c.bg)]))),
          ),
          Positioned(left: 16, bottom: 44, width: 96, height: 10, child: _fill(cmix(c.ink, .3, transparent), 5)),
          Positioned(left: 16, bottom: 24, width: 60, height: 10, child: _fill(cmix(c.ink, .18, transparent), 5)),
        ]),
      );
      final back = ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(children: [
          Positioned.fill(child: ColoredBox(color: cmix(c.ink, .07, c.bg))),
          Positioned.fill(child: InsetShadow(spread: 1.5, color: cmix(c.accent, .55, transparent), radius: 16)),
          Positioned(left: 48, top: 58, child: c.mark(size: 72, color: c.accent)),
          Positioned(
            left: 0,
            right: 0,
            bottom: 22,
            child: Center(
              child: Line(c.a.sale ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w700, color: c.ink, height: 1, ls: .08), upper: true),
            ),
          ),
        ]),
      );
      final art = SizedBox(
        width: w,
        height: h,
        child: Stack(children: [
          Positioned.fill(child: Part.builder('ec-front', builder: (_, v) => Backface(t: v.t, child: front))),
          Positioned.fill(child: Part.builder('ec-back', builder: (_, v) => Backface(t: v.t, child: back))),
        ]),
      );
      return _col(c, art, pre: 'ec', font: 'sans', size: 44, gap: 26);
    },
    intro: (c) => [
      // Front: fades in, then hides once it is edge-on (mid-flip, 500 ms).
      Tk('ec-front', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .33), Kf(o: 1, off: .64), Kf(o: 0, off: .65), Kf(o: 0, off: 1)], dur: 780, ease: Ease.linear),
      // One flip across both faces (front turns away, back turns in).
      Tk('ec-front', const [Kf(t: Tf(persp: 800, rotY: 0), off: 0), Kf(t: Tf(persp: 800, rotY: 90), off: .5), Kf(t: Tf(persp: 800, rotY: 90), off: 1)],
          dur: 560, ease: Ease.inOut, delay: 220),
      Tk('ec-back', const [
        Kf(t: Tf(persp: 800, rotY: -90), o: 0, off: 0),
        Kf(t: Tf(persp: 800, rotY: -90), o: 0, off: .499),
        Kf(t: Tf(persp: 800, rotY: -90), o: 1, off: .5),
        Kf(t: Tf(persp: 800, rotY: 0), o: 1, off: 1),
      ], dur: 560, ease: Ease.inOut, delay: 220),
      ..._nameIn('ec', 560),
    ],
  ),

  // 7 — Aspect Bars -----------------------------------------------------------
  SplashDef(
    id: 'ent-aspect-bars',
    cat: 'entertainment',
    sub: 'streaming',
    name: 'Aspect Bars',
    line: 'Letterbox bars slide in from the top and bottom to frame a wide picture; the logo and name appear inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cinemood', 'tagline': 'Widescreen, every night', 'mark': 'play', 'bg': '#1b1822', 'ink': '#f7f1e8', 'accent': '#d9a35a', 'homeBg': '#15131b', 'homeInk': '#f7f1e8'},
    build: (c) {
      final barC = cmix(const Color(0xFF000000), .72, c.bg);
      final lineC = cmix(c.accent, .6, transparent);
      // Band 272 px high, centred (286 → 558 on the 844 stage); the bars fill
      // the rest of the screen above and below it.
      return LayoutBuilder(builder: (_, k) {
        final top = k.maxHeight / 2 - 136;
        return Stack(fit: StackFit.expand, children: [
          Positioned(left: 0, right: 0, top: 0, height: top, child: Part('ab-top', child: ColoredBox(color: barC))),
          Positioned(left: 0, right: 0, bottom: 0, height: top, child: Part('ab-bot', child: ColoredBox(color: barC))),
          Positioned(left: 24, right: 24, top: top, height: 1, child: Part('ab-l1', child: ColoredBox(color: lineC))),
          Positioned(left: 24, right: 24, top: top + 271, height: 1, child: Part('ab-l2', child: ColoredBox(color: lineC))),
          _col(c, Part('ab-mark', child: c.mark(size: 60, color: c.accent)), pre: 'ab', size: 44, gap: 18),
        ]);
      });
    },
    intro: (c) => [
      Tk('ab-top', const [Kf(t: Tf(yp: -1)), Kf(t: Tf(yp: 0))], dur: 620, ease: Ease.out),
      _fadeIn('ab-top', 0, 180),
      _fadeIn('ab-bot', 0, 180),
      Tk('ab-bot', const [Kf(t: Tf(yp: 1)), Kf(t: Tf(yp: 0))], dur: 620, ease: Ease.out),
      Tk('ab-l1', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 460, ease: Ease.inOut, delay: 300),
      Tk('ab-l2', const [Kf(o: 0, t: Tf(sx: 0)), Kf(o: 1, t: Tf(sx: 1))], dur: 460, ease: Ease.inOut, delay: 300),
      Tk('ab-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 340),
      ..._nameIn('ab', 500),
    ],
  ),

  // ===================== LIVE TV =============================================

  // 8 — Channel Flick ---------------------------------------------------------
  SplashDef(
    id: 'ent-channel-flick',
    cat: 'entertainment',
    sub: 'livetv',
    name: 'Channel Flick',
    line: 'A dim channel card slides up and away, and the logo slides up into its place with a slight overshoot, like a channel change.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Flickwire', 'tagline': 'Every channel, one swipe', 'mark': 'monogram', 'bg': '#101a3a', 'ink': '#ffffff', 'accent': '#4dd0ff', 'homeBg': '#0d1530', 'homeInk': '#ffffff'},
    build: (c) {
      final art = SizedBox(
        width: 132,
        height: 96,
        child: Stack(children: [
          Positioned.fill(child: Part('cf-prev', child: _fill(cmix(c.ink, .12, c.bg), 18))),
          Positioned.fill(
            child: Part('cf-card',
                child: Stack(children: [
                  Positioned.fill(child: _fill(cmix(c.accent, .18, c.bg), 18)),
                  Positioned.fill(child: InsetShadow(spread: 1.5, color: cmix(c.accent, .55, transparent), radius: 18)),
                  Center(child: c.mark(size: 64, color: c.accent)),
                ])),
          ),
        ]),
      );
      return _col(c, art, pre: 'cf', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) => [
      // The channel we leave: in, then flicked up and out (one track).
      Tk('cf-prev', const [
        Kf(o: 0, t: Tf(y: 0), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0), off: .3, ease: Ease.out),
        Kf(o: 0, t: Tf(y: -70), off: 1),
      ], dur: 520, ease: Ease.linear),
      // The new channel: up from below, a slight overshoot, settles.
      Tk('cf-card', const [Kf(o: 0), Kf(o: 1)], dur: 220, ease: Ease.out, delay: 200),
      Tk('cf-card', const [Kf(t: Tf(y: 80)), Kf(t: Tf(y: 0))], spring: Spring.soft, delay: 200),
      ..._nameIn('cf', 540),
    ],
  ),

  // 9 — Live Dot --------------------------------------------------------------
  SplashDef(
    id: 'ent-live-dot',
    cat: 'entertainment',
    sub: 'livetv',
    name: 'Live Dot',
    line: 'A red dot pulses once, then the LIVE label opens beside it and the logo and name rise in below.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Liveline', 'tagline': 'On now, wherever you are', 'mark': 'play', 'bg': '#0f1424', 'ink': '#ffffff', 'accent': '#ff4b4b', 'sale': 'LIVE', 'homeBg': '#0c111e', 'homeInk': '#ffffff'},
    build: (c) {
      final chip = SizedBox(
        height: 28,
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 14,
            height: 14,
            child: Stack(children: [
              Positioned.fill(
                child: Part('ld-ring',
                    child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
              ),
              Positioned.fill(child: Part('ld-dot', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)))),
            ]),
          ),
          const SizedBox(width: 10),
          Part('ld-label', child: Line(c.a.sale ?? '', SplashFonts.sans(size: 15, weight: FontWeight.w700, color: c.ink, height: 1, ls: .16))),
        ]),
      );
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        chip,
        const SizedBox(height: 26),
        Part('ld-mark', child: c.mark(size: 72, color: c.ink)),
      ]);
      return _col(c, art, pre: 'ld', font: 'sans', size: 44, gap: 22);
    },
    intro: (c) => [
      Tk('ld-dot', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out),
      // The one pulse: a ring leaves the dot and fades over 520 ms.
      Tk('ld-ring', const [Kf(o: 0, t: Tf(s: 1), off: 0), Kf(o: .7, t: Tf(s: 1.2), off: .15), Kf(o: 0, t: Tf(s: 2.8), off: 1)], dur: 560, ease: Ease.out, delay: 160),
      Tk('ld-label', [
        Kf(o: 0, clip: ClipInset.pct(0, 1, 0, 0), t: const Tf(x: -6)),
        Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0), t: const Tf(x: 0)),
      ], dur: 380, ease: Ease.out, delay: 340),
      _fadeUp('ld-mark', 420, 360, 12),
      ..._nameIn('ld', 540),
    ],
  ),

  // 10 — Signal Lock ----------------------------------------------------------
  SplashDef(
    id: 'ent-signal-lock',
    cat: 'entertainment',
    sub: 'livetv',
    name: 'Signal Lock',
    line: 'Five signal bars fill from left to right, then gather into the middle and become the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Skyband', 'tagline': 'Live channels, locked in', 'mark': 'globe', 'bg': '#0c1a2e', 'ink': '#eaf4ff', 'accent': '#5fd3a8', 'homeBg': '#0a1626', 'homeInk': '#eaf4ff'},
    build: (c) {
      // Bars 12 px wide, 10 px apart, heights 20 → 76, bottom-aligned in a 104 × 80 box.
      const hs = [20.0, 34.0, 48.0, 62.0, 76.0];
      final art = SizedBox(
        width: 104,
        height: 80,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < hs.length; i++)
            Positioned(
              left: i * 23.0,
              bottom: 2,
              width: 12,
              height: hs[i],
              child: Part('sl-bar$i', origin: Alignment.bottomCenter, child: _fill(c.accent, 4)),
            ),
          Positioned(left: 12, top: 0, child: Part('sl-mark', child: c.mark(size: 80, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'sl', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) => [
      // Fill left to right (each grows up from its foot), then gather to the
      // centre and fade as the logo takes their place. One track per bar.
      for (var i = 0; i < 5; i++)
        Tk('sl-bar$i', [
          const Kf(o: 0, t: Tf(x: 0, sy: 0), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(x: 0, sy: 1), off: .3, ease: Ease.out),
          Kf(o: 1, t: const Tf(x: 0, sy: 1), off: .62 - i * .06, ease: Ease.inOut),
          Kf(o: 0, t: Tf(x: 46.0 - i * 23, sy: .4), off: 1),
        ], dur: 760 - i * 70, ease: Ease.linear, delay: i * 70),
      Tk('sl-mark', const [Kf(o: 0, t: Tf(s: .7), blur: 4), Kf(o: 1, t: Tf(s: 1), blur: 0)], dur: 380, ease: Ease.out, delay: 520),
      ..._nameIn('sl', 580),
    ],
  ),
];
