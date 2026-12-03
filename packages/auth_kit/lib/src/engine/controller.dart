import 'dart:async';

import 'package:flutter/widgets.dart';

import 'buttons.dart';
import 'color.dart';
import 'family.dart';
import 'model.dart';

/// What the app's backend answered (engine.js / PLAN.md §5).
abstract final class AuResult {
  static const ok = 'ok',
      wrong = 'wrong',
      offline = 'offline',
      locked = 'locked',
      failed = 'failed',
      exists = 'exists',
      needsVerify = 'needsVerify',
          // The person closed the provider's sheet (Apple, Google): nothing to show.
          cancelled =
          'cancelled',
          // Signed in already, no code to enter (a sign-up or a number the backend verified by itself).
          signedIn =
          'signedIn';
}

/// Thrown by an app's auth call to give the design a precise answer
/// (`throw const AuAuthException(AuResult.locked)`); any other error is
/// `offline` when it is a network failure, else `failed`.
class AuAuthException implements Exception {
  const AuAuthException(this.result, [this.message]);
  final String result;
  final String? message;
  @override
  String toString() =>
      'AuAuthException($result${message == null ? '' : ': $message'})';
}

/// The answer an error stands for: an [AuAuthException]'s own, `offline` for a
/// network failure (no connection, a lookup or socket error, a timeout), else `failed`.
String auResultOfError(Object e) {
  if (e is AuAuthException) return e.result;
  if (e is TimeoutException) return AuResult.offline;
  final t = '${e.runtimeType} $e'.toLowerCase();
  const net = [
    'socketexception',
    'clientexception',
    'handshakeexception',
    'httpexception',
    'failed host lookup',
    'network',
    'connection refused',
    'connection reset',
    'connection closed',
    'connection timed out',
    'xmlhttprequest error',
    'failed to fetch',
    'no internet',
    'offline',
  ];
  return net.any(t.contains) ? AuResult.offline : AuResult.failed;
}

/// How a screen is run (engine.js `Auth.run` opts).
class AuOptions {
  const AuOptions({
    this.app,
    this.methods,
    this.platform = 'ios',
    this.rtl = false,
    this.text = 1,
    this.reduced = false,
    this.long = false,
    this.small = false,
    this.keyboard,
    this.kbToggle = true,
    this.screen,
    this.state,
    this.ax = const {},
    this.outcome,
    this.latency = const Duration(milliseconds: 900),
    this.provider,
    this.onEnter,
    this.samples = true,
    this.user,
    this.safeTop,
    this.safeBottom,
  });

  /// The app (null: the design's sample preset).
  final AuApp? app;
  final List<String>? methods;

  /// `ios` · `android` (which provider leads).
  final String platform;
  final bool rtl, reduced, long, small;

  /// The text size setting (`--au-scale`; the checks run × 1.5 and × 2).
  final double text;

  /// The keyboard: true = open, false = never, null = opens with a focused field when [kbToggle].
  final bool? keyboard;
  final bool kbToggle;

  /// The first screen (else the family's entry) and a frozen [state] for stills:
  /// `idle filled focus fieldError wrong offline locked busy success`.
  final String? screen, state;

  /// Axis overrides (`loading success fail stage`).
  final Map<String, String> ax;

  /// The app's answer to a submit (engine.js `opts.outcome`); `ok` when null.
  final FutureOr<String> Function(String screen, Map<String, Object?> vals)?
  outcome;

  /// The demo backend's wait (engine.js `DEMO.latency`).
  final Duration latency;

  /// The app's Apple / Google sign-in (`apple` · `google`); null: the button only says what it would do.
  final FutureOr<String> Function(String provider)? provider;

  /// Into the app: the end screen's button (null: it only says that the app opens).
  final VoidCallback? onEnter;

  /// The sample person (Alex Morgan) where nobody has typed a name or email yet
  /// (the kit's stills and checks); an app turns it off and passes [user].
  final bool samples;

  /// The signed-in person the returning-user screens greet (name, email).
  final (String, String)? user;

  /// The device's safe areas (status bar, home indicator); null: the kit's iPhone (54 · 34).
  final double? safeTop, safeBottom;
}

/// One field on the live screen.
class AuField {
  AuField(this.spec, String value) : ctl = TextEditingController(text: value);
  final AuFieldSpec spec;
  final TextEditingController ctl;
  final FocusNode focus = FocusNode();

