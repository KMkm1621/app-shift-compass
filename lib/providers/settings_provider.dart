import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bundesweite deutsche Feiertage (feste + bewegliche) für Zuschläge.
const kGermanPublicHolidays = <String>[
  // 2026
  '01.01.2026 Neujahr',
  '03.04.2026 Karfreitag',
  '06.04.2026 Ostermontag',
  '01.05.2026 Tag der Arbeit',
  '14.05.2026 Christi Himmelfahrt',
  '25.05.2026 Pfingstmontag',
  '03.10.2026 Tag der Deutschen Einheit',
  '25.12.2026 1. Weihnachtsfeiertag',
  '26.12.2026 2. Weihnachtsfeiertag',
  // 2027
  '01.01.2027 Neujahr',
  '26.03.2027 Karfreitag',
  '29.03.2027 Ostermontag',
  '01.05.2027 Tag der Arbeit',
  '06.05.2027 Christi Himmelfahrt',
  '17.05.2027 Pfingstmontag',
  '03.10.2027 Tag der Deutschen Einheit',
  '25.12.2027 1. Weihnachtsfeiertag',
  '26.12.2027 2. Weihnachtsfeiertag',
];

bool isHolidayDate(DateTime now, List<String> holidays) {
  final key =
      '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}';
  for (final h in holidays) {
    if (h.startsWith(key)) return true;
  }
  return false;
}

/// Geschätzter Lohnsteuer-Abzug auf steuerpflichtige Überstundenzuschläge.
const kOvertimeTaxEstimatePercent = 35.0;

class SurchargeRule {
  final String id;
  final double percent;
  final Set<int> days; // 0=So … 6=Sa
  final String from;
  final String to;
  final double taxDeduction;
  final List<String> holidays;

  const SurchargeRule({
    required this.id,
    required this.percent,
    required this.days,
    required this.from,
    required this.to,
    this.taxDeduction = 0,
    this.holidays = const [],
  });

