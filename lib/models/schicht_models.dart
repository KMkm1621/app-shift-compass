import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SchichtTile {
  final String path;
  final String label;
  final IconData icon;
  final Color accent;
  const SchichtTile(this.path, this.label, this.icon, this.accent);
}

const schichtTiles = <SchichtTile>[
  SchichtTile(
    '/tour',
    'Erklär-Tour',
    Icons.ondemand_video_outlined,
    Color(0xFF2582F5),
  ),
  SchichtTile('/zeit', 'Zeiterfassung', Icons.timer_outlined, Color(0xFF2582F5)),
  SchichtTile(
    '/schichtplan',
    'Schichtplan',
    Icons.calendar_month_outlined,
    AppColors.early,
  ),
  SchichtTile(
    '/maschinen',
    'Maschinen',
    Icons.people_outline,
    AppColors.late,
  ),
  SchichtTile(
    '/stoerung',
    'Störungsmeldung',
    Icons.warning_amber_outlined,
    Color(0xFFDE4350),
  ),
  SchichtTile(
    '/linien',
    'Linienübersicht',
    Icons.layers_outlined,
    Color(0xFFF1CD4D),
  ),
  SchichtTile(
    '/statistik',
    'Statistik',
    Icons.bar_chart_outlined,
    AppColors.night,
  ),
  SchichtTile(
    '/nachrichten',
    'Nachrichten',
    Icons.mail_outline,
    Color(0xFF61DB69),
  ),
  SchichtTile(
    '/berichte',
    'Berichte',
    Icons.description_outlined,
    Color(0xFF2582F5),
  ),
  SchichtTile(
    '/leitung',
    'Leitung',
    Icons.event_note_outlined,
    Color(0xFF2582F5),
  ),
  SchichtTile(
    '/urlaub',
    'Urlaub',
    Icons.beach_access_outlined,
    Color(0xFF61DB69),
  ),
  SchichtTile(
    '/krank',
    'Krankmeldung',
    Icons.medical_services_outlined,
    Color(0xFFDE4350),
  ),
  SchichtTile(
    '/entwicklung',
    'Entwickler',
    Icons.build_outlined,
    Color(0xFF2582F5),
  ),
];

class MachineItem {
  final String id;
  final String name;
  final String hall;
  final String status;
  final String operatorName;
  final String photo;
  final double uptime;
  const MachineItem({
    required this.id,
    required this.name,
    required this.hall,
    required this.status,
    required this.operatorName,
    required this.photo,
    required this.uptime,
  });
}

class LineItem {
  final String id;
  final String name;
  final String shift;
  final int jobs;
  final String photo;
  final Color accent;
  const LineItem({
    required this.id,
    required this.name,
    required this.shift,
    required this.jobs,
    required this.photo,
    required this.accent,
  });
}

class ShiftSlot {
  final String week; // e.g. KW 49
  final int weekNumber;
  final int year;
  final String day;
  final String label;
  final String time;
  final String detail;
  final String line;
  final String machine;
  final Color accent;
  final bool mine;
  const ShiftSlot({
    required this.week,
    required this.weekNumber,
    required this.year,
    required this.day,
    required this.label,
    required this.time,
    this.detail = '',
    this.line = '',
    this.machine = '',
    required this.accent,
    this.mine = false,
  });

  ShiftSlot copyWith({
    String? label,
    String? time,
    String? detail,
    String? line,
    String? machine,
    Color? accent,
    bool? mine,
  }) {
    return ShiftSlot(
      week: week,
      weekNumber: weekNumber,
      year: year,
      day: day,
      label: label ?? this.label,
      time: time ?? this.time,
      detail: detail ?? this.detail,
      line: line ?? this.line,
      machine: machine ?? this.machine,
      accent: accent ?? this.accent,
      mine: mine ?? this.mine,
    );
  }
}

String timeForShiftLabel(
  String label, {
  required String earlyTime,
  required String lateTime,
  required String nightTime,
}) {
  return switch (label) {
    'Früh' => earlyTime,
    'Spät' => lateTime,
    'Nacht' => nightTime,
    'Urlaub' => 'Urlaub',
    'Krank' => 'Krank',
    _ => 'Frei',
  };
}

Color accentForShiftLabel(String label) {
  return switch (label) {
    'Früh' => AppColors.early,
    'Spät' => AppColors.late,
    'Nacht' => AppColors.night,
    'Urlaub' => const Color(0xFF61DB69),
    'Krank' => const Color(0xFFDE4350),
    _ => const Color(0xFF98A7BC),
  };
}

const kShiftLabels = ['Früh', 'Spät', 'Nacht', 'Frei', 'Urlaub', 'Krank'];

String nextShiftLabel(String current) {
  final i = kShiftLabels.indexOf(current);
  return kShiftLabels[(i < 0 ? 0 : i + 1) % kShiftLabels.length];
}

const _dayNames = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

