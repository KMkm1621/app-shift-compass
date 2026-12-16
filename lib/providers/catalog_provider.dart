import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/schicht_models.dart';
import 'access_provider.dart';

const _machinesPrefsKey = 'schichtzeit_machines_v1';
const _linesPrefsKey = 'schichtzeit_lines_v1';

Map<String, dynamic> _machineToJson(MachineItem m) => {
      'id': m.id,
      'name': m.name,
      'hall': m.hall,
      'status': m.status,
      'operatorName': m.operatorName,
      'photo': m.photo,
      'uptime': m.uptime,
    };

MachineItem _machineFromJson(Map<String, dynamic> j) => MachineItem(
      id: j['id'] as String? ?? 'm-${DateTime.now().millisecondsSinceEpoch}',
      name: j['name'] as String? ?? '',
      hall: j['hall'] as String? ?? '',
      status: j['status'] as String? ?? '',
      operatorName: j['operatorName'] as String? ?? '',
      photo: j['photo'] as String? ?? '',
      uptime: (j['uptime'] as num?)?.toDouble() ?? 1,
    );

Map<String, dynamic> _lineToJson(LineItem l) => {
      'id': l.id,
      'name': l.name,
      'shift': l.shift,
      'jobs': l.jobs,
      'photo': l.photo,
      'accent': l.accent.toARGB32(),
    };

LineItem _lineFromJson(Map<String, dynamic> j) => LineItem(
      id: j['id'] as String? ?? 'l-${DateTime.now().millisecondsSinceEpoch}',
      name: j['name'] as String? ?? '',
      shift: j['shift'] as String? ?? '',
      jobs: j['jobs'] as int? ?? 0,
      photo: j['photo'] as String? ?? '',
      accent: Color(j['accent'] as int? ?? 0xFF2582F5),
    );

class MachinesNotifier extends StateNotifier<List<MachineItem>> {
  MachinesNotifier() : super(const []) {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_machinesPrefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      state = [
        for (final e in decoded)
          if (e is Map) _machineFromJson(Map<String, dynamic>.from(e)),
      ];
    } catch (e, st) {
      debugPrint('Machines restore failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _machinesPrefsKey,
        jsonEncode([for (final m in state) _machineToJson(m)]),
      );
    } catch (e, st) {
      debugPrint('Machines persist failed: $e\n$st');
    }
  }

  void add(MachineItem item) {
    state = [...state, item];
    _persist();
  }

  void remove(String id) {
    state = state.where((m) => m.id != id).toList(growable: false);
    _persist();
  }
}

final machinesCatalogProvider =
    StateNotifierProvider<MachinesNotifier, List<MachineItem>>(
  (ref) => MachinesNotifier(),
);

const _faultsPrefsKey = 'schichtzeit_faults_v1';
const _messagesPrefsKey = 'schichtzeit_messages_v1';

Map<String, dynamic> _faultToJson(FaultItem f) => {
      'id': f.id,
      'machine': f.machine,
      'title': f.title,
      'priority': f.priority,
      'opened': f.opened,
    };

FaultItem _faultFromJson(Map<String, dynamic> j) => FaultItem(
      id: j['id'] as String? ?? 'f-${DateTime.now().millisecondsSinceEpoch}',
      machine: j['machine'] as String? ?? '',
      title: j['title'] as String? ?? '',
      priority: j['priority'] as String? ?? '',
      opened: j['opened'] as String? ?? '',
    );

Map<String, dynamic> _messageToJson(MessageItem m) => {
      'from': m.from,
      'preview': m.preview,
      'time': m.time,
      'unread': m.unread,
    };

MessageItem _messageFromJson(Map<String, dynamic> j) => MessageItem(
      from: j['from'] as String? ?? '',
      preview: j['preview'] as String? ?? '',
      time: j['time'] as String? ?? '',
      unread: j['unread'] as bool? ?? false,
    );

