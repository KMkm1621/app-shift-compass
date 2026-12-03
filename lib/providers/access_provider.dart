import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/schicht_models.dart';

/// Built-in developer invite — owner redeems once, then signs in via Anmelden.
const kDeveloperInvite = 'SZ-ENTWICKLER';

const _prefsKey = 'schichtzeit_access_v1';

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
    AccessRole? role,
    bool? universal,
  }) {
    final locked = isProtectedDeveloper;
    final nextRole = locked ? AccessRole.entwickler : (role ?? this.role);
    final nextActive = locked ? true : (active ?? this.active);
    return ManagedUser(
      email: email,
      password: password,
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
        'password': password,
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
      password: j['password'] as String,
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
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) {
        state = state.copyWith(hydrated: true);
        return;
      }
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final usersList = (data['users'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(ManagedUser.fromJson)
          .toList();
      final users = {for (final u in usersList) u.email.toLowerCase(): u};
      final invites = (data['invites'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(InviteTicket.fromJson)
          .toList();
      var builtin = data['builtinDeveloperInviteActive'] as bool? ?? true;
      // Once a Universal Entwickler exists, the starter code stays used.
      if (users.values.any((u) => u.isProtectedDeveloper)) {
        builtin = false;
      }
      final sessionEmail = (data['sessionEmail'] as String?)?.toLowerCase();
      AccessAccount? account;
      if (sessionEmail != null && users.containsKey(sessionEmail)) {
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
      state = AccessState(
        account: account,
        invites: invites,
        users: users,
        builtinDeveloperInviteActive: builtin,
        hydrated: true,
      );
    } catch (e, st) {
      debugPrint('Access restore failed: $e\n$st');
      state = state.copyWith(hydrated: true);
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'users': [for (final u in state.users.values) u.toJson()],
        'invites': [for (final i in state.invites) i.toJson()],
        'builtinDeveloperInviteActive': state.builtinDeveloperInviteActive,
        'sessionEmail': state.account?.email.toLowerCase(),
      });
      await prefs.setString(_prefsKey, payload);
    } catch (e, st) {
      debugPrint('Access persist failed: $e\n$st');
    }
  }

  void _commit(AccessState next) {
    state = next;
    _persist();
  }

  String? signIn(String email, String password) {
    final e = email.trim().toLowerCase();
    final p = password.trim();
    final user = state.users[e];
    if (user == null ||
        user.password.isEmpty ||
        isPendingInviteEmail(e) ||
        user.password != p) {
      return 'Kein Zugang. Bitte Einladungscode einlösen oder Zugangsdaten prüfen.';
    }
    if (!user.active && !user.isProtectedDeveloper) {
      return 'Dieses Konto ist deaktiviert. Bitte die Leitung fragen.';
    }
    ManagedUser live = user;
    if (user.isProtectedDeveloper && !user.active) {
      live = user.copyWith(active: true);
    }
    final users = {...state.users, live.email.toLowerCase(): live};
    _commit(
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
    return null;
  }

  /// Redeem invite → create account (invite-only signup).
  String? redeemInvite({
    required String token,
    required String email,
    required String password,
    required String displayName,
  }) {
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
    if (state.users.containsKey(e)) {
      return 'Diese E-Mail hat schon Zugang — bitte unter Anmelden einloggen.';
    }

    InviteTicket? match;
    if (code == kDeveloperInvite) {
      if (!state.builtinDeveloperInviteActive) {
        return 'Der Entwickler-Code wurde schon einmal eingelöst — bitte Tab Anmelden nutzen.';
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
    }
    if (match == null) {
      return 'Einladung ungültig oder schon benutzt.';
    }

    final consume = match.token.toUpperCase() != kDeveloperInvite;
    final invites = [
      for (final i in state.invites)
        if (i.token == match!.token && consume) i.copyWith(used: true) else i,
    ];
    final isUniversal =
        match.token.toUpperCase() == kDeveloperInvite &&
        match.role == AccessRole.entwickler;
    final preferredName = () {
      final fromForm = displayName.trim();
      if (fromForm.isNotEmpty) return fromForm;
      final fromTicket = match!.personName?.trim();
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
        password: p,
        displayName: preferredName,
        role: match.role,
        active: true,
        inviteToken: match.token,
        universal: isUniversal,
      ),
    };
    _commit(
      state.copyWith(
        invites: invites,
        users: users,
        account: AccessAccount.forRole(
          email: e,
          displayName: preferredName,
          role: match.role,
          universal: isUniversal,
        ),
        // Starter code is one-shot — afterwards use Tab Anmelden.
        builtinDeveloperInviteActive:
            isUniversal ? false : state.builtinDeveloperInviteActive,
      ),
    );
    return null;
  }

  /// Last human-readable reason when [createInvite] returned null.
  String? lastInviteError;

  /// Creates an invite. [personName] may be empty — then a role default is used.
  InviteTicket? createInvite(
    AccessRole role, {
    String? emailHint,
    String? personName,
  }) {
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
    final token = buildPersonalizedInviteToken(
      role: role,
      personName: name,
      existingTokens: [
        for (final i in state.invites) i.token,
        kDeveloperInvite,
      ],
    );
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
    _commit(
      state.copyWith(
        invites: [ticket, ...state.invites],
        users: {...state.users, pendingEmail: pending},
      ),
    );
    return ticket;
  }

  /// Remove an unused invite so the link stops working.
  String? deleteInvite(String token) {
    final me = state.account;
    if (me == null ||
        (me.role != AccessRole.entwickler && me.role != AccessRole.leitung)) {
      return 'Keine Berechtigung.';
    }
    final code = normalizeInviteCode(token);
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
    _commit(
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

  /// Activate / deactivate an existing account (Mitarbeiterverwaltung).
  /// Universal Entwickler accounts are never deactivated or demoted.
  String? setUserActive(String email, bool active) {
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
    final users = {...state.users, key: user.copyWith(active: active)};
    AccessAccount? account = state.account;
    if (!active &&
        account != null &&
        account.email.toLowerCase() == key) {
      account = null;
    }
    _commit(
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

  void signOut() => _commit(state.copyWith(clearAccount: true));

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
