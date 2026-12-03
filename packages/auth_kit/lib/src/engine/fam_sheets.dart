import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'blocks.dart';
import 'box.dart';
import 'button.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_h3parts.dart';
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'fonts.dart';
import 'icons.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';
import 'std.dart';

// The two layouts whose form is a sheet over a picture of the app (engine.js `FAMILIES.session`,
// `FAMILIES.marquee`; auth.css "Family: marquee", "Family: session"; craft.css).

/// What a sheet is dressed as (`.au-sheet`).
enum H3SheetKind { marquee, marqueeDeep, session }

/// `.au-sheet`: a rounded card over the picture (radius 30, padding 22 18 18; session's low sheet:
/// 10 at the top for its grab handle). Marquee: the page (or, deep, dark frosted glass); session:
/// glass lit from its top edge over the app's home.
class H3Sheet extends StatelessWidget {
  const H3Sheet({
    super.key,
    required this.c,
    required this.kind,
    required this.children,
  });
  final AuthController c;
  final H3SheetKind kind;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final k = c.colors;
    const r = BorderRadius.all(Radius.circular(30));
    final ui.ImageFilter? backdrop = switch (kind) {
      H3SheetKind.marquee => null,
      H3SheetKind.marqueeDeep => ui.ImageFilter.compose(
        outer: h3SatBright(1.4, 1),
        inner: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
      ),
      H3SheetKind.session => ui.ImageFilter.compose(
        outer: h3SatBright(1.3, 1),
        inner: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
      ),
    };
    final shadows = switch (kind) {
      H3SheetKind.marquee => [
        cssShadow(0, 1, 2, const Color.fromRGBO(16, 16, 24, .06)),
        cssShadow(
          0,
          24,
          60,
          const Color.fromRGBO(16, 16, 24, .35),
          spread: -24,
        ),
      ],
      H3SheetKind.marqueeDeep => [
        cssShadow(0, 30, 60, const Color.fromRGBO(22, 8, 44, .6), spread: -24),
      ],
      H3SheetKind.session => [
        cssShadow(0, -1, 0, const Color.fromRGBO(255, 255, 255, .4)),
        cssShadow(0, -24, 60, cmix(k.primary, .35, kTransparent), spread: -20),
      ],
    };
    final insets = switch (kind) {
      H3SheetKind.marquee => const <AuInset>[],
      H3SheetKind.marqueeDeep => const [
        AuInset(Color.fromRGBO(255, 255, 255, .18), dy: 1),
        AuInset(Color.fromRGBO(255, 255, 255, .08), spread: 1),
      ],
      H3SheetKind.session => const [
        AuInset(Color.fromRGBO(255, 255, 255, .9), dy: 1),
      ],
    };
    final low = kind == H3SheetKind.session;
    return Stack(
      children: [
        Positioned.fill(
          child: AuBox(radius: r, shadows: shadows, clipShadows: true),
        ),
        if (backdrop != null)
          Positioned.fill(
            child: ClipRRect(
              borderRadius: r,
              child: BackdropFilter(
                filter: backdrop,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        Positioned.fill(
          child: AuBox(
            radius: r,
            color: switch (kind) {
              H3SheetKind.marquee => k.bg,
              H3SheetKind.marqueeDeep => const Color.fromRGBO(8, 14, 10, .55),
              H3SheetKind.session => null,
            },
            insets: insets,
            insetsOver: true,
            clip: true,
            child: low
                ? CustomPaint(painter: _TopFade(k.bg), size: Size.infinite)
                : null,
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(18, low ? 10 : 22, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: children,
          ),
        ),
      ],
    );
  }
}

/// session's sheet: `linear-gradient(180deg, page 86 %, page 120px)`.
class _TopFade extends CustomPainter {
  _TopFade(this.bg);
  final Color bg;
  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          [cmix(bg, .86, kTransparent), bg, bg],
          [0, math.min(1, 120 / h), 1],
        ),
    );
  }

  @override
  bool shouldRepaint(_TopFade o) => o.bg != bg;
}

/// The grab handle of a low sheet (`.au-grab`): 36 × 5, ink 18 %.
class _Grab extends StatelessWidget {
  const _Grab({required this.look});
  final AuLook look;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Center(
      child: Container(
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: cmix(look.k.ink, .18, look.k.bg),
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    ),
  );
}

// ---- Session ----------------------------------------------------------------------------------

/// O. Session: over the app itself. Its home stays behind, blurred; a sheet asks to sign in again
/// (session ended), welcomes you back with the way you last signed in, or asks a guest to save
/// their progress. The home sharpens as you go (`--sq`); when you are in, it is clear.
class SessionLayout extends AuLayout {
  const SessionLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kSessionScreens;