  /// The message under the field ('' = none).
  String error = '';

  /// Password shown (the eye).
  bool shown = false;

  /// A still's focus (data-focus without a real focus).
  bool stillFocus = false;

  /// Counts the messages shown (each starts the `nudge` error effect once).
  int errTick = 0;

  /// The value was checked and is free (steps' username: `data-ok`, a ✓ in the box).
  bool ok = false;

  bool get focused => focus.hasFocus || stillFocus;
  void dispose() {
    ctl.dispose();
    focus.dispose();
  }
}

/// The main button's state (BUTTONS.md): data-busy · data-done · data-fail · data-failed.
class AuButtonState {
  bool busy = false, done = false, fail = false, failed = false;

  /// Counters that start the one-off effects (burst, confetti, shake …).
  int doneTick = 0, failTick = 0;
  String waitWords = 'One moment…', okWords = 'Done';
}

/// The PIN (keypad, engine.js `pin()`): four dots over a hidden field the keys fill.
class AuPinState {
  /// '' · 'error'.
  String state = '';
  String msg = '';
  int wrongTick = 0;
  final TextEditingController ctl = TextEditingController();
}

/// The code boxes (engine.js `code()`).
class AuCodeState {
  /// '' · 'error' · 'ok'.
  String state = '';
  String msg = '';
  bool focusStill = false;
  int wrongTick = 0;
  final TextEditingController ctl = TextEditingController();
  final FocusNode focus = FocusNode();
  bool get focused => focus.hasFocus || focusStill;
}

/// The flow: screens, history, values, errors, the button's answers and the
/// hero clock (engine.js `run` → `c`). The view listens and redraws.
class AuthController extends ChangeNotifier {
  AuthController(AuthDesign design, {this.opts = const AuOptions()})
    : design = design.withAxes(assignButtons(design)),
      fam = AuFamily.of(design.family) {
    ax = this.design.axes.override(opts.ax);
    app = appFor(this.design, app: opts.app, long: opts.long);
    colors = AuColors.of(app);
    still = opts.state != null;
    methods = opts.methods ?? this.design.methods;
    final first = opts.screen != null && fam.screens.contains(opts.screen)
        ? opts.screen!
        : fam.entry;
    if (opts.screen != null && first != fam.entry) history = [fam.entry];
    if (still && first == 'verify') {
      vals['phone'] = fam.entry == 'phone' ? kSample['phone'] : '';
    }
    if (still && first == 'pin2') vals['pin'] = '2849';
    if (still && first == 'inbox') vals['email'] = kSample['email'];
    fam.layout?.init(this, first);
    _render(first, 1);
    if (opts.keyboard == true) kb = true;
    if (opts.state != null) _setState(opts.state!);
  }

  final AuthDesign design;
  final AuOptions opts;
  final AuFamily fam;
  late final AuAxes ax;
  late final AuApp app;
  late final AuColors colors;
  late final List<String> methods;

  /// Frozen for a still: no transitions, no timers.
  late bool still;

  String screen = '';
  List<String> history = [];
  final Map<String, Object?> vals = {};
  Map<String, AuField> fields = {};
  AuCodeState? code;

  /// The PIN on the keypad's PIN screens.
  AuPinState? pin;

  /// The phone region (engine.js `c.region`): the country chip and the number's grouping.
  final String region = 'US', dial = '+1';

  /// The number as shown ("+1 (415) 555-0132"), or the sample when none was typed.
  String get phoneShown {
    final v = (vals['phone'] as String?) ?? '';
    return v.isEmpty
        ? (opts.samples ? kSample['phone']! : '')
        : '$dial ${auFmtPhone(v, dial)}';
  }

  /// The number as the code screen names it (scenePhone: `fmtPhone(vals.phone || '')`, never the sample).
  String get phoneShownOrEmpty =>
      '$dial ${auFmtPhone((vals['phone'] as String?) ?? '', dial)}';

  /// The Next step on the shared ending is on (`data-act="next-on"`).
  bool finOn = false;

  /// The main button's state on the live screen (a fresh one per screen, so a leaving screen keeps its own).
  AuButtonState btn = AuButtonState();

  /// The open alert (`wrong offline locked failed`), or null.
  String? alert;
  bool termsError = false;
  bool busy = false;

