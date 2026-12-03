// Social splashes A (variants/soc-a.js) — feed and photo apps.
// Social tone: no engagement counts, no unread badges, people only from the
// three avatar photos, never a real network's mark — each app's own mark.
import 'dart:math' as math;
import 'dart:ui' as ui;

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

// ---- Local helpers (the soc-a.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

/// The chat-bubble outline (64 × 64 box) used as a logo shape and a mask.
const _bubble = 'M10 16a8 8 0 0 1 8-8h28a8 8 0 0 1 8 8v20a8 8 0 0 1-8 8H28L16 56V44h0a8 8 0 0 1-6-8z';

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// soc-a.js `rise(c, el, delay, dur = 300, dy = 6)`.
Tk _rise(String part, num delay, [int dur = 300, double dy = 6]) => Moves.fadeUp(part, delay, dur, dy);

/// soc-a.js `name(c, top, size, cls)`: the name over the tagline, an
/// absolute `.sp-col` (gap 12) across the stage at [top].
Widget _name(SplashCtx c, double top, double size, String cls) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Part(
        '$cls-col',
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('$cls-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
          const SizedBox(height: 12),
          Part('$cls-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      ),
    );

/// soc-a.js `nameIn(c, cls, delay)`.
List<Tk> _nameIn(String cls, num delay) => [
      Tk('$cls-word', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: delay),
      _rise('$cls-tag', delay + 80, 280),
    ];

/// An avatar photo (`AV[i]`, object-fit cover) over its accent tint, cut to
/// a circle (or a rounded box with [radius]).
Widget _face(SplashCtx c, int i, double w, [double? h, double? radius]) {
  final img = Container(
    width: w,
    height: h ?? w,
    color: cmix(c.accent, .22, c.bg),
    child: SizedBox(width: w, height: h ?? w, child: c.avatar(i)),
  );
  return radius == null ? ClipOval(child: img) : ClipRRect(borderRadius: BorderRadius.circular(radius), child: img);
}

/// A box with `box-shadow: 0 0 0 6px var(--sp-bg)` (a ring of the background).
BoxDecoration _ringed(SplashCtx c, Color color, {double? radius}) => BoxDecoration(
      color: color,
      shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: radius == null ? null : BorderRadius.circular(radius),
      boxShadow: [BoxShadow(color: c.bg, spreadRadius: 6)],
    );

/// The monogram's letter alone.
Widget _monoLetter(SplashCtx c, double size, Color color) => c.mark(size: size, color: color, paths: false);

// ---- Ink fill -----------------------------------------------------------------

/// The `wave(y, a, ph)` polygon of soc-ink-fill (% → fractions).
ClipPoly _wave(double y, double a, double ph) {
  double at(double k) => (y + a * math.sin(ph + k)) / 100;
  return ClipPoly.pct([(0, 1.2), (0, at(0)), (.25, at(1.6)), (.5, at(3.2)), (.75, at(4.8)), (1, at(6.4)), (1, 1.2)]);
}

/// The fill copy of the mark: every path, circle and rect filled and stroked
/// with [color] (pathLength removed, so drawn whole). An unset stroke-width
/// is SVG's 1.
List<SvgShape> _filled(String kind, Color color) => [
      // Any shape (the kit's marks and an app's own SVG logo alike).
      for (final s in Mark.shapes(kind, color)) SvgShape.fromPath(s.path, stroke: color, width: s.width == 0 ? 1 : s.width, fill: color, opacity: s.opacity),
    ];

// ---- Mask zoom-through -------------------------------------------------------------

/// The bubble the HTML's SVG mask cuts out of the background, in stage px
/// (drawn 150 px, its box centre at (195, 366)).
final Path _mzHole = const SvgXf(x: 195 - 32 * 150 / 64, y: 366 - 32 * 150 / 64, s: 150 / 64).apply(parseSvgPath(_bubble));

// ---- Shutter iris -------------------------------------------------------------------

const _irShades = [Color(0xFF34343A), Color(0xFF2C2C32), Color(0xFF3A3A41), Color(0xFF2F2F35), Color(0xFF36363C), Color(0xFF2A2A30)];

/// The six blades (path `M-70 0H170V-200H-70Z`, each turned i·60° and
/// moved up [lift] in its own frame) inside the r 96 clip, turned [spin]°.
class _BladesPainter extends CustomPainter {
  _BladesPainter(this.spin, this.lift);
  final double spin, lift;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: const Offset(120, 120), radius: 96)));
    canvas.translate(120, 120);
    canvas.rotate(spin * math.pi / 180);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = const Color(0xFF141416);
    for (var i = 0; i < 6; i++) {
      canvas.save();
      canvas.rotate(i * 60 * math.pi / 180);
      canvas.translate(0, -lift);
      const r = Rect.fromLTRB(-70, -200, 170, 0);
      canvas.drawRect(r, Paint()..color = _irShades[i]);
      canvas.drawRect(r, stroke);
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BladesPainter o) => o.spin != spin || o.lift != lift;
}

