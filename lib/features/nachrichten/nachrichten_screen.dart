import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/schicht_models.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/catalog_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class NachrichtenScreen extends ConsumerWidget {
  const NachrichtenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final messages = ref.watch(messagesCatalogProvider);
    final unread = messages.where((m) => m.unread).length;

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Nachrichten',
      titleIcon: Icons.mail_outline,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: Text(
              messages.isEmpty
                  ? 'Noch keine Nachrichten'
                  : '$unread ungelesen',
              style: TextStyle(color: colors.muted),
            ),
          ),
          const SizedBox(height: 16),
          if (messages.isEmpty)
            AppReveal(
              index: 1,
              child: SchichtPanel(
                child: Text(
                  'Der Posteingang ist leer. Nachrichten erscheinen hier, sobald das Team schreibt.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.muted),
                ),
              ),
            )
          else
            for (var i = 0; i < messages.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppReveal(
                  index: 1 + i,
                  child: _MessageRow(item: messages[i]),
                ),
              ),
        ],
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.item});

  final MessageItem item;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return AppPressable(
      onTap: () {},
      child: SchichtPanel(
        borderColor: item.unread ? colors.primary : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: colors.primary.withAlpha(40),
              child: Text(
                item.from.isEmpty ? '?' : item.from.characters.first,
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.from,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    item.preview,
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            Text(
              item.time,
              style: TextStyle(color: colors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
