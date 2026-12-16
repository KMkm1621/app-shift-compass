import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum VacationStatus { offen, genehmigt, abgelehnt }

class VacationRequest {
  final String id;
  final String email;
  final String name;
  final DateTime from;
  final DateTime to;
  final String note;
  final VacationStatus status;
  final DateTime createdAt;

  const VacationRequest({
    required this.id,
    required this.email,
    required this.name,
    required this.from,
    required this.to,
    required this.note,
    required this.status,
    required this.createdAt,
  });

  int get days {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    return b.difference(a).inDays + 1;
  }

  String get rangeLabel {
    String d(DateTime x) =>
        '${x.day.toString().padLeft(2, '0')}.${x.month.toString().padLeft(2, '0')}.${x.year}';
    return '${d(from)} – ${d(to)}';
  }

  String get statusLabel => switch (status) {
        VacationStatus.offen => 'Offen',
        VacationStatus.genehmigt => 'Genehmigt',
        VacationStatus.abgelehnt => 'Abgelehnt',
      };

  VacationRequest copyWith({VacationStatus? status}) {
    return VacationRequest(
      id: id,
      email: email,
      name: name,
      from: from,
      to: to,
      note: note,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'from': from.toIso8601String(),
        'to': to.toIso8601String(),
        'note': note,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory VacationRequest.fromJson(Map<String, dynamic> j) {
    return VacationRequest(
      id: j['id'] as String? ?? 'u-0',
      email: j['email'] as String? ?? '',
      name: j['name'] as String? ?? '',
      from: DateTime.tryParse(j['from'] as String? ?? '') ?? DateTime.now(),
      to: DateTime.tryParse(j['to'] as String? ?? '') ?? DateTime.now(),
      note: j['note'] as String? ?? '',
      status: VacationStatus.values.byName(
        j['status'] as String? ?? VacationStatus.offen.name,
      ),
      createdAt:
          DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class UrlaubState {
  final int allowance;
  final List<VacationRequest> requests;

  const UrlaubState({
    this.allowance = 30,
    this.requests = const [],
  });

  int usedDaysFor(String email) {
    var n = 0;
    for (final r in requests) {
      if (r.email.toLowerCase() != email.toLowerCase()) continue;
      if (r.status != VacationStatus.genehmigt) continue;
      n += r.days;
    }
    return n;
  }

  int remainingFor(String email) => allowance - usedDaysFor(email);

  List<VacationRequest> forEmail(String email) => [
        for (final r in requests)
          if (r.email.toLowerCase() == email.toLowerCase()) r,
      ];

  List<VacationRequest> get pending => [
        for (final r in requests)
          if (r.status == VacationStatus.offen) r,
      ];

  UrlaubState copyWith({
    int? allowance,
    List<VacationRequest>? requests,
  }) {
    return UrlaubState(
      allowance: allowance ?? this.allowance,
      requests: requests ?? this.requests,
    );
  }

  Map<String, dynamic> toJson() => {
        'allowance': allowance,
        'requests': [for (final r in requests) r.toJson()],
      };

  factory UrlaubState.fromJson(Map<String, dynamic> j) {
    final list = (j['requests'] as List?) ?? const [];
    return UrlaubState(
      allowance: j['allowance'] as int? ?? 30,
      requests: [
        for (final e in list)
          if (e is Map)
            VacationRequest.fromJson(Map<String, dynamic>.from(e)),
      ],
    );
  }
}

const _prefsKey = 'schichtzeit_urlaub_v1';

class UrlaubNotifier extends StateNotifier<UrlaubState> {
  UrlaubNotifier() : super(const UrlaubState()) {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return;
      state = UrlaubState.fromJson(Map<String, dynamic>.from(decoded));
    } catch (e, st) {
      debugPrint('Urlaub restore failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, jsonEncode(state.toJson()));
    } catch (e, st) {
      debugPrint('Urlaub persist failed: $e\n$st');
    }
  }

  void setAllowance(int days) {
    state = state.copyWith(allowance: days.clamp(0, 365));
    _persist();
  }

  VacationRequest? submit({
    required String email,
    required String name,
    required DateTime from,
    required DateTime to,
    required String note,
  }) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    if (b.isBefore(a)) return null;
    final req = VacationRequest(
      id: 'U-${DateTime.now().millisecondsSinceEpoch}',
      email: email.trim().toLowerCase(),
      name: name.trim().isEmpty ? email : name.trim(),
      from: a,
      to: b,
      note: note.trim(),
      status: VacationStatus.offen,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(requests: [req, ...state.requests]);
    _persist();
    return req;
  }

  VacationRequest? setStatus(String id, VacationStatus status) {
    VacationRequest? updated;
    final next = <VacationRequest>[];
    for (final r in state.requests) {
      if (r.id == id) {
        updated = r.copyWith(status: status);
        next.add(updated);
      } else {
        next.add(r);
      }
    }
    state = state.copyWith(requests: next);
    _persist();
    return updated;
  }

  void remove(String id) {
    state = state.copyWith(
      requests: [
        for (final r in state.requests)
          if (r.id != id) r,
      ],
    );
    _persist();
  }
}

final urlaubProvider =
    StateNotifierProvider<UrlaubNotifier, UrlaubState>(
  (ref) => UrlaubNotifier(),
);
