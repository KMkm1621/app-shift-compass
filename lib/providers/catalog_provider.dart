import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/schicht_models.dart';
import 'access_provider.dart';
import '../theme/app_colors.dart';

class MachinesNotifier extends StateNotifier<List<MachineItem>> {
  MachinesNotifier() : super(const []);

  void add(MachineItem item) => state = [...state, item];

  void remove(String id) =>
      state = state.where((m) => m.id != id).toList(growable: false);
}

final machinesCatalogProvider =
    StateNotifierProvider<MachinesNotifier, List<MachineItem>>(
  (ref) => MachinesNotifier(),
);

class FaultsNotifier extends StateNotifier<List<FaultItem>> {
  FaultsNotifier() : super(const []);

  void add(FaultItem item) => state = [item, ...state];

  void remove(String id) =>
      state = state.where((f) => f.id != id).toList(growable: false);
}

final faultsCatalogProvider =
    StateNotifierProvider<FaultsNotifier, List<FaultItem>>(
  (ref) => FaultsNotifier(),
);

class LinesNotifier extends StateNotifier<List<LineItem>> {
  LinesNotifier() : super(const []);

  void add(LineItem item) => state = [...state, item];

  void remove(String id) =>
      state = state.where((l) => l.id != id).toList(growable: false);
}

final linesCatalogProvider =
    StateNotifierProvider<LinesNotifier, List<LineItem>>(
  (ref) => LinesNotifier(),
);

class MessagesNotifier extends StateNotifier<List<MessageItem>> {
  MessagesNotifier() : super(const []);

  void add(MessageItem item) => state = [item, ...state];
}

final messagesCatalogProvider =
    StateNotifierProvider<MessagesNotifier, List<MessageItem>>(
  (ref) => MessagesNotifier(),
);

const _planPrefsKey = 'schichtzeit_plan_v3_empty';
const _teamPlansKey = 'schichtzeit_team_plans_v1';

Map<String, dynamic> _slotToJson(ShiftSlot s) => {
      'week': s.week,
      'weekNumber': s.weekNumber,
      'year': s.year,
      'day': s.day,
      'label': s.label,
      'time': s.time,
      'detail': s.detail,
      'mine': s.mine,
    };

ShiftSlot _slotFromJson(Map<String, dynamic> j) {
  final label = j['label'] as String? ?? 'Frei';
  return ShiftSlot(
    week: j['week'] as String? ?? 'KW',
    weekNumber: j['weekNumber'] as int? ?? 1,
    year: j['year'] as int? ?? DateTime.now().year,
    day: j['day'] as String? ?? 'Mo',
    label: label,
    time: j['time'] as String? ?? 'Frei',
    detail: j['detail'] as String? ?? '',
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

  const ShiftCrewMember({
    required this.email,
    required this.name,
    required this.label,
    required this.detail,
    required this.time,
    required this.day,
  });

  String get shortLine {
    final nr = detail.trim().isNotEmpty ? detail.trim() : label;
    return '$name · $nr';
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
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final team = <String, List<ShiftSlot>>{};

      final teamRaw = prefs.getString(_teamPlansKey);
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

      state = PlanCatalogState(
        mine: List.unmodifiable(team[_ownerKey]!),
        byEmail: Map.unmodifiable(team),
        ownerEmail: _ownerEmail,
      );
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
    if (changed) _commitMine(next);
  }

  List<ShiftSlot> _withYear(List<ShiftSlot> current, int year) {
    if (current.any((s) => s.year == year)) return current;
    return [...current, ...buildEmptyShiftWeeks(year)];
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
  }) {
    final resolvedTime = time ??
        timeForShiftLabel(
          label,
          earlyTime: earlyTime,
          lateTime: lateTime,
          nightTime: nightTime,
        );
    final resolvedDetail = detail ?? (label == 'Frei' ? '' : label);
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
      );
    }
    _commitTeam(team);
  }

  void markVacationRange({
    required DateTime from,
    required DateTime to,
    int? year,
  }) {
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

    _commitMine([
      for (final s in state.mine)
        if (keys.contains('${s.year}|${s.day}'))
          s.copyWith(
            label: 'Urlaub',
            time: 'Urlaub',
            detail: 'Urlaub',
            accent: accentForShiftLabel('Urlaub'),
            mine: true,
          )
        else
          s,
    ]);
  }
}

final planCatalogProvider =
    StateNotifierProvider<PlanNotifier, PlanCatalogState>(
  (ref) => PlanNotifier(ref),
);

