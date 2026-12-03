import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'blocks.dart';
import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'icons.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';
import 'std.dart';

/// F. Farewell (engine.js `FAMILIES.farewell`, auth.css "Family: farewell", craft.css "Farewell"):
/// leaving, done with care (both stores require deletion in the app). Sign out with "all devices";
/// delete: what goes, an optional reason, confirm it's you, then press and hold to delete. What
/// goes fades with your hold and leaves item by item.
///   Account ─▶ Sign out ─▶ Signed out
///      └─ Delete ─▶ Why? ─▶ Confirm it's you ─▶ Hold to delete ─▶ Deleted
class FarewellLayout extends AuLayout {
  const FarewellLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kFarewellScreens;

  @override
  List<AuFieldSpec>? fields(String screen) => screen == 'reauth'
      ? const [
          AuFieldSpec('email', 'username', label: 'Email'),
          AuFieldSpec('password', 'password'),
        ]
      : const [];
  @override
  bool? hasCode(String s) => false;
  @override
  bool? hasResend(String s) => false;
  @override
  bool? hasSubmit(String s) => s == 'signout' || s == 'reauth';

  @override
  void onRender(AuthController c, String name) {
    if (name == 'reauth') {
      c.vals['email'] = c.userEmail;
      c.fields['email']!.ctl.text = c.userEmail;
    }
    if (name == 'confirm') c.vals['hold'] = 0.0;
  }

  @override
  bool setState(AuthController c, String state) {
    // the account is known: a still never fills or breaks the hidden email
    if (c.screen == 'reauth' && state == 'fieldError') {
      for (final f in c.fields.values) {
        c.validate(f);
      }
      c.react('invalid');
      return true;
    }
    return false;
  }

  @override
  bool beforeSubmit(AuthController c) {
    final name = c.screen;
    if (name == 'delete' || name == 'reason') {
      c.go(name == 'delete' ? 'reason' : 'reauth');
      return true;
    }
    return false;
  }

  @override
  bool afterResult(AuthController c, String name, String result) {
    if (result != 'ok') return false;
    if (name == 'reauth') {
      c.go('confirm');
      return true;
    }
    if (name == 'signout') {
      c.vals['alldev'] = c.vals['alldev'] == true;
      c.go('signedout');
      return true;
    }
    if (name == 'confirm') {
      c.vals['leaving'] = true;
      c.say('Your account is deleted.');
      c.notify();
      c.after(
        Duration(milliseconds: c.reduced ? 100 : 700),
        () => c.go('deleted'),
      );
      return true;
    }
    return false;
  }

  @override
  void look(AuLook l) {
    l.titleSize = 38 * l.s;
    l.titleLh = 1.04;
    l.titleLs = -.025;
  }

  @override
  Widget? page(AuthController c, AuLook l) => Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(color: c.colors.bg),
      const AuRadial(
        colors: [Color.fromRGBO(255, 248, 236, .9), kTransparent],
        stops: [0, .7],
        at: Offset(.2, 0),
        size: Size(.9, .4),
      ),
    ],
  );

  @override
  Widget? topbar(AuthController c, AuLook l) =>
      VxTopbar(c: c, look: l, color: c.colors.ink);

  @override
  double? grain(AuthController c) => .16;
}

const _lose = [
  'Your profile and username',
  'Your saved items and history',
  'Your messages and settings',
];

const List<AuIconPart> _out = [
  (
    'M15 4h3a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-3M10 16l-4-4 4-4M6 12h10',
    2,
    1,
    false,
  ),
];
const List<AuIconPart> _trash = [
  (
    'M4 7h16M9 7V4.5h6V7M6.5 7l1 12.5h9l1-12.5M10 11v5.5M14 11v5.5',
    2,
    1,
    false,
  ),
];

