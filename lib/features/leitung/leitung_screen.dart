import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../motion/app_motion.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../motion/app_status_button.dart';
import '../../providers/access_provider.dart';
import '../../providers/besprechung_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

/// Leitung — Besprechungs-Termine anlegen und verwalten.
class LeitungScreen extends ConsumerStatefulWidget {
  const LeitungScreen({super.key});

  @override
  ConsumerState<LeitungScreen> createState() => _LeitungScreenState();
}

class _LeitungScreenState extends ConsumerState<LeitungScreen> {
  final _title = TextEditingController();
  final _place = TextEditingController();
  final _participants = TextEditingController();
  final _note = TextEditingController();
  DateTime? _date;
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 10, minute: 0);
  ActionStatus _status = ActionStatus.idle;

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _participants.dispose();
    _note.dispose();
    super.dispose();
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return 'Datum wählen';
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      helpText: 'Besprechungstermin',
    );
    if (picked == null) return;
    setState(() => _date = DateTime(picked.year, picked.month, picked.day));
  }

  Future<void> _pickStart() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _start,
      helpText: 'Beginn',
    );
    if (picked == null) return;
    setState(() {
      _start = picked;
      final startM = picked.hour * 60 + picked.minute;
      final endM = _end.hour * 60 + _end.minute;
      if (endM <= startM) {
        final next = startM + 60;
        _end = TimeOfDay(hour: (next ~/ 60) % 24, minute: next % 60);
      }
    });
  }

  Future<void> _pickEnd() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _end,
      helpText: 'Ende',
    );
    if (picked == null) return;
    setState(() => _end = picked);
  }

  Future<void> _submit() async {
    final account = ref.read(accessAccountProvider);
    final date = _date;
    if (account == null || date == null || _title.text.trim().isEmpty) return;
    setState(() => _status = ActionStatus.loading);
    final item = ref.read(besprechungProvider.notifier).add(
          title: _title.text,
          date: date,
          startTime: _fmtTime(_start),
          endTime: _fmtTime(_end),
          place: _place.text,
          participants: _participants.text,
          note: _note.text,
          createdBy: account.displayName,
        );
    if (!mounted) return;
    if (item == null) {
      setState(() => _status = ActionStatus.idle);
      return;
    }
    setState(() {
      _status = ActionStatus.done;
      _title.clear();
      _place.clear();
      _participants.clear();
      _note.clear();
      _date = null;
      _start = const TimeOfDay(hour: 9, minute: 0);
      _end = const TimeOfDay(hour: 10, minute: 0);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Besprechungstermin gespeichert')),
    );
    await Future<void>.delayed(AppMotion.xl);
    if (mounted) setState(() => _status = ActionStatus.idle);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final state = ref.watch(besprechungProvider);
    final upcoming = state.upcoming;
    final past = state.past;
    final canSave =
        _date != null && _title.text.trim().isNotEmpty && _status == ActionStatus.idle;

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Leitung',
      titleIcon: Icons.event_note_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: Text(
              'Besprechungstermine für die Leitung — Datum, Uhrzeit und Teilnehmer festlegen.',
              style: TextStyle(color: colors.muted, fontSize: 14, height: 1.35),
            ),
          ),
          const SizedBox(height: 14),
          AppReveal(
            index: 1,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Neuen Termin anlegen',
                    style: TextStyle(
                      color: colors.ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _title,
                    decoration: const InputDecoration(
                      labelText: 'Thema',
                      hintText: 'z. B. Schichtübergabe KW 50',
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDate,
                          icon: const Icon(Icons.calendar_today_outlined, size: 16),
                          label: Text(_fmtDate(_date)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _pickStart,
                          child: Text('Beginn ${_fmtTime(_start)}'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _pickEnd,
                          child: Text('Ende ${_fmtTime(_end)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _place,
                    decoration: const InputDecoration(
                      labelText: 'Ort',
                      hintText: 'z. B. Besprechungsraum Halle 2',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _participants,
                    decoration: const InputDecoration(
                      labelText: 'Teilnehmer',
                      hintText: 'Namen oder Rollen',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notiz',
                      hintText: 'Agenda oder Hinweise',
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppStatusButton(
                    label: 'Termin speichern',
                    status: _status,
                    onPressed: canSave ? _submit : null,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          AppReveal(
            index: 2,
            child: Text(
              'Kommende Termine (${upcoming.length})',
              style: TextStyle(
                color: colors.ink,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (upcoming.isEmpty)
            AppReveal(
              index: 3,
              child: SchichtPanel(
                child: Text(
                  'Noch keine kommenden Besprechungen.',
                  style: TextStyle(color: colors.muted, fontSize: 14),
                ),
              ),
            )
          else
            for (var i = 0; i < upcoming.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppReveal(
                  index: 3 + i,
                  child: _TerminCard(
                    item: upcoming[i],
                    onDelete: () => ref
                        .read(besprechungProvider.notifier)
                        .remove(upcoming[i].id),
                  ),
                ),
              ),
          if (past.isNotEmpty) ...[
            const SizedBox(height: 10),
            AppReveal(
              index: 20,
              child: Text(
                'Vergangene Termine',
                style: TextStyle(
                  color: colors.ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < past.take(5).length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppReveal(
                  index: 21 + i,
                  child: _TerminCard(
                    item: past[i],
                    muted: true,
                    onDelete: () => ref
                        .read(besprechungProvider.notifier)
                        .remove(past[i].id),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _TerminCard extends StatelessWidget {
  const _TerminCard({
    required this.item,
    required this.onDelete,
    this.muted = false,
  });

  final BesprechungTermin item;
  final VoidCallback onDelete;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return SchichtPanel(
      borderColor: muted ? colors.line : colors.primary.withAlpha(90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.event_outlined,
                color: muted ? colors.muted : colors.primary,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: muted ? colors.muted : colors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.dateLabel} · ${item.timeLabel}',
                      style: TextStyle(color: colors.muted, fontSize: 13),
                    ),
                    if (item.place.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.place,
                        style: TextStyle(color: colors.muted, fontSize: 12),
                      ),
                    ],
                    if (item.participants.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Teilnehmer: ${item.participants}',
                        style: TextStyle(color: colors.muted, fontSize: 12),
                      ),
                    ],
                    if (item.note.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        item.note,
                        style: TextStyle(color: colors.ink, fontSize: 13),
                      ),
                    ],
                  ],
                ),
              ),
              AppPressable(
                onTap: onDelete,
                child: Icon(Icons.delete_outline, color: colors.muted, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