  /// The hero's kept error look (`invalid wrong code locked failed offline`) and its one-off counter.
  String? heroErr;
  int heroErrTick = 0;
  bool heroDone = false;

  /// The keyboard is open.
  bool kb = false;

  /// Screen changes: the serial keys the screen, [dir] is how it came (1 forward, −1 back).
  int serial = 0;
  int dir = 1;

  /// Resend countdown (seconds left).
  int resendLeft = 30;

  /// The last words for screen readers (engine.js `say`).
  String said = '';

  /// The Face ID offer on the done screen is on.
  bool nextOn = false;

  final List<Timer> _timers = [];
  final List<AuField> _retired = [];
  bool _disposed = false;

  bool get reduced => opts.reduced;
  bool get calmMotion => still || opts.reduced;
  bool get hasErrors =>
      fields.values.any((f) => f.error.isNotEmpty) || termsError;

  /// The providers in the order the platform wants (Apple 4.8: Google brings Apple on iOS).
  List<String> providers() {
    final m = methods.where((x) => x == 'apple' || x == 'google').toList();
    final ios = opts.platform != 'android';
    if (ios && m.contains('google') && !m.contains('apple')) {
      m.insert(0, 'apple');
    }
    m.sort(
      (a, b) => ios
          ? (a == 'apple' ? -1 : (b == 'apple' ? 1 : 0))
          : (a == 'google' ? -1 : (b == 'google' ? 1 : 0)),
    );
    return m;
  }

  List<AuFieldSpec> signUpFields() => const [
    AuFieldSpec('name', 'name'),
    AuFieldSpec('email', 'email'),
    AuFieldSpec('newPassword', 'newPassword'),
  ];

  String get sampleName => opts.long ? kLong['name']! : kSample['name']!;

  /// The person the screens greet when nobody typed a name: the app's [AuOptions.user], else the sample (kit only).
  String get userName =>
      opts.user?.$1.trim() ?? (opts.samples ? kSample['name']! : '');
  String get userEmail =>
      opts.user?.$2.trim() ?? (opts.samples ? kSample['email']! : '');

  /// The name typed, else [userName] ('' when an app knows none).
  String get name => (vals['name'] as String?)?.trim().isNotEmpty == true
      ? (vals['name'] as String).trim()
      : userName;
  String get first => name.split(' ').first;

  /// The known user's first name (the returning-user screens: "Continue as Sam").
  String get userFirst => userName.split(' ').first;

  /// The known user's initials ('AM'), from the name or else the email.
  String get userInitials {
    final p = userName.split(RegExp(r'\s+')).where((x) => x.isNotEmpty);
    if (p.isNotEmpty) return p.take(2).map((x) => x[0].toUpperCase()).join();
    return userEmail.isEmpty ? '' : userEmail[0].toUpperCase();
  }

  /// Who an account card shows: the name, else the email, else the number.
  String get accountLabel => [
    name,
    email,
    phoneShown,
  ].firstWhere((x) => x.trim().isNotEmpty, orElse: () => '');

  /// "Welcome back, Sam", or "Welcome back" when no name is known.
  String greet(String words, [String end = '']) =>
      first.isEmpty ? '$words$end' : '$words, $first$end';

  /// Initials for an avatar (two letters), from [name] or the email.
  String get initials {
    final p = name.split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
    if (p.isEmpty) {
      final e = email;
      return e.isEmpty ? '' : e[0].toUpperCase();
    }
    return p.take(2).map((x) => x[0].toUpperCase()).join();
  }

  String get email => (vals['email'] as String?)?.isNotEmpty == true
      ? vals['email'] as String
      : userEmail;

  void say(String m) => said = m;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void _after(Duration d, VoidCallback f) {
    if (still && d == Duration.zero) return f();
    late Timer t;
    t = Timer(d, () {
      _timers.remove(t);
      if (!_disposed) f();
    });
    _timers.add(t);
  }

