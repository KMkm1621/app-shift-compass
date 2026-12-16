import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/schicht_models.dart';
import '../services/access_cloud.dart';

/// Built-in developer invite — owner redeems once, then signs in via Anmelden.
const kDeveloperInvite = 'SZ-ENTWICKLER';

const _prefsKey = 'schichtzeit_access_v1';
const _sessionEmailKey = 'schichtzeit_session_email_v1';

String pendingInviteEmail(String token) =>
    'einladung+${normalizeInviteCode(token).toLowerCase()}@pending.local';

bool isPendingInviteEmail(String email) =>
    email.toLowerCase().endsWith('@pending.local');

/// Accepts SZ-ENTWICKLER and friendly spellings like "SZ Entwicklung".
String normalizeInviteCode(String raw) {
  final compact = raw.trim().toUpperCase().replaceAll(RegExp(r'[\s_]+'), '-');
  final flat = compact.replaceAll('-', '');
  if (flat == 'SZENTWICKLER' || flat == 'SZENTWICKLUNG') {
    return kDeveloperInvite;
  }
  return compact;
}

/// Turns "Max Müller" into MAX-MUELLER for personalized invite codes.
String inviteNameSlug(String name) {
  var s = name.trim().toUpperCase();
  const map = {
    'Ä': 'AE',
    'Ö': 'OE',
    'Ü': 'UE',
    'ß': 'SS',
    'À': 'A',
    'Á': 'A',
    'Â': 'A',
    'Ã': 'A',
    'Å': 'A',
    'È': 'E',
    'É': 'E',
    'Ê': 'E',
    'Ë': 'E',
    'Ì': 'I',
    'Í': 'I',
    'Î': 'I',
    'Ï': 'I',
    'Ò': 'O',
    'Ó': 'O',
    'Ô': 'O',
    'Õ': 'O',
    'Ù': 'U',
    'Ú': 'U',
    'Û': 'U',
    'Ç': 'C',
    'Ñ': 'N',
  };
  for (final e in map.entries) {
    s = s.replaceAll(e.key, e.value);
  }
  s = s
      .replaceAll(RegExp(r'[^A-Z0-9]+'), '-')
      .replaceAll(RegExp(r'-+'), '-')
      .replaceAll(RegExp(r'^-+|-+\$'), '');
  if (s.isEmpty) return 'PERSON';
  if (s.length > 24) s = s.substring(0, 24).replaceAll(RegExp(r'-+\$'), '');
  return s.isEmpty ? 'PERSON' : s;
}

String inviteRolePrefix(AccessRole role) => switch (role) {
      AccessRole.entwickler => 'ENT',
      AccessRole.leitung => 'LEI',
      AccessRole.schichtfuehrer => 'SFU',
      AccessRole.mitarbeiter => 'MIT',
    };

/// Personalized code e.g. SZ-MIT-MAX-MUELLER (unique among open invites).
String buildPersonalizedInviteToken({
  required AccessRole role,
  required String personName,
  required Iterable<String> existingTokens,
  String? keepToken,
}) {
  final prefix = inviteRolePrefix(role);
  final slug = inviteNameSlug(personName);
  final taken = {
    for (final t in existingTokens) normalizeInviteCode(t),
  };
  if (keepToken != null) {
    taken.remove(normalizeInviteCode(keepToken));
  }
  var base = 'SZ-$prefix-$slug';
  if (normalizeInviteCode(base) == kDeveloperInvite) {
    base = 'SZ-$prefix-PERSON';
  }
  var candidate = base;
  var n = 2;
  while (taken.contains(normalizeInviteCode(candidate))) {
    candidate = '$base-$n';
    n += 1;
    if (n > 99) {
      candidate =
          '$base-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}';
      break;
    }
  }
  return candidate;
}

enum AccessRole { entwickler, leitung, schichtfuehrer, mitarbeiter }

class InviteTicket {
  final String token;
  final AccessRole role;
  final String? emailHint;
  final String? personName;
  final DateTime createdAt;
  final bool used;

  const InviteTicket({
    required this.token,
    required this.role,
    this.emailHint,
    this.personName,
    required this.createdAt,
    this.used = false,
  });

  InviteTicket copyWith({
    String? token,
    bool? used,
    String? emailHint,
    String? personName,
  }) {
    return InviteTicket(
      token: token ?? this.token,
      role: role,
      emailHint: emailHint ?? this.emailHint,
      personName: personName ?? this.personName,
      createdAt: createdAt,
      used: used ?? this.used,
    );
  }

  String get roleLabel => switch (role) {
        AccessRole.entwickler => 'Entwickler',
        AccessRole.leitung => 'Leitung',
        AccessRole.schichtfuehrer => 'Schichtführer',
        AccessRole.mitarbeiter => 'Mitarbeiter',
      };

  String get sharePath => '/anmelden?invite=$token';

  /// Plain-language steps for the colleague (works on every phone).
  String get shareInstructions =>
      'SchichtZeit-Zugang\n'
      'Code: $token\n\n'
      '1. App öffnen → Anmelden\n'
      '2. Tab „Einladung“ wählen\n'
      '3. Code eingeben, eigene E-Mail + Passwort (min. 8 Zeichen) festlegen\n'
      '4. Später immer Tab „Anmelden“ mit derselben E-Mail und dem Passwort\n\n'
      'Link: $sharePath';

  Map<String, dynamic> toJson() => {
        'token': token,
        'role': role.name,
        'emailHint': emailHint,
        'personName': personName,
        'createdAt': createdAt.toIso8601String(),
        'used': used,
      };

