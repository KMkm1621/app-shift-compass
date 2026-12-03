import 'controller.dart';
import 'fam_hooks.dart';
import 'fam_vector_families.dart';
import 'fam_hero3d_families.dart';
import 'model.dart';

/// A layout family's flow (engine.js `FAMILIES[x]` without the drawing): its
/// screens, the entry, the fields each screen asks for, and where the flow
/// goes after the code. The drawing is in the layout widgets (layouts/*.dart).
class AuFamily {
  const AuFamily._({
    required this.id,
    required this.entry,
    required this.screens,
    this.stage = false,
    required this.afterForgot,
    this.align = 'start',
    this.clock = 'form',
    this.motif = false,
    this.ownKeys = false,
    this.band = false,
    this.finish = false,
    this.afterVerifyTo,
    this.layout,
  });

  /// A layout with its own flow and drawing ([AuLayout]: phase 2c/2d families).
  const AuFamily.custom({
    required String id,
    required String entry,
    required List<String> screens,
    bool stage = false,
    String afterForgot = 'inbox',
    String align = 'start',
    String clock = 'form',
    bool finish = false,
    String? afterVerifyTo,
    required AuLayout layout,
  }) : this._(
         id: id,
         entry: entry,
         screens: screens,
         stage: stage,
         afterForgot: afterForgot,
         align: align,
         clock: clock,
         finish: finish,
         afterVerifyTo: afterVerifyTo,
         layout: layout,
       );

  /// The layout's own hooks (null: the engine's defaults).
  final AuLayout? layout;

  final String id, entry;
  final List<String> screens;

  /// `start` · `center` (the headline, the art, the resend row and the PIN dots).
  final String align;

  /// A stage with a hero sits under the status bar (`fam.stage`).
  final bool stage;

  /// Where "Send code" on Forgot password leads: `inbox` ("Check your email") when the family has one, else `verify`.
  final String afterForgot;

  /// The hero clock (engine.js `heroTarget`): `form` (the form fills it) · `phone` (the number, then the code).
  final String clock;

  /// The stage's hero is the design's category scene (`vector: 'motif'`): no shared ending.
  final bool motif;

  /// Numbers are typed on the screen's own keys (`fam.keypad`): no system keyboard, a pinned foot.
  final bool ownKeys;

  /// The brand band holds the logo and words; the form sits in a card over it (`fam.band`).
  final bool band;

  /// The done screen gets the shared ending (engine.js `finish()`): who is in, one next step, the way in.
  final bool finish;

  /// After a right code, always here (keypad: `pin`).
  final String? afterVerifyTo;

  /// After a right code: [afterVerifyTo], else the new password when resetting, else done.
  String afterVerify(AuthController c) =>
      afterVerifyTo ??
      (c.vals['resetting'] == true && screens.contains('reset')
          ? 'reset'
          : 'done');

  /// The fields a screen asks for (sign-up: name, email, new password).
  List<AuFieldSpec> fields(String screen) =>
      layout?.fields(screen) ?? _fields(screen);
  List<AuFieldSpec> _fields(String screen) => switch (screen) {
    'signin' => const [
      AuFieldSpec('email', 'email'),
      AuFieldSpec('password', 'password'),
    ],
    'signup' => const [
      AuFieldSpec('name', 'name'),
      AuFieldSpec('email', 'email'),
      AuFieldSpec('newPassword', 'newPassword'),
    ],
    'forgot' => const [AuFieldSpec('email', 'email')],
    'reset' => const [
      AuFieldSpec('newPassword', 'newPassword', label: 'New password'),
    ],
    'phone' => const [AuFieldSpec('phone', 'phone')],
    _ => const [],
  };

  bool hasCode(String s) => layout?.hasCode(s) ?? s == 'verify';
  bool hasResend(String s) => layout?.hasResend(s) ?? s == 'verify';