  SurchargeRule copyWith({
    double? percent,
    Set<int>? days,
    String? from,
    String? to,
    double? taxDeduction,
    List<String>? holidays,
  }) {
    return SurchargeRule(
      id: id,
      percent: percent ?? this.percent,
      days: days ?? this.days,
      from: from ?? this.from,
      to: to ?? this.to,
      taxDeduction: taxDeduction ?? this.taxDeduction,
      holidays: holidays ?? this.holidays,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'percent': percent,
        'days': days.toList(),
        'from': from,
        'to': to,
        'taxDeduction': taxDeduction,
        'holidays': holidays,
      };

  factory SurchargeRule.fromJson(Map<String, dynamic> j) {
    final daysRaw = j['days'] as List? ?? const [];
    return SurchargeRule(
      id: j['id'] as String? ?? 'r-0',
      percent: (j['percent'] as num?)?.toDouble() ?? 0,
      days: {for (final d in daysRaw) (d as num).toInt()},
      from: j['from'] as String? ?? '00:00',
      to: j['to'] as String? ?? '00:00',
      taxDeduction: (j['taxDeduction'] as num?)?.toDouble() ?? 0,
      holidays: [
        for (final h in (j['holidays'] as List? ?? const [])) h.toString(),
      ],
    );
  }
}

/// Betriebszuschläge laut Vertrag (§ 2 Samstag/Sonntag/Feiertag/Nacht).
/// Höchster Satz gilt (kein Kumulieren). Steuerabzug = Schätzung auf den
/// Anteil über der steuerfreien Grenze (§ 3b EStG); Samstag voll schätzpflichtig.
const kStatutorySurchargeRules = <SurchargeRule>[
  // Nacht 00–06: 40 % (18–24 läuft über nightPercent 25 %)
  SurchargeRule(
    id: 'r-nacht-frueh',
    percent: 40,
    days: {0, 1, 2, 3, 4, 5, 6},
    from: '00:00',
    to: '06:00',
    taxDeduction: 13.1, // über 25 % steuerfrei
  ),
  // Samstag (einschl. Nacht)
  SurchargeRule(
    id: 'r-samstag-abend',
    percent: 65,
    days: {6},
    from: '20:00',
    to: '00:00',
    taxDeduction: 35,
  ),
  SurchargeRule(
    id: 'r-samstag-nacht',
    percent: 80,
    days: {6},
    from: '00:00',
    to: '06:00',
    taxDeduction: 35,
  ),
  // Sonntag (einschl. Nacht)
  SurchargeRule(
    id: 'r-sonntag-tag',
    percent: 80,
    days: {0},
    from: '06:00',
    to: '18:00',
    taxDeduction: 13.1, // über 50 % steuerfrei
  ),
  SurchargeRule(
    id: 'r-sonntag-abend',
    percent: 105,
    days: {0},
    from: '18:00',
    to: '00:00',
    taxDeduction: 18.3,
  ),
  SurchargeRule(
    id: 'r-sonntag-nacht',
    percent: 120,
    days: {0},
    from: '00:00',
    to: '06:00',
    taxDeduction: 20.4,
  ),
  // Feiertag (einschl. Nacht)
  SurchargeRule(
    id: 'r-feiertag-tag',
    percent: 110,
    days: {0, 1, 2, 3, 4, 5, 6},
    from: '06:00',
    to: '18:00',
    taxDeduction: 0, // unter 125 % steuerfrei
    holidays: kGermanPublicHolidays,
  ),
  SurchargeRule(
    id: 'r-feiertag-abend',
    percent: 135,
    days: {0, 1, 2, 3, 4, 5, 6},
    from: '18:00',
    to: '00:00',
    taxDeduction: 2.6,
    holidays: kGermanPublicHolidays,
  ),
  SurchargeRule(
    id: 'r-feiertag-nacht',
    percent: 150,
    days: {0, 1, 2, 3, 4, 5, 6},
    from: '00:00',
    to: '06:00',
    taxDeduction: 5.8,
    holidays: kGermanPublicHolidays,
  ),
];

const _settingsPrefsKey = 'schichtzeit_settings_v1';
const _statutorySurchargesFlag = 'schichtzeit_tariff_surcharges_v2';
const _hourlyWageFlag = 'schichtzeit_hourly_wage_15_50_v1';

/// Schichtplan Versand DZP – je Schicht 5 Zeiten.
/// Früh: 1 · Spät: 3/5 · Nacht: 2/4/6/7
const kDzpEarlyWindows = <ShiftWindow>[
      ShiftWindow(id: 'dzp3-1-1', from: '08:00', to: '16:30', note: 'Frühschicht', schichtNr: 1),
      ShiftWindow(id: 'dzp3-1-2', from: '08:00', to: '17:30', note: 'Frühschicht', schichtNr: 1),
      ShiftWindow(id: 'dzp3-1-3', from: '08:00', to: '17:30', note: 'Frühschicht', schichtNr: 1),
      ShiftWindow(id: 'dzp3-1-4', from: '06:00', to: '15:30', note: 'Frühschicht', schichtNr: 1),
      ShiftWindow(id: 'dzp3-1-5', from: '06:00', to: '14:30', note: 'Frühschicht', schichtNr: 1),
];

const kDzpLateWindows = <ShiftWindow>[
      ShiftWindow(id: 'dzp3-3-1', from: '09:00', to: '17:30', note: 'Spätschicht', schichtNr: 3),
      ShiftWindow(id: 'dzp3-3-2', from: '09:00', to: '18:30', note: 'Spätschicht', schichtNr: 3),
      ShiftWindow(id: 'dzp3-3-3', from: '09:00', to: '18:30', note: 'Spätschicht', schichtNr: 3),
      ShiftWindow(id: 'dzp3-3-4', from: '07:00', to: '16:30', note: 'Spätschicht', schichtNr: 3),
      ShiftWindow(id: 'dzp3-3-5', from: '06:00', to: '14:30', note: 'Spätschicht', schichtNr: 3),
      ShiftWindow(id: 'dzp3-5-1', from: '11:00', to: '20:30', note: 'Spätschicht', schichtNr: 5),
      ShiftWindow(id: 'dzp3-5-2', from: '11:00', to: '20:30', note: 'Spätschicht', schichtNr: 5),
      ShiftWindow(id: 'dzp3-5-3', from: '11:00', to: '20:30', note: 'Spätschicht', schichtNr: 5),
      ShiftWindow(id: 'dzp3-5-4', from: '09:00', to: '17:30', note: 'Spätschicht', schichtNr: 5),
      ShiftWindow(id: 'dzp3-5-5', from: '07:00', to: '15:30', note: 'Spätschicht', schichtNr: 5),
];

const kDzpNightWindows = <ShiftWindow>[
      ShiftWindow(id: 'dzp3-2-1', from: '17:00', to: '02:30', note: 'Nachtschicht', schichtNr: 2),
      ShiftWindow(id: 'dzp3-2-2', from: '20:30', to: '04:00', note: 'Nachtschicht', schichtNr: 2),
      ShiftWindow(id: 'dzp3-2-3', from: '20:30', to: '06:00', note: 'Nachtschicht', schichtNr: 2),
      ShiftWindow(id: 'dzp3-2-4', from: '20:30', to: '06:00', note: 'Nachtschicht', schichtNr: 2),
      ShiftWindow(id: 'dzp3-2-5', from: '20:30', to: '05:30', note: 'Nachtschicht', schichtNr: 2),
      ShiftWindow(id: 'dzp3-4-1', from: '16:00', to: '01:30', note: 'Nachtschicht', schichtNr: 4),
      ShiftWindow(id: 'dzp3-4-2', from: '16:00', to: '01:30', note: 'Nachtschicht', schichtNr: 4),
      ShiftWindow(id: 'dzp3-4-3', from: '18:00', to: '02:30', note: 'Nachtschicht', schichtNr: 4),
      ShiftWindow(id: 'dzp3-4-4', from: '15:00', to: '21:00', note: 'Nachtschicht', schichtNr: 4),
      ShiftWindow(id: 'dzp3-4-5', from: '17:00', to: '02:30', note: 'Nachtschicht', schichtNr: 4),
      ShiftWindow(id: 'dzp3-6-1', from: '18:00', to: '02:30', note: 'Nachtschicht', schichtNr: 6),
      ShiftWindow(id: 'dzp3-6-2', from: '20:30', to: '02:30', note: 'Nachtschicht', schichtNr: 6),
      ShiftWindow(id: 'dzp3-6-3', from: '20:30', to: '06:00', note: 'Nachtschicht', schichtNr: 6),
      ShiftWindow(id: 'dzp3-6-4', from: '17:00', to: '02:30', note: 'Nachtschicht', schichtNr: 6),
      ShiftWindow(id: 'dzp3-6-5', from: '17:00', to: '02:30', note: 'Nachtschicht', schichtNr: 6),
      ShiftWindow(id: 'dzp3-7-1', from: '17:00', to: '02:30', note: 'Nachtschicht', schichtNr: 7),
      ShiftWindow(id: 'dzp3-7-2', from: '17:00', to: '02:30', note: 'Nachtschicht', schichtNr: 7),
      ShiftWindow(id: 'dzp3-7-3', from: '17:00', to: '02:30', note: 'Nachtschicht', schichtNr: 7),
      ShiftWindow(id: 'dzp3-7-4', from: '17:00', to: '02:30', note: 'Nachtschicht', schichtNr: 7),
      ShiftWindow(id: 'dzp3-7-5', from: '15:00', to: '00:30', note: 'Nachtschicht', schichtNr: 7),
];

class ShiftWindow {
  final String id;
  final String from;
  final String to;
  final String note;
  final int? schichtNr;

  const ShiftWindow({
    required this.id,
    required this.from,
    required this.to,
    this.note = '',
    this.schichtNr,
  });