  factory InviteTicket.fromJson(Map<String, dynamic> j) {
    return InviteTicket(
      token: j['token'] as String,
      role: AccessRole.values.byName(j['role'] as String),
      emailHint: j['emailHint'] as String?,
      personName: j['personName'] as String?,
      createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      used: j['used'] as bool? ?? false,
    );
  }
}

class AccessAccount {
  final String email;
  final String displayName;
  final AccessRole role;
  final bool active;
  /// True only for the Universal owner Entwickler (not invited Entwickler).
  final bool universal;
  final Set<String> allowedNavigation;
  final Set<String> allowedTiles;

  const AccessAccount({
    required this.email,
    required this.displayName,
    required this.role,
    this.active = true,
    this.universal = false,
    required this.allowedNavigation,
    required this.allowedTiles,
  });

  bool get fullAccess => role == AccessRole.entwickler;

  bool get isProtectedDeveloper => universal;

  static AccessAccount forRole({
    required String email,
    required String displayName,
    required AccessRole role,
    bool active = true,
    bool universal = false,
  }) {
    final nav = <String>{
      '/',
      '/zeit',
      '/maschinen',
      '/berichte',
      '/einstellungen',
    };
    final tiles = <String>{
      for (final t in schichtTiles)
        if (role == AccessRole.entwickler ||
            role == AccessRole.leitung ||
            t.path != '/entwicklung')
          t.path,
    };
    if (role == AccessRole.schichtfuehrer) {
      tiles.removeWhere(
        (p) => p == '/entwicklung' || p == '/mitarbeiter',
      );
    }
    if (role == AccessRole.mitarbeiter) {
      tiles.removeWhere(
        (p) =>
            p == '/leitung' ||
            p == '/entwicklung' ||
            p == '/statistik' ||
            p == '/stoerung' ||
            p == '/mitarbeiter',
      );
    }
    return AccessAccount(
      email: email,
      displayName: displayName,
      role: role,
      active: active,
      universal: universal && role == AccessRole.entwickler,
      allowedNavigation: nav,
      allowedTiles: tiles,
    );
  }
}

class ManagedUser {
  final String email;
  final String password;
  final String displayName;
  final AccessRole role;
  final bool active;
  final String? inviteToken;
  /// Universal owner (SZ-ENTWICKLER). Invited Entwickler stay false.
  final bool universal;

  const ManagedUser({
    required this.email,
    required this.password,
    required this.displayName,
    required this.role,
    this.active = true,
    this.inviteToken,
    this.universal = false,
  });

  ManagedUser copyWith({
    bool? active,
    String? inviteToken,
    String? displayName,
    String? password,
    AccessRole? role,
    bool? universal,
  }) {
    final locked = isProtectedDeveloper;
    final nextRole = locked ? AccessRole.entwickler : (role ?? this.role);
    final nextActive = locked ? true : (active ?? this.active);
    return ManagedUser(
      email: email,
      password: password ?? this.password,
      displayName: displayName ?? this.displayName,
      role: nextRole,
      active: nextActive,
      inviteToken: inviteToken ?? this.inviteToken,
      universal: locked ? true : (universal ?? this.universal),
    );
  }

  String get roleLabel => switch (role) {
        AccessRole.entwickler => 'Entwickler',
        AccessRole.leitung => 'Leitung',
        AccessRole.schichtfuehrer => 'Schichtführer',
        AccessRole.mitarbeiter => 'Mitarbeiter',
      };

  /// Only the Universal owner is locked — invited Entwickler can be changed.
  bool get isProtectedDeveloper =>
      universal ||
      (role == AccessRole.entwickler &&
          inviteToken?.toUpperCase() == kDeveloperInvite);

  String get sharePath =>
      inviteToken == null ? '' : '/anmelden?invite=$inviteToken';

  Map<String, dynamic> toJson() => {
        'email': email,
        // Never persist passwords on device — Supabase Auth holds credentials.
        'password': '',
        'displayName': displayName,
        'role': role.name,
        'active': active,
        'inviteToken': inviteToken,
        'universal': universal ||
            (inviteToken?.toUpperCase() == kDeveloperInvite &&
                role == AccessRole.entwickler),
      };

  factory ManagedUser.fromJson(Map<String, dynamic> j) {
    final role = AccessRole.values.byName(j['role'] as String);
    final token = j['inviteToken'] as String?;
    final universal = j['universal'] as bool? ??
        (role == AccessRole.entwickler &&
            token?.toUpperCase() == kDeveloperInvite);
    return ManagedUser(
      email: j['email'] as String,
      // Discard any previously stored secret from older app versions.
      password: '',
      displayName: j['displayName'] as String? ?? '',
      role: role,
      active: j['active'] as bool? ?? true,
      inviteToken: token,
      universal: universal,
    );
  }
}

class AccessState {
  final AccessAccount? account;
  final List<InviteTicket> invites;
  final Map<String, ManagedUser> users;
  /// Built-in SZ-ENTWICKLER stays redeemable until explicitly deleted.
  final bool builtinDeveloperInviteActive;
  /// False until local storage has been read — avoids kicking the user out.
  final bool hydrated;

  const AccessState({
    this.account,
    this.invites = const [],
    this.users = const {},
    this.builtinDeveloperInviteActive = true,
    this.hydrated = false,
  });

  /// Open invites plus the built-in developer code while it is still active.
  List<InviteTicket> get visibleInvites {
    final hasBuiltin = invites.any(
      (i) => i.token.toUpperCase() == kDeveloperInvite,
    );
    if (!builtinDeveloperInviteActive || hasBuiltin) return invites;
    return [
      InviteTicket(
        token: kDeveloperInvite,
        role: AccessRole.entwickler,
        createdAt: DateTime.fromMillisecondsSinceEpoch(0),
      ),
      ...invites,
    ];
  }