class FaultsNotifier extends StateNotifier<List<FaultItem>> {
  FaultsNotifier() : super(const []) {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_faultsPrefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      state = [
        for (final e in decoded)
          if (e is Map) _faultFromJson(Map<String, dynamic>.from(e)),
      ];
    } catch (e, st) {
      debugPrint('Faults restore failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _faultsPrefsKey,
        jsonEncode([for (final f in state) _faultToJson(f)]),
      );
    } catch (e, st) {
      debugPrint('Faults persist failed: $e\n$st');
    }
  }

  void add(FaultItem item) {
    state = [item, ...state];
    _persist();
  }

  void remove(String id) {
    state = state.where((f) => f.id != id).toList(growable: false);
    _persist();
  }
}

final faultsCatalogProvider =
    StateNotifierProvider<FaultsNotifier, List<FaultItem>>(
  (ref) => FaultsNotifier(),
);

class LinesNotifier extends StateNotifier<List<LineItem>> {
  LinesNotifier() : super(const []) {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_linesPrefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      state = [
        for (final e in decoded)
          if (e is Map) _lineFromJson(Map<String, dynamic>.from(e)),
      ];
    } catch (e, st) {
      debugPrint('Lines restore failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _linesPrefsKey,
        jsonEncode([for (final l in state) _lineToJson(l)]),
      );
    } catch (e, st) {
      debugPrint('Lines persist failed: $e\n$st');
    }
  }

  void add(LineItem item) {
    state = [...state, item];
    _persist();
  }

  void remove(String id) {
    state = state.where((l) => l.id != id).toList(growable: false);
    _persist();
  }
}

final linesCatalogProvider =
    StateNotifierProvider<LinesNotifier, List<LineItem>>(
  (ref) => LinesNotifier(),
);

class MessagesNotifier extends StateNotifier<List<MessageItem>> {
  MessagesNotifier() : super(const []) {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_messagesPrefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      state = [
        for (final e in decoded)
          if (e is Map) _messageFromJson(Map<String, dynamic>.from(e)),
      ];
    } catch (e, st) {
      debugPrint('Messages restore failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _messagesPrefsKey,
        jsonEncode([for (final m in state) _messageToJson(m)]),
      );
    } catch (e, st) {
      debugPrint('Messages persist failed: $e\n$st');
    }
  }

  void add(MessageItem item) {
    state = [item, ...state];
    _persist();
  }
}

final messagesCatalogProvider =
    StateNotifierProvider<MessagesNotifier, List<MessageItem>>(
  (ref) => MessagesNotifier(),
);

const _planPrefsKey = 'schichtzeit_plan_v3_empty';
const _teamPlansKey = 'schichtzeit_team_plans_v2';
const _teamPlansKeyLegacy = 'schichtzeit_team_plans_v1';

Map<String, dynamic> _slotToJson(ShiftSlot s) => {
      'week': s.week,
      'weekNumber': s.weekNumber,
      'year': s.year,
      'day': s.day,
      'label': s.label,
      'time': s.time,
      'detail': s.detail,
      'line': s.line,
      'machine': s.machine,
      'mine': s.mine,
    };

int _jsonInt(dynamic v, int fallback) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim()) ?? fallback;
  return fallback;
}

ShiftSlot _slotFromJson(Map<String, dynamic> j) {
  final label = j['label'] as String? ?? 'Frei';
  final week = j['week'] as String? ?? 'KW';
  var weekNumber = _jsonInt(j['weekNumber'], 0);
  if (weekNumber <= 0) {
    final m = RegExp(r'(\d+)').firstMatch(week);
    weekNumber = int.tryParse(m?.group(1) ?? '') ?? 1;
  }
  return ShiftSlot(
    week: week,
    weekNumber: weekNumber,
    year: _jsonInt(j['year'], DateTime.now().year),
    day: j['day'] as String? ?? 'Mo',
    label: label,
    time: j['time'] as String? ?? 'Frei',
    detail: j['detail'] as String? ?? '',
    line: j['line'] as String? ?? '',
    machine: j['machine'] as String? ?? '',
    accent: accentForShiftLabel(label),
    mine: j['mine'] as bool? ?? false,
  );
}

