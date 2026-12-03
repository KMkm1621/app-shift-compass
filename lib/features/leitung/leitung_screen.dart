import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/schicht_models.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/catalog_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

/// Leitung — empty / fault queue matching the attached night-floor mock.
class LeitungScreen extends ConsumerWidget {
  const LeitungScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final faults = ref.watch(faultsCatalogProvider);

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Leitung',
      titleIcon: Icons.verified_user_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              borderColor: faults.isEmpty ? colors.line : colors.warning,
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_outlined,
                    color: colors.warning,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      faults.isEmpty
                          ? 'Keine offenen Störungen — Halle ist ruhig.'
                          : '${faults.length} offene Störungen in deiner Halle',
                      style: TextStyle(
                        color: colors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (faults.isEmpty)
            AppReveal(
              index: 1,
              child: SchichtPanel(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
                child: Column(
                  children: [
                    Text(
                      'Noch keine Störungen gemeldet. Du kannst sie unter „Störung melden“ anlegen.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 14,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppPressable(
                      onTap: () => context.push('/stoerung'),
                      child: Text(
                        'Störung melden',
                        style: TextStyle(
                          color: colors.primaryText,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            for (var i = 0; i < faults.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppReveal(
                  index: 1 + i,
                  child: _FaultCard(
                    item: faults[i],
                    onClose: () => ref
                        .read(faultsCatalogProvider.notifier)
                        .remove(faults[i].id),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _FaultCard extends StatelessWidget {
  const _FaultCard({required this.item, required this.onClose});

  final FaultItem item;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      onTap: () {},
      child: SchichtPanel(
        child: Row(
          children: [
            Icon(Icons.warning_amber_outlined, color: colors.warning),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.machine} · ${item.priority} · ${item.opened}',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onClose, child: const Text('Schließen')),
          ],
        ),
      ),
    );
  }
}
