import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

import 'args.dart';
import 'cat_home.dart';
import 'ease.dart';
import 'home.dart';
import 'mark.dart';
import 'moves.dart';
import 'svg.dart';
import 'text.dart';
import 'timeline.dart';

/// What a splash's build and motion get (the HTML kit's `ctx`).
class SplashCtx {
  SplashCtx(this.a, {this.reduced = false, this.stageSize = stage, this.handoffTarget});
  final SplashArgs a;
  final bool reduced;

  /// The stage's size in design px (the screen over its scale: 390 wide on
  /// a phone, wider on wider screens). Measured when the exit is planned;
  /// [stage] before that.
  final Size stageSize;

  /// Where the logo goes on the first screen, in stage px: the rect of
  /// `KitSplash.handoffTo` / `AppSplash.handoffTo`, measured when the exit
  /// starts (null: no key given, or it is not laid out). An exit that flies
  /// the logo into the app reads it; every other splash ignores it.
  final Rect? handoffTarget;
  Color get bg => a.bg;
  Color get ink => a.ink;
  Color get accent => a.accent;
  Color get muted => a.muted;

  /// The design stage (the HTML phone): layouts are written for it.
  static const Size stage = Size(390, 844);

  /// Product photo [i] (contain-fit by default, like `.sp-img`).
  /// [alignment] is CSS `object-position` (`objectPosition(x, y)` from
  /// fractions; default 50 % 50 %).
  Widget img(int i, {double? width, double? height, BoxFit fit = BoxFit.contain, Alignment alignment = Alignment.center}) {
    final own = a.images;
    if (own.isNotEmpty) return Image(image: own[i % own.length], width: width, height: height, fit: fit, alignment: alignment, gaplessPlayback: true);
    return Image.asset(a.img(i), package: 'splash_kit', width: width, height: height, fit: fit, alignment: alignment, gaplessPlayback: true);
  }

  /// The app's logo mark, `c.mark(c.a, {size, color})`. [paths] / [letter]
  /// paint one piece of a monogram alone; [strokeWidth] sets every stroke
  /// (dsn-a.js `markW`; see [Mark]).
  Widget mark({double size = 64, Color? color, double draw = 1, List<double>? drawEach, String? kind, bool paths = true, bool letter = true, double? strokeWidth}) =>
      Mark(a, size: size, color: color, draw: draw, drawEach: drawEach, kind: kind, paths: paths, letter: letter, strokeWidth: strokeWidth);

  /// The app's mark with each of its pieces (`.sp-mark > *`) its own part,
  /// for a mark drawn piece by piece ([drawMarkPieces]): `<name><i>` per
  /// shape of `Mark.shapes`, `<name>L` for a monogram's letter, `<name>0`
  /// for an image logo (it fades with its draw). [strokeWidth] as [mark];
  /// [kind] a fixed mark in place of the app's (`c.mark({ ...c.a, mark:
  /// 'trophy' })`, sports_b Trophy Draw), as [mark]'s.
  Widget markPieces(String name, {double size = 64, Color? color, double? strokeWidth, String? kind}) {
    final col = color ?? a.ink;
    final k = kind ?? a.mark;
    if (Mark.isImageLogo(k)) return Part.builder('${name}0', builder: (_, v) => mark(size: size, color: col, draw: v.draw));
    final sh = Mark.widened(Mark.shapes(k, col), strokeWidth);
    return SizedBox.square(
      dimension: size,
      child: Stack(clipBehavior: Clip.none, children: [
        for (var i = 0; i < sh.length; i++) Positioned.fill(child: Part.builder('$name$i', builder: (_, v) => SvgPaint(shapes: [sh[i]], draw: v.draw))),
        if (Mark.isMonogram(k)) Positioned.fill(child: Part('${name}L', child: mark(size: size, color: col, paths: false, kind: kind))),
      ]),
    );
  }