List<ShiftSlot> _slotsFromDecoded(dynamic decoded) {
  if (decoded is! List || decoded.isEmpty) return const [];
  return [
    for (final e in decoded)
      if (e is Map) _slotFromJson(Map<String, dynamic>.from(e)),
  ];
}

class PlanCatalogState {
  final List<ShiftSlot> mine;
  /// All saved plans on this device, keyed by email (lowercase).
  final Map<String, List<ShiftSlot>> byEmail;
  final String? ownerEmail;

  const PlanCatalogState({
    required this.mine,
    this.byEmail = const {},
    this.ownerEmail,
  });

  factory PlanCatalogState.empty() => PlanCatalogState(
        mine: List.unmodifiable(buildEmptyCalendarsForPlanYears()),
      );
}

/// One person working a given day/week.
class ShiftCrewMember {
  final String email;
  final String name;
  final String label;
  final String detail;
  final String time;
  final String day;
  final String line;
  final String machine;

  const ShiftCrewMember({
    required this.email,
    required this.name,
    required this.label,
    required this.detail,
    required this.time,
    required this.day,
    this.line = '',
    this.machine = '',
  });

  String get shortLine {
    final nr = detail.trim().isNotEmpty ? detail.trim() : label;
    final when = time.trim().isNotEmpty && time != 'Frei' && time != 'Urlaub'
        ? ' · $time'
        : '';
    final linie = line.trim().isNotEmpty ? ' · ${line.trim()}' : '';
    final maschine =
        machine.trim().isNotEmpty ? ' · ${machine.trim()}' : '';
    return '$name · $nr · $label$when$linie$maschine';
  }

  String get nameAndShift {
    final nr = detail.trim().isNotEmpty ? detail.trim() : label;
    final linie = line.trim().isNotEmpty ? ' · ${line.trim()}' : '';
    final maschine =
        machine.trim().isNotEmpty ? ' · ${machine.trim()}' : '';
    return '$name ($nr$linie$maschine)';
  }
}

