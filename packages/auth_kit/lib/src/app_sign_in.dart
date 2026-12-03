import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart'
    show Theme, ThemeData, TextTheme, ColorScheme;
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

import '../auth_kit.dart' show ensureAuthScenes;
import 'engine/color.dart';
import 'engine/controller.dart';
import 'engine/fonts.dart';
import 'engine/model.dart';
import 'engine/view.dart';

/// `app`: the design plays in the app's colours (its theme, or [AppSignIn.colors]);
/// `original`: in the colours it was designed in (the app's name, words and fonts still go in).
enum AuLooks { app, original }

/// The app's colours for a sign-in design. Every role is optional: what is
/// left out comes from the design. The kit keeps every pair readable (text
/// 4.5 : 1, borders 3 : 1) whatever is passed, and stays on a light page.
@immutable
class AuAppColors {
  const AuAppColors({this.primary, this.background, this.ink, this.accent});

  /// The brand colour: the main button, the links, the stage of a scene.
  final Color? primary;

  /// The page (light). A dark colour is ignored: the designs are drawn light.
  final Color? background;

  /// The words on the page.
  final Color? ink;

  /// A second colour for highlights and glows (optional).
  final Color? accent;

  /// From the app's theme: its primary for the button, its surface and text
  /// for the page (a dark theme keeps the design's light page).
  factory AuAppColors.fromScheme(ColorScheme s) {
    final light = s.surface.computeLuminance() > .5;
    return AuAppColors(
      primary: s.primary,
      background: light ? s.surface : null,
      ink: light ? s.onSurface : null,
      accent: s.secondary,
    );
  }
}

/// Email and password (`signin`, and the returning-user screens) → the answer.
typedef AuSignInCall = FutureOr<String> Function(String email, String password);

/// A new account → the answer (`ok` goes on to the code; `signedIn` skips it).
typedef AuSignUpCall =
    FutureOr<String> Function(String name, String email, String password);

/// One value (a code, a new password, an invite) → the answer.
typedef AuValueCall = FutureOr<String> Function(String value);

/// Sends something (a reset code, a sign-in code by text or email); throws when it cannot.
typedef AuSendCall = FutureOr<void> Function(String to);

/// A provider or a device check (Apple, Google, a passkey) → the answer.
typedef AuProviderCall = FutureOr<String> Function();

/// Sign out (`true`: on every device) → the answer.
typedef AuSignOutCall = FutureOr<String> Function(bool everywhere);

/// Any screen, before the callbacks above: return an answer to take over, or null.
typedef AuScreenCall =
    FutureOr<String?> Function(String screen, Map<String, Object?> values);

/// An app's sign-in, sign-up and verification flow from the Auth Kit: one
/// tested design, in the app's own name, colours, fonts and words, wired to
/// the app's real auth calls (Supabase, Firebase or its own server).
///
/// ```dart
/// AppSignIn(
///   design: AuthDesigns.foodBowl,
///   brand: 'Greenbowl',
///   copy: const {'welcome': ('Hungry?', 'Sign in and your usual is one tap away.')},
///   onSignIn: (email, password) async => auth.signIn(email, password),
///   onSignUp: (name, email, password) async => auth.signUp(name, email, password),
///   onReset: (email) => auth.sendResetCode(email),
///   onVerify: (code) async => auth.verify(code),
///   onApple: () async => auth.apple(), onGoogle: () async => auth.google(),
///   onDone: () => context.go('/home'),
/// )
/// ```
///
/// Each call returns an [AuResult] (`ok`, `wrong`, `offline`, `locked`,
/// `failed`, `exists`, `needsVerify`, `signedIn`, `cancelled`) and the design
/// shows the matching state. While a call runs the main button is busy. A
/// call that throws reads as `offline` when the error is a network failure,
/// else `failed`; throw [AuAuthException] to give a precise answer.
///
/// Colours, fonts and the name come from the app's [ThemeData] and its
/// `MaterialApp.title` unless they are passed. Right-to-left follows the
/// ambient [Directionality], Reduce Motion `MediaQuery.disableAnimations`,
/// the text size the app's text scaler, the safe areas
/// `MediaQuery.viewPadding`; the real keyboard pushes the form up.
class AppSignIn extends StatefulWidget {
  const AppSignIn({
    super.key,
    required this.design,
    this.look = AuLooks.app,
    this.brand,
    this.copy = const {},
    this.tagline,
    this.mark,
    this.topics,
    this.user,
    this.onSignIn,
    this.onSignUp,
    this.onReset,
    this.onVerify,
    this.onNewPassword,
    this.onPhone,
    this.onEmailCode,
    this.onInvite,
    this.onWaitlist,
    this.onPasskey,
    this.onSignOut,
    this.onDeleteAccount,
    this.onApple,
    this.onGoogle,
    this.onScreen,
    this.onDone,
    this.doneHold = const Duration(milliseconds: 2400),
    this.colors,
    this.fonts,
    this.reduced,
    this.onController,
  });

