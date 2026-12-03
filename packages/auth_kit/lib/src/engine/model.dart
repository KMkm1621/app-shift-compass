import 'color.dart';

/// The design axes (BRIEF.md): a design is a layout family plus these choices.
/// Defaults are engine.js `DEFAULT_AX`.
class AuAxes {
  const AuAxes({
    this.field = 'outlined',
    this.label = 'above',
    this.h = 52,
    this.r = 12,
    this.focusfx = 'ring',
    this.errfx = 'grow',
    this.reveal = 'eye',
    this.strength = 'bar',
    this.btn = 'solid',
    this.loading = 'spinner',
    this.success = 'check',
    this.fail = 'shake',
    this.stage = 'sheet',
    this.social = 'stack',
    this.code = 'box',
    this.terms = 'box',
    this.bg = 'plain',
    this.logo = 'top-lg',
    this.kblogo = 'shrink',
    this.type = 'sans',
    this.align,
    this.buttons = false,
  });

  /// `outlined` · `filled` · `underline` · `pill` · `shadow`.
  final String field;

  /// `above` · `float`.
  final String label;

  /// Field and button height (48 / 52 / 54 / 56).
  final double h;

  /// Radius in px; 999 = pill.
  final double r;
  final String focusfx, errfx, reveal, strength, btn;

  /// The main button's answers (BUTTONS.md): loading `spinner circle dots sweep fill ring label shimmer`,
  /// success `check fill label burst expand glow confetti seal`, fail `shake flash x label wobble quiet`.
  final String loading, success, fail;

  /// How a scene sits (scenes.css): `sheet` · `card` · `float`.
  final String stage;
  final String social, code, terms, bg, logo, kblogo;

  /// Headline face: `sans` (Inter) · `serif` (Fraunces) · `grotesk` (Space Grotesk).
  final String type;
  final String? align;

  /// The design keeps its own loading · success · fail (variants/buttons.js skips it).
  final bool buttons;

  AuAxes copyWith({
    String? field,
    String? label,
    double? h,
    double? r,
    String? focusfx,
    String? errfx,
    String? reveal,
    String? strength,
    String? btn,
    String? loading,
    String? success,
    String? fail,
    String? stage,
    String? social,
    String? code,
    String? terms,
    String? bg,
    String? logo,
    String? kblogo,
    String? type,
    String? align,
    bool? buttons,
  }) => AuAxes(
    field: field ?? this.field,
    label: label ?? this.label,
    h: h ?? this.h,
    r: r ?? this.r,
    focusfx: focusfx ?? this.focusfx,
    errfx: errfx ?? this.errfx,
    reveal: reveal ?? this.reveal,
    strength: strength ?? this.strength,
    btn: btn ?? this.btn,
    loading: loading ?? this.loading,
    success: success ?? this.success,
    fail: fail ?? this.fail,
    stage: stage ?? this.stage,
    social: social ?? this.social,
    code: code ?? this.code,
    terms: terms ?? this.terms,
    bg: bg ?? this.bg,
    logo: logo ?? this.logo,
    kblogo: kblogo ?? this.kblogo,
    type: type ?? this.type,
    align: align ?? this.align,
    buttons: buttons ?? this.buttons,
  );

  /// The query/gallery overrides (`?loading=…&success=…&fail=…&stage=…`).
  AuAxes override(Map<String, String> o) => copyWith(
    loading: o['loading'],
    success: o['success'],
    fail: o['fail'],
    stage: o['stage'],
  );
}

/// engine.js `DEFAULT_AX`.
const AuAxes kDefaultAx = AuAxes();

/// A design (`Auth.add({...})` in variants/*.js).
class AuthDesign {
  const AuthDesign({
    required this.id,
    required this.family,
    required this.name,
    required this.sample,
    this.cat,
    this.motif,
    this.stageTone,
    this.look,
    this.palette = const {},
    this.copy = const {},
    this.methods = const ['email', 'apple', 'google'],
    this.axes = kDefaultAx,
    this.line = '',
  });

  final String id, family, name;