final Map<String, AuScreenBuilder> kFarewellScreens = {
  'account': (b) => [
    b.head('Account'),
    AuBlock(VxAccount(look: b.look, big: true)),
    AuBlock(FwRows(c: b.c, look: b.look)),
  ],
  'signout': (b) => [
    b.head('Sign out of ${b.brand}?', 'You can sign back in at any time.'),
    AuBlock(
      VxCheck(
        c: b.c,
        look: b.look,
        label: 'Sign out on all my devices',
        on: b.c.vals['alldev'] == true,
        onTap: () {
          b.c.vals['alldev'] = b.c.vals['alldev'] != true;
          b.c.notify();
        },
      ),
    ),
    b.cta('Sign out', extra: [b.ghost('Cancel', () => b.c.link('account'))]),
  ],
  'delete': (b) => [
    b.head(
      'Delete your account?',
      "This removes everything you have on ${b.brand}. It can't be undone.",
    ),
    AuBlock(FwLose(c: b.c, look: b.look)),
    AuBlock(
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: CssText(
          'If you pay for a plan, cancel it in your app store first.',
          b.look.text(14 * b.look.s, color: b.look.subColor, height: 1.375),
        ),
      ),
      enter: false,
    ),
    b.cta(
      'Continue',
      extra: [b.ghost('Keep my account', () => b.c.link('account'))],
    ),
  ],
  'reason': (b) => [
    b.head('Why are you leaving?', 'Optional. It helps us improve.'),
    AuBlock(FwRadios(c: b.c, look: b.look)),
    b.cta('Continue', extra: [b.ghost('Skip', () => b.c.link('reauth'))]),
  ],
  'reauth': (b) => [
    b.head("Confirm it's you", 'Enter your password to continue.'),
    AuBlock(VxAccount(look: b.look)),
    b.alert(),
    // the email is there for password managers only (`.au-f-quiet`): the card shows it
    AuBlock(AuForm(c: b.c, look: b.look, fields: [?b.c.fields['password']])),
    b.cta('Confirm'),
  ],
  'confirm': (b) => [
    b.head('Last step', 'Press and hold to delete your account.'),
    AuBlock(
      FwHoldDim(
        c: b.c,
        child: VxAccount(look: b.look, big: true),
      ),
    ),
    AuBlock(FwLose(c: b.c, look: b.look, last: true)),
    AuBlock(FwHold(c: b.c, look: b.look, label: 'Hold to delete account')),
    AuBlock(
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Center(
          child: AuLink(
            'Keep my account',
            look: b.look,
            onTap: () => b.c.link('account'),
          ),
        ),
      ),
      enter: false,
    ),
  ],
  'deleted': (b) => [
    b.art(AuIcons.done),
    b.head(
      'Your account is deleted',
      'Thanks for being part of ${b.brand}. You can create a new account at any time.',
    ),
  ],
  'signedout': (b) => [
    b.art(_out),
    b.head(
      "You're signed out",
      b.c.vals['alldev'] == true
          ? 'Signed out on all your devices.'
          : 'See you soon.',
    ),
    b.cta(
      'Sign in again',
      submit: false,
      onTap: () => b.c.say('Opens sign-in.'),
    ),
  ],
};

/// `.au-rows`: Sign out and Delete account (red), 56 px rows 8 apart, each its own hairline box.
class FwRows extends StatelessWidget {
  const FwRows({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final rtl = c.opts.rtl;
    Widget row(List<AuIconPart> icon, String label, String go, Color col) =>
        GestureDetector(
          onTap: () => c.link(go),
          child: AuBox(
            radius: BorderRadius.circular(16),
            border: 1,
            borderColor: cmix(k.line, .45, k.bg),
            child: SizedBox(
              height: 56,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    AuIcon(icon, color: col, size: 22),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        label,
                        style: l.text(
                          16 * l.s,
                          weight: 600,
                          color: col,
                          height: 1.375,
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: (rtl ? 90 : -90) * 3.14159265 / 180,
                      child: AuIcon(AuIcons.chev, color: k.muted, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        row(_out, 'Sign out', 'signout', k.ink),
        const SizedBox(height: 8),
        row(_trash, 'Delete account', 'delete', k.error),
      ],
    );
  }
}

/// `.au-lose`: what goes, on a wash of the error colour; on the last step it fades with the hold
/// and leaves item by item once deleted (260 ms, 120 ms apart).
class FwLose extends StatelessWidget {
  const FwLose({
    super.key,
    required this.c,
    required this.look,
    this.last = false,
  });
  final AuthController c;
  final AuLook look;
  final bool last;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final leaving = last && c.vals['leaving'] == true && !c.reduced;
    Widget li(int i, String t) {
      Widget w = Row(
        children: [
          AuIcon(
            [(svgCircle(12, 12, 3), 0, 1, false)],
            color: k.error,
            size: 16,
          ),
          const SizedBox(width: 10),
          Expanded(child: CssText(t, l.text(16 * l.s, height: 1.375))),
        ],
      );
      if (leaving) {
        w = TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 260 + i * 120),
          builder: (context, v, child) {
            final t = auClamp((v * (260 + i * 120) - i * 120) / 260, 0, 1);
            return Opacity(
              opacity: 1 - t,
              child: Transform.translate(
                offset: Offset(-12 * t, 0),
                child: child,
              ),
            );
          },
          child: w,
        );
      }
      return w;
    }

    Widget box = AuBox(
      radius: BorderRadius.circular(18),
      color: cmix(k.error, .06, k.bg),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, t) in _lose.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              li(i, t),
            ],
          ],
        ),
      ),
    );
    if (last) box = FwHoldDim(c: c, child: box);
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: box);
  }
}

/// What you are about to lose follows your hold (`--hold`): it fades to .2, blurs 3 px, loses its colour.
class FwHoldDim extends StatelessWidget {
  const FwHoldDim({super.key, required this.c, required this.child});
  final AuthController c;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final h = (c.vals['hold'] as double?) ?? 0;
    if (h <= 0) return child;
    return Opacity(
      opacity: 1 - h * .8,
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: h * 1.5, sigmaY: h * 1.5),
        child: ColorFiltered(colorFilter: vxSaturate(1 - h), child: child),
      ),
    );
  }
}