  ShiftWindow copyWith({
    String? from,
    String? to,
    String? note,
    int? schichtNr,
    bool clearSchichtNr = false,
  }) {
    return ShiftWindow(
      id: id,
      from: from ?? this.from,
      to: to ?? this.to,
      note: note ?? this.note,
      schichtNr: clearSchichtNr ? null : (schichtNr ?? this.schichtNr),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'from': from,
        'to': to,
        'note': note,
        if (schichtNr != null) 'schichtNr': schichtNr,
      };

  factory ShiftWindow.fromJson(Map<String, dynamic> j) {
    final rawNote = j['note'] as String? ?? '';
    int? nr = (j['schichtNr'] as num?)?.toInt();
    var note = rawNote;
    // Migrate old "Zusatz: Schicht N" into typed note + schichtNr.
    final m = RegExp(r'Zusatz:\s*Schicht\s*(\d+)\b').firstMatch(rawNote);
    if (m != null) {
      nr ??= int.tryParse(m.group(1)!);
      final n = nr ?? 1;
      note = switch (n) {
        1 => 'Frühschicht',
        3 || 5 => 'Spätschicht',
        2 || 4 || 6 || 7 => 'Nachtschicht',
        _ => 'Kernzeit',
      };
    }
    return ShiftWindow(
      id: j['id'] as String? ?? 'w-0',
      from: j['from'] as String? ?? '00:00',
      to: j['to'] as String? ?? '00:00',
      note: note,
      schichtNr: nr,
    );
  }
}

const kDefaultSchichtNummern = <int>[1, 2, 3, 4, 5, 6, 7];

/// Band for Schicht 1..7 (from Versand DZP mapping).
const kSchichtBandByIndex = <String>[
  'early', // 1
  'night', // 2
  'late', // 3
  'night', // 4
  'late', // 5
  'night', // 6
  'night', // 7
];

/// Canonical band for Schicht 1–7: 1 Früh · 3+5 Spät · 2/4/6/7 Nacht.
String kBandForSchichtNr(int nr) {
  if (nr < 1 || nr > 7) return 'night';
  return kSchichtBandByIndex[nr - 1];
}

String kLabelForBand(String band) => switch (band) {
      'early' => 'Früh',
      'late' => 'Spät',
      _ => 'Nacht',
    };

String kNoteForBand(String band) => switch (band) {
      'early' => 'Frühschicht',
      'late' => 'Spätschicht',
      _ => 'Nachtschicht',
    };

/// Put every window into Früh / Spät / Nacht by its Schichtnummer.
AppSettingsState redistributeWindowsBySchicht(AppSettingsState s) {
  final all = <ShiftWindow>[
    ...s.earlyWindows,
    ...s.lateWindows,
    ...s.nightWindows,
  ];
  final early = <ShiftWindow>[];
  final late = <ShiftWindow>[];
  final night = <ShiftWindow>[];
  for (final w in all) {
    final nr = w.schichtNr ??
        int.tryParse(
          RegExp(r'Schicht\s*(\d+)', caseSensitive: false)
                  .firstMatch(w.note)
                  ?.group(1) ??
              '',
        );
    final band = nr == null ? null : kBandForSchichtNr(nr);
    final fixed = (nr != null && nr >= 1 && nr <= 7)
        ? w.copyWith(schichtNr: nr, note: kNoteForBand(kBandForSchichtNr(nr)))
        : w;
    switch (band) {
      case 'early':
        early.add(fixed);
      case 'late':
        late.add(fixed);
      case 'night':
        night.add(fixed);
      default:
        // Keep unknown rows in their original list by id prefix / current home.
        if (s.earlyWindows.any((x) => x.id == w.id)) {
          early.add(w);
        } else if (s.lateWindows.any((x) => x.id == w.id)) {
          late.add(w);
        } else {
          night.add(w);
        }
    }
  }
  return s.copyWith(
    earlyWindows: List<ShiftWindow>.unmodifiable(
      early.isEmpty ? kDzpEarlyWindows : early,
    ),
    lateWindows: List<ShiftWindow>.unmodifiable(
      late.isEmpty ? kDzpLateWindows : late,
    ),
    nightWindows: List<ShiftWindow>.unmodifiable(
      night.isEmpty ? kDzpNightWindows : night,
    ),
    schichtBands: List<String>.unmodifiable(kSchichtBandByIndex),
  );
}

class AppSettingsState {
  final double nightPercent;
  final double overtimePercent;
  final String nightFrom;
  final String nightTo;
  final double targetDayHours;
  final double targetWeekHours;
  final double hourlyWage;
  final List<SurchargeRule> extraRules;
  final List<ShiftWindow> earlyWindows;
  final List<ShiftWindow> lateWindows;
  final List<ShiftWindow> nightWindows;
  final int earlyCount;
  final int lateCount;
  final int nightCount;
  final List<int> schichtNummern;
  final List<String> schichtBands;
  final bool notifications;
  final double starIntensity;
  final double galaxyBrightness;
  final double spacingPx;

  const AppSettingsState({
    this.nightPercent = 25,
    this.overtimePercent = 0,
    this.nightFrom = '18:00',
    this.nightTo = '06:00',
    this.targetDayHours = 8,
    this.targetWeekHours = 40,
    this.hourlyWage = 15.5,
    this.extraRules = kStatutorySurchargeRules,
    this.earlyWindows = kDzpEarlyWindows,
    this.lateWindows = kDzpLateWindows,
    this.nightWindows = kDzpNightWindows,
    this.earlyCount = 0,
    this.lateCount = 0,
    this.nightCount = 0,
    this.schichtNummern = kDefaultSchichtNummern,
    this.schichtBands = kSchichtBandByIndex,
    this.notifications = false,
    this.starIntensity = 100,
    this.galaxyBrightness = 100,
    this.spacingPx = 20,
  });

  AppSettingsState copyWith({
    double? nightPercent,
    double? overtimePercent,
    String? nightFrom,
    String? nightTo,
    double? targetDayHours,
    double? targetWeekHours,
    double? hourlyWage,
    List<SurchargeRule>? extraRules,
    List<ShiftWindow>? earlyWindows,
    List<ShiftWindow>? lateWindows,
    List<ShiftWindow>? nightWindows,
    int? earlyCount,
    int? lateCount,
    int? nightCount,
    List<int>? schichtNummern,
    List<String>? schichtBands,
    bool? notifications,
    double? starIntensity,
    double? galaxyBrightness,
    double? spacingPx,
  }) {
    return AppSettingsState(
      nightPercent: nightPercent ?? this.nightPercent,
      overtimePercent: overtimePercent ?? this.overtimePercent,
      nightFrom: nightFrom ?? this.nightFrom,
      nightTo: nightTo ?? this.nightTo,
      targetDayHours: targetDayHours ?? this.targetDayHours,
      targetWeekHours: targetWeekHours ?? this.targetWeekHours,
      hourlyWage: hourlyWage ?? this.hourlyWage,
      extraRules: extraRules ?? this.extraRules,
      earlyWindows: earlyWindows ?? this.earlyWindows,
      lateWindows: lateWindows ?? this.lateWindows,
      nightWindows: nightWindows ?? this.nightWindows,
      earlyCount: earlyCount ?? this.earlyCount,
      lateCount: lateCount ?? this.lateCount,
      nightCount: nightCount ?? this.nightCount,
      schichtNummern: schichtNummern ?? this.schichtNummern,
      schichtBands: schichtBands ?? this.schichtBands,
      notifications: notifications ?? this.notifications,
      starIntensity: starIntensity ?? this.starIntensity,
      galaxyBrightness: galaxyBrightness ?? this.galaxyBrightness,
      spacingPx: spacingPx ?? this.spacingPx,
    );
  }