  /// The sample app (a splash kit preset key).
  final String sample;
  final String? cat;

  /// The category scene (heroes/motifs) for `scene` layouts.
  final String? motif;

  /// `light` · `deep` · `flood`.
  final String? stageTone;

  /// clean: `grad` (violet gradient button) · `wash` (a sky wash at the top).
  final String? look;

  /// Colours that replace the sample's: `primary`, `grad`, `wash`.
  final Map<String, String> palette;

  /// The design's own words: screen → (title, sub); `{brand} {first} {name} {email} {phone}` filled in.
  final Map<String, (String, String)> copy;
  final List<String> methods;
  final AuAxes axes;
  final String line;

  /// The same design with a different tone or axes (previews and checks: `?tone=deep`).
  AuthDesign copyWith({String? stageTone, AuAxes? axes, String? motif}) =>
      AuthDesign(
        id: id,
        family: family,
        name: name,
        sample: sample,
        cat: cat,
        motif: motif ?? this.motif,
        stageTone: stageTone ?? this.stageTone,
        look: look,
        palette: palette,
        copy: copy,
        methods: methods,
        axes: axes ?? this.axes,
        line: line,
      );

  /// The same design with other colours (an app's: AppSignIn) or other words.
  AuthDesign withPalette(
    Map<String, String> palette, {
    Map<String, (String, String)>? copy,
  }) => AuthDesign(
    id: id,
    family: family,
    name: name,
    sample: sample,
    cat: cat,
    motif: motif,
    stageTone: stageTone,
    look: look,
    palette: palette,
    copy: copy ?? this.copy,
    methods: methods,
    axes: axes,
    line: line,
  );

  AuthDesign withAxes(AuAxes a) => AuthDesign(
    id: id,
    family: family,
    name: name,
    sample: sample,
    cat: cat,
    motif: motif,
    stageTone: stageTone,
    look: look,
    palette: palette,
    copy: copy,
    methods: methods,
    axes: a,
    line: line,
  );
}

/// engine.js `LONG` (the long-words check).
const Map<String, String> kLong = {
  'brand': 'The Northern Mountain Outfitters Company',
  'email': 'alexandra.montgomery-whitfield@northernmountainoutfitters.com',
  'name': 'Alexandra Montgomery-Whitfield',
};

/// engine.js `SAMPLE` (what stills type in).
const Map<String, String> kSample = {
  'email': 'alex.morgan@example.com',
  'password': 'violet-harbour-42',
  'name': 'Alex Morgan',
  'phone': '(415) 555-0132',
};

/// engine.js `appFor`: the sample (or the app passed), the design's palette, and the stage tone.
AuApp appFor(AuthDesign d, {AuApp? app, bool long = false}) {
  final a = (app ?? AuApp.preset(d.sample)).copy();
  d.palette.forEach(a.set);
  if (long) a.set('brand', kLong['brand']);
  if (d.stageTone == 'deep') {
    var page = AuHex.mix(a.s('band') ?? a.s('bg') ?? '#1d3b8f', '#04060d', .62);
    for (var i = 0; i < 12 && AuHex.lum(page) > .025; i++) {
      page = AuHex.mix(page, '#04060d', .3);
    }
    a.set('page', page);
    a.set('homeInk', '#f3f5fa');
    a.set(
      'primary',
      AuHex.chroma(a.s('accent') ?? '') > .3 ? a.s('accent') : null,
    );
  }
  if (d.stageTone == 'flood') {
    final page = a.s('band') ?? a.s('bg')!;
    a.set('page', page);
    a.set('homeInk', AuHex.lum(page) < .4 ? '#ffffff' : '#111114');
    a.set('primary', a.s('homeInk'));
  }
  return a;
}

