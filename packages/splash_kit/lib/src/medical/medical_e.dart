// Medical & pharmacy splashes E (variants/med-e.js) — medication reminders (3)
// and chronic care (7).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Medical is calm, warm and practical: one motion beat, then still; no shake,
// no flashing, overshoot ≤ 1.08, no loops. Trend, level and range shapes are
// decoration only; the only figure is the app's `sale` (a reminder time).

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

// ---- Local helpers (the med-e.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// med-e.js `calm`: a soft in-out for one breath.
final Curve _calm = Ease.cb(.45, 0, .25, 1);

/// med-e.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// med-e.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// med-e.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// med-e.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `col(c, art, {pre, size, gap})`: an object, the name (Fraunces, margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 46, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, double radius) => SizedBox(
      width: w,
      height: h,
      child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))),
    );

final List<SplashDef> medicalE = [
  // ===================== MEDICATION REMINDERS =================================

  // 1 — Blister Row ------------------------------------------------------------
  SplashDef(
    id: 'med-blister-row',
    cat: 'medical',
    sub: 'medreminder',
    name: 'Blister Row',
    line: 'A blister strip of eight round pockets scales in; one pocket fills with the accent and stays.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Blisterday', 'tagline': 'Every dose, on time', 'mark': 'pill', 'bg': '#fdf3e7', 'ink': '#2e1f0f', 'accent': '#e0782a', 'homeBg': '#fffaf4', 'homeInk': '#2e1f0f'},
    build: (c) {
      final pos = <(double, double)>[
        for (var r = 0; r < 2; r++)
          for (var i = 0; i < 4; i++) (40.0 + i * 52, 38.0 + r * 52),
      ];
      const vb = Rect.fromLTWH(0, 0, 236, 128);
      final (ax, ay) = pos[1];
      final art = Part(
        'br-strip',
        child: SizedBox(
          width: 236,
          height: 128,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _white,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [cssShadow(0, 14, 30, const Color.fromRGBO(46, 31, 15, .45), spread: -20)],
            ),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: SvgPaint(viewBox: vb, shapes: [
                  SvgShape.path('M118 14V114', stroke: cmix(c.ink, .10, _white), width: 2, dash: const [4, 6]),
                ]),
              ),
              for (var i = 0; i < pos.length; i++)
                Positioned.fill(
                  child: Part(
                    'br-pk$i',
                    child: SvgPaint(viewBox: vb, shapes: [
                      SvgShape.circle(pos[i].$1, pos[i].$2, 17, fill: cmix(c.ink, .07, _white), stroke: cmix(c.ink, .20, _white), width: 2),
                    ]),
                  ),
                ),
              Positioned(
                left: ax - 17,
                top: ay - 17,
                width: 34,
                height: 34,
                child: Part(
                  'br-fill',
                  child: Stack(children: [
                    Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
                    Positioned.fill(child: InsetShadow(color: cmix(c.accent, .70, _black), y: -4, oval: true)),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      );
      return _col(c, art, pre: 'br', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('br-strip', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      // Every pocket is its own part in the HTML (`.br-pk`); here they share a
      // name per index.
      for (var i = 0; i < 8; i++) Tk('br-pk$i', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 80 + (i % 4) * 40 + (i ~/ 4) * 30),
      Tk('br-fill', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 300),
      ..._nameIn('br', 420),
    ],
  ),

  // 2 — Time Stack -------------------------------------------------------------
  SplashDef(
    id: 'med-time-stack',
    cat: 'medical',
    sub: 'medreminder',
    name: 'Time Stack',
    line: 'A large reminder-time chip opens from its middle, the name lands under it and the tagline lines up beneath.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Dosewise', 'tagline': 'Reminders that keep you on track', 'mark': 'pill', 'sale': 'Next dose 8:00', 'bg': '#15263a', 'ink': '#f3f6fb', 'accent': '#ffb35c', 'homeBg': '#f6f8fb', 'homeInk': '#15263a'},
    build: (c) {
      final art = Part(
        'ts-chip',
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: cmix(c.accent, .12, c.bg),
            shape: StadiumBorder(side: BorderSide(color: c.accent, width: 2)),
          ),
          child: Padding(
            // padding 16 26 + the 2 px border.
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 28, 28), width: 28, height: 28, shapes: [
                SvgShape.circle(14, 14, 11, stroke: c.accent, width: 3),
                SvgShape.path('M14 8v6.5l4 2.5', stroke: c.accent, width: 3),
              ]),
              const SizedBox(width: 12),
              Part('ts-time', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 28, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.01))),
            ]),
          ),
        ),
      );
      return _col(c, art, pre: 'ts', size: 46, gap: 32);
    },
    intro: (c) => [
      Tk('ts-chip', const [
        Kf(o: 0, clip: ClipInset(Len(0), Len.pct(.46), Len(0), Len.pct(.46), radius: 999)),
        Kf(o: 1, clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 999)),
      ], dur: 440, ease: Ease.out),
      Tk('ts-time', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 160),
      _blurIn('ts-word', 360, 360),
      Tk('ts-tag', const [Kf(o: 0, t: Tf(x: -12)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 480),
    ],
  ),

  // 3 — Fade Rise --------------------------------------------------------------
  SplashDef(
    id: 'med-fade-rise',
    cat: 'medical',
    sub: 'medreminder',
    name: 'Fade Rise',
    line: 'The logo and the name rise 12 px as they fade in, one after the other — nothing else moves.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tendly', 'tagline': 'Gentle reminders for every dose', 'mark': 'pill', 'bg': '#eaf5f1', 'ink': '#123a33', 'accent': '#2a8a73', 'homeBg': '#f6fbf9', 'homeInk': '#123a33'},
    build: (c) {
      final art = Part(
        'fr-mark',
        child: SizedBox(
          width: 104,
          height: 104,
          child: DecoratedBox(
            decoration: BoxDecoration(color: cmix(c.accent, .16, c.bg), borderRadius: BorderRadius.circular(32)),
            child: Center(child: c.mark(size: 64, color: c.accent)),
          ),
        ),
      );
      return _col(c, art, pre: 'fr', size: 48, gap: 28);
    },
    intro: (c) => [
      _fadeUp('fr-mark', 0, 480, 12),
      _fadeUp('fr-word', 160, 460, 12),
      _fadeUp('fr-tag', 280, 420, 12),
    ],
  ),

  // ===================== CHRONIC CARE =========================================

  // 4 — Trend Draw -------------------------------------------------------------
  SplashDef(
    id: 'med-trend-draw',
    cat: 'medical',
    sub: 'chronic',
    name: 'Trend Draw',
    line: 'A smooth decorative line draws left to right and ends in the logo — a shape, not data.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Linewise', 'tagline': 'Steady care, day by day', 'mark': 'heart', 'bg': '#0f1e2a', 'ink': '#eef5f8', 'accent': '#5cc8b8', 'homeBg': '#f4f8fa', 'homeInk': '#0f1e2a'},
    build: (c) {
      final art = SizedBox(
        width: 268,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder(
              'td-line',
              builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 268, 112), draw: v.draw, shapes: [
                SvgShape.path('M8 70C34 70 44 46 72 46S108 78 136 78 170 48 196 50 214 56 218 56', stroke: c.accent, width: 5),
              ]),
            ),
          ),
          Positioned(
            left: 206,
            top: 26,
            width: 60,
            height: 60,
            child: Part(
              'td-disc',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                child: Center(child: c.mark(size: 34, color: c.bg)),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'td', size: 48, gap: 30);
    },
    intro: (c) => [
      _draw('td-line', 0, 520, Ease.inOut),
      Moves.scaleIn('td-disc', 420, from: .4, spring: Spring.soft),
      ..._nameIn('td', 460),
    ],
  ),

  // 5 — Drop Level -------------------------------------------------------------
  SplashDef(
    id: 'med-drop-level',
    cat: 'medical',
    sub: 'chronic',
    name: 'Drop Level',
    line: 'A drop outline draws and an accent level rises inside it to a calm middle.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Calmdrop', 'tagline': 'Your daily care, in balance', 'mark': 'heart', 'bg': '#eef5fb', 'ink': '#14304a', 'accent': '#2f8fd8', 'homeBg': '#f8fbfe', 'homeInk': '#14304a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 146);
      final art = SizedBox(
        width: 120,
        height: 146,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part(
              'dl-level',
              child: SvgPaint(viewBox: vb, shapes: [
                SvgShape.path('M19 92A41 41 0 0 0 101 92Z', fill: cmix(c.accent, .78, c.bg)),
                SvgShape.path('M19 92H101', stroke: c.accent, width: 3),
              ]),
            ),
          ),
          Positioned.fill(
            child: Part.builder(
              'dl-drop',
              builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                SvgShape.path('M60 6C74 26 104 58 104 92A44 44 0 0 1 16 92C16 58 46 26 60 6Z', stroke: c.accent, width: 5),
              ]),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'dl', size: 48, gap: 28);
    },
    intro: (c) => [
      _draw('dl-drop', 0, 520, Ease.inOut),
      // The level rises from the bottom of the drop to its middle line.
      Tk('dl-level', [Kf(clip: ClipInset.pct(1, 0, 0, 0)), Kf(clip: ClipInset.pct(.58, 0, 0, 0))], dur: 460, ease: Ease.out, delay: 300),
      ..._nameIn('dl', 460),
    ],
  ),

  // 6 — Cuff Ring --------------------------------------------------------------
  SplashDef(
    id: 'med-cuff-ring',
    cat: 'medical',
    sub: 'chronic',
    name: 'Cuff Ring',
    line: 'A ring around the logo widens a little and eases back once, then holds still.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Easeline', 'tagline': 'Long-term care, made lighter', 'mark': 'heart', 'bg': '#1b1830', 'ink': '#f1eefc', 'accent': '#a596ff', 'homeBg': '#f7f6fc', 'homeInk': '#1b1830'},
    build: (c) {
      final art = SizedBox(
        width: 156,
        height: 156,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Positioned.fill(
            child: Part(
              'cr-ring',
              child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 156, 156), shapes: [SvgShape.circle(78, 78, 72, stroke: c.accent, width: 6)]),
            ),
          ),
          Part(
            'cr-mark',
            child: SizedBox(
              width: 104,
              height: 104,
              child: DecoratedBox(
                decoration: BoxDecoration(color: cmix(c.accent, .18, c.bg), shape: BoxShape.circle),
                child: Center(child: c.mark(size: 56, color: c.ink)),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'cr', size: 48, gap: 28);
    },
    intro: (c) => [
      Tk('cr-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out),
      // One widen and ease back (peak 1.07), then still.
      Tk('cr-ring', [
        const Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
        Kf(o: 1, t: const Tf(s: 1.07), off: .5, ease: _calm),
        const Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 720, ease: Ease.linear, delay: 60),
      ..._nameIn('cr', 440),
    ],
  ),

  // 7 — Logbook Open -----------------------------------------------------------
  SplashDef(
    id: 'med-logbook-open',
    cat: 'medical',
    sub: 'chronic',
    name: 'Logbook Open',
    line: 'A notebook cover wipes open to the right and shows the name written on its first page.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Carelog', 'tagline': 'Your care, written down', 'mark': 'book', 'bg': '#f3eee4', 'ink': '#28271f', 'accent': '#3d7a5c', 'homeBg': '#fbf9f4', 'homeInk': '#28271f'},
    build: (c) {
      final spine = cmix(c.accent, .26, _white);
      final rule = cmix(c.accent, .28, _white);
      // The page is a `data-fit-box`: engine.js keeps a long name, and the
      // nowrap tagline, to its inner width (312 − 2 × 30 = 252). Each is a
      // plain `Line` laid out in exactly that width (`Line` sets a longer app
      // name smaller to fit it), not in a FitWidth.
      return Center(
        child: Part(
          'lb-book',
          child: SizedBox(
            width: 312,
            height: 200,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                // linear-gradient(to right, spine 14px, #fff 14px).
                gradient: LinearGradient(colors: [spine, spine, _white, _white], stops: const [0, 14 / 312, 14 / 312, 1]),
                boxShadow: [cssShadow(0, 18, 36, const Color.fromRGBO(40, 39, 31, .5), spread: -22)],
              ),
              child: Stack(children: [
                Positioned(left: 34, right: 34, top: 26, height: 2, child: DecoratedBox(decoration: BoxDecoration(color: rule, borderRadius: BorderRadius.circular(1)))),
                Positioned(left: 34, right: 34, bottom: 26, height: 2, child: DecoratedBox(decoration: BoxDecoration(color: rule, borderRadius: BorderRadius.circular(1)))),
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Part('lb-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44))),
                        const SizedBox(height: 12),
                        Part('lb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
                      ]),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Part(
                    'lb-cover',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
                      child: Stack(children: [
                        Positioned(left: 14, top: 0, bottom: 0, width: 2, child: ColoredBox(color: cmix(c.accent, .70, _black))),
                        Positioned(left: 96, top: 78, child: _box(120, 44, cmix(c.accent, .60, _white), 10)),
                      ]),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
    },
    intro: (c) => [
      Tk('lb-book', const [Kf(o: 0, t: Tf(y: 10, s: .97)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
      // The cover opens from the spine: wiped away left to right.
      Tk('lb-cover', const [
        Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 18)),
        Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len.pct(1), radius: 18)),
      ], dur: 460, ease: Ease.inOut, delay: 220),
      // Once fully wiped away the cover also leaves the paint (one opacity track).
      Tk('lb-cover', const [Kf(o: 1, off: 0), Kf(o: 1, off: .96), Kf(o: 0, off: 1)], dur: 460, ease: Ease.linear, delay: 220),
      ..._nameIn('lb', 440),
    ],
  ),

  // 8 — Week Bars --------------------------------------------------------------
  SplashDef(
    id: 'med-week-bars',
    cat: 'medical',
    sub: 'chronic',
    name: 'Week Bars',
    line: 'Seven soft bars rise one after another in one accent tone, then the name lands under them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Weekcare', 'tagline': 'A calmer week with your condition', 'mark': 'check', 'bg': '#0e2230', 'ink': '#eaf4f7', 'accent': '#56c2d6', 'homeBg': '#f4f9fb', 'homeInk': '#0e2230'},
    build: (c) {
      const hs = [48.0, 62.0, 54.0, 70.0, 60.0, 76.0, 66.0];
      final art = SizedBox(
        width: 198,
        height: 76,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < hs.length; i++)
            Positioned(left: i * 30.0, bottom: 0, width: 18, height: hs[i], child: Part('wb-bar$i', child: _box(18, hs[i], c.accent, 9))),
        ]),
      );
      return _col(c, art, pre: 'wb', size: 48, gap: 32);
    },
    intro: (c) => [
      for (var i = 0; i < 7; i++) ...[
        Tk('wb-bar$i', [Kf(clip: ClipInset.pct(1, 0, 0, 0, radius: 9)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 9))], dur: 360, ease: Ease.out, delay: i * 40),
        Tk('wb-bar$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: i * 40),
      ],
      ..._nameIn('wb', 440),
    ],
  ),

  // 9 — Target Zone ------------------------------------------------------------
  SplashDef(
    id: 'med-target-zone',
    cat: 'medical',
    sub: 'chronic',
    name: 'Target Zone',
    line: 'Three soft rings close in, outer to inner, round a target zone; then a dot drops from above into its middle and settles with one soft spring.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Keelwell', 'tagline': 'Stay on course, every day', 'mark': 'check', 'bg': '#f3f1fb', 'ink': '#221d3d', 'accent': '#5b4bd6', 'homeBg': '#faf9fe', 'homeInk': '#221d3d'},
    build: (c) {
      // Three nested discs (the inner one is the zone), centred on (84, 84).
      Widget ring(int i, double d, double mix) => Positioned(
            left: 84 - d / 2,
            top: 84 - d / 2,
            width: d,
            height: d,
            child: Part('tz-r$i', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, mix, c.bg), shape: BoxShape.circle))),
          );
      final art = SizedBox(
        width: 168,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          ring(0, 168, .12),
          ring(1, 116, .24),
          ring(2, 64, .42),
          Positioned(
            left: 70,
            top: 70,
            width: 28,
            height: 28,
            child: Part(
              'tz-dot',
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                  // CSS `0 0 0 4px #fff, 0 6px 14px -6px …` (first on top);
                  // Flutter paints the first at the bottom.
                  boxShadow: [
                    cssShadow(0, 6, 14, const Color.fromRGBO(34, 29, 61, .55), spread: -6),
                    const BoxShadow(color: _white, spreadRadius: 4),
                  ],
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'tz', size: 48, gap: 32);
    },
    intro: (c) => [
      // Outer to inner: each ring closes in from a little larger.
      for (var i = 0; i < 3; i++) Tk('tz-r$i', const [Kf(o: 0, t: Tf(s: 1.12)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: i * 90),
      // The dot drops straight down into the zone.
      _fadeIn('tz-dot', 300, 160),
      Tk('tz-dot', const [Kf(t: Tf(y: -72)), Kf(t: Tf())], spring: Spring.soft, delay: 300),
      ..._nameIn('tz', 520),
    ],
  ),

  // 10 — Steady Breath ---------------------------------------------------------
  SplashDef(
    id: 'med-steady-breath',
    cat: 'medical',
    sub: 'chronic',
    name: 'Steady Breath',
    line: 'The logo eases from 96 % to full size once, like one slow breath, while the name sharpens into focus.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Stillstep', 'tagline': 'Living well, one day at a time', 'mark': 'leaf', 'bg': '#13283a', 'ink': '#eef6fb', 'accent': '#8fd0c8', 'homeBg': '#f5f9fb', 'homeInk': '#13283a'},
    build: (c) {
      final art = Part(
        'sb-mark',
        child: SizedBox(
          width: 124,
          height: 124,
          child: Stack(children: [
            // radial-gradient(circle at 40% 36%, …) — farthest-corner, on the
            // round box.
            Positioned.fill(
              child: ClipOval(
                child: RadialGlow.circleAt(colors: [cmix(c.accent, .34, c.bg), cmix(c.accent, .16, c.bg)], stops: const [0, 1], at: const Offset(.4, .36)),
              ),
            ),
            Center(child: c.mark(size: 64, color: c.accent)),
          ]),
        ),
      );
      return _col(c, art, pre: 'sb', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeIn('sb-mark', 0, 320),
      Tk('sb-mark', const [Kf(t: Tf(s: .96)), Kf(t: Tf(s: 1))], dur: 820, ease: _calm),
      Tk('sb-word', const [Kf(o: 0, blur: 10), Kf(o: 1, blur: 0)], dur: 460, ease: Ease.out, delay: 260),
      _fadeIn('sb-tag', 420, 340),
    ],
  ),
];