  @override
  List<AuFieldSpec>? fields(String screen) => screen == 'expired'
      ? const [
          AuFieldSpec('email', 'username', label: 'Email'),
          AuFieldSpec('password', 'password'),
        ]
      : const [];

  @override
  bool? hasSubmit(String s) => s == 'expired';

  @override
  void onRender(AuthController c, String name) => h3QuietEmail(c);

  @override
  bool afterResult(AuthController c, String name, String result) =>
      h3OverApp(c, result);

  @override
  void look(AuLook l) {
    // craft.css: 32 px, −.025em
    l.titleSize = 32 * l.s;
    l.titleLs = -.025;
    // `.au-sheet .au-cta` is 16; the done screen has no sheet, so its Continue keeps `.au-cta`'s 20
    l.ctaTop = l.c.screen == 'done' ? 20 : 16;
  }

  @override
  Widget? page(AuthController c, AuLook l) => _SessionPage(c: c, look: l);

  @override
  EdgeInsets? plainPad(AuthController c, AuLook l) =>
      const EdgeInsets.fromLTRB(8, 0, 8, 8);

  @override
  Widget? topbar(AuthController c, AuLook l) => const SizedBox.shrink();
}

/// The username for password managers is filled and hidden (`.au-f-quiet`): the account card says it.
void h3QuietEmail(AuthController c) {
  final f = c.fields['email'];
  if (f == null || f.spec.kind != 'username') return;
  if (f.ctl.text.isEmpty && c.userEmail.isNotEmpty) {
    c.vals['email'] = c.userEmail;
    f.ctl.text = c.userEmail;
  }
}

/// The form without its quiet username field.
AuBlock h3Form(AuBuild b) => AuBlock(
  AuForm(
    c: b.c,
    look: b.look,
    fields: b.c.fields.values.where((f) => f.spec.kind != 'username').toList(),
  ),
);

/// engine.js `fam.overApp` after an ok: the button's answer, you are in, the sheet goes (700 ms).
bool h3OverApp(AuthController c, String result) {
  if (result != AuResult.ok) return false;
  c.btnOk();
  c.heroDone = true;
  c.say('Signed in.');
  c.notify();
  c.after(Duration(milliseconds: c.reduced ? 200 : 700), () => c.go('done'));
  return true;
}

/// A provider over the app signs you straight in (engine.js `provider` with `fam.overApp`).
void Function(String) h3ProviderIn(AuthController c) => (label) {
  c.heroDone = true;
  c.say('$label: signing you in.');
  c.notify();
  c.after(Duration(milliseconds: c.reduced ? 200 : 900), () => c.go('done'));
};

AuBlock _sessionSheet(AuBuild b, List<Widget> kids) => AuBlock(
  H3Sheet(
    c: b.c,
    kind: H3SheetKind.session,
    children: [
      _Grab(look: b.look),
      ...kids,
    ],
  ),
);

/// engine.js `FAMILIES.session`.
final Map<String, AuScreenBuilder> kSessionScreens = {
  'expired': (b) => [
    b.grow(),
    _sessionSheet(b, [
      b
          .head(
            'Your session ended',
            'Sign in again to pick up where you left off.',
          )
          .w,
      VxAccount(look: b.look),
      b.alert().w,
      h3Form(b).w,
      b.cta('Sign in again').w,
      H3SwitchEnd(
        look: b.look,
        q: 'Not you?',
        a: 'Sign out',
        onTap: () => b.c.say('Signs out and opens the sign-in screen.'),
      ),
    ]),
  ],
  'back': (b) => [
    b.grow(),
    _sessionSheet(b, [
      b
          .head(
            b.c.greet('Welcome back'),
            'You last signed in with Google.',
          )
          .w,
      if (b.c.providers().isNotEmpty)
        AuProviders(
          c: b.c,
          look: b.look,
          divider: false,
          lead: 'google',
          onTap: h3ProviderIn(b.c),
        ),
      H3SwitchEnd(
        look: b.look,
        q: '',
        a: 'Use email and password',
        onTap: () => b.c.link('expired'),
      ),
    ]),
  ],
  'guest': (b) => [
    b.grow(),
    _sessionSheet(b, [
      b
          .head(
            'Save your progress',
            "Create a free account to keep everything you've done on ${b.brand}.",
          )
          .w,
      if (b.c.providers().isNotEmpty)
        AuProviders(
          c: b.c,
          look: b.look,
          divider: false,
          onTap: h3ProviderIn(b.c),
        ),
      AuCta(
        look: b.look,
        children: [
          H3Ghost(
            look: b.look,
            label: 'Later',
            onTap: () => b.c.say('You can turn it on in Settings.'),
          ),
        ],
      ),
    ]),
  ],
  'done': (b) {
    b.c.say('Welcome back to ${b.brand}.');
    return [b.grow()];
  },
};