/// The engine's own words (engine.js `W`): account-hiding, kind, precise.
abstract final class AuWords {
  static const signinTitle = 'Welcome back', signinCta = 'Sign in';
  static String signinSub(String b) => 'Sign in to $b.';
  static const signupTitle = 'Create your account',
      signupCta = 'Create account';
  static String signupSub(String b) => 'Get started with $b.';
  static const forgotTitle = 'Reset your password',
      forgotSub = "Enter your email and we'll send you a link to reset it.",
      forgotCta = 'Send reset link';
  static const inboxTitle = 'Check your email', inboxCta = 'Open email app';
  static const verifyTitle = 'Enter the code';
  static const phoneTitle = "What's your number?",
      phoneSub = "We'll text you a code to sign in or create your account.",
      phoneCta = 'Continue';
  static String verifySub(String to) => 'We sent a 6-digit code to **$to**.';
  static String doneTitle(String? n) => n != null && n.isNotEmpty
      ? "You're in, ${n.split(' ').first}"
      : "You're in";
  static String doneSub(String b) => 'Welcome to $b.';

  static const err = {
    'emailEmpty': 'Enter your email.',
    'email': 'Enter an email like name@example.com.',
    'passEmpty': 'Enter your password.',
    'newPassEmpty': 'Create a password.',
    'short': 'Use at least 8 characters.',
    'common': 'This password is easy to guess. Try a longer one.',
    'nameEmpty': 'Enter your name.',
    'phone': 'Enter your full phone number.',
    'terms': 'Accept the Terms and Privacy Policy to continue.',
    'code': "That code didn't work. Check it and try again.",
  };

  /// The alert per answer: (title, detail, action, where the action goes).
  static const alert = {
    'wrong': (
      'Email or password is incorrect.',
      '',
      'Reset password',
      'forgot',
    ),
    'offline': (
      "You're offline.",
      "Check your connection and try again. We've kept what you typed.",
      'Try again',
      'retry',
    ),
    'locked': (
      'Too many attempts.',
      'Try again in 5 minutes, or reset your password.',
      'Reset password',
      'forgot',
    ),
    'failed': (
      "Something went wrong on our side.",
      'Please try again.',
      'Try again',
      'retry',
    ),
  };

  /// The words while the main button waits (engine.js `WAITW`) and once it is done (`OKW`).
  static const wait = {
    'signin': 'Signing in',
    'signup': 'Creating account',
    'verify': 'Checking code',
    'challenge': 'Checking code',
    'phone': 'Sending code',
    'forgot': 'Sending code',
    'email': 'Sending code',
    'reset': 'Saving',
    'gate': 'Checking invite',
    'waitlist': 'Joining',
    'expired': 'Signing in',
    'password': 'Signing in',
    'passkey': 'Creating passkey',
    'faceid': 'Checking',
  };
  static const ok = {
    'signin': 'Signed in',
    'signup': 'Account created',
    'verify': 'Verified',
    'challenge': 'Verified',
    'reset': 'Password saved',
    'gate': "You're in",
    'expired': 'Signed in',
    'password': 'Signed in',
    'phone': 'Code sent',
    'passkey': 'Passkey ready',
  };

  static const common = [
    'password',
    'password1',
    '12345678',
    '123456789',
    'qwertyuiop',
    'iloveyou',
    'letmein1',
    '11111111',
    'abc12345',
    'password123',
  ];
  static const strengthWord = ['', 'Too weak', 'Okay', 'Good', 'Strong'];

  /// Honest strength: length first, a little for variety, zero for known-common (engine.js `strength`).
  static int strength(String p) {
    if (p.isEmpty) return 0;
    if (p.length < 8 || common.contains(p.toLowerCase())) return 1;
    final kinds = [
      RegExp('[a-z]'),
      RegExp('[A-Z]'),
      RegExp(r'\d'),
      RegExp(r'[^\w]'),
      RegExp(r'\s'),
    ].where((r) => r.hasMatch(p)).length;
    final s = p.length >= 16
        ? 4
        : p.length >= 12
        ? 3
        : 2;
    return (s + (kinds >= 3 && p.length >= 10 ? 1 : 0)).clamp(0, 4);
  }
}

/// A field a screen asks for (engine.js `KINDS`).
class AuFieldSpec {
  const AuFieldSpec(this.name, this.kind, {this.label, this.optional = false});
  final String name, kind;
  final String? label;
  final bool optional;

