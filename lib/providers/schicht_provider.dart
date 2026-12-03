import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';

class StampEntry {
  final String time;
  final String label;
  final bool isCome;

  const StampEntry({
    required this.time,
    required this.label,
    required this.isCome,
  });
}

class TimeClockState {
  final bool running;
  final Duration worked;
  final DateTime? startedAt;
  final List<StampEntry> stamps;
  final String? beginLabel;
  /// Bumps every second while running so listeners rebuild.
  final int tick;

  const TimeClockState({
    this.running = false,
    this.worked = Duration.zero,
    this.startedAt,
    this.stamps = const [],
    this.beginLabel,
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

  TimeClockState copyWith({
    bool? running,
    Duration? worked,
    DateTime? startedAt,
    List<StampEntry>? stamps,
    String? beginLabel,
    int? tick,
    bool clearStart = false,
  }) {
    return TimeClockState(
      running: running ?? this.running,
      worked: worked ?? this.worked,
      startedAt: clearStart ? null : (startedAt ?? this.startedAt),
      stamps: stamps ?? this.stamps,
      beginLabel: beginLabel ?? this.beginLabel,
      tick: tick ?? this.tick,
    );
  }
}

String _clockNow() {
  final n = DateTime.now();
  return '${n.hour.toString().padLeft(2, '0')}:${n.minute.toString().padLeft(2, '0')}';
}

class TimeClockNotifier extends StateNotifier<TimeClockState> {
  TimeClockNotifier() : super(const TimeClockState());

  Timer? _tick;

  void _startTick() {
    _tick?.cancel();
    void pulse() {
      if (!state.running) {
        _stopTick();
        return;
      }
      state = state.copyWith(tick: state.tick + 1);
    }

    // Immediate first pulse so 00:00:00 → live elapsed starts updating now.
    pulse();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => pulse());
  }

  void _stopTick() {
    _tick?.cancel();
    _tick = null;
  }

  @override
  void dispose() {
    _stopTick();
    super.dispose();
  }

  void start() {
    final time = _clockNow();
    state = state.copyWith(
      running: true,
      startedAt: DateTime.now(),
      beginLabel: state.beginLabel ?? time,
      stamps: [
        ...state.stamps,
        StampEntry(time: time, label: 'Kommen', isCome: true),
      ],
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
    state = TimeClockState(
      running: false,
      worked: worked,
      stamps: [
        ...state.stamps,
        StampEntry(time: time, label: 'Gehen', isCome: false),
      ],
      beginLabel: state.beginLabel,
      tick: state.tick + 1,
    );
  }

  void toggle() {
    if (state.running) {
      stop();
    } else {
      start();
    }
  }

  /// Delete stamp history only — Kommen/Gehen stays available.
  void clearStamps() {
    state = state.copyWith(stamps: const []);
  }

  /// Reset clock to 00:00:00 — stamp entries stay.
  void reset() {
    _stopTick();
    state = TimeClockState(
      running: false,
      worked: Duration.zero,
      stamps: state.stamps,
      beginLabel: state.beginLabel,
      tick: state.tick + 1,
    );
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
