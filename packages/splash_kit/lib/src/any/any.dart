// Any app: brand-neutral splashes that fit any app — the app's logo (and, in
// two of them, its name) on its own background, nothing else. Ported from
// Halo Motion's HaloSplash (its seven motions: settle, pop, reveal, handoff,
// stagger, sweep, breathe) with the same timings, curves, spring and order;
// test/any_side_by_side_test.dart renders both and compares their pixels.
//
// HaloSplash's layout, copied: the content is a column (logo tile 112, gap
// 20, name, gap 10, tagline), centred in 32 / 16 px padding, at most the
// stage width − 64 wide, scaled down as one piece if it is taller than the
// stage. The logo is the app's own (`c.mark`); HaloSplash's optional plate
// behind it is a look of Halo's skins, not motion, so it is not drawn here.
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../engine/ease.dart';
import '../engine/splash.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- HaloSplash's constants (ms) ---------------------------------------------

const double _logo = 112, _gap = 20;
const int _fadeIn = 400, _settle = 600, _popFade = 160, _popIntro = 700, _revealIn = 300;
const int _letterStart = 250, _letterMs = 260, _letterCap = 300, _taglineStart = 600, _staggerIntro = 900;
const int _sweepMs = 800, _breatheIn = 900, _breatheRise = 600, _breatheLoop = 1600;
const int _fadeExit = 240, _revealExit = 520, _handoffExit = 480, _handoffBgFrom = 320;
const double _enter = .95, _popFrom = .9, _peak = 1.03, _sweepBand = .3;

/// Letter-to-letter delay for a name of [n] letters (the chain ≤ 300 ms).
int _letterStep(int n) => n <= 1 ? 0 : math.min(40, _letterCap ~/ (n - 1));

/// HaloSplash's pop: the analytic spring (stiffness 800, damping ratio .6 —
/// HaloSprings.expressiveFast) read at the intro's time, exactly 1 at its end.
class _SpringCurve extends Curve {
  _SpringCurve(double stiffness, double ratio, this.secs) : _sim = SpringSimulation(SpringDescription.withDampingRatio(mass: 1, stiffness: stiffness, ratio: ratio), 0, 1, 0);
  final SpringSimulation _sim;
  final double secs;
  @override
  double transformInternal(double t) => _sim.x(t * secs);
}

final Curve _pop = _SpringCurve(800, .6, _popIntro / 1000);

/// Half a cosine wave, 0 → 1: run alternately it is HaloSplash's breathing
/// loop, 1 + (peak − 1)(1 − cos 2πt) / 2.
class _HalfCosine extends Curve {
  const _HalfCosine();
  @override
  double transformInternal(double t) => (1 - math.cos(t * math.pi)) / 2;
}

// ---- Layout -------------------------------------------------------------------

TextStyle _nameStyle(SplashCtx c) => SplashFonts.sans(size: 34, weight: FontWeight.w800, color: c.ink, height: 1.05, ls: -1.2 / 34);
TextStyle _tagStyle(SplashCtx c) => SplashFonts.sans(size: 15, weight: FontWeight.w500, color: c.muted, height: 1.4, ls: -.15 / 15);

Widget _logoTile(SplashCtx c) => Part('logo', child: SizedBox.square(dimension: _logo, child: Center(child: c.mark(size: _logo, color: c.ink))));

Widget _nameText(SplashCtx c) => Text(c.a.brand, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: _nameStyle(c));

/// The name letter by letter (`st-l0`, `st-l1`, …), scaled down to fit.
Widget _letters(SplashCtx c) {
  final letters = c.a.brand.characters.toList();
  final style = _nameStyle(c);
  return FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < letters.length; i++) Part('st-l$i', child: Text(letters[i], style: style)),
    ]),
  );
}

/// The column, centred as HaloSplash centres it. [name] / [tagline] are
/// drawn when given (and the brand / tagline are not empty).
Widget _content(SplashCtx c, {Widget? name, bool tagline = false, Widget Function(Widget)? wrap}) {
  final tag = tagline && c.a.tagline.isNotEmpty;
  Widget col = Column(mainAxisSize: MainAxisSize.min, children: [
    _logoTile(c),
    if (name != null && c.a.brand.isNotEmpty) ...[
      const SizedBox(height: _gap),
      name,
      if (tag) ...[
        const SizedBox(height: _gap / 2),
        Part('tag', child: Text(c.a.tagline, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: _tagStyle(c))),
      ],
    ],
  ]);
  if (wrap != null) col = wrap(col);
  return LayoutBuilder(
    builder: (context, box) => Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(constraints: BoxConstraints(maxWidth: math.max(0, box.maxWidth - 64)), child: Part('content', child: col)),
        ),
      ),
    ),
  );
}