List<ShiftCrewMember> crewForWeek({
  required Map<String, List<ShiftSlot>> byEmail,
  required Map<String, String> namesByEmail,
  required int year,
  required int weekNumber,
}) {
  const dayOrder = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
  final out = <ShiftCrewMember>[];
  for (final entry in byEmail.entries) {
    final email = entry.key;
    if (isPendingInviteEmail(email)) continue;
    final name = (namesByEmail[email] ?? '').trim().isEmpty
        ? email.split('@').first
        : namesByEmail[email]!.trim();
    for (final s in entry.value) {
      if (s.year != year || s.weekNumber != weekNumber) continue;
      if (s.label == 'Frei') continue;
      out.add(
        ShiftCrewMember(
          email: email,
          name: name,
          label: s.label,
          detail: s.detail,
          time: s.time,
          day: s.day.split(' ').first,
          line: s.line,
          machine: s.machine,
        ),
      );
    }
  }
  out.sort((a, b) {
    final da = dayOrder.indexOf(a.day);
    final db = dayOrder.indexOf(b.day);
    final c1 = (da < 0 ? 99 : da).compareTo(db < 0 ? 99 : db);
    if (c1 != 0) return c1;
    final c2 = a.label.compareTo(b.label);
    if (c2 != 0) return c2;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return out;
}

class PlanNotifier extends StateNotifier<PlanCatalogState> {
  PlanNotifier(this._ref) : super(PlanCatalogState.empty()) {
    _ownerEmail =
        _ref.read(accessProvider).account?.email.toLowerCase();
    _restore();
    _ref.listen<AccessState>(accessProvider, (prev, next) {
      final email = next.account?.email.toLowerCase();
      if (email == _ownerEmail) return;
      _ownerEmail = email;
      _applyOwnerFromTeam();
    });
  }

  final Ref _ref;
  String? _ownerEmail;

  String get _ownerKey =>
      (_ownerEmail == null || _ownerEmail!.isEmpty) ? '__local__' : _ownerEmail!;

  void _applyOwnerFromTeam() {
    final team = {...state.byEmail};
    final mine = List<ShiftSlot>.from(
      team[_ownerKey] ?? buildEmptyCalendarsForPlanYears(),
    );
    final years = {for (final s in mine) s.year};
    for (final y in kPlanYears) {
      if (!years.contains(y)) {
        mine.addAll(buildEmptyShiftWeeks(y));
      }
    }
    team[_ownerKey] = List.unmodifiable(mine);
    state = PlanCatalogState(
      mine: List.unmodifiable(mine),
      byEmail: Map.unmodifiable(team),
      ownerEmail: _ownerEmail,
    );
    _persist();
    ensureEmptyYears();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final team = <String, List<ShiftSlot>>{};

      var teamRaw = prefs.getString(_teamPlansKey);
      teamRaw ??= prefs.getString(_teamPlansKeyLegacy);
      if (teamRaw != null && teamRaw.isNotEmpty) {
        final decoded = jsonDecode(teamRaw);
        if (decoded is Map) {
          for (final e in decoded.entries) {
            final slots = _slotsFromDecoded(e.value);
            if (slots.isNotEmpty) {
              team[e.key.toString().toLowerCase()] = slots;
            }
          }
        }
      }

      // Migrate legacy single plan into current owner once.
      final legacy = prefs.getString(_planPrefsKey);
      if (legacy != null && legacy.isNotEmpty) {
        final slots = _slotsFromDecoded(jsonDecode(legacy));
        if (slots.isNotEmpty && !team.containsKey(_ownerKey)) {
          team[_ownerKey] = slots;
        }
      }

      if (team.isEmpty) {
        team[_ownerKey] = buildEmptyCalendarsForPlanYears();
      } else if (!team.containsKey(_ownerKey)) {
        team[_ownerKey] = buildEmptyCalendarsForPlanYears();
      }

      // Drop KW 1–48 of 2026 (and any pre-start weeks) before UI sees them.
      for (final key in team.keys.toList()) {
        team[key] = _sanitizePlanSlots(team[key]!);
      }

      state = PlanCatalogState(
        mine: List.unmodifiable(team[_ownerKey]!),
        byEmail: Map.unmodifiable({
          for (final e in team.entries)
            e.key: List<ShiftSlot>.unmodifiable(e.value),
        }),
        ownerEmail: _ownerEmail,
      );
      // Drop dirty legacy blob so it cannot reintroduce early weeks.
      await prefs.remove(_teamPlansKeyLegacy);
    } catch (e, st) {
      debugPrint('Plan restore failed: $e\n$st');
    } finally {
      ensureEmptyYears();
      await _persist();
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final team = {
        for (final e in state.byEmail.entries)
          e.key: [for (final s in e.value) _slotToJson(s)],
      };
      // Keep owner slot current.
      team[_ownerKey] = [for (final s in state.mine) _slotToJson(s)];
      await prefs.setString(_teamPlansKey, jsonEncode(team));
      // Keep legacy key in sync for older builds / same device.
      await prefs.setString(
        _planPrefsKey,
        jsonEncode([for (final s in state.mine) _slotToJson(s)]),
      );
    } catch (e, st) {
      debugPrint('Plan persist failed: $e\n$st');
    }
  }

  void _commitMine(List<ShiftSlot> mine) {
    final team = Map<String, List<ShiftSlot>>.from(state.byEmail);
    team[_ownerKey] = List.unmodifiable(mine);
    state = PlanCatalogState(
      mine: List.unmodifiable(mine),
      byEmail: Map.unmodifiable(team),
      ownerEmail: _ownerEmail,
    );
    _persist();
  }

  void _commitTeam(Map<String, List<ShiftSlot>> team) {
    final mine = List<ShiftSlot>.from(
      team[_ownerKey] ?? state.mine,
    );
    state = PlanCatalogState(
      mine: List.unmodifiable(mine),
      byEmail: Map.unmodifiable({
        for (final e in team.entries) e.key: List<ShiftSlot>.unmodifiable(e.value),
      }),
      ownerEmail: _ownerEmail,
    );
    _persist();
  }

  void replace(List<ShiftSlot> next) => _commitMine(next);

  void fillAllWeeks({
    int? year,
    String earlyTime = '06:00–14:00',
    String lateTime = '14:00–22:00',
    String nightTime = '20:00–06:00',
  }) {
    final y = year ?? DateTime.now().year;
    final filled = buildAllShiftWeeks(
      year: y,
      earlyTime: earlyTime,
      lateTime: lateTime,
      nightTime: nightTime,
    );
    _commitMine([
      for (final s in state.mine)
        if (s.year != y) s,
      ...filled,
    ]);
  }

  void clearYear(int year) {
    _commitMine([
      for (final s in state.mine)
        if (s.year != year) s,
      ...buildEmptyShiftWeeks(year),
    ]);
  }

  void ensureEmptyYears() {
    _purgeEarlyWeeks2026();
    final years = {for (final s in state.mine) s.year};
    var next = [...state.mine];
    var changed = false;
    for (final y in kPlanYears) {
      if (!years.contains(y)) {
        next = [...next, ...buildEmptyShiftWeeks(y)];
        changed = true;
      }
    }
    for (final y in kPlanYears) {
      final count = next.where((s) => s.year == y).length;
      if (count == 0) {
        next = [...next, ...buildEmptyShiftWeeks(y)];
        changed = true;
      }
    }
    // Strip any leftover early weeks for every year by start week.
    final stripped = [
      for (final s in next)
        if (s.weekNumber >= planStartWeek(s.year)) s,
    ];
    if (stripped.length != next.length) {
      next = stripped;
      changed = true;
    }
    if (changed) _commitMine(next);
  }

  /// Drop weeks before [planStartWeek] (2026: delete KW 1–48).
  List<ShiftSlot> _sanitizePlanSlots(List<ShiftSlot> list) {
    final kept = [
      for (final s in list)
        if (s.weekNumber >= planStartWeek(s.year)) s,
    ];
    final years = {for (final s in kept) s.year};
    final out = [...kept];
    for (final y in kPlanYears) {
      if (!years.contains(y)) {
        out.addAll(buildEmptyShiftWeeks(y));
      }
    }
    // If 2026 exists but lost its tail somehow, rebuild it.
    if (!out.any((s) => s.year == 2026 && s.weekNumber >= 49) &&
        (list.any((s) => s.year == 2026) || years.contains(2026))) {
      return [
        for (final s in out) if (s.year != 2026) s,
        ...buildEmptyShiftWeeks(2026),
      ];
    }
    return out;
  }

  /// Hard-delete KW 1–48 of 2026 everywhere and rebuild from KW 49.
  void _purgeEarlyWeeks2026() {
    final mineFinal = _sanitizePlanSlots(state.mine);
    final team = <String, List<ShiftSlot>>{
      for (final e in state.byEmail.entries)
        e.key: _sanitizePlanSlots(e.value),
    };
    team[_ownerKey] = List<ShiftSlot>.from(mineFinal);

    final sameMine = mineFinal.length == state.mine.length &&
        !state.mine.any((s) => s.weekNumber < planStartWeek(s.year));
    var sameTeam = true;
    for (final e in state.byEmail.entries) {
      final next = team[e.key]!;
      if (next.length != e.value.length ||
          e.value.any((s) => s.weekNumber < planStartWeek(s.year))) {
        sameTeam = false;
        break;
      }
    }
    if (sameMine && sameTeam) return;

    state = PlanCatalogState(
      mine: List.unmodifiable(mineFinal),
      byEmail: Map.unmodifiable({
        for (final e in team.entries)
          e.key: List<ShiftSlot>.unmodifiable(e.value),
      }),
      ownerEmail: _ownerEmail,
    );
    _persist();
  }

  List<ShiftSlot> _withYear(List<ShiftSlot> current, int year) {
    final start = planStartWeek(year);
    final existing = [
      for (final s in current)
        if (s.year == year && s.weekNumber >= start) s,
    ];
    if (existing.isNotEmpty) {
      return [
        for (final s in current)
          if (s.year != year || s.weekNumber >= start) s,
      ];
    }
    return [
      for (final s in current) if (s.year != year) s,
      ...buildEmptyShiftWeeks(year),
    ];
  }

  List<ShiftSlot> _setDayOnList({
    required List<ShiftSlot> current,
    required int weekNumber,
    required int year,
    required String dayKey,
    required String label,
    required String earlyTime,
    required String lateTime,
    required String nightTime,
    String? time,
    String? detail,
    String? line,
    String? machine,
  }) {
    final resolvedTime = time ??
        timeForShiftLabel(
          label,
          earlyTime: earlyTime,
          lateTime: lateTime,
          nightTime: nightTime,
        );
    final resolvedDetail = detail ?? (label == 'Frei' ? '' : label);
    final cleared = label == 'Frei' || label == 'Urlaub' || label == 'Krank';
    final resolvedLine = cleared ? '' : (line ?? '');
    final resolvedMachine = cleared ? '' : (machine ?? '');
    final base = _withYear(current, year);
    return [
      for (final s in base)
        if (s.weekNumber == weekNumber &&
            s.year == year &&
            s.day.startsWith(dayKey.split(' ').first))
          s.copyWith(
            label: label,
            time: resolvedTime,
            detail: resolvedDetail,
            line: resolvedLine,
            machine: resolvedMachine,
            accent: accentForShiftLabel(label),
            mine: label != 'Frei',
          )
        else
          s,
    ];
  }

  void setDayLabel({
    required int weekNumber,
    required int year,
    required String dayKey,
    required String label,
    required String earlyTime,
    required String lateTime,
    required String nightTime,
    String? time,
    String? detail,
    String? line,
    String? machine,
  }) {
    _commitMine(
      _setDayOnList(
        current: state.mine,
        weekNumber: weekNumber,
        year: year,
        dayKey: dayKey,
        label: label,
        earlyTime: earlyTime,
        lateTime: lateTime,
        nightTime: nightTime,
        time: time,
        detail: detail,
        line: line,
        machine: machine,
      ),
    );
  }

  void setWeekLabel({
    required int weekNumber,
    required int year,
    required String label,
    required String earlyTime,
    required String lateTime,
    required String nightTime,
    String? time,
    String? detail,
  }) {
    final resolvedTime = time ??
        timeForShiftLabel(
          label,
          earlyTime: earlyTime,
          lateTime: lateTime,
          nightTime: nightTime,
        );
    final resolvedDetail = detail ?? (label == 'Frei' ? '' : label);
    final base = _withYear(state.mine, year);
    _commitMine([
      for (final s in base)
        if (s.weekNumber == weekNumber && s.year == year)
          s.copyWith(
            label: label,
            time: resolvedTime,
            detail: resolvedDetail,
            accent: accentForShiftLabel(label),
            mine: label != 'Frei',
          )
        else
          s,
    ]);
  }

  void cycleDay({
    required ShiftSlot slot,
    required String earlyTime,
    required String lateTime,
    required String nightTime,
  }) {
    final next = nextShiftLabel(slot.label);
    setDayLabel(
      weekNumber: slot.weekNumber,
      year: slot.year,
      dayKey: slot.day,
      label: next,
      earlyTime: earlyTime,
      lateTime: lateTime,
      nightTime: nightTime,
    );
  }

  void applyChoice({
    required ShiftSlot slot,
    required String label,
    required String time,
    required String detail,
    String line = '',
    String machine = '',
    List<String>? forEmails,
  }) {
    final emails = [
      for (final e in (forEmails ?? const <String>[]))
        if (e.trim().isNotEmpty) e.trim().toLowerCase(),
    ];
    if (emails.isEmpty) {
      setDayLabel(
        weekNumber: slot.weekNumber,
        year: slot.year,
        dayKey: slot.day,
        label: label,
        earlyTime: time,
        lateTime: time,
        nightTime: time,
        time: time,
        detail: detail,
        line: line,
        machine: machine,
      );
      return;
    }
    final team = {
      for (final e in state.byEmail.entries)
        e.key: List<ShiftSlot>.from(e.value),
    };
    for (final email in emails) {
      final current = team[email] ?? buildEmptyCalendarsForPlanYears();
      team[email] = _setDayOnList(
        current: current,
        weekNumber: slot.weekNumber,
        year: slot.year,
        dayKey: slot.day,
        label: label,
        earlyTime: time,
        lateTime: time,
        nightTime: time,
        time: time,
        detail: detail,
        line: line,
        machine: machine,
      );
    }
    _commitTeam(team);
  }

  Set<String> _dayKeys(DateTime from, DateTime to) {
    final dayNames = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    String keyFor(DateTime d) {
      final name = dayNames[d.weekday - 1];
      final dd = d.day.toString().padLeft(2, '0');
      final mm = d.month.toString().padLeft(2, '0');
      return '${d.year}|$name $dd.$mm.';
    }

    final keys = <String>{};
    var cursor = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    while (!cursor.isAfter(end)) {
      keys.add(keyFor(cursor));
      cursor = cursor.add(const Duration(days: 1));
    }
    return keys;
  }

  List<ShiftSlot> _markRangeOnList({
    required List<ShiftSlot> current,
    required Set<String> keys,
    required String label,
  }) {
    final years = {for (final k in keys) int.parse(k.split('|').first)};
    var base = current;
    for (final y in years) {
      base = _withYear(base, y);
    }
    return [
      for (final s in base)
        if (keys.contains('${s.year}|${s.day}'))
          s.copyWith(
            label: label,
            time: label,
            detail: label,
            line: '',
            machine: '',
            accent: accentForShiftLabel(label),
            mine: true,
          )
        else
          s,
    ];
  }

  /// Writes Krank/Urlaub onto the calendar of [email] (not the approver).
  void markLabelRange({
    required DateTime from,
    required DateTime to,
    required String label,
    String? email,
  }) {
    final keys = _dayKeys(from, to);
    final target = (email ?? '').trim().toLowerCase();
    final owner = _ownerKey;
    if (target.isEmpty || target == owner) {
      _commitMine(
        _markRangeOnList(current: state.mine, keys: keys, label: label),
      );
      return;
    }
    final team = {
      for (final e in state.byEmail.entries)
        e.key: List<ShiftSlot>.from(e.value),
    };
    final current = team[target] ?? buildEmptyCalendarsForPlanYears();
    team[target] = _markRangeOnList(current: current, keys: keys, label: label);
    _commitTeam(team);
  }

  void markSickRange({
    required DateTime from,
    required DateTime to,
    String? email,
  }) {
    markLabelRange(from: from, to: to, label: 'Krank', email: email);
  }

  void markVacationRange({
    required DateTime from,
    required DateTime to,
    int? year,
    String? email,
  }) {
    markLabelRange(from: from, to: to, label: 'Urlaub', email: email);
  }
}

final planCatalogProvider =
    StateNotifierProvider<PlanNotifier, PlanCatalogState>(
  (ref) => PlanNotifier(ref),
);

