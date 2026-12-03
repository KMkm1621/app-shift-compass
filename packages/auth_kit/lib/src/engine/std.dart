import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'blocks.dart';
import 'box.dart';
import 'button.dart';
import 'controller.dart';
import 'css.dart';
import 'fonts.dart';
import 'icons.dart';
import 'look.dart';
import 'model.dart';
import 'screens.dart';

// The plain layouts of engine.js: `STD` (the standard screens), `stack`, `card` (+ `banded()`,
// `bandbox`), `phone`, and the shared ending every one of them gets (`finish()`, `NEXT`).

/// engine.js `NEXT`: the one next step that belongs to each kind of app (icon, title, words, action).
const Map<String, (String, String, String, String)> kAuNext = {
  'food': (
    'bell',
    'Get order updates',
    'Know when your food is on its way.',
    'Turn on',
  ),
  'shopping': (
    'bell',
    'Get delivery updates',
    'Know when it ships and when it arrives.',
    'Turn on',
  ),
  'finance': (
    'face',
    'Lock with Face ID',
    'Open the app with a glance, not a password.',
    'Turn on',
  ),
  'health': (
    'plus',
    'Connect Health',
    'Bring in your steps, sleep and workouts.',
    'Connect',
  ),
  'social': ('plus', 'Find your friends', "See who's already here.", 'Find'),
  'travel': (
    'bell',
    'Trip alerts',
    'Gate changes and delays, as they happen.',
    'Turn on',
  ),
  'learning': (
    'bell',
    'A daily nudge',
    'One reminder a day to keep your streak.',
    'Turn on',
  ),
  'productivity': (
    'face',
    'Lock with Face ID',
    'Keep your work private on this phone.',
    'Turn on',
  ),
  'entertainment': (
    'bell',
    'New episode alerts',
    'Know the moment your shows drop.',
    'Turn on',
  ),
  'music': (
    'plus',
    'Bring your playlists',
    'Import your music from other apps.',
    'Import',
  ),
  'games': ('plus', 'Add friends', 'Play with people you know.', 'Add'),
  'news': (
    'bell',
    'Morning briefing',
    'The top stories at 7am, once a day.',
    'Turn on',
  ),
  'photo': (
    'plus',
    'Back up your photos',
    'Keep every shot safe, on every device.',
    'Turn on',
  ),
  'design': (
    'plus',
    'Open on desktop',
    'Pick up your work on your computer.',
    'Send link',
  ),
  'weather': (
    'bell',
    'Severe weather alerts',
    'Warnings for your places, only when it matters.',
    'Turn on',
  ),
  'assistant': ('plus', 'Add the widget', 'Ask from your home screen.', 'Add'),
  'homeservices': (
    'plus',
    'Save your address',
    'Book in two taps next time.',
    'Add',
  ),
  'realestate': (
    'bell',
    'Save your search',
    'New homes the moment they list.',
    'Save',
  ),
  'medical': (
    'face',
    'Lock with Face ID',
    'Keep your health records private.',
    'Turn on',
  ),
  'pets': ('plus', 'Add your pet', 'Name, breed and birthday.', 'Add'),
  'auto': ('plus', 'Add your car', 'Make, model and plate.', 'Add'),
  'jobs': (
    'bell',
    'Job alerts',
    'New roles that match you, once a day.',
    'Turn on',
  ),
  'events': (
    'bell',
    'Event reminders',
    'A heads-up before doors open.',
    'Turn on',
  ),
  'sports': (
    'plus',
    'Pick your team',
    'Scores and news for your club.',
    'Pick',
  ),
  'dating': (
    'plus',
    'Add your photos',
    'Profiles with photos get more matches.',
    'Add',
  ),
  '': (
    'face',
    'Sign in faster with Face ID',
    'Skip the password next time.',
    'Turn on',
  ),
};

/// engine.js `NEXT_IC`.
const Map<String, List<AuIconPart>> kAuNextIcons = {
  'bell': [
    (
      'M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15zM10 20.5a2 2 0 0 0 4 0',
      1.8,
      1,
      false,
    ),
  ],
  'face': AuIcons.face,
  'plus': [('M12 5v14M5 12h14', 2, 1, false)],
};