/// The background with a circle of radius [frac] × ¾ of the stage's longest
/// side cut out of its centre (HaloSplash's reveal hole).
class _HolePainter extends CustomPainter {
  _HolePainter(this.color, this.frac);
  final Color color;
  final double frac;
  @override
  void paint(Canvas canvas, Size size) {
    final all = Path()..addRect(Offset.zero & size);
    final r = frac * size.longestSide * .75;
    final path = r <= 0 ? all : Path.combine(PathOperation.difference, all, Path()..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: r)));
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HolePainter o) => o.color != color || o.frac != frac;
}

/// The band of light: everything left of the band's trailing edge shows, it
/// fades out across the band, nothing shows right of it ([p] 0 → 1).
Widget _sweepMask(double p, Widget child) {
  final lead = p * (1 + _sweepBand);
  return ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => LinearGradient(
      colors: const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
      stops: [0, (lead - _sweepBand).clamp(0.0, 1.0), lead.clamp(0.0001, 1.0)],
    ).createShader(r),
    child: child,
  );
}

// ---- Motion -------------------------------------------------------------------

Tk _fade(String part, int dur) => Tk(part, const [Kf(o: 0), Kf(o: 1)], dur: dur, ease: Ease.out);
Tk _scale(double from, int dur, [Curve ease = Ease.out]) => Tk('logo', [Kf(t: Tf(s: from)), const Kf(t: Tf())], dur: dur, ease: ease);

/// HaloSplash's fade exit: the background and the content fade (240 ms, exit
/// curve) and the logo grows 2 %.
List<Tk> _fadeOut(SplashCtx c) => [
      Tk('__bg', const [Kf(o: 1), Kf(o: 0)], dur: _fadeExit, ease: Ease.exit),
      Tk('content', const [Kf(o: 1), Kf(o: 0)], dur: _fadeExit, ease: Ease.exit),
      Tk('logo', const [Kf(t: Tf()), Kf(t: Tf(s: 1.02))], dur: _fadeExit, ease: Ease.exit, add: true),
    ];

/// The settle intro (settle, handoff): fade 400 ms, scale .95 → 1 in 600 ms.
List<Tk> _settleIntro(SplashCtx c) => [_fade('logo', _fadeIn), _scale(_enter, _settle)];

const _uses = ['mark', 'colours'];
const _usesName = ['brand', 'tagline', 'mark', 'colours'];
const _args = <String, Object?>{
  'homeKind': 'any',
  'brand': 'Atlas',
  'tagline': 'Trips, planned together',
  'mark': 'spark',
  'bg': '#0a0a0f',
  'ink': '#f5f5f7',
  'accent': '#8b7bff',
  'muted': '#9a9aa8',
  'homeBg': '#f5f3ef',
  'homeInk': '#141418',
};

