import 'package:flutter/widgets.dart';

import 'blocks.dart';
import 'box.dart';
import 'button.dart';
import 'code.dart';
import 'controller.dart';
import 'css.dart';
import 'icons.dart';
import 'look.dart';
import 'model.dart';
import 'keypad.dart';
import 'std.dart';

/// One block of a screen, top to bottom (engine.js `s.append(...)`).
class AuBlock {
  const AuBlock(
    this.w, {
    this.enter = true,
    this.grow = false,
    this.minGrow = 16,
    this.pinned = false,
  }) : kids = null,
       wrap = null;

  /// A box that does not rise itself but holds blocks that do (the card's band: its colour
  /// stays put, the logo and the words rise). [wrap] lays out the kids once entered.
  const AuBlock.group(
    List<AuBlock> this.kids,
    Widget Function(List<Widget>) this.wrap,
  ) : w = const SizedBox.shrink(),
      enter = false,
      grow = false,
      minGrow = 16,
      pinned = false;
  final List<AuBlock>? kids;

  /// Sits in the pinned foot (`.au-pin`, engine.js `c.pinned`): over the home bar, under the scroll.
  final bool pinned;
  final Widget Function(List<Widget>)? wrap;

  /// A spacer that takes the room left (`.au-grow`, at least [minGrow] px).
  const AuBlock.grow({this.minGrow = 16})
    : w = const SizedBox.shrink(),
      enter = false,
      grow = true,
      kids = null,
      wrap = null,
      pinned = false;
  final Widget w;

  /// Rises in with the entrance (`data-enter`); alerts and spacers don't.
  final bool enter;
  final bool grow;
  final double minGrow;
}

/// What a family's screen builder works with (engine.js's block helpers bound
/// to one screen): `b.head(...)`, `b.form()`, `b.cta(...)`, … Each returns an
/// [AuBlock]. A design's `copy` replaces the head's words, with `{brand}`,
/// `{first}`, `{name}`, `{email}` and `{phone}` filled in.
class AuBuild {
  AuBuild(this.c, this.look) : btn = c.btn;
  final AuthController c;
  final AuLook look;
  final AuButtonState btn;

  String get brand => c.app.brand;
  String get screen => c.screen;

  String _fill(String x) {
    final who = (c.vals['name'] as String?)?.trim().isNotEmpty == true
        ? (c.vals['name'] as String).trim()
        : c.opts.samples
        ? c.sampleName
        : c.userName;
    // no name known (an app before sign-in): "Welcome back, {first}" reads "Welcome back"
    if (who.isEmpty) x = x.replaceAll(RegExp(r',?\s*\{(first|name)\}'), '');
    return x
        .replaceAll('{brand}', brand)
        .replaceAll('{first}', who.split(' ').first)
        .replaceAll('{name}', who)
        .replaceAll('{email}', c.email)
        .replaceAll('{phone}', c.phoneShown);
  }

  /// The headline (the design's `copy[screen]` wins).
  AuBlock head(String title, [String sub = '']) {
    final cp = c.design.copy[screen];
    final t = cp != null ? _fill(cp.$1) : title,
        s = cp != null ? _fill(cp.$2) : sub;
    return AuBlock(
      AuHead(
        look: look,
        title: t,
        sub: s,
        rise: c.fam.stage,
        center: look.center,
      ),
    );
  }

  AuBlock alert() =>
      AuBlock(AuAlert(c: c, look: look, kind: c.alert), enter: false);
  AuBlock form() =>
      AuBlock(AuForm(c: c, look: look, fields: c.fields.values.toList()));
  AuBlock forgotRow() =>
      AuBlock(AuForgotRow(look: look, onTap: () => c.link('forgot')));

  /// The main button; [submit] = it sends the form (its answers apply). [extra] sits under it.
  AuBlock cta(
    String label, {
    VoidCallback? onTap,
    bool submit = true,
    List<Widget> extra = const [],
  }) => AuBlock(
    AuCta(
      look: look,
      children: [
        AuMainButton(
          c: c,
          look: look,
          label: label,
          b: btn,
          submit: submit,
          onTap: onTap ?? c.submit,
        ),
        ...extra,
      ],
    ),
  );
  Widget ghost(String label, VoidCallback onTap) =>
      AuGhostButton(look: look, label: label, onTap: onTap);
  AuBlock? providers({bool divider = true}) => c.providers().isEmpty
      ? null
      : AuBlock(AuProviders(c: c, look: look, divider: divider));
  AuBlock switchRow(String q, String a, String go) =>
      AuBlock(AuSwitchRow(look: look, q: q, a: a, onTap: () => c.link(go)));
  AuBlock terms() => AuBlock(AuTerms(c: c, look: look));
  AuBlock code() => AuBlock(AuCode(c: c, look: look, code: c.code!));
  AuBlock resend(String go, String label) =>
      AuBlock(AuResend(c: c, look: look, back: go, backLabel: label));
  AuBlock grow() => const AuBlock.grow();

