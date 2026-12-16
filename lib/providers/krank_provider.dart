import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SickStatus { offen, genehmigt, abgelehnt }

class SickAttachment {
  final String name;
  final String mime;
  /// Base64 payload (small doctor-note photos / PDFs).
  final String dataBase64;

  const SickAttachment({
    required this.name,
    required this.mime,
    required this.dataBase64,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'mime': mime,
        'dataBase64': dataBase64,
      };

  /// Lightweight index entry without heavy bytes.
  Map<String, dynamic> toMetaJson() => {
        'name': name,
        'mime': mime,
      };

  factory SickAttachment.fromJson(Map<String, dynamic> j) {
    return SickAttachment(
      name: j['name'] as String? ?? 'attest',
      mime: j['mime'] as String? ?? 'application/octet-stream',
      dataBase64: j['dataBase64'] as String? ?? '',
    );
  }

  bool get isImage => mime.startsWith('image/');
}

class SickRequest {
  final String id;
  final String email;
  final String name;
  final DateTime from;
  final DateTime to;
  final String note;
  final SickStatus status;
  final DateTime createdAt;
  final SickAttachment? attachment;

  const SickRequest({
    required this.id,
    required this.email,
    required this.name,
    required this.from,
    required this.to,
    required this.note,
    required this.status,
    required this.createdAt,
    this.attachment,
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
        SickStatus.offen => 'Offen',
        SickStatus.genehmigt => 'Bestätigt',
        SickStatus.abgelehnt => 'Abgelehnt',
      };

  SickRequest copyWith({SickStatus? status, SickAttachment? attachment}) {
    return SickRequest(
      id: id,
      email: email,
      name: name,
      from: from,
      to: to,
      note: note,
      status: status ?? this.status,
      createdAt: createdAt,
      attachment: attachment ?? this.attachment,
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
        // Keep meta only here; bytes live under a separate prefs key.
        'attachment': attachment?.toMetaJson(),
        'hasAttachment': attachment != null && attachment!.dataBase64.isNotEmpty,
      };

  factory SickRequest.fromJson(
    Map<String, dynamic> j, {
    SickAttachment? attachment,
  }) {
    final attRaw = j['attachment'];
    SickAttachment? att = attachment;
    if (att == null && attRaw is Map) {
      final map = Map<String, dynamic>.from(attRaw);
      // Legacy: bytes inline in the same JSON blob.
      if ((map['dataBase64'] as String?)?.isNotEmpty == true) {
        att = SickAttachment.fromJson(map);
      } else if (j['hasAttachment'] == true) {
        att = SickAttachment(
          name: map['name'] as String? ?? 'attest',
          mime: map['mime'] as String? ?? 'application/octet-stream',
          dataBase64: '',
        );
      }
    }
    return SickRequest(
      id: j['id'] as String? ?? 'k-0',
      email: j['email'] as String? ?? '',
      name: j['name'] as String? ?? '',
      from: DateTime.tryParse(j['from'] as String? ?? '') ?? DateTime.now(),
      to: DateTime.tryParse(j['to'] as String? ?? '') ?? DateTime.now(),
      note: j['note'] as String? ?? '',
      status: SickStatus.values.byName(
        j['status'] as String? ?? SickStatus.offen.name,
      ),
      createdAt:
          DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      attachment: att,
    );
  }
}

class KrankState {
  final List<SickRequest> requests;

  const KrankState({this.requests = const []});

  List<SickRequest> forEmail(String email) => [
        for (final r in requests)
          if (r.email.toLowerCase() == email.toLowerCase()) r,
      ];

  List<SickRequest> get pending => [
        for (final r in requests)
          if (r.status == SickStatus.offen) r,
      ];

  KrankState copyWith({List<SickRequest>? requests}) {
    return KrankState(requests: requests ?? this.requests);
  }

  Map<String, dynamic> toJson() => {
        'requests': [for (final r in requests) r.toJson()],
      };
}

const _prefsKey = 'schichtzeit_krank_v1';
String _attKey(String id) => 'schichtzeit_krank_att_$id';

class KrankNotifier extends StateNotifier<KrankState> {
  KrankNotifier() : super(const KrankState()) {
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
      final list = (decoded['requests'] as List?) ?? const [];
      final requests = <SickRequest>[];
      for (final e in list) {
        if (e is! Map) continue;
        final map = Map<String, dynamic>.from(e);
        final id = map['id'] as String? ?? '';
        SickAttachment? att;
        final attRaw = prefs.getString(_attKey(id));
        if (attRaw != null && attRaw.isNotEmpty) {
          try {
            final aj = jsonDecode(attRaw);
            if (aj is Map) {
              att = SickAttachment.fromJson(Map<String, dynamic>.from(aj));
            }
          } catch (_) {}
        }
        requests.add(SickRequest.fromJson(map, attachment: att));
      }
      state = KrankState(requests: requests);
    } catch (e, st) {
      debugPrint('Krank restore failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Persist attachments separately so the request list never exceeds quota.
      final keepIds = <String>{};
      for (final r in state.requests) {
        keepIds.add(r.id);
        final att = r.attachment;
        if (att != null && att.dataBase64.isNotEmpty) {
          await prefs.setString(
            _attKey(r.id),
            jsonEncode(att.toJson()),
          );
        }
      }
      // Drop orphan attachment blobs.
      for (final key in prefs.getKeys()) {
        if (key.startsWith('schichtzeit_krank_att_')) {
          final id = key.substring('schichtzeit_krank_att_'.length);
          if (!keepIds.contains(id)) {
            await prefs.remove(key);
          }
        }
      }
      await prefs.setString(_prefsKey, jsonEncode(state.toJson()));
    } catch (e, st) {
      debugPrint('Krank persist failed: $e\n$st');
    }
  }

  SickRequest? submit({
    required String email,
    required String name,
    required DateTime from,
    required DateTime to,
    required String note,
    SickAttachment? attachment,
  }) {
    final a = DateTime(from.year, from.month, from.day);
    final b = DateTime(to.year, to.month, to.day);
    if (b.isBefore(a)) return null;
    final req = SickRequest(
      id: 'K-${DateTime.now().millisecondsSinceEpoch}',
      email: email.trim().toLowerCase(),
      name: name.trim().isEmpty ? email : name.trim(),
      from: a,
      to: b,
      note: note.trim(),
      status: SickStatus.offen,
      createdAt: DateTime.now(),
      attachment: attachment,
    );
    state = state.copyWith(requests: [req, ...state.requests]);
    _persist();
    return req;
  }

  SickRequest? setStatus(String id, SickStatus status) {
    SickRequest? updated;
    final next = <SickRequest>[];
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

final krankProvider = StateNotifierProvider<KrankNotifier, KrankState>(
  (ref) => KrankNotifier(),
);
