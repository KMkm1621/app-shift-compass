import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../heroes/stage_seq.dart';
import 'blocks.dart';
import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_h3parts.dart';
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';
import 'std.dart';

/// 3b / 3b+ / 3c. Stage and sheet with a 3D hero (engine.js `FAMILIES.stage`, `.stage2`,
/// `.stagePhone`; auth.css "Family: stage and sheet", "The craft flagship", "Flagship, deep"):
/// a pre-rendered 3D sequence on a stage of the brand's light, the form on a sheet rising over it.
/// The hero follows the sign-in (the lock clock, or the phone clock for the vault), shakes on an
/// error and, on stage2, flashes red and blooms in the brand light when you are in.
class StageLayout extends AuLayout {
  const StageLayout.stage() : kind = 'stage', seq = 'lock-key';
  const StageLayout.stage2() : kind = 'stage2', seq = 'lock-key-v2';
  const StageLayout.phone() : kind = 'stagePhone', seq = 'vault-dial';

  /// `stage` · `stage2` · `stagePhone`.
  final String kind;

  /// The family's sequence (`fam.hero`); a design may bring its own ([kAuDesignHero]).
  final String seq;

  bool get two => kind == 'stage2';

  @override
  Map<String, AuScreenBuilder> get screens => switch (kind) {
    'stage2' => kStage2Screens,
    'stagePhone' => kStagePhoneScreens,
    _ => kStageScreens,
  };

  @override
  double? heroTarget(AuthController c) =>
      kind == 'stagePhone' ? null : lockClock(c);

  @override
  void look(AuLook l) {
    l.finTop = 20; // the ending sits in the screen, not in a sheet (finish.css)
    if (!two) return;
    final s = l.c.screen, deep = l.deep;
    // auth.css: 40 px (signup, forgot: 34); deep: 44 on the welcome, 36 on the forms, 56 for the payoff
    l.titleWeight = 600;
    l.titleSize = 40;
    l.titleLh = 1.04;
    l.titleLs = -.022;
    if (s == 'signup' || s == 'forgot') l.titleSize = 34;
    if (deep) {
      l.titleSize = s == 'done'
          ? 56
          : s == 'welcome'
          ? 44
          : 36;
      l.titleLh = 1.02;
      l.titleLs = s == 'done' ? -.03 : -.026;
    }
    l.titleSize *= l.s;
    if (l.deep) {
      // the lock's light: gold at the core, falling off through amber
      l.glowCore = const Color(0xFFFFAE45);
      l.glowFall = const Color(0xFFFF8A2A);
    }
    if (s == 'welcome') {
      l.headBottom = 20;
      l.ctaTop = 12;
      l.switchTop = 8;
    }
  }

  @override
  List<(bool, int, double)> stageRules(AuthController c) {
    final s = c.screen,
        alert = c.alert != null,
        errors = c.hasErrors,
        kb = c.kb,
        small = c.opts.small,
        deep = c.design.stageTone == 'deep';
    if (kind == 'stagePhone') return [(deep && s == 'done', 40, 500)];
    if (!two) return const [];
    return [
      (true, 20, 516),
      (s == 'signin' || s == 'forgot' || s == 'verify', 30, 352),
      (s == 'signup' || alert, 30, 270),
      (s == 'signup' && errors, 40, 196),
      (s == 'inbox' || s == 'done', 30, 540),
      (kb, 30, 236),
      (small, 30, 300),
      (true, 20, 424),
      (s == 'inbox' || s == 'done', 30, 440),
      (kb, 30, 250),
      (deep && s == 'done', 40, 600),
      (deep, 30, 290),
      (deep && (s == 'welcome' || s == 'inbox'), 40, 424),
      (deep && s == 'done', 40, 600),
      (deep && s == 'done', 40, 640),
    ];
  }

  @override
  Widget? stage(
    AuthController c,
    AuLook l,
    double h,
    ValueListenable<double> enterMs,
    bool first,
  ) => AuSeqStage(
    c: c,
    look: l,
    h: h,
    kind: kind,
    seq: kAuDesignHero[c.design.id] ?? seq,
    enterMs: enterMs,
    first: first,
  );