  // ---- Screens ---------------------------------------------------------------
  void _render(String name, int d) {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    calm();
    // the leaving screen still draws its fields for its exit (140 ms): they are disposed a screen later
    for (final f in _retired) {
      f.dispose();
    }
    _retired
      ..clear()
      ..addAll(fields.values);
    fields = {};
    code = null;
    pin?.ctl.dispose();
    pin = null;
    btn = AuButtonState();
    finOn = false;
    alert = null;
    termsError = false;
    nextOn = false;
    screen = name;
    dir = d;
    serial++;
    if (name == 'signin' || name == 'signup') vals['resetting'] = false;
    if (name == 'forgot') vals['resetting'] = true;
    for (final s in fam.fields(name)) {
      final f = AuField(s, (vals[s.name] as String?) ?? '');
      f.ctl.addListener(() => _input(f));
      f.focus.addListener(() => _focusChange(f));
      fields[s.name] = f;
    }
    fam.layout?.onRender(this, name);
    if (fam.hasCode(name)) {
      final c = code = AuCodeState();
      c.ctl.text = (vals['code'] as String?) ?? '';
      c.ctl.addListener(() => _codeInput(c));
      c.focus.addListener(() {
        if (c.focus.hasFocus) keyboard(true);
        _notify();
      });
    }
    if (fam.hasPin(name)) {
      final p = pin = AuPinState();
      p.ctl.addListener(() => _pinInput(p));
    }
    if (fam.hasResend(name)) {
      resendLeft = still ? 24 : 30;
      if (!still) {
        final t = Timer.periodic(const Duration(seconds: 1), (_) {
          if (resendLeft > 0) {
            resendLeft--;
            _notify();
          }
        });
        _timers.add(t);
      }
    }
  }

  /// Opens [name] (engine.js `c.go`): forward pushes the history.
  void go(String name, [int d = 1]) {
    if (name == screen) return;
    if (d > 0 && screen.isNotEmpty) history.add(screen);
    _hideAlert();
    busy = false;
    if (name != 'done') heroDone = false;
    kb = opts.keyboard == true;
    _render(name, d);
    _notify();
  }

  /// Back one screen.
  void back() {
    if (history.isEmpty) return;
    final p = history.removeLast();
    heroDone = false;
    _hideAlert();
    busy = false;
    kb = opts.keyboard == true;
    _render(p, -1);
    _notify();
  }

  /// A link (`data-go`): back when it names the screen before, else forward.
  void link(String to) =>
      history.isNotEmpty && history.last == to ? back() : go(to);

  /// "Back to sign in": a fresh start.
  void restart() {
    history = [];
    vals.clear();
    heroDone = false;
    go(fam.entry, -1);
  }

  bool get showBack => history.isNotEmpty && screen != 'done';

  // ---- Fields ----------------------------------------------------------------
  void _input(AuField f) {
    if (fam.layout?.input(this, f) == true) return;
    if (f.spec.kind == 'phone') {
      // the number groups as it is typed; the caret stays at the end when it was there
      final t = f.ctl.value, g = auFmtPhone(t.text, dial);
      if (g != t.text) {
        final atEnd = t.selection.baseOffset == t.text.length;
        f.ctl.value = TextEditingValue(
          text: g,
          selection: atEnd
              ? TextSelection.collapsed(offset: g.length)
              : TextSelection.collapsed(
                  offset: t.selection.baseOffset.clamp(0, g.length),
                ),
        );
        return;
      }
    }
    final v = f.ctl.text;
    // a selection change (focusing an empty field) is not input: it must not calm the hero
    if (((vals[f.spec.name] as String?) ?? '') == v) return;
    vals[f.spec.name] = v;
    calm();
    if (f.error.isNotEmpty) validate(f, quiet: true);
    if (alert == 'wrong') _hideAlert();
    _notify();
  }

  void _focusChange(AuField f) {
    if (f.focus.hasFocus) {
      keyboard(true);
    } else {
      if (f.ctl.text.isNotEmpty && !pressing) validate(f);
      Future.microtask(() {
        if (!fields.values.any((x) => x.focus.hasFocus) &&
            !(code?.focus.hasFocus ?? false)) {
          keyboard(false);
        }
      });
    }
    _notify();
  }

  /// The finger is on the main button (a blur then must not grow a message under it).
  bool pressing = false;

  /// Checks one field; shows or clears its message.
  String validate(AuField f, {bool quiet = false, bool dry = false}) {
    final m = auValidate(f.spec, (vals[f.spec.name] as String?) ?? '');
    if (!dry) {
      f.error = m;
      if (m.isNotEmpty) f.errTick++;
    }
    return m;
  }