  /// The screen's main button submits (busy, success and failure apply).
  bool hasSubmit(String s) =>
      layout?.hasSubmit(s) ??
      const ['signin', 'signup', 'forgot', 'reset', 'phone'].contains(s);

  /// The PIN screens (keypad).
  bool hasPin(String s) => s == 'pin' || s == 'pin2';

  /// C. Clean (CLEAN.md): a white page and nothing extra.
  ///   Sign in ──ok──▶ You're in
  ///      ├─ Create account ─▶ Verify email (code) ─▶ You're in
  ///      └─ Forgot password ─▶ Check your email ─▶ Enter the code ─▶ New password ─▶ Password updated ─▶ Sign in
  static const clean = AuFamily._(
    id: 'clean',
    entry: 'signin',
    screens: ['signin', 'signup', 'forgot', 'inbox', 'verify', 'reset', 'done'],
    afterForgot: 'inbox',
  );

  /// S. Scene: the category picture on a stage; the form on a sheet below it.
  ///   Welcome ─▶ Sign in ──ok──▶ You're in
  ///      ├─ Create account ─▶ Verify email ─▶ You're in
  ///      └─ Forgot password ─▶ Enter the code ─▶ New password ─▶ You're in
  /// (engine.js sends scene's forgot to `inbox`, a screen the family does not have; see PORTING.md.)
  static const scene = AuFamily._(
    id: 'scene',
    entry: 'welcome',
    screens: [
      'welcome',
      'signin',
      'signup',
      'forgot',
      'verify',
      'reset',
      'done',
    ],
    stage: true,
    afterForgot: 'verify',
    motif: true,
  );

  /// S2. Scene with a phone number: one number, a code, done. For delivery, rides, local apps.
  ///   Your number ─▶ Enter the code ─▶ You're in
  static const scenePhone = AuFamily._(
    id: 'scenePhone',
    entry: 'phone',
    screens: ['phone', 'verify', 'done'],
    stage: true,
    afterForgot: 'verify',
    clock: 'phone',
    motif: true,
  );

  /// 1. Logo on top, a quiet stack: the classic (engine.js `STD`, centred).
  static const stack = AuFamily._(
    id: 'stack',
    entry: 'signin',
    screens: ['signin', 'signup', 'forgot', 'inbox', 'verify', 'done'],
    afterForgot: 'inbox',
    align: 'center',
    finish: true,
  );

  /// 10. A white card over a band of the brand colour; the logo and words sit on the colour.
  static const card = AuFamily._(
    id: 'card',
    entry: 'signin',
    screens: ['signin', 'signup', 'forgot', 'inbox', 'verify', 'done'],
    afterForgot: 'inbox',
    band: true,
    finish: true,
  );

  /// 6. Phone first: one number, a code, done — sign in and sign up are one path.
  static const phone = AuFamily._(
    id: 'phone',
    entry: 'phone',
    screens: ['phone', 'verify', 'done'],
    afterForgot: 'verify',
    finish: true,
  );

  /// K. Keypad: no visible form; the number, the code and the PIN on the screen's own keys.
  ///   Your number ─▶ Enter the code ─▶ Create a PIN ─▶ Enter it again ─▶ You're in
  static const keypad = AuFamily._(
    id: 'keypad',
    entry: 'phone',
    screens: ['phone', 'verify', 'pin', 'pin2', 'done'],
    afterForgot: 'verify',
    ownKeys: true,
    finish: true,
    afterVerifyTo: 'pin',
  );

  static final Map<String, AuFamily> all = {
    'clean': clean,
    'scene': scene,
    'scenePhone': scenePhone,
    'stack': stack,
    'card': card,
    'phone': phone,
    'keypad': keypad,
    ...kVectorFamilies,
    ...kHero3dFamilies,
  };

  static AuFamily of(String id) {
    final f = all[id];
    if (f == null) {
      throw ArgumentError(
        'auth_kit: the $id layout is not ported yet (PORTING.md, phase 2)',
      );
    }
    return f;
  }
}
