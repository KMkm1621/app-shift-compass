import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../heroes/constellation.dart';
import '../heroes/constellation_points.g.dart';
import '../heroes/stage_seq.dart';
import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_h3parts.dart';
import 'fam_hooks.dart';
import 'fam_sheets.dart';
import 'fam_vecparts.dart';
import 'icons.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';
import 'svg.dart';
import 'view.dart';

/// C. Constellation (engine.js `FAMILIES.constellation`, auth.css "Family: constellation",
/// craft.css "Constellation"): the returning user. An account card ("Continue as Alex"), Face ID
/// with the kit's own glyph (scan → check), password and other accounts as fallbacks. Behind it,
/// particles in the brand colour gather into the app's logo and lock solid when you are in.
///   Continue ─▶ Face ID ──ok──▶ You're in   (Use password instead · Use another account)
class ConstellationLayout extends AuLayout {
  const ConstellationLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kConstellationScreens;

  @override
  List<AuFieldSpec>? fields(String screen) => screen == 'password'
      ? const [
          AuFieldSpec('email', 'username', label: 'Email'),
          AuFieldSpec('password', 'password'),
        ]
      : const [];

  @override
  bool? hasSubmit(String s) => s == 'continue' || s == 'password';

  @override
  void onRender(AuthController c, String name) {
    h3QuietEmail(c);
    if (name == 'faceid') {
      c.vals['faceScan'] = 'idle';
      c.vals['faceFail'] = false;
      // Face ID starts by itself (500 ms; Reduce Motion 100 ms)
      if (!c.still) {
        c.after(Duration(milliseconds: c.reduced ? 100 : 500), () {
          if (c.screen == 'faceid') c.submit();
        });
      }
    }
  }

  @override
  bool beforeSubmit(AuthController c) {
    if (c.screen == 'continue') {
      c.go('faceid'); // straight on: the account is known
      return true;
    }
    if (c.screen == 'faceid') c.vals['faceScan'] = 'scan';
    return false;
  }

  @override
  bool afterResult(AuthController c, String name, String result) {
    if (name != 'faceid') return false;
    if (result == AuResult.ok) {
      c.vals['faceScan'] = 'ok';
      c.heroDone = true;
      c.say('Signed in with Face ID.');
      c.notify();
      c.after(
        Duration(milliseconds: c.reduced ? 200 : 900),
        () => c.go('done'),
      );
      return true;
    }
    c.vals['faceScan'] = 'fail';
    c.vals['faceFail'] = true;
    c.react('face');
    c.say('Face not recognised. Try again, or use your password.');
    c.notify();
    return true;
  }

  @override
  bool setState(AuthController c, String state) {
    if (c.screen != 'faceid') return false;
    c.vals['faceScan'] = switch (state) {
      'success' => 'ok',
      'wrong' || 'fieldError' => 'fail',
      'busy' => 'scan',
      _ => 'idle',
    };
    return true;
  }

  @override
  double? heroTarget(AuthController c) {
    final s = c.screen;
    if (s == 'continue') return .35;
    if (s == 'choose') return .2;
    if (s == 'faceid') return c.busy ? .75 : .6;
    if (s == 'password') {
      final n = ((c.vals['password'] as String?) ?? '').length;
      return c.busy ? .8 : .5 + .25 * math.min(1, n / 8);
    }
    return 0;
  }

  @override
  void look(AuLook l) {
    l.finTop = 20;
    if (l.c.screen == 'faceid') l.switchTop = 8;
  }

  @override
  List<(bool, int, double)> stageRules(AuthController c) => [
    (true, 20, 300),
    (c.screen == 'faceid', 30, 260),
    (c.screen == 'done', 30, 380),
    (c.kb, 30, 180),
  ];

  @override
  Widget? stage(
    AuthController c,
    AuLook l,
    double h,
    ValueListenable<double> enterMs,
    bool first,
  ) => _ConstStage(c: c, look: l, enterMs: enterMs, first: first);

  @override
  double? sheetOverlap(AuthController c) => 0;

  @override
  EdgeInsets? sheetPad(AuthController c, AuLook l) =>
      EdgeInsets.fromLTRB(l.gutter, 0, l.gutter, 12);

  @override
  Widget? sheetBox(AuthController c, AuLook l, Widget inner) =>
      // a deep stage's light carries on across the (edgeless) screen, as on every staged layout
      l.deepStage && c.screen != 'done'
      ? CustomPaint(
          painter: AuDeepSheetGlow(l.glowCore, l.glowFall),
          child: inner,
        )
      : null;