  void toggleShown(AuField f) {
    f.shown = !f.shown;
    _notify();
  }

  void toggleTerms() {
    final on = vals['terms'] != true;
    vals['terms'] = on;
    if (on) termsError = false;
    _notify();
  }

  void _codeInput(AuCodeState c) {
    final v = c.ctl.text.replaceAll(RegExp(r'\D'), '');
    final v6 = v.length > 6 ? v.substring(0, 6) : v;
    if (v6 != c.ctl.text) {
      c.ctl.value = TextEditingValue(
        text: v6,
        selection: TextSelection.collapsed(offset: v6.length),
      );
      return;
    }
    if (vals['code'] == v6) return;
    vals['code'] = v6;
    calm();
    if (c.state == 'error') {
      c.state = '';
      c.msg = '';
    }
    _notify();
    if (v6.length == 6) submit();
  }

  void _pinInput(AuPinState p) {
    final raw = p.ctl.text, v = raw.replaceAll(RegExp(r'\D'), '');
    final v4 = v.length > 4 ? v.substring(0, 4) : v;
    if (v4 != raw) {
      p.ctl.text = v4;
      return;
    }
    calm();
    // typing again clears the red (the PIN's own clearing after a mismatch does not: it is not input)
    if (p.state == 'error' && v4.isNotEmpty) {
      p.state = '';
      p.msg = '';
    }
    _notify();
    // a still sets the dots without typing (engine.js setState paints, it fires no input)
    if (v4.length == 4 && !still) {
      _after(const Duration(milliseconds: 160), submit);
    }
  }

  /// A key on the keypad (engine.js `keypad()`): a digit, or `del` (the last digit and any separator after it).
  void key(String k) {
    final TextEditingController? t =
        fields['phone']?.ctl ?? code?.ctl ?? pin?.ctl;
    if (t == null) return;
    final max = t == fields['phone']?.ctl ? 15 : (t == code?.ctl ? 6 : 4);
    final v = t.text;
    String nv;
    if (k == 'del') {
      nv = v
          .replaceFirst(RegExp(r'\D(?=\D*$)'), '')
          .replaceFirst(RegExp(r'\d(?=\D*$)'), '');
    } else if (v.replaceAll(RegExp(r'\D'), '').length < max) {
      nv = v + k;
    } else {
      return;
    }
    t.value = TextEditingValue(
      text: nv,
      selection: TextSelection.collapsed(offset: nv.length),
    );
  }

  /// The keyboard (presentation): opens with a focused field unless the design pins it.
  void keyboard(bool open) {
    if (fam.ownKeys) return; // its own keys: the system keyboard never opens
    if (opts.keyboard == false || (opts.keyboard != true && !opts.kbToggle)) {
      return;
    }
    if (opts.keyboard == true) open = true;
    if (kb == open) return;
    kb = open;
    _notify();
  }

  // ---- Hero ------------------------------------------------------------------
  /// The hero's one-off answer and kept look (engine.js `c.react`).
  void react([String kind = 'invalid']) {
    heroErr = kind;
    heroErrTick++;
  }

  /// Typing again clears the hero's error look.
  void calm() => heroErr = null;

  /// Where the hero should be for what the user has done so far (engine.js `heroTarget`, clock `form`).
  double heroTarget() {
    final s = screen;
    if (heroDone || s == 'done') return 1;
    final own = fam.layout?.heroTarget(this);
    if (own != null) return own;
    if (fam.clock == 'phone') {
      // the number moves the picture (to .45), sending holds, the code carries it on (to .85)
      if (s == 'phone') {
        final n = ((vals['phone'] as String?) ?? '')
            .replaceAll(RegExp(r'\D'), '')
            .length;
        return busy ? .48 : .45 * (n / 10).clamp(0, 1);
      }
      if (s == 'verify') {
        return busy
            ? .85
            : .5 + .35 * (((vals['code'] as String?) ?? '').length / 6);
      }
      return 0;
    }
    if (s == 'passkey') return .92;
    if (s == 'welcome') return .1;
    if (s == 'verify') {
      return busy
          ? .9
          : .5 + .35 * (((vals['code'] as String?) ?? '').length / 6);
    }
    final f = fields.values.toList();
    final ok = f
        .where((x) => x.ctl.text.isNotEmpty && validate(x, dry: true).isEmpty)
        .length;
    return busy
        ? .9
        : f.isNotEmpty
        ? .85 * ok / f.length
        : .2;
  }

