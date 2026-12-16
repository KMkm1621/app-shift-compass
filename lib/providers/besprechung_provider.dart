import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BesprechungTermin {
  final String id;
  final String title;
  final DateTime date;
  final String startTime;
  final String endTime;
  final String place;
  final String participants;
  final String note;
  final String createdBy;
  final DateTime createdAt;

  const BesprechungTermin({
    required this.id,
    required this.title,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.place,
    required this.participants,
    required this.note,
    required this.createdBy,
    required this.createdAt,
  });

  String get dateLabel {
    final d = date;
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }

  String get timeLabel => '$startTime–$endTime';

  bool get isUpcoming {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    return !day.isBefore(today);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'startTime': startTime,
        'endTime': endTime,
        'place': place,
        'participants': participants,
        'note': note,
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
      };

  factory BesprechungTermin.fromJson(Map<String, dynamic> j) {
    return BesprechungTermin(
      id: j['id'] as String? ?? 'B-0',
      title: j['title'] as String? ?? 'Besprechung',
      date: DateTime.tryParse(j['date'] as String? ?? '') ?? DateTime.now(),
      startTime: j['startTime'] as String? ?? '09:00',
      endTime: j['endTime'] as String? ?? '10:00',
      place: j['place'] as String? ?? '',
      participants: j['participants'] as String? ?? '',
      note: j['note'] as String? ?? '',
      createdBy: j['createdBy'] as String? ?? '',
      createdAt:
          DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class BesprechungState {
  final List<BesprechungTermin> items;
  const BesprechungState({this.items = const []});

  List<BesprechungTermin> get upcoming {
    final list = [for (final t in items) if (t.isUpcoming) t];
    list.sort((a, b) {
      final c = a.date.compareTo(b.date);
      if (c != 0) return c;
      return a.startTime.compareTo(b.startTime);
    });
    return list;
  }

  List<BesprechungTermin> get past {
    final list = [for (final t in items) if (!t.isUpcoming) t];
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  BesprechungState copyWith({List<BesprechungTermin>? items}) {
    return BesprechungState(items: items ?? this.items);
  }

  Map<String, dynamic> toJson() => {
        'items': [for (final t in items) t.toJson()],
      };

  factory BesprechungState.fromJson(Map<String, dynamic> j) {
    final list = (j['items'] as List?) ?? const [];
    return BesprechungState(
      items: [
        for (final e in list)
          if (e is Map)
            BesprechungTermin.fromJson(Map<String, dynamic>.from(e)),
      ],
    );
  }
}

class BesprechungNotifier extends StateNotifier<BesprechungState> {
  BesprechungNotifier() : super(const BesprechungState()) {
    _restore();
  }

  static const _prefsKey = 'schicht_besprechung_v1';

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      state = BesprechungState.fromJson(Map<String, dynamic>.from(decoded));
    } catch (e, st) {
      debugPrint('Besprechung restore failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(state.toJson()));
    } catch (e, st) {
      debugPrint('Besprechung persist failed: $e\n$st');
    }
  }

  BesprechungTermin? add({
    required String title,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String place,
    required String participants,
    required String note,
    required String createdBy,
  }) {
    final cleaned = title.trim();
    if (cleaned.isEmpty) return null;
    final item = BesprechungTermin(
      id: 'B-${DateTime.now().millisecondsSinceEpoch}',
      title: cleaned,
      date: DateTime(date.year, date.month, date.day),
      startTime: startTime,
      endTime: endTime,
      place: place.trim(),
      participants: participants.trim(),
      note: note.trim(),
      createdBy: createdBy.trim(),
      createdAt: DateTime.now(),
    );
    state = state.copyWith(items: [item, ...state.items]);
    _persist();
    return item;
  }

  void remove(String id) {
    state = state.copyWith(
      items: [
        for (final t in state.items)
          if (t.id != id) t,
      ],
    );
    _persist();
  }
}

final besprechungProvider =
    StateNotifierProvider<BesprechungNotifier, BesprechungState>(
  (ref) => BesprechungNotifier(),
);