extension AuStdBuild on AuBuild {
  /// The app's logo (`.au-logo`, axis `logo`); on the band it is drawn in the band's ink.
  AuBlock logo({bool onBand = false}) =>
      AuBlock(AuLogo(c: c, look: look, onBand: onBand));

  /// A status picture (`.au-art`): the icon on a soft tile of the accent, its strokes drawn on.
  AuBlock art(List<AuIconPart> icon) =>
      AuBlock(AuArt(c: c, look: look, icon: icon));

  /// The way back from "Check your email": Resend link, then a different email (engine.js STD.inbox).
  AuBlock inboxLinks() => AuBlock(AuInboxLinks(c: c, look: look));

  /// engine.js `finish()`: a done screen without an account card gets who is signed in (and how),
  /// one next step for this kind of app, and — when the screen has no main button — the way in.
  List<AuBlock> finish(List<AuBlock> blocks) {
    final hasBtn = blocks.any((x) => x.w is AuCta);
    return [
      AuBlock(AuFinish(c: c, look: look)),
      if (!hasBtn)
        cta(
          'Continue to $brand',
          submit: false,
          onTap: c.enter,
        ),
    ];
  }

  /// `.au-card`: the blocks on a white card (they rise with it).
  AuBlock card(List<AuBlock?> kids) => AuBlock(
    AuCardBox(
      look: look,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [for (final k in kids.whereType<AuBlock>()) k.w],
      ),
    ),
  );

  /// `bandbox`: the brand band with the logo and the headline on the colour; the colour stays put, its words rise.
  AuBlock bandbox(AuBlock? head) => AuBlock.group([
    logo(onBand: true),
    ?head,
  ], (kids) => AuBand(look: look, children: kids));
}

/// engine.js `STD`: the standard screens (stack is these, centred).
final Map<String, AuScreenBuilder> kStdScreens = {
  'signin': (b) => [
    b.logo(),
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
    b.logo(),
    b.head(AuWords.signupTitle, AuWords.signupSub(b.brand)),
    b.alert(),
    b.form(),
    if (b.c.ax.terms == 'box') b.terms(),
    b.cta(
      AuWords.signupCta,
      extra: [if (b.c.ax.terms == 'notice') b.signupNotice()],
    ),
    b.providers(),
    b.grow(),
    b.switchRow('Already have an account?', 'Sign in', 'signin'),
  ],
  'forgot': (b) => [
    b.head(AuWords.forgotTitle, AuWords.forgotSub),
    b.alert(),
    b.form(),
    b.cta(AuWords.forgotCta),
  ],
  'inbox': (b) => [
    b.art(AuIcons.mail),
    b.head(AuWords.inboxTitle, 'We sent a sign-in link to **${b.c.email}**.'),
    b.cta(AuWords.inboxCta),
    b.inboxLinks(),
  ],
  'verify': (b) => [
    b.head(
      AuWords.verifyTitle,
      AuWords.verifySub(
        (b.c.vals['phone'] as String?)?.isNotEmpty == true
            ? b.c.phoneShown
            : b.c.email,
      ),
    ),
    b.code(),
    (b.c.vals['phone'] as String?)?.isNotEmpty == true
        ? b.resend('phone', 'Change number')
        : b.resend('signup', 'Change email'),
  ],
  'done': (b) => [
    b.art(AuIcons.done),
    b.head(
      AuWords.doneTitle(b.c.vals['name'] as String?),
      AuWords.doneSub(b.brand),
    ),
  ],
};

/// 1. Stack: the standard screens, centred.
final Map<String, AuScreenBuilder> kStackScreens = kStdScreens;