  // ---- Alerts ----------------------------------------------------------------
  void _showAlert(String kind) {
    alert = kind;
    final w = AuWords.alert[kind]!;
    say('${w.$1} ${w.$2}'.trim());
  }

  void _hideAlert() {
    calm();
    alert = null;
  }

  /// Whether the alert of [kind] shows its action: only when it leads somewhere this layout has
  /// (engine.js `showAlert`; ticket and gate have no forgot screen, so no "Reset password").
  /// "Try again" (`retry`) is not a screen and is always shown.
  bool alertActionShown(String? kind) {
    final go0 = AuWords.alert[kind]?.$4;
    return go0 == null || go0 == 'retry' || fam.screens.contains(go0);
  }

  /// The alert's action: try again, or go where it says.
  void alertAction() {
    final go0 = AuWords.alert[alert]?.$4;
    if (go0 == null || !alertActionShown(alert)) return;
    if (go0 == 'retry') {
      _hideAlert();
      submit();
    } else {
      go(go0);
    }
  }

  // ---- The main button's answers (BUTTONS.md) -----------------------------------
  void _btnWords(String name) {
    btn.waitWords = '${AuWords.wait[name] ?? 'One moment'}…';
    btn.okWords = AuWords.ok[name] ?? 'Done';
  }

  void _btnOk() {
    _btnWords(screen);
    btn
      ..failed = false
      ..done = true
      ..doneTick += 1;
  }

  void _btnFail() {
    _btnWords(screen);
    btn
      ..fail = true
      ..failed = true
      ..failTick += 1;
    final hold = calmMotion
        ? Duration.zero
        : Duration(milliseconds: ax.fail == 'label' ? 1400 : 1000);
    _after(hold, () {
      btn.fail = false;
      _notify();
    });
  }

  // ---- Submit ----------------------------------------------------------------
  /// Validate, busy, the app's answer (engine.js `c.submit`).
  Future<void> submit() async {
    if (busy) return;
    final name = screen;
    if (fam.layout?.beforeSubmit(this) == true) return;
    if (name == 'inbox') {
      say('Opening your email app.');
      return;
    }
    if (name == 'done') return;
    if (name == 'welcome') return go('signup');
    if (name == 'pin' || name == 'pin2') {
      final p = pin!, v = p.ctl.text;
      if (v.length < 4) return;
      if (name == 'pin') {
        vals['pin'] = v;
        return go('pin2');
      }
      if (v != vals['pin']) {
        pinWrong("Those PINs don't match. Try again.");
        say("Those PINs don't match. Try again.");
        return;
      }
      heroDone = true;
      say('PIN set.');
      return go('done');
    }
    if (name == 'verify') {
      final v = (vals['code'] as String?) ?? '';
      if (v.length < 6) {
        code!
          ..msg = 'Enter all 6 digits.'
          ..state = 'error';
        _notify();
        return;
      }
    }
    final errs = fields.values.where((f) => validate(f).isNotEmpty).toList();
    var tErr = false;
    if (name == 'signup' && ax.terms == 'box' && vals['terms'] != true) {
      tErr = true;
      termsError = true;
    }
    if (errs.isNotEmpty || tErr) {
      if (errs.isNotEmpty && !still) errs.first.focus.requestFocus();
      react('invalid');
      final n = errs.length + (tErr ? 1 : 0);
      final m0 = errs.isNotEmpty ? errs.first.error : AuWords.err['terms']!;
      say(n > 1 ? '$n things need fixing. $m0' : m0);
      _notify();
      return;
    }
    _hideAlert();
    busy = true;
    _btnWords(name);
    btn.busy = true;
    say('Please wait.');
    FocusManager.instance.primaryFocus?.unfocus();
    kb = opts.keyboard == true;
    _notify();
    final serial0 = serial;
    String result;
    try {
      result = await Future<String>.delayed(
        opts.latency,
        () async =>
            (await opts.outcome?.call(name, Map.of(vals))) ?? AuResult.ok,
      );
    } catch (e) {
      // the app's call threw: a network error reads as offline, anything else as failed
      result = auResultOfError(e);
    }
    if (_disposed) return;
    if (serial != serial0 || screen != name) {
      busy = false;
      return;
    }
    btn.busy = false;
    busy = false;
    if (fam.layout?.afterResult(this, name, result) == true) return;
    if (name == 'reset') {
      vals['reset'] = true;
      heroDone = true;
      say('Password saved.');
      return go('done');
    }
    // Forgot password: always "check your email" (never says whether an account exists);
    // only a lost connection or a failure on the app's side keeps the screen, with its alert.
    if (name == 'forgot' &&
        result != AuResult.offline &&
        result != AuResult.failed) {
      return go(fam.afterForgot);
    }
    if (name == 'verify') {
      if (result == AuResult.wrong) {
        _btnFail();
        react('code');
        codeWrong(AuWords.err['code']!);
        say(AuWords.err['code']!);
        _notify();
        return;
      }
      if (result == AuResult.ok) {
        code!.state = 'ok';
        heroDone = true;
        say('Code accepted.');
        _notify();
        _after(
          Duration(milliseconds: opts.reduced ? 200 : 1000),
          () => go(fam.afterVerify(this)),
        );
        return;
      }
    }
    if (result == AuResult.signedIn) {
      _btnOk();
      heroDone = true;
      say('Signed in.');
      _notify();
      _after(
        Duration(milliseconds: opts.reduced ? 300 : 1000),
        () => go(fam.screens.contains('done') ? 'done' : fam.entry),
      );
      return;
    }
    if (result == AuResult.ok ||
        (name == 'signup' && result == AuResult.exists)) {
      // Sign-up always continues to the code, so the screen never says whether the email is taken.
      if (name == 'signup' || name == 'phone') return go('verify');
      _btnOk();
      heroDone = true;
      say('Signed in.');
      _notify();
      _after(
        Duration(milliseconds: opts.reduced ? 300 : 1000),
        () => go('done'),
      );
      return;
    }
    if (result == AuResult.needsVerify) return go('verify');
    _btnFail();
    if (result == AuResult.wrong && fields['password'] != null) {
      fields['password']!.ctl.text = '';
      vals['password'] = '';
    }
    final k = AuWords.alert.containsKey(result) ? result : AuResult.failed;
    _showAlert(k);
    react(k);
    if (result == AuResult.wrong && fields['password'] != null && !still) {
      fields['password']!.focus.requestFocus();
    }
    _notify();
  }

