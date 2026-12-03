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
    super.dispose();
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
                    value: live.overtimeHoursLabel,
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
            index: 2,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Heute',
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
                            'Einträge löschen',
                            style: TextStyle(color: colors.danger),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (clock.stamps.isEmpty)
                    Text(
                      'Noch keine Einträge.',
                      style: TextStyle(color: colors.muted),
                    ),
                  for (final entry in clock.stamps.reversed)
                    AppPressable(
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Icon(
                              entry.isCome ? Icons.login : Icons.logout,
                              color: colors.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(entry.label)),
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
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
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
