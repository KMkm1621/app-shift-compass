import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../motion/app_reveal.dart';
import '../../providers/access_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

/// Account management only — no faults here (those stay under Leitung).
class MitarbeiterScreen extends ConsumerWidget {
  const MitarbeiterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final access = ref.watch(accessProvider);
    final me = access.account;
    final canManage = me?.role == AccessRole.entwickler ||
        me?.role == AccessRole.leitung;
    final users = access.users.values.toList()
      ..sort((a, b) {
        final ap = isPendingInviteEmail(a.email);
        final bp = isPendingInviteEmail(b.email);
        if (ap != bp) return ap ? -1 : 1;
        return a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
      });
    final openInvites = access.visibleInvites.where((i) => !i.used).toList();

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Mitarbeiterverwaltung',
      titleIcon: Icons.groups_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              child: Text(
                canManage
                    ? 'Einladungen teilen, Namen eintragen und Konten aktivieren oder deaktivieren. Störungen gehören unter Leitung.'
                    : 'Nur Leitung oder Entwickler verwalten Konten.',
                style: TextStyle(color: colors.muted, fontSize: 13),
              ),
            ),
          ),
          if (canManage) ...[
            const SizedBox(height: 16),
            AppReveal(
              index: 1,
              child: SchichtPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Zugang erzeugen',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Namen eintragen, Rolle tippen — Anleitung inkl. Code wird kopiert. '
                      'Kollege: Tab Einladung, dann später Tab Anmelden.',
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    _MitarbeiterInvitePanel(
                      roles: _inviteRoles(me!.role),
                      onCreated: (ticket) {
                        Clipboard.setData(
                          ClipboardData(text: ticket.shareInstructions),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${ticket.personName ?? ticket.roleLabel} · Anleitung kopiert',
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
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AppReveal(
              index: 2,
              child: Text(
                'Konten',
                style: TextStyle(color: colors.muted),
              ),
            ),
            const SizedBox(height: 8),
            if (users.isEmpty)
              AppReveal(
                index: 3,
                child: SchichtPanel(
                  child: Text(
                    'Noch keine Konten. Lade jemanden ein und trage dabei den Namen ein.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colors.muted),
                  ),
                ),
              )
            else
              for (var i = 0; i < users.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppReveal(
                    index: 3 + i,
                    child: _UserCard(
                      user: users[i],
                      selfEmail: me.email,
                      canEditName: canManage,
                      onToggle: (active) async {
                        final err = await ref
                            .read(accessProvider.notifier)
                            .setUserActive(users[i].email, active);
                        if (err != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(err)),
                          );
                        }
                      },
                      onRename: (name) {
                        final err = ref
                            .read(accessProvider.notifier)
                            .setUserDisplayName(users[i].email, name);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ?? 'Name gespeichert: $name',
                            ),
                          ),
                        );
                      },
                      onDelete: canManage
                          ? () async {
                              final u = users[i];
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: colors.surface,
                                  title: Text('${u.displayName} löschen?'),
                                  content: const Text(
                                    'Konto und zugehörige Einladung werden dauerhaft entfernt.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('Abbrechen'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Löschen'),
                                    ),
                                  ],
                                ),
                              );
                              if (ok != true || !context.mounted) return;
                              final err = ref
                                  .read(accessProvider.notifier)
                                  .deleteUser(u.email);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    err ?? '${u.displayName} gelöscht',
                                  ),
                                ),
                              );
                            }
                          : null,
                      onCopyLink: users[i].inviteToken == null
                          ? null
                          : () {
                              final tok = users[i].inviteToken!;
                              final stub = InviteTicket(
                                token: tok,
                                role: users[i].role,
                                personName: users[i].displayName,
                                createdAt: DateTime.now(),
                              );
                              Clipboard.setData(
                                ClipboardData(text: stub.shareInstructions),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Zugang-Anleitung kopiert'),
                                ),
                              );
                            },
                    ),
                  ),
                ),
            if (access.visibleInvites.isNotEmpty || access.invites.isNotEmpty) ...[
              const SizedBox(height: 12),
              AppReveal(
                index: 19,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: colors.surface,
                        title: const Text('Alle Einladungen löschen?'),
                        content: const Text(
                          'Alle offenen und benutzten Einladungscodes werden entfernt — auch der Entwickler-Code.',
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
            if (openInvites.isNotEmpty) ...[
              const SizedBox(height: 12),
              AppReveal(
                index: 20,
                child: Text(
                  'Offene Einladungen — Name ändert den SZ-Code',
                  style: TextStyle(color: colors.muted),
                ),
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < openInvites.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppReveal(
                    index: 21 + i,
                    child: _OpenInviteCard(
                      invite: openInvites[i],
                      onRename: (name) {
                        final err = ref
                            .read(accessProvider.notifier)
                            .setInvitePersonName(openInvites[i].token, name);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ?? 'Name gespeichert: $name',
                            ),
                          ),
                        );
                      },
                      onCopy: () {
                        final inv = openInvites[i];
                        Clipboard.setData(
                          ClipboardData(text: inv.shareInstructions),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${inv.token} · Anleitung kopiert'),
                          ),
                        );
                      },
                      onDelete: () async {
                        final token = openInvites[i].token;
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
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Abbrechen'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Löschen'),
                              ),
                            ],
                          ),
                        );
                        if (ok != true || !context.mounted) return;
                        final err = await ref
                            .read(accessProvider.notifier)
                            .deleteInvite(token);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(err ?? 'Einladung gelöscht.'),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          ],
        ],
      ),
    );
  }

  static List<AccessRole> _inviteRoles(AccessRole me) {
    if (me == AccessRole.entwickler) return AccessRole.values;
    return const [
      AccessRole.leitung,
      AccessRole.schichtfuehrer,
      AccessRole.mitarbeiter,
    ];
  }
}