  @override
  Widget? topbar(AuthController c, AuLook l) => VxTopbar(
    c: c,
    look: l,
    color: l.deepStage ? const Color(0xFFFFFFFF) : c.colors.ink,
  );
}

/// A returning user's account card (`.au-account`; big: 16 px padding, a 52 px avatar). On a deep
/// stage it is glass (craft.css).
class H3Account extends StatelessWidget {
  const H3Account({super.key, required this.look, this.big = false});
  final AuLook look;
  final bool big;
  @override
  Widget build(BuildContext context) {
    if (!look.deepStage) return VxAccount(look: look, big: big);
    final l = look, k = l.k, av = big ? 52.0 : 44.0;
    return Padding(
      padding: EdgeInsets.only(bottom: big ? 20 : 16),
      child: AuBox(
        radius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromRGBO(255, 255, 255, .09),
            Color.fromRGBO(255, 255, 255, .04),
          ],
        ),
        shadows: [
          cssShadow(
            0,
            14,
            30,
            const Color.fromRGBO(22, 8, 44, .7),
            spread: -16,
          ),
        ],
        insets: const [AuInset(Color.fromRGBO(255, 255, 255, .12), dy: 1)],
        child: Padding(
          padding: big
              ? const EdgeInsets.all(16)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: _AcctRow(
            look: l,
            av: av,
            ini: l.c.userInitials,
            name: l.c.userName,
            sub: l.c.userEmail,
            avBg: k.primary,
            avFg: k.onPrimary,
          ),
        ),
      ),
    );
  }
}

class _AcctRow extends StatelessWidget {
  const _AcctRow({
    required this.look,
    required this.av,
    required this.ini,
    required this.name,
    required this.sub,
    required this.avBg,
    required this.avFg,
    this.iniSize = 16,
    this.trail,
  });
  final AuLook look;
  final double av, iniSize;
  final String ini, name;
  final String? sub;
  final Color avBg, avFg;
  final Widget? trail;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    return Row(
      children: [
        Container(
          width: av,
          height: av,
          decoration: BoxDecoration(color: avBg, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(
            ini,
            style: l.text(iniSize * l.s, weight: 600, color: avFg, height: 1),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              CssText(name, l.text(16 * l.s, weight: 600, height: 1.375)),
              if (sub != null) ...[
                const SizedBox(height: 2),
                CssText(sub!, l.text(14 * l.s, color: k.muted, height: 1.375)),
              ],
            ],
          ),
        ),
        ?trail,
      ],
    );
  }
}

