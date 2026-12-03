import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../heroes/letter.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'look.dart';
import 'model.dart';
import 'screens.dart';

/// L. Letter (engine.js `FAMILIES.letter`, auth.css "Family: letter", craft.css "Letter"): sign in
/// with a code by email. A paper envelope on a warm wash; the page is a centred column (no sheet).
///   Your email ─▶ Check your email ─▶ Enter the code ─▶ You're in
class LetterLayout extends AuLayout {
  const LetterLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kLetterScreens;

  @override
  List<AuFieldSpec>? fields(String screen) =>
      screen == 'email' ? const [AuFieldSpec('email', 'email')] : const [];

  @override
  bool? hasCode(String s) => s == 'verify';
  @override
  bool? hasResend(String s) => s == 'inbox' || s == 'verify';
  @override
  bool? hasSubmit(String s) => s == 'email';

  @override
  void init(AuthController c, String first) {
    if (c.still && first == 'verify') c.vals['email'] = kSample['email'];
  }

  @override
  bool afterResult(AuthController c, String name, String result) {
    // email sign-in always says "check your email" (never whether an account exists)
    if (name == 'email' && result != 'offline' && result != 'failed') {
      c.go('inbox');
      return true;
    }
    return false;
  }

  @override
  double? heroTarget(AuthController c) {
    final s = c.screen, v = c.vals;
    final email = ((v['email'] as String?) ?? '').trim();
    final ev = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(email);
    if (s == 'email') {
      return c.busy
          ? .5
          : ev
          ? .36
          : .3 * (email.length / 14).clamp(0, 1);
    }
    if (s == 'inbox') return .66;
    if (s == 'verify') {
      return c.busy
          ? .9
          : .84 + .06 * (((v['code'] as String?) ?? '').length / 6);
    }
    return 0;
  }

  @override
  void look(AuLook l) {
    // craft.css: a 40 px serif (auth.css's 30 px is overridden)
    l.titleSize = 40 * l.s;
    l.titleLh = 1.04;
    l.titleLs = -.02;
    l.finTop = 20;
  }

  @override
  List<(bool, int, double)> stageRules(AuthController c) => [
    (true, 20, 320),
    (c.kb, 30, 200),
    (c.opts.small, 30, 220),
    (c.screen == 'done', 30, 360),
  ];

  @override
  Widget? page(AuthController c, AuLook l) {
    final k = c.colors;
    return VxPage(
      c: c,
      // craft.css: warm laid paper, lit from the upper left
      base: [
        ColoredBox(color: k.bg),
        const VxLines(color: Color.fromRGBO(120, 80, 40, .025)),
        AuRadial(
          colors: [cmix(k.primary, .1, kTransparent), kTransparent],
          stops: const [0, .7],
          at: const Offset(.9, 1),
          size: const Size(.7, .5),
        ),
        const AuRadial(
          colors: [Color.fromRGBO(255, 246, 228, .9), kTransparent],
          stops: [0, .7],
          at: Offset(.15, .08),
          size: Size(.8, .4),
        ),
      ],
      // `.au-bgl`: the warm wash fading to the page (it covers the paper)
      bgl: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [cmix(const Color(0xFFF3E3C3), .55, k.bg), k.bg],
            stops: const [0, .7],
          ),
        ),
      ),
    );
  }

  @override
  Widget? stage(
    AuthController c,
    AuLook l,
    double h,
    ValueListenable<double> enterMs,
    bool first,
  ) => ClipRect(
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        VxStageBrand(c: c, look: l, color: c.colors.ink, hidden: c.kb),
        Positioned(
          left: 0,
          right: 0,
          top: l.status + (c.kb ? 4 : 20),
          bottom: 0,
          child: VxHero(
            c: c,
            hero: LetterHero(c),
            enterMs: enterMs,
            first: first,
          ),
        ),
      ],
    ),
  );

  @override
  EdgeInsets? sheetPad(AuthController c, AuLook l) =>
      EdgeInsets.fromLTRB(l.gutter, 4, l.gutter, 12);

  @override
  double? sheetOverlap(AuthController c) => 0;

  @override
  double? grain(AuthController c) => .18;
}

final Map<String, AuScreenBuilder> kLetterScreens = {
  'email': (b) => [
    b.head('Sign in with email', "We'll send you a code. No password needed."),
    b.alert(),
    b.form(),
    b.cta('Email me a code'),
    b.providers(),
  ],
  'inbox': (b) => [
    b.head(AuWords.inboxTitle, 'We sent a code to **${b.c.email}**.'),
    b.cta(
      'Enter the code',
      submit: false,
      onTap: () => b.c.go('verify'),
      extra: [
        b.ghost(AuWords.inboxCta, () => b.c.say('Opening your email app.')),
      ],
    ),
    b.resend('email', 'Use a different email'),
  ],
  'verify': (b) => [
    b.head(AuWords.verifyTitle, AuWords.verifySub(b.c.email)),
    b.code(),
    b.resend('email', 'Use a different email'),
  ],
  'done': (b) => [
    b.head(
      AuWords.doneTitle(b.c.vals['name'] as String?),
      AuWords.doneSub(b.brand),
    ),
  ],
};