class _MitarbeiterInvitePanel extends ConsumerStatefulWidget {
  const _MitarbeiterInvitePanel({
    required this.roles,
    required this.onCreated,
    required this.onError,
  });

  final List<AccessRole> roles;
  final ValueChanged<InviteTicket> onCreated;
  final ValueChanged<String> onError;

  @override
  ConsumerState<_MitarbeiterInvitePanel> createState() =>
      _MitarbeiterInvitePanelState();
}

class _MitarbeiterInvitePanelState
    extends ConsumerState<_MitarbeiterInvitePanel> {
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

  Future<void> _create(AccessRole role) async {
    final notifier = ref.read(accessProvider.notifier);
    final ticket = await notifier.createInvite(
      role,
      personName: _nameCtrl.text.trim(),
    );
    if (ticket == null) {
      widget.onError(notifier.lastInviteError ?? 'Einladung nicht möglich.');
      return;
    }
    widget.onCreated(ticket);
  }

  String _roleLabel(AccessRole role) => switch (role) {
        AccessRole.entwickler => 'Entwickler',
        AccessRole.leitung => 'Leitung',
        AccessRole.schichtfuehrer => 'Schichtführer',
        AccessRole.mitarbeiter => 'Mitarbeiter',
      };

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        const SizedBox(height: 10),
        for (final role in widget.roles)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FilledButton.tonal(
              onPressed: () => _create(role),
              child: Text('${_roleLabel(role)}-Zugang erzeugen'),
            ),
          ),
      ],
    );
  }
}

class _OpenInviteCard extends StatefulWidget {
  const _OpenInviteCard({
    required this.invite,
    required this.onRename,
    required this.onCopy,
    required this.onDelete,
  });

  final InviteTicket invite;
  final ValueChanged<String> onRename;
  final VoidCallback onCopy;
  final Future<void> Function() onDelete;

  @override
  State<_OpenInviteCard> createState() => _OpenInviteCardState();
}