// ---- Story ring ---------------------------------------------------------------------

// ---- Gradient sweep -----------------------------------------------------------------

const _gsColors = [Color(0xFF17C3A5), Color(0xFF4F86FF), Color(0xFF9B6CFF), Color(0xFFFF7EB0)];
const _gsStops = [0.0, .38, .70, 1.0];

final List<SplashDef> socialA = [
  // ===================== FEED ================================================

  // 1 — Mask zoom-through: the speech-bubble logo settles with its three dots;
  // on exit the bubble becomes a window that grows past the screen.
  SplashDef(
    id: 'soc-mask-zoom',
    cat: 'social',
    sub: 'feed',
    name: 'Mask zoom-through',
    line: 'The speech-bubble logo settles with its three dots; on exit the bubble becomes a window that grows past the screen into the feed.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Chorus', 'tagline': 'Hear what your circle is saying', 'mark': 'chat', 'bg': '#1f2266', 'ink': '#ffffff', 'accent': '#9db0ff', 'muted': '#c3cbf5', 'homeBg': '#f7f8fc', 'homeInk': '#14163a'},
    build: (c) {
      const s = 150 / 64, bx = 195 - 32 * s, by = 366 - 32 * s; // bubble drawn 150 px, its box centre at (195, 366)
      return StageBox(children: [
        // The mask: hidden until the exit.
        Positioned.fill(
          child: Part(
            'mz-mask',
            origin: const Alignment(0, 366 / 844 * 2 - 1),
            hiddenUntilAnimated: true,
            child: HoleMask(color: c.bg, hole: _mzHole, extent: 6000),
          ),
        ),
        _at(
          bx,
          by,
          150,
          150,
          Part(
            'mz-logo',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: SvgPaint(shapes: [SvgShape.path(_bubble, fill: c.ink)])),
              for (var i = 0; i < 3; i++)
                _at(([22.0, 32.0, 42.0][i] - 3.6) * s, (26 - 3.6) * s, 7.2 * s, 7.2 * s,
                    Part('mz-dot$i', child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle)))),
            ]),
          ),
        ),
        _name(c, 470, 50, 'mz'),
      ]);
    },
    intro: (c) => [
      Tk('mz-logo', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], spring: Spring.soft),
      for (var i = 0; i < 3; i++) Tk('mz-dot$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: 260 + i * 80),
      ..._nameIn('mz', 560),
    ],
    exit: (c) => [
      Tk('__bg', const [Kf(o: 0), Kf(o: 0)], dur: 1, ease: Ease.linear),
      Tk('mz-mask', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 1, t: Tf(s: 22))], dur: 560, ease: Ease.cb(.6, 0, .2, 1)),
      Tk('mz-logo', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 0, t: Tf(s: 1.1))], dur: 160, ease: Ease.exit),
      Tk('mz-col', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(y: 8))], dur: 140, ease: Ease.exit),
      Tk('__home', const [Kf(t: Tf(s: 1.08)), Kf(t: Tf(s: 1))], dur: 560, ease: Ease.out),
    ],
  ),

  // 2 — Ink fill: the mark draws as an outline, then ink rises inside it from
  // the bottom with a soft wave; the name follows.
  SplashDef(
    id: 'soc-ink-fill',
    cat: 'social',
    sub: 'feed',
    name: 'Ink fill',
    line: 'The mark draws as an outline, then ink rises inside it from the bottom with a soft wave; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Quillo', 'tagline': 'Say it in your own words', 'mark': 'spark', 'bg': '#f4efe6', 'ink': '#1a1724', 'accent': '#3a2fd0', 'muted': '#6b6578', 'homeBg': '#fbf9f5', 'homeInk': '#1a1724'},
    build: (c) {
      const size = 150.0, left = 195 - size / 2, top = 290.0;
      final kind = c.a.mark, mono = Mark.isMonogram(kind);
      // The outline: only its <path>s are drawn on (circles / rects stay).
      var k = 0;
      final line = <Widget>[
        if (mono)
          Positioned.fill(child: c.mark(size: size))
        else
          for (final s in Mark.shapes(kind, c.ink))
            if (s.isPath)
              Positioned.fill(child: Part.builder('if-p${k++}', builder: (_, v) => SvgPaint(shapes: [s], draw: v.draw)))
            else
              Positioned.fill(child: SvgPaint(shapes: [s])),
      ];
      return StageBox(children: [
        _at(
          left,
          top,
          size,
          size,
          Part(
            'if-fill',
            child: Stack(children: [
              Positioned.fill(child: SvgPaint(shapes: _filled(kind, c.accent))),
              if (mono) Positioned.fill(child: _monoLetter(c, size, c.accent)),
            ]),
          ),
        ),
        _at(left, top, size, size, Stack(children: line)),
        _name(c, 486, 52, 'if'),
      ]);
    },
    intro: (c) {
      final n = Mark.isMonogram(c.a.mark) ? 0 : Mark.shapes(c.a.mark, c.ink).where((s) => s.isPath).length;
      return [
        for (var i = 0; i < n; i++) Moves.draw('if-p$i', i * 60, 420, Ease.inOut),
        Tk('if-fill', [
          Kf(clip: _wave(104, 0, 0), ease: Ease.cb(.3, 0, .6, 1)),
          Kf(clip: _wave(60, 6, 0), off: .45, ease: Ease.cb(.3, 0, .5, 1)),
          Kf(clip: _wave(22, 5, 2.4), off: .75, ease: Ease.out),
          Kf(clip: _wave(-8, 0, 4)),
        ], dur: 560, ease: Ease.linear, delay: 300),
        ..._nameIn('if', 620),
      ];
    },
  ),

  // 3 — Card stack: three skeleton post cards drop in and stack; the logo
  // lands on top of the pile, then the name.
  SplashDef(
    id: 'soc-card-stack',
    cat: 'social',
    sub: 'feed',
    name: 'Card stack',
    line: 'Three skeleton post cards drop in and stack; the logo lands on top of the pile, then the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'avatars'],
    args: const {'brand': 'Layered', 'tagline': 'Your feed, in good order', 'mark': 'monogram', 'bg': '#e8ecf6', 'ink': '#131a33', 'accent': '#4a5ff0', 'muted': '#4f5670', 'homeBg': '#f6f8fc', 'homeInk': '#131a33'},
    build: (c) {
      const w = 250.0, h = 150.0, l = 195 - w / 2, t = 286.0;
      Widget bar(double width, [double o = 14]) => Container(
            width: width,
            height: 9,
            decoration: BoxDecoration(color: cmix(c.ink, o / 100, _white), borderRadius: BorderRadius.circular(5)),
          );
      Widget card(int i) => Container(
            width: w,
            height: h,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(22), boxShadow: [cssShadow(0, 10, 26, const Color.fromRGBO(19, 26, 51, .10))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: 34,
                child: Row(children: [
                  _face(c, i, 34),
                  const SizedBox(width: 10),
                  Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [bar(86, 22), const SizedBox(height: 6), bar(52)]),
                ]),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, [14, 18, 22][i] / 100, _white), borderRadius: BorderRadius.circular(12))),
              ),
            ]),
          );
      // Back to front: the two behind peek out above, a little smaller.
      return StageBox(children: [
        for (final (j, i) in const [(0, 2), (1, 1), (2, 0)]) _at(l, t, w, h, Part('cs-card$j', origin: Alignment.topCenter, child: card(i))),
        _at(
          157,
          t + h - 38,
          76,
          76,
          Part('cs-logo', child: DecoratedBox(decoration: _ringed(c, c.accent, radius: 24), child: Center(child: c.mark(size: 50, color: _white)))),
        ),
        _name(c, 516, 48, 'cs'),
      ]);
    },
    intro: (c) {
      const rest = [Tf(y: -28, s: .88), Tf(y: -14, s: .94), Tf()];
      const from = [.88, .94, 1.0];
      return [
        for (var i = 0; i < 3; i++) Tk('cs-card$i', [Kf(o: 0, t: Tf(y: -120, s: from[i])), Kf(o: 1, t: rest[i])], spring: Spring.soft, delay: i * 110),
        Tk('cs-logo', const [Kf(o: 0, t: Tf(y: -24, s: .8)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: 430),
        ..._nameIn('cs', 600),
      ];
    },
  ),

  // 4 — Timeline thread: a thread draws down the screen, three people pop
  // onto it with their posts, and it ends in the logo; the name follows.
  SplashDef(
    id: 'soc-timeline-thread',
    cat: 'social',
    sub: 'feed',
    name: 'Timeline thread',
    line: 'A thread draws down the screen, three people pop onto it with their posts, and it ends in the logo; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'avatars'],
    args: const {'brand': 'Strand', 'tagline': 'Conversations worth following', 'mark': 'chat', 'bg': '#101826', 'ink': '#eef2f7', 'accent': '#5cc8ff', 'muted': '#a3b0c2', 'homeBg': '#f5f8fb', 'homeInk': '#101826'},
    build: (c) {
      const ys = [196.0, 280.0, 364.0];
      Widget bar(double w, double p) => Container(
            width: w,
            height: 10,
            decoration: BoxDecoration(color: cmix(c.ink, p, c.bg), borderRadius: BorderRadius.circular(5)),
          );
      Widget post(int i) {
        final side = i.isEven;
        final y = ys[i];
        return _at(
          side ? 237 : 153 - 112,
          y - 13,
          112,
          28,
          Part(
            'tt-post$i',
            child: Column(crossAxisAlignment: side ? CrossAxisAlignment.start : CrossAxisAlignment.end, children: [
              bar([104.0, 88.0, 98.0][i], .32),
              const SizedBox(height: 8),
              bar(64, .18),
            ]),
          ),
        );
      }

      return StageBox(children: [
        _at(
          194,
          164,
          2,
          270,
          Part(
            'tt-line',
            origin: Alignment.topCenter,
            child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.accent, .6, c.bg), borderRadius: BorderRadius.circular(2))),
          ),
        ),
        for (var i = 0; i < 3; i++) ...[
          _at(
            164,
            ys[i] - 31,
            62,
            62,
            Part(
              'tt-av$i',
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle),
                child: _face(c, i, 54),
              ),
            ),
          ),
          post(i),
        ],
        _at(153, 428, 84, 84, Part('tt-logo', child: DecoratedBox(decoration: _ringed(c, c.accent), child: Center(child: c.mark(size: 48, color: c.bg))))),
        _name(c, 548, 50, 'tt'),
      ]);
    },
    intro: (c) => [
      Tk('tt-line', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 460, ease: Ease.cb(.4, 0, .2, 1)),
      for (var i = 0; i < 3; i++) Tk('tt-av$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], spring: Spring.pop, delay: 60 + i * 120),
      for (var i = 0; i < 3; i++) Tk('tt-post$i', [Kf(o: 0, t: Tf(x: i.isOdd ? 10 : -10)), const Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 140 + i * 120),
      Tk('tt-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 440),
      ..._nameIn('tt', 620),
    ],
  ),

  // 5 — Repost loop: two arrows chase each other round a circle, close into
  // one ring, and the initial lands inside it as the logo.
  SplashDef(
    id: 'soc-repost-loop',
    cat: 'social',
    sub: 'feed',
    name: 'Repost loop',
    line: 'Two arrows chase each other round a circle, close into one ring, and the initial lands inside it as the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Relay', 'tagline': 'Pass the good stuff on', 'mark': 'monogram', 'bg': '#0e3d30', 'ink': '#effff7', 'accent': '#7ef0b9', 'muted': '#a9d6c3', 'homeBg': '#f4faf7', 'homeInk': '#0e3d30'},
    build: (c) {
      const arc = 'M-66 0A66 66 0 0 1 66 0', head = 'M66 14 53 -3H79Z';
      const vb = Rect.fromLTWH(-100, -100, 200, 200);
      final letter = c.a.brand.trim().isEmpty ? '' : c.a.brand.trim()[0].toUpperCase();
      Widget half(int k) => Stack(clipBehavior: Clip.none, children: [
            // The arc's dash: '.38 2' at −.62 → '1 2' at 0 (pathLength 1), as one
            // progress v: the visible piece runs from .62·(1 − v) to the end.
            Positioned.fill(
              child: Part.builder('rl-arc$k', builder: (_, v) {
                final p = v.v ?? 1;
                return SvgPaint(viewBox: vb, shapes: [
                  SvgShape.path(arc, stroke: c.accent, width: 11, dash: [.38 + .62 * p, 2], dashOffset: -.62 + .62 * p, pathLength: 1),
                ]);
              }),
            ),
            // The head's fill box is x 53…79, y −3…14 (origin 50 % 30 %).
            _at(153, 97, 26, 17, Part('rl-head$k', origin: const Alignment(0, -.4), child: SvgPaint(viewBox: const Rect.fromLTWH(53, -3, 26, 17), shapes: [SvgShape.path(head, fill: c.accent, stroke: c.accent, width: 4)]))),
          ]);
      return StageBox(children: [
        _at(
          95,
          266,
          200,
          200,
          Part(
            'rl-spin',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: half(0)),
              Positioned.fill(child: Transform.rotate(angle: math.pi, child: half(1))),
            ]),
          ),
        ),
        _at(
          95,
          266,
          200,
          200,
          Part(
            'rl-letter',
            child: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Center(child: Line(letter, SplashFonts.display(size: 74, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.02))),
            ),
          ),
        ),
        _name(c, 506, 50, 'rl'),
      ]);
    },
    intro: (c) => [
      Tk('rl-spin', [
        Kf(o: 0, t: const Tf(rot: -300), ease: Ease.cb(.2, .6, .35, 1)),
        Kf(o: 1, t: const Tf(rot: -120), off: .3, ease: Ease.cb(.3, 0, .2, 1)),
        const Kf(o: 1, t: Tf()),
      ], dur: 720, ease: Ease.linear),
      for (var k = 0; k < 2; k++) Tk('rl-arc$k', const [Kf(v: 0), Kf(v: 1)], dur: 720, ease: Ease.cb(.5, 0, .2, 1), delay: 40),
      for (var k = 0; k < 2; k++) Tk('rl-head$k', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(s: .6))], dur: 200, ease: Ease.exit, delay: 600),
      Tk('rl-letter', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 520),
      ..._nameIn('rl', 640),
    ],
  ),

  // 6 — Pull-down: the logo is pulled down from the top on a thread,
  // overshoots like a refreshed feed, springs back, and the thread lets go.
  SplashDef(
    id: 'soc-pull-down',
    cat: 'social',
    sub: 'feed',
    name: 'Pull-down',
    line: 'The logo is pulled down from the top on a thread, overshoots like a refreshed feed, springs back, and the thread lets go.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Nearby', 'tagline': 'What is happening around you', 'mark': 'pin', 'bg': '#ffd43b', 'ink': '#1f1a0c', 'accent': '#1f1a0c', 'muted': '#4d4320', 'homeBg': '#fffbea', 'homeInk': '#1f1a0c'},
    build: (c) => StageBox(children: [
      _at(
        194,
        60,
        2,
        252,
        Part(
          'pd-thread',
          origin: Alignment.topCenter,
          child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .45, c.bg), borderRadius: BorderRadius.circular(2))),
        ),
      ),
      _at(
        135,
        300,
        120,
        120,
        Part(
          'pd-logo',
          origin: Alignment.topCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(38)),
            child: Center(child: c.mark(size: 66, color: c.bg)),
          ),
        ),
      ),
      _name(c, 456, 52, 'pd'),
    ]),
    intro: (c) => [
      Tk('pd-thread', [
        Kf(t: const Tf(sy: 0), ease: Ease.cb(.3, 0, .3, 1)),
        Kf(t: const Tf(sy: 1), off: .5, ease: Ease.cb(.4, 0, .2, 1)),
        Kf(t: const Tf(sy: 1), off: .62, ease: Ease.cb(.5, 0, .75, 0)),
        const Kf(t: Tf(sy: 0)),
      ], dur: 700, ease: Ease.linear),
      Tk('pd-thread', const [Kf(o: 1), Kf(o: 0)], dur: 160, ease: Ease.exit, delay: 560),
      Tk('pd-logo', [
        Kf(o: 0, t: const Tf(y: -250), ease: Ease.cb(.3, 0, .3, 1)),
        Kf(o: 1, t: const Tf(y: 26, sx: 1.04, sy: .94), off: .5, ease: Ease.cb(.3, 0, .2, 1)),
        Kf(o: 1, t: const Tf(y: -8, sx: .99, sy: 1.02), off: .78, ease: Ease.cb(.4, 0, .2, 1)),
        const Kf(o: 1, t: Tf()),
      ], dur: 640, ease: Ease.linear),
      ..._nameIn('pd', 560),
    ],
  ),

  // ===================== PHOTO ===============================================

  // 7 — Shutter iris: aperture blades sweep shut inside a lens ring, then
  // open on the mark; the name follows.
  SplashDef(
    id: 'soc-shutter-iris',
    cat: 'social',
    sub: 'photo',
    name: 'Shutter iris',
    line: 'Aperture blades sweep shut inside a lens ring, then open on the mark; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glint', 'tagline': 'Every moment, in focus', 'mark': 'spark', 'bg': '#141416', 'ink': '#f7f4ee', 'accent': '#f2a93b', 'muted': '#b4b0a8', 'homeBg': '#faf8f4', 'homeInk': '#18171a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 240, 240);
      return StageBox(children: [
        _at(
          75,
          236,
          240,
          240,
          Stack(clipBehavior: Clip.none, children: [
            const Positioned.fill(child: Part('ir-disc', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(120, 120, 96, fill: Color(0xFF1D1D21))]))),
            _at(76, 76, 88, 88, Part('ir-mark', child: c.mark(size: 88, color: c.accent))),
            Positioned.fill(
              child: Builder(builder: (context) {
                final spin = Part.valuesOf(context, 'ir-spin').v ?? -50;
                final lift = Part.valuesOf(context, 'ir-blade').v ?? 112;
                return CustomPaint(painter: _BladesPainter(spin, lift));
              }),
            ),
            Positioned.fill(
              child: Part.builder(
                'ir-ring',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(120, 120, 104, start: -90, stroke: c.ink, width: 3, cap: StrokeCap.butt)]),
              ),
            ),
            // An SVG element's transform-origin is the viewBox's 0 0.
            Positioned.fill(
              child: Part('ir-ring2', origin: Alignment.topLeft, child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(120, 120, 112, stroke: c.ink, width: 1.5, opacity: .22, cap: StrokeCap.butt)])),
            ),
          ]),
        ),
        _name(c, 508, 52, 'ir'),
      ]);
    },
    intro: (c) => [
      Moves.draw('ir-ring', 0, 460, Ease.inOut),
      Tk('ir-ring2', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out, delay: 200),
      Moves.fadeIn('ir-disc', 40, 240),
      // The six blades share one keyframe list (translateY(−112) → 0 → −112).
      Tk('ir-blade', [
        Kf(v: 112, ease: Ease.cb(.5, 0, .3, 1)),
        Kf(v: 0, off: .48, ease: Ease.cb(.4, 0, .2, 1)),
        Kf(v: 0, off: .56, ease: Ease.cb(.3, 0, .2, 1)),
        const Kf(v: 112),
      ], dur: 760, ease: Ease.linear, delay: 60),
      Tk('ir-spin', [
        Kf(v: -50, ease: Ease.cb(.5, 0, .3, 1)),
        Kf(v: 0, off: .5, ease: Ease.cb(.3, 0, .2, 1)),
        const Kf(v: 40),
      ], dur: 760, ease: Ease.linear, delay: 60),
      Tk('ir-mark', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 470),
      ..._nameIn('ir', 640),
    ],
  ),

  // 8 — Gradient sweep: a multi-stop brand gradient sweeps left to right
  // across the logo tile, then across the name, and settles.
  SplashDef(
    id: 'soc-gradient-sweep',
    cat: 'social',
    sub: 'photo',
    name: 'Gradient sweep',
    line: 'A multi-stop brand gradient sweeps left to right across the logo tile, then across the name, and settles.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hueline', 'tagline': 'Colour every day you share', 'mark': 'spark', 'bg': '#100e1c', 'ink': '#ffffff', 'accent': '#7c6cff', 'muted': '#b8b4cc', 'homeBg': '#f8f7fc', 'homeInk': '#14122a'},
    build: (c) {
      final word = SplashFonts.word(c.ink, size: 52);
      return StageBox(children: [
        _at(
          131,
          300,
          128,
          128,
          Part(
            'gs-tile',
            child: DecoratedBox(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(38), gradient: cssLinear(115, const Size(128, 128), _gsColors, _gsStops)),
              child: Center(child: Part('gs-mark', child: c.mark(size: 66, color: _white))),
            ),
          ),
        ),
        _at(
          101,
          286,
          60,
          156,
          Part(
            'gs-sheen',
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6, tileMode: TileMode.decal),
              child: const DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0x00FFFFFF), Color.fromRGBO(255, 255, 255, .28), Color(0x00FFFFFF)])),
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 462,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              Part('gs-word', child: Line(c.a.brand, word)),
              // The same name filled with the gradient (background-clip: text).
              Positioned.fill(
                child: Part(
                  'gs-glow',
                  child: ShaderMask(
                    blendMode: BlendMode.srcIn,
                    shaderCallback: (r) => cssLinear(115, r.size, _gsColors, _gsStops).createShader(Offset.zero & r.size),
                    child: Line(c.a.brand, word.copyWith(color: _white)),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            Part('gs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      Tk('gs-tile', [const Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 38)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: 38))], dur: 460, ease: Ease.cb(.6, 0, .2, 1)),
      Tk('gs-sheen', const [
        Kf(o: 0, t: Tf(skewX: -14)),
        Kf(o: 1, t: Tf(skewX: -14, x: 60), off: .3),
        Kf(o: 0, t: Tf(skewX: -14, x: 190)),
      ], dur: 520, ease: Ease.inOut, delay: 60),
      Tk('gs-mark', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 340),
      // The name arrives in the gradient, swept in from the left, then cools to white.
      Tk('gs-glow', [
        Kf(clip: ClipInset.pct(-.1, 1, -.1, 0), o: 0, ease: Ease.cb(.6, 0, .2, 1)),
        Kf(clip: ClipInset.pct(-.1, .92, -.1, 0), o: 1, off: .06, ease: Ease.cb(.6, 0, .2, 1)),
        Kf(clip: ClipInset.pct(-.1, 0, -.1, 0), o: 1, off: .55, ease: Ease.out),
        Kf(clip: ClipInset.pct(-.1, 0, -.1, 0), o: 0),
      ], dur: 560, ease: Ease.linear, delay: 360),
      Moves.fadeIn('gs-word', 620, 300),
      _rise('gs-tag', 680, 280),
    ],
  ),

  // 9 — Story ring: a friend's circle appears between two others, a warm
  // gradient ring draws round it, and the logo takes its place inside.
  SplashDef(
    id: 'soc-story-ring',
    cat: 'social',
    sub: 'photo',
    name: 'Story ring',
    line: 'A friend’s circle appears between two others, a warm gradient ring draws round it, and the logo takes its place inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'avatars'],
    args: const {'brand': 'Glimpse', 'tagline': 'Little moments, shared', 'mark': 'spark', 'bg': '#fff3ea', 'ink': '#2a1520', 'accent': '#e8553a', 'muted': '#6e5560', 'homeBg': '#fffaf6', 'homeInk': '#2a1520'},
    build: (c) {
      const cy = 360.0;
      return StageBox(children: [
        for (final (j, x, i) in const [(0, 67.0, 1), (1, 323.0, 2)])
          _at(
            x - 32,
            cy - 32,
            64,
            64,
            Part(
              'sr-side$j',
              child: Stack(children: [
                Center(child: _face(c, i, 58)),
                Positioned.fill(child: InsetShadow(color: cmix(c.ink, .18, c.bg), spread: 2, oval: true)),
              ]),
            ),
          ),
        _at(105, cy - 90, 180, 180, Part.builder(
                'sr-ring',
                // r 80 from 12 o'clock, round caps, 7 wide; the warm gradient runs
                // (0,1) → (1,0) of the ring's box in its own frame, turned −90°:
                // on screen bottom-right → top-left.
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 180, 180), draw: v.draw, shapes: const [
                  SvgShape.circle(90, 90, 80,
                      start: -90,
                      stroke: Color(0xFFFFFFFF),
                      width: 7,
                      strokeGradient: SvgGradient([Color(0xFFF6A13A), Color(0xFFE8553A), Color(0xFFC2307A)], stops: [0, .5, 1], x1: 1, y1: 1, x2: 0, y2: 0)),
                ]),
              )),
        _at(135, cy - 60, 120, 120, Part('sr-av', child: _face(c, 0, 120))),
        _at(
          135,
          cy - 60,
          120,
          120,
          Part('sr-logo', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle), child: Center(child: c.mark(size: 60, color: _white)))),
        ),
        _name(c, 486, 50, 'sr'),
      ]);
    },
    intro: (c) => [
      // The friend's photo shows, holds while the ring draws, then gives way to the logo.
      Tk('sr-av', [
        const Kf(o: 0, t: Tf(s: .9), ease: Ease.out),
        const Kf(o: 1, t: Tf(), off: .45),
        const Kf(o: 1, t: Tf(), off: .72, ease: Ease.exit),
        const Kf(o: 0, t: Tf(s: .92)),
      ], dur: 760, ease: Ease.linear),
      for (var i = 0; i < 2; i++) Tk('sr-side$i', [Kf(o: 0, t: Tf(x: i == 1 ? -14 : 14, s: .9)), const Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 80),
      Moves.draw('sr-ring', 120, 520, Ease.inOut),
      Tk('sr-logo', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 520),
      ..._nameIn('sr', 640),
    ],
  ),

  // 10 — Masonry rise: tiles of mixed heights rise into a staggered grid of
  // photos and colour; the centre tile turns into the logo, then the name.
  SplashDef(
    id: 'soc-masonry-rise',
    cat: 'social',
    sub: 'photo',
    name: 'Masonry rise',
    line: 'Tiles of mixed heights rise into a staggered grid of photos and colour; the centre tile turns into the logo, then the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'avatars'],
    args: const {'brand': 'Mosaica', 'tagline': 'A wall of things you love', 'mark': 'monogram', 'bg': '#f4efe7', 'ink': '#221d17', 'accent': '#d9512c', 'muted': '#6b6157', 'homeBg': '#fbf8f3', 'homeInk': '#221d17'},
    build: (c) {
      const w = 80.0, g = 10.0, l = 195 - (3 * w + 2 * g) / 2, t0 = 168.0;
      Color tint(double p, [Color? base]) => cmix(base ?? c.accent, p / 100, c.bg);
      // [height, fill]: a colour, an avatar index, or null for the logo.
      final cols = <List<(double, Object?)>>[
        [(96, tint(30)), (80, 1), (74, tint(18, c.ink))],
        [(62, tint(16, c.ink)), (104, null), (62, tint(46))],
        [(80, 2), (90, tint(22)), (80, 0)],
      ];
      const offs = [16.0, 0.0, 8.0];
      final kind = c.a.mark, shapes = Mark.shapes(kind, _white);
      final tiles = <Widget>[];
      for (var ci = 0; ci < 3; ci++) {
        var y = t0 + offs[ci];
        for (var ri = 0; ri < 3; ri++) {
          final (h, f) = cols[ci][ri];
          final x = l + ci * (w + g);
          if (f == null) {
            tiles.add(_at(
              x,
              y,
              w,
              h,
              Part(
                'ms-logo',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
                  child: Center(
                    child: SizedBox.square(
                      dimension: 52,
                      child: Stack(children: [
                        // Paths and rects draw on; circles stay; the letter rises.
                        for (var i = 0; i < shapes.length; i++)
                          Positioned.fill(
                            child: shapes[i].circle == null
                                ? Part.builder('ms-s$i', builder: (_, v) => SvgPaint(shapes: [shapes[i]], draw: v.draw))
                                : SvgPaint(shapes: [shapes[i]]),
                          ),
                        if (Mark.isMonogram(kind)) Positioned.fill(child: Part('ms-text', child: _monoLetter(c, 52, _white))),
                      ]),
                    ),
                  ),
                ),
              ),
            ));
          } else {
            final tile = f is int ? _face(c, f, w, h, 18) : DecoratedBox(decoration: BoxDecoration(color: f as Color, borderRadius: BorderRadius.circular(18)));
            tiles.add(_at(x, y, w, h, Part('ms-tile$ci$ri', child: tile)));
          }
          y += h + g;
        }
      }
      return StageBox(children: [...tiles, _name(c, 476, 50, 'ms')]);
    },
    intro: (c) {
      final shapes = Mark.shapes(c.a.mark, _white);
      return [
        for (var ci = 0; ci < 3; ci++)
          for (var ri = 0; ri < 3; ri++)
            if (!(ci == 1 && ri == 1)) Tk('ms-tile$ci$ri', const [Kf(o: 0, t: Tf(y: 48)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: (ci + ri) * 60),
        Tk('ms-logo', [Kf(o: 0, t: const Tf(y: 48), ease: Ease.cb(.2, .7, .3, 1)), const Kf(o: 1, t: Tf())], dur: 380, ease: Ease.linear, delay: 60),
        for (var i = 0; i < shapes.length; i++)
          if (shapes[i].circle == null) Moves.draw('ms-s$i', 360, 340, Ease.inOut),
        // translateY(4px) in the mark's 64 user units, drawn at 52 px.
        if (Mark.isMonogram(c.a.mark)) Tk('ms-text', [Kf(o: 0, t: Tf(y: 4 * svgScale(const Size(52, 52), const Rect.fromLTWH(0, 0, 64, 64)))), const Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 460),
        ..._nameIn('ms', 600),
      ];
    },
  ),
];
