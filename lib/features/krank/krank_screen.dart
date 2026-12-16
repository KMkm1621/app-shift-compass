import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../motion/app_motion.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../motion/app_status_button.dart';
import '../../providers/access_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/krank_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class KrankScreen extends ConsumerStatefulWidget {
  const KrankScreen({super.key});

  @override
  ConsumerState<KrankScreen> createState() => _KrankScreenState();
}

class _KrankScreenState extends ConsumerState<KrankScreen> {
  DateTime? _from;
  DateTime? _to;
  final _note = TextEditingController();
  ActionStatus _status = ActionStatus.idle;
  SickAttachment? _attachment;
  final _picker = ImagePicker();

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
      lastDate: DateTime(now.year + 1),
      helpText: 'Krank ab',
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
      lastDate: DateTime(now.year + 1),
      helpText: 'Krank bis',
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

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 72,
        maxWidth: 1600,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.lengthInBytes > 2 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Datei zu groß (max. 2 MB)')),
        );
        return;
      }
      final name = file.name.trim().isEmpty ? 'attest.jpg' : file.name;
      setState(() {
        _attachment = SickAttachment(
          name: name,
          mime: 'image/jpeg',
          dataBase64: base64Encode(bytes),
        );
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto konnte nicht geladen werden')),
      );
    }
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'heic'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final f = result.files.first;
      final bytes = f.bytes;
      if (bytes == null || bytes.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Datei konnte nicht gelesen werden')),
        );
        return;
      }
      if (bytes.lengthInBytes > 2 * 1024 * 1024) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Datei zu groß (max. 2 MB)')),
        );
        return;
      }
      final ext = (f.extension ?? '').toLowerCase();
      final mime = switch (ext) {
        'pdf' => 'application/pdf',
        'png' => 'image/png',
        'heic' => 'image/heic',
        _ => 'image/jpeg',
      };
      setState(() {
        _attachment = SickAttachment(
          name: f.name,
          mime: mime,
          dataBase64: base64Encode(bytes),
        );
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Upload fehlgeschlagen')),
      );
    }
  }

  Future<void> _submit() async {
    final account = ref.read(accessAccountProvider);
    final from = _from;
    final to = _to;
    if (account == null || from == null || to == null) return;
    setState(() => _status = ActionStatus.loading);
    final req = ref.read(krankProvider.notifier).submit(
          email: account.email,
          name: account.displayName,
          from: from,
          to: to,
          note: _note.text,
          attachment: _attachment,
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
      _attachment = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Krankmeldung gesendet')),
    );
    await Future<void>.delayed(AppMotion.xl);
    if (mounted) setState(() => _status = ActionStatus.idle);
  }

  void _applyToPlan(SickRequest req) {
    ref.read(planCatalogProvider.notifier).markSickRange(
          from: req.from,
          to: req.to,
          email: req.email,
        );
  }

  Future<void> _decide(SickRequest req, SickStatus next) async {
    final updated = ref.read(krankProvider.notifier).setStatus(req.id, next);
    if (updated != null && next == SickStatus.genehmigt) {
      _applyToPlan(updated);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          next == SickStatus.genehmigt
              ? 'Krankmeldung bestätigt und im Schichtplan eingetragen'
              : 'Krankmeldung abgelehnt',
        ),
      ),
    );
  }

  void _showAttachment(SickAttachment att) {
    final bytes = base64Decode(att.dataBase64);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final colors = AppColors.of(context);
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                att.name,
                style:
                    const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 12),
              if (att.isImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    Uint8List.fromList(bytes),
                    fit: BoxFit.contain,
                    height: 320,
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.primary.withAlpha(80)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf_outlined, color: colors.danger),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'PDF-Attest gespeichert (${(bytes.length / 1024).toStringAsFixed(0)} KB)',
                          style: TextStyle(color: colors.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final account = ref.watch(accessAccountProvider);
    final krank = ref.watch(krankProvider);
    final email = account?.email ?? '';
    final mine = krank.forEmail(email);
    final canManage = account?.role == AccessRole.entwickler ||
        account?.role == AccessRole.leitung ||
        account?.role == AccessRole.schichtfuehrer;
    final pending = krank.pending;

    return SchichtShell(
      currentPath: '/krank',
      title: 'Krankmeldung',
      titleIcon: Icons.medical_services_outlined,
      showBottomNav: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              borderColor: colors.danger,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Arbeitsunfähig melden',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Zeitraum angeben und Attest (Foto oder PDF) hochladen. Leitung bestätigt die Meldung.',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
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
                    'Neue Krankmeldung',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickFrom,
                          icon: const Icon(Icons.event_outlined),
                          label: Text(_fmt(_from)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickTo,
                          icon: const Icon(Icons.event_available_outlined),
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
                      hintText: 'z. B. Grippe, Attest folgt',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Attest / Nachweis',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickPhoto,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Foto'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickFile,
                          icon: const Icon(Icons.upload_file_outlined),
                          label: const Text('Datei'),
                        ),
                      ),
                    ],
                  ),
                  if (_attachment != null) ...[
                    const SizedBox(height: 10),
                    AppPressable(
                      onTap: () => _showAttachment(_attachment!),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colors.success.withAlpha(28),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: colors.success.withAlpha(140)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _attachment!.isImage
                                  ? Icons.image_outlined
                                  : Icons.picture_as_pdf_outlined,
                              color: colors.success,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _attachment!.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Entfernen',
                              onPressed: () =>
                                  setState(() => _attachment = null),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: 8),
                    Text(
                      'Empfohlen: Attest als Foto oder PDF (max. 2 MB).',
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 14),
                  AppStatusButton(
                    status: _status,
                    label: 'Krankmeldung senden',
                    doneLabel: 'Gesendet',
                    onPressed: (_from != null && _to != null)
                        ? () {
                            _submit();
                          }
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
                      'Offene Krankmeldungen (${pending.length})',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final req in pending) ...[
                      _SickCard(
                        req: req,
                        colors: colors,
                        onOpenAttachment: req.attachment == null
                            ? null
                            : () => _showAttachment(req.attachment!),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  _decide(req, SickStatus.abgelehnt),
                              child: const Text('Ablehnen'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  _decide(req, SickStatus.genehmigt),
                              child: const Text('Bestätigen'),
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
                    'Meine Krankmeldungen',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  if (mine.isEmpty)
                    Text(
                      'Noch keine Krankmeldungen.',
                      style: TextStyle(color: colors.muted),
                    )
                  else
                    for (final req in mine) ...[
                      _SickCard(
                        req: req,
                        colors: colors,
                        onOpenAttachment: req.attachment == null
                            ? null
                            : () => _showAttachment(req.attachment!),
                      ),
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

class _SickCard extends StatelessWidget {
  const _SickCard({
    required this.req,
    required this.colors,
    this.trailing,
    this.onOpenAttachment,
  });

  final SickRequest req;
  final AppColors colors;
  final Widget? trailing;
  final VoidCallback? onOpenAttachment;

  @override
  Widget build(BuildContext context) {
    final tone = switch (req.status) {
      SickStatus.offen => colors.warning,
      SickStatus.genehmigt => colors.success,
      SickStatus.abgelehnt => colors.danger,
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
          if (req.attachment != null) ...[
            const SizedBox(height: 8),
            AppPressable(
              onTap: onOpenAttachment ?? () {},
              child: Row(
                children: [
                  Icon(
                    req.attachment!.isImage
                        ? Icons.image_outlined
                        : Icons.picture_as_pdf_outlined,
                    size: 18,
                    color: colors.primary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Attest: ${req.attachment!.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