  /// "By continuing, you agree to the Terms and Privacy Policy." under the phone's button.
  Widget phoneNotice() =>
      AuNotice(look: look, lead: 'By continuing, you agree to the ');

  /// "By tapping Create account, you agree to …" (`terms: 'notice'`).
  Widget signupNotice() => AuNotice(
    look: look,
    lead: 'By tapping ${AuWords.signupCta}, you agree to the ',
  );

  /// The sign-up button, with the consent notice under it when the design asks for one.
  AuBlock signupCta() => cta(
    AuWords.signupCta,
    extra: [if (c.ax.terms == 'notice') signupNotice()],
  );

  /// The number screen's button with its notice (engine.js `cta(W.phone.cta, notice)`).
  AuBlock phoneCta() => cta(AuWords.phoneCta, extra: [phoneNotice()]);
}

/// A family's screens: name → blocks (engine.js `FAMILIES[x][screen](c, s)`).
typedef AuScreenBuilder = List<AuBlock?> Function(AuBuild b);

/// C. Clean (CLEAN.md, clean.css).
final Map<String, AuScreenBuilder> kCleanScreens = {
  'signin': (b) => [
    AuBlock(CleanLogo(b: b)),
    b.head(AuWords.signinTitle, AuWords.signinSub(b.brand)),
    b.alert(),
    b.form(),
    b.forgotRow(),
    b.cta(AuWords.signinCta),
    b.providers(),
    b.grow(),
    b.switchRow('New to ${b.brand}?', 'Create account', 'signup'),
  ],
  'signup': (b) => [
    b.head(AuWords.signupTitle, AuWords.signupSub(b.brand)),
    b.alert(),
    b.form(),
    if (b.c.ax.terms == 'box') b.terms(),
    b.signupCta(),
    b.providers(),
    b.grow(),
    b.switchRow('Already have an account?', 'Sign in', 'signin'),
  ],
  'forgot': (b) => [
    b.head(
      'Forgot password?',
      "Enter the email you use and we'll send you a code to reset it.",
    ),
    b.alert(),
    b.form(),
    b.cta('Send code'),
    b.grow(),
    b.switchRow('Remembered it?', 'Back to sign in', 'signin'),
  ],
  'inbox': (b) => [
    AuBlock(CleanArt(look: b.look, icon: AuIcons.mail, c: b.c)),
    b.head(AuWords.inboxTitle, 'We sent a 6-digit code to **${b.c.email}**.'),
    b.cta(
      'Enter the code',
      submit: false,
      onTap: () => b.c.go('verify'),
      extra: [
        b.ghost(AuWords.inboxCta, () => b.c.say('Opening your email app.')),
      ],
    ),
    b.grow(),
    b.switchRow('Wrong email?', 'Change it', 'forgot'),
  ],
  'verify': (b) => [
    b.head(
      b.c.vals['resetting'] == true ? 'Enter the code' : 'Verify your email',
      AuWords.verifySub(b.c.email),
    ),
    b.code(),
    b.resend(
      b.c.vals['resetting'] == true ? 'forgot' : 'signup',
      'Change email',
    ),
  ],
  'reset': (b) => [
    b.head(
      'Create a new password',
      'Use at least 8 characters. Make it one you have not used here before.',
    ),
    b.alert(),
    b.form(),
    b.cta('Save password'),
  ],
  'done': (b) {
    final c = b.c;
    final r = c.vals['reset'] == true,
        fresh = !r && c.history.contains('signup');
    final title = r
        ? 'Password updated'
        : fresh
        ? c.greet("You're all set")
        : c.greet('Welcome back');
    final sub = r
        ? 'Use your new password next time you sign in.'
        : fresh
        ? 'Your ${b.brand} account is ready.'
        : "You're signed in to ${b.brand}.";
    return [
      AuBlock(CleanArt(look: b.look, icon: AuIcons.done, c: c, done: true)),
      b.head(title, sub),
      AuBlock(CleanAccount(b: b, reset: r, fresh: fresh)),
      if (!r) AuBlock(CleanNext(b: b)),
      b.grow(),
      b.cta(
        r ? 'Back to sign in' : 'Continue to ${b.brand}',
        submit: false,
        onTap: r ? c.restart : c.enter,
      ),
    ];
  },
};