class _OpenInviteCardState extends State<_OpenInviteCard> {
  late final TextEditingController _nameCtrl;
  late final FocusNode _nameFocus;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.invite.personName ?? '');
    _nameFocus = FocusNode();
  }

  @override
  void didUpdateWidget(covariant _OpenInviteCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.invite.personName ?? '';
    if (oldWidget.invite.token != widget.invite.token ||
        ((oldWidget.invite.personName ?? '') != next && !_nameFocus.hasFocus)) {
      _nameCtrl.text = next;
    }
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _save() {
    final next = _nameCtrl.text.trim();
    if (next.isEmpty) return;
    if (next == (widget.invite.personName ?? '').trim()) return;
    widget.onRename(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final invite = widget.invite;
    final preview = buildPersonalizedInviteToken(
      role: invite.role,
      personName: _nameCtrl.text.trim().isEmpty
          ? (invite.personName ?? 'Person')
          : _nameCtrl.text.trim(),
      existingTokens: const <String>[],
      keepToken: invite.token,
    );
    return SchichtPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            invite.token,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
              color: colors.primary,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${invite.roleLabel} · Code mit Namen · noch offen',
            style: TextStyle(color: colors.muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _nameCtrl,
            focusNode: _nameFocus,
            magnifierConfiguration: TextMagnifierConfiguration.disabled,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            style: const TextStyle(fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              labelText: 'Name der Person',
              isDense: true,
              hintText: 'Vor- und Nachname',
              helperText: _nameCtrl.text.trim().isEmpty
                  ? 'Code wird aus dem Namen gebaut'
                  : 'Wird zu $preview',
              filled: true,
              fillColor: colors.surface.withAlpha(180),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.primary, width: 1.5),
              ),
              suffixIcon: IconButton(
                tooltip: 'Name speichern & Code anpassen',
                onPressed: _save,
                icon: Icon(Icons.check, color: colors.primary, size: 20),
              ),
            ),
            onChanged: (_) => setState(() {}),
            onEditingComplete: _save,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              SchichtIconBox(icon: Icons.link, accent: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Link kopieren oder Einladung löschen',
                  style: TextStyle(color: colors.muted, fontSize: 12),
                ),
              ),
              IconButton(
                tooltip: 'Kopieren',
                onPressed: widget.onCopy,
                icon: Icon(Icons.copy, size: 18, color: colors.muted),
              ),
              IconButton(
                tooltip: 'Einladung löschen',
                onPressed: () {
                  widget.onDelete();
                },
                icon: Icon(
                  Icons.delete_outline,
                  size: 20,
                  color: colors.danger,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UserCard extends StatefulWidget {
  const _UserCard({
    required this.user,
    required this.selfEmail,
    required this.onToggle,
    required this.onRename,
    this.canEditName = false,
    this.onCopyLink,
    this.onDelete,
  });

  final ManagedUser user;
  final String selfEmail;
  final ValueChanged<bool> onToggle;
  final ValueChanged<String> onRename;
  final bool canEditName;
  final VoidCallback? onCopyLink;
  final VoidCallback? onDelete;

  @override
  State<_UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<_UserCard> {
  late final TextEditingController _nameCtrl;
  late final FocusNode _nameFocus;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.displayName);
    _nameFocus = FocusNode();
  }

  @override
  void didUpdateWidget(covariant _UserCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.email != widget.user.email ||
        (oldWidget.user.displayName != widget.user.displayName &&
            !_nameFocus.hasFocus)) {
      _nameCtrl.text = widget.user.displayName;
    }
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  void _saveName() {
    final next = _nameCtrl.text.trim();
    if (next.isEmpty || next == widget.user.displayName) return;
    widget.onRename(next);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final user = widget.user;
    final isSelf = user.email.toLowerCase() == widget.selfEmail.toLowerCase();
    return SchichtPanel(
      borderColor: user.active ? null : colors.danger.withAlpha(120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SchichtIconBox(
                icon: user.active
                    ? Icons.person_outline
                    : Icons.person_off_outlined,
                accent: user.active ? colors.primary : colors.muted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.canEditName) ...[
                      TextField(
                        controller: _nameCtrl,
                        focusNode: _nameFocus,
                        magnifierConfiguration:
                            TextMagnifierConfiguration.disabled,
                        textInputAction: TextInputAction.done,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                        decoration: InputDecoration(
                          labelText: 'Name',
                          isDense: true,
                          hintText: 'Vor- und Nachname',
                          filled: true,
                          fillColor: colors.surface.withAlpha(180),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: colors.line),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: colors.line),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: colors.primary,
                              width: 1.5,
                            ),
                          ),
                          suffixIcon: IconButton(
                            tooltip: 'Name speichern',
                            onPressed: _saveName,
                            icon: Icon(
                              Icons.check,
                              color: colors.primary,
                              size: 20,
                            ),
                          ),
                        ),
                        onEditingComplete: _saveName,
                        onSubmitted: (_) => _saveName(),
                      ),
                    ] else
                      Text(
                        user.displayName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      isPendingInviteEmail(user.email)
                          ? 'Eingeladen · ${user.roleLabel} · Name bearbeitbar'
                          : '${user.email} · ${user.roleLabel}',
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  user.isProtectedDeveloper
                      ? 'Universal-Entwickler geschützt'
                      : (isPendingInviteEmail(user.email)
                          ? 'Wartet auf Anmeldung'
                          : (user.active
                              ? 'Konto aktiv'
                              : 'Konto deaktiviert')),
                  style: TextStyle(
                    color: user.isProtectedDeveloper
                        ? colors.primary
                        : (user.active ? colors.success : colors.danger),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              Switch(
                value: user.isProtectedDeveloper ? true : user.active,
                onChanged: (isSelf || user.isProtectedDeveloper)
                    ? null
                    : widget.onToggle,
              ),
            ],
          ),
          if (widget.onCopyLink != null || widget.onDelete != null) ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              children: [
                if (widget.onCopyLink != null)
                  TextButton.icon(
                    onPressed: widget.onCopyLink,
                    icon: const Icon(Icons.link, size: 18),
                    label: const Text('Einladungslink kopieren'),
                  ),
                if (widget.onDelete != null &&
                    !user.isProtectedDeveloper &&
                    !isSelf)
                  TextButton.icon(
                    onPressed: widget.onDelete,
                    icon: Icon(Icons.delete_outline, size: 18, color: colors.danger),
                    label: Text(
                      'Löschen',
                      style: TextStyle(color: colors.danger),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