/// `.au-radios`: the reasons, one choice (52 px rows; the chosen one ringed in the accent).
class FwRadios extends StatelessWidget {
  const FwRadios({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  static const reasons = [
    'I have another account',
    "I don't use it any more",
    'Privacy worries',
    'Something else',
  ];
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final dur = c.calmMotion ? Duration.zero : kAuQuick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, r) in reasons.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          Semantics(
            inMutuallyExclusiveGroup: true,
            checked: c.vals['reason'] == r,
            child: GestureDetector(
              onTap: () {
                c.vals['reason'] = r;
                c.notify();
              },
              child: AuBox(
                radius: BorderRadius.circular(14),
                border: 1,
                borderColor: c.vals['reason'] == r
                    ? k.accent
                    : cmix(k.line, .6, k.bg),
                child: SizedBox(
                  height: 52,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: dur,
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: c.vals['reason'] == r ? k.accent : k.line,
                              width: c.vals['reason'] == r ? 6 : 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            r,
                            style: l.text(16 * l.s, height: 1.375),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Hold to confirm (`.au-hold`): the red fill grows over 2 s while held (Reduce Motion 1.2 s),
/// snaps back on release (200 ms); held to the end it deletes. Space or Enter hold too.
class FwHold extends StatefulWidget {
  const FwHold({
    super.key,
    required this.c,
    required this.look,
    required this.label,
  });
  final AuthController c;
  final AuLook look;
  final String label;
  @override
  State<FwHold> createState() => _FwHoldState();
}

class _FwHoldState extends State<FwHold> with TickerProviderStateMixin {
  Ticker? _t;
  double _p = 0, _from = 0;
  Duration?
  _t0; // the ticker keeps running; each phase starts on its first frame
  bool _holding = false, _done = false;
  final FocusNode _focus = FocusNode();

  AuthController get c => widget.c;
  int get _ms => c.reduced ? 1200 : 2000;

  void _tick(Duration now) {
    _t0 ??= now;
    final d = now - _t0!;
    if (_holding) {
      _p = auClamp(d.inMicroseconds / 1000 / _ms, 0, 1);
      c.vals['hold'] = _p;
      if (_p >= 1 && !_done) {
        _done = true;
        _holding = false;
        _t?.stop();
        HapticFeedback.mediumImpact();
        c.submit();
      }
    } else {
      final t = auClamp(d.inMicroseconds / 1000 / 200, 0, 1);
      _p = _from * (1 - kAuEase.transform(t));
      c.vals['hold'] = _from * (1 - t);
      if (t >= 1) {
        _t?.stop();
      }
    }
    c.notify();
  }

  void _down() {
    if (!mounted || c.busy || _done) return;
    _holding = true;
    _restart();
    setState(() {});
  }

  void _up() {
    if (!mounted || !_holding) return;
    _holding = false;
    _from = _p;
    _restart();
    setState(() {});
  }

  /// A fresh ticker per phase (hold, then the snap back).
  void _restart() {
    _t?.dispose();
    _t0 = null;
    _t = createTicker(_tick)..start();
  }

  @override
  void dispose() {
    _t?.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = l.k;
    final label = _done
        ? 'Deleting…'
        : _holding
        ? 'Keep holding…'
        : widget.label;
    final rtl = c.opts.rtl;
    final white = _holding || _done;
    final r = l.r >= 999 ? l.h / 2 : l.r;
    return Padding(
      padding: EdgeInsets.only(top: l.ctaTop),
      child: Semantics(
        button: true,
        label: widget.label,
        hint: 'Press and hold for two seconds.',
        child: Focus(
          focusNode: _focus,
          onKeyEvent: (n, e) {
            final key = e.logicalKey;
            if (key != LogicalKeyboardKey.space &&
                key != LogicalKeyboardKey.enter) {
              return KeyEventResult.ignored;
            }
            if (e is KeyDownEvent) _down();
            if (e is KeyUpEvent) _up();
            return KeyEventResult.handled;
          },
          child: Listener(
            onPointerDown: (_) => _down(),
            onPointerUp: (_) => _up(),
            onPointerCancel: (_) => _up(),
            child: AuBox(
              radius: BorderRadius.circular(r),
              color: cmix(k.error, .1, k.bg),
              border: 1.5,
              borderColor: k.error,
              clip: true,
              child: SizedBox(
                height: l.h,
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: FractionallySizedBox(
                        alignment: rtl
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        widthFactor: _p,
                        child: ColoredBox(color: k.error),
                      ),
                    ),
                    Text(
                      label,
                      style: l.text(
                        16 * l.s,
                        weight: 600,
                        color: white ? const Color(0xFFFFFFFF) : k.error,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
