import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fonts.dart';
import 'hero.dart';
import 'icons.dart';
import 'keypad.dart';
import 'look.dart';
import 'min_column.dart';
import 'motion.dart';
import 'screens.dart';
import 'std.dart';

/// The phone screen of one design (engine.js `run` → `.au`): the page, the
/// stage and its hero (scene layouts), the scrolling screen with its blocks,
/// the top bar with Back, the keyboard (presentation) and the grain. Screen
/// changes play the HTML's motion: the old screen leaves in 140 ms, the new
/// one's blocks rise in 40 ms apart (stage layouts: the words rise out of
/// their line, the sheet springs up on the first screen); Reduce Motion fades.
class AuthView extends StatefulWidget {
  const AuthView({super.key, required this.controller});
  final AuthController controller;
  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> with TickerProviderStateMixin {
  AuthController get c => widget.controller;
  late final Ticker _enterTicker = createTicker(_onEnter);
  final ValueNotifier<double> _enterMs = ValueNotifier(1e9);
  final ScrollController _scroll = ScrollController();
  late int _serial = c.serial;
  Widget? _leaving; // the old screen while it leaves
  int _leavingDir = 1;
  final ValueNotifier<double> _leaveMs = ValueNotifier(0);
  late final Ticker _leaveTicker = createTicker(_onLeave);
  bool _first = true;
  static ui.Image? _grain;

  @override
  void initState() {
    super.initState();
    c.addListener(_changed);
    _startEnter();
    _loadGrain();
  }

  Future<void> _loadGrain() async {
    if (_grain != null || c.design.family == 'clean') return;
    try {
      final data = await rootBundle.load(
        'packages/${AuFonts.package}/assets/img/grain.png',
      );
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      _grain = (await codec.getNextFrame()).image;
      if (mounted) setState(() {});
    } catch (_) {}
  }

  void _startEnter() {
    if (c.still) {
      _enterMs.value = 1e9;
      return;
    }
    _enterMs.value = 0;
    _enterTicker
      ..stop()
      ..start();
  }

  void _onEnter(Duration d) {
    _enterMs.value = d.inMicroseconds / 1000;
    if (_enterMs.value > 900) _enterTicker.stop();
  }

  void _onLeave(Duration d) {
    _leaveMs.value = d.inMicroseconds / 1000;
    if (_leaveMs.value >= 140) {
      _leaveTicker.stop();
      setState(() => _leaving = null);
      _startEnter();
    }
  }

  Widget? _lastScreen;

  void _changed() {
    if (c.serial != _serial) {
      _serial = c.serial;
      _first = false;
      if (_scroll.hasClients) _scroll.jumpTo(0);
      if (!c.calmMotion && _lastScreen != null) {
        _leaving = _lastScreen;
        _leavingDir = c.dir;
        _leaveMs.value = 0;
        _leaveTicker
          ..stop()
          ..start();
      } else {
        _leaving = null;
        _startEnter();
      }
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(AuthView o) {
    super.didUpdateWidget(o);
    if (o.controller != c) {
      o.controller.removeListener(_changed);
      c.addListener(_changed);
    }
  }

  @override
  void dispose() {
    c.removeListener(_changed);
    _enterTicker.dispose();
    _leaveTicker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ---- the stage's height (auth.css + scenes.css rules, by specificity then order)
  double _stageH() {
    final ax = c.ax,
        s = c.screen,
        small = c.opts.small,
        kb = c.kb,
        alert = c.alert != null,
        errors = c.hasErrors;
    final rules = <(bool, int, double)>[
      (true, 20, 372),
      (s == 'signup' || alert, 30, 292),
      (s == 'signup' && errors, 40, 212),
      (s == 'inbox' || s == 'done', 30, 440),
      (small, 30, 236),
      (kb, 30, 226),
      (kb && small, 40, 150),
    ];
    if (ax.stage == 'card') {
      rules.addAll([
        (true, 30, 248),
        (s == 'welcome' || s == 'done', 40, 360),
        (s == 'signup' || alert, 40, 214),
        (s == 'signup' && errors, 50, 176),
        (small, 40, 196),
        (kb, 40, 170),
        (kb && small, 50, 132),
      ]);
    }
    if (ax.stage == 'float') {
      rules.addAll([
        (true, 30, 196),
        (s == 'welcome' || s == 'done', 40, 430),
        (s == 'signup' || alert, 40, 164),
        (s == 'signup' && errors, 50, 130),
        (small, 40, 160),
        (small && (s == 'welcome' || s == 'done'), 50, 300),
        (kb, 40, 128),
        (kb && small, 50, 104),
      ]);
    }
    // scenePhone's entry is the number: in card and float it keeps a welcome-sized picture
    if (c.design.family == 'scenePhone' && s == 'phone') {
      rules.addAll([
        (ax.stage == 'card', 50, 330),
        (ax.stage == 'float', 50, 340),
        (kb, 50, 170),
        (small, 50, 200),
      ]);
    }
    rules.addAll(c.fam.layout?.stageRules(c) ?? const []);
    // finish.css: the big picture gives the shared ending room on the done screen (!important)
    if (s == 'done' && c.fam.finish) {
      rules.addAll([(true, 1000, 300), (small, 1010, 200)]);
    }
    var best = 0, v = 372.0;
    for (final (on, spec, h) in rules) {
      if (on && spec >= best) {
        best = spec;
        v = h;
      }
    }
    return v;
  }

  @override
  Widget build(BuildContext context) {
    final l = AuLook(c);
    final k = c.colors;
    final rtl = c.opts.rtl;
    final staged = c.fam.stage;
    final kbH = c.kb ? (c.opts.small ? 252.0 : 336.0) : 0.0;
    final screen = _buildScreen(l);
    _lastScreen = screen;
    final shown = _leaving ?? screen;
    final page = _pageBackground(l);
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: MediaQuery.withNoTextScaling(
        child: DefaultTextStyle(
          style: l.text(16 * l.s),
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                page,
                Positioned(
                  left: 0,
                  right: 0,
                  // staged and banded screens start under the status bar (the colour fills it)
                  top: staged || c.fam.band ? 0 : l.status + AuLook.top,
                  bottom: math.max(l.home, kbH),
                  child: _withFoot(
                    l,
                    LayoutBuilder(
                      builder: (context, box) {
                        final vh = box.maxHeight;
                        Widget content;
                        if (staged) {
                          final stageH = _stageH();
                          final ov =
                              c.fam.layout?.sheetOverlap(c) ??
                              (c.ax.stage == 'sheet' ? 30.0 : 0.0);
                          content = AuTween(
                            target: stageH,
                            duration: c.calmMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 420),
                            builder: (context, sh, _) => Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  top: 0,
                                  height: sh,
                                  child:
                                      c.fam.layout?.stage(
                                        c,
                                        l,
                                        sh,
                                        _enterMs,
                                        _first,
                                      ) ??
                                      _stage(l, sh),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: sh - ov),
                                  child: _sheet(l, shown, vh - sh + ov),
                                ),
                              ],
                            ),
                          );
                        } else {
                          content = _plain(l, shown, vh);
                        }
                        return ScrollConfiguration(
                          behavior: const _NoBars(),
                          child: SingleChildScrollView(
                            controller: _scroll,
                            physics: const ClampingScrollPhysics(),
                            child: content,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: l.status,
                  height: AuLook.top,
                  child: _topbar(l),
                ),
                if (kbH > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: kbH,
                    child: _keyboard(k),
                  ),
                if (c.design.family != 'clean' && _grain != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _GrainPainter(
                          _grain!,
                          c.fam.layout?.grain(c) ??
                              (c.design.stageTone == 'deep' ? .16 : .1),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 0,
                  top: 0,
                  width: 1,
                  height: 1,
                  child: Semantics(
                    liveRegion: true,
                    label: c.said,
                    child: const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _pageBackground(AuLook l) {
    final own = c.fam.layout?.page(c, l);
    if (own != null) return own;
    final k = c.colors;
    if (c.design.family == 'clean' && c.design.look == 'wash') {
      // radial-gradient(120% 40% at 50% -6%, var(--au-wash), #fff 70%)
      return AuRadial(
        colors: [
          hexColor(c.design.palette['wash'] ?? '#eef4ff'),
          const Color(0xFFFFFFFF),
        ],
        stops: const [0, .7],
        at: const Offset(.5, -.06),
        size: const Size(1.2, .4),
      );
    }
    if (c.fam.ownKeys && c.design.stageTone == 'deep') {
      return AuKeypadPage(c: c);
    }
    return ColoredBox(
      color: c.design.family == 'clean' ? const Color(0xFFFFFFFF) : k.bg,
    );
  }

  /// The screen's blocks, in their entrance (a new [AuEntrance] per screen).
  Widget _buildScreen(AuLook l) {
    final builder =
        (c.fam.layout?.screens ?? kAuScreens[c.design.family]!)[c.screen];
    if (builder == null) {
      throw StateError(
        'auth_kit: ${c.design.family} has no ${c.screen} screen',
      );
    }
    final build = AuBuild(c, l);
    final all = builder(build).whereType<AuBlock>().toList();
    // the pinned foot (engine.js `c.pinned`): its blocks sit over the home bar, under the scroll
    _pinned = [for (final b in all.where((x) => x.pinned)) b.w];
    final blocks = all.where((x) => !x.pinned).toList();
    // the shared ending (engine.js `finish()`): every family that asks for it, on its done screen
    if (c.screen == 'done' && c.fam.finish) blocks.addAll(build.finish(blocks));
    var i = 0;
    Widget one(AuBlock b) => b.kids != null
        ? b.wrap!([for (final k in b.kids!) one(k)])
        : b.enter
        ? AuEnter(i: i++, child: b.w)
        : b.w;
    final kids = <Widget>[
      for (final b in blocks)
        if (b.grow) AuGrowSlot(min: b.minGrow) else one(b),
    ];
    return KeyedSubtree(
      key: ValueKey(c.serial),
      child: AuEntrance(
        t: _enterMs,
        first: c.history.isEmpty,
        dir: c.dir,
        rtl: c.opts.rtl,
        reduced: c.reduced,
        stage: c.fam.stage,
        child: _ScreenBlocks(kids: kids),
      ),
    );
  }

  List<Widget> _pinned = const [];

  /// The scroll and, under it, the pinned foot (`.au-pin`: the page colour; keypad 8 / 6 padding).
  Widget _withFoot(AuLook l, Widget scroll) {
    if (_pinned.isEmpty) return scroll;
    final keys = c.fam.ownKeys;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: scroll),
        ColoredBox(
          color: c.colors.bg,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              l.gutter,
              keys ? 8 : 12,
              l.gutter,
              keys ? 6 : 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: _pinned,
            ),
          ),
        ),
      ],
    );
  }

  /// A plain page (no stage): the column under the top bar.
  Widget _plain(AuLook l, Widget screen, double vh) {
    final pad =
        c.fam.layout?.plainPad(c, l) ??
        EdgeInsets.fromLTRB(
          l.gutter,
          c.fam.band ? 0.0 : 4.0,
          l.gutter,
          l.screenBottom,
        );
    final top = pad.top, bottom = pad.bottom;
    return Padding(
      padding: pad,
      child: _leaveWrap(_MinHeight(min: vh - top - bottom, child: screen)),
    );
  }

  /// The sheet over the stage (`.au[data-staged] .au-screen`).
  Widget _sheet(AuLook l, Widget screen, double minH) {
    final lay = c.fam.layout, pad = lay?.sheetPad(c, l);
    if (pad != null) {
      final inner = Padding(
        padding: pad,
        child: _MinHeight(min: minH - pad.vertical, child: screen),
      );
      return _leaveWrap(_sheetRise(lay!.sheetBox(c, l, inner) ?? inner));
    }
    final k = c.colors;
    final look = c.ax.stage;
    final top = look == 'card'
        ? 20.0
        : look == 'float'
        ? 6.0
        : 28.0;
    final inner = Padding(
      padding: EdgeInsets.fromLTRB(l.gutter, top, l.gutter, 12),
      child: _MinHeight(min: minH - top - 12, child: screen),
    );
    final deep = l.deepStage;
    if (deep) {
      // one lit scene: the sheet has no edge; the light carries on across it, fading in over 64 px
      Widget glow = inner;
      if (c.screen != 'done') {
        glow = CustomPaint(
          painter: _DeepSheetGlow(l.glowCore, l.glowFall),
          child: inner,
        );
      }
      return _leaveWrap(_sheetRise(glow));
    }
    Widget sheet = look == 'sheet'
        ? AuBox(
            radius: const BorderRadius.vertical(top: Radius.circular(30)),
            color: k.bg,
            shadows: [
              cssShadow(0, -1, 0, const Color(0x0A101018)),
              cssShadow(0, -20, 40, const Color(0x38101018), spread: -26),
            ],
            child: inner,
          )
        : look == 'card'
        ? ColoredBox(color: k.bg, child: inner)
        : inner;
    return _leaveWrap(_sheetRise(sheet));
  }

  /// The first screen's sheet rises on a spring (Splash spring(300, .92), ≤ 460 ms).
  /// The wrapper is always there (at rest after the first screen), so the sheet's tree keeps its
  /// shape and its blocks their state.
  Widget _sheetRise(Widget sheet) => ValueListenableBuilder<double>(
    valueListenable: _enterMs,
    child: sheet,
    builder: (context, ms, child) {
      final p = !c.calmMotion && _first && _leaving == null
          ? _sheetSpring.transform(
              auClamp(
                ms / math.min(460, _sheetSpring.duration.inMilliseconds),
                0,
                1,
              ),
            )
          : 1.0;
      return Transform.translate(offset: Offset(0, 56 * (1 - p)), child: child);
    },
  );

  static final AuSpringCurve _sheetSpring = AuSpringCurve(300, .92);

  /// The leaving screen fades and slides 16 px the way the flow goes (140 ms, ease-in).
  /// Always the same wrapper (at rest when nothing leaves), so the tree keeps its shape.
  Widget _leaveWrap(Widget w) {
    final s = c.opts.rtl ? -1 : 1;
    return ValueListenableBuilder<double>(
      valueListenable: _leaveMs,
      child: w,
      builder: (context, ms, child) {
        final p = _leaving == null
            ? 0.0
            : kAuExitEase.transform(auClamp(ms / 140, 0, 1));
        return Opacity(
          opacity: 1 - p,
          child: Transform.translate(
            offset: Offset(-16 * _leavingDir * s * p, 0),
            child: child,
          ),
        );
      },
    );
  }

  /// The stage: the brand's soft light, the wordmark, and the hero.
  Widget _stage(AuLook l, double h) {
    final k = c.colors, ax = c.ax;
    final look = ax.stage;
    final back = c.showBack;
    final status = l.status;
    final deep = l.deepStage;
    final Widget bg;
    if (deep && look == 'float') {
      // float on a deep page: only the light under the scene (scenes.css)
      bg = Positioned.fill(
        child: AuRadial(
          colors: [cmix(k.glow, .22, kTransparent), kTransparent],
          stops: const [0, .72],
          at: const Offset(.5, .6),
          size: const Size(.46, .38),
        ),
      );
    } else if (deep && look == 'card') {
      // the night stage (auth.css wins over scenes.css's `none`) and a glass card frame of the light
      bg = Positioned.fill(
        child: Stack(
          children: [
            Positioned.fill(child: _deepStage(l)),
            Positioned(
              left: l.gutter,
              right: l.gutter,
              top: status + 6,
              bottom: 4,
              // the frame is the stage's ::before: an alert dims it to .55, offline takes it away (auth.css)
              child: AuTween(
                target: c.alert == 'offline'
                    ? 0
                    : c.alert != null
                    ? .55
                    : 1,
                duration: c.calmMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                builder: (context, o, child) =>
                    o >= 1 ? child! : Opacity(opacity: o, child: child),
                child: AuBox(
                  clip: true,
                  insetsOver: true,
                  radius: BorderRadius.circular(28),
                  insets: const [
                    AuInset(Color.fromRGBO(255, 255, 255, .12), dy: 1),
                    AuInset(Color.fromRGBO(255, 255, 255, .08), spread: 1),
                  ],
                  child: AuRadial(
                    colors: [cmix(k.glow, .22, k.bg), cmix(k.glow, .06, k.bg)],
                    stops: const [0, .75],
                    at: const Offset(.5, .62),
                    size: const Size(.8, .7),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else if (deep) {
      bg = Positioned.fill(child: _deepStage(l));
    } else if (look == 'card') {
      bg = Positioned(
        left: l.gutter,
        right: l.gutter,
        top: status + 6,
        bottom: 4,
        child: AuBox(
          clip: true,
          insetsOver: true,
          radius: BorderRadius.circular(28),
          // inset 0 0 0 1px ink 7 %, inset 0 1px 0 white .5: the ring is drawn last (on top)
          insets: [
            const AuInset(Color(0x80FFFFFF), dy: 1),
            AuInset(cmix(k.ink, .07, kTransparent), spread: 1),
          ],
          child: AuRadial(
            colors: [cmix(k.accent, .2, k.bg), cmix(k.accent, .08, k.bg)],
            stops: const [0, .7],
            at: const Offset(.5, .62),
            size: const Size(.8, .7),
          ),
        ),
      );
    } else if (look == 'float') {
      bg = Positioned.fill(
        child: AuRadial(
          colors: [cmix(k.accent, .16, kTransparent), kTransparent],
          stops: const [0, .72],
          at: const Offset(.5, .6),
          size: const Size(.46, .38),
        ),
      );
    } else {
      bg = Positioned.fill(
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [cmix(k.accent, .05, k.bg), k.bg],
                ),
              ),
            ),
            AuRadial(
              colors: [
                cmix(k.accent, .15, k.bg),
                cmix(k.accent, .06, k.bg),
                kTransparent,
              ],
              stops: const [0, .55, 1],
              at: const Offset(.52, .66),
              size: const Size(.7, .58),
            ),
          ],
        ),
      );
    }
    final brandHidden =
        c.kb ||
        (look == 'card' && back) ||
        (look == 'float' && c.screen != 'welcome' && c.screen != 'done');
    final brand = Positioned(
      left: 0,
      right: 0,
      top: status + (look == 'card' ? 20 : 10),
      height: 24,
      child: AuTween(
        target: brandHidden ? 0 : 1,
        duration: c.calmMotion ? Duration.zero : kAuQuick,
        builder: (context, v, child) => Opacity(opacity: v, child: child),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: back ? 0 : l.gutter + (look == 'card' ? 18 : 0),
          ),
          // a larger text size overflows the 24 px line (line-height 1), as in the HTML
          child: OverflowBox(
            maxHeight: double.infinity,
            child: Row(
              mainAxisAlignment: back
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                AuMark(
                  mark: c.app.mark,
                  color: deep ? const Color(0xFFFFFFFF) : k.accent,
                  size: 24,
                  letter: c.app.brand.isEmpty
                      ? 'S'
                      : c.app.brand[0].toUpperCase(),
                  font: AuFonts.display(l.titleType, size: 30, weight: 700),
                ),
                const SizedBox(width: 8),
                Flexible(
                  // a deep stage's wordmark is a set mark: letter-spaced capitals in white
                  child: Text(
                    deep ? c.app.brand.toUpperCase() : c.app.brand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuFonts.display(
                      c.ax.type,
                      size: (deep ? 13 : 16) * l.s,
                      weight: deep ? 700 : 650,
                      color: deep ? const Color(0xFFFFFFFF) : k.ink,
                      height: 1,
                      ls: deep ? .2 : -.01,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final motif = kAuMotifs[c.design.motif];
    // card: its hero keeps its place in the frame with the keyboard too (scenes.css wins over `[data-kb]`)
    final heroTop = look == 'card'
        ? status + 30
        : c.kb
        ? status + 2
        : status + AuLook.top - 6;
    final heroBottom = look == 'card'
        ? 14.0
        : look == 'float'
        ? 6.0
        : 34.0;
    final focusing =
        !c.reduced && !c.still && c.fields.values.any((f) => f.focus.hasFocus);
    Widget hero = motif == null
        ? const SizedBox.shrink()
        : AuHeroView(c: c, hero: motif);
    // a focused field tips the hero back a little (perspective 900, rotateX 8°, scale .98; 700 ms)
    hero = AuTween(
      target: focusing ? 1 : 0,
      duration: c.calmMotion
          ? Duration.zero
          : const Duration(milliseconds: 700),
      child: hero,
      // one shape at rest and tipped, so the hero keeps its state when a field takes focus
      builder: (context, v, child) => Transform(
        alignment: const Alignment(0, .4),
        transform: v == 0
            ? Matrix4.identity()
            : (Matrix4.identity()
                ..setEntry(3, 2, -1 / 900)
                ..rotateX(8 * v * math.pi / 180)
                ..scaleByDouble(1 - .02 * v, 1 - .02 * v, 1, 1)),
        child: child,
      ),
    );
    // the first screen: the hero fades and settles in (scale .94, 10 px, 480 ms); the wrapper
    // stays after it (at rest) so the hero keeps its state past the entrance and the first step
    {
      hero = ValueListenableBuilder<double>(
        valueListenable: _enterMs,
        child: hero,
        builder: (context, ms, child) {
          final p = !c.calmMotion && _first
              ? kAuEase.transform(auClamp(ms / 480, 0, 1))
              : 1.0;
          return Opacity(
            opacity: p,
            child: Transform.translate(
              offset: Offset(0, 10 * (1 - p)),
              child: Transform.scale(scale: .94 + .06 * p, child: child),
            ),
          );
        },
      );
    }
    final offline = c.heroErr == 'offline';
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          bg,
          brand,
          Positioned(
            left: look == 'card' ? l.gutter : 0,
            right: look == 'card' ? l.gutter : 0,
            top: heroTop,
            bottom: heroBottom,
            child: AuTween(
              target: offline ? 1 : 0,
              duration: c.calmMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 300),
              child: hero,
              // offline everywhere: the hero waits, greyed (saturate .3, opacity .75)
              builder: (context, v, child) => v == 0
                  ? child!
                  : Opacity(
                      opacity: 1 - .25 * v,
                      child: ColorFiltered(
                        colorFilter: _saturate(1 - .7 * v),
                        child: child,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// A deep stage (auth.css, flagship pass 3): the night, a pool of light on the floor that ends
  /// inside the stage, and the light around the hero.
  Widget _deepStage(AuLook l) {
    final k = c.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: k.deep),
        AuRadial(
          colors: [
            cmix(l.glowCore, .22, kTransparent),
            cmix(l.glowFall, .08, kTransparent),
            kTransparent,
          ],
          stops: const [0, .5, .74],
          at: const Offset(.48, .46),
          size: const Size(.56, .40),
        ),
        AuRadial(
          colors: [
            cmix(k.glow, .7, kTransparent),
            cmix(l.glowFall, .22, kTransparent),
            kTransparent,
          ],
          stops: const [0, .46, .74],
          at: const Offset(.47, .80),
          size: const Size(.40, .17),
        ),
      ],
    );
  }

  static ColorFilter _saturate(double s) {
    const lr = .2126, lg = .7152, lb = .0722;
    return ColorFilter.matrix([
      lr + (1 - lr) * s, lg - lg * s, lb - lb * s, 0, 0, //
      lr - lr * s, lg + (1 - lg) * s, lb - lb * s, 0, 0,
      lr - lr * s, lg - lg * s, lb + (1 - lb) * s, 0, 0,
      0, 0, 0, 1, 0,
    ]);
  }

  /// The top bar under the status bar: Back on every screen after the entry.
  Widget _topbar(AuLook l) {
    final own = c.fam.layout?.topbar(c, l);
    if (own != null) return own;
    if (!c.showBack) return const SizedBox.shrink();
    final rtl = c.opts.rtl;
    final clean = c.design.family == 'clean';
    final btn = Semantics(
      button: true,
      label: 'Back',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: c.back,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.diagonal3Values(rtl ? -1 : 1, 1, 1),
              child: AuIcon(
                [(AuIcons.back.first.$1, clean ? 2.2 : 2, 1, false)],
                color: clean
                    ? const Color(0xFF0F1115)
                    : c.fam.stage && c.design.stageTone == 'deep'
                    ? const Color(0xFFFFFFFF)
                    // the card's band: Back reads on the colour (sign in, sign up, forgot)
                    : c.fam.band &&
                          const [
                            'signin',
                            'signup',
                            'forgot',
                          ].contains(c.screen)
                    ? c.colors.onBand
                    : c.colors.ink,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsetsDirectional.only(start: clean ? 0 : 8),
      child: Align(alignment: AlignmentDirectional.centerStart, child: btn),
    );
  }

  /// The system keyboard (presentation only, as the HTML's `.au-kbd`).
  Widget _keyboard(dynamic k) {
    final deep = c.design.stageTone == 'deep';
    final keyBg = deep ? const Color(0xFF6B6D74) : const Color(0xFFFFFFFF),
        wide = deep ? const Color(0xFF46484F) : const Color(0xFFABB0BA);
    final ink = deep ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
    Widget key(String t, {double w = 32, Color? bg}) => Container(
      width: w,
      height: 42,
      decoration: BoxDecoration(
        color: bg ?? keyBg,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          BoxShadow(
            color: deep ? const Color(0xFF111111) : const Color(0xFF898A8D),
            offset: const Offset(0, 1),
          ),
        ],
      ),
      alignment: Alignment.center,
      // ⇧ and ⌫ are not in the kit's Inter: drawn
      child: t == '⇧'
          ? AuIcon(
              const [('M12 4 4 12h4.5v7h7v-7H20z', 1.6, 1, false)],
              color: ink,
              size: 22,
            )
          : t == '⌫'
          ? AuIcon(
              const [
                ('M9 6h11v12H9l-6-6z', 1.6, 1, false),
                ('M12 9.5l5 5m0-5-5 5', 1.6, 1, false),
              ],
              color: ink,
              size: 22,
            )
          : Text(t, style: AuFonts.text(size: 22, color: ink, height: 1)),
    );
    Widget row(List<Widget> ks) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (i, x) in ks.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          x,
        ],
      ],
    );
    return IgnorePointer(
      child: Container(
        color: deep ? const Color(0xFF2B2D33) : const Color(0xFFD1D4DB),
        padding: const EdgeInsets.fromLTRB(3, 8, 3, 0),
        alignment: Alignment.topCenter,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxWidth: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row([for (final ch in 'qwertyuiop'.split('')) key(ch)]),
              const SizedBox(height: 11),
              row([for (final ch in 'asdfghjkl'.split('')) key(ch)]),
              const SizedBox(height: 11),
              row([
                key('⇧', w: 42, bg: wide),
                for (final ch in 'zxcvbnm'.split('')) key(ch),
                key('⌫', w: 42, bg: wide),
              ]),
              const SizedBox(height: 11),
              row([
                key('123', w: 42, bg: wide),
                key('space', w: 180),
                key('return', w: 88, bg: wide),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// The screen's blocks in an [AuMinColumn] (given its minimum by [_MinHeight]).
class _ScreenBlocks extends StatelessWidget {
  const _ScreenBlocks({required this.kids});
  final List<Widget> kids;
  @override
  Widget build(BuildContext context) =>
      AuMinColumn(minHeight: _MinHeight.of(context), children: kids);
}

/// The screen's minimum height for a layout's own sheet (AuLayout.sheet): `.au-screen { min-height }`.
typedef AuMinHeight = _MinHeight;

class _MinHeight extends InheritedWidget {
  const _MinHeight({required this.min, required super.child});
  final double min;
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MinHeight>()?.min ?? 0;
  @override
  bool updateShouldNotify(_MinHeight o) => o.min != min;
}

class _NoBars extends ScrollBehavior {
  const _NoBars();
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// craft.css's grain: a 160 px noise tile at [opacity], `mix-blend-mode: overlay`.
class _GrainPainter extends CustomPainter {
  _GrainPainter(this.img, this.opacity);
  final ui.Image img;
  final double opacity;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..shader = ImageShader(
        img,
        TileMode.repeated,
        TileMode.repeated,
        Matrix4.identity().storage,
      )
      ..blendMode = BlendMode.overlay
      ..color = Color.fromRGBO(0, 0, 0, opacity);
    canvas.drawRect(Offset.zero & size, p);
  }

  @override
  bool shouldRepaint(_GrainPainter o) => o.img != img || o.opacity != opacity;
}

/// A deep stage's sheet (`.au-screen::before`): the light's pool carries on across the top of the
/// sheet and a faint glass sheen, all faded in over its first 64 px (`mask-image`).
/// A deep stage's light carried across the screen, for a layout's own sheet (AuLayout.sheetBox).
typedef AuDeepSheetGlow = _DeepSheetGlow;

class _DeepSheetGlow extends CustomPainter {
  _DeepSheetGlow(this.core, this.fall);
  final Color core, fall;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final r = Offset.zero & size;
    canvas.saveLayer(r, Paint());
    // linear-gradient(180deg, white .04 60px, white .015 46%, white 0)
    final h = size.height;
    canvas.drawRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          const [
            Color.fromRGBO(255, 255, 255, .04),
            Color.fromRGBO(255, 255, 255, .04),
            Color.fromRGBO(255, 255, 255, .015),
            Color.fromRGBO(255, 255, 255, 0),
          ],
          [0, math.min(60 / h, .46), .46, 1],
        ),
    );
    // radial-gradient(95% 320px at 50% 30px, fall 7%, transparent)
    _radial(
      canvas,
      r,
      Offset(size.width * .5, 30),
      size.width * .95,
      320,
      [cmix(fall, .07, kTransparent), kTransparent],
      const [0, 1],
    );
    // radial-gradient(52% 150px at 48% 30px, core 20%, fall 6% 60%, transparent)
    _radial(
      canvas,
      r,
      Offset(size.width * .48, 30),
      size.width * .52,
      150,
      [
        cmix(core, .2, kTransparent),
        cmix(fall, .06, kTransparent),
        kTransparent,
      ],
      const [0, .6, 1],
    );
    // mask-image: linear-gradient(180deg, transparent 0, #000 64px)
    canvas.drawRect(
      r,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 64), const [
          Color(0x00000000),
          Color(0xFF000000),
        ]),
    );
    canvas.restore();
  }

  static void _radial(
    Canvas canvas,
    Rect r,
    Offset at,
    double rx,
    double ry,
    List<Color> colors,
    List<double> stops,
  ) {
    final (cs, st) = premulStops(colors, stops);
    final m = Matrix4.identity()
      ..translateByDouble(at.dx, at.dy, 0, 1)
      ..scaleByDouble(rx, ry, 1, 1);
    canvas.drawRect(
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          cs,
          st,
          TileMode.clamp,
          m.storage,
        ),
    );
  }

  @override
  bool shouldRepaint(_DeepSheetGlow o) => o.core != core || o.fall != fall;
}
