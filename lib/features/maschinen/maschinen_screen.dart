import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/schicht_models.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_progress.dart';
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
    final hallCtrl = TextEditingController(text: 'Halle A');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        title: const Text('Maschine hinzufügen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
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
              controller: hallCtrl,
              decoration: const InputDecoration(labelText: 'Halle / Bereich'),
            ),
          ],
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
            hall: hallCtrl.text.trim().isEmpty ? 'Halle' : hallCtrl.text.trim(),
            status: 'Läuft',
            operatorName: '—',
            photo: 'assets/images/sourced/maschinen/m1.jpg',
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

  Color _statusColor(AppColors colors) {
    switch (item.status) {
      case 'Läuft':
        return colors.success;
      case 'Wartung':
        return colors.warning;
      default:
        return colors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accent = _statusColor(colors);
    return AppPressable(
      onTap: () {},
      child: SchichtPanel(
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                item.photo,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 72,
                  height: 72,
                  color: colors.secondaryContainer,
                  child: Icon(
                    Icons.precision_manufacturing,
                    color: colors.primary,
                  ),
                ),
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
                  const SizedBox(height: 2),
                  Text(
                    '${item.hall} · ${item.operatorName}',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withAlpha(36),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          item.status,
                          style: TextStyle(
                            color: accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      AppProgressRing(
                        value: item.uptime,
                        size: 28,
                        stroke: 3,
                        color: accent,
                        track: colors.line,
                      ),
                      IconButton(
                        onPressed: onDelete,
                        icon: Icon(Icons.delete_outline, color: colors.muted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
