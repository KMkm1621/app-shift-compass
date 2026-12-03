import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/access_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class EntwicklerScreen extends ConsumerWidget {
  const EntwicklerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final access = ref.watch(accessProvider);
    final account = access.account;
    final isDev = account?.role == AccessRole.entwickler;
    final invites = access.visibleInvites;
    final openDev = invites
        .where((i) => !i.used && i.role == AccessRole.entwickler)
        .toList();
    final owner = access.users.values.cast<ManagedUser?>().firstWhere(
          (u) => u!.isProtectedDeveloper,
          orElse: () => null,
        );
    final starterOpen = access.builtinDeveloperInviteActive;

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Entwickler',
      titleIcon: Icons.build_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              borderColor: colors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Entwickler-Zugang',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    starterOpen
                        ? 'Noch offen — Code einmal unter Anmelden → Einladung einlösen.'
                        : 'Bereits eingerichtet — Anmeldung mit E-Mail und Passwort.',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.primary.withAlpha(28),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.primary.withAlpha(120)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Einladungscode',
                          style: TextStyle(
                            color: colors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        SelectableText(
                          kDeveloperInvite,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 22,
                            letterSpacing: 0.6,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Alternativ: „SZ Entwicklung“',
                          style: TextStyle(color: colors.muted, fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            FilledButton.tonal(
                              onPressed: () {
                                Clipboard.setData(
                                  ClipboardData(
                                    text:
                                        '$kDeveloperInvite\n/anmelden?invite=$kDeveloperInvite',
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Entwickler-Code kopiert',
                                    ),
                                  ),
                                );
                              },
                              child: const Text('Code kopieren'),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                starterOpen
                                    ? 'Status: offen'
                                    : 'Status: benutzt',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: starterOpen
                                      ? colors.success
                                      : colors.muted,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (owner != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Universal-Konto',
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      owner.displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      owner.email,
                      style: TextStyle(color: colors.muted, fontSize: 13),
                    ),
                  ] else if (isDev && account != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Angemeldet als',
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      account.displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      account.email,
                      style: TextStyle(color: colors.muted, fontSize: 13),
                    ),
                  ],
                  if (!isDev) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Einladungen erzeugen kannst du nur als Entwickler.',
                      style: TextStyle(color: colors.muted, fontSize: 13),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isDev) ...[
            const SizedBox(height: 16),
            AppReveal(
              index: 1,
              child: SchichtPanel(
                child: _InviteCreatePanel(
                  onCreated: (ticket) {
                    Clipboard.setData(
                      ClipboardData(
                        text: '${ticket.token}\n${ticket.sharePath}',
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '${ticket.personName ?? ticket.roleLabel} · ${ticket.token} kopiert',
                        ),
                      ),
                    );
                  },
                  onError: (msg) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(msg)),
                    );
                  },
                ),
              ),
            ),
            if (invites.isNotEmpty) ...[
              const SizedBox(height: 16),
              AppReveal(
                index: 2,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: colors.surface,
                        title: const Text('Alle Einladungen löschen?'),
                        content: const Text(
                          'Auch der Entwickler-Code SZ-ENTWICKLER wird entfernt und funktioniert danach nicht mehr.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Abbrechen'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Alle löschen'),
                          ),
                        ],
                      ),
                    );
                    if (ok != true || !context.mounted) return;
                    final err =
                        ref.read(accessProvider.notifier).clearAllInvites();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(err ?? 'Alle Einladungen entfernt.'),
                      ),
                    );
                  },
                  icon: Icon(Icons.delete_sweep_outlined, color: colors.danger),
                  label: Text(
                    'Alle Einladungen löschen',
                    style: TextStyle(color: colors.danger),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            AppReveal(
              index: 3,
              child: Text(
                openDev.isEmpty
                    ? 'Aktive Codes'
                    : 'Aktive Codes · ${openDev.length} Entwickler offen',
                style: TextStyle(color: colors.muted),
              ),
            ),
            const SizedBox(height: 8),
            if (invites.isEmpty)
              AppReveal(
                index: 4,
                child: SchichtPanel(
                  child: Text(
                    'Keine weiteren Einladungen. Der Entwickler-Zugang steht oben.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.muted),
                  ),
                ),
              )
            else
              for (var i = 0; i < invites.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppReveal(
                    index: 5 + i,
                    child: SchichtPanel(
                      child: Row(
                        children: [
                          SchichtIconBox(
                            icon: Icons.link,
                            accent: invites[i].used
                                ? colors.muted
                                : colors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppPressable(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(
                                    text:
                                        '${invites[i].token}\n${invites[i].sharePath}',
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${invites[i].token} kopiert',
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    (invites[i].personName ?? '')
                                            .trim()
                                            .isNotEmpty
                                        ? invites[i].personName!
                                        : invites[i].token,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${invites[i].roleLabel} · ${invites[i].token}'
                                    '${invites[i].used ? ' · benutzt' : ' · offen'}',
                                    style: TextStyle(
                                      color: colors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Kopieren',
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(
                                  text:
                                      '${invites[i].token}\n${invites[i].sharePath}',
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${invites[i].token} kopiert',
                                  ),
                                ),
                              );
                            },
                            icon: Icon(Icons.copy, size: 18, color: colors.muted),
                          ),
                          if (!invites[i].used)
                            IconButton(
                              tooltip: 'Einladung löschen',
                              onPressed: () async {
                                final token = invites[i].token;
                                final ok = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: colors.surface,
                                    title: const Text('Einladung löschen?'),
                                    content: Text(
                                      'Der Code $token funktioniert danach nicht mehr.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Abbrechen'),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        child: const Text('Löschen'),
                                      ),
                                    ],
                                  ),
                                );
                                if (ok != true || !context.mounted) return;
                                final err = ref
                                    .read(accessProvider.notifier)
                                    .deleteInvite(token);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      err ?? 'Einladung gelöscht.',
                                    ),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.delete_outline,
                                size: 20,
                                color: colors.danger,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
          ],
        ],
      ),
    );
  }

  static String _label(AccessRole role) => switch (role) {
        AccessRole.entwickler => 'Entwickler',
        AccessRole.leitung => 'Leitung',
        AccessRole.schichtfuehrer => 'Schichtführer',
        AccessRole.mitarbeiter => 'Mitarbeiter',
      };
}