  /// The tested design (`AuthDesigns.<name>`).
  final AuthDesign design;
  final AuLooks look;

  /// The app's name (default: the `MaterialApp.title`).
  final String? brand;

  /// The app's own words per screen: `{'signin': ('Welcome back', 'Your orders are waiting.')}`.
  /// `{brand}`, `{first}`, `{name}`, `{email}` and `{phone}` are filled in.
  /// Screens left out keep the design's words.
  final Map<String, (String, String)> copy;

  /// The app's one-line promise, on the welcome screens that show one.
  final String? tagline;

  /// The logo mark: one of the kit's marks (`leaf`, `bowl`, `bag`, `heart` …;
  /// default `monogram`, the name's first letter).
  final String? mark;

  /// The app's own topics, for the designs that show a few (interests, a home behind the sheet).
  final List<String>? topics;

  /// The person a returning-user design greets ("Continue as Sam"): (name, email).
  final (String, String)? user;

  /// Email and password. Also the returning-user screens and the check before deleting an account.
  final AuSignInCall? onSignIn;

  /// A new account (name may be '' when the design does not ask; email '' on a username flow).
  final AuSignUpCall? onSignUp;

  /// Forgot password: send the code or link to this email. The design never says whether
  /// an account exists; it says so only when the call throws (offline, failed).
  final AuSendCall? onReset;

  /// The 6-digit code (sign-up, reset, phone, two-step): `ok` or `wrong`.
  final AuValueCall? onVerify;

  /// The new password after a reset code.
  final AuValueCall? onNewPassword;

  /// Phone designs: text a code to this number (E.164, `+14155550132`).
  final AuSendCall? onPhone;

  /// Email-code designs: email a sign-in code to this address.
  final AuSendCall? onEmailCode;

  /// Invite designs: the invite code (`ok` or `wrong`).
  final AuValueCall? onInvite;

  /// Invite designs: join the waitlist with this email.
  final AuSendCall? onWaitlist;

  /// Passkey and Face ID designs: create or use the device's passkey.
  final AuProviderCall? onPasskey;

  /// Account designs: sign out (`true`: on every device).
  final AuSignOutCall? onSignOut;

  /// Account designs: delete the account (after [onSignIn] confirmed it is them).
  final AuProviderCall? onDeleteAccount;

  /// Sign in with Apple / Google (only for the methods the design shows).
  final AuProviderCall? onApple, onGoogle;

  /// Any screen, first: return an answer to take it over, or null for the callbacks above.
  final AuScreenCall? onScreen;

  /// Into the app: once, when the end screen's button is tapped or [doneHold] after it shows.
  final VoidCallback? onDone;

  /// How long the end screen stays before [onDone] (null: only its button).
  final Duration? doneHold;