  String get earlyFrom =>
      earlyWindows.isNotEmpty ? earlyWindows.first.from : '06:00';
  String get earlyTo =>
      earlyWindows.isNotEmpty ? earlyWindows.first.to : '14:00';
  String get lateFrom =>
      lateWindows.isNotEmpty ? lateWindows.first.from : '14:00';
  String get lateTo => lateWindows.isNotEmpty ? lateWindows.first.to : '22:00';
  String get nightShiftFrom =>
      nightWindows.isNotEmpty ? nightWindows.first.from : '20:00';
  String get nightShiftTo =>
      nightWindows.isNotEmpty ? nightWindows.first.to : '06:00';

  Map<String, dynamic> toJson() => {
        'nightPercent': nightPercent,
        'overtimePercent': overtimePercent,
        'nightFrom': nightFrom,
        'nightTo': nightTo,
        'targetDayHours': targetDayHours,
        'targetWeekHours': targetWeekHours,
        'hourlyWage': hourlyWage,
        'extraRules': [for (final r in extraRules) r.toJson()],
        'earlyWindows': [for (final w in earlyWindows) w.toJson()],
        'lateWindows': [for (final w in lateWindows) w.toJson()],
        'nightWindows': [for (final w in nightWindows) w.toJson()],
        'earlyCount': earlyCount,
        'lateCount': lateCount,
        'nightCount': nightCount,
        'schichtNummern': schichtNummern,
        'schichtBands': schichtBands,
        'notifications': notifications,
        'starIntensity': starIntensity,
        'galaxyBrightness': galaxyBrightness,
        'spacingPx': spacingPx,
      };

  factory AppSettingsState.fromJson(Map<String, dynamic> j) {
    final base = const AppSettingsState();
    List<ShiftWindow> wins(String key, List<ShiftWindow> fallback) {
      final raw = j[key] as List?;
      if (raw == null || raw.isEmpty) return fallback;
      return [
        for (final e in raw)
          ShiftWindow.fromJson(Map<String, dynamic>.from(e as Map)),
      ];
    }

    final rulesRaw = j['extraRules'] as List?;
    final rules = rulesRaw == null || rulesRaw.isEmpty
        ? base.extraRules
        : [
            for (final e in rulesRaw)
              SurchargeRule.fromJson(Map<String, dynamic>.from(e as Map)),
          ];

    return redistributeWindowsBySchicht(
      AppSettingsState(
        nightPercent:
            (j['nightPercent'] as num?)?.toDouble() ?? base.nightPercent,
        overtimePercent:
            (j['overtimePercent'] as num?)?.toDouble() ?? base.overtimePercent,
        nightFrom: j['nightFrom'] as String? ?? base.nightFrom,
        nightTo: j['nightTo'] as String? ?? base.nightTo,
        targetDayHours:
            (j['targetDayHours'] as num?)?.toDouble() ?? base.targetDayHours,
        targetWeekHours:
            (j['targetWeekHours'] as num?)?.toDouble() ?? base.targetWeekHours,
        hourlyWage: (j['hourlyWage'] as num?)?.toDouble() ?? base.hourlyWage,
        extraRules: rules,
        earlyWindows: wins('earlyWindows', base.earlyWindows),
        lateWindows: wins('lateWindows', base.lateWindows),
        nightWindows: wins('nightWindows', base.nightWindows),
        earlyCount: (j['earlyCount'] as num?)?.toInt() ?? base.earlyCount,
        lateCount: (j['lateCount'] as num?)?.toInt() ?? base.lateCount,
        nightCount: (j['nightCount'] as num?)?.toInt() ?? base.nightCount,
        schichtNummern: () {
          final raw = j['schichtNummern'] as List?;
          if (raw == null || raw.length != 7) return base.schichtNummern;
          return [for (final e in raw) (e as num).toInt()];
        }(),
        schichtBands: List<String>.unmodifiable(kSchichtBandByIndex),
        notifications: j['notifications'] as bool? ?? base.notifications,
        starIntensity:
            (j['starIntensity'] as num?)?.toDouble() ?? base.starIntensity,
        galaxyBrightness: (j['galaxyBrightness'] as num?)?.toDouble() ??
            base.galaxyBrightness,
        spacingPx: (j['spacingPx'] as num?)?.toDouble() ?? base.spacingPx,
      ),
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettingsState> {
  AppSettingsNotifier() : super(const AppSettingsState()) {
    _restore();
  }

  bool _hydrated = false;
  final List<AppSettingsState Function(AppSettingsState)> _pending = [];

  bool get hydrated => _hydrated;

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_settingsPrefsKey);
      if (raw != null && raw.isNotEmpty) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        state = AppSettingsState.fromJson(data);
      }
      final seeded = prefs.getInt('schichtzeit_dzp_seed') ?? 0;
      if (seeded < 4) {
        state = state.copyWith(
          earlyWindows: kDzpEarlyWindows,
          lateWindows: kDzpLateWindows,
          nightWindows: kDzpNightWindows,
        );
        await prefs.setInt('schichtzeit_dzp_seed', 5);
      } else if (seeded < 5) {
        // One-time migrate: strip "Zusatz: Schicht N" labels, keep times.
        ShiftWindow migrate(ShiftWindow w) {
          final m =
              RegExp(r'Zusatz:\s*Schicht\s*(\d+)\b').firstMatch(w.note);
          if (m == null && w.schichtNr != null) return w;
          if (m == null) return w;
          final nr = int.tryParse(m.group(1)!) ?? w.schichtNr;
          final n = nr ?? 1;
          final note = switch (n) {
            1 => 'Frühschicht',
            3 || 5 => 'Spätschicht',
            2 || 4 || 6 || 7 => 'Nachtschicht',
            _ => 'Kernzeit',
          };
          return w.copyWith(note: note, schichtNr: n);
        }
        state = state.copyWith(
          earlyWindows: [for (final w in state.earlyWindows) migrate(w)],
          lateWindows: [for (final w in state.lateWindows) migrate(w)],
          nightWindows: [for (final w in state.nightWindows) migrate(w)],
        );
        await prefs.setInt('schichtzeit_dzp_seed', 5);
      }
      _ensureGermanHolidays(persist: false);
      if (prefs.getBool(_statutorySurchargesFlag) != true) {
        state = state.copyWith(
          nightPercent: 25,
          nightFrom: '18:00',
          nightTo: '06:00',
          extraRules: List<SurchargeRule>.from(kStatutorySurchargeRules),
        );
        await prefs.setBool(_statutorySurchargesFlag, true);
      }
      if (prefs.getBool(_hourlyWageFlag) != true) {
        state = state.copyWith(hourlyWage: 15.5);
        await prefs.setBool(_hourlyWageFlag, true);
      }
    } catch (e, st) {
      debugPrint('Settings restore failed: $e\n$st');
      _ensureGermanHolidays(persist: false);
    } finally {
      _hydrated = true;
      if (_pending.isNotEmpty) {
        var next = state;
        for (final fn in _pending) {
          next = fn(next);
        }
        _pending.clear();
        state = next;
      }
      await _persist();
    }
  }

