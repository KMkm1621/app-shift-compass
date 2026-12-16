import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TourState {
  final Set<String> completedEmails;
  final bool hydrated;
  /// After finish/skip in this session, stay on Startseite even before prefs write.
  final bool finishedThisSession;

  const TourState({
    this.completedEmails = const {},
    this.hydrated = false,
    this.finishedThisSession = false,
  });

  bool doneFor(String? email) {
    if (finishedThisSession) return true;
    if (email == null || email.isEmpty) return true;
    return completedEmails.contains(email.trim().toLowerCase());
  }

  TourState copyWith({
    Set<String>? completedEmails,
    bool? hydrated,
    bool? finishedThisSession,
  }) {
    return TourState(
      completedEmails: completedEmails ?? this.completedEmails,
      hydrated: hydrated ?? this.hydrated,
      finishedThisSession:
          finishedThisSession ?? this.finishedThisSession,
    );
  }
}

class TourNotifier extends StateNotifier<TourState> {
  TourNotifier() : super(const TourState()) {
    _restore();
  }

  static const _prefsKey = 'schicht_erklaer_tour_v1';

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_prefsKey);
      final emails = <String>{};
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final list = decoded['emails'] as List? ?? const [];
          for (final e in list) {
            if (e is String && e.trim().isNotEmpty) {
              emails.add(e.trim().toLowerCase());
            }
          }
        }
      }
      state = TourState(completedEmails: emails, hydrated: true);
    } catch (e, st) {
      debugPrint('Tour restore failed: $e\n$st');
      state = state.copyWith(hydrated: true);
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode({'emails': state.completedEmails.toList()}),
      );
    } catch (e, st) {
      debugPrint('Tour persist failed: $e\n$st');
    }
  }

  Future<void> markDone(String email) async {
    final key = email.trim().toLowerCase();
    final emails = {
      ...state.completedEmails,
      if (key.isNotEmpty) key,
    };
    state = state.copyWith(
      completedEmails: emails,
      finishedThisSession: true,
    );
    await _persist();
  }

  Future<void> reset(String email) async {
    final key = email.trim().toLowerCase();
    if (key.isEmpty) return;
    state = state.copyWith(
      completedEmails: {
        for (final e in state.completedEmails)
          if (e != key) e,
      },
      finishedThisSession: false,
    );
    await _persist();
  }
}

final tourProvider =
    StateNotifierProvider<TourNotifier, TourState>((ref) => TourNotifier());
