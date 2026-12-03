import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/schicht_models.dart';
import '../../motion/app_motion.dart';
import '../../motion/app_reveal.dart';
import '../../motion/app_status_button.dart';
import '../../providers/access_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/urlaub_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class UrlaubScreen extends ConsumerStatefulWidget {
  const UrlaubScreen({super.key});

  @override
  ConsumerState<UrlaubScreen> createState() => _UrlaubScreenState();
}

class _UrlaubScreenState extends ConsumerState<UrlaubScreen> {
  DateTime? _from;
  DateTime? _to;
  final _note = TextEditingController();
  ActionStatus _status = ActionStatus.idle;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickFrom() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _from ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      helpText: 'Urlaub von',
    );
    if (picked == null) return;
    setState(() {
      _from = DateTime(picked.year, picked.month, picked.day);
      if (_to != null && _to!.isBefore(_from!)) _to = _from;
    });
  }

  Future<void> _pickTo() async {
    final now = DateTime.now();
    final start = _from ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: _to ?? start,
      firstDate: start,
      lastDate: DateTime(now.year + 2),
      helpText: 'Urlaub bis',
    );
    if (picked == null) return;
    setState(() {
      _to = DateTime(picked.year, picked.month, picked.day);
    });
  }

  String _fmt(DateTime? d) {
    if (d == null) return 'Datum wählen';
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }

  Future<void> _submit() async {
    final account = ref.read(accessAccountProvider);
    final from = _from;
    final to = _to;
    if (account == null || from == null || to == null) return;
    setState(() => _status = ActionStatus.loading);
    final req = ref.read(urlaubProvider.notifier).submit(
          email: account.email,
          name: account.displayName,
          from: from,
          to: to,
          note: _note.text,
        );
    if (!mounted) return;
    if (req == null) {
      setState(() => _status = ActionStatus.idle);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte Zeitraum prüfen')),
      );
      return;
    }
    setState(() {
      _status = ActionStatus.done;
      _from = null;
      _to = null;
      _note.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Urlaubsantrag gesendet')),
    );
    await Future<void>.delayed(AppMotion.xl);
    if (mounted) setState(() => _status = ActionStatus.idle);
  }

  void _applyToPlan(VacationRequest req) {
    ref.read(planCatalogProvider.notifier).markVacationRange(
          from: req.from,
          to: req.to,
          year: req.from.year,
        );
  }

  Future<void> _decide(VacationRequest req, VacationStatus next) async {
    final updated =
        ref.read(urlaubProvider.notifier).setStatus(req.id, next);
    if (updated != null && next == VacationStatus.genehmigt) {
      _applyToPlan(updated);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          next == VacationStatus.genehmigt
              ? 'Urlaub genehmigt und im Schichtplan eingetragen'
              : 'Antrag abgelehnt',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final account = ref.watch(accessAccountProvider);
    final urlaub = ref.watch(urlaubProvider);
    final email = account?.email ?? '';
    final remaining = urlaub.remainingFor(email);
    final mine = urlaub.forEmail(email);
    final canManage = account?.role == AccessRole.entwickler ||
        account?.role == AccessRole.leitung ||
        account?.role == AccessRole.schichtfuehrer;
    final pending = urlaub.pending;

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Urlaub',
      titleIcon: Icons.beach_access_outlined,
      showBottomNav: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              borderColor: colors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Resturlaub',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$remaining von ${urlaub.allowance} Tagen',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Genehmigte Tage werden vom Kontingent abgezogen.',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                  if (canManage) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Jahresanspruch',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          onPressed: () => ref
                              .read(urlaubProvider.notifier)
                              .setAllowance(urlaub.allowance - 1),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text(
                          '${urlaub.allowance}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          onPressed: () => ref
                              .read(urlaubProvider.notifier)
                              .setAllowance(urlaub.allowance + 1),
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ],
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
                    'Urlaub beantragen',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickFrom,
                          icon: const Icon(Icons.event),
                          label: Text(_fmt(_from)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickTo,
                          icon: const Icon(Icons.event_available),
                          label: Text(_fmt(_to)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _note,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Hinweis (optional)',
                      hintText: 'z. B. Familienurlaub',
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppStatusButton(
                    status: _status,
                    label: 'Antrag senden',
                    doneLabel: 'Gesendet',
                    onPressed: (_from != null && _to != null)
                        ? () { _submit(); }
                        : null,
                  ),
                ],
              ),
            ),
          ),
          if (canManage && pending.isNotEmpty) ...[
            const SizedBox(height: 16),
            AppReveal(
              index: 2,
              child: SchichtPanel(
                borderColor: colors.warning,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offene Anträge (${pending.length})',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final req in pending) ...[
                      _RequestCard(
                        req: req,
                        colors: colors,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  _decide(req, VacationStatus.abgelehnt),
                              child: const Text('Ablehnen'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  _decide(req, VacationStatus.genehmigt),
                              child: const Text('Genehmigen'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          AppReveal(
            index: 3,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Meine Anträge',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  if (mine.isEmpty)
                    Text(
                      'Noch keine Anträge.',
                      style: TextStyle(color: colors.muted),
                    )
                  else
                    for (final req in mine) ...[
                      _RequestCard(req: req, colors: colors),
                      const SizedBox(height: 8),
                    ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.req,
    required this.colors,
    this.trailing,
  });

  final VacationRequest req;
  final AppColors colors;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tone = switch (req.status) {
      VacationStatus.offen => colors.warning,
      VacationStatus.genehmigt => colors.success,
      VacationStatus.abgelehnt => colors.danger,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tone.withAlpha(28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tone.withAlpha(140)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  req.rangeLabel,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                req.statusLabel,
                style: TextStyle(
                  color: tone,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${req.name} · ${req.days} Tag${req.days == 1 ? '' : 'e'}',
            style: TextStyle(color: colors.muted, fontSize: 12),
          ),
          if (req.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(req.note, style: const TextStyle(fontSize: 13)),
          ],
          if (trailing != null) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: trailing!),
          ],
        ],
      ),
    );
  }
}