  Timer? _persistTimer;

  Future<void> _persist() async {
    if (!_hydrated) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_settingsPrefsKey, jsonEncode(state.toJson()));
    } catch (e, st) {
      debugPrint('Settings persist failed: $e\n$st');
    }
  }

  void _schedulePersist() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(milliseconds: 250), () {
      _persist();
    });
  }

  void _commit(AppSettingsState Function(AppSettingsState) fn) {
    if (!_hydrated) {
      _pending.add(fn);
      return;
    }
    state = fn(state);
    _schedulePersist();
  }

  void update(AppSettingsState next) {
    _commit((_) => next);
  }

  Future<void> saveShiftTimes() async {
    if (!_hydrated) {
      // Wait briefly for restore so save cannot wipe with defaults.
      for (var i = 0; i < 40 && !_hydrated; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
    _persistTimer?.cancel();
    _persistTimer = null;
    await _persist();
  }

  /// Replace a whole band list (used when flushing drafts from Mehr).
  void replaceShiftWindows(String kind, List<ShiftWindow> windows) {
    if (windows.isEmpty) return;
    _commit((cur) {
      final next = List<ShiftWindow>.unmodifiable(windows);
      return switch (kind) {
        'early' => cur.copyWith(earlyWindows: next),
        'late' => cur.copyWith(lateWindows: next),
        'night' => cur.copyWith(nightWindows: next),
        _ => cur,
      };
    });
  }

  void addShiftWindow(String kind) {
    final id = 'w-${DateTime.now().millisecondsSinceEpoch}';
    final win = ShiftWindow(
      id: id,
      from: '00:00',
      to: '00:00',
      note: 'Kernzeit',
    );
    _commit((cur) {
      return switch (kind) {
        'early' => cur.copyWith(earlyWindows: [...cur.earlyWindows, win]),
        'late' => cur.copyWith(lateWindows: [...cur.lateWindows, win]),
        'night' => cur.copyWith(nightWindows: [...cur.nightWindows, win]),
        _ => cur,
      };
    });
  }

  void removeShiftWindow(String kind, String id) {
    _commit((cur) {
      List<ShiftWindow> next(List<ShiftWindow> list) =>
          list.where((w) => w.id != id).toList();
      return switch (kind) {
        'early' when cur.earlyWindows.length > 1 =>
          cur.copyWith(earlyWindows: next(cur.earlyWindows)),
        'late' when cur.lateWindows.length > 1 =>
          cur.copyWith(lateWindows: next(cur.lateWindows)),
        'night' when cur.nightWindows.length > 1 =>
          cur.copyWith(nightWindows: next(cur.nightWindows)),
        _ => cur,
      };
    });
  }

  void setShiftWindow(String kind, ShiftWindow window) {
    _commit((cur) {
      List<ShiftWindow> map(List<ShiftWindow> list) => [
            for (final w in list)
              if (w.id == window.id) window else w,
          ];
      return switch (kind) {
        'early' => cur.copyWith(earlyWindows: map(cur.earlyWindows)),
        'late' => cur.copyWith(lateWindows: map(cur.lateWindows)),
        'night' => cur.copyWith(nightWindows: map(cur.nightWindows)),
        _ => cur,
      };
    });
  }

  void setShiftCount(String kind, int value) {
    final n = value < 0 ? 0 : value;
    _commit((cur) {
      return switch (kind) {
        'early' => cur.copyWith(earlyCount: n),
        'late' => cur.copyWith(lateCount: n),
        'night' => cur.copyWith(nightCount: n),
        _ => cur,
      };
    });
  }

  void setSchichtNummer(int index, int value) {
    if (index < 0 || index > 6) return;
    final n = value < 0 ? 0 : value;
    _commit((cur) {
      final next = [...cur.schichtNummern];
      while (next.length < 7) {
        next.add(next.length + 1);
      }
      next[index] = n;
      return cur.copyWith(schichtNummern: List<int>.unmodifiable(next));
    });
  }

  String _defaultNoteForNr(int nr) {
    return switch (nr) {
      1 => 'Frühschicht',
      3 || 5 => 'Spätschicht',
      2 || 4 || 6 || 7 => 'Nachtschicht',
      _ => 'Kernzeit',
    };
  }

  /// Assign Schicht 1–7 to Früh / Spät / Nacht and move matching times.
  void setSchichtBand(int index, String band) {
    if (index < 0 || index > 6) return;
    if (band != 'early' && band != 'late' && band != 'night') return;
    _commit((cur) {
      final bands = [
        for (var i = 0; i < 7; i++)
          i < cur.schichtBands.length
              ? cur.schichtBands[i]
              : kSchichtBandByIndex[i],
      ];
      bands[index] = band;
      final nr = index + 1;
      final withBands = cur.copyWith(
        schichtBands: List<String>.unmodifiable(bands),
      );
      // Force this Schichtnummer into the chosen band via temporary remap.
      final forcedBands = [
        for (var i = 0; i < 7; i++) i == index ? band : bands[i],
      ];
      // Rebuild using custom bands for this nr only, then redistribute by nr
      // using a one-off band map.
      final all = <ShiftWindow>[
        ...withBands.earlyWindows,
        ...withBands.lateWindows,
        ...withBands.nightWindows,
      ];
      final early = <ShiftWindow>[];
      final late = <ShiftWindow>[];
      final night = <ShiftWindow>[];
      for (final w in all) {
        final wNr = w.schichtNr ??
            int.tryParse(
              RegExp(r'Schicht\s*(\d+)', caseSensitive: false)
                      .firstMatch(w.note)
                      ?.group(1) ??
                  '',
            );
        String? target;
        if (wNr == nr) {
          target = band;
        } else if (wNr != null && wNr >= 1 && wNr <= 7) {
          target = forcedBands[wNr - 1];
        }
        final fixed = (wNr == nr)
            ? w.copyWith(schichtNr: nr, note: kNoteForBand(band))
            : w;
        switch (target) {
          case 'early':
            early.add(fixed);
          case 'late':
            late.add(fixed);
          case 'night':
            night.add(fixed);
          default:
            if (withBands.earlyWindows.any((x) => x.id == w.id)) {
              early.add(w);
            } else if (withBands.lateWindows.any((x) => x.id == w.id)) {
              late.add(w);
            } else {
              night.add(w);
            }
        }
      }
      return withBands.copyWith(
        earlyWindows: List<ShiftWindow>.unmodifiable(early),
        lateWindows: List<ShiftWindow>.unmodifiable(late),
        nightWindows: List<ShiftWindow>.unmodifiable(night),
      );
    });
  }

  /// Reset Zuteilung: 1 Früh · 3+5 Spät · 2/4/6/7 Nacht.
  void applyCanonicalSchichtBands() {
    _commit(redistributeWindowsBySchicht);
  }

  /// Set Schichtnummer on one time row — stays in place, keeps Schichtart.
  void setWindowSchichtNummer(String kind, String windowId, int nr) {
    if (nr < 1 || nr > 7) return;
    _commit((cur) {
      List<ShiftWindow> map(List<ShiftWindow> list) => [
            for (final w in list)
              if (w.id == windowId)
                w.copyWith(
                  schichtNr: nr,
                  note: (w.note.isEmpty ||
                          w.note.startsWith('Zusatz') ||
                          RegExp(r'Schicht\s*\d+').hasMatch(w.note))
                      ? _defaultNoteForNr(nr)
                      : w.note,
                )
              else
                w,
          ];
      return switch (kind) {
        'early' => cur.copyWith(earlyWindows: map(cur.earlyWindows)),
        'late' => cur.copyWith(lateWindows: map(cur.lateWindows)),
        'night' => cur.copyWith(nightWindows: map(cur.nightWindows)),
        _ => cur,
      };
    });
  }

  void setRule(SurchargeRule rule) {
    state = state.copyWith(
      extraRules: [
        for (final r in state.extraRules)
          if (r.id == rule.id) rule else r,
      ],
    );
      _persist();
  }

  void removeRule(String id) {
    state = state.copyWith(
      extraRules: state.extraRules.where((r) => r.id != id).toList(),
    );
      _persist();
  }

  void addRule({bool holiday = false}) {
    final id = 'r-${DateTime.now().millisecondsSinceEpoch}';
    state = state.copyWith(
      extraRules: [
        ...state.extraRules,
        SurchargeRule(
          id: id,
          percent: holiday ? 100 : 25,
          days: {0, 1, 2, 3, 4, 5, 6},
          from: '00:00',
          to: holiday ? '00:00' : '06:00',
          holidays: holiday ? kGermanPublicHolidays : const [],
        ),
      ],
    );
    _persist();
  }

  /// Always ensure a Feiertags rule with German public holidays is present.
  void applyGermanHolidays({String? ruleId}) {
    _ensureGermanHolidays(ruleId: ruleId, persist: true);
  }

  /// Setzt Zuschläge laut Betriebsvertrag (§ 2) inkl. Steuerabzug-Schätzung.
  Future<void> applyStatutorySurcharges() async {
    state = state.copyWith(
      nightPercent: 25,
      nightFrom: '18:00',
      nightTo: '06:00',
      extraRules: List<SurchargeRule>.from(kStatutorySurchargeRules),
    );
    _persist();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_statutorySurchargesFlag, true);
    } catch (_) {}
  }

  void _ensureGermanHolidays({String? ruleId, required bool persist}) {
    final current = _hydrated || _pending.isEmpty ? state : state;
    final rules = [...current.extraRules];
    if (ruleId != null) {
      final idx = rules.indexWhere((r) => r.id == ruleId);
      if (idx >= 0) {
        rules[idx] = rules[idx].copyWith(holidays: kGermanPublicHolidays);
      }
    } else {
      var touched = false;
      for (var i = 0; i < rules.length; i++) {
        if (rules[i].holidays.isEmpty &&
            !rules[i].id.startsWith('r-feiertag')) {
          continue;
        }
        final same = rules[i].holidays.length == kGermanPublicHolidays.length &&
            rules[i].holidays.toSet().containsAll(kGermanPublicHolidays);
        if (same) continue;
        rules[i] = rules[i].copyWith(holidays: kGermanPublicHolidays);
        touched = true;
      }
      final hasHoliday = rules.any((r) => r.holidays.isNotEmpty);
      if (!hasHoliday) {
        rules.addAll(
          kStatutorySurchargeRules.where((r) => r.holidays.isNotEmpty),
        );
        touched = true;
      }
      if (!touched && hasHoliday) return;
    }
    if (!_hydrated) {
      state = current.copyWith(extraRules: rules);
      return;
    }
    state = current.copyWith(extraRules: rules);
    if (persist) _persist();
  }

  bool get hasGermanHolidays => state.extraRules.any(
        (r) => r.holidays.length >= kGermanPublicHolidays.length,
      );

  void resetSpace() {
    state = state.copyWith(
      starIntensity: 100,
      galaxyBrightness: 100,
      spacingPx: 20,
    );
      _persist();
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettingsState>(
  (ref) => AppSettingsNotifier(),
);

int? parseClockMinutes(String raw) {
  final parts = raw.trim().split(':');
  if (parts.length < 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
    return null;
  }
  return h * 60 + m;
}

bool isClockFilled(String raw) => parseClockMinutes(raw) != null;

/// Inclusive [from, to) in minutes-of-day; supports midnight wrap.
bool isInTimeWindow(int nowMin, String from, String to) {
  final f = parseClockMinutes(from);
  final t = parseClockMinutes(to);
  if (f == null || t == null) return false;
  if (f == t) return true;
  if (f < t) return nowMin >= f && nowMin < t;
  return nowMin >= f || nowMin < t;
}

/// Minutes of [span] that fall inside [from,to] window (wrap-aware).
Duration overlapWithWindow({
  required DateTime start,
  required Duration span,
  required String from,
  required String to,
}) {
  final f = parseClockMinutes(from);
  final t = parseClockMinutes(to);
  if (f == null || t == null || span <= Duration.zero) return Duration.zero;
  var total = Duration.zero;
  var cursor = start;
  final end = start.add(span);
  while (cursor.isBefore(end)) {
    final day = DateTime(cursor.year, cursor.month, cursor.day);
    final nextDay = day.add(const Duration(days: 1));
    final sliceEnd = end.isBefore(nextDay) ? end : nextDay;
    for (var m = cursor.difference(day).inMinutes;
        m < sliceEnd.difference(day).inMinutes;
        m++) {
      final mod = ((m % 1440) + 1440) % 1440;
      if (isInTimeWindow(mod, from, to)) {
        total += const Duration(minutes: 1);
      }
    }
    cursor = sliceEnd;
  }
  return total;
}

class LiveEconomics {
  final String shiftLabel;
  final double nightPercent;
  final double overtimePercent;
  final Duration nightHours;
  final Duration overtimeHours;
  final double surchargeEuro;
  final bool autoActive;
  final String activeRuleLabel;

  const LiveEconomics({
    required this.shiftLabel,
    required this.nightPercent,
    required this.overtimePercent,
    required this.nightHours,
    required this.overtimeHours,
    required this.surchargeEuro,
    required this.autoActive,
    required this.activeRuleLabel,
  });

  String get nightPercentLabel =>
      '+${nightPercent.toStringAsFixed(nightPercent % 1 == 0 ? 0 : 1)} %';

  String get overtimePercentLabel =>
      '+${overtimePercent.toStringAsFixed(overtimePercent % 1 == 0 ? 0 : 1)} %';

  String get nightHoursLabel {
    final h = nightHours.inHours;
    final m = nightHours.inMinutes.remainder(60);
    return '$h:${m.toString().padLeft(2, '0')} h';
  }

  String get overtimeHoursLabel {
    final h = overtimeHours.inHours;
    final m = overtimeHours.inMinutes.remainder(60);
    return '$h:${m.toString().padLeft(2, '0')} h';
  }

  String get surchargeEuroLabel =>
      '${surchargeEuro.toStringAsFixed(2).replaceAll('.', ',')} €';
}

extension AppSettingsEconomics on AppSettingsState {
  bool get shiftTimesComplete =>
      earlyWindows.any((w) => isClockFilled(w.from) && isClockFilled(w.to)) &&
      lateWindows.any((w) => isClockFilled(w.from) && isClockFilled(w.to)) &&
      nightWindows.any((w) => isClockFilled(w.from) && isClockFilled(w.to));

  bool get nightWindowComplete =>
      isClockFilled(nightFrom) && isClockFilled(nightTo);

  bool get surchargeWindowsReady =>
      nightWindowComplete &&
      extraRules.every((r) => isClockFilled(r.from) && isClockFilled(r.to));

  bool get autoEconomicsReady => shiftTimesComplete && nightWindowComplete;

  /// Holidays shown under Zuschläge (always prefers stored Feiertags rule).
  List<String> get resolvedHolidays {
    for (final r in extraRules) {
      if (r.id == 'r-feiertag' && r.holidays.isNotEmpty) return r.holidays;
    }
    for (final r in extraRules) {
      if (r.holidays.isNotEmpty) return r.holidays;
    }
    return kGermanPublicHolidays;
  }

  ShiftWindow? shiftWindowAt(DateTime at) {
    if (!shiftTimesComplete) return null;
    final min = at.hour * 60 + at.minute;
    ShiftWindow? hit(List<ShiftWindow> wins) {
      for (final w in wins) {
        if (isClockFilled(w.from) &&
            isClockFilled(w.to) &&
            isInTimeWindow(min, w.from, w.to)) {
          return w;
        }
      }
      return null;
    }

    return hit(nightWindows) ?? hit(earlyWindows) ?? hit(lateWindows);
  }

  String labelForWindow(ShiftWindow w, {required String fallback}) {
    final n = w.note.trim();
    if (n.isEmpty || n == 'Kernzeit') return fallback;
    if (n.startsWith('Zusatz:')) {
      final custom = n.substring(7).trim();
      return custom.isEmpty ? 'Zusatzschicht' : custom;
    }
    if (n == 'Zusatz' || n == 'Zusatzschicht') return 'Zusatzschicht';
    return n;
  }

  String bandFallbackForWindow(ShiftWindow w) {
    if (nightWindows.any((x) => x.id == w.id)) return 'Nachtschicht';
    if (earlyWindows.any((x) => x.id == w.id)) return 'Frühschicht';
    if (lateWindows.any((x) => x.id == w.id)) return 'Spätschicht';
    return 'Schicht';
  }

  String shiftLabelAt(DateTime now) {
    if (!shiftTimesComplete) return '—';
    final w = shiftWindowAt(now);
    if (w == null) return 'Außerhalb';
    return labelForWindow(w, fallback: bandFallbackForWindow(w));
  }

  /// Planned end of the shift occurrence that contains [start].
  DateTime? shiftEndAfterStart(DateTime start, ShiftWindow w) {
    final fromM = parseClockMinutes(w.from);
    final toM = parseClockMinutes(w.to);
    if (fromM == null || toM == null) return null;
    final day = DateTime(start.year, start.month, start.day);
    final startMin = start.hour * 60 + start.minute;
    if (fromM < toM) {
      var end = day.add(Duration(minutes: toM));
      if (!start.isBefore(end)) {
        end = end.add(const Duration(days: 1));
      }
      return end;
    }
    // Overnight window (e.g. 20:30–06:00).
    if (startMin >= fromM) {
      return day.add(const Duration(days: 1)).add(Duration(minutes: toM));
    }
    return day.add(Duration(minutes: toM));
  }

  Duration plannedShiftDuration(ShiftWindow w) {
    final fromM = parseClockMinutes(w.from);
    final toM = parseClockMinutes(w.to);
    if (fromM == null || toM == null) {
      return Duration(minutes: (targetDayHours * 60).round());
    }
    final minutes = fromM < toM ? (toM - fromM) : (1440 - fromM + toM);
    return Duration(minutes: minutes);
  }

  /// Highest matching surcharge % for [now] (night window + extra rules).
  ({double percent, String label, double taxDeduction}) activeSurchargeAt(
    DateTime now,
  ) {
    final min = now.hour * 60 + now.minute;
    // DateTime.weekday: 1=Mon … 7=Sun → SurchargeRule: 0=Sun … 6=Sat
    final day = now.weekday % 7;

    var best = 0.0;
    var label = 'Kein Zuschlag';
    var tax = 0.0;

    if (nightWindowComplete && isInTimeWindow(min, nightFrom, nightTo)) {
      best = nightPercent;
      label = 'Nachtzuschlag';
      tax = 0; // bis 25 % steuerfrei nach § 3b
    }

    for (final rule in extraRules) {
      final holidayHit =
          rule.holidays.isNotEmpty && isHolidayDate(now, rule.holidays);
      if (holidayHit) {
        if (!isClockFilled(rule.from) || !isClockFilled(rule.to)) continue;
        if (!isInTimeWindow(min, rule.from, rule.to)) continue;
        if (rule.percent >= best) {
          best = rule.percent;
          label = 'Feiertagszuschlag';
          tax = rule.taxDeduction;
        }
        continue;
      }
      if (!isClockFilled(rule.from) || !isClockFilled(rule.to)) continue;
      if (rule.holidays.isNotEmpty) continue; // holiday-only rules
      if (!rule.days.contains(day)) continue;
      if (!isInTimeWindow(min, rule.from, rule.to)) continue;
      if (rule.percent >= best) {
        best = rule.percent;
        tax = rule.taxDeduction;
        label = rule.id.startsWith('r-sonntag')
            ? 'Sonntagszuschlag'
            : rule.id.startsWith('r-samstag')
                ? 'Samstagszuschlag'
                : rule.id.startsWith('r-nacht')
                    ? 'Nachtzuschlag'
                    : '+${rule.percent.toStringAsFixed(0)} % Regel';
      }
    }
    return (percent: best, label: label, taxDeduction: tax);
  }

  LiveEconomics liveEconomics({
    required DateTime now,
    required Duration workedElapsed,
    DateTime? segmentStartedAt,
    required bool running,
  }) {
    final auto = autoEconomicsReady;
    final timeRules = auto
        ? activeSurchargeAt(now)
        : (
            percent: nightPercent,
            label: 'Nachtzuschlag',
            taxDeduction: 0.0,
          );

    // Night minutes today from current elapsed session (approx from now-back).
    final sessionStart = running && segmentStartedAt != null
        ? segmentStartedAt
        : (workedElapsed > Duration.zero
            ? now.subtract(workedElapsed)
            : now);
    final night = nightWindowComplete
        ? overlapWithWindow(
            start: sessionStart,
            span: workedElapsed,
            from: nightFrom,
            to: nightTo,
          )
        : Duration.zero;

    final target = Duration(
      minutes: (targetDayHours * 60).round(),
    );

    // Auto-Überstunden: Schichtende erreicht, aber weiterhin Arbeit.
    final sessionWindow =
        shiftWindowAt(sessionStart) ?? (running ? shiftWindowAt(now) : null);
    var overtimeActive = false;
    var overtime = Duration.zero;
    if (auto && sessionWindow != null && workedElapsed > Duration.zero) {
      final end = shiftEndAfterStart(sessionStart, sessionWindow);
      final planned = plannedShiftDuration(sessionWindow);
      final sessionEnd = running ? now : sessionStart.add(workedElapsed);
      if (end != null && sessionEnd.isAfter(end)) {
        overtimeActive = true;
        overtime = sessionEnd.difference(end);
        if (overtime > workedElapsed) overtime = workedElapsed;
      }
      final byLength = workedElapsed > planned
          ? workedElapsed - planned
          : Duration.zero;
      if (byLength > overtime) {
        overtime = byLength;
        overtimeActive = true;
      }
    } else if (workedElapsed > target) {
      overtime = workedElapsed - target;
      overtimeActive = auto && overtime > Duration.zero;
    }

    final active = overtimeActive
        ? (
            percent: overtimePercent,
            label: 'Überstundenzuschlag',
            taxDeduction: kOvertimeTaxEstimatePercent,
          )
        : timeRules;

    final shift = !auto
        ? '—'
        : (overtimeActive
            ? 'Überstunden'
            : shiftLabelAt(now));

    // Brutto-Zuschlag, dann Steuerabzug der greifenden Regel.
    final nightGross =
        (night.inMinutes / 60.0) * hourlyWage * (timeRules.percent / 100.0);
    final nightNet =
        nightGross * (1 - (timeRules.taxDeduction.clamp(0, 100) / 100.0));
    final otGross =
        (overtime.inMinutes / 60.0) * hourlyWage * (overtimePercent / 100.0);
    final otNet =
        otGross * (1 - (kOvertimeTaxEstimatePercent.clamp(0, 100) / 100.0));

    return LiveEconomics(
      shiftLabel: shift,
      nightPercent: active.percent,
      overtimePercent: overtimePercent,
      nightHours: night,
      overtimeHours: overtime,
      surchargeEuro: nightNet + otNet,
      autoActive: auto,
      activeRuleLabel: active.label,
    );
  }

  /// Euro-Zuschlag for one completed span on [day] (Nacht / Sonntag / Feiertag / ÜS).
  /// Minute-by-minute with Steuerabzug der greifenden Regel (§ 3b: oft 0 %).
  double surchargeEuroForSpan({
    required DateTime day,
    required String from,
    required Duration span,
  }) {
    if (span <= Duration.zero) return 0;
    final fromM = parseClockMinutes(from);
    if (fromM == null) return 0;
    final start = DateTime(
      day.year,
      day.month,
      day.day,
      fromM ~/ 60,
      fromM % 60,
    );
    final end = start.add(span);
    final minuteWage = hourlyWage / 60.0;

    var euro = 0.0;
    var cursor = start;
    while (cursor.isBefore(end)) {
      final hit = activeSurchargeAt(cursor);
      if (hit.percent > 0) {
        final gross = minuteWage * (hit.percent / 100.0);
        euro += gross * (1 - (hit.taxDeduction.clamp(0, 100) / 100.0));
      }
      cursor = cursor.add(const Duration(minutes: 1));
    }

    final target = Duration(minutes: (targetDayHours * 60).round());
    final ot = span > target ? span - target : Duration.zero;
    if (ot > Duration.zero && overtimePercent > 0) {
      final otGross =
          (ot.inMinutes / 60.0) * hourlyWage * (overtimePercent / 100.0);
      euro +=
          otGross * (1 - (kOvertimeTaxEstimatePercent.clamp(0, 100) / 100.0));
    }
    return euro;
  }

  /// Sum Zuschläge for every completed range that falls on [day].
  double surchargeEuroForDay({
    required DateTime day,
    required Iterable<
            ({
              String day,
              String from,
              String to,
              Duration span,
              String comeId,
              String goId,
            })>
        ranges,
    DateTime? Function(String raw)? parseDay,
    DateTime? now,
  }) {
    final fallbackToday = now ?? DateTime.now();
    var total = 0.0;
    for (final r in ranges) {
      DateTime? parsed;
      if (parseDay != null) {
        parsed = parseDay(r.day);
      }
      // Empty day on a stamp counts as "today", same as the Stunden-Wochenübersicht.
      parsed ??= r.day.trim().isEmpty ? fallbackToday : null;
      if (parsed == null) continue;
      if (parsed.year != day.year ||
          parsed.month != day.month ||
          parsed.day != day.day) {
        continue;
      }
      total += surchargeEuroForSpan(
        day: day,
        from: r.from,
        span: r.span,
      );
    }
    return total;
  }
}

String formatSurchargeEuro(double value) =>
    '${value.toStringAsFixed(2).replaceAll('.', ',')} €';

/// Ticks every second so shift / surcharge labels flip on the clock.
class _WallClockNotifier extends StateNotifier<DateTime> {
  _WallClockNotifier() : super(DateTime.now()) {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = DateTime.now();
    });
  }

  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final wallClockProvider =
    StateNotifierProvider<_WallClockNotifier, DateTime>(
  (ref) => _WallClockNotifier(),
);