/// The app's home behind the session sheets (`.au-apphome` + `.au-dim`): blurred and dimmed by
/// `--sq` (engine.js `varHero(c, '--sq')`: k 120, a first step ≤ .05, an error drops it to .04).
class _SessionPage extends StatelessWidget {
  const _SessionPage({required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final done = c.screen == 'done';
    return h3Offline(
      c,
      AuSpringQ(
        c: c,
        k: 120,
        maxStep: .05,
        kick: 6,
        target: () {
          final t = c.heroTarget();
          final shut = c.heroErr != null && c.heroErr != 'offline';
          return shut ? math.min(.04, t) : t;
        },
        builder: (context, sq, _) => Stack(
          fit: StackFit.expand,
          children: [
            done
                ? H3AppHome(c: c, look: look)
                : ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: (1 - sq) * 9 + 1,
                      sigmaY: (1 - sq) * 9 + 1,
                    ),
                    child: Transform.scale(
                      scale: 1.04 - sq * .04,
                      alignment: const Alignment(0, -.6),
                      child: H3AppHome(c: c, look: look),
                    ),
                  ),
            if (!done)
              ColoredBox(
                color: Color.fromRGBO(12, 12, 18, (.34 - sq * .18).clamp(0, 1)),
              ),
          ],
        ),
      ),
    );
  }
}

/// `.au[data-hero-err="offline"] .au-bgl`: the picture waits, greyed (saturate .3, opacity .75).
/// (The picture is a layer over the page: at .75 the page colour shows through, as in the HTML.)
Widget h3Offline(AuthController c, Widget child) => c.heroErr == 'offline'
    ? Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: c.colors.bg),
          Opacity(
            opacity: .75,
            child: ColorFiltered(colorFilter: vxSaturate(.3), child: child),
          ),
        ],
      )
    : child;