  /// Wrong code: the boxes go red, shake once, and clear (right to left).
  void codeWrong(String msg) {
    final c = code!;
    c
      ..state = 'error'
      ..msg = msg
      ..wrongTick += 1;
    void clear() {
      vals['code'] = '';
      c.ctl.text = '';
      _notify();
    }

    if (calmMotion) {
      vals['code'] = '';
      c.ctl.value = TextEditingValue.empty;
      return;
    }
    _after(const Duration(milliseconds: 360 + 6 * 40 + 160), clear);
  }

  /// PINs that don't match: the dots go red and shake, then clear.
  void pinWrong(String msg) {
    final p = pin!;
    p
      ..state = 'error'
      ..msg = msg
      ..wrongTick += 1;
    _notify();
    _after(Duration(milliseconds: calmMotion ? 0 : 380), () {
      p.ctl.text = '';
      _notify();
    });
  }

  // ---- The app's own calls: Apple / Google, and into the app -------------------
  /// Apple or Google (`apple` · `google`): the app's provider sign-in, then the end screen.
  /// Without [AuOptions.provider] the button only says what it would do.
  Future<void> signInWith(String provider) async {
    final label = provider == 'apple' ? 'Apple' : 'Google';
    final call = opts.provider;
    if (call == null) {
      say('Continue with $label: the app opens the provider\'s sign-in.');
      _notify();
      return;
    }
    if (busy) return;
    _hideAlert();
    busy = true;
    say('Please wait.');
    _notify();
    final serial0 = serial;
    String result;
    try {
      result = await call(provider);
    } catch (e) {
      result = auResultOfError(e);
    }
    if (_disposed) return;
    busy = false;
    if (serial != serial0) return;
    if (result == AuResult.cancelled) {
      _notify();
      return;
    }
    if (result == AuResult.ok) {
      heroDone = true;
      say('Signed in with $label.');
      _notify();
      _after(
        Duration(milliseconds: opts.reduced ? 300 : 1000),
        () => go(fam.screens.contains('done') ? 'done' : screen),
      );
      return;
    }
    // "Email or password is incorrect" is not a provider's answer
    final k = AuWords.alert.containsKey(result) && result != AuResult.wrong
        ? result
        : AuResult.failed;
    _showAlert(k);
    react(k);
    _notify();
  }