  static const kinds = {
    'email': ('Email', 'name@example.com'),
    'username': ('Email', 'name@example.com'),
    'password': ('Password', ''),
    'newPassword': ('Password', ''),
    'name': ('Full name', ''),
    'phone': ('Phone number', ''),
    'text': ('Text', ''),
    'handle': ('Username', 'alexmorgan'),
    'invite': ('Invite code', 'A1B2C3'),
    'birthday': ('Birthday', 'MM / YYYY'),
  };
  String get labelText => label ?? (kinds[kind] ?? kinds['text']!).$1;
  String get placeholder => (kinds[kind] ?? kinds['text']!).$2;
  bool get secret => kind == 'password' || kind == 'newPassword';
  String? get hint => kind == 'newPassword' ? 'At least 8 characters.' : null;
}

/// engine.js `validate` (the message, or '').
String auValidate(AuFieldSpec f, String raw) {
  final v = raw.trim();
  final e = AuWords.err;
  switch (f.kind) {
    case 'email':
    case 'username':
      return v.isEmpty
          ? e['emailEmpty']!
          : !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(v)
          ? e['email']!
          : '';
    case 'password':
      return raw.isEmpty ? e['passEmpty']! : '';
    case 'newPassword':
      return raw.isEmpty
          ? e['newPassEmpty']!
          : raw.length < 8
          ? e['short']!
          : AuWords.common.contains(raw.toLowerCase())
          ? e['common']!
          : '';
    case 'name':
      return v.isEmpty && !f.optional ? e['nameEmpty']! : '';
    case 'phone':
      return v.replaceAll(RegExp(r'\D'), '').length < 7 ? e['phone']! : '';
    case 'handle':
      return v.isEmpty
          ? 'Choose a username.'
          : !RegExp(r'^[a-z0-9._]{3,20}$', caseSensitive: false).hasMatch(v)
          ? 'Use 3–20 letters, numbers, dots or underscores.'
          : kAuTaken.contains(v.toLowerCase())
          ? 'That username is taken. Try one below.'
          : '';
    case 'invite':
      return v.isEmpty
          ? 'Enter your invite code.'
          : !RegExp(r'^[A-Z0-9]{6,8}$').hasMatch(v)
          ? 'Codes are 6 to 8 letters and numbers.'
          : '';
    case 'birthday':
      final mm = int.tryParse(RegExp(r'^(\d{2})').firstMatch(v)?[1] ?? '') ?? 0;
      final yy = int.tryParse(RegExp(r'(\d{4})$').firstMatch(v)?[1] ?? '') ?? 0;
      return v.isEmpty
          ? 'Enter your birthday.'
          : !(mm >= 1 && mm <= 12 && yy >= 1900 && yy <= 2026)
          ? 'Enter it like 03 / 1994.'
          : '';
  }
  return !f.optional && v.isEmpty
      ? 'Enter your ${(f.label ?? 'answer').toLowerCase()}.'
      : '';
}

/// engine.js `fmtPhone`: a number grouped as people write it (US/CA: (415) 555-0132; else groups of 3–4).
String auFmtPhone(String v, String dial) {
  var d = v.replaceAll(RegExp(r'\D'), '');
  if (d.length > 15) d = d.substring(0, 15);
  if (dial == '+1') {
    String sl(int a, int b) =>
        d.length <= a ? '' : d.substring(a, b < d.length ? b : d.length);
    final a = sl(0, 3), b = sl(3, 6), x = sl(6, 10);
    return d.length > 6
        ? '($a) $b-$x'
        : d.length > 3
        ? '($a) $b'
        : a;
  }
  return d
      .replaceAllMapped(RegExp(r'(\d{3})(?=\d{3,})'), (m) => '${m[1]} ')
      .trim();
}

/// Usernames already taken (engine.js `TAKEN`).
const List<String> kAuTaken = [
  'alex',
  'alexm',
  'admin',
  'alexmorgan',
  'support',
];