/// engine.js `banded(fn)`: run a standard screen, put its headline on the band and the rest in the card.
AuScreenBuilder banded(AuScreenBuilder fn) => (b) {
  final out = fn(b).whereType<AuBlock>().where((x) => x.w is! AuArt).toList();
  final head = out.where((x) => x.w is AuHead).firstOrNull;
  final rest = out.where((x) => x != head).toList();
  return [b.bandbox(head), if (rest.isNotEmpty) b.card(rest)];
};

/// 10. Card: a white card over a band of the brand colour.
final Map<String, AuScreenBuilder> kCardScreens = {
  'signin': (b) => [
    b.bandbox(b.head(AuWords.signinTitle, AuWords.signinSub(b.brand))),
    b.card([b.alert(), b.form(), b.forgotRow(), b.cta(AuWords.signinCta)]),
    b.providers(),
    b.grow(),
    b.switchRow('New to ${b.brand}?', 'Create account', 'signup'),
  ],
  'signup': (b) => [
    b.bandbox(b.head(AuWords.signupTitle, AuWords.signupSub(b.brand))),
    b.card([
      b.alert(),
      b.form(),
      if (b.c.ax.terms == 'box') b.terms(),
      b.cta(
        AuWords.signupCta,
        extra: [if (b.c.ax.terms == 'notice') b.signupNotice()],
      ),
    ]),
    b.providers(),
    b.grow(),
    b.switchRow('Already have an account?', 'Sign in', 'signin'),
  ],
  'forgot': (b) => [
    b.bandbox(b.head(AuWords.forgotTitle, AuWords.forgotSub)),
    b.card([b.alert(), b.form(), b.cta(AuWords.forgotCta)]),
  ],
  'inbox': banded(kStdScreens['inbox']!),
  'verify': banded(kStdScreens['verify']!),
  'done': banded(kStdScreens['done']!),
};

/// 6. Phone first: one number, a code, done.
final Map<String, AuScreenBuilder> kPhoneScreens = {
  'phone': (b) => [
    b.logo(),
    b.head(AuWords.phoneTitle, AuWords.phoneSub),
    b.alert(),
    b.form(),
    b.phoneCta(),
    b.providers(),
  ],
  'verify': kStdScreens['verify']!,
  'done': kStdScreens['done']!,
};

// ---- Blocks ------------------------------------------------------------------------------

/// The app's logo (`.au-logo`): its mark in the accent (on the band: the band's ink), sized by the
/// `logo` axis (`top-lg` 64 centred · `top-sm` 40 · `wordmark` 32 + name · `none`); with the keyboard
/// open it shrinks (`kblogo: shrink`, scale .6) or goes (`hide`).
class AuLogo extends StatelessWidget {
  const AuLogo({
    super.key,
    required this.c,
    required this.look,
    this.onBand = false,
    this.margin,
  });
  final AuthController c;
  final AuLook look;
  final bool onBand;

  /// The family's own (top, bottom) margins (marquee's sheet: 0 / 14; aurora's welcome: 24 / 32).
  final (double, double)? margin;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k, ax = c.ax;
    final kind = ax.logo;
    if (kind == 'none') return const SizedBox(width: double.infinity);
    final col = onBand ? k.onBand : k.accent;
    final size = switch (kind) {
      'top-lg' => 64.0,
      'wordmark' => 32.0,
      _ => 40.0,
    };
    final mark = AuMark(
      mark: c.app.mark,
      color: col,
      size: size,
      letter: c.app.brand.trim().isEmpty
          ? 'S'
          : c.app.brand.trim()[0].toUpperCase(),
      font: AuFonts.display(l.titleType, size: 30, weight: 700),
    );
    final Widget row = kind == 'wordmark'
        ? Row(
            children: [
              mark,
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  c.app.brand,
                  style: AuFonts.display(
                    l.titleType,
                    size: 20 * l.s,
                    weight: 700,
                    color: onBand ? k.onBand : k.ink,
                    height: 1.2,
                    ls: -.01,
                  ),
                ),
              ),
            ],
          )
        : Align(
            alignment: kind == 'top-lg'
                ? Alignment.center
                : AlignmentDirectional.centerStart,
            child: mark,
          );
    final kb = c.kb;
    if (kb && ax.kblogo == 'hide') {
      return const SizedBox(width: double.infinity);
    }
    final top = margin?.$1 ?? (kind == 'top-lg' ? 4.0 : 8.0),
        bottom = margin?.$2 ?? (kind == 'top-lg' ? 20.0 : 32.0);
    final shrink = kb && ax.kblogo == 'shrink';
    return Padding(
      padding: EdgeInsets.only(
        top: shrink ? 0 : top,
        bottom: shrink ? 8 : bottom,
      ),
      child: Transform.scale(
        scale: shrink ? .6 : 1,
        alignment: Alignment.topCenter,
        child: row,
      ),
    );
  }
}