/// The account chooser (`.au-accounts`): you, you at work, and another account.
class _Chooser extends StatelessWidget {
  const _Chooser({required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    Widget row(
      String ini,
      String name,
      String? sub,
      VoidCallback go, {
      bool add = false,
    }) => Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: go,
        child: AuBox(
          radius: BorderRadius.circular(18),
          border: 1,
          borderColor: cmix(k.line, .6, k.bg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 66),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
              child: _AcctRow(
                look: l,
                av: 44,
                ini: ini,
                name: name,
                sub: sub,
                avBg: add ? k.well : k.primary,
                avFg: add ? k.ink : k.onPrimary,
                iniSize: add ? 22 : 16,
                trail: add
                    ? null
                    : Padding(
                        padding: const EdgeInsetsDirectional.only(start: 12),
                        child: RotatedBox(
                          quarterTurns: c.opts.rtl ? 1 : 3,
                          child: AuIcon(AuIcons.chev, color: k.muted, size: 20),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(c.userInitials, c.userName, c.userEmail, () => c.link('faceid')),
        const SizedBox(height: 10),
        // the kit's sample second account (an app lists only its own user)
        if (c.opts.samples) ...[
          row(
            'Aa',
            'Alex at work',
            'alex@studio.example',
            () => c.link('faceid'),
          ),
          const SizedBox(height: 10),
        ],
        row(
          '+',
          'Use another account',
          null,
          () => c.link('password'),
          add: true,
        ),
      ],
    );
  }
}

/// The Face ID glyph (`.au-faceid`, 96 px): corners, a face, a scan line while it looks, then a
/// drawn check in the success colour (or the error colour when it fails).
class _FaceId extends StatefulWidget {
  const _FaceId({required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  State<_FaceId> createState() => _FaceIdState();
}

class _FaceIdState extends State<_FaceId> with SingleTickerProviderStateMixin {
  late final Ticker _t = createTicker((_) => setState(() {}));
  final Stopwatch _clock = Stopwatch()..start();
  AuthController get c => widget.c;

  @override
  void initState() {
    super.initState();
    if (!c.calmMotion) _t.start();
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = l.k;
    final scan = (c.vals['faceScan'] as String?) ?? 'idle';
    final col = scan == 'ok'
        ? l.ok
        : scan == 'fail'
        ? k.error
        : k.accent;
    // au-scan: −30 → 30 px, 1.1 s, alternate (a still holds its start)
    var line = -30.0;
    if (!c.calmMotion) {
      final p = (_clock.elapsedMilliseconds / 1100) % 2;
      const io = Cubic(.45, 0, .55, 1);
      line = -30 + 60 * io.transform(p < 1 ? p : 2 - p);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 20),
      child: Center(
        child: AuTween(
          target: scan == 'ok' ? 1 : 0,
          duration: c.calmMotion
              ? Duration.zero
              : const Duration(milliseconds: 520),
          builder: (context, okP, _) => CustomPaint(
            size: const Size(96, 96),
            painter: _FacePainter(col: col, scan: scan, line: line, check: okP),
          ),
        ),
      ),
    );
  }
}

class _FacePainter extends CustomPainter {
  _FacePainter({
    required this.col,
    required this.scan,
    required this.line,
    required this.check,
  });
  final Color col;
  final String scan;
  final double line, check;
  @override
  void paint(Canvas canvas, Size size) {
    Paint st(double w) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    if (scan == 'scan') {
      canvas.translate(48, 48);
      canvas.scale(.92);
      canvas.translate(-48, -48);
    }
    canvas.drawPath(
      svgPath(
        'M8 30V18a10 10 0 0 1 10-10h12M66 8h12a10 10 0 0 1 10 10v12M88 66v12a10 10 0 0 1-10 10H66M30 88H18A10 10 0 0 1 8 78V66',
      ),
      st(5),
    );
    canvas.restore();
    if (scan != 'ok') {
      canvas.drawPath(
        svgPath('M34 34v7M62 34v7M48 36v18h-5M37 64q11 8 22 0'),
        st(5),
      );
    }
    if (check > 0) {
      canvas.drawPath(svgTrim(svgPath('M30 50l12 12 26-28'), check), st(6));
    }
    if (scan == 'scan') {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(14, 46 + line, 68, 4),
          const Radius.circular(2),
        ),
        Paint()..color = col.withValues(alpha: col.a * .8),
      );
    }
  }

  @override
  bool shouldRepaint(_FacePainter o) => true;
}

/// engine.js `FAMILIES.constellation`.
final Map<String, AuScreenBuilder> kConstellationScreens = {
  'continue': (b) => [
    b.head('Welcome back', 'Sign in to ${b.brand}.'),
    AuBlock(H3Account(look: b.look, big: true)),
    b.cta(b.c.userFirst.isEmpty ? 'Continue' : 'Continue as ${b.c.userFirst}'),
    b.switchRow('', 'Use another account', 'choose'),
  ],
  'faceid': (b) {
    final fail = b.c.vals['faceFail'] == true;
    return [
      AuBlock(_FaceId(c: b.c, look: b.look)),
      fail
          ? b.head('Face not recognised', 'Try again, or use your password.')
          : b.head('Look at your phone', 'Signing you in with Face ID.'),
      b.switchRow('', 'Use password instead', 'password'),
    ];
  },
  'password': (b) => [
    b.head('Enter your password', ''),
    AuBlock(H3Account(look: b.look)),
    b.alert(),
    h3Form(b),
    b.forgotRow(),
    b.cta(AuWords.signinCta),
  ],
  'choose': (b) => [
    b.head('Choose an account', ''),
    AuBlock(_Chooser(c: b.c, look: b.look)),
  ],
  'done': (b) => [
    b.head(
      b.c.greet('Welcome back'),
      "You're signed in to ${b.brand}.",
    ),
  ],
};

/// The constellation's stage: the night (or a soft accent pool) and the particles in the hero box
/// (`.au-hero`: status + 20 to the stage's foot; the 300 × 230 canvas fitted to its height).
class _ConstStage extends StatelessWidget {
  const _ConstStage({
    required this.c,
    required this.look,
    required this.enterMs,
    required this.first,
  });
  final AuthController c;
  final AuLook look;
  final ValueListenable<double> enterMs;
  final bool first;
  @override
  Widget build(BuildContext context) {
    final l = look, k = c.colors, deep = l.deepStage;
    final bg = deep
        ? Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: k.deep),
              AuRadial(
                colors: [cmix(k.glow, .07, kTransparent), kTransparent],
                stops: const [0, .8],
                at: const Offset(.5, .4),
                size: const Size(.9, .7),
              ),
              AuRadial(
                colors: [cmix(k.glow, .2, kTransparent), kTransparent],
                stops: const [0, .72],
                at: const Offset(.5, .56),
                size: const Size(.46, .42),
              ),
            ],
          )
        : AuRadial(
            colors: [cmix(k.accent, .08, k.bg), k.bg],
            stops: const [0, 1],
            at: const Offset(.5, .58),
            size: const Size(.6, .55),
          );
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(child: bg),
          VxStageBrand(
            c: c,
            look: l,
            color: deep ? const Color(0xFFFFFFFF) : k.ink,
            markColor: deep ? const Color(0xFFFFFFFF) : null,
            caps: deep,
            hidden: c.kb,
          ),
          Positioned(
            left: 0,
            right: 0,
            top: l.status + 20,
            bottom: 0,
            child: H3HeroBox(
              c: c,
              enterMs: enterMs,
              first: first,
              child: _ConstHero(c: c),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConstHero extends StatefulWidget {
  const _ConstHero({required this.c});
  final AuthController c;
  @override
  State<_ConstHero> createState() => _ConstHeroState();
}

class _ConstHeroState extends State<_ConstHero>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final ConstellationField f = ConstellationField();
  double q = 0, vq = 0, target = 0, t = 0, burst = 0;
  Duration? _last;
  late int _err = c.heroErrTick;
  AuthController get c => widget.c;
  bool get calm => c.still || c.reduced;

  static final Map<String, Future<List<(int, int)>>> _pts = {};

  @override
  void initState() {
    super.initState();
    target = c.heroTarget();
    q = calm ? target : 0;
    final letter = c.app.brand.isEmpty ? 'S' : c.app.brand[0].toUpperCase();
    final key = '${c.app.mark}/$letter';
    final known = kConstellationPoints[key];
    final fut = _pts[key] ??= known != null
        ? Future.value([for (final i in known) (i % 40 * 4, i ~/ 40 * 4)])
        : ConstellationField.sample(c.app.mark, letter);
    AuAssets.track(fut).then((pts) {
      f.target(pts);
      if (mounted) setState(() {});
    });
    c.addListener(_update);
    _update();
    if (!calm) _ticker.start();
  }

  void _update() {
    target = c.heroTarget();
    final e = c.heroErr;
    if (c.heroErrTick != _err) {
      _err = c.heroErrTick;
      if (!calm && e != null && e != 'offline') burst = 1;
    }
    if (calm) {
      q = target;
      vq = 0;
      // a still keeps the error's look: the points held apart and red
      burst = e != null && e != 'offline' ? .35 : 0;
    } else {
      q += ((target - q) * .4).clamp(-.03, .03);
    }
    if (mounted) setState(() {});
  }

  void _tick(Duration now) {
    final dt = math.min(
      .05,
      _last == null ? 0.0 : (now - _last!).inMicroseconds / 1e6,
    );
    _last = now;
    const k = 90.0;
    vq += (-k * (q - target) - 2 * math.sqrt(k) * vq) * dt;
    q += vq * dt;
    burst = math.max(0, burst - dt * 1.7);
    t += dt * (1 - q * .7) * (c.heroErr == 'offline' ? .15 : 1);
    setState(() {});
  }

  @override
  void dispose() {
    c.removeListener(_update);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final acc = c.app.s('accent') ?? '';
    double vivid(String x) {
      final m = RegExp(
        r'^#?([0-9a-f]{6})$',
        caseSensitive: false,
      ).firstMatch(x);
      if (m == null) return 0;
      final n = int.parse(m.group(1)!, radix: 16);
      final r = n >> 16 & 255, g = n >> 8 & 255, b = n & 255;
      return (math.max(r, math.max(g, b)) - math.min(r, math.min(g, b))) / 255;
    }

    final col = vivid(acc) > .35 ? hexColor(acc) : c.colors.accent;
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight,
            w = h * ConstellationField.w / ConstellationField.h;
        return Center(
          child: CustomPaint(
            size: Size(w, h),
            painter: _ConstPainter(
              f,
              q,
              t,
              burst,
              c.heroErr,
              col,
              c.colors.error,
            ),
          ),
        );
      },
    );
  }
}

class _ConstPainter extends CustomPainter {
  _ConstPainter(
    this.f,
    this.q,
    this.t,
    this.burst,
    this.err,
    this.col,
    this.error,
  );
  final ConstellationField f;
  final double q, t, burst;
  final String? err;
  final Color col, error;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / ConstellationField.w,
      size.height / ConstellationField.h,
    );
    f.paint(canvas, q: q, t: t, burst: burst, err: err, col: col, error: error);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ConstPainter o) => true;
}