  AccessState copyWith({
    AccessAccount? account,
    bool clearAccount = false,
    List<InviteTicket>? invites,
    Map<String, ManagedUser>? users,
    bool? builtinDeveloperInviteActive,
    bool? hydrated,
  }) {
    return AccessState(
      account: clearAccount ? null : (account ?? this.account),
      invites: invites ?? this.invites,
      users: users ?? this.users,
      builtinDeveloperInviteActive:
          builtinDeveloperInviteActive ?? this.builtinDeveloperInviteActive,
      hydrated: hydrated ?? this.hydrated,
    );
  }
}

class AccessNotifier extends StateNotifier<AccessState> {
  AccessNotifier() : super(const AccessState()) {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_prefsKey);
      final backupEmail =
          (prefs.getString(_sessionEmailKey) ?? '').trim().toLowerCase();
      // Keep a session that was signed in while restore was still running.
      final liveAccount = state.account;
      if (raw == null || raw.isEmpty) {
        state = state.copyWith(
          account: liveAccount,
          hydrated: true,
        );
        if (liveAccount != null) await _persist();
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        state = state.copyWith(account: liveAccount, hydrated: true);
        return;
      }
      final data = Map<String, dynamic>.from(decoded);
      final users = <String, ManagedUser>{};
      for (final e in (data['users'] as List? ?? const [])) {
        if (e is! Map) continue;
        try {
          final u = ManagedUser.fromJson(Map<String, dynamic>.from(e));
          users[u.email.toLowerCase()] = u;
        } catch (err, st) {
          debugPrint('Skip bad user row: $err\n$st');
        }
      }
      final invites = <InviteTicket>[];
      for (final e in (data['invites'] as List? ?? const [])) {
        if (e is! Map) continue;
        try {
          invites.add(InviteTicket.fromJson(Map<String, dynamic>.from(e)));
        } catch (err, st) {
          debugPrint('Skip bad invite row: $err\n$st');
        }
      }
      var builtin = data['builtinDeveloperInviteActive'] as bool? ?? true;
      // Once a Universal Entwickler exists locally, hide starter until cloud sync.
      // If none, always reopen — stale "used" flags blocked recovery after empty cloud.
      if (users.values.any((u) => u.isProtectedDeveloper)) {
        builtin = false;
      } else {
        builtin = true;
      }
      final sessionEmail = ((data['sessionEmail'] as String?) ?? backupEmail)
          .trim()
          .toLowerCase();
      AccessAccount? account;
      if (sessionEmail.isNotEmpty && users.containsKey(sessionEmail)) {
        final u = users[sessionEmail]!;
        if (u.active || u.isProtectedDeveloper) {
          account = AccessAccount.forRole(
            email: u.email,
            displayName: u.displayName,
            role: u.isProtectedDeveloper ? AccessRole.entwickler : u.role,
            active: u.isProtectedDeveloper ? true : u.active,
            universal: u.isProtectedDeveloper,
          );
        }
      }
      account ??= liveAccount;
      // Remove Bernard permanently (confirmed by owner).
      final purgedUsers = <String, ManagedUser>{
        for (final e in users.entries)
          if (e.value.displayName.trim().toLowerCase() != 'bernard')
            e.key: e.value,
      };
      final purgedInvites = [
        for (final i in invites)
          if ((i.personName ?? '').trim().toLowerCase() != 'bernard') i,
      ];
      final purged = purgedUsers.length != users.length ||
          purgedInvites.length != invites.length;
      if (account != null &&
          account.displayName.trim().toLowerCase() == 'bernard') {
        account = null;
      }
      state = AccessState(
        account: account,
        invites: purgedInvites,
        users: purgedUsers,
        builtinDeveloperInviteActive: builtin,
        hydrated: true,
      );
      if (purged || (account != null && backupEmail != account.email.toLowerCase())) {
        await _persist();
      }
      await _syncFromCloud();
    } catch (e, st) {
      debugPrint('Access restore failed: $e\n$st');
      // Never wipe a live session just because restore failed.
      state = state.copyWith(hydrated: true);
      await _syncFromCloud();
    }
  }

  AccessRole? _roleFromName(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      return AccessRole.values.byName(raw);
    } catch (_) {
      return null;
    }
  }

  /// Pull shared invites/users/session so colleagues can sign in on any device.
  Future<void> _syncFromCloud() async {
    if (!AccessCloud.ready) return;
    try {
      // Migrate a local-only session into Auth so invite create works online.
      final local = state.account;
      if (local != null && AccessCloud.session == null) {
        final key = local.email.toLowerCase();
        final managed = state.users[key];
        final pw = managed?.password ?? '';
        if (pw.isNotEmpty && pw != '__cloud__' && !isPendingInviteEmail(key)) {
          var err = await AccessCloud.signIn(email: key, password: pw);
          if (err != null) {
            err = await AccessCloud.signUp(email: key, password: pw);
            if (err != null &&
                err.contains('schon Zugang')) {
              err = await AccessCloud.signIn(email: key, password: pw);
            }
          }
          if (err == null) {
            await AccessCloud.ensureProfile(
              displayName: local.displayName,
              role: local.role.name,
              inviteToken: managed?.inviteToken,
              universal: local.universal,
              email: key,
            );
          }
        }
      }

      var account = state.account;
      final cloudAccount = await AccessCloud.loadOwnProfile();
      if (cloudAccount != null) {
        final email = ((cloudAccount['email'] as String?) ??
                AccessCloud.session?.user.email ??
                '')
            .trim()
            .toLowerCase();
        final role =
            _roleFromName(cloudAccount['role'] as String?) ??
            AccessRole.mitarbeiter;
        final universal = cloudAccount['universal'] as bool? ?? false;
        final active = cloudAccount['active'] as bool? ?? true;
        if (email.isNotEmpty && (active || universal)) {
          account = AccessAccount.forRole(
            email: email,
            displayName:
                ((cloudAccount['display_name'] as String?) ?? '').trim().isEmpty
                    ? email.split('@').first
                    : (cloudAccount['display_name'] as String).trim(),
            role: universal ? AccessRole.entwickler : role,
            active: universal ? true : active,
            universal: universal,
          );
        }
      }

      final invRows = await AccessCloud.pullInvites();
      final profRows = await AccessCloud.pullProfiles();
      final users = Map<String, ManagedUser>.from(state.users);
      final invites = <InviteTicket>[
        for (final m in invRows)
          if (_roleFromName(m['role'] as String?) != null &&
              ((m['token'] as String?) ?? '').isNotEmpty)
            InviteTicket(
              token: m['token'] as String,
              role: _roleFromName(m['role'] as String?)!,
              emailHint: m['email_hint'] as String?,
              personName: m['person_name'] as String?,
              createdAt:
                  DateTime.tryParse(m['created_at'] as String? ?? '') ??
                      DateTime.now(),
              used: m['used_at'] != null,
            ),
      ];
      // Prefer cloud invites when signed in; keep local-only open invites otherwise.
      final mergedInvites = AccessCloud.session != null
          ? invites
          : [
              ...invites,
              for (final i in state.invites)
                if (!invites.any(
                  (c) =>
                      normalizeInviteCode(c.token) ==
                      normalizeInviteCode(i.token),
                ))
                  i,
            ];

      for (final m in profRows) {
        final email = (m['email'] as String? ?? '').trim().toLowerCase();
        final role = _roleFromName(m['role'] as String?);
        if (email.isEmpty || role == null) continue;
        final prior = users[email];
        users[email] = ManagedUser(
          email: email,
          password: '',
          displayName: (m['display_name'] as String? ?? '').trim(),
          role: role,
          active: m['active'] as bool? ?? true,
          inviteToken: m['invite_token'] as String?,
          universal: m['universal'] as bool? ?? false,
        );
      }
      for (final inv in mergedInvites.where((i) => !i.used)) {
        final pending = pendingInviteEmail(inv.token);
        users.putIfAbsent(
          pending,
          () => ManagedUser(
            email: pending,
            password: '',
            displayName: inv.personName ?? inv.roleLabel,
            role: inv.role,
            active: false,
            inviteToken: inv.token,
          ),
        );
      }

      // Cloud empty / no universal owner → reopen SZ-ENTWICKLER (recovery).
      final cloudUniversal = (cloudAccount?['universal'] as bool? ?? false) ||
          users.values.any((u) => u.isProtectedDeveloper);
      final builtin = cloudUniversal ? false : true;

      state = AccessState(
        account: account ?? state.account,
        invites: mergedInvites,
        users: users,
        builtinDeveloperInviteActive: builtin,
        hydrated: true,
      );
      await _persist();
    } catch (e, st) {
      debugPrint('Access cloud sync failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final session = state.account?.email.toLowerCase();
      final payload = jsonEncode({
        'users': [for (final u in state.users.values) u.toJson()],
        'invites': [for (final i in state.invites) i.toJson()],
        'builtinDeveloperInviteActive': state.builtinDeveloperInviteActive,
        'sessionEmail': session,
      });
      await prefs.setString(_prefsKey, payload);
      if (session == null || session.isEmpty) {
        await prefs.remove(_sessionEmailKey);
      } else {
        await prefs.setString(_sessionEmailKey, session);
      }
      await prefs.reload();
    } catch (e, st) {
      debugPrint('Access persist failed: $e\n$st');
    }
  }

  void _commit(AccessState next) {
    state = next;
    // Persist immediately so a preview reload still finds the session.
    // ignore: discarded_futures
    _persist();
  }

  /// Same as [_commit], but waits until the session is on disk.
  Future<void> _commitAndWait(AccessState next) async {
    state = next;
    await _persist();
  }

  /// Call after login so the session is written before the next route.
  Future<void> flushSession() => _persist();

  Future<String?> signIn(String email, String password) async {
    final e = email.trim().toLowerCase();
    final p = password.trim();
    if (e.isEmpty || !e.contains('@')) {
      return 'Bitte E-Mail und Passwort eingeben.';
    }
    if (p.isEmpty) {
      return 'Bitte E-Mail und Passwort eingeben.';
    }

    if (AccessCloud.ready) {
      var cloudErr = await AccessCloud.signIn(email: e, password: p);
      if (cloudErr == null) {
        final localHint = state.users[e];
        final niceName = () {
          final n = localHint?.displayName.trim() ?? '';
          if (n.isNotEmpty) return n;
          return e.split('@').first;
        }();
        // Stub profile first (never escalates). Then claim Entwickler if seat free.
        await AccessCloud.ensureProfile(
          displayName: niceName,
          role: AccessRole.mitarbeiter.name,
          email: e,
        );
        final claimed = await AccessCloud.claimDeveloper(
          displayName: niceName,
          email: e,
          token: kDeveloperInvite,
        );
        final becameDev = claimed != null && claimed['ok'] == true;
        await _syncFromCloud();
        if (becameDev && state.account?.universal != true) {
          await _applyLocalSignIn(
            ManagedUser(
              email: e,
              password: '',
              displayName: niceName,
              role: AccessRole.entwickler,
              active: true,
              inviteToken: kDeveloperInvite,
              universal: true,
            ),
          );
        }
        if (state.account != null) return null;
        final profile = await AccessCloud.loadOwnProfile();
        if (profile == null) {
          return 'Konto gefunden, aber noch keine Rolle. '
              'Bitte Tab Einladung mit dem Code von der Leitung nutzen.';
        }
        return null;
      }

      // Local account exists → push it into shared Auth so other devices work.
      final local = state.users[e];
      if (local != null &&
          !isPendingInviteEmail(e) &&
          local.password.isNotEmpty &&
          local.password != '__cloud__' &&
          local.password == p &&
          (local.active || local.isProtectedDeveloper)) {
        var upErr = await AccessCloud.signUp(email: e, password: p);
        if (upErr != null && upErr.contains('schon Zugang')) {
          upErr = await AccessCloud.signIn(email: e, password: p);
        }
        if (upErr == null) {
          await AccessCloud.ensureProfile(
            displayName: local.displayName,
            role: local.role.name,
            inviteToken: local.inviteToken,
            universal: local.isProtectedDeveloper,
            email: e,
          );
          await _applyLocalSignIn(local);
          await _syncFromCloud();
          return null;
        }
      }

      if (cloudErr != 'offline') {
        // Fall through to local only when cloud is unreachable.
        final looksWrong = cloudErr.contains('stimmen nicht') ||
            cloudErr.contains('fehlgeschlagen');
        if (looksWrong && state.users[e] == null) {
          return cloudErr;
        }
        if (looksWrong &&
            (state.users[e]?.password == '__cloud__' ||
                state.users[e]?.password != p)) {
          return cloudErr;
        }
      }
    }

    final user = state.users[e];
    if (user == null ||
        user.password.isEmpty ||
        user.password == '__cloud__' ||
        isPendingInviteEmail(e) ||
        user.password != p) {
      return 'Kein Zugang. Bitte Einladungscode unter Tab Einladung einlösen '
          'oder E-Mail und Passwort prüfen.';
    }
    if (!user.active && !user.isProtectedDeveloper) {
      return 'Dieses Konto ist deaktiviert. Bitte die Leitung fragen.';
    }
    await _applyLocalSignIn(user);
    return null;
  }

  Future<void> _applyLocalSignIn(ManagedUser user) async {
    ManagedUser live = user;
    if (user.isProtectedDeveloper && !user.active) {
      live = user.copyWith(active: true);
    }
    final users = {...state.users, live.email.toLowerCase(): live};
    await _commitAndWait(
      state.copyWith(
        users: users,
        account: AccessAccount.forRole(
          email: live.email,
          displayName: live.displayName,
          role: live.isProtectedDeveloper
              ? AccessRole.entwickler
              : live.role,
          active: live.isProtectedDeveloper ? true : live.active,
          universal: live.isProtectedDeveloper,
        ),
      ),
    );
  }

  /// Redeem invite → create account (invite-only signup). Shared via cloud.
  Future<String?> redeemInvite({
    required String token,
    required String email,
    required String password,
    required String displayName,
  }) async {
    final code = normalizeInviteCode(token);
    final e = email.trim().toLowerCase();
    final p = password.trim();
    final name = displayName.trim().isEmpty
        ? e.split('@').first
        : displayName.trim();
    if (code.isEmpty) return 'Einladungscode fehlt.';
    if (e.isEmpty || !e.contains('@')) {
      return 'Bitte eine gültige E-Mail angeben.';
    }
    if (p.length < 8) return 'Passwort mindestens 8 Zeichen.';

    final existing = state.users[e];
    if (existing != null &&
        !isPendingInviteEmail(e) &&
        existing.password.isNotEmpty &&
        existing.password != '__cloud__') {
      return 'Diese E-Mail hat schon Zugang — bitte unter Anmelden einloggen.';
    }

    InviteTicket? match;
    if (code == kDeveloperInvite) {
      final localOwner = state.users.values.cast<ManagedUser?>().firstWhere(
            (u) => u!.isProtectedDeveloper,
            orElse: () => null,
          );
      // Never hard-block recovery: cloud claim decides if the seat is free.
      // Same E-Mail with existing Auth goes through signIn + claim below.
      if (!state.builtinDeveloperInviteActive &&
          localOwner != null &&
          localOwner.email.toLowerCase() != e &&
          !AccessCloud.ready) {
        return 'Der Entwickler-Code wurde schon einmal eingelöst — '
            'bitte Tab Anmelden nutzen.';
      }
      match = InviteTicket(
        token: kDeveloperInvite,
        role: AccessRole.entwickler,
        createdAt: DateTime.now(),
      );
    } else {
      match = state.invites.cast<InviteTicket?>().firstWhere(
            (i) => normalizeInviteCode(i!.token) == code && !i.used,
            orElse: () => null,
          );
      if (match == null && AccessCloud.ready) {
        final remote = await AccessCloud.lookupInvite(code);
        if (remote != null) {
          final role = _roleFromName(remote['role'] as String?);
          final tok = remote['token'] as String?;
          if (role != null && tok != null) {
            match = InviteTicket(
              token: tok,
              role: role,
              emailHint: remote['email_hint'] as String?,
              personName: remote['person_name'] as String?,
              createdAt: DateTime.now(),
            );
          }
        }
      }
    }
    if (match == null) {
      return 'Einladung ungültig oder schon benutzt. '
          'Neuen Code in Mitarbeiterverwaltung erzeugen.';
    }

    if (AccessCloud.ready) {
      var authErr = await AccessCloud.signUp(email: e, password: p);
      if (authErr != null && authErr.contains('schon Zugang')) {
        authErr = await AccessCloud.signIn(email: e, password: p);
      }
      if (authErr != null && authErr != 'offline') {
        return authErr;
      }
      if (authErr == null) {
        final preferredName = () {
          final fromForm = displayName.trim();
          if (fromForm.isNotEmpty) return fromForm;
          final fromTicket = match!.personName?.trim();
          if (fromTicket != null && fromTicket.isNotEmpty) return fromTicket;
          return name;
        }();
        final Map<String, dynamic>? rpc = code == kDeveloperInvite
            ? await AccessCloud.claimDeveloper(
                displayName: preferredName,
                email: e,
                token: kDeveloperInvite,
              )
            : await AccessCloud.redeemInvite(
                token: match.token,
                displayName: preferredName,
                email: e,
              );
        if (rpc != null && rpc['ok'] == false) {
          return (rpc['error'] as String?) ??
              'Einladung konnte nicht eingelöst werden.';
        }
        final role = _roleFromName(rpc?['role'] as String?) ?? match.role;
        final isUniversal = rpc?['universal'] == true ||
            (code == kDeveloperInvite && role == AccessRole.entwickler);
        final users = <String, ManagedUser>{
          for (final entry in state.users.entries)
            if (!(entry.value.inviteToken != null &&
                normalizeInviteCode(entry.value.inviteToken!) ==
                    normalizeInviteCode(match.token) &&
                isPendingInviteEmail(entry.key)))
              entry.key: entry.value,
          e: ManagedUser(
            email: e,
            password: '',
            displayName: preferredName,
            role: role,
            active: true,
            inviteToken: match.token,
            universal: isUniversal,
          ),
        };
        final consume = match.token.toUpperCase() != kDeveloperInvite;
        final invites = [
          for (final i in state.invites)
            if (normalizeInviteCode(i.token) ==
                    normalizeInviteCode(match.token) &&
                consume)
              i.copyWith(used: true)
            else
              i,
        ];
        await _commitAndWait(
          state.copyWith(
            invites: invites,
            users: users,
            account: AccessAccount.forRole(
              email: e,
              displayName: preferredName,
              role: role,
              universal: isUniversal,
            ),
            builtinDeveloperInviteActive:
                isUniversal ? false : state.builtinDeveloperInviteActive,
          ),
        );
        await _syncFromCloud();
        return null;
      }
    }

    // Offline / no cloud: keep previous local redeem behaviour.
    final ticket = match;
    final consume = ticket.token.toUpperCase() != kDeveloperInvite;
    final invites = [
      for (final i in state.invites)
        if (i.token == ticket.token && consume) i.copyWith(used: true) else i,
    ];
    final isUniversal =
        ticket.token.toUpperCase() == kDeveloperInvite &&
        ticket.role == AccessRole.entwickler;
    final preferredName = () {
      final fromForm = displayName.trim();
      if (fromForm.isNotEmpty) return fromForm;
      final fromTicket = ticket.personName?.trim();
      if (fromTicket != null && fromTicket.isNotEmpty) return fromTicket;
      return name;
    }();
    final users = <String, ManagedUser>{
      for (final entry in state.users.entries)
        if (!(entry.value.inviteToken != null &&
            normalizeInviteCode(entry.value.inviteToken!) ==
                normalizeInviteCode(match.token) &&
            isPendingInviteEmail(entry.key)))
          entry.key: entry.value,
      e: ManagedUser(
        email: e,
        password: '',
        displayName: preferredName,
        role: match.role,
        active: true,
        inviteToken: match.token,
        universal: isUniversal,
      ),
    };
    await _commitAndWait(
      state.copyWith(
        invites: invites,
        users: users,
        account: AccessAccount.forRole(
          email: e,
          displayName: preferredName,
          role: match.role,
          universal: isUniversal,
        ),
        builtinDeveloperInviteActive:
            isUniversal ? false : state.builtinDeveloperInviteActive,
      ),
    );
    return null;
  }

  /// Last human-readable reason when [createInvite] returned null.
  String? lastInviteError;

  /// Creates an invite. [personName] may be empty — then a role default is used.
  Future<InviteTicket?> createInvite(
    AccessRole role, {
    String? emailHint,
    String? personName,
  }) async {
    lastInviteError = null;
    final me = state.account;
    if (me == null) {
      lastInviteError = 'Bitte zuerst anmelden.';
      return null;
    }
    if (me.role != AccessRole.entwickler && me.role != AccessRole.leitung) {
      lastInviteError =
          'Nur Leitung oder Entwickler können Zugänge erzeugen.';
      return null;
    }
    if (me.role == AccessRole.leitung && role == AccessRole.entwickler) {
      lastInviteError = 'Leitung darf keinen Entwickler-Zugang erzeugen.';
      return null;
    }
    var name = (personName ?? '').trim();
    if (name.isEmpty) {
      final label = switch (role) {
        AccessRole.entwickler => 'Entwickler',
        AccessRole.leitung => 'Leitung',
        AccessRole.schichtfuehrer => 'Schichtfuehrer',
        AccessRole.mitarbeiter => 'Mitarbeiter',
      };
      name = '$label-Zugang';
    }
    if (name.length > 80) {
      lastInviteError = 'Name ist zu lang.';
      return null;
    }

    // Ensure manager session is in shared Auth before publishing the invite.
    if (AccessCloud.ready && AccessCloud.session == null) {
      await _syncFromCloud();
    }

    final token = buildPersonalizedInviteToken(
      role: role,
      personName: name,
      existingTokens: [
        for (final i in state.invites) i.token,
        kDeveloperInvite,
      ],
    );

    if (AccessCloud.ready) {
      if (AccessCloud.session == null) {
        lastInviteError =
            'Bitte einmal abmelden und mit E-Mail/Passwort neu anmelden, '
            'damit Einladungen für Kollegen auf allen Geräten gelten.';
        return null;
      }
      final remote = await AccessCloud.createInvite(
        role: role.name,
        token: token,
        personName: name,
        emailHint: emailHint,
      );
      if (remote != null && remote['ok'] == false) {
        lastInviteError = (remote['error'] as String?) ??
            'Einladung konnte nicht gespeichert werden.';
        return null;
      }
    }

    final ticket = InviteTicket(
      token: token,
      role: role,
      emailHint: emailHint,
      personName: name,
      createdAt: DateTime.now(),
    );
    final pendingEmail = pendingInviteEmail(token);
    final pending = ManagedUser(
      email: pendingEmail,
      password: '',
      displayName: name,
      role: role,
      active: false,
      inviteToken: token,
    );
    await _commitAndWait(
      state.copyWith(
        invites: [ticket, ...state.invites],
        users: {...state.users, pendingEmail: pending},
      ),
    );
    return ticket;
  }

  /// Remove an unused invite so the link stops working.
  Future<String?> deleteInvite(String token) async {
    final me = state.account;
    if (me == null ||
        (me.role != AccessRole.entwickler && me.role != AccessRole.leitung)) {
      return 'Keine Berechtigung.';
    }
    final code = normalizeInviteCode(token);
    if (AccessCloud.ready && AccessCloud.session != null) {
      final remote = await AccessCloud.deleteInvite(code);
      if (remote != null && remote['ok'] == false) {
        return (remote['error'] as String?) ?? 'Einladung nicht gefunden.';
      }
    }
    final before = state.invites.length;
    final invites = [
      for (final i in state.invites)
        if (normalizeInviteCode(i.token) != code) i,
    ];
    final disableBuiltin = code == kDeveloperInvite;
    if (invites.length == before && !disableBuiltin) {
      return 'Einladung nicht gefunden.';
    }
    if (disableBuiltin &&
        !state.builtinDeveloperInviteActive &&
        invites.length == before) {
      return 'Einladung nicht gefunden.';
    }
    await _commitAndWait(
      state.copyWith(
        invites: invites,
        builtinDeveloperInviteActive:
            disableBuiltin ? false : state.builtinDeveloperInviteActive,
      ),
    );
    return null;
  }

  /// Wipe every open / used invite from the list.
  String? clearAllInvites() {
    final me = state.account;
    if (me == null ||
        (me.role != AccessRole.entwickler && me.role != AccessRole.leitung)) {
      return 'Keine Berechtigung.';
    }
    _commit(
      state.copyWith(
        invites: const [],
        builtinDeveloperInviteActive: false,
      ),
    );
    return null;
  }

  /// Permanently remove a managed account / pending invite (not Universal Entwickler).
  String? deleteUser(String email) {
    final me = state.account;
    if (me == null ||
        (me.role != AccessRole.entwickler && me.role != AccessRole.leitung)) {
      return 'Keine Berechtigung.';
    }
    final key = email.trim().toLowerCase();
    final user = state.users[key];
    if (user == null) return 'Konto nicht gefunden.';
    if (user.isProtectedDeveloper) {
      return 'Das Universal-Entwickler-Konto ist geschützt und kann nicht gelöscht werden.';
    }
    if (key == me.email.toLowerCase()) {
      return 'Du kannst dein eigenes Konto nicht löschen.';
    }
    if (user.role == AccessRole.entwickler &&
        me.role != AccessRole.entwickler) {
      return 'Eingeladene Entwickler kann nur ein Entwickler löschen.';
    }

    final users = <String, ManagedUser>{
      for (final e in state.users.entries)
        if (e.key != key) e.key: e.value,
    };

    var invites = state.invites;
    var builtin = state.builtinDeveloperInviteActive;
    if (user.inviteToken != null) {
      final tok = normalizeInviteCode(user.inviteToken!);
      if (tok == kDeveloperInvite) {
        builtin = false;
      }
      invites = [
        for (final i in state.invites)
          if (normalizeInviteCode(i.token) != tok) i,
      ];
    }

    AccessAccount? account = state.account;
    if (account != null && account.email.toLowerCase() == key) {
      account = null;
    }

    _commit(
      AccessState(
        account: account,
        invites: invites,
        users: users,
        builtinDeveloperInviteActive: builtin,
        hydrated: state.hydrated,
      ),
    );
    return null;
  }

  /// Delete by display name (case-insensitive). Removes matching accounts + invites.
  int deleteUsersNamed(String name) {
    final target = name.trim().toLowerCase();
    if (target.isEmpty) return 0;
    final keys = [
      for (final e in state.users.entries)
        if (e.value.displayName.trim().toLowerCase() == target) e.key,
    ];
    var removed = 0;
    for (final key in keys) {
      final err = deleteUser(key);
      if (err == null) removed += 1;
    }
    // Also drop unused invites with that person name.
    final before = state.invites.length;
    final invites = [
      for (final i in state.invites)
        if ((i.personName ?? '').trim().toLowerCase() != target) i,
    ];
    if (invites.length != before) {
      _commit(state.copyWith(invites: invites));
    }
    return removed;
  }

  /// Activate / deactivate an existing account (Mitarbeiterverwaltung).
  /// Universal Entwickler accounts are never deactivated or demoted.
  Future<String?> setUserActive(String email, bool active) async {
    final me = state.account;
    if (me == null ||
        (me.role != AccessRole.entwickler && me.role != AccessRole.leitung)) {
      return 'Keine Berechtigung.';
    }
    final key = email.trim().toLowerCase();
    final user = state.users[key];
    if (user == null) return 'Konto nicht gefunden.';
    if (user.isProtectedDeveloper) {
      return 'Das Universal-Entwickler-Konto ist geschützt und kann nicht geändert werden.';
    }
    if (key == me.email.toLowerCase()) {
      return 'Du kannst dein eigenes Konto nicht deaktivieren.';
    }
    if (user.role == AccessRole.entwickler &&
        me.role != AccessRole.entwickler) {
      return 'Eingeladene Entwickler kann nur ein Entwickler ändern.';
    }
    final cloudErr = await AccessCloud.setProfileActive(key, active);
    if (cloudErr != null) return cloudErr;
    final users = {...state.users, key: user.copyWith(active: active)};
    AccessAccount? account = state.account;
    if (!active &&
        account != null &&
        account.email.toLowerCase() == key) {
      account = null;
    }
    await _commitAndWait(
      AccessState(
        account: account,
        invites: state.invites,
        users: users,
        builtinDeveloperInviteActive: state.builtinDeveloperInviteActive,
        hydrated: state.hydrated,
      ),
    );
    return null;
  }

  /// Change display name for an invited / managed account.
  String? setUserDisplayName(String email, String displayName) {
    final me = state.account;
    if (me == null ||
        (me.role != AccessRole.entwickler && me.role != AccessRole.leitung)) {
      return 'Keine Berechtigung.';
    }
    final key = email.trim().toLowerCase();
    final user = state.users[key];
    if (user == null) return 'Konto nicht gefunden.';
    final name = displayName.trim();
    if (name.isEmpty) return 'Bitte einen Namen eintragen.';
    if (name.length > 80) return 'Name ist zu lang.';
    // Pending invite accounts: personalize the SZ-… code with the name.
    if (isPendingInviteEmail(key) &&
        user.inviteToken != null &&
        normalizeInviteCode(user.inviteToken!) != kDeveloperInvite) {
      return setInvitePersonName(user.inviteToken!, name);
    }
    final users = {...state.users, key: user.copyWith(displayName: name)};
    final invites = [
      for (final i in state.invites)
        if (user.inviteToken != null &&
            normalizeInviteCode(i.token) ==
                normalizeInviteCode(user.inviteToken!))
          i.copyWith(personName: name)
        else
          i,
    ];
    AccessAccount? account = state.account;
    if (account != null && account.email.toLowerCase() == key) {
      account = AccessAccount.forRole(
        email: account.email,
        displayName: name,
        role: account.role,
        active: account.active,
        universal: account.universal,
      );
    }
    _commit(
      AccessState(
        account: account,
        invites: invites,
        users: users,
        builtinDeveloperInviteActive: state.builtinDeveloperInviteActive,
        hydrated: state.hydrated,
      ),
    );
    return null;
  }

  /// Rename a person on an open invite and personalize the SZ-… code.
  String? setInvitePersonName(String token, String displayName) {
    final me = state.account;
    if (me == null ||
        (me.role != AccessRole.entwickler && me.role != AccessRole.leitung)) {
      return 'Keine Berechtigung.';
    }
    final code = normalizeInviteCode(token);
    final name = displayName.trim();
    if (name.isEmpty) return 'Bitte einen Namen eintragen.';
    if (name.length > 80) return 'Name ist zu lang.';
    InviteTicket? match;
    for (final i in state.invites) {
      if (normalizeInviteCode(i.token) == code && !i.used) {
        match = i;
        break;
      }
    }
    if (match == null) return 'Offene Einladung nicht gefunden.';
    if (normalizeInviteCode(match.token) == kDeveloperInvite) {
      return 'Der Entwickler-Code bleibt fest.';
    }
    final newToken = buildPersonalizedInviteToken(
      role: match.role,
      personName: name,
      existingTokens: state.invites.map((i) => i.token),
      keepToken: match.token,
    );
    final oldPending = pendingInviteEmail(match.token);
    final newPending = pendingInviteEmail(newToken);
    final invites = [
      for (final i in state.invites)
        if (normalizeInviteCode(i.token) == code && !i.used)
          i.copyWith(token: newToken, personName: name)
        else
          i,
    ];
    final users = <String, ManagedUser>{};
    for (final entry in state.users.entries) {
      final u = entry.value;
      final linked = u.inviteToken != null &&
          normalizeInviteCode(u.inviteToken!) == code;
      if (isPendingInviteEmail(entry.key) && linked) {
        continue; // drop old pending key
      }
      if (linked) {
        users[entry.key] = u.copyWith(displayName: name, inviteToken: newToken);
      } else {
        users[entry.key] = u;
      }
    }
    final prior = state.users[oldPending] ?? state.users[newPending];
    users[newPending] = ManagedUser(
      email: newPending,
      password: '',
      displayName: name,
      role: match.role,
      active: false,
      inviteToken: newToken,
      universal: prior?.universal ?? false,
    );
    _commit(
      AccessState(
        account: state.account,
        invites: invites,
        users: users,
        builtinDeveloperInviteActive: state.builtinDeveloperInviteActive,
        hydrated: state.hydrated,
      ),
    );
    return null;
  }

  /// Roles are fixed at invite redeem — never change an Entwickler account.
  String? setUserRole(String email, AccessRole role) {
    final me = state.account;
    if (me == null || me.role != AccessRole.entwickler) {
      return 'Keine Berechtigung.';
    }
    final key = email.trim().toLowerCase();
    final user = state.users[key];
    if (user == null) return 'Konto nicht gefunden.';
    if (user.isProtectedDeveloper) {
      return 'Das Universal-Entwickler-Konto ist geschützt und kann nicht geändert werden.';
    }
    return 'Rollen bleiben wie bei der Einladung — bitte neuen Link erzeugen.';
  }

  Future<void> signOut() async {
    await AccessCloud.signOut();
    await _commitAndWait(state.copyWith(clearAccount: true));
  }

  void applyInviteFromLink(String? raw) {
    if (raw == null || raw.trim().isEmpty) return;
    debugPrint('Invite link detected: ${raw.trim()}');
  }
}

final accessProvider =
    StateNotifierProvider<AccessNotifier, AccessState>((ref) => AccessNotifier());

final accessAccountProvider = Provider<AccessAccount?>((ref) {
  return ref.watch(accessProvider).account;
});
