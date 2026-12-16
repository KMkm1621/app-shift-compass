import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';

class StampEntry {
  final String id;
  final String time;
  final String label;
  final bool isCome;
  /// Calendar day for Nachtrag, e.g. "Mo 30.11.2026".
  final String day;

  const StampEntry({
    required this.time,
    required this.label,
    required this.isCome,
    this.day = '',
    this.id = '',
  });

  String get displayLabel =>
      day.trim().isEmpty ? label : '$day · $label';

  Map<String, dynamic> toJson() => {
        'id': id,
        'time': time,
        'label': label,
        'isCome': isCome,
        'day': day,
      };

  factory StampEntry.fromJson(Map<String, dynamic> json) => StampEntry(
        id: (json['id'] as String?) ?? '',
        time: (json['time'] as String?) ?? '',
        label: (json['label'] as String?) ?? '',
        isCome: json['isCome'] as bool? ?? true,
        day: (json['day'] as String?) ?? '',
      );
}

class TimeClockState {
  final bool running;
  final Duration worked;
  final DateTime? startedAt;
  final List<StampEntry> stamps;
  final String? beginLabel;
  /// Carry-over overtime the user enters manually (bestehende Überstunden).
  final Duration bankedOvertime;
  /// Bumps every second while running so listeners rebuild.
  final int tick;

  const TimeClockState({
    this.running = false,
    this.worked = Duration.zero,
    this.startedAt,
    this.stamps = const [],
    this.beginLabel,
    this.bankedOvertime = Duration.zero,
    this.tick = 0,
  });

  /// Live duration including the open segment while running.
  Duration get elapsed {
    var total = worked;
    final start = startedAt;
    if (running && start != null) {
      total += DateTime.now().difference(start);
    }
    return total;
  }

  String get workedLabel {
    final e = elapsed;
    final h = e.inHours;
    final m = e.inMinutes.remainder(60);
    return '$h:${m.toString().padLeft(2, '0')} h';
  }

