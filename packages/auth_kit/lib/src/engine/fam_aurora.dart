import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../heroes/aurora.dart';
import '../heroes/stage_seq.dart';
import 'blocks.dart';
import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_h3parts.dart';
import 'fam_hooks.dart';
import 'fam_sheets.dart';
import 'fonts.dart';
import 'icons.dart';
import 'look.dart';
import 'model.dart';
import 'screens.dart';
import 'std.dart';

/// A. Aurora (engine.js `FAMILIES.aurora`, auth.css "Family: aurora", craft.css "Aurora"): a
/// living gradient from the brand hue over the whole screen, behind a frosted glass card; social
/// first. The flow quickens as you type, warms on an error, blooms on success. After signing in:
/// an offer to create a passkey ("Sign in faster next time").
class AuroraLayout extends AuLayout {
  const AuroraLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kAuroraScreens;

  @override
  bool? hasSubmit(String s) =>
      const ['signin', 'signup', 'forgot', 'passkey'].contains(s);

  @override
  bool afterResult(AuthController c, String name, String result) {
    if (result != AuResult.ok && !(name == 'signup' && result == 'exists')) {
      return false;
    }
    if (name == 'passkey') {
      c.vals['passkey'] = true;
      c.heroDone = true;
      c.say('Passkey created.');
      c.go('done');
      return true;
    }
    if (name == 'signin' || name == 'signup') {
      // signin: the passkey offer (fam.afterSignin). signup: aurora has no code screen, so the
      // new account is signed in and goes to done (engine.js `submit()`, the same).
      c.btnOk();
      c.heroDone = true;
      c.say('Signed in.');
      c.notify();
      c.after(
        Duration(milliseconds: c.reduced ? 300 : 1000),
        () => c.go(name == 'signin' ? 'passkey' : 'done'),
      );
      return true;
    }
    return false;
  }

  @override
  void look(AuLook l) {
    final welcome = l.c.screen == 'welcome';
    l.titleSize = (welcome ? 40 : 34) * l.s;
    l.titleLh = welcome ? 1.04 : 1.08;
    l.titleLs = -.025;
    l.boxBg = l.deep
        ? const Color.fromRGBO(255, 255, 255, .08)
        : const Color.fromRGBO(255, 255, 255, .85);
  }

  @override
  Widget? page(AuthController c, AuLook l) => _AuroraPage(c: c);

  @override
  EdgeInsets? plainPad(AuthController c, AuLook l) =>
      EdgeInsets.fromLTRB(l.gutter, 12, l.gutter, 12);
}