class _InviteCreatePanel extends ConsumerStatefulWidget {
  const _InviteCreatePanel({
    required this.onCreated,
    required this.onError,
  });

  final ValueChanged<InviteTicket> onCreated;
  final ValueChanged<String> onError;

  @override
  ConsumerState<_InviteCreatePanel> createState() => _InviteCreatePanelState();
}

class _InviteCreatePanelState extends ConsumerState<_InviteCreatePanel> {
  late final TextEditingController _nameCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  void _create(AccessRole role) {
    final notifier = ref.read(accessProvider.notifier);
    final ticket = notifier.createInvite(
      role,
      personName: _nameCtrl.text.trim(),
    );
    if (ticket == null) {
      widget.onError(notifier.lastInviteError ?? 'Einladung nicht möglich.');
      return;
    }
    widget.onCreated(ticket);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Zugang erzeugen',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Namen optional eintragen, dann Rolle tippen — Code wird kopiert.',
          style: TextStyle(color: colors.muted, fontSize: 12),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nameCtrl,
          magnifierConfiguration: TextMagnifierConfiguration.disabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: 'Name (optional)',
            hintText: 'Vor- und Nachname',
            isDense: true,
            filled: true,
            fillColor: colors.surface.withAlpha(180),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.line),
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final role in AccessRole.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilledButton.tonal(
              onPressed: () => _create(role),
              child: Text('${EntwicklerScreen._label(role)}-Zugang erzeugen'),
            ),
          ),
      ],
    );
  }
}
