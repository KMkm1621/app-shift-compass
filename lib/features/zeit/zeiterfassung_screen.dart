import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/schicht_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class ZeiterfassungScreen extends ConsumerStatefulWidget {
  const ZeiterfassungScreen({super.key});

  @override
  ConsumerState<ZeiterfassungScreen> createState() =>
      _ZeiterfassungScreenState();
}

class _ZeiterfassungScreenState extends ConsumerState<ZeiterfassungScreen> {
  Timer? _uiTick;
  final _dayCtrl = TextEditingController(text: '30.11.2026');
  final _fromCtrl = TextEditingController(text: '11:00');
  final _toCtrl = TextEditingController(text: '17:00');
  final _overtimeCtrl = TextEditingController();
  String? _manualError;

  @override
  void initState() {
    super.initState();
    // Keep digits moving even if provider notifications stall (web preview).
    ref.listenManual<TimeClockState>(timeClockProvider, (prev, next) {
      if (next.running) {
        _ensureUiTick();
      } else {
        _uiTick?.cancel();
        _uiTick = null;
      }
      if (prev == null &&
          next.bankedOvertime > Duration.zero &&
          _overtimeCtrl.text.isEmpty) {
        _overtimeCtrl.text =
            next.bankedOvertimeLabel.replaceAll(' h', '');
      }
    }, fireImmediately: true);
  }

  void _ensureUiTick() {
    if (_uiTick != null) return;
    _uiTick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _uiTick?.cancel();
    _dayCtrl.dispose();
    _fromCtrl.dispose();
    _toCtrl.dispose();
    _overtimeCtrl.dispose();
    super.dispose();
  }