/// Every "Any app" splash.
final List<SplashDef> anySplashes = [
  SplashDef(
    id: 'any-settle',
    cat: 'any',
    sub: 'any',
    name: 'Settle',
    line: 'The logo fades in and settles into place, then the app fades up — calm and safe for any brand.',
    uses: _uses,
    args: _args,
    build: (c) => _content(c),
    intro: _settleIntro,
    exit: _fadeOut,
  ),
  SplashDef(
    id: 'any-pop',
    cat: 'any',
    sub: 'any',
    name: 'Pop',
    line: 'The logo springs up with one small bounce — playful, for learning, kids, food and games.',
    uses: _uses,
    args: _args,
    build: (c) => _content(c),
    intro: (c) => [
      _fade('logo', _popFade),
      Tk('logo', const [Kf(t: Tf(s: _popFrom)), Kf(t: Tf())], dur: _popIntro, ease: _pop),
    ],
    exit: _fadeOut,
  ),
  SplashDef(
    id: 'any-reveal',
    cat: 'any',
    sub: 'any',
    name: 'Reveal',
    line: 'The logo appears, then a circle opens out of it straight into the app.',
    uses: _uses,
    args: _args,
    build: (c) => Stack(fit: StackFit.expand, children: [
      // The background with the hole, only in the exit (the splash's own
      // `__bg` goes then).
      Part.builder('rv-hole', hiddenUntilAnimated: true, builder: (_, v) => CustomPaint(painter: _HolePainter(c.bg, v.v ?? 0))),
      _content(c),
    ]),
    intro: (c) => [_fade('logo', _revealIn), _scale(_enter, _revealIn)],
    exit: (c) => [
      Tk('__bg', const [Kf(o: 0), Kf(o: 0)], dur: 1, ease: Ease.linear),
      Tk('rv-hole', const [Kf(v: 0), Kf(v: 1)], dur: _revealExit, ease: Ease.drawer),
      Tk('content', const [Kf(o: 1), Kf(o: 0)], dur: 200, ease: Ease.exit),
      Tk('logo', const [Kf(t: Tf()), Kf(t: Tf(s: 1.6))], dur: _revealExit, ease: Ease.drawer, add: true),
    ],
  ),
  SplashDef(
    id: 'any-handoff',
    cat: 'any',
    sub: 'any',
    name: 'Handoff',
    line: 'The logo glides into its own place on the first screen, so the splash turns into the app.',
    uses: _uses,
    args: _args,
    build: (c) => _content(c),
    intro: _settleIntro,
    exit: (c) {
      final bg = Tk('__bg', const [Kf(o: 1), Kf(o: 0)], dur: _handoffExit - _handoffBgFrom, delay: _handoffBgFrom, ease: Ease.out);
      final to = c.handoffTarget;
      // No target (no key, or not laid out): the logo fades where it is.
      if (to == null) return [bg, Tk('logo', const [Kf(o: 1), Kf(o: 0)], dur: _handoffExit, ease: Ease.exit)];
      // The logo tile sits at the stage's centre; it flies (centre and size
      // straight, on the drawer curve) to fit the target, as HaloSplash's
      // Rect.lerp into a FittedBox.
      final from = c.stageSize.center(Offset.zero);
      final s = math.min(to.width, to.height) / _logo;
      return [
        bg,
        Tk('logo', [const Kf(t: Tf()), Kf(t: Tf(x: to.center.dx - from.dx, y: to.center.dy - from.dy, s: s))], dur: _handoffExit, ease: Ease.drawer),
      ];
    },
  ),
  SplashDef(
    id: 'any-stagger',
    cat: 'any',
    sub: 'any',
    name: 'Stagger',
    line: 'The logo lands, then the app name rises in letter by letter and the tagline follows.',
    uses: _usesName,
    args: _args,
    build: (c) => _content(c, name: _letters(c), tagline: true),
    intro: (c) {
      final n = c.a.brand.characters.length;
      final step = _letterStep(n);
      return [
        _fade('logo', 300),
        _scale(_enter, 400),
        for (var i = 0; i < n; i++) Tk('st-l$i', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: _letterMs, ease: Ease.out, delay: _letterStart + i * step),
        Tk('tag', const [Kf(o: 0), Kf(o: 1)], dur: _letterMs, ease: Ease.out, delay: _taglineStart),
        // HaloSplash's stagger intro is 900 ms whatever the name's length.
        Tk('content', const [Kf(o: 1), Kf(o: 1)], dur: _staggerIntro, ease: Ease.linear),
      ];
    },
    exit: _fadeOut,
  ),
  SplashDef(
    id: 'any-sweep',
    cat: 'any',
    sub: 'any',
    name: 'Sweep',
    line: 'A soft band of light sweeps left to right and reveals the logo and the name.',
    uses: _usesName,
    args: _args,
    build: (c) => _content(c, name: _nameText(c), tagline: true, wrap: (col) => Part.builder('sw-band', builder: (_, v) => _sweepMask(v.v ?? 1, col))),
    intro: (c) => [Tk('sw-band', const [Kf(v: 0), Kf(v: 1)], dur: _sweepMs, ease: Ease.inOut)],
    exit: _fadeOut,
  ),
  SplashDef(
    id: 'any-breathe',
    cat: 'any',
    sub: 'any',
    name: 'Breathe',
    line: 'The logo breathes in and keeps gently breathing while the app is still starting.',
    uses: _uses,
    args: _args,
    build: (c) => _content(c),
    intro: (c) => [
      _fade('logo', 300),
      Tk(
          'logo',
          const [
            Kf(t: Tf(s: _enter), ease: Ease.inOut),
            Kf(off: _breatheRise / _breatheIn, t: Tf(s: _peak), ease: Ease.inOut),
            Kf(t: Tf()),
          ],
          dur: _breatheIn,
          ease: Ease.linear),
    ],
    // 1 → 1.03 → 1 every 1.6 s while start-up runs; the exit takes over from
    // the scale it has reached.
    wait: (c) => [Tk('logo', const [Kf(t: Tf()), Kf(t: Tf(s: _peak))], dur: _breatheLoop ~/ 2, ease: const _HalfCosine(), iterations: double.infinity, alternate: true)],
    exit: _fadeOut,
  ),
];
