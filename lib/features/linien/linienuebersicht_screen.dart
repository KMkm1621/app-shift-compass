import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/schicht_models.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/catalog_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class LinienuebersichtScreen extends ConsumerStatefulWidget {
  const LinienuebersichtScreen({super.key});

  @override
  ConsumerState<LinienuebersichtScreen> createState() =>
      _LinienuebersichtScreenState();
}

class _LinienuebersichtScreenState
    extends ConsumerState<LinienuebersichtScreen> {
  Future<void> _addLine() async {
    final colors = AppColors.of(context);
    final nameCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        title: const Text('Linie anlegen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Name',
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
    final accent = AppColors.of(context).primary;
    ref.read(linesCatalogProvider.notifier).add(
          LineItem(
            id: 'l-${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            shift: noteCtrl.text.trim(),
            jobs: 0,
            photo: '',
            accent: accent,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final lines = ref.watch(linesCatalogProvider);

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Linienübersicht',
      titleIcon: Icons.layers_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: FilledButton.icon(
              onPressed: _addLine,
              icon: const Icon(Icons.add),
              label: const Text('Linie hinzufügen'),
            ),
          ),
          const SizedBox(height: 16),
          if (lines.isEmpty)
            AppReveal(
              index: 1,
              child: SchichtPanel(
                child: Text(
                  'Noch keine Linien. Lege die erste Produktionslinie an.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.muted),
                ),
              ),
            )
          else
            for (var i = 0; i < lines.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppReveal(
                  index: 1 + i,
                  child: _LineCard(
                    item: lines[i],
                    onDelete: () => ref
                        .read(linesCatalogProvider.notifier)
                        .remove(lines[i].id),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.item, required this.onDelete});

  final LineItem item;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final note = item.shift.trim();
    return AppPressable(
      onTap: () {},
      child: SchichtPanel(
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.layers_outlined, color: colors.primary),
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
                  if (note.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      note,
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