/// The app's home, drawn from the app itself (engine.js `homeHtml`): its name and avatar, a search
/// bar, its categories, and four of its own photos.
class H3AppHome extends StatelessWidget {
  const H3AppHome({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final k = c.colors, l = look;
    final ps = c.app.products;
    String ph(int i) => ps.isEmpty ? 'lamp' : ps[i % ps.length];
    final cats = c.app.categories.isEmpty
        ? const ['For you', 'New', 'Popular']
        : c.app.categories.take(4).toList();
    final soft = cmix(k.ink, .06, k.bg), bar = cmix(k.ink, .1, k.bg);
    Widget card(int i) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: H3Photo(id: ph(i)),
          ),
        ),
        const SizedBox(height: 8),
        FractionallySizedBox(
          widthFactor: .8,
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: bar,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
        const SizedBox(height: 8),
        FractionallySizedBox(
          widthFactor: .5,
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: bar,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
      ],
    );
    return ColoredBox(
      color: k.bg,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, l.status + 8, 18, 0),
        child: OverflowBox(
          alignment: Alignment.topCenter,
          maxHeight: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.app.brand,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: AuFonts.display(
                          c.ax.type,
                          size: 22,
                          weight: 700,
                          color: k.ink,
                          height: 1,
                        ),
                      ),
                    ),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: k.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 46,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(23),
                ),
              ),
              const SizedBox(height: 12),
              // the chips run on past the edge (no wrap), as the HTML's flex row does
              SizedBox(
                height: 30,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: AlignmentDirectional.centerStart,
                    maxWidth: double.infinity,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (i, x) in cats.indexed) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: i == 0 ? k.primary : soft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              x,
                              maxLines: 1,
                              softWrap: false,
                              style: AuFonts.text(
                                size: 14,
                                weight: 600,
                                color: i == 0 ? k.onPrimary : k.ink,
                                height: 1,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              for (final row in const [0, 2]) ...[
                if (row > 0) const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: card(row)),
                    const SizedBox(width: 12),
                    Expanded(child: card(row + 1)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ---- Marquee ----------------------------------------------------------------------------------

/// M. Marquee: the app's own photos in three tilted columns drifting in opposite directions behind
/// a sign-in sheet. They pause while you type, dim on the form, and run bright when you are in.
class MarqueeLayout extends AuLayout {
  const MarqueeLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kMarqueeScreens;

  @override
  bool afterResult(AuthController c, String name, String result) {
    if (result != AuResult.ok || (name != 'signin' && name != 'signup')) {
      return false;
    }
    c.btnOk();
    c.say(name == 'signin' ? 'Signed in.' : 'Account created.');
    c.notify();
    c.after(Duration(milliseconds: c.reduced ? 200 : 900), () => c.go('done'));
    return true;
  }

  @override
  void look(AuLook l) {
    l.titleSize = 30 * l.s;
    l.titleLs = -.02;
    l.ctaTop = 16;
    // the sheet is a block: the ending's 14 px top margin collapses into the headline's 24
    l.finTop = 0;
    if (l.deep) l.boxBg = const Color.fromRGBO(255, 255, 255, .09);
  }

  @override
  Widget? page(AuthController c, AuLook l) => _MarqueePage(c: c, look: l);

  @override
  EdgeInsets? plainPad(AuthController c, AuLook l) =>
      const EdgeInsets.fromLTRB(12, 0, 12, 12);

  @override
  Widget? topbar(AuthController c, AuLook l) {
    if (!c.showBack) return const SizedBox.shrink();
    final deep = l.deep, rtl = c.opts.rtl;
    Widget btn = AuBox(
      radius: BorderRadius.circular(22),
      color: deep
          ? const Color.fromRGBO(10, 16, 12, .55)
          : const Color.fromRGBO(255, 255, 255, .9),
      shadows: [
        deep
            ? cssShadow(
                0,
                6,
                16,
                const Color.fromRGBO(4, 20, 8, .6),
                spread: -8,
              )
            : cssShadow(
                0,
                2,
                10,
                const Color.fromRGBO(16, 16, 24, .3),
                spread: -4,
              ),
      ],
      insets: [
        if (deep) const AuInset(Color.fromRGBO(255, 255, 255, .2), dy: 1),
      ],
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.diagonal3Values(rtl ? -1 : 1, 1, 1),
            child: AuIcon(
              AuIcons.back,
              color: deep ? const Color(0xFFFFFFFF) : c.colors.ink,
              size: 22,
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          button: true,
          label: 'Back',
          child: GestureDetector(onTap: c.back, child: btn),
        ),
      ),
    );
  }
}

AuBlock _mqSheet(AuBuild b, List<Widget> kids) => AuBlock(
  H3Sheet(
    c: b.c,
    kind: b.look.deep ? H3SheetKind.marqueeDeep : H3SheetKind.marquee,
    children: kids,
  ),
);

/// engine.js `FAMILIES.marquee`.
final Map<String, AuScreenBuilder> kMarqueeScreens = {
  'welcome': (b) => [
    b.grow(),
    _mqSheet(b, [
      AuLogo(c: b.c, look: b.look, margin: (0, 14)),
      b
          .head(
            b.c.app.tagline ?? b.brand,
            'Sign in to ${b.brand} or create an account.',
          )
          .w,
      if (b.c.providers().isNotEmpty)
        AuProviders(c: b.c, look: b.look, divider: false),
      AuCta(
        look: b.look,
        children: [
          H3Ghost(
            look: b.look,
            label: 'Continue with email',
            onTap: () => b.c.link('signup'),
          ),
        ],
      ),
      H3SwitchEnd(
        look: b.look,
        q: 'Have an account?',
        a: 'Sign in',
        onTap: () => b.c.link('signin'),
      ),
    ]),
  ],
  'signin': (b) => [
    b.grow(),
    _mqSheet(b, [
      b.head(AuWords.signinTitle, AuWords.signinSub(b.brand)).w,
      b.alert().w,
      b.form().w,
      b.forgotRow().w,
      b.cta(AuWords.signinCta).w,
    ]),
  ],
  'signup': (b) => [
    b.grow(),
    _mqSheet(b, [
      b.head(AuWords.signupTitle, AuWords.signupSub(b.brand)).w,
      b.alert().w,
      b.form().w,
      if (b.c.ax.terms == 'box') b.terms().w,
      b.signupCta().w,
    ]),
  ],
  'done': (b) {
    final head = b.head('Welcome to ${b.brand}', "You're signed in.");
    return [
      b.grow(),
      _mqSheet(b, [
        head.w,
        for (final x in b.finish([head])) x.w,
      ]),
    ];
  },
};

/// The marquee's picture (`.au-bgl`): the page lit with the accent, three tilted columns of the
/// app's photos drifting (46 s down, 52 s up, 40 s down; paused while typing; none in stills),
/// and the fade to the page under the sheet.
class _MarqueePage extends StatefulWidget {
  const _MarqueePage({required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  State<_MarqueePage> createState() => _MarqueePageState();
}

class _MarqueePageState extends State<_MarqueePage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => setState(() {}));
  final Stopwatch _run = Stopwatch();
  final Stopwatch _clock = Stopwatch()..start();
  late int _err = c.heroErrTick;
  double _errAt = -1;
  AuthController get c => widget.c;
  bool get calm => c.still || c.reduced;

  @override
  void initState() {
    super.initState();
    c.addListener(_changed);
    if (!calm) {
      _run.start();
      _ticker.start();
    }
  }

  void _changed() {
    if (c.heroErrTick != _err) {
      _err = c.heroErrTick;
      if (!calm && c.heroErr != null && c.heroErr != 'offline') {
        _errAt = _clock.elapsedMicroseconds / 1e6;
      }
    }
    // the columns pause while you type
    final typing = c.kb || c.fields.values.any((f) => f.focus.hasFocus);
    if (calm) return;
    if (typing && _run.isRunning) _run.stop();
    if (!typing && !_run.isRunning) _run.start();
  }

  @override
  void dispose() {
    c.removeListener(_changed);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = c.colors, s = c.screen;
    final t = _run.elapsedMicroseconds / 1e6;
    final ps = c.app.products;
    String ph(int i) => ps.isEmpty ? 'lamp' : ps[i % ps.length];
    // the reel catches on an error: the columns jam for a beat (420 ms)
    var jam = 0.0;
    if (_errAt >= 0) {
      final p = (_clock.elapsedMicroseconds / 1e6 - _errAt) / .42;
      if (p < 1) {
        final e = kAuEase.transform(p), f = e * 3, i = f.floor().clamp(0, 2);
        const ys = [0.0, 14.0, -6.0, 0.0];
        jam = ys[i] + (ys[i + 1] - ys[i]) * (f - i);
      }
    }
    return LayoutBuilder(
      builder: (context, box) {
        final W = box.maxWidth, H = box.maxHeight;
        final bw = W + 60, bh = H + 80, cw = (bw - 24) / 3, ch = cw * 4 / 3;
        final runH = 8 * ch + 7 * 12;
        Widget col(int k0) {
          final dur = const [46.0, 52.0, 40.0][k0];
          final p = calm ? 0.0 : (t / dur) % 1;
          final y = calm ? 0.0 : -(k0 == 1 ? 1 - p : p) * runH / 2;
          final dy = (k0.isOdd ? -jam : jam);
          return SizedBox(
            width: cw,
            height: bh,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                child: Transform.translate(
                  offset: Offset(0, y + dy),
                  child: Column(
                    children: [
                      for (var j = 0; j < 8; j++) ...[
                        if (j > 0) const SizedBox(height: 12),
                        SizedBox(
                          width: cw,
                          height: ch,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: ColoredBox(
                              color: cmix(k.ink, .06, k.bg),
                              child: H3Photo(id: ph(k0 * 3 + j % 4)),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        Widget mq = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            col(0),
            const SizedBox(width: 12),
            col(1),
            const SizedBox(width: 12),
            col(2),
          ],
        );
        mq = Transform.rotate(angle: -6 * math.pi / 180, child: mq);
        // dim on the form; an error drains the colour (craft.css wins over auth.css)
        if (c.heroErr != null) {
          mq = Opacity(
            opacity: .7,
            child: ColorFiltered(colorFilter: h3SatBright(.15, .8), child: mq),
          );
        } else if (s != 'welcome' && s != 'done') {
          mq = Opacity(
            opacity: .75,
            child: ColorFiltered(colorFilter: h3SatBright(.8, 1), child: mq),
          );
        }
        final bg0 = k.bg.withValues(alpha: 0);
        final fade = s == 'done'
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [bg0, bg0, cmix(k.bg, .8, kTransparent), k.bg],
                stops: const [0, .55, .8, 1],
              )
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  cmix(k.bg, .1, kTransparent),
                  bg0,
                  cmix(k.bg, .85, kTransparent),
                  k.bg,
                ],
                stops: const [0, .3, .72, 1],
              );
        return h3Offline(
          c,
          Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned.fill(
                child: ColoredBox(color: cmix(k.accent, .06, k.bg)),
              ),
              Positioned(left: -30, top: -40, width: bw, height: bh, child: mq),
              Positioned.fill(
                child: DecoratedBox(decoration: BoxDecoration(gradient: fade)),
              ),
            ],
          ),
        );
      },
    );
  }
}