  /// Default: the app's theme (its ColorScheme).
  final AuAppColors? colors;

  /// Default: the app theme's fonts (its headline and body faces).
  final AuTypefaces? fonts;

  /// Overrides `MediaQuery.disableAnimations`.
  final bool? reduced;

  /// The controller once made (tests, or driving the flow).
  final void Function(AuthController c)? onController;

  @override
  State<AppSignIn> createState() => _AppSignInState();
}

class _AppSignInState extends State<AppSignIn> {
  /// The sign-in whose fonts the kit draws with (the faces are global: the newest wins).
  static _AppSignInState? _fontsOwner;
  AuthController? _c;
  String _key = '';
  bool _entered = false;
  Timer? _hold;

  @override
  void initState() {
    super.initState();
    // An app only ever uses AppSignIn: the drawn scenes must be ready without it asking.
    ensureAuthScenes();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensure();
  }

  @override
  void didUpdateWidget(AppSignIn old) {
    super.didUpdateWidget(old);
    _ensure();
  }

  /// What the controller is made from: a change remakes it (a new design, other colours …).
  String _identity(BuildContext context) {
    final mq = MediaQuery.maybeOf(context);
    final theme = _theme(context);
    return [
      widget.design.id,
      widget.look.name,
      widget.brand ?? _title(context),
      widget.tagline,
      widget.mark,
      widget.topics?.join('|'),
      widget.user,
      widget.copy.entries.map((e) => '${e.key}=${e.value}').join('|'),
      _colorsOf(
        theme,
      )?.let((c) => '${c.primary}${c.background}${c.ink}${c.accent}'),
      Directionality.maybeOf(context),
      widget.reduced ?? mq?.disableAnimations,
      mq?.textScaler.scale(16),
      mq?.viewPadding.top,
      mq?.viewPadding.bottom,
    ].join('·');
  }