  /// The tracks for [markPieces]: every piece that draws on
  /// (`Mark.drawsOn`) drawn in turn, [step] ms apart ([Moves.draw], [dur],
  /// [ease]); the other pieces and a monogram's letter fade in at 60 % of
  /// [dur] (over [fadeMs]) — the `drawMark(c, root, delay, dur, step,
  /// ease)` helper of the variant files. [kind] as [markPieces]'.
  List<Tk> drawMarkPieces(String name, num delay, int dur, {int step = 90, Curve ease = Ease.inOut, int fadeMs = 260, String? kind}) {
    final k = kind ?? a.mark;
    if (Mark.isImageLogo(k)) return [Moves.draw('${name}0', delay, dur, ease)];
    final slots = Mark.drawSlots(k);
    return [
      for (var i = 0; i < slots.length; i++) slots[i] != null ? Moves.draw('$name$i', delay + step * slots[i]!, dur, ease) : Moves.fadeIn('$name$i', delay + dur * .6, fadeMs),
      if (Mark.isMonogram(k)) Moves.fadeIn('${name}L', delay + dur * .6, fadeMs),
    ];
  }

  /// Avatar photo [i] (`../../shop/v2/img/avatar{,2,3}.webp`, cycling),
  /// cover-fit in a [size] square (or the parent's size when null). Clip it
  /// round yourself (`ClipOval`).
  Widget avatar(int i, [double? size]) {
    final own = a.avatars;
    if (own.isNotEmpty) return Image(image: own[i % own.length], width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true);
    return Image.asset(CatHome.avatars[i % CatHome.avatars.length], package: 'splash_kit', width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true);
  }
}

/// One splash design: the Flutter twin of `Splash.add({...})`.
@immutable
class SplashDef {
  const SplashDef({
    required this.id,
    required this.cat,
    required this.sub,
    required this.name,
    required this.line,
    this.uses = const ['brand', 'mark', 'colours'],
    this.preset,
    this.args = const {},
    required this.build,
    required this.intro,
    this.wait,
    this.exit,
  });
  final String id, cat, sub, name, line;
  final List<String> uses;
  final String? preset;

  /// The splash's own args (over its category preset).
  final Map<String, Object?> args;
  final Widget Function(SplashCtx c) build;

  /// The intro tracks (≤ 1000 ms, something moves before 166 ms).
  final List<Tk> Function(SplashCtx c) intro;

  /// Loops while start-up runs past the intro (optional).
  final List<Tk> Function(SplashCtx c)? wait;

  /// The exit (optional; default: fade 240 ms and the stage drifts 2 %).
  /// Parts `__splash` (the whole splash), `__bg` and `__stage` are available,
  /// and `__home`: the app's first screen underneath (engine.js `c.home`,
  /// e.g. a scale 1.08 → 1 as the splash opens onto it). `__home` is at rest
  /// until the exit starts, and its transform origin is its centre.
  final List<Tk> Function(SplashCtx c)? exit;

  SplashArgs argsWith([Map<String, Object?> over = const {}]) => SplashArgs.forSplash(preset: preset, sub: sub, own: args, over: over);

  /// Measured lengths (ms) for these args.
  int introMs([SplashArgs? a]) => Timeline(intro(SplashCtx(a ?? argsWith()))).endMs;
  int firstChangeMs([SplashArgs? a]) => Timeline(intro(SplashCtx(a ?? argsWith()))).firstChangeMs;
  int exitMs([SplashArgs? a]) => Timeline((exit ?? defaultExit)(SplashCtx(a ?? argsWith()))).endMs;

  /// Default exit: the splash fades (240 ms, exit curve) and its content
  /// drifts forward 2 % — the first screen underneath shows.
  static List<Tk> defaultExit(SplashCtx c) => [
        Tk('__splash', const [Kf(o: 1), Kf(o: 0)], dur: 240, ease: Ease.exit),
        Tk('__stage', const [Kf(t: Tf()), Kf(t: Tf(s: 1.02))], dur: 240, ease: Ease.exit, add: true),
      ];
}