  @override
  double? sheetOverlap(AuthController c) => two ? 32 : null;

  @override
  EdgeInsets? sheetPad(AuthController c, AuLook l) => two && !l.deepStage
      ? EdgeInsets.fromLTRB(l.gutter, 28, l.gutter, 12)
      : null;

  @override
  Widget? sheetBox(AuthController c, AuLook l, Widget inner) {
    // the flagship's sheet: tinted, layered shadows from one light; 32 px corners
    final k = c.colors;
    return AuBox(
      radius: const BorderRadius.vertical(top: Radius.circular(32)),
      color: k.bg,
      shadows: [
        cssShadow(0, -1, 0, cmix(k.glow, .1, kTransparent)),
        cssShadow(0, -8, 24, cmix(k.deep, .24, kTransparent), spread: -10),
        cssShadow(0, -24, 60, cmix(k.deep, .4, kTransparent), spread: -30),
      ],
      child: inner,
    );
  }

  @override
  Widget? topbar(AuthController c, AuLook l) {
    final deep = l.deepStage;
    final sw = kind == 'stagePhone'
        ? null
        : switch (c.screen) {
            'signin' => ('Create account', 'signup'),
            'signup' => ('Sign in', 'signin'),
            _ => null,
          };
    return Stack(
      fit: StackFit.expand,
      children: [
        VxTopbar(
          c: c,
          look: l,
          color: deep ? const Color(0xFFFFFFFF) : c.colors.ink,
        ),
        if (sw != null)
          PositionedDirectional(
            end: 4,
            top: 0,
            bottom: 0,
            child: Center(
              child: H3TopLink(
                look: l,
                label: sw.$1,
                deep: deep,
                onTap: () => c.link(sw.$2),
              ),
            ),
          ),
      ],
    );
  }
}

/// A design's own 3D sequence (`hero:` in variants/*.js).
const Map<String, String> kAuDesignHero = {'au-stage-vault': 'vault-dial-v2'};

/// engine.js `heroTarget` for a family without a clock (the lock): the key comes as the email is
/// typed, goes in, turns with the password; sign-up's four steps; the code carries it on.
double lockClock(AuthController c) {
  final v = c.vals, s = c.screen;
  if (c.busy) return .76;
  final email = ((v['email'] as String?) ?? '').trim();
  final ev = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(email);
  final eq = ev ? .38 : .3 * math.min(1, email.length / 14);
  switch (s) {
    case 'welcome':
      return 0;
    case 'signin':
      final n = ((v['password'] as String?) ?? '').length;
      return !ev
          ? eq
          : n > 0
          ? .42 + .28 * math.min(1, n / 8)
          : .4;
    case 'signup':
      final n = [
        ((v['name'] as String?) ?? '').trim().isNotEmpty,
        ev,
        ((v['newPassword'] as String?) ?? '').length >= 8,
        v['terms'] == true,
      ].where((x) => x).length;
      return [math.min(.12, eq), .2, .38, .56, .7][n];
    case 'forgot':
      return eq;
    case 'inbox':
      return .38;
    case 'verify':
      return .42 + .28 * (((v['code'] as String?) ?? '').length / 6);
  }
  return 0;
}

List<AuBlock?> _noArt(List<AuBlock?> l) =>
    l.where((x) => x != null && x.w is! AuArt).toList();

/// engine.js `FAMILIES.stage`.
final Map<String, AuScreenBuilder> kStageScreens = {
  'signin': (b) => [
    b.head(AuWords.signinTitle, AuWords.signinSub(b.brand)),
    b.alert(),
    b.form(),
    b.forgotRow(),
    b.cta(AuWords.signinCta),
    b.providers(),
  ],
  'signup': (b) => [
    b.head(AuWords.signupTitle, AuWords.signupSub(b.brand)),
    b.alert(),
    b.form(),
    if (b.c.ax.terms == 'box') b.terms(),
    b.signupCta(),
    b.providers(),
  ],
  'forgot': kStdScreens['forgot']!,
  'inbox': (b) => _noArt(kStdScreens['inbox']!(b)),
  'verify': kStdScreens['verify']!,
  'done': (b) => _noArt(kStdScreens['done']!(b)),
};

