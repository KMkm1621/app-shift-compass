import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../assets/app_assets.dart';
import '../../models/schicht_models.dart';
import '../../motion/app_motion.dart';
import '../../motion/app_reveal.dart';
import '../../motion/app_status_button.dart';
import '../../motion/app_success.dart';
import '../../providers/catalog_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class StoerungMeldenScreen extends ConsumerStatefulWidget {
  const StoerungMeldenScreen({super.key});

  @override
  ConsumerState<StoerungMeldenScreen> createState() =>
      _StoerungMeldenScreenState();
}

class _StoerungMeldenScreenState extends ConsumerState<StoerungMeldenScreen> {
  String? _machine;
  String _priority = 'Mittel';
  final _note = TextEditingController();
  String? _photo;
  ActionStatus _status = ActionStatus.idle;
  bool _done = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final machine = _machine;
    if (machine == null) return;
    setState(() => _status = ActionStatus.loading);
    await Future<void>.delayed(AppMotion.lg);
    if (!mounted) return;
    final now = TimeOfDay.now();
    final opened =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    ref.read(faultsCatalogProvider.notifier).add(
          FaultItem(
            id: 'S-${DateTime.now().millisecondsSinceEpoch}',
            machine: machine,
            title: _note.text.trim().isEmpty
                ? 'Störung gemeldet'
                : _note.text.trim(),
            priority: _priority,
            opened: opened,
          ),
        );
    setState(() {
      _status = ActionStatus.done;
      _done = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final machines = ref.watch(machinesCatalogProvider);
    final photos = AppAssets.machinePhotos;

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Störungsmeldung',
      titleIcon: Icons.warning_amber_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_done)
            AppReveal(
              index: 0,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    AppSuccess(color: colors.primary),
                    const SizedBox(height: 12),
                    const Text(
                      'Meldung ist bei der Leitung angekommen.',
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () => context.push('/leitung'),
                      child: const Text('Zur Störungsübersicht'),
                    ),
                  ],
                ),
              ),
            ),
          if (machines.isEmpty)
            AppReveal(
              index: 1,
              child: SchichtPanel(
                child: Column(
                  children: [
                    Text(
                      'Zuerst eine Maschine anlegen — dann kannst du Störungen melden.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.muted),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.go('/maschinen'),
                      child: const Text('Zu Maschinen'),
                    ),
                  ],
                ),
              ),
            )
          else
            AppReveal(
              index: 1,
              child: SchichtPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Maschine', style: TextStyle(color: colors.muted)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 40,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: machines.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final m = machines[i];
                          return ChoiceChip(
                            label: Text(
                              m.name,
                              style: const TextStyle(fontSize: 12),
                            ),
                            selected: _machine == m.name,
                            onSelected: (_) =>
                                setState(() => _machine = m.name),
                            selectedColor: colors.primary.withAlpha(60),
                            backgroundColor: colors.secondaryContainer,
                            labelStyle: TextStyle(color: colors.ink),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Priorität', style: TextStyle(color: colors.muted)),
                    const SizedBox(height: 8),
                    SchichtSegmented(
                      options: const ['Niedrig', 'Mittel', 'Hoch'],
                      value: _priority,
                      onChanged: (v) => setState(() => _priority = v),
                    ),
                    const SizedBox(height: 16),
                    Text('Foto (optional)', style: TextStyle(color: colors.muted)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 72,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: photos.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final path = photos[i];
                          final selected = _photo == path;
                          return GestureDetector(
                            onTap: () => setState(
                              () => _photo = selected ? null : path,
                            ),
                            child: Container(
                              width: 72,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected
                                      ? colors.primary
                                      : colors.line,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(path, fit: BoxFit.cover),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _note,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Beschreibung',
                        hintText: 'Was ist passiert?',
                      ),
                    ),
                    const SizedBox(height: 20),
                    AppStatusButton(
                      status: _status,
                      label: 'Störung senden',
                      doneLabel: 'Gesendet',
                      onPressed: _machine == null || _status != ActionStatus.idle
                          ? () {}
                          : _submit,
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