  String get digitalClock {
    final total = elapsed.inSeconds;
    final h = (total ~/ 3600).toString().padLeft(2, '0');
    final m = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String get bankedOvertimeLabel {
    final h = bankedOvertime.inHours;
    final m = bankedOvertime.inMinutes.remainder(60);
    return '$h:${m.toString().padLeft(2, '0')} h';
  }

  /// Completed Kommen–Gehen / Nachtrag ranges from the stamp list.
  List<
      ({
        String day,
        String from,
        String to,
        Duration span,
        String comeId,
        String goId,
      })> get loggedRanges {
    final out = <
        ({
          String day,
          String from,
          String to,
          Duration span,
          String comeId,
          String goId,
        })>[];
    StampEntry? open;
    for (final s in stamps) {
      if (s.isCome) {
        open = s;
        continue;
      }
      final start = open;
      open = null;
      if (start == null) continue;
      final fromM = TimeClockNotifier._parseClockMinutes(start.time);
      final toM = TimeClockNotifier._parseClockMinutes(s.time);
      if (fromM == null || toM == null) continue;
      final minutes = toM > fromM ? (toM - fromM) : (1440 - fromM + toM);
      final day = start.day.trim().isNotEmpty
          ? start.day
          : (s.day.trim().isNotEmpty ? s.day : '');
      out.add((
        day: day,
        from: TimeClockNotifier._fmtClock(fromM),
        to: TimeClockNotifier._fmtClock(toM),
        span: Duration(minutes: minutes),
        comeId: start.id,
        goId: s.id,
      ));
    }
    return out;
  }

  Duration get loggedTotal {
    var total = Duration.zero;
    for (final r in loggedRanges) {
      total += r.span;
    }
    return total;
  }

  /// Stamps that are not part of a completed Kommen–Gehen pair (e.g. open Come).
  List<StampEntry> get unpairedStamps {
    final paired = <String>{};
    for (final r in loggedRanges) {
      if (r.comeId.isNotEmpty) paired.add(r.comeId);
      if (r.goId.isNotEmpty) paired.add(r.goId);
    }
    // Fall back: when ids empty, hide stamps that appear in a range by day+time.
    final rangeKeys = <String>{
      for (final r in loggedRanges) ...[
        '${r.day}|${r.from}|come',
        '${r.day}|${r.to}|go',
      ],
    };
    return [
      for (final s in stamps)
        if (s.id.isNotEmpty
            ? !paired.contains(s.id)
            : !rangeKeys.contains(
                '${s.day}|${s.time}|${s.isCome ? 'come' : 'go'}',
              ))
          s,
    ];
  }

  String get loggedTotalLabel {
    final h = loggedTotal.inHours;
    final m = loggedTotal.inMinutes.remainder(60);
    return '$h:${m.toString().padLeft(2, '0')} h';
  }

  static String _fmtHours(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    return '$h:${m.toString().padLeft(2, '0')} h';
  }

  /// Monday 00:00 of the calendar week containing [now].
  static DateTime weekMonday(DateTime now) {
    final day = DateTime(now.year, now.month, now.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  /// Per-day hours for the current week (Mo–So) from completed ranges.
  /// Stamps without a day count as [now]'s calendar day.
  List<({DateTime date, String label, Duration hours})> weekDayBreakdown({
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    final monday = weekMonday(n);
    final days = List<DateTime>.generate(
      7,
      (i) => monday.add(Duration(days: i)),
    );
    final totals = <String, Duration>{
      for (final d in days) '${d.year}-${d.month}-${d.day}': Duration.zero,
    };
    for (final r in loggedRanges) {
      final parsed = TimeClockNotifier._parseDay(r.day) ?? n;
      final key = '${parsed.year}-${parsed.month}-${parsed.day}';
      if (!totals.containsKey(key)) continue;
      totals[key] = totals[key]! + r.span;
    }
    return [
      for (final d in days)
        (
          date: d,
          label: TimeClockNotifier._fmtDay(d),
          hours: totals['${d.year}-${d.month}-${d.day}'] ?? Duration.zero,
        ),
    ];
  }

  Duration weekTotal({DateTime? now}) {
    var total = Duration.zero;
    for (final d in weekDayBreakdown(now: now)) {
      total += d.hours;
    }
    return total;
  }

  String weekTotalLabel({DateTime? now}) => _fmtHours(weekTotal(now: now));

  String weekRangeLabel({DateTime? now}) {
    final n = now ?? DateTime.now();
    final monday = weekMonday(n);
    final sunday = monday.add(const Duration(days: 6));
    final a =
        '${monday.day.toString().padLeft(2, '0')}.${monday.month.toString().padLeft(2, '0')}.';
    final b =
        '${sunday.day.toString().padLeft(2, '0')}.${sunday.month.toString().padLeft(2, '0')}.${sunday.year}';
    return 'Mo $a – So $b';
  }

  TimeClockState copyWith({
    bool? running,
    Duration? worked,
    DateTime? startedAt,
    List<StampEntry>? stamps,
    String? beginLabel,
    Duration? bankedOvertime,
    int? tick,
    bool clearStart = false,
  }) {
    return TimeClockState(
      running: running ?? this.running,
      worked: worked ?? this.worked,
      startedAt: clearStart ? null : (startedAt ?? this.startedAt),
      stamps: stamps ?? this.stamps,
      beginLabel: beginLabel ?? this.beginLabel,
      bankedOvertime: bankedOvertime ?? this.bankedOvertime,
      tick: tick ?? this.tick,
    );
  }

  static int _ms(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.round();
    return int.tryParse('$value') ?? 0;
  }

  Map<String, dynamic> toJson() => {
        'running': running,
        // Canonical live total so reload never falls back to 00:00:00.
        'elapsedMs': elapsed.inMilliseconds,
        'workedMs': worked.inMilliseconds,
        'bankedOvertimeMs': bankedOvertime.inMilliseconds,
        'startedAt': startedAt?.toIso8601String(),
        'savedAt': DateTime.now().toIso8601String(),
        'stamps': [for (final s in stamps) s.toJson()],
        'beginLabel': beginLabel,
      };

  factory TimeClockState.fromJson(Map<String, dynamic> json) {
    final stampsRaw = json['stamps'];
    final stamps = <StampEntry>[];
    if (stampsRaw is List) {
      for (final e in stampsRaw) {
        if (e is Map) {
          stamps.add(StampEntry.fromJson(Map<String, dynamic>.from(e)));
        }
      }
    }
    final running = json['running'] as bool? ?? false;
    final elapsedMs = _ms(json['elapsedMs'] ?? json['workedMs']);
    final banked = Duration(milliseconds: _ms(json['bankedOvertimeMs']));
    final beginLabel = json['beginLabel'] as String?;
    if (running) {
      // Fold saved total into worked and continue counting from now.
      return TimeClockState(
        running: true,
        worked: Duration(milliseconds: elapsedMs),
        startedAt: DateTime.now(),
        stamps: stamps,
        beginLabel: beginLabel,
        bankedOvertime: banked,
      );
    }
    return TimeClockState(
      running: false,
      worked: Duration(milliseconds: elapsedMs),
      stamps: stamps,
      beginLabel: beginLabel,
      bankedOvertime: banked,
    );
  }
}

String _clockNow() {
  final n = DateTime.now();
  return '${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
}

String _newStampId() =>
    's-${DateTime.now().microsecondsSinceEpoch}';

class TimeClockNotifier extends StateNotifier<TimeClockState> {
  TimeClockNotifier() : super(const TimeClockState()) {
    _restore();
  }

  static const _prefsKey = 'schichtzeit_timeclock_v1';

  Timer? _tick;

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_prefsKey);
      final live = state;
      final liveTouched = live.stamps.isNotEmpty ||
          live.running ||
          live.worked > Duration.zero;
      if (raw == null || raw.isEmpty) {
        if (liveTouched) await _persist();
        await _ensureMondayNachtrag();
        await _ensureSundayNachtrag();
        return;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        await _ensureMondayNachtrag();
        await _ensureSundayNachtrag();
        return;
      }
      if (liveTouched) {
        await _persist();
        if (live.running) _startTick();
        await _ensureMondayNachtrag();
        await _ensureSundayNachtrag();
        return;
      }
      final restored =
          TimeClockState.fromJson(Map<String, dynamic>.from(decoded));
      state = restored;
      if (restored.running) {
        _startTick();
      }
      await _ensureMondayNachtrag();
      await _ensureSundayNachtrag();
    } catch (e, st) {
      debugPrint('TimeClock restore failed: $e\n$st');
      await _ensureSundayNachtrag();
    }
  }

  static const _mondayNachtragFlag = 'schichtzeit_nachtrag_2026_11_30_v1';
  static const _sundayNachtragFlag = 'schichtzeit_nachtrag_2026_12_06_v4';

  bool _isSundayDec6(StampEntry s) =>
      s.day.contains('06.12.2026') || s.day.contains('6.12.2026');

  bool _hasSundayEveningDec6() => state.stamps.any(
        (s) => _isSundayDec6(s) && s.time == '18:00' && s.isCome,
      );

  bool _hasSundayDayShiftDec6() => state.stamps.any(
        (s) =>
            _isSundayDec6(s) &&
            s.isCome &&
            (s.time == '11:00' || s.time == '17:00'),
      );

  /// Mo 30.11.2026 11:00–17:00 einmal anlegen (Löschen bleibt erhalten).
  Future<void> _ensureMondayNachtrag() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_mondayNachtragFlag) == true) return;
      final already = state.stamps.any(
        (s) =>
            s.day.contains('30.11.2026') &&
            s.time == '11:00' &&
            s.isCome,
      );
      if (!already) {
        addManualRange('11:00', '17:00', dayRaw: '30.11.2026');
      }
      await prefs.setBool(_mondayNachtragFlag, true);
    } catch (e, st) {
      debugPrint('Monday nachtrag seed failed: $e\n$st');
    }
  }

  /// So 6.12.2026: nur Abend 18–00 (105 %). Falschen Tag 11–17 entfernen.
  Future<void> _ensureSundayNachtrag() async {
    try {
      if (_hasSundayDayShiftDec6()) {
        removeRange(
          day: '06.12.2026',
          from: '11:00',
          to: '17:00',
          span: const Duration(hours: 6),
        );
      }
      if (!_hasSundayEveningDec6()) {
        addManualRange('18:00', '00:00', dayRaw: '06.12.2026');
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_sundayNachtragFlag, true);
    } catch (e, st) {
      debugPrint('Sunday nachtrag seed failed: $e\n$st');
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Always store the live elapsed total (includes open segment).
      await prefs.setString(_prefsKey, jsonEncode(state.toJson()));
    } catch (e, st) {
      debugPrint('TimeClock persist failed: $e\n$st');
    }
  }

  void _commit(TimeClockState next) {
    state = next;
    // ignore: discarded_futures
    _persist();
  }

  /// Fold open segment into [worked] so the base never drops to zero on save.
  void _foldOpenSegment() {
    if (!state.running) return;
    final started = state.startedAt;
    if (started == null) return;
    final now = DateTime.now();
    state = state.copyWith(
      worked: state.worked + now.difference(started),
      startedAt: now,
    );
  }

  void _startTick() {
    _tick?.cancel();
    void pulse() {
      if (!state.running) {
        _stopTick();
        return;
      }
      final nextTick = state.tick + 1;
      state = state.copyWith(tick: nextTick);
      // Persist every 5s so a reload continues from the last saved second.
      if (nextTick % 5 == 0) {
        _foldOpenSegment();
        // ignore: discarded_futures
        _persist();
      }
    }

    pulse();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => pulse());
  }

  void _stopTick() {
    _tick?.cancel();
    _tick = null;
  }

  @override
  void dispose() {
    if (state.running) {
      _foldOpenSegment();
      // ignore: discarded_futures
      _persist();
    }
    _stopTick();
    super.dispose();
  }

  void start() {
    final time = _clockNow();
    // Keep prior worked time — resume counting from it, never restart at zero.
    _commit(
      state.copyWith(
        running: true,
        startedAt: DateTime.now(),
        beginLabel: state.beginLabel ?? time,
        stamps: [
          ...state.stamps,
          StampEntry(
            id: _newStampId(),
            time: time,
            label: 'Kommen',
            isCome: true,
            day: _fmtDay(DateTime.now()),
          ),
        ],
      ),
    );
    _startTick();
  }

  void stop() {
    _stopTick();
    var worked = state.worked;
    final started = state.startedAt;
    if (started != null) {
      worked += DateTime.now().difference(started);
    }
    final time = _clockNow();
    _commit(
      TimeClockState(
        running: false,
        worked: worked,
        stamps: [
          ...state.stamps,
          StampEntry(
            id: _newStampId(),
            time: time,
            label: 'Gehen',
            isCome: false,
            day: _fmtDay(DateTime.now()),
          ),
        ],
        beginLabel: state.beginLabel,
        bankedOvertime: state.bankedOvertime,
        tick: state.tick + 1,
      ),
    );
  }

  void toggle() {
    if (state.running) {
      stop();
    } else {
      start();
    }
  }

  /// Delete stamp history and rebuild today's clock from what remains.
  void clearStamps() {
    final running = state.running;
    final worked = _workedTodayFromStamps(const []);
    _commit(
      TimeClockState(
        running: running,
        worked: worked,
        startedAt: running ? (state.startedAt ?? DateTime.now()) : null,
        stamps: const [],
        beginLabel: running ? state.beginLabel : null,
        bankedOvertime: state.bankedOvertime,
        tick: state.tick + 1,
      ),
    );
  }

  /// Delete one stamp by id (or matching time/label/day if id empty).
  void removeStamp({
    required String id,
    String time = '',
    String label = '',
    String day = '',
  }) {
    final next = <StampEntry>[
      for (final s in state.stamps)
        if (!_stampMatches(s, id: id, time: time, label: label, day: day)) s,
    ];
    if (next.length == state.stamps.length) return;
    final worked = _workedTodayFromStamps(next);
    _commit(
      state.copyWith(
        stamps: next,
        worked: worked,
        tick: state.tick + 1,
      ),
    );
  }

  /// Delete a completed Von–Bis pair (Kommen + Gehen) and rebuild today's hours.
  void removeRange({
    required String day,
    required String from,
    required String to,
    required Duration span,
  }) {
    var removeCome = true;
    var removeGo = true;
    final next = <StampEntry>[];
    for (final s in state.stamps) {
      if (removeCome &&
          s.isCome &&
          s.time == from &&
          (day.isEmpty || s.day == day || s.day.contains(day))) {
        removeCome = false;
        continue;
      }
      if (removeGo &&
          !s.isCome &&
          s.time == to &&
          (day.isEmpty || s.day == day || s.day.contains(day))) {
        removeGo = false;
        continue;
      }
      next.add(s);
    }
    final worked = _workedTodayFromStamps(next);
    _commit(
      state.copyWith(
        stamps: next,
        worked: worked,
        tick: state.tick + 1,
      ),
    );
  }

  static bool _stampMatches(
    StampEntry s, {
    required String id,
    required String time,
    required String label,
    required String day,
  }) {
    if (id.isNotEmpty && s.id == id) return true;
    if (id.isNotEmpty) return false;
    return s.time == time &&
        s.label == label &&
        (day.isEmpty || s.day == day);
  }

  /// Reset clock to 00:00:00 — stamps and banked overtime stay.
  void reset() {
    _stopTick();
    _commit(
      TimeClockState(
        running: false,
        worked: Duration.zero,
        stamps: state.stamps,
        beginLabel: state.beginLabel,
        bankedOvertime: state.bankedOvertime,
        tick: state.tick + 1,
      ),
    );
  }

  static int? _parseClockMinutes(String raw) {
    final parts = raw.trim().replaceAll('.', ':').split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    if (h < 0 || h > 23 || m < 0 || m > 59) return null;
    return h * 60 + m;
  }

  static String _fmtClock(int minutes) {
    final h = (minutes ~/ 60) % 24;
    final m = minutes % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  static const _weekdayShort = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  /// Public parse for report / PDF helpers.
  static DateTime? parseDayPublic(String raw) => _parseDay(raw);

  static DateTime? _parseDay(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return null;
    final cleaned = text
        .toLowerCase()
        .replaceAll(RegExp(r'^(mo|di|mi|do|fr|sa|so)\s*'), '')
        .trim();
    final parts = cleaned.split(RegExp(r'[./-]'));
    if (parts.length < 2) return null;
    final d = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    var y = parts.length >= 3 ? int.tryParse(parts[2]) : DateTime.now().year;
    if (d == null || m == null || y == null) return null;
    if (y < 100) y += 2000;
    if (d < 1 || d > 31 || m < 1 || m > 12) return null;
    return DateTime(y, m, d);
  }

  static String _fmtDay(DateTime day) {
    final wd = _weekdayShort[(day.weekday - 1) % 7];
    final dd = day.day.toString().padLeft(2, '0');
    final mm = day.month.toString().padLeft(2, '0');
    return '$wd $dd.$mm.${day.year}';
  }

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Today's completed ranges from [stamps] only.
  /// Open live time stays in [startedAt] so [elapsed] does not double-count.
  static Duration _workedTodayFromStamps(List<StampEntry> stamps) {
    final today = DateTime.now();
    final ranges = TimeClockState(stamps: stamps).loggedRanges;
    var worked = Duration.zero;
    for (final r in ranges) {
      final day = _parseDay(r.day) ?? today;
      if (_isSameDay(day, today)) {
        worked += r.span;
      }
    }
    return worked;
  }

  /// Re-enter deleted shift time with Von/Bis — optional calendar day.
  String? addManualRange(
    String fromRaw,
    String toRaw, {
    String? dayRaw,
  }) {
    final fromM = _parseClockMinutes(fromRaw);
    final toM = _parseClockMinutes(toRaw);
    if (fromM == null || toM == null) {
      return 'Bitte Von und Bis als Uhrzeit (z. B. 06:00) eintragen.';
    }
    final minutes = toM > fromM ? (toM - fromM) : (1440 - fromM + toM);
    if (minutes <= 0) {
      return 'Der Zeitraum muss länger als 0 Minuten sein.';
    }
    final day = _parseDay(dayRaw ?? '') ?? DateTime.now();
    final dayLabel = _fmtDay(day);
    final fromLabel = _fmtClock(fromM);
    final toLabel = _fmtClock(toM);
    final today = DateTime.now();
    var worked = state.worked;
    if (state.running) {
      final started = state.startedAt;
      if (started != null) {
        worked += DateTime.now().difference(started);
      }
    }
    // Only today's Nachtrag counts on the live clock.
    if (_isSameDay(day, today)) {
      worked += Duration(minutes: minutes);
    }
    _commit(
      state.copyWith(
        running: state.running,
        worked: worked,
        startedAt: state.running ? DateTime.now() : state.startedAt,
        clearStart: !state.running,
        beginLabel: state.beginLabel ?? fromLabel,
        stamps: [
          ...state.stamps,
          StampEntry(
            id: _newStampId(),
            time: fromLabel,
            label: 'Nachtrag Kommen',
            isCome: true,
            day: dayLabel,
          ),
          StampEntry(
            id: _newStampId(),
            time: toLabel,
            label: 'Nachtrag Gehen',
            isCome: false,
            day: dayLabel,
          ),
        ],
        tick: state.tick + 1,
      ),
    );
    return null;
  }

  /// Set bestehende Überstunden as Std:Min (e.g. 2:30). Empty → 0.
  String? setBankedOvertime(String raw) {
    final text = raw.trim();
    if (text.isEmpty || text == '0' || text == '0:00') {
      _commit(state.copyWith(bankedOvertime: Duration.zero, tick: state.tick + 1));
      return null;
    }
    final normalized = text.replaceAll(',', '.').replaceAll('.', ':');
    final parts = normalized.split(':');
    int? hours;
    int mins = 0;
    if (parts.length == 1) {
      hours = int.tryParse(parts[0]);
    } else if (parts.length == 2) {
      hours = int.tryParse(parts[0]);
      mins = int.tryParse(parts[1]) ?? -1;
    }
    if (hours == null || hours < 0 || mins < 0 || mins > 59) {
      return 'Bitte Überstunden als Std:Min eintragen (z. B. 2:30).';
    }
    _commit(
      state.copyWith(
        bankedOvertime: Duration(hours: hours, minutes: mins),
        tick: state.tick + 1,
      ),
    );
    return null;
  }
}