/// engine.js `FAMILIES.stage2`: the welcome, then the stage's screens without the providers
/// (Apple and Google are offered once, on the welcome).
final Map<String, AuScreenBuilder> kStage2Screens = {
  'welcome': (b) => [
    b.head(
      'Welcome to ${b.brand}',
      b.c.app.tagline ?? 'Sign in or create an account.',
    ),
    if (b.c.providers().isNotEmpty)
      AuBlock(
        AuProviders(
          c: b.c,
          look: b.look,
          divider: false,
          gap: 10,
          googleShadows: [
            cssShadow(0, 1, 2, cmix(b.c.colors.deep, .1, kTransparent)),
          ],
        ),
      ),
    AuBlock(
      Padding(
        padding: EdgeInsets.only(top: b.look.ctaTop),
        child: H3Ghost(
          look: b.look,
          label: 'Continue with email',
          onTap: () => b.c.link('signup'),
          tone: b.look.deepStage ? H3GhostTone.deep : H3GhostTone.stage2,
        ),
      ),
    ),
    b.switchRow('Have an account?', 'Sign in', 'signin'),
  ],
  'signin': (b) =>
      kStageScreens['signin']!(b).where((x) => x?.w is! AuProviders).toList(),
  'signup': (b) =>
      kStageScreens['signup']!(b).where((x) => x?.w is! AuProviders).toList(),
  'forgot': kStdScreens['forgot']!,
  'inbox': kStageScreens['inbox']!,
  'verify': kStdScreens['verify']!,
  'done': kStageScreens['done']!,
};

/// engine.js `FAMILIES.stagePhone`.
final Map<String, AuScreenBuilder> kStagePhoneScreens = {
  'phone': (b) => [
    b.head(AuWords.phoneTitle, AuWords.phoneSub),
    b.alert(),
    b.form(),
    b.phoneCta(),
    b.providers(),
  ],
  'verify': kStdScreens['verify']!,
  'done': (b) => _noArt(kStdScreens['done']!(b)),
};

/// The stage of a 3D hero (`.au-stage`): its light (light, stage2's brand light, or the deep
/// night with its floor pool), stage2's red light (`::before`) and bloom (`::after`, over the
/// hero), the brand, and the hero in its box (`.au-hero` → `.au-seq`).
class AuSeqStage extends StatefulWidget {
  const AuSeqStage({
    super.key,
    required this.c,
    required this.look,
    required this.h,
    required this.kind,
    required this.seq,
    required this.enterMs,
    required this.first,
  });
  final AuthController c;
  final AuLook look;
  final double h;
  final String kind, seq;
  final ValueListenable<double> enterMs;
  final bool first;

  @override
  State<AuSeqStage> createState() => _AuSeqStageState();
}