  void _submitManualRange() {
    final err = ref.read(timeClockProvider.notifier).addManualRange(
          _fromCtrl.text,
          _toCtrl.text,
          dayRaw: _dayCtrl.text,
        );
    setState(() => _manualError = err);
    if (err == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Zeitnachtrag gespeichert')),
      );
    }
  }

  void _submitBankedOvertime() {
    final err = ref
        .read(timeClockProvider.notifier)
        .setBankedOvertime(_overtimeCtrl.text);
    setState(() => _manualError = err);
    if (err == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Überstunden gespeichert')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final clock = ref.watch(timeClockProvider);
    final settings = ref.watch(appSettingsProvider);
    final now = ref.watch(wallClockProvider);
    final live = settings.liveEconomics(
      now: now,
      workedElapsed: clock.elapsed,
      segmentStartedAt: clock.startedAt,
      running: clock.running,
    );
    final otMinutes =
        live.overtimeHours.inMinutes + clock.bankedOvertime.inMinutes;
    final otH = otMinutes ~/ 60;
    final otM = otMinutes % 60;
    final otLabel = '$otH:${otM.toString().padLeft(2, '0')} h';
    final colors = AppColors.of(context);

    return SchichtShell(
      currentPath: '/zeit',
      title: 'Zeiterfassung',
      titleIcon: Icons.timer_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              borderColor: colors.primary,
              child: Column(
                children: [
                  Row( // layout-ok
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.circle,
                        size: 8,
                        color: clock.running ? colors.success : colors.muted,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        clock.running ? 'Läuft' : 'Gestoppt',
                        style: TextStyle(color: colors.muted, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    clock.digitalClock,
                    key: ValueKey('clock-${clock.tick}-${clock.digitalClock}'),
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    clock.running
                        ? 'Schicht läuft'
                        : (clock.worked == Duration.zero
                            ? 'Noch nicht gestartet'
                            : 'Pausiert / beendet'),
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () =>
                          ref.read(timeClockProvider.notifier).toggle(),
                      icon: Icon(
                        clock.running ? Icons.stop : Icons.play_arrow,
                      ),
                      label: Text(
                        clock.running ? 'Schicht beenden' : 'Arbeit beginnen',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () {
                        ref.read(timeClockProvider.notifier).reset();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Uhr auf 00:00:00 gesetzt'),
                          ),
                        );
                      },
                      icon: Icon(Icons.restart_alt, color: colors.danger),
                      label: Text(
                        'Uhr zurücksetzen',
                        style: TextStyle(
                          color: colors.danger,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.danger,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: colors.danger.withAlpha(28),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: colors.danger.withAlpha(160)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 1,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Zeit nachtragen',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tag plus Von und Bis — z. B. Mo 30.11. 11:00–17:00.',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  _ClockInput(
                    label: 'Tag',
                    controller: _dayCtrl,
                    hint: '30.11.2026',
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ClockInput(
                          label: 'Von',
                          controller: _fromCtrl,
                          hint: '11:00',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ClockInput(
                          label: 'Bis',
                          controller: _toCtrl,
                          hint: '17:00',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: _submitManualRange,
                      child: const Text('Zeitnachtrag speichern'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Bestehende Überstunden',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Schon angesammelte Überstunden als Std:Min eintragen (z. B. 2:30).',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  _ClockInput(
                    label: 'Überstunden (Std:Min)',
                    controller: _overtimeCtrl,
                    hint: '2:30',
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _submitBankedOvertime,
                      child: const Text('Überstunden speichern'),
                    ),
                  ),
                  if (_manualError != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _manualError!,
                      style: TextStyle(color: colors.danger, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 2,
            child: SchichtPanel(
              child: Column(
                children: [
                  _MetaRow(
                    label: 'Schichtart',
                    value: live.autoActive
                        ? (live.shiftLabel == 'Überstunden'
                            ? 'Überstunden (Schichtende überschritten)'
                            : live.shiftLabel)
                        : 'Zeiten unter Mehr eintragen',
                  ),
                  _MetaRow(
                    label: 'Aktiver Zuschlag',
                    value: live.autoActive
                        ? '${live.nightPercentLabel} · ${live.activeRuleLabel}'
                        : live.nightPercentLabel,
                  ),
                  _MetaRow(
                    label: 'Überstundenzuschlag',
                    value: live.overtimePercentLabel,
                  ),
                  _MetaRow(
                    label: 'Nachtstunden heute',
                    value: live.nightHoursLabel,
                  ),
                  _MetaRow(
                    label: 'Überstunden heute',
                    value: otLabel,
                  ),
                  _MetaRow(
                    label: 'Bestehende Überstunden',
                    value: clock.bankedOvertimeLabel,
                  ),
                  _MetaRow(
                    label: 'Zuschläge heute',
                    value: live.surchargeEuroLabel,
                    last: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 3,
            child: SchichtPanel(
              child: Builder(
                builder: (context) {
                  final settings = ref.watch(appSettingsProvider);
                  final weekDays = clock.weekDayBreakdown();
                  final weekTotal = clock.weekTotalLabel();
                  final weekRange = clock.weekRangeLabel();
                  final ranges = clock.loggedRanges;
                  String hoursLabel(Duration d) =>
                      '${d.inHours}:${(d.inMinutes % 60).toString().padLeft(2, '0')} h';
                  var weekSurcharge = 0.0;
                  final daySurcharges = <double>[
                    for (final d in weekDays)
                      settings.surchargeEuroForDay(
                        day: d.date,
                        ranges: ranges,
                        parseDay: TimeClockNotifier.parseDayPublic,
                      ),
                  ];
                  for (final e in daySurcharges) {
                    weekSurcharge += e;
                  }
                  final sunday = DateTime(2026, 12, 6);
                  final sundayHours = clock
                      .weekDayBreakdown(now: sunday)
                      .last
                      .hours;
                  final sundayEuro = settings.surchargeEuroForDay(
                    day: sunday,
                    ranges: ranges,
                    parseDay: TimeClockNotifier.parseDayPublic,
                    now: sunday,
                  );
                  // Aktiver Sonntagszuschlag 18–00: 105 % auf Stundenlohn.
                  final sundayHit = settings.activeSurchargeAt(
                    DateTime(2026, 12, 6, 20),
                  );
                  final wage = settings.hourlyWage;
                  final zuschlagPct = sundayHit.percent;
                  final zuschlagBruttoJeStd = wage * (zuschlagPct / 100.0);
                  final zuschlagNetJeStd = zuschlagBruttoJeStd *
                      (1 - (sundayHit.taxDeduction.clamp(0, 100) / 100.0));
                  final inklBruttoJeStd = wage + zuschlagBruttoJeStd;
                  final hoursFrac = sundayHours.inMinutes / 60.0;
                  final lohnAnteil = wage * hoursFrac;
                  final gesamtBrutto = lohnAnteil +
                      (zuschlagBruttoJeStd * hoursFrac);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Wochenübersicht',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        weekRange,
                        style: TextStyle(color: colors.muted, fontSize: 13),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colors.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sonntag 06.12.2026',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: colors.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '18:00–00:00 · ${hoursLabel(sundayHours)}',
                              style: TextStyle(
                                color: colors.muted,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              'Aktiver Zuschlag ${zuschlagPct.toStringAsFixed(0)} % · '
                              'Stundenlohn ${formatSurchargeEuro(wage)}',
                              style: TextStyle(
                                color: colors.muted,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Stündlich inkl. Zuschlag ${formatSurchargeEuro(inklBruttoJeStd)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                                color: colors.primary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'davon Zuschlag ${formatSurchargeEuro(zuschlagBruttoJeStd)}/h '
                              '(nach Schätzung ${formatSurchargeEuro(zuschlagNetJeStd)}/h)',
                              style: TextStyle(
                                color: colors.muted,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Zuschlag gesamt ${formatSurchargeEuro(sundayEuro)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: colors.ink,
                              ),
                            ),
                            Text(
                              'Lohn + Zuschlag brutto ${formatSurchargeEuro(gesamtBrutto)}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: colors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < weekDays.length; i++) ...[
                        _MetaRow(
                          label: weekDays[i].label,
                          value: hoursLabel(weekDays[i].hours),
                          last: false,
                        ),
                        _MetaRow(
                          label:
                              'Zuschläge ${weekDays[i].label.split(' ').first}',
                          value: formatSurchargeEuro(daySurcharges[i]),
                          last: false,
                        ),
                      ],
                      const SizedBox(height: 4),
                      _MetaRow(
                        label: 'Zuschläge Woche',
                        value: formatSurchargeEuro(weekSurcharge),
                        last: false,
                      ),
                      _MetaRow(
                        label: 'Wochenarbeitszeit',
                        value: weekTotal,
                        last: true,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 4,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Stempel & Nachträge',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      if (clock.stamps.isNotEmpty)
                        TextButton(
                          onPressed: () => ref
                              .read(timeClockProvider.notifier)
                              .clearStamps(),
                          child: Text(
                            'Alle löschen',
                            style: TextStyle(color: colors.danger),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (clock.loggedRanges.isNotEmpty) ...[
                    for (final r in clock.loggedRanges.reversed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    r.day.isEmpty
                                        ? '${r.from}–${r.to}'
                                        : '${r.day}: ${r.from}–${r.to}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${r.span.inHours}:${(r.span.inMinutes % 60).toString().padLeft(2, '0')} h',
                                  style: TextStyle(
                                    color: colors.muted,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () {
                                  ref
                                      .read(timeClockProvider.notifier)
                                      .removeRange(
                                        day: r.day,
                                        from: r.from,
                                        to: r.to,
                                        span: r.span,
                                      );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Zeit gelöscht'),
                                    ),
                                  );
                                },
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: colors.danger,
                                ),
                                label: Text(
                                  'Löschen',
                                  style: TextStyle(
                                    color: colors.danger,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(48, 48),
                                  foregroundColor: colors.danger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    _MetaRow(
                      label: 'Summe Nachträge / Stempel',
                      value: clock.loggedTotalLabel,
                      last: true,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (clock.stamps.isEmpty)
                    Text(
                      'Noch keine Einträge. Stempel oben starten oder Zeit nachtragen.',
                      style: TextStyle(color: colors.muted, fontSize: 13),
                    ),
                  if (clock.unpairedStamps.isNotEmpty) ...[
                    if (clock.loggedRanges.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Offene Stempel',
                        style: TextStyle(
                          color: colors.muted,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ],
                  for (final entry in clock.unpairedStamps.reversed)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                entry.isCome ? Icons.login : Icons.logout,
                                color: colors.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(entry.displayLabel)),
                              Text(
                                entry.time,
                                style: TextStyle(
                                  color: colors.muted,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                ref
                                    .read(timeClockProvider.notifier)
                                    .removeStamp(
                                      id: entry.id,
                                      time: entry.time,
                                      label: entry.label,
                                      day: entry.day,
                                    );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Eintrag gelöscht'),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.delete_outline,
                                color: colors.danger,
                              ),
                              label: Text(
                                'Löschen',
                                style: TextStyle(
                                  color: colors.danger,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                minimumSize: const Size(48, 48),
                                foregroundColor: colors.danger,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 88),
        ],
      ),
    );

  }
}

class _ClockInput extends StatelessWidget {
  const _ClockInput({
    required this.label,
    required this.controller,
    required this.hint,
  });

  final String label;
  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: colors.muted, fontSize: 12)),
        const SizedBox(height: 4),
        SizedBox(
          height: 52,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.datetime,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 14,
              ),
              filled: true,
              fillColor: colors.surface.withAlpha(180),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    this.last = false,
  });

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: colors.muted)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