DateTime _mondayOfIsoWeek(int year, int week) {
  final jan4 = DateTime(year, 1, 4);
  final week1Monday = jan4.subtract(Duration(days: jan4.weekday - 1));
  return week1Monday.add(Duration(days: (week - 1) * 7));
}

int _isoWeeksInYear(int year) {
  // ISO years have 52 or 53 weeks; Dec 28 is always in the last week.
  final dec28 = DateTime(year, 12, 28);
  final jan4 = DateTime(year, 1, 4);
  final week1Monday = jan4.subtract(Duration(days: jan4.weekday - 1));
  return ((dec28.difference(week1Monday).inDays) ~/ 7) + 1;
}

/// Full-year Schichtkalender: every ISO week, Mo–So, rotating Früh/Spät/Nacht.
List<ShiftSlot> buildAllShiftWeeks({
  int? year,
  String earlyTime = '06:00–14:00',
  String lateTime = '14:00–22:00',
  String nightTime = '20:00–06:00',
}) {
  final y = year ?? DateTime.now().year;
  final weeks = _isoWeeksInYear(y);
  final start = planStartWeek(y);
  final out = <ShiftSlot>[];
  const rotation = ['Früh', 'Spät', 'Nacht'];
  for (var w = start; w <= weeks; w++) {
    final label = rotation[(w - 1) % 3];
    final accent = switch (label) {
      'Früh' => AppColors.early,
      'Spät' => AppColors.late,
      _ => AppColors.night,
    };
    final time = switch (label) {
      'Früh' => earlyTime,
      'Spät' => lateTime,
      _ => nightTime,
    };
    final monday = _mondayOfIsoWeek(y, w);
    final weekLabel = 'KW $w';
    for (var d = 0; d < 7; d++) {
      final date = monday.add(Duration(days: d));
      final isWeekend = d >= 5;
      out.add(
        ShiftSlot(
          week: weekLabel,
          weekNumber: w,
          year: y,
          day: '${_dayNames[d]} ${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.',
          label: label,
          time: time,
          accent: accent,
          mine: !isWeekend,
        ),
      );
    }
  }
  return out;
}

/// First ISO week kept in the plan for a year (2026 starts at KW 49).
int planStartWeek(int year) => year == 2026 ? 49 : 1;

/// Empty year calendar (all Frei) for self-entry.
List<ShiftSlot> buildEmptyShiftWeeks(int year) {
  final weeks = _isoWeeksInYear(year);
  final start = planStartWeek(year);
  final out = <ShiftSlot>[];
  final accent = accentForShiftLabel('Frei');
  for (var w = start; w <= weeks; w++) {
    final monday = _mondayOfIsoWeek(year, w);
    final weekLabel = 'KW $w';
    for (var d = 0; d < 7; d++) {
      final date = monday.add(Duration(days: d));
      out.add(
        ShiftSlot(
          week: weekLabel,
          weekNumber: w,
          year: year,
          day:
              '${_dayNames[d]} ${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.',
          label: 'Frei',
          time: 'Frei',
          detail: '',
          accent: accent,
          mine: false,
        ),
      );
    }
  }
  return out;
}

const kPlanYears = <int>[2026, 2027, 2028, 2029];

List<ShiftSlot> buildEmptyCalendarsForPlanYears() => [
      for (final y in kPlanYears) ...buildEmptyShiftWeeks(y),
    ];

/// Kept for older call sites.
List<ShiftSlot> buildEmptyCalendars2026And2027() =>
    buildEmptyCalendarsForPlanYears();

class ReportItem {
  final String title;
  final String meta;
  final String status;
  final IconData icon;
  const ReportItem({
    required this.title,
    required this.meta,
    required this.status,
    required this.icon,
  });
}

class MessageItem {
  final String from;
  final String preview;
  final String time;
  final bool unread;
  const MessageItem({
    required this.from,
    required this.preview,
    required this.time,
    this.unread = false,
  });
}

class FaultItem {
  final String id;
  final String machine;
  final String title;
  final String priority;
  final String opened;
  const FaultItem({
    required this.id,
    required this.machine,
    required this.title,
    required this.priority,
    required this.opened,
  });
}

/// Empty starter — owner builds machines, faults and more in the app.
class SchichtDemo {
  static const displayName = 'Entwickler';
  static const greeting = 'Guten Morgen';
  static const shiftLabel = 'Nachtschicht';
  static const worked = '0:00 h';
  static const overtime = '0:00 h';
  static const surcharge = '0,00 €';
  static const openFaults = 0;

  static const machines = <MachineItem>[];
  static const lines = <LineItem>[];
  static const plan = <ShiftSlot>[];
  static const reports = <ReportItem>[];
  static const messages = <MessageItem>[];
  static const faults = <FaultItem>[];
  static const weekHours = <double>[0, 0, 0, 0, 0, 0, 0];
  static const weekLabels = <String>['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
}