class _AuSeqStageState extends State<AuSeqStage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final Stopwatch _clock = Stopwatch()..start();
  late int _errTick = c.heroErrTick;
  double _errAt = -1;

  AuthController get c => widget.c;
  bool get calm => c.still || c.reduced;

  @override
  void initState() {
    super.initState();
    c.addListener(_changed);
    if (!calm) _ticker.start(); // the breathing loop
  }

  void _changed() {
    if (c.heroErrTick != _errTick) {
      _errTick = c.heroErrTick;
      if (!calm && c.heroErr != null && c.heroErr != 'offline') {
        _errAt = _clock.elapsedMicroseconds / 1e6;
      }
    }
  }

  void _tick(Duration _) => setState(() {});

  @override
  void dispose() {
    c.removeListener(_changed);
    _ticker.dispose();
    super.dispose();
  }

  /// The one-off answer's progress (0 → 1), or null when none runs.
  double? _err(double ms) {
    if (_errAt < 0) return null;
    final p = (_clock.elapsedMicroseconds / 1e6 - _errAt) * 1000 / ms;
    return p >= 1 ? null : p;
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = c.colors, s = c.screen, h = widget.h;
    final two = widget.kind == 'stage2';
    final deep = l.deepStage;
    final status = l.status;
    final t = calm ? 0.0 : _clock.elapsedMicroseconds / 1e6;
    final layers = <Widget>[];

    // ---- the light
    if (deep) {
      layers.add(Positioned.fill(child: h3DeepStage(l)));
    } else if (two) {
      layers.add(
        Positioned.fill(
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [cmix(k.glow, .1, k.bg), cmix(k.glow, .18, k.bg)],
                  ),
                ),
              ),
              AuRadial(
                colors: [cmix(k.glow, .3, kTransparent), kTransparent],
                stops: const [0, .72],
                at: const Offset(.56, .46),
                size: const Size(.7, .52),
              ),
              AuRadial(
                colors: [cmix(k.glow, .4, kTransparent), kTransparent],
                stops: const [0, .7],
                at: const Offset(.52, .86),
                size: const Size(.46, .26),
              ),
            ],
          ),
        ),
      );
    } else {
      layers.add(Positioned.fill(child: h3LightStage(l)));
    }

    // ---- stage2's red light (`::before`): kept at .55 on a deep stage while an alert shows; a
    // flash on every error (0 → 1 at 25 % → .55, 620 ms)
    if (two) {
      var o = deep && c.alert != null && c.alert != 'offline' ? .55 : 0.0;
      final e = _err(620);
      if (e != null) {
        final p = kAuEase.transform(e);
        o = p < .25 ? p / .25 : 1 - .45 * (p - .25) / .75;
      }
      if (o > 0) {
        layers.add(
          Positioned.fill(
            child: Opacity(
              opacity: o.clamp(0, 1),
              child: const Stack(
                fit: StackFit.expand,
                children: [
                  AuRadial(
                    colors: [Color.fromRGBO(255, 50, 80, .16), kTransparent],
                    stops: [0, .72],
                    at: Offset(.48, .46),
                    size: Size(.56, .4),
                  ),
                  AuRadial(
                    colors: [Color.fromRGBO(255, 64, 80, .75), kTransparent],
                    stops: [0, .72],
                    at: Offset(.47, .8),
                    size: Size(.4, .17),
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    // ---- the brand
    layers.add(
      VxStageBrand(
        c: c,
        look: l,
        color: deep ? const Color(0xFFFFFFFF) : k.ink,
        markColor: deep ? const Color(0xFFFFFFFF) : null,
        caps: deep,
        hidden: c.kb || (two && c.showBack),
      ),
    );

    // ---- the hero box
    var top = c.kb ? status + 2 : status + AuLook.top - 6, bottom = 34.0;
    if (two) {
      top = status + 36;
      bottom = 40;
      if (s == 'welcome') {
        top = status + 30;
        bottom = 36;
      }
      if (c.kb) {
        top = status + 2;
        bottom = 34;
      }
      if (c.kb && deep) {
        top = status + 6;
        bottom = 30;
      }
    }
    layers.add(
      Positioned(
        left: 0,
        right: 0,
        top: top,
        bottom: bottom,
        child: _heroBox(l, t, two, deep),
      ),
    );

    // ---- stage2's bloom (`::after`, over the hero): the brand light when you are in
    final bloom = c.heroTarget() >= .999;
    if (two && bloom) {
      final W = MediaQuery.sizeOf(context).width;
      final done = deep && s == 'done';
      final Rect r = done
          ? Rect.fromLTRB(-.4 * W, -.1 * h, 1.4 * W, 1.7 * h)
          : Rect.fromLTRB(-.2 * W, -.2 * h, 1.2 * W, 1.2 * h);
      layers.add(
        Positioned.fromRect(
          rect: r,
          child: IgnorePointer(
            child: Opacity(
              opacity: deep ? .7 : .55,
              child: done
                  ? AuRadial(
                      colors: [
                        cmix(l.glowCore, .85, const Color(0xFFFFFFFF)),
                        cmix(l.glowFall, .3, kTransparent),
                        kTransparent,
                      ],
                      stops: const [0, .46, .74],
                      at: const Offset(.5, .36),
                      size: const Size(.4, .32),
                    )
                  : AuRadial(
                      colors: [
                        cmix(k.glow, .8, const Color(0xFFFFFFFF)),
                        kTransparent,
                      ],
                      stops: const [0, .7],
                      at: const Offset(.5, .52),
                      size: const Size(.4, .36),
                    ),
            ),
          ),
        ),
      );
    }
    final stack = Stack(clipBehavior: Clip.none, children: layers);
    // the payoff's bloom is not clipped by the stage (it floods behind the words)
    return two && deep && s == 'done' ? stack : ClipRect(child: stack);
  }

  Widget _heroBox(AuLook l, double t, bool two, bool deep) {
    final alertKept =
        deep && (c.alert != null && c.alert != 'offline' || c.hasErrors);
    final offlineKept = deep && c.alert == 'offline';
    final flash = two ? _err(620) : null;
    Widget hero = AuSeqHero(
      c: c,
      name: widget.seq,
      maxWidth: two ? .86 : .92,
      shiftX: two && deep && c.screen == 'done' ? .09 : 0,
      decorate: (frame) => frame,
    );
    hero = _SeqLook(
      shadows: [
        if (alertKept) ...const [
          (1.0, Color.fromRGBO(255, 120, 130, .95)),
          (16.0, Color.fromRGBO(255, 50, 80, .5)),
        ],
        if (flash != null)
          (
            22 * _peak(kAuEase.transform(flash)),
            Color.fromRGBO(255, 70, 70, .75 * _peak(kAuEase.transform(flash))),
          ),
      ],
      dim: offlineKept,
      child: hero,
    );
    // the breathing loop (5.6 s, 5 px; never in stills, Reduce Motion or while a field has focus)
    final focusing = !calm && c.fields.values.any((f) => f.focus.hasFocus);
    if (!calm && !focusing) {
      final p = (t % 5.6) / 5.6;
      const io = Cubic(.42, 0, .58, 1);
      final y = p < .5 ? io.transform(p / .5) : 1 - io.transform((p - .5) / .5);
      hero = Transform.translate(offset: Offset(0, -5 * y), child: hero);
    }
    // the rattle: the box shakes and tips (440 ms, ease-out), about 50 % 70 %
    final r = _err(440);
    if (r != null) {
      final p = Curves.easeOut.transform(r);
      const xs = [0.0, -9.0, 7.0, -4.0, 2.0, 0.0];
      const rs = [0.0, -1.2, .9, 0.0, 0.0, 0.0];
      final f = p * 5, i = f.floor().clamp(0, 4), u = f - i;
      final x = xs[i] + (xs[i + 1] - xs[i]) * u;
      final a = rs[i] + (rs[i + 1] - rs[i]) * u;
      hero = Transform(
        alignment: const Alignment(0, .4),
        transform: Matrix4.translationValues(x, 0, 0)
          ..rotateZ(a * math.pi / 180),
        child: hero,
      );
    }
    return H3HeroBox(
      c: c,
      enterMs: widget.enterMs,
      first: widget.first,
      child: hero,
    );
  }

  static double _peak(double p) => p < .5 ? p / .5 : (1 - p) / .5;
}

/// The frame's CSS filters: `drop-shadow(0 0 r c)` chained (each shadows what is drawn so far),
/// and offline's `saturate(.4) brightness(.85)`.
class _SeqLook extends StatelessWidget {
  const _SeqLook({
    required this.shadows,
    required this.dim,
    required this.child,
  });
  final List<(double, Color)> shadows;
  final bool dim;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    Widget w = child;
    for (final (r, col) in shadows) {
      if (r <= 0 || col.a <= 0) continue;
      final inner = w;
      w = Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.compose(
              outer: ui.ImageFilter.blur(sigmaX: r / 2, sigmaY: r / 2),
              inner: ui.ColorFilter.mode(col, BlendMode.srcIn),
            ),
            child: inner,
          ),
          inner,
        ],
      );
    }
    if (dim) {
      w = ColorFiltered(colorFilter: h3SatBright(.4, .85), child: w);
    }
    return w;
  }
}
