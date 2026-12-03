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
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        title: const Text('Linie anlegen'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'z. B. Linie 1 · Offset',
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
    ref.read(linesCatalogProvider.notifier).add(
          LineItem(
            id: 'l-${DateTime.now().millisecondsSinceEpoch}',
            name: name,
            shift: 'Spät',
            jobs: 0,
            photo: 'assets/images/sourced/linien/l1.jpg',
            accent: AppColors.late,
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
            LayoutBuilder(
              builder: (context, constraints) {
                final width = (constraints.maxWidth - 12) / 2;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (var i = 0; i < lines.length; i++)
                      SizedBox(
                        width: width,
                        child: AppReveal(
                          index: 1 + i,
                          child: _LineCard(item: lines[i]),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.item});

  final LineItem item;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      onTap: () {},
      child: Container(
        decoration: BoxDecoration(
          color: item.accent.withAlpha(28),
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.asset(
                item.photo,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: colors.secondaryContainer,
                  child: Icon(Icons.layers_outlined, color: colors.primary),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${item.shift} · ${item.jobs} Aufträge',
                    style: TextStyle(color: colors.muted, fontSize: 12),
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