/// A status picture (`.au-art`): 96 px, radius 28, the accent at 10 % on the page; the icon 48 px.
class AuArt extends StatelessWidget {
  const AuArt({
    super.key,
    required this.c,
    required this.look,
    required this.icon,
  });
  final AuthController c;
  final AuLook look;
  final List<AuIconPart> icon;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    return Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 28),
      child: Align(
        alignment: l.center
            ? Alignment.center
            : AlignmentDirectional.centerStart,
        child: AuBox(
          radius: BorderRadius.circular(28),
          color: cmix(k.accent, .1, k.bg),
          child: SizedBox(
            width: 96,
            height: 96,
            child: Center(child: AuIcon(icon, color: k.accent, size: 48)),
          ),
        ),
      ),
    );
  }
}

/// "Resend link" and "Use a different email" under "Check your email" (STD.inbox: a link, no countdown).
class AuInboxLinks extends StatelessWidget {
  const AuInboxLinks({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final l = look;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // the links' 4 px padding hangs out of the column (margin 0 −4px); centred, it cancels out
    Widget link(String t, VoidCallback f) => Transform.translate(
      offset: Offset(l.center ? 0 : (rtl ? 4 : -4), 0),
      child: AuLink(t, look: l, onTap: f),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: l.center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          link('Resend link', () => c.say('We sent a new code.')),
          const SizedBox(height: 8),
          link('Use a different email', () => c.link('forgot')),
        ],
      ),
    );
  }
}