  /// The end screen's button: into the app ([AuOptions.onEnter]), else it says the app opens.
  void enter() {
    if (opts.onEnter != null) return opts.onEnter!();
    say('${app.brand} opens.');
    _notify();
  }

  /// The shared ending's next step is turned on.
  void finNext(String title) {
    finOn = true;
    say('$title: done.');
    _notify();
  }

  void faceIdOn() {
    nextOn = true;
    say('Face ID is on. Next time, just look at your phone.');
    _notify();
  }

  // ---- Stills (checks and parity) ---------------------------------------------
  /// Freezes [state] on the current screen (engine.js `setState`).
  void _setState(String state) {
    still = true;
    if (fam.layout?.setState(this, state) == true) return;
    if (state == 'idle') return;
    final sample = opts.long ? {...kSample, ...kLong} : kSample;
    if (pin != null) {
      final p = pin!;
      if (state == 'filled' || state == 'focus') {
        p.ctl.text = state == 'focus' ? '28' : '2849';
      }
      if (state == 'fieldError') {
        p
          ..state = 'error'
          ..msg = "Those PINs don't match. Try again.";
      }
      return;
    }
    if (screen == 'verify') {
      final c = code!;
      if (state == 'filled' || state == 'focus') {
        _setCode(state == 'focus' ? '284' : '284915');
        if (state == 'focus') {
          c.focusStill = true;
          keyboard(true);
        }
      }
      if (state == 'fieldError' || state == 'wrong') {
        codeWrong(AuWords.err['code']!);
        react('code');
      }
      if (state == 'success') {
        _setCode('284915');
        c.state = 'ok';
      }
      return;
    }
    void set(AuField f, String v) {
      vals[f.spec.name] = v;
      f.ctl.text = v;
    }

    if (state == 'fieldError') {
      final x = fields.values
          .where((y) => ['email', 'username', 'phone'].contains(y.spec.kind))
          .firstOrNull;
      if (x != null) set(x, x.spec.kind == 'phone' ? '415' : 'alex.morgan@');
      for (final f in fields.values) {
        validate(f);
      }
      if (screen == 'signup' && ax.terms == 'box') termsError = true;
      react('invalid');
      return;
    }
    for (final f in fields.values) {
      set(
        f,
        f.spec.kind == 'newPassword'
            ? sample['password']!
            : sample[f.spec.kind] ?? sample[f.spec.name] ?? 'Sample',
      );
    }
    if (screen == 'signup') vals['terms'] = true;
    if (state == 'focus' && fields.isNotEmpty) {
      fields.values.first.stillFocus = true;
      keyboard(true);
    }
    final hasBtn = fam.hasSubmit(screen);
    if (state == 'busy' && hasBtn) {
      _btnWords(screen);
      btn.busy = true;
      busy = true;
    }
    if (state == 'success' && hasBtn) {
      _btnOk();
      heroDone = true;
    }
    if (['wrong', 'offline', 'locked'].contains(state)) {
      if (state == 'wrong' && fields['password'] != null) {
        set(fields['password']!, '');
      }
      _showAlert(state);
      react(state);
    }
  }

  // ---- For layouts with their own flow (AuLayout hooks) ------------------------------
  void notify() => _notify();
  void after(Duration d, VoidCallback f) => _after(d, f);
  void btnOk() => _btnOk();
  void btnFail() => _btnFail();
  void btnWords(String name) => _btnWords(name);
  void showAlert(String kind) => _showAlert(kind);
  void hideAlert() => _hideAlert();
  void setCode(String v) => _setCode(v);

  void _setCode(String v) {
    vals['code'] = v;
    code!.ctl.text = v;
  }

  @override
  void dispose() {
    _disposed = true;
    for (final t in _timers) {
      t.cancel();
    }
    for (final f in [...fields.values, ..._retired]) {
      f.dispose();
    }
    code?.ctl.dispose();
    code?.focus.dispose();
    pin?.ctl.dispose();
    super.dispose();
  }
}