/// Plays a [SplashDef] over the app's first screen ([child]) with the same
/// lifecycle as the HTML kit and `HaloSplash`:
///
/// * frame 0 is the background colour alone;
/// * the intro plays (≤ 1 s); a tap skips to its end;
/// * it leaves when the intro has played **and** [ready] completed (or
///   [maxWait] passed) — never on a timer; after 1 s of extra waiting a quiet
///   progress line appears;
/// * exit ≤ 300 ms (≤ 600 ms when the exit is the transition);
/// * reduced motion: shown at once, 160 ms fade out.
class KitSplash extends StatefulWidget {
  const KitSplash({
    super.key,
    required this.def,
    this.args,
    this.child,
    this.ready,
    this.maxWait = const Duration(seconds: 5),
    this.skippable = true,
    this.onDone,
    this.freezeAt,
    this.reduced,
    this.freezeExitAt,
    this.handoffTo,
    this.warmUp,
    this.preload = const [],
    this.hold = KitSplash.defaultHold,
  });

  final SplashDef def;

  /// The app's args (default: the design's own).
  final SplashArgs? args;

  /// The app's first screen (default: a shop home from the args).
  final Widget? child;
  final Future<void>? ready;
  final Duration maxWait;
  final bool skippable;
  final VoidCallback? onDone;

  /// Inspection: hold the intro at this ms (no wait, no exit).
  final double? freezeAt;

  /// Force reduced motion on / off (default: the platform setting).
  final bool? reduced;

  /// Inspection: hold the exit at this ms (the intro played to its end, no
  /// wait, the first screen underneath; the splash stays mounted).
  final double? freezeExitAt;

  /// The logo's place on the first screen (e.g. the logo in its app bar).
  /// Its rect is measured when the exit starts and given to the exit as
  /// [SplashCtx.handoffTarget]; splashes whose exit hands the logo over
  /// (`any-handoff`) fly it there.
  final GlobalKey? handoffTo;

  /// Hold the intro — the background alone on screen — until the device draws
  /// smoothly (2 frames in a row under 50 ms: better than 20 fps), at most
  /// this long. A cold
  /// start (and every debug build) drops its first frames; an intro on the
  /// clock would be over before the phone can show it. Null: start at once
  /// (the kit's own timing tests). [AppSplash] turns it on.
  final Duration? warmUp;

  /// The app's own images (an image logo, photos, avatars), loaded during the
  /// warm-up: the intro waits for them too (still at most [warmUp]), so a logo
  /// is never missing while the splash plays. Ignored without [warmUp].
  final List<ImageProvider> preload;

  /// How long the finished splash stays before it leaves ([defaultHold]).
  /// Zero: it leaves on the frame its intro ends (the kit's motion checks).
  final Duration hold;

  static const backgroundKey = ValueKey('kit-splash-bg');
  static const stageKey = ValueKey('kit-splash-stage');
  static const cueKey = ValueKey('kit-splash-cue');
  static const reducedExitMs = 160;
  static const cueAfter = Duration(seconds: 1);

  /// The finished splash stays on screen this long before it leaves, even
  /// when the app is already started: long enough to read the name the intro
  /// just finished drawing (it would otherwise start fading out on the very
  /// frame it lands). Same in the HTML engine (`HOLD`).
  static const defaultHold = Duration(milliseconds: 300);

  /// In FlutterGo's editor preview (`?splashHold=<ms>` on the web page, up to
  /// 5 s) the finished splash stays longer, so the person who just picked it
  /// sees the name it drew; phones, APKs and shared links keep [hold]. Read
  /// once; null when the page asks for nothing.
  static final Duration? previewHold = _readPreviewHold();

  static Duration? _readPreviewHold() {
    try {
      final ms = int.tryParse(Uri.base.queryParameters['splashHold'] ?? '');
      if (ms == null || ms <= 0) return null;
      return Duration(milliseconds: ms > 5000 ? 5000 : ms);
    } catch (_) {
      return null;
    }
  }

  @override
  State<KitSplash> createState() => KitSplashState();
}

class KitSplashState extends State<KitSplash> with TickerProviderStateMixin {
  late final SplashArgs _a = widget.args ?? widget.def.argsWith();