/// `.au-glass`: a frosted card (radius 28, 6 px wider than the column each side): white .72
/// (deep: white .12 → .05), a white rim, a soft shadow.
class H3Glass extends StatelessWidget {
  const H3Glass({
    super.key,
    required this.look,
    required this.children,
    this.pad = const EdgeInsets.fromLTRB(18, 22, 18, 20),
    this.gap = 0,
    this.center = false,
  });
  final AuLook look;
  final List<Widget> children;
  final EdgeInsets pad;
  final double gap;
  final bool center;
  @override
  Widget build(BuildContext context) {
    final deep = look.deep;
    const r = BorderRadius.all(Radius.circular(28));
    return H3Outset(
      by: 6,
      child: Stack(
        children: [
          Positioned.fill(
            child: AuBox(
              radius: r,
              clipShadows: true,
              shadows: [
                deep
                    ? cssShadow(
                        0,
                        30,
                        60,
                        const Color.fromRGBO(22, 8, 44, .6),
                        spread: -30,
                      )
                    : cssShadow(
                        0,
                        20,
                        50,
                        const Color.fromRGBO(20, 20, 40, .28),
                        spread: -24,
                      ),
              ],
            ),
          ),
          // no backdrop blur: the glass is `isolation: isolate` and its blur sits on its own
          // ::before, so Chrome's backdrop root is the card itself (the blur sees nothing behind it)
          Positioned.fill(
            child: AuBox(
              radius: r,
              color: deep ? null : const Color.fromRGBO(255, 255, 255, .72),
              gradient: deep
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color.fromRGBO(255, 255, 255, .12),
                        Color.fromRGBO(255, 255, 255, .05),
                      ],
                    )
                  : null,
              insetsOver: true,
              insets: deep
                  ? const [
                      AuInset(Color.fromRGBO(255, 255, 255, .28), dy: 1),
                      AuInset(Color.fromRGBO(255, 255, 255, .1), spread: 1),
                    ]
                  : const [
                      AuInset(Color.fromRGBO(255, 255, 255, .8), spread: 1),
                    ],
            ),
          ),
          Padding(
            padding: pad,
            child: Column(
              crossAxisAlignment: center
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (i, w) in children.indexed) ...[
                  if (i > 0 && gap > 0) SizedBox(height: gap),
                  w,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A negative side margin (`margin: 0 −x`): the child is [by] wider each side than its slot.
class H3Outset extends SingleChildRenderObjectWidget {
  const H3Outset({super.key, required this.by, super.child});
  final double by;
  @override
  RenderObject createRenderObject(BuildContext context) => H3RenderOutset(by);
  @override
  void updateRenderObject(BuildContext context, H3RenderOutset renderObject) =>
      renderObject.by = by;
}

class H3RenderOutset extends RenderProxyBox {
  H3RenderOutset(this.by);
  double by;
  @override
  void performLayout() {
    final c = constraints;
    final w = c.maxWidth + 2 * by;
    child!.layout(
      BoxConstraints(minWidth: w, maxWidth: w, maxHeight: c.maxHeight),
      parentUsesSize: true,
    );
    size = c.constrain(Size(c.maxWidth, child!.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.paintChild(child!, offset.translate(-by, 0));

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: Offset(-by, 0),
        position: position,
        hitTest: (r, p) => child!.hitTest(r, position: p),
      );
}

AuBlock _glass(AuBuild b, List<AuBlock?> kids) => AuBlock(
  H3Glass(
    look: b.look,
    children: [for (final k in kids.whereType<AuBlock>()) k.w],
  ),
);

const List<AuIconPart> _passkeyIcon = [
  ('M12.5 8a3.5 3.5 0 1 1-7 0a3.5 3.5 0 1 1 7 0z', 2, 1, false),
  ('M3 19c.6-3.3 3-5 6-5 1.4 0 2.6.3 3.6 1', 2, 1, false),
  ('M20 13.5a2.5 2.5 0 1 1-5 0a2.5 2.5 0 1 1 5 0z', 2, 1, false),
  ('M17.5 16v5l1.4-1.2M17.5 18.6l1.4 1', 2, 1, false),
];

/// engine.js `FAMILIES.aurora`.
final Map<String, AuScreenBuilder> kAuroraScreens = {
  'welcome': (b) {
    final l = b.look;
    return [
      AuBlock(AuLogo(c: b.c, look: l, margin: (24, 32))),
      b.head(
        'Welcome to ${b.brand}.',
        b.c.app.tagline ?? 'Sign in or create an account.',
      ),
      b.grow(),
      AuBlock(
        H3Glass(
          look: l,
          pad: const EdgeInsets.all(18),
          gap: 12,
          children: [
            if (b.c.providers().isNotEmpty)
              AuProviders(c: b.c, look: l, divider: false),
            H3Ghost(
              look: l,
              label: 'Continue with email',
              tone: H3GhostTone.page,
              onTap: () => b.c.link('signup'),
            ),
            H3SwitchEnd(
              look: l,
              q: 'Already have an account?',
              a: 'Sign in',
              onTap: () => b.c.link('signin'),
            ),
          ],
        ),
      ),
    ];
  },
  'signin': (b) => [
    b.head(AuWords.signinTitle, AuWords.signinSub(b.brand)),
    _glass(b, [b.alert(), b.form(), b.forgotRow(), b.cta(AuWords.signinCta)]),
    b.switchRow('New here?', 'Create account', 'signup'),
  ],
  'signup': (b) => [
    b.head(AuWords.signupTitle, AuWords.signupSub(b.brand)),
    _glass(b, [
      b.alert(),
      b.form(),
      if (b.c.ax.terms == 'box') b.terms(),
      b.signupCta(),
    ]),
  ],
  'forgot': (b) => [
    b.head(AuWords.forgotTitle, AuWords.forgotSub),
    _glass(b, [b.alert(), b.form(), b.cta(AuWords.forgotCta)]),
  ],
  'inbox': (b) => [
    b.head(AuWords.inboxTitle, 'We sent a sign-in link to **${b.c.email}**.'),
    _glass(b, [
      b.cta(
        AuWords.inboxCta,
        submit: false,
        onTap: () => b.c.say('Opening your email app.'),
      ),
      b.inboxLinks(),
    ]),
  ],
  'passkey': (b) {
    final l = b.look, k = l.k;
    return [
      b.head("You're signed in.", ''),
      AuBlock(
        H3Glass(
          look: l,
          pad: const EdgeInsets.fromLTRB(20, 26, 20, 20),
          center: true,
          children: [
            Container(
              width: 64,
              height: 64,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: cmix(k.accent, .12, k.bg),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: AuIcon(_passkeyIcon, color: k.accent, size: 34),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                'Sign in faster next time',
                textAlign: TextAlign.center,
                style: AuFonts.display(
                  l.titleType,
                  size: 22 * l.s,
                  weight: 700,
                  color: l.ink,
                  height: 1.2,
                  ls: -.01,
                ),
              ),
            ),
            Text(
              'Create a passkey and use your face, fingerprint or screen lock instead of a password.',
              textAlign: TextAlign.center,
              style: l.text(16 * l.s, color: k.muted, height: 1.4),
            ),
            SizedBox(
              width: double.infinity,
              child: b
                  .cta(
                    'Create a passkey',
                    extra: [
                      H3Ghost(
                        look: l,
                        label: 'Not now',
                        onTap: () {
                          b.c.heroDone = true;
                          b.c.say(
                            'No passkey for now. You can add one in Settings.',
                          );
                          b.c.go('done');
                        },
                      ),
                    ],
                  )
                  .w,
            ),
          ],
        ),
      ),
    ];
  },
  'done': (b) {
    final pk = b.c.vals['passkey'] == true;
    return [
      b.head(
        pk
            ? 'Passkey created.'
            : '${AuWords.doneTitle(b.c.vals['name'] as String?)}.',
        pk
            ? 'Next time, just use your face or fingerprint.'
            : AuWords.doneSub(b.brand),
      ),
    ];
  },
};

/// The aurora over the whole screen (`.au-bgl` → `canvas.au-aurora` + `.au-grain`): its clock on
/// the vector spring (k 90, a first step ≤ .03), idle time quickening with q, the error's warm
/// flush (decays 1.1/s), and the grain multiplied at .55.
class _AuroraPage extends StatefulWidget {
  const _AuroraPage({required this.c});
  final AuthController c;
  @override
  State<_AuroraPage> createState() => _AuroraPageState();
}

class _AuroraPageState extends State<_AuroraPage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final AuroraField field;
  double q = 0, vq = 0, target = 0, t = 0, warm = 0;
  Duration? _last;
  late int _err = c.heroErrTick;
  static ui.Image? _grain;
  AuthController get c => widget.c;
  bool get calm => c.still || c.reduced;

  @override
  void initState() {
    super.initState();
    final deep = c.design.stageTone == 'deep';
    final acc = c.app.s('accent') ?? '';
    final src =
        deep && RegExp(r'^#?[0-9a-f]{6}$', caseSensitive: false).hasMatch(acc)
        ? acc
        : c.colors.hex['primary']!;
    field = AuroraField(src, deep: deep);
    target = c.heroTarget();
    q = calm ? target : 0;
    c.addListener(_update);
    if (_grain == null) {
      AuAssets.image('assets/img/aurora-grain.png').then((img) {
        _grain = img;
        if (mounted) setState(() {});
      }, onError: (_) {});
    }
    if (!calm) _ticker.start();
  }

  void _update() {
    target = c.heroTarget();
    if (c.heroErrTick != _err) {
      _err = c.heroErrTick;
      if (c.heroErr != null && c.heroErr != 'offline') warm = calm ? 0 : 1;
    }
    if (calm) {
      q = target;
      vq = 0;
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
    final grey = c.heroErr == 'offline' ? 1.0 : 0.0;
    t += dt * (.12 + q * .5) * (1 - .85 * grey);
    warm = math.max(0, warm - dt * 1.1);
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
    final e = c.heroErr;
    return h3Offline(
      c,
      CustomPaint(
        size: Size.infinite,
        painter: _AuroraPainter(
          field,
          q: q,
          t: t,
          warm: warm,
          hold: e != null && e != 'offline' ? 1 : 0,
          grey: e == 'offline' ? 1 : 0,
          grain: _grain,
        ),
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(
    this.f, {
    required this.q,
    required this.t,
    required this.warm,
    required this.hold,
    required this.grey,
    this.grain,
  });
  final AuroraField f;
  final double q, t, warm, hold, grey;
  final ui.Image? grain;
  @override
  void paint(Canvas canvas, Size size) {
    f.paint(canvas, size, q: q, t: t, warm: warm, hold: hold, grey: grey);
    final g = grain;
    if (g != null) {
      // .au-grain: img/grain.png at 96 px, multiply, .55
      final s = 96 / g.width;
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..blendMode = BlendMode.multiply
          ..color = const Color.fromRGBO(0, 0, 0, .55)
          ..filterQuality = FilterQuality.medium
          ..shader = ImageShader(
            g,
            TileMode.repeated,
            TileMode.repeated,
            Matrix4.diagonal3Values(s, s, 1).storage,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter o) => true;
}