/// The brand band (`.au-bandbox`): the colour from the top edge, the logo and words on it, rounded below.
class AuBand extends StatelessWidget {
  const AuBand({super.key, required this.look, required this.children});
  final AuLook look;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    // margin 0 −gutter: the band runs edge to edge; padding (status + top + 4) gutter 64
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth + 2 * l.gutter;
        return SizedBox(
          width: box.maxWidth,
          child: OverflowBox(
            minWidth: w,
            maxWidth: w,
            alignment: Alignment.topCenter,
            fit: OverflowBoxFit.deferToChild,
            child: AuBox(
              radius: const BorderRadius.vertical(bottom: Radius.circular(32)),
              color: k.band,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  l.gutter,
                  l.status + AuLook.top + 4,
                  l.gutter,
                  64,
                ),
                child: AuOnBand(
                  look: l,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// `.au-card`: white, radius 24, padding 22 18 20, pulled 40 px up over the band and 6 px wider.
class AuCardBox extends StatelessWidget {
  const AuCardBox({super.key, required this.look, required this.child});
  final AuLook look;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final k = look.k;
    // margin −40px −6px 0: drawn 40 px higher, taking 40 px less
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth + 12;
        return _PullUp(
          by: 40,
          child: SizedBox(
            width: box.maxWidth,
            child: OverflowBox(
              minWidth: w,
              maxWidth: w,
              fit: OverflowBoxFit.deferToChild,
              child: AuBox(
                radius: BorderRadius.circular(24),
                color: k.bg,
                shadows: [
                  cssShadow(
                    0,
                    18,
                    40,
                    const Color.fromRGBO(16, 16, 24, .22),
                    spread: -16,
                  ),
                  cssShadow(0, 1, 2, const Color.fromRGBO(16, 16, 24, .06)),
                ],
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A negative top margin: the child is laid out whole, drawn [by] px higher, and takes [by] px less.
class _PullUp extends SingleChildRenderObjectWidget {
  const _PullUp({required this.by, super.child});
  final double by;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPullUp(by);
  @override
  void updateRenderObject(BuildContext context, _RenderPullUp r) => r.by = by;
}

class _RenderPullUp extends RenderProxyBox {
  _RenderPullUp(this._by);
  double _by;
  set by(double v) {
    if (v != _by) {
      _by = v;
      markNeedsLayout();
    }
  }

  @override
  void performLayout() {
    child!.layout(
      constraints.loosen().copyWith(minWidth: constraints.minWidth),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(child!.size.width, math.max(0, child!.size.height - _by)),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      context.paintChild(child!, offset.translate(0, -_by));

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintOffset(
        offset: Offset(0, -_by),
        position: position,
        hitTest: (r, p) => child!.hitTest(r, position: p),
      );

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.translateByDouble(0, -_by, 0, 1);
}

/// The shared ending (`.au-fin`, finish.css): the account (avatar, name, how you got in) and one next
/// step for this kind of app; both in the design's own colours, so it sits right on light and deep.
class AuFinish extends StatelessWidget {
  const AuFinish({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final r = c.vals['reset'] == true;
    final fresh =
        !r &&
        (c.history.contains('signup') ||
            c.history.contains('phone') ||
            c.history.contains('verify'));
    // who is in: the name typed (or the app's user), else how they signed in
    final name = c.accountLabel;
    final phone = (c.vals['phone'] as String?) ?? '';
    final who = phone.isNotEmpty ? c.phoneShown : c.email;
    final ini = name
        .split(RegExp(r'\s+'))
        .where((x) => x.isNotEmpty)
        .map((x) => x[0])
        .take(2)
        .join()
        .toUpperCase();
    final meta = r
        ? 'New password saved'
        : c.vals['passkey'] == true
        ? 'Passkey on this phone'
        : fresh
        ? 'Account created just now'
        : 'Signed in just now';
    final (ic, t, sub, act) = kAuNext[c.design.cat ?? ''] ?? kAuNext['']!;
    final radius = BorderRadius.circular(math.min(16, l.r + 4));
    final tile = cmix(k.ink, .05, k.bg);
    final ring = AuInset(cmix(k.ink, .08, kTransparent), spread: 1);
    final b15 = l.text(15 * l.s, weight: 600, color: k.ink, height: 1.3);
    final s14 = l.text(14 * l.s, color: k.muted, height: 1.35);
    final acct = AuBox(
      radius: radius,
      color: tile,
      insets: [ring],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: k.primary,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    ini,
                    style: l.text(
                      15 * l.s,
                      weight: 650,
                      color: k.onPrimary,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CssText(name, b15),
                      const SizedBox(height: 2),
                      Text(
                        who,
                        style: s14,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 54),
              child: Row(
                children: [
                  AuStroke(AuIcons.checkD, color: l.ok, size: 14, width: 2.6),
                  const SizedBox(width: 5),
                  Flexible(
                    child: CssText(
                      meta,
                      l.text(
                        13 * l.s,
                        weight: 600,
                        color: k.ink,
                        height: 1.375,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final on = c.finOn;
    final next = Semantics(
      button: true,
      child: GestureDetector(
        onTap: on ? null : () => c.finNext(t),
        child: AuBox(
          radius: radius,
          color: tile,
          insets: [ring],
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  AuBox(
                    radius: BorderRadius.circular(12),
                    color: cmix(k.accent, .14, k.bg),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Center(
                        child: AuIcon(
                          kAuNextIcons[ic]!,
                          color: k.accent,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CssText(t, b15),
                        const SizedBox(height: 2),
                        CssText(sub, s14),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    on ? 'Done' : act,
                    style: l.text(
                      14 * l.s,
                      weight: 650,
                      color: on ? l.ok : k.accent,
                      height: 1.375,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: l.finTop ?? (l.staged ? 14 : 20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          acct,
          if (!r) ...[const SizedBox(height: 10), next],
        ],
      ),
    );
  }
}
