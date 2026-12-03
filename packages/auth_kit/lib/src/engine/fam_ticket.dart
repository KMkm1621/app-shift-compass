import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../heroes/ticket.dart';
import 'blocks.dart';
import 'box.dart';
import 'button.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';

/// T. Ticket (engine.js `FAMILIES.ticket`, auth.css "Family: ticket", craft.css "Ticket"): the
/// welcome is the brand colour, a ticket its picture. Your email prints onto the ticket, it is
/// punched when you send, and the stub tears off along the perforation (`flood`: sign in and sign
/// up go straight in).
///   Welcome ─▶ Sign in ──ok──▶ You're in
///      └─ Create account ──ok──▶ You're in
class TicketLayout extends AuLayout {
  const TicketLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kTicketScreens;

  @override
  List<AuFieldSpec>? fields(String screen) => switch (screen) {
    'signin' => const [
      AuFieldSpec('email', 'email'),
      AuFieldSpec('password', 'password'),
    ],
    'signup' => const [
      AuFieldSpec('name', 'name'),
      AuFieldSpec('email', 'email'),
      AuFieldSpec('newPassword', 'newPassword'),
    ],
    _ => const [],
  };
  @override
  bool? hasCode(String s) => false;
  @override
  bool? hasResend(String s) => false;
  @override
  bool? hasSubmit(String s) => s == 'signin' || s == 'signup';

  @override
  bool afterResult(AuthController c, String name, String result) =>
      vxFloodIn(c, name, result);

  @override
  double? heroTarget(AuthController c) => c.busy ? .75 : null;

  @override
  void look(AuLook l) {
    l.titleWeight = 800;
    l.titleLs = -.03;
    l.finTop = 20;
  }

  @override
  List<(bool, int, double)> stageRules(AuthController c) {
    final s = c.screen, alert = c.alert != null;
    return [
      (true, 20, 330),
      (s == 'welcome', 30, 470),
      (s == 'signup' || alert, 30, 250),
      (s == 'signup' && c.hasErrors, 40, 176),
      (c.kb, 30, 210),
      (c.opts.small, 30, 240),
      (s == 'signup' && alert, 40, 190),
    ];
  }

  @override
  Widget? stage(
    AuthController c,
    AuLook l,
    double h,
    ValueListenable<double> enterMs,
    bool first,
  ) {
    final k = c.colors;
    final welcome = c.screen == 'welcome';
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: k.band),
                const AuRadial(
                  colors: [Color.fromRGBO(22, 8, 44, .18), kTransparent],
                  stops: [0, .7],
                  at: Offset(.5, 0),
                  size: Size(1.2, .6),
                ),
                const AuRadial(
                  colors: [Color.fromRGBO(255, 255, 255, .16), kTransparent],
                  stops: [0, .72],
                  at: Offset(.5, .52),
                  size: Size(.6, .4),
                ),
              ],
            ),
          ),
          VxStageBrand(c: c, look: l, color: k.onBand, hidden: c.kb),
          Positioned(
            left: 0,
            right: 0,
            top: l.status + 30,
            bottom: 40,
            // the welcome holds the ticket at a slant (rotate −5°, scale .96; 500 ms)
            child: AuTween(
              target: welcome ? 1 : 0,
              duration: c.calmMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 500),
              child: VxHero(
                c: c,
                hero: TicketHero(c),
                enterMs: enterMs,
                first: first,
              ),
              builder: (context, v, child) => v == 0
                  ? child!
                  : Transform(
                      alignment: const Alignment(0, .4),
                      transform: Matrix4.identity()
                        ..rotateZ(-5 * v * math.pi / 180)
                        ..scaleByDouble(1 - .04 * v, 1 - .04 * v, 1, 1),
                      child: child,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  EdgeInsets? sheetPad(AuthController c, AuLook l) =>
      EdgeInsets.fromLTRB(l.gutter, 28, l.gutter, 12);

  @override
  Widget? sheetBox(AuthController c, AuLook l, Widget inner) => AuBox(
    radius: const BorderRadius.vertical(top: Radius.circular(26)),
    color: c.colors.bg,
    shadows: [
      cssShadow(0, -1, 0, const Color(0x0A101018)),
      cssShadow(0, -20, 40, const Color(0x38101018), spread: -26),
    ],
    child: inner,
  );

  @override
  double? sheetOverlap(AuthController c) => 26;

  @override
  Widget? topbar(AuthController c, AuLook l) =>
      VxTopbar(c: c, look: l, color: c.colors.onBand);
}

/// `fam.flood` (engine.js submit): sign in and sign up go straight in — the button's success, the
/// hero completes, then "You're in" (1100 ms).
bool vxFloodIn(AuthController c, String name, String result) {
  if (result != 'ok' && !(name == 'signup' && result == 'exists')) return false;
  if (name != 'signin' && name != 'signup') return false;
  c.btnOk();
  c.heroDone = true;
  c.say(name == 'signin' ? 'Signed in.' : 'Account created.');
  c.notify();
  c.after(Duration(milliseconds: c.reduced ? 200 : 1100), () => c.go('done'));
  return true;
}

/// A welcome's way in by email: the ghost button and "Have an account? Sign in" (they do not rise).
List<AuBlock> vxWelcomeActions(AuBuild b) => [
  AuBlock(
    AuCta(
      look: b.look,
      children: [
        AuGhostButton(
          look: b.look,
          label: 'Continue with email',
          onTap: () => b.c.link('signup'),
        ),
      ],
    ),
    enter: false,
  ),
  AuBlock(
    AuSwitchRow(
      look: b.look,
      q: 'Have an account?',
      a: 'Sign in',
      onTap: () => b.c.link('signin'),
    ),
    enter: false,
  ),
];

final Map<String, AuScreenBuilder> kTicketScreens = {
  'welcome': (b) => [
    b.head(
      'Your seat at ${b.brand}',
      b.c.app.tagline ?? 'Sign in or create an account.',
    ),
    b.providers(divider: false),
    ...vxWelcomeActions(b),
  ],
  'signin': (b) => [
    b.head(AuWords.signinTitle, AuWords.signinSub(b.brand)),
    b.alert(),
    b.form(),
    b.cta(AuWords.signinCta),
  ],
  'signup': (b) => [
    b.head(AuWords.signupTitle, AuWords.signupSub(b.brand)),
    b.alert(),
    b.form(),
    if (b.c.ax.terms == 'box') b.terms(),
    b.signupCta(),
  ],
  'done': (b) => [b.head("You're in", 'Enjoy ${b.brand}.')],
};
