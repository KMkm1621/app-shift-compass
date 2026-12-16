import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shared Mitarbeiterzugang via Supabase Auth + invitations/profiles.
class AccessCloud {
  AccessCloud._();

  static SupabaseClient? get client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static bool get ready => client != null;

  static Session? get session {
    try {
      return client?.auth.currentSession;
    } catch (_) {
      return null;
    }
  }

  static String _normToken(String raw) {
    final compact = raw.trim().toUpperCase().replaceAll(RegExp(r'[\s_]+'), '-');
    final flat = compact.replaceAll('-', '');
    if (flat == 'SZENTWICKLER' || flat == 'SZENTWICKLUNG') {
      return 'SZ-ENTWICKLER';
    }
    return compact;
  }

  static String _authMessage(Object e) {
    final raw = e.toString().toLowerCase();
    if (raw.contains('invalid login credentials') ||
        raw.contains('invalid_credentials')) {
      return 'E-Mail oder Passwort stimmen nicht. '
          'Neuen Zugang: Tab Einladung mit dem Code von der Leitung.';
    }
    if (raw.contains('user already registered') ||
        raw.contains('already been registered')) {
      return 'Diese E-Mail hat schon Zugang — bitte unter Anmelden einloggen.';
    }
    if (raw.contains('email') && raw.contains('valid')) {
      return 'Bitte eine gültige E-Mail angeben.';
    }
    if (raw.contains('password')) {
      return 'Passwort mindestens 8 Zeichen.';
    }
    if (raw.contains('network') || raw.contains('socket')) {
      return 'Keine Verbindung. Bitte Netz prüfen und erneut versuchen.';
    }
    if (kDebugMode) debugPrint('AccessCloud auth error: $e');
    return 'Anmeldung fehlgeschlagen. Bitte Zugangsdaten prüfen.';
  }