final timeClockProvider =
    StateNotifierProvider<TimeClockNotifier, TimeClockState>(
  (ref) => TimeClockNotifier(),
);

final selectedSegmentProvider = StateProvider<String>((ref) => 'Heute');

class ShiftColorTheme {
  final Color early;
  final Color late;
  final Color night;
  final int presetIndex;

  const ShiftColorTheme({
    required this.early,
    required this.late,
    required this.night,
    this.presetIndex = 0,
  });

  Color forLabel(String label) {
    switch (label) {
      case 'Früh':
        return early;
      case 'Spät':
        return late;
      case 'Nacht':
        return night;
      case 'Urlaub':
        return const Color(0xFF61DB69);
      case 'Krank':
        return const Color(0xFFDE4350);
      case 'Frei':
        return const Color(0xFF98A7BC);
      default:
        return const Color(0xFF98A7BC);
    }
  }
}

const _shiftPresets = <ShiftColorTheme>[
  ShiftColorTheme(
    early: AppColors.early,
    late: AppColors.late,
    night: AppColors.night,
  ),
  ShiftColorTheme(
    early: Color(0xFF4ADE80),
    late: Color(0xFF38BDF8),
    night: Color(0xFFC084FC),
    presetIndex: 1,
  ),
  ShiftColorTheme(
    early: Color(0xFFFBBF24),
    late: Color(0xFFFB7185),
    night: Color(0xFF818CF8),
    presetIndex: 2,
  ),
];

class ShiftColorNotifier extends StateNotifier<ShiftColorTheme> {
  ShiftColorNotifier() : super(_shiftPresets.first);

  void cycle() {
    final next = (state.presetIndex + 1) % _shiftPresets.length;
    state = _shiftPresets[next];
  }

  void setPreset(int index) {
    state = _shiftPresets[index % _shiftPresets.length];
  }
}

final shiftColorsProvider =
    StateNotifierProvider<ShiftColorNotifier, ShiftColorTheme>(
  (ref) => ShiftColorNotifier(),
);
