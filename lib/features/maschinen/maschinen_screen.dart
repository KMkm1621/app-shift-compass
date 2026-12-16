import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/schicht_models.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/catalog_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class MaschinenScreen extends ConsumerStatefulWidget {
  const MaschinenScreen({super.key});

  @override
  ConsumerState<MaschinenScreen> createState() => _MaschinenScreenState();
}

class _MaschinenScreenState extends ConsumerState<MaschinenScreen> {
  Future<void> _addMachine() async {
    final colors = AppColors.of(context);
    final nameCtrl = TextEditingController();
    final lineCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        title: const Text('Maschine hinzufügen'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  hintText: 'z. B. Heidelberg XL 106',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: lineCtrl,
                decoration: const InputDecoration(
                  labelText: 'Linie',
                  hintText: 'z. B. Linie 1',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Notiz (frei)',
                  hintText: 'Beliebig belegbar',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final name = nameCtrl.text.trim();
    if (name.isEmpty) return;
    final id = 'm-${DateTime.now().millisecondsSinceEpoch}';
    ref.read(machinesCatalogProvider.notifier).add(
          MachineItem(
            id: id,
            name: name,
            hall: lineCtrl.text.trim(),
            status: '',
            operatorName: noteCtrl.text.trim(),
            photo: '',
            uptime: 1,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final machines = ref.watch(machinesCatalogProvider);

    return SchichtShell(
      currentPath: '/maschinen',
      title: 'Maschinen',
      titleIcon: Icons.settings_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _addMachine,
                icon: const Icon(Icons.add),
                label: const Text('Maschine hinzufügen'),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (machines.isEmpty)
            AppReveal(
              index: 1,
              child: SchichtPanel(
                child: Text(
                  'Noch keine Maschinen. Tippen Sie oben auf „Maschine hinzufügen“.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.ink, fontSize: 14),
                ),
              ),
            )
          else
            for (var i = 0; i < machines.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppReveal(
                  index: 1 + i,
                  child: _MachineCard(
                    item: machines[i],
                    onDelete: () => ref
                        .read(machinesCatalogProvider.notifier)
                        .remove(machines[i].id),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _MachineCard extends StatelessWidget {
  const _MachineCard({required this.item, required this.onDelete});

  final MachineItem item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final subtitleParts = <String>[
      if (item.hall.trim().isNotEmpty) item.hall.trim(),
      if (item.operatorName.trim().isNotEmpty) item.operatorName.trim(),
    ];
    return AppPressable(
      onTap: () {},
      child: SchichtPanel(
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.precision_manufacturing,
                color: colors.primary,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (subtitleParts.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitleParts.join(' · '),
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