  /// The design's own sample words (its args over its category preset).
  late final SplashArgs _sample = widget.def.argsWith();
  final GlobalKey _rootKey = GlobalKey();
  late SplashCtx _ctx;
  late Timeline _intro, _exitTl;
  Timeline? _wait;
  late final AnimationController _introC = AnimationController(vsync: this);
  late final AnimationController _exitC = AnimationController(vsync: this);
  late final AnimationController _cueC = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
  late final Ticker _loop = createTicker((d) => setState(() => _loopMs = d.inMicroseconds / 1000));
  double _loopMs = 0;
  double? _waitHeldMs;
  Timer? _deadline, _cueTimer, _holdTimer;
  bool _held = false;
  bool _started = false, _reduced = false, _ready = false, _introDone = false, _exiting = false, _gone = false;

  /// Readouts for tests: the measured lifecycle.
  int introMs = 0, exitMs = 0;
  bool get exiting => _exiting;
  bool get introStarted => _introC.isAnimating || _introC.value > 0;
  bool get gone => _gone;
  bool get cueShown => _cueC.value > 0;

  @override
  void initState() {
    super.initState();
    _introC.addStatusListener((s) {
      if (s == AnimationStatus.completed) _onIntroDone();
    });
    _exitC.addStatusListener((s) {
      if (s == AnimationStatus.completed) _onGone();
    });
    final r = widget.ready;
    if (r == null) {
      _ready = true;
    } else {
      r.then((_) => _markReady(), onError: (Object _) => _markReady());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduced = widget.reduced ?? (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    _ctx = SplashCtx(_a, reduced: _reduced);
    _intro = Timeline(widget.def.intro(_ctx));
    introMs = _intro.endMs;
    if (widget.freezeAt != null) {
      _introC.duration = const Duration(milliseconds: 1);
      _exitTl = Timeline(const []);
      return;
    }
    if (widget.freezeExitAt != null) {
      _introC.duration = const Duration(milliseconds: 1);
      _introDone = true;
      _exiting = true;
      _exitTl = Timeline((widget.def.exit ?? SplashDef.defaultExit)(_ctx));
      exitMs = _exitTl.endMs;
      return;
    }
    _deadline = Timer(widget.maxWait, _markReady);
    _introC.duration = Duration(milliseconds: math.max(1, introMs));
    if (_reduced || introMs == 0) {
      _introC.value = 1; // shown at once (fires completed)
      if (!_introC.isCompleted) _onIntroDone();
    } else if (widget.warmUp == null) {
      _introC.forward();
    } else {
      if (widget.preload.isEmpty) _preloaded = true;
      Future.wait([for (final p in widget.preload) precacheImage(p, context, onError: (_, _) {})]).whenComplete(() => _preloaded = true);
      (_warm = createTicker(_onWarmTick)).start();
    }
  }

  // Warm-up: the intro starts once frames come smoothly (or warmUp passes).
  Ticker? _warm;
  Duration _warmLast = Duration.zero;
  int _warmSmooth = 0;
  bool _preloaded = false;

  /// The splash's Google Fonts, fetched at run time, have loaded. Until they
  /// have, its words are not drawn: in the FlutterGo web preview the name
  /// stayed invisible through the whole intro (Crumb & Co, 2026-11-10).
  bool _fontsReady = false;
  bool _fontsAsked = false;

  void _onWarmTick(Duration elapsed) {
    if (!_fontsAsked) {
      // Asked on the first frame: the build that just ran requested them.
      _fontsAsked = true;
      if (!SplashFonts.google) {
        _fontsReady = true;
      } else {
        GoogleFonts.pendingFonts().then((_) => _fontsReady = true, onError: (Object _) => _fontsReady = true);
      }
    }
    final dt = elapsed - _warmLast;
    _warmLast = elapsed;
    _warmSmooth = elapsed > Duration.zero && dt < const Duration(milliseconds: 50) ? _warmSmooth + 1 : 0;
    final loaded = _preloaded && _fontsReady;
    // Smooth frames and everything loaded; or the warm-up limit — longer
    // (×3) while the logo, photos or fonts are still on their way.
    if ((_warmSmooth >= 2 && loaded) || elapsed >= (loaded ? widget.warmUp! : widget.warmUp! * 3)) {
      _warm!.stop();
      if (!_introC.isAnimating && !_introC.isCompleted && mounted) _introC.forward();
    }
  }

  double get _introMsNow => widget.freezeAt ?? (widget.freezeExitAt != null ? introMs.toDouble() : _introC.value * introMs);

  double get _exitMsNow => widget.freezeExitAt ?? _exitC.value * exitMs;

  void _markReady() {
    if (_ready || !mounted) {
      _ready = true;
      return;
    }
    _ready = true;
    _maybeExit();
  }

  void _onIntroDone() {
    if (_introDone) return;
    _introDone = true;
    if (widget.hold == Duration.zero) {
      _onHeld();
    } else {
      final preview = KitSplash.previewHold;
      _holdTimer = Timer(preview != null && preview > widget.hold ? preview : widget.hold, _onHeld);
    }
  }

  /// The finished splash has been on screen for [KitSplash.hold]: it leaves
  /// now if the app is ready, otherwise its wait (and later the cue) begins.
  void _onHeld() {
    _held = true;
    if (!mounted || _maybeExit() || _reduced) return;
    final w = widget.def.wait;
    if (w != null) {
      setState(() => _wait = Timeline(w(_ctx)));
      _loop.start();
    }
    _cueTimer = Timer(KitSplash.cueAfter, () {
      if (!_exiting && mounted) {
        _cueC.forward();
        if (!_loop.isActive) _loop.start();
      }
    });
  }

  bool _maybeExit() {
    if (!_introDone || !_held || !_ready || _exiting || !mounted) return false;
    _exiting = true;
    _cueTimer?.cancel();
    _deadline?.cancel();
    _waitHeldMs = _loopMs;
    if (_loop.isActive) _loop.stop();
    if (_reduced) {
      _exitTl = Timeline([Tk('__splash', const [Kf(o: 1), Kf(o: 0)], dur: KitSplash.reducedExitMs, ease: Ease.linear)]);
    } else {
      final tracks = [...(widget.def.exit ?? SplashDef.defaultExit)(_exitCtx())];
      if (_cueC.value > 0) tracks.add(Tk('__cue', const [Kf(o: 1), Kf(o: 0)], dur: 120, ease: Ease.exit));
      _exitTl = Timeline(tracks);
    }
    exitMs = _exitTl.endMs;
    _exitC.duration = Duration(milliseconds: math.max(1, exitMs));
    _exitC.forward();
    setState(() {});
    return true;
  }

  /// The context the exit is planned with: the stage's measured size and
  /// the hand-off target (both in stage px), as they are now.
  SplashCtx _exitCtx() {
    final root = _rootKey.currentContext?.findRenderObject() as RenderBox?;
    if (root == null || !root.hasSize) return _ctx;
    final k = root.size.width < SplashCtx.stage.width ? root.size.width / SplashCtx.stage.width : 1.0;
    Rect? target;
    final t = widget.handoffTo?.currentContext?.findRenderObject() as RenderBox?;
    if (t != null && t.attached && t.hasSize) {
      final r = root.globalToLocal(t.localToGlobal(Offset.zero)) & t.size;
      target = Rect.fromLTWH(r.left / k, r.top / k, r.width / k, r.height / k);
    }
    return SplashCtx(_a, reduced: _reduced, stageSize: root.size / k, handoffTarget: target);
  }

  void _onGone() {
    if (_gone) return;
    setState(() => _gone = true);
    widget.onDone?.call();
  }

  /// Tap: jump to the end of the intro (it still waits for start-up).
  void skip() {
    if (!widget.skippable || _exiting || _introDone || widget.freezeAt != null || widget.freezeExitAt != null) return;
    _introC.value = 1;
  }

  @override
  void dispose() {
    _warm?.dispose();
    _deadline?.cancel();
    _cueTimer?.cancel();
    _holdTimer?.cancel();
    _loop.dispose();
    for (final c in [_introC, _exitC, _cueC]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home = widget.child ?? homeFor(_a);
    return Stack(key: _rootKey, fit: StackFit.expand, children: [
      // The first screen, as the exit's `__home` part (always wrapped the
      // same way, so it is never rebuilt when the exit starts).
      AnimatedBuilder(
        animation: _exitC,
        child: ExcludeSemantics(excluding: !_gone, child: home),
        builder: (context, child) => applyValues(_homeValues, child!, stable: true),
      ),
      if (!_gone)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.skippable ? skip : null,
            child: AnimatedBuilder(
              animation: Listenable.merge([_introC, _exitC, _cueC]),
              builder: (context, _) => _frame(context),
            ),
          ),
        ),
    ]);
  }

  /// `__home` now: animated by the exit only.
  PartValues get _homeValues => _exiting && !_gone && _exitTl.has('__home') ? _exitTl.at('__home', _exitMsNow) : PartValues.rest;

  Widget _frame(BuildContext context) {
    final exitMsNow = _exiting ? _exitMsNow : 0.0;
    final scope = _LayeredScope(
      layers: [
        (_intro, _introMsNow),
        if (_wait != null) (_wait!, _waitHeldMs ?? _loopMs),
        if (_exiting) (_exitTl, exitMsNow),
      ],
    );
    final stage = Part(
      '__stage',
      child: LayoutBuilder(builder: (context, box) {
        // Designs are drawn on a 390-wide phone. Narrower screens show the
        // same design scaled down as one piece (never clipped or reflowed);
        // wider ones keep it centred at 1:1. The splash is brand art read out
        // once by screen readers (its name), so its text does not take the
        // system text size — the first screen underneath does.
        final w = box.maxWidth, h = box.maxHeight;
        final k = w < SplashCtx.stage.width ? w / SplashCtx.stage.width : 1.0;
        Widget design = MediaQuery.withNoTextScaling(
          child: DefaultTextStyle(
            key: KitSplash.stageKey,
            style: SplashFonts.sans(size: 14, color: _a.ink, height: 1.45),
            child: SplashName(
              app: _a.brand,
              design: _sample.brand,
              appTagline: _a.tagline,
              designTagline: _sample.tagline,
              child: SizedBox(width: w / k, height: h / k, child: widget.def.build(_ctx)),
            ),
          ),
        );
        if (k != 1) design = FittedBox(fit: BoxFit.contain, alignment: Alignment.center, child: design);
        return ClipRect(child: SizedBox(width: w, height: h, child: design));
      }),
    );
    final cueO = _cueC.value;
    return Semantics(
      container: true,
      label: _a.brand,
      child: scope.wrap(
        Part(
          '__splash',
          child: Stack(fit: StackFit.expand, children: [
            Part('__bg', child: ColoredBox(key: KitSplash.backgroundKey, color: _a.bg)),
            ExcludeSemantics(child: stage),
            if (cueO > 0)
              Positioned(
                left: 0,
                right: 0,
                bottom: 120,
                child: Center(
                  child: Part(
                    '__cue',
                    child: Opacity(
                      opacity: Ease.out.transform(cueO),
                      child: Semantics(liveRegion: true, label: _a.loading, child: _Cue(ink: _a.ink, ms: _loopMs)),
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Several timelines on their own clocks, applied in order (intro → wait →
/// exit), each overriding the properties it animates.
class _LayeredScope {
  _LayeredScope({required this.layers});
  final List<(Timeline, double)> layers;

  Widget wrap(Widget child) {
    final first = layers.first;
    return TimelineScope(
      timeline: first.$1,
      ms: first.$2,
      layers: layers.skip(1).toList(),
      child: child,
    );
  }
}

/// The quiet progress line: an 18 px segment gliding across a 56 × 3 track.
class _Cue extends StatelessWidget {
  const _Cue({required this.ink, required this.ms});
  final Color ink;
  final double ms;

  @override
  Widget build(BuildContext context) {
    final p = (ms % 1200) / 1200;
    return SizedBox(
      key: KitSplash.cueKey,
      width: 56,
      height: 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: Stack(children: [
          Positioned.fill(child: ColoredBox(color: cmix(ink, .18, transparent))),
          Positioned(
            left: -18 + 74 * p,
            top: 0,
            bottom: 0,
            width: 18,
            child: DecoratedBox(decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(3))),
          ),
        ]),
      ),
    );
  }
}
