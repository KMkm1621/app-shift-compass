import 'fam_aurora.dart';
import 'fam_constellation.dart';
import 'fam_sheets.dart';
import 'fam_stage.dart';
import 'family.dart';

/// The phase-2c/2d hero layouts with their own flow and drawing (AuLayout): stage, stage2,
/// stagePhone (3D sequences), aurora, constellation, marquee, session. `AuFamily.all` takes them in.
const Map<String, AuFamily> kHero3dFamilies = {
  /// 3b. Stage and sheet: a living 3D hero on a soft stage of the app's colour; the form on a sheet.
  ///   Sign in ──ok──▶ You're in
  ///      ├─ Create account ─▶ Verify email ─▶ You're in
  ///      └─ Forgot password ─▶ Check your email
  'stage': AuFamily.custom(
    id: 'stage',
    entry: 'signin',
    screens: ['signin', 'signup', 'forgot', 'inbox', 'verify', 'done'],
    stage: true,
    afterForgot: 'inbox',
    clock: 'lock',
    finish: true,
    layout: StageLayout.stage(),
  ),

  /// 3b+. The craft flagship: a welcome where the hero is 60 % of the screen; it carries through
  /// every screen, flashes red on an error and blooms in the brand light when you are in.
  'stage2': AuFamily.custom(
    id: 'stage2',
    entry: 'welcome',
    screens: [
      'welcome',
      'signin',
      'signup',
      'forgot',
      'inbox',
      'verify',
      'done',
    ],
    stage: true,
    afterForgot: 'inbox',
    clock: 'lock',
    finish: true,
    layout: StageLayout.stage2(),
  ),

  /// 3c. Stage and sheet, phone first: the vault's dial spins with the number, the door opens.
  ///   Your number ─▶ Enter the code ─▶ You're in
  'stagePhone': AuFamily.custom(
    id: 'stagePhone',
    entry: 'phone',
    screens: ['phone', 'verify', 'done'],
    stage: true,
    afterForgot: 'verify',
    clock: 'phone',
    finish: true,
    layout: StageLayout.phone(),
  ),

  /// M. Marquee: the app's own photos drifting behind a sign-in sheet.
  ///   Welcome ─▶ Sign in / Create account ──ok──▶ You're in
  'marquee': AuFamily.custom(
    id: 'marquee',
    entry: 'welcome',
    screens: ['welcome', 'signin', 'signup', 'done'],
    afterForgot: 'inbox',
    layout: MarqueeLayout(),
  ),

  /// O. Session: over the app itself (session ended · welcome back · save your progress).
  'session': AuFamily.custom(
    id: 'session',
    entry: 'expired',
    screens: ['expired', 'back', 'guest', 'done'],
    afterForgot: 'inbox',
    finish: true,
    layout: SessionLayout(),
  ),

  /// A. Aurora: a living gradient behind a frosted glass card; after signing in, a passkey offer.
  ///   Welcome ─▶ Sign in ──ok──▶ Sign in faster next time ─▶ You're in
  'aurora': AuFamily.custom(
    id: 'aurora',
    entry: 'welcome',
    screens: [
      'welcome',
      'signin',
      'signup',
      'forgot',
      'inbox',
      'passkey',
      'done',
    ],
    afterForgot: 'inbox',
    finish: true,
    layout: AuroraLayout(),
  ),

  /// C. Constellation: the returning user ("Continue as Alex", Face ID, password, other accounts).
  ///   Continue ─▶ Face ID ──ok──▶ You're in   (Use password instead · Use another account)
  'constellation': AuFamily.custom(
    id: 'constellation',
    entry: 'continue',
    screens: ['continue', 'faceid', 'password', 'choose', 'done'],
    stage: true,
    afterForgot: 'inbox',
    align: 'center',
    clock: 'steps',
    finish: true,
    layout: ConstellationLayout(),
  ),
};
