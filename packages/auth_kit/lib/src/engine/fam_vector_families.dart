import 'fam_editorial.dart';
import 'fam_farewell.dart';
import 'fam_gate.dart';
import 'fam_letter.dart';
import 'fam_shield.dart';
import 'fam_steps.dart';
import 'fam_ticket.dart';
import 'family.dart';

/// The phase-2c/2d layouts with their own flow and drawing (AuLayout): steps, editorial, letter,
/// shield, ticket, gate, farewell. `AuFamily.all` takes them in.
const Map<String, AuFamily> kVectorFamilies = {
  /// L. Letter: sign in with a code by email.
  ///   Your email ─▶ Check your email ─▶ Enter the code ─▶ You're in
  'letter': AuFamily.custom(
    id: 'letter',
    entry: 'email',
    screens: ['email', 'inbox', 'verify', 'done'],
    stage: true,
    afterForgot: 'verify',
    align: 'center',
    clock: 'letter',
    finish: true,
    layout: LetterLayout(),
  ),

  /// H. Shield: two-step verification with an authenticator app.
  ///   Protect your account ─▶ Scan ─▶ Enter the code ─▶ Backup codes ─▶ Protected · Challenge
  'shield': AuFamily.custom(
    id: 'shield',
    entry: 'intro',
    screens: ['intro', 'scan', 'verify', 'backup', 'done', 'challenge'],
    stage: true,
    afterForgot: 'verify',
    align: 'center',
    clock: 'shield',
    finish: true,
    afterVerifyTo: 'backup',
    layout: ShieldLayout(),
  ),

  /// T. Ticket: the welcome is the brand colour, a ticket its picture (flood: straight in).
  ///   Welcome ─▶ Sign in / Create account ──ok──▶ You're in
  'ticket': AuFamily.custom(
    id: 'ticket',
    entry: 'welcome',
    screens: ['welcome', 'signin', 'signup', 'done'],
    stage: true,
    afterForgot: 'verify',
    finish: true,
    layout: TicketLayout(),
  ),

  /// G. Gate: invite only; no code, join the waitlist.
  ///   By invite only ──ok──▶ You're in · Join the waitlist ─▶ You're number 1,204
  'gate': AuFamily.custom(
    id: 'gate',
    entry: 'gate',
    screens: ['gate', 'waitlist', 'place', 'done'],
    afterForgot: 'verify',
    clock: 'gate',
    finish: true,
    layout: GateLayout(),
  ),

  /// E. Editorial: a magazine page; the headline is the hero.
  ///   Sign in ⇄ Create account ──ok──▶ You're in · Forgot ─▶ Sent · New password ─▶ Saved
  'editorial': AuFamily.custom(
    id: 'editorial',
    entry: 'signin',
    screens: ['signin', 'signup', 'forgot', 'inbox', 'reset', 'done'],
    afterForgot: 'inbox',
    finish: true,
    layout: EditorialLayout(),
  ),

  /// S. Steps: a step-by-step sign-up, one question per screen.
  ///   Name ─▶ Username ─▶ Birthday ─▶ Interests ─▶ Password ─▶ Terms ─▶ Notifications ─▶ You're in
  'steps': AuFamily.custom(
    id: 'steps',
    entry: 'name',
    screens: StepsLayout.order,
    afterForgot: 'verify',
    finish: true,
    layout: StepsLayout(),
  ),

  /// F. Farewell: sign out, delete account (its own ending).
  ///   Account ─▶ Sign out ─▶ Signed out · Delete ─▶ Why? ─▶ Confirm ─▶ Hold ─▶ Deleted
  'farewell': AuFamily.custom(
    id: 'farewell',
    entry: 'account',
    screens: [
      'account',
      'signout',
      'delete',
      'reason',
      'reauth',
      'confirm',
      'deleted',
      'signedout',
    ],
    afterForgot: 'verify',
    layout: FarewellLayout(),
  ),
};