  static Future<Map<String, dynamic>?> lookupInvite(String token) async {
    final c = client;
    if (c == null) return null;
    try {
      final rows = await c.rpc(
        'lookup_invite',
        params: {'p_token': _normToken(token)},
      );
      if (rows is List && rows.isNotEmpty && rows.first is Map) {
        return Map<String, dynamic>.from(rows.first as Map);
      }
      return null;
    } catch (e, st) {
      if (kDebugMode) debugPrint('lookupInvite failed: $e\n$st');
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>> pullInvites() async {
    final c = client;
    if (c == null || session == null) return const [];
    try {
      final invRows = await c
          .from('invitations')
          .select(
            'token, role, email_hint, person_name, created_at, used_at',
          )
          .order('created_at', ascending: false);
      if (invRows is! List) return const [];
      return [
        for (final row in invRows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    } catch (e, st) {
      if (kDebugMode) debugPrint('pull invites failed: $e\n$st');
      return const [];
    }
  }

  static Future<List<Map<String, dynamic>>> pullProfiles() async {
    final c = client;
    if (c == null || session == null) return const [];
    try {
      final profRows = await c.from('profiles').select(
            'email, display_name, role, active, invite_token, universal',
          );
      if (profRows is! List) return const [];
      return [
        for (final row in profRows)
          if (row is Map) Map<String, dynamic>.from(row),
      ];
    } catch (e, st) {
      if (kDebugMode) debugPrint('pull profiles failed: $e\n$st');
      return const [];
    }
  }

  static Future<Map<String, dynamic>?> loadOwnProfile() async {
    final c = client;
    final s = session;
    if (c == null || s == null) return null;
    try {
      final row = await c
          .from('profiles')
          .select(
            'email, display_name, role, active, invite_token, universal',
          )
          .eq('id', s.user.id)
          .maybeSingle();
      if (row == null) return null;
      return Map<String, dynamic>.from(row);
    } catch (e, st) {
      if (kDebugMode) debugPrint('loadOwnProfile failed: $e\n$st');
      return null;
    }
  }

  static Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final c = client;
    if (c == null) return 'offline';
    try {
      await c.auth.signInWithPassword(email: email, password: password);
      return null;
    } catch (e) {
      return _authMessage(e);
    }
  }

  static Future<String?> signUp({
    required String email,
    required String password,
  }) async {
    final c = client;
    if (c == null) return 'offline';
    try {
      await c.auth.signUp(email: email, password: password);
      if (c.auth.currentSession == null) {
        await c.auth.signInWithPassword(email: email, password: password);
      }
      return null;
    } catch (e) {
      return _authMessage(e);
    }
  }

  static Future<void> signOut() async {
    final c = client;
    if (c == null) return;
    try {
      await c.auth.signOut();
    } catch (e, st) {
      if (kDebugMode) debugPrint('cloud signOut: $e\n$st');
    }
  }

  static Future<Map<String, dynamic>?> redeemInvite({
    required String token,
    required String displayName,
    required String email,
  }) async {
    final c = client;
    if (c == null || session == null) return null;
    try {
      final res = await c.rpc(
        'redeem_invite',
        params: {
          'p_token': _normToken(token),
          'p_display_name': displayName,
          'p_email': email,
        },
      );
      if (res is Map) return Map<String, dynamic>.from(res);
      return null;
    } catch (e, st) {
      if (kDebugMode) debugPrint('redeemInvite rpc: $e\n$st');
      return {'ok': false, 'error': 'Einladung konnte nicht eingelöst werden.'};
    }
  }

  static Future<Map<String, dynamic>?> claimDeveloper({
    required String displayName,
    required String email,
    String token = 'SZ-ENTWICKLER',
  }) async {
    final c = client;
    if (c == null || session == null) return null;
    try {
      final res = await c.rpc(
        'claim_developer_access',
        params: {
          'p_display_name': displayName,
          'p_email': email,
          'p_token': token,
        },
      );
      if (res is Map) return Map<String, dynamic>.from(res);
      return null;
    } catch (e, st) {
      if (kDebugMode) debugPrint('claimDeveloper rpc: $e\n$st');
      return {
        'ok': false,
        'error': 'Entwickler-Zugang konnte nicht eingerichtet werden.',
      };
    }
  }

  static Future<Map<String, dynamic>?> createInvite({
    required String role,
    required String token,
    String? personName,
    String? emailHint,
  }) async {
    final c = client;
    if (c == null || session == null) return null;
    try {
      final res = await c.rpc(
        'create_app_invite',
        params: {
          'p_role': role,
          'p_person_name': personName,
          'p_token': token,
          'p_email_hint': emailHint,
        },
      );
      if (res is Map) return Map<String, dynamic>.from(res);
      return null;
    } catch (e, st) {
      if (kDebugMode) debugPrint('createInvite rpc: $e\n$st');
      return {'ok': false, 'error': 'Einladung konnte nicht gespeichert werden.'};
    }
  }

  static Future<Map<String, dynamic>?> deleteInvite(String token) async {
    final c = client;
    if (c == null || session == null) return null;
    try {
      final res = await c.rpc(
        'delete_app_invite',
        params: {'p_token': _normToken(token)},
      );
      if (res is Map) return Map<String, dynamic>.from(res);
      return null;
    } catch (e, st) {
      if (kDebugMode) debugPrint('deleteInvite rpc: $e\n$st');
      return {'ok': false, 'error': 'Einladung konnte nicht gelöscht werden.'};
    }
  }

  static Future<void> ensureProfile({
    required String displayName,
    required String role,
    String? inviteToken,
    bool universal = false,
    String? email,
  }) async {
    final c = client;
    if (c == null || session == null) return;
    try {
      await c.rpc(
        'ensure_access_profile',
        params: {
          'p_display_name': displayName,
          'p_role': role,
          'p_invite_token': inviteToken,
          'p_universal': universal,
          'p_email': email,
        },
      );
    } catch (e, st) {
      if (kDebugMode) debugPrint('ensureProfile: $e\n$st');
    }
  }

  static Future<String?> setProfileActive(String email, bool active) async {
    final c = client;
    if (c == null || session == null) return null;
    try {
      await c
          .from('profiles')
          .update({'active': active})
          .eq('email', email.trim().toLowerCase());
      return null;
    } catch (e, st) {
      if (kDebugMode) debugPrint('setProfileActive: $e\n$st');
      return 'Status konnte nicht gespeichert werden.';
    }
  }

  static Future<String?> setProfileDisplayName(
    String email,
    String displayName,
  ) async {
    final c = client;
    if (c == null || session == null) return null;
    try {
      await c
          .from('profiles')
          .update({'display_name': displayName.trim()})
          .eq('email', email.trim().toLowerCase());
      return null;
    } catch (e, st) {
      if (kDebugMode) debugPrint('setProfileDisplayName: $e\n$st');
      return 'Name konnte nicht gespeichert werden.';
    }
  }
}