/// S. Scene (the category picture on a stage; scenes.css).
final Map<String, AuScreenBuilder> kSceneScreens = {
  'welcome': (b) => [
    b.head(
      'Welcome to ${b.brand}',
      b.c.app.tagline ?? 'Sign in or create an account.',
    ),
    b.providers(divider: false),
    AuBlock(
      AuCta(
        look: b.look,
        children: [
          AuMainButton(
            c: b.c,
            look: b.look,
            label: 'Create account',
            b: b.btn,
            submit: false,
            onTap: () => b.c.go('signup'),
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
  ],
  'signin': (b) => [
    b.head(AuWords.signinTitle, AuWords.signinSub(b.brand)),
    b.alert(),
    b.form(),
    b.forgotRow(),
    b.cta(AuWords.signinCta),
  ],
  'signup': (b) => [
    b.head(AuWords.signupTitle, AuWords.signupSub(b.brand)),
    b.alert(),
    b.form(),
    if (b.c.ax.terms == 'box') b.terms(),
    b.signupCta(),
  ],
  'forgot': (b) => [
    b.head('Forgot password?', "Enter your email and we'll send you a code."),
    b.alert(),
    b.form(),
    b.cta('Send code'),
  ],
  'verify': (b) => [
    b.head(
      b.c.vals['resetting'] == true ? 'Enter the code' : 'Verify your email',
      AuWords.verifySub(b.c.email),
    ),
    b.code(),
    b.resend(
      b.c.vals['resetting'] == true ? 'forgot' : 'signup',
      'Change email',
    ),
  ],
  'reset': (b) => [
    b.head('Create a new password', 'At least 8 characters.'),
    b.alert(),
    b.form(),
    b.cta('Save password'),
  ],
  'done': (b) {
    final c = b.c;
    final fresh = c.history.contains('signup'), r = c.vals['reset'] == true;
    return [
      b.head(
        r
            ? 'Password updated'
            : fresh
            ? c.greet("You're all set")
            : c.greet('Welcome back'),
        r
            ? "You're signed in with your new password."
            : "You're signed in to ${b.brand}.",
      ),
      b.cta(
        'Continue to ${b.brand}',
        submit: false,
        onTap: c.enter,
      ),
    ];
  },
};

/// S2. Scene with a phone number (one number, a code, done).
final Map<String, AuScreenBuilder> kScenePhoneScreens = {
  'phone': (b) => [
    b.head(AuWords.phoneTitle, AuWords.phoneSub),
    b.alert(),
    b.form(),
    b.phoneCta(),
    b.providers(),
  ],
  'verify': (b) => [
    b.head('Enter the code', AuWords.verifySub(b.c.phoneShownOrEmpty)),
    b.code(),
    b.resend('phone', 'Change number'),
  ],
  'done': (b) => [
    b.head("You're in", 'Welcome to ${b.brand}.'),
    b.cta('Continue', submit: false, onTap: b.c.enter),
  ],
};

/// The screen builders per family (phase 2 adds the other layouts here).
final Map<String, Map<String, AuScreenBuilder>> kAuScreens = {
  'clean': kCleanScreens,
  'scene': kSceneScreens,
  'scenePhone': kScenePhoneScreens,
  'stack': kStackScreens,
  'card': kCardScreens,
  'phone': kPhoneScreens,
  'keypad': kKeypadScreens,
};

// ---- Clean's own blocks (clean.css) -------------------------------------------------

/// The app's icon: the brand colour with the mark in white, a squircle with a soft top light (48 px, radius 13).
class CleanLogo extends StatelessWidget {
  const CleanLogo({super.key, required this.b});
  final AuBuild b;
  @override
  Widget build(BuildContext context) {
    final c = b.c, k = c.colors;
    final grad = c.design.look == 'grad';
    final tile = AuBox(
      radius: BorderRadius.circular(13),
      color: grad ? null : k.primary,
      gradient: grad
          ? cssLinear(135, const Size(48, 48), [
              k.primary,
              hexColor(c.design.palette['grad']!),
            ])
          : null,
      shadows: [
        auShadow(0, 1, 2, const Color(0x1F101828)),
        auShadow(0, 4, 10, const Color(0x2E101828), spread: -4),
      ],
      insets: const [AuInset(Color(0x1AFFFFFF), spread: 1)],
      child: SizedBox(
        width: 48,
        height: 48,
        child: Stack(
          children: [
            // the top light: linear-gradient(180deg, rgb(255 255 255 / .16), transparent 60%)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(13),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x29FFFFFF), Color(0x00FFFFFF)],
                    stops: [0, .6],
                  ),
                ),
              ),
            ),
            Center(
              child: AuMark(
                mark: c.app.mark,
                color: k.onPrimary,
                size: 26,
                letter: c.app.brand.trim().isEmpty
                    ? 'S'
                    : c.app.brand.trim()[0].toUpperCase(),
                font: b.look.text(30, weight: 700),
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: c.kb ? 8 : 24),
      // keyboard open: the whole logo row scales to .6 about its top centre (`.au[data-kb] .au-logo`)
      child: Transform.scale(
        scale: c.kb ? .6 : 1,
        alignment: Alignment.topCenter,
        // `logo: 'top-lg'` makes the row a column: the tile sits in the middle (au-auto-parts)
        child: Align(
          alignment: c.ax.logo == 'top-lg'
              ? Alignment.center
              : AlignmentDirectional.centerStart,
          child: tile,
        ),
      ),
    );
  }
}

/// Status screens: the icon on a "featured icon" (two soft rings of the brand tint); its strokes draw on.
class CleanArt extends StatelessWidget {
  const CleanArt({
    super.key,
    required this.look,
    required this.icon,
    required this.c,
    this.done = false,
  });
  final AuLook look;
  final List<AuIconPart> icon;
  final AuthController c;
  final bool done;
  @override
  Widget build(BuildContext context) {
    final k = look.k;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 16, bottom: 28, start: 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AuBox(
          radius: BorderRadius.circular(28),
          color: cmix(k.primary, done ? .12 : .10, const Color(0xFFFFFFFF)),
          shadows: [auRing(8, cmix(k.primary, .05, const Color(0xFFFFFFFF)))],
          child: SizedBox(
            width: 56,
            height: 56,
            child: Center(child: AuIcon(icon, color: k.primary, size: 26)),
          ),
        ),
      ),
    );
  }
}

/// The account card on "you're in": avatar, name and email, and one fact (verified · just now · signed out elsewhere).
class CleanAccount extends StatelessWidget {
  const CleanAccount({
    super.key,
    required this.b,
    required this.reset,
    required this.fresh,
  });
  final AuBuild b;
  final bool reset, fresh;
  @override
  Widget build(BuildContext context) {
    final l = b.look, c = b.c, k = l.k;
    // who is in: the name typed (or the app's user), else how they signed in
    final name = c.accountLabel;
    final ini = name
        .split(RegExp(r'\s+'))
        .where((x) => x.isNotEmpty)
        .map((x) => x[0])
        .take(2)
        .join()
        .toUpperCase();
    final meta = reset
        ? 'Signed out on your other devices'
        : fresh
        ? 'Email verified'
        : 'Signed in just now';
    final metaColor = reset ? l.ink2 : const Color(0xFF11683A);
    return AuBox(
      radius: BorderRadius.circular(14),
      color: const Color(0xFFFFFFFF),
      shadows: [auShadow(0, 1, 2, const Color(0x0A101828))],
      insets: [AuInset(l.hair, spread: 1)],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cmix(k.primary, .12, const Color(0xFFFFFFFF)),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    ini,
                    style: l.text(
                      15 * l.s,
                      weight: 600,
                      color: k.primary,
                      height: 1,
                      ls: .01,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: l.text(
                          15 * l.s,
                          weight: 600,
                          color: l.ink,
                          height: 1.375,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.email,
                        style: l.text(14 * l.s, color: l.ink2, height: 1.375),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 56),
              child: Container(
                padding: const EdgeInsetsDirectional.only(
                  start: 6,
                  end: 8,
                  top: 4,
                  bottom: 4,
                ),
                decoration: BoxDecoration(
                  color: reset
                      ? const Color(0xFFF2F3F5)
                      : const Color(0xFFECF8F1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    reset
                        ? AuIcon(AuIcons.lock, color: metaColor, size: 13)
                        : AuStroke(
                            AuIcons.checkD,
                            color: metaColor,
                            size: 13,
                            width: 2.6,
                          ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        meta,
                        style: l.text(
                          13 * l.s,
                          weight: 600,
                          color: metaColor,
                          height: 1.375,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The one useful next step under the card ("Sign in faster with Face ID · Turn on"): a quiet row, not a second button.
class CleanNext extends StatelessWidget {
  const CleanNext({super.key, required this.b});
  final AuBuild b;
  @override
  Widget build(BuildContext context) {
    final l = b.look, c = b.c;
    final on = c.nextOn;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GestureDetector(
        onTap: on ? null : c.faceIdOn,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F8FA),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              AuBox(
                radius: BorderRadius.circular(12),
                color: const Color(0xFFFFFFFF),
                insets: [AuInset(l.hair, spread: 1)],
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: AuIcon(AuIcons.face, color: l.ink, size: 22),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sign in faster with Face ID',
                      style: l.text(
                        15 * l.s,
                        weight: 600,
                        color: l.ink,
                        height: 1.375,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Skip the password next time.',
                      style: l.text(14 * l.s, color: l.ink2, height: 1.375),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                on ? 'On' : 'Turn on',
                style: l.text(
                  14 * l.s,
                  weight: 600,
                  color: on ? const Color(0xFF11683A) : l.k.accent,
                  height: 1.375,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