  void _ensure() {
    final id = _identity(context);
    if (_c != null && id == _key) return;
    _key = id;
    final old = _c;
    _c = _make(context)..addListener(_watch);
    _entered = false;
    _hold?.cancel();
    widget.onController?.call(_c!);
    if (old != null) {
      old.removeListener(_watch);
      // after this frame: the old view may still be listening
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  ThemeData? _theme(BuildContext context) =>
      context.findAncestorWidgetOfExactType<Theme>() != null
      ? Theme.of(context)
      : null;

  String? _title(BuildContext context) {
    final t = context.findAncestorWidgetOfExactType<Title>()?.title.trim();
    return t == null || t.isEmpty ? null : t;
  }

  /// The app's colours: those passed, else its theme's (Flutter's own default scheme is not a choice).
  AuAppColors? _colorsOf(ThemeData? theme) {
    if (widget.look == AuLooks.original) return null;
    if (widget.colors != null) return widget.colors;
    if (theme == null) return null;
    final plain = ThemeData(
      brightness: theme.brightness,
      useMaterial3: theme.useMaterial3,
    ).colorScheme;
    return theme.colorScheme == plain
        ? null
        : AuAppColors.fromScheme(theme.colorScheme);
  }

  AuthController _make(BuildContext context) {
    final theme = _theme(context);
    AuFonts.use(
      widget.fonts ?? (theme == null ? null : _fontsOf(theme.textTheme)),
    );
    _fontsOwner = this;
    final d0 = widget.design;
    final app = AuApp.preset(d0.sample).copy();
    final brand = widget.brand ?? _title(context);
    if (brand != null) app.set('brand', brand);
    // the sample app's words never reach an app: its tagline and topics are the app's or none
    app.set('tagline', widget.tagline);
    app.set('categories', widget.topics ?? const <String>[]);
    app.set('mark', widget.mark ?? 'monogram');
    var palette = d0.palette;
    final own = _colorsOf(theme);
    if (own != null) {
      String? hex(Color? c) => c == null
          ? null
          : AuHex.toHex([
              (c.r * 255).round(),
              (c.g * 255).round(),
              (c.b * 255).round(),
            ]);
      final p = hex(own.primary), bg = hex(own.background);
      final ink = hex(own.ink), acc = hex(own.accent);
      if (p != null) {
        app.set('primary', p);
        app.set('bg', p);
        app.set('band', p);
      }
      if (bg != null && AuHex.lum(bg) > .4) app.set('page', bg);
      if (ink != null && bg != null && AuHex.lum(bg) > .4) {
        app.set('homeInk', ink);
      }
      if (acc != null) app.set('accent', acc);
      // the design's own colours give way; its two-tone looks are made from the app's colour
      final base = p ?? palette['primary'] ?? '#111114';
      palette = {
        if (palette.containsKey('grad'))
          'grad': AuHex.mix(base, acc ?? '#ffffff', .45),
        if (palette.containsKey('wash')) 'wash': AuHex.mix(base, '#ffffff', .9),
      };
    }
    final design = d0.withPalette(palette, copy: {...d0.copy, ...widget.copy});
    final mq = MediaQuery.maybeOf(context);
    return AuthController(
      design,
      opts: AuOptions(
        app: app,
        rtl: Directionality.maybeOf(context) == TextDirection.rtl,
        reduced: widget.reduced ?? mq?.disableAnimations ?? false,
        text: (mq?.textScaler.scale(16) ?? 16) / 16,
        // the real keyboard, not the kit's drawn one
        keyboard: false,
        kbToggle: false,
        platform: defaultTargetPlatform == TargetPlatform.android
            ? 'android'
            : 'ios',
        latency: Duration.zero,
        outcome: _outcome,
        provider: _provider,
        onEnter: _enter,
        samples: false,
        user: widget.user,
        safeTop: mq?.viewPadding.top,
        safeBottom: mq?.viewPadding.bottom,
      ),
    );
  }

  // ---- The app's calls ----------------------------------------------------------
  String _s(Map<String, Object?> v, String k) =>
      ((v[k] as String?) ?? '').trim();

  /// The number as E.164 (`+14155550132`).
  String _e164(Map<String, Object?> v) =>
      '${_c?.dial ?? '+1'}${_s(v, 'phone').replaceAll(RegExp(r'\D'), '')}';

  Future<String> _outcome(String screen, Map<String, Object?> v) async {
    final w = widget;
    final own = await w.onScreen?.call(screen, v);
    if (own != null) return own;
    Future<String> send(AuSendCall? f, String to) async {
      if (f == null) return _missing(screen);
      await f(to);
      return AuResult.ok;
    }

    Future<String> call(FutureOr<String> Function()? f) async =>
        f == null ? _missing(screen) : await f();
    switch (screen) {
      case 'signin' || 'password' || 'expired' || 'reauth':
        final f = w.onSignIn;
        return call(
          f == null
              ? null
              : () => f(_s(v, 'email'), (v['password'] as String?) ?? ''),
        );
      case 'signup' || 'terms':
        final f = w.onSignUp;
        return call(
          f == null
              ? null
              : () => f(
                  _s(v, 'name'),
                  _s(v, 'email'),
                  (v['newPassword'] as String?) ?? '',
                ),
        );
      case 'forgot':
        return send(w.onReset, _s(v, 'email'));
      case 'verify' || 'challenge':
        final f = w.onVerify;
        return call(f == null ? null : () => f(_s(v, 'code')));
      case 'reset':
        final f = w.onNewPassword;
        return call(
          f == null ? null : () => f((v['newPassword'] as String?) ?? ''),
        );
      case 'phone':
        return send(w.onPhone, _e164(v));
      case 'email':
        return send(w.onEmailCode, _s(v, 'email'));
      case 'gate':
        final f = w.onInvite;
        return call(f == null ? null : () => f(_s(v, 'invite')));
      case 'waitlist':
        return send(w.onWaitlist, _s(v, 'email'));
      case 'passkey' || 'faceid':
        return call(w.onPasskey);
      case 'signout':
        final f = w.onSignOut;
        return call(f == null ? null : () => f(v['alldev'] == true));
      case 'confirm':
        return call(w.onDeleteAccount);
    }
    return AuResult.ok;
  }

  /// A screen the design shows, with no call to answer it: it fails (never a fake success).
  String _missing(String screen) {
    debugPrint(
      'AppSignIn: the $screen screen has no callback; pass it (see the snippet).',
    );
    return AuResult.failed;
  }

  Future<String> _provider(String p) async {
    final f = p == 'apple' ? widget.onApple : widget.onGoogle;
    if (f == null) return _missing(p);
    return f();
  }

  // ---- Into the app -------------------------------------------------------------
  static const _ends = {'done', 'deleted', 'signedout'};

  void _enter() {
    if (_entered) return;
    _entered = true;
    _hold?.cancel();
    widget.onDone?.call();
  }

  void _watch() {
    final c = _c;
    if (c == null || _entered) return;
    if (!_ends.contains(c.screen)) {
      _hold?.cancel();
      _hold = null;
      return;
    }
    // a password just reset leads back to sign in (its own button), not into the app
    if (c.screen == 'done' &&
        c.vals['reset'] == true &&
        c.fam.screens.contains('signin')) {
      return;
    }
    final hold = widget.doneHold;
    if (hold == null || _hold != null) return;
    _hold = Timer(c.reduced ? hold ~/ 3 : hold, () {
      if (mounted && _ends.contains(_c?.screen)) _enter();
    });
  }

  @override
  void dispose() {
    _hold?.cancel();
    _c?.removeListener(_watch);
    _c?.dispose();
    if (_fontsOwner == this) {
      _fontsOwner = null;
      AuFonts.use(null);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.maybeOf(context)?.viewInsets.bottom ?? 0;
    // Its own plain text style: as a route's page there is no Material around it.
    return DefaultTextStyle(
      style: const TextStyle(),
      child: Padding(
        padding: EdgeInsets.only(bottom: inset),
        child: AuthView(key: ValueKey(_key), controller: _c!),
      ),
    );
  }
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

/// The platform faces a theme has when the app set none.
const Set<String> _systemFamilies = {
  'Roboto',
  '.SF UI Display',
  '.SF UI Text',
  '.SF Pro Display',
  '.SF Pro Text',
  'CupertinoSystemDisplay',
  'CupertinoSystemText',
  '.AppleSystemUIFont',
  'Segoe UI',
  'Ubuntu',
  'Cantarell',
};

/// The app theme's own fonts: its headline face and its body face. Google Fonts
/// themes name a family per weight (`Inter_regular`), so those are loaded again
/// by family name, every weight correct; any other family is used as it is.
/// Null when the theme sets no family of its own.
AuTypefaces? _fontsOf(TextTheme t) {
  AuTypeface? face(String? family) {
    if (family == null || family.isEmpty || _systemFamilies.contains(family)) {
      return null;
    }
    final base = RegExp(
      r'^(.+)_(regular|italic|\d{3}(italic)?)$',
    ).firstMatch(family)?.group(1);
    if (base != null) {
      final name = base.replaceAll('_', ' ');
      try {
        GoogleFonts.getFont(name);
        return ({TextStyle? textStyle}) =>
            GoogleFonts.getFont(name, textStyle: textStyle);
      } catch (_) {}
    }
    return AuTypefaces.family(family);
  }

  final display = face(
    t.headlineLarge?.fontFamily ?? t.displayLarge?.fontFamily,
  );
  final text = face(t.bodyMedium?.fontFamily ?? t.bodyLarge?.fontFamily);
  if (display == null && text == null) return null;
  return AuTypefaces(display: display, text: text);
}
