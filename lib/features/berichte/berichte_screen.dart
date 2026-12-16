import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../assets/app_assets.dart';
import '../../models/schicht_models.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/access_provider.dart';
import '../../providers/schicht_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';
import 'korrekturkarte_pdf.dart';

class BerichteScreen extends ConsumerStatefulWidget {
  const BerichteScreen({super.key});

  @override
  ConsumerState<BerichteScreen> createState() => _BerichteScreenState();
}

class _BerichteScreenState extends ConsumerState<BerichteScreen> {
  static const _draftKey = 'schichtzeit_korrekturlesen_draft_v1';

  final _empfaenger = TextEditingController();
  final _betreff = TextEditingController();
  final _korrekturen = TextEditingController();
  final _bemerkung = TextEditingController();
  final _unterschrift = TextEditingController();
  bool _geprueft = false;
  bool _draftLoaded = false;
  bool _loadScheduled = false;

  // Korrekturkarte — online ausfüllen (Papier-Vorlage).
  static const _karteDraftKey = 'schichtzeit_korrekturkarte_draft_v1';
  final _karteName = TextEditingController();
  final _karteSchicht = TextEditingController();
  final _karteLeiter = TextEditingController();
  final _karteMail = TextEditingController();
  final List<TextEditingController> _karteVonBis =
      List.generate(7, (_) => TextEditingController());
  final List<bool> _karteOhnePause = List.filled(7, false);
  bool _schichttausch = false;
  bool _regulaer = true;
  bool _karteSeeded = false;

  @override
  void dispose() {
    _empfaenger.dispose();
    _betreff.dispose();
    _korrekturen.dispose();
    _bemerkung.dispose();
    _unterschrift.dispose();
    _karteName.dispose();
    _karteSchicht.dispose();
    _karteLeiter.dispose();
    _karteMail.dispose();
    for (final c in _karteVonBis) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDraft(String name, String period) async {
    if (_draftLoaded) return;
    _draftLoaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_draftKey);
      if (raw != null && raw.isNotEmpty) {
        final parts = raw.split('\u001e');
        if (parts.length >= 5) {
          _empfaenger.text = parts[0];
          _betreff.text = parts[1];
          _korrekturen.text = parts[2];
          _bemerkung.text = parts[3];
          _unterschrift.text = parts[4];
          _geprueft = parts.length > 5 && parts[5] == '1';
          if (mounted) setState(() {});
          return;
        }
      }
    } catch (_) {}
    if (_betreff.text.isEmpty) {
      _betreff.text = 'Korrekturlesen Wochenbericht $period';
    }
    if (_unterschrift.text.isEmpty) {
      _unterschrift.text = name;
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _draftKey,
        [
          _empfaenger.text.trim(),
          _betreff.text.trim(),
          _korrekturen.text.trim(),
          _bemerkung.text.trim(),
          _unterschrift.text.trim(),
          _geprueft ? '1' : '0',
        ].join('\u001e'),
      );
    } catch (_) {}
  }

  Future<void> _loadKarteDraft({
    required String name,
    required TimeClockState clock,
    required DateTime monday,
  }) async {
    if (!_karteSeeded) {
      _karteSeeded = true;
      try {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_karteDraftKey);
        if (raw != null && raw.isNotEmpty) {
          final parts = raw.split('');
          if (parts.length >= 12) {
            _karteName.text = parts[0];
            _karteSchicht.text = parts[1];
            _karteLeiter.text = parts[2];
            final hasMail = parts.length >= 20 && parts[3].contains('@');
            final base = hasMail ? 4 : 3;
            if (hasMail) {
              _karteMail.text = parts[3];
            }
            _schichttausch = parts[base] == '1';
            _regulaer = parts[base + 1] != '0';
            for (var i = 0; i < 7; i++) {
              _karteVonBis[i].text = parts[base + 2 + i];
            }
            final pauseAt = base + 9;
            if (parts.length >= pauseAt + 7) {
              for (var i = 0; i < 7; i++) {
                _karteOhnePause[i] = parts[pauseAt + i] == '1';
              }
            }
            if (_karteMail.text.isEmpty && _empfaenger.text.contains('@')) {
              _karteMail.text = _empfaenger.text.trim();
            }
          }
        }
      } catch (_) {}
    }

    if (_karteName.text.isEmpty) _karteName.text = name;
    if (_karteMail.text.isEmpty && _empfaenger.text.contains('@')) {
      _karteMail.text = _empfaenger.text.trim();
    }
    final days = clock.weekDayBreakdown(now: monday);
    final byDay = <String, List<String>>{};
    final today = DateTime.now();
    for (final r in clock.loggedRanges) {
      var day = TimeClockNotifier.parseDayPublic(r.day);
      if (day == null && r.day.trim().isEmpty) {
        day = DateTime(today.year, today.month, today.day);
      }
      if (day == null) continue;
      final key = '${day.year}-${day.month}-${day.day}';
      byDay.putIfAbsent(key, () => <String>[]).add('${r.from}–${r.to}');
    }
    for (var i = 0; i < days.length && i < 7; i++) {
      final d = days[i];
      final key = '${d.date.year}-${d.date.month}-${d.date.day}';
      if (_karteVonBis[i].text.isEmpty) {
        _karteVonBis[i].text = (byDay[key] ?? const <String>[]).join(', ');
      }
    }
    if (mounted) setState(() {});
  }

  Future<void> _saveKarteDraft() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _karteDraftKey,
        [
          _karteName.text.trim(),
          _karteSchicht.text.trim(),
          _karteLeiter.text.trim(),
          _karteMail.text.trim(),
          _schichttausch ? '1' : '0',
          _regulaer ? '1' : '0',
          for (final c in _karteVonBis) c.text.trim(),
          for (final v in _karteOhnePause) v ? '1' : '0',
        ].join('\u001e'),
      );
    } catch (_) {}
  }

  List<({String label, String vonBis, bool ohnePause})> _karteDays(
    TimeClockState clock,
    DateTime monday,
  ) {
    final days = clock.weekDayBreakdown(now: monday);
    return [
      for (var i = 0; i < 7; i++)
        (
          label: i < days.length ? days[i].label : 'Tag ${i + 1}',
          vonBis: _karteVonBis[i].text.trim(),
          ohnePause: _karteOhnePause[i],
        ),
    ];
  }

  String _karteSummaryText({
    required String period,
    required String weekTotalLabel,
    required TimeClockState clock,
    required DateTime monday,
  }) {
    final buf = StringBuffer()
      ..writeln('Korrekturkarte (online ausgefüllt)')
      ..writeln(period)
      ..writeln('Name: ${_karteName.text.trim()}')
      ..writeln('Schicht: ${_karteSchicht.text.trim().isEmpty ? '—' : _karteSchicht.text.trim()}')
      ..writeln('Schichttausch: ${_schichttausch ? 'ja' : 'nein'} · regulär: ${_regulaer ? 'ja' : 'nein'}')
      ..writeln();
    for (final d in _karteDays(clock, monday)) {
      buf.writeln(
        '${d.label}: ${d.vonBis.isEmpty ? '—' : d.vonBis}'
        '${d.ohnePause ? ' · ohne Pause' : ''}',
      );
    }
    buf
      ..writeln()
      ..writeln('Wochenarbeitszeit: $weekTotalLabel')
      ..writeln(
        'Abteilungsleiter: ${_karteLeiter.text.trim().isEmpty ? '—' : _karteLeiter.text.trim()}',
      );
    return buf.toString();
  }

  String _buildMessage({
    required String name,
    required String period,
    required String hoursLabel,
    required String rangesLabel,
  }) {
    final buf = StringBuffer()
      ..writeln('Korrekturlesen — Wochenbericht SchichtZeit')
      ..writeln(period)
      ..writeln('Mitarbeiter: $name')
      ..writeln('Erfasste Zeit: $hoursLabel')
      ..writeln(rangesLabel.isEmpty ? 'Keine Stempelzeiten' : rangesLabel)
      ..writeln()
      ..writeln('Korrekturen / Hinweise:')
      ..writeln(
        _korrekturen.text.trim().isEmpty
            ? '(keine)'
            : _korrekturen.text.trim(),
      )
      ..writeln()
      ..writeln('Bemerkung:')
      ..writeln(
        _bemerkung.text.trim().isEmpty ? '(keine)' : _bemerkung.text.trim(),
      )
      ..writeln()
      ..writeln(
        'Online geprüft: ${_geprueft ? 'ja' : 'nein'}',
      )
      ..writeln(
        'Digitale Unterschrift: ${_unterschrift.text.trim().isEmpty ? name : _unterschrift.text.trim()}',
      );
    return buf.toString();
  }

  Future<void> _sendDigital({
    required String name,
    required String period,
    required String hoursLabel,
    required String rangesLabel,
  }) async {
    if (!_geprueft) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bitte zuerst „Online geprüft“ bestätigen.'),
        ),
      );
      return;
    }
    final to = _empfaenger.text.trim();
    if (to.isEmpty || !to.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bitte eine Empfänger-E-Mail eintragen.'),
        ),
      );
      return;
    }
    await _saveDraft();
    final body = StringBuffer()
      ..writeln(
        _buildMessage(
          name: name,
          period: period,
          hoursLabel: hoursLabel,
          rangesLabel: rangesLabel,
        ),
      )
      ..writeln()
      ..writeln(
        _karteSummaryText(
          period: period,
          weekTotalLabel: hoursLabel,
          clock: ref.read(timeClockProvider),
          monday: DateTime.now().subtract(
            Duration(days: DateTime.now().weekday - 1),
          ),
        ),
      );
    final subject = _betreff.text.trim().isEmpty
        ? 'Korrekturlesen Wochenbericht $period'
        : _betreff.text.trim();
    final mail = Uri(
      scheme: 'mailto',
      path: to,
      queryParameters: {
        'subject': subject,
        'body': body.toString(),
      },
    );
    await Clipboard.setData(
      ClipboardData(text: 'An: $to\n$subject\n\n${body.toString()}'),
    );
    final launched = await _tryLaunch(mail);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          launched
              ? 'Mail-App geöffnet — Korrekturlesen digital versenden.'
              : 'Text in Zwischenablage. In Mail/WhatsApp einfügen und senden.',
        ),
      ),
    );
  }

  Future<bool> _tryLaunch(Uri uri) async {
    try {
      return await launchUrl(uri);
    } catch (_) {
      return false;
    }
  }

  /// Online ausgefüllte Korrekturkarte an den Abteilungsleiter schicken.
  Future<void> _sendKarteAnLeiter({
    required String fallbackName,
    required String period,
    required TimeClockState clock,
    required DateTime monday,
  }) async {
    await _saveKarteDraft();
    final to = _karteMail.text.trim();
    if (to.isEmpty || !to.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bitte die E-Mail des Abteilungsleiters eintragen.',
          ),
        ),
      );
      return;
    }
    final karteName = _karteName.text.trim().isEmpty
        ? fallbackName
        : _karteName.text.trim();
    final weekTotal = clock.weekTotalLabel(now: monday);
    final body = _karteSummaryText(
      period: period,
      weekTotalLabel: weekTotal,
      clock: clock,
      monday: monday,
    );
    final subject = 'Korrekturkarte $period — $karteName';
    final mail = Uri(
      scheme: 'mailto',
      path: to,
      queryParameters: {
        'subject': subject,
        'body': body,
      },
    );
    await Clipboard.setData(
      ClipboardData(text: 'An: $to\n$subject\n\n$body'),
    );
    if (_empfaenger.text.trim().isEmpty) {
      _empfaenger.text = to;
      await _saveDraft();
    }
    final launched = await _tryLaunch(mail);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          launched
              ? 'Mail an Abteilungsleiter geöffnet — Korrekturkarte senden.'
              : 'Korrekturkarte kopiert. In Mail einfügen und an den Abteilungsleiter senden.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final name =
        ref.watch(accessAccountProvider)?.displayName ?? SchichtDemo.displayName;
    final clock = ref.watch(timeClockProvider);
    final now = DateTime.now();
    final week = _isoWeek(now);
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    final period =
        'KW $week (${_fmt(monday)} – ${_fmt(sunday)})';

    final ranges = clock.loggedRanges;
    final weekHours = clock.loggedTotal;
    final weekHoursLabel =
        '${weekHours.inHours}:${(weekHours.inMinutes % 60).toString().padLeft(2, '0')} h';
    final rangesLabel = ranges
        .map(
          (r) =>
              '${r.day.isEmpty ? '' : '${r.day} '}${r.from}–${r.to} (${r.span.inHours}:${(r.span.inMinutes % 60).toString().padLeft(2, '0')} h)',
        )
        .join(' · ');

    final surchargeRows = [
      ('Nachtzuschlag 25 %', '0,00 €'),
      ('Überstundenzuschlag 0 %', '0,00 €'),
      ('Sonntagszuschlag 25 %', '0,00 €'),
      ('Samstagszuschlag 40 %', '0,00 €'),
      ('Spätschichtzuschlag 65 %', '0,00 €'),
      ('Zuschlag 80 %', '0,00 €'),
      ('Zuschlag 105 %', '0,00 €'),
      ('Zuschlag 120 %', '0,00 €'),
      ('Erfasste Zeit (Zeiterfassung)', weekHoursLabel),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_loadScheduled) {
        _loadScheduled = true;
        await _loadDraft(name, period);
      }
      await _loadKarteDraft(name: name, clock: clock, monday: monday);
      if (!mounted) return;
      if (_korrekturen.text.trim().isEmpty && rangesLabel.isNotEmpty) {
        setState(() {
          _korrekturen.text =
              'Bitte so übernehmen: $rangesLabel';
        });
        await _saveDraft();
      }
    });

    return SchichtShell(
      currentPath: '/berichte',
      title: 'Korrekturkarte',
      titleIcon: Icons.description_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Korrekturkarte — online ausfüllen',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hier ausfüllen — dann an den Abteilungsleiter schicken.',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    period,
                    style: TextStyle(
                      color: colors.muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Name',
                    controller: _karteName,
                    hint: name,
                    onChanged: (_) => _saveKarteDraft(),
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Schicht',
                    controller: _karteSchicht,
                    hint: 'z. B. Früh / Spät / Nacht',
                    onChanged: (_) => _saveKarteDraft(),
                  ),
                  const SizedBox(height: 8),
                  AppPressable(
                    onTap: () {
                      setState(() => _schichttausch = !_schichttausch);
                      _saveKarteDraft();
                    },
                    child: Row(
                      children: [
                        Icon(
                          _schichttausch
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: _schichttausch ? colors.primary : colors.muted,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Schichttausch',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppPressable(
                    onTap: () {
                      setState(() => _regulaer = !_regulaer);
                      _saveKarteDraft();
                    },
                    child: Row(
                      children: [
                        Icon(
                          _regulaer
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: _regulaer ? colors.primary : colors.muted,
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'regulär',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'gearbeitet: von – bis',
                    style: TextStyle(
                      color: colors.muted,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < 7; i++) ...[
                    Builder(
                      builder: (context) {
                        final days = clock.weekDayBreakdown(now: monday);
                        final label =
                            i < days.length ? days[i].label : 'Tag ${i + 1}';
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 52,
                                      child: TextField(
                                        controller: _karteVonBis[i],
                                        onChanged: (_) => _saveKarteDraft(),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: 'z. B. 06:00–14:00',
                                          isDense: true,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 14,
                                          ),
                                          filled: true,
                                          fillColor:
                                              colors.surface.withAlpha(180),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide:
                                                BorderSide(color: colors.line),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide:
                                                BorderSide(color: colors.line),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                              color: colors.primary,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  AppPressable(
                                    onTap: () {
                                      setState(
                                        () => _karteOhnePause[i] =
                                            !_karteOhnePause[i],
                                      );
                                      _saveKarteDraft();
                                    },
                                    child: SizedBox(
                                      width: 96,
                                      height: 52,
                                      child: Row(
                                        children: [
                                          Icon(
                                            _karteOhnePause[i]
                                                ? Icons.check_box
                                                : Icons
                                                    .check_box_outline_blank,
                                            color: _karteOhnePause[i]
                                                ? colors.primary
                                                : colors.muted,
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              'ohne Pause',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: colors.muted,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                  _MetaLike(
                    label: 'Wochenarbeitszeit',
                    value: clock.weekTotalLabel(now: monday),
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Abteilungsleiter (Name)',
                    controller: _karteLeiter,
                    hint: 'Name zur Unterschrift',
                    onChanged: (_) => _saveKarteDraft(),
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Abteilungsleiter (E-Mail)',
                    controller: _karteMail,
                    hint: 'leitung@firma.de',
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) => _saveKarteDraft(),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () => _sendKarteAnLeiter(
                        fallbackName: name,
                        period: period,
                        clock: clock,
                        monday: monday,
                      ),
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('An Abteilungsleiter schicken'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await _saveKarteDraft();
                        final karteName = _karteName.text.trim().isEmpty
                            ? name
                            : _karteName.text.trim();
                        final bytes = await KorrekturkartePdf.build(
                          name: karteName,
                          weekLabel: period,
                          days: _karteDays(clock, monday),
                          weekTotalLabel: clock.weekTotalLabel(now: monday),
                          schicht: _karteSchicht.text.trim(),
                          schichttausch: _schichttausch,
                          regulaer: _regulaer,
                          abteilungsleiter: _karteLeiter.text.trim(),
                        );
                        await Printing.sharePdf(
                          bytes: bytes,
                          filename: 'Korrekturkarte-KW-$week-$karteName.pdf'
                              .replaceAll(' ', '_'),
                        );
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'PDF bereit — kannst du mit der Mail mitschicken.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('PDF erstellen'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: TextButton.icon(
                      onPressed: () async {
                        await _saveKarteDraft();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Korrekturkarte gespeichert — online ausgefüllt.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Nur speichern'),
                    ),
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
                  Text(
                    'KI-Erklärung: steuerfrei oder steuerpflichtig?',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    ranges.isEmpty
                        ? 'Diese Woche gibt es noch keine abgeschlossenen Schichten'
                        : 'Zeiterfassung: $weekHoursLabel — $rangesLabel',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: null,
                    child: const Text('Erklärung erstellen'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Schätzung zum Verstehen – verbindlich ist nur Ihre Lohnabrechnung',
                    style: TextStyle(color: colors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 2,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: DefaultTextStyle(
                style: const TextStyle(color: Color(0xFF152337), fontSize: 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SvgPicture.asset(
                          AppAssets.iconFactory,
                          width: 22,
                          height: 22,
                          colorFilter: const ColorFilter.mode(
                            Color(0xFF2582F5),
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Wochenbericht',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: Color(0xFF111D2C),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      period,
                      style: const TextStyle(
                        color: Color(0xFF66788F),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _WhiteRow(label: 'Mitarbeiter', value: name),
                    _WhiteRow(
                      label: 'Arbeitszeit gesamt',
                      value: weekHoursLabel,
                    ),
                    const _WhiteRow(label: 'Überstunden', value: '0:00 h'),
                    for (final row in surchargeRows)
                      _WhiteRow(label: row.$1, value: row.$2),
                    const _WhiteRow(
                      label: 'Zuschläge gesamt (brutto)',
                      value: '0,00 €',
                    ),
                    const _WhiteRow(
                      label: 'Steuerabzug gesamt (Schätzung)',
                      value: '0,00 €',
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F1FE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Zuschläge nach manuellem Abzug',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1B4F91),
                              ),
                            ),
                          ),
                          Text(
                            '0,00 €',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1B4F91),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Schätzung zum Verstehen – verbindlich ist nur Ihre Lohnabrechnung.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF66788F),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Unterschrift Mitarbeiter',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF66788F),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(height: 1, color: const Color(0xFFCCD5E0)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 3,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Korrekturlesen',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Online ausfüllen und digital an die Leitung schicken.',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  _Field(
                    label: 'Empfänger (E-Mail)',
                    controller: _empfaenger,
                    hint: 'leitung@firma.de',
                    keyboardType: TextInputType.emailAddress,
                    onChanged: (_) => _saveDraft(),
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Betreff',
                    controller: _betreff,
                    hint: 'Korrekturlesen Wochenbericht',
                    onChanged: (_) => _saveDraft(),
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Korrekturen an Zeiten / Zuschlägen',
                    controller: _korrekturen,
                    hint: 'z. B. Mo 30.11. war 11:00–17:00, bitte so übernehmen',
                    maxLines: 4,
                    onChanged: (_) => _saveDraft(),
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Bemerkung',
                    controller: _bemerkung,
                    hint: 'Optional',
                    maxLines: 3,
                    onChanged: (_) => _saveDraft(),
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Digitale Unterschrift (Name)',
                    controller: _unterschrift,
                    hint: name,
                    onChanged: (_) => _saveDraft(),
                  ),
                  const SizedBox(height: 8),
                  AppPressable(
                    onTap: () {
                      setState(() => _geprueft = !_geprueft);
                      _saveDraft();
                    },
                    child: Row(
                      children: [
                        Icon(
                          _geprueft
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                          color: _geprueft ? colors.success : colors.muted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Online geprüft — Angaben sind korrekt',
                            style: TextStyle(
                              color: colors.ink,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: () => _sendDigital(
                        name: name,
                        period: period,
                        hoursLabel: weekHoursLabel,
                        rangesLabel: rangesLabel,
                      ),
                      icon: const Icon(Icons.send_outlined),
                      label: const Text('Digital verschicken'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await _saveDraft();
                        final body = _buildMessage(
                          name: name,
                          period: period,
                          hoursLabel: weekHoursLabel,
                          rangesLabel: rangesLabel,
                        );
                        await Clipboard.setData(ClipboardData(text: body));
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Korrekturlesen kopiert — Entwurf gespeichert.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.copy_all_outlined),
                      label: const Text('Entwurf speichern & kopieren'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 4,
            child: FilledButton.icon(
              onPressed: () async {
                await _saveKarteDraft();
                final karteName = _karteName.text.trim().isEmpty
                    ? name
                    : _karteName.text.trim();
                final bytes = await KorrekturkartePdf.build(
                  name: karteName,
                  weekLabel: period,
                  days: _karteDays(clock, monday),
                  weekTotalLabel: clock.weekTotalLabel(now: monday),
                  schicht: _karteSchicht.text.trim(),
                  schichttausch: _schichttausch,
                  regulaer: _regulaer,
                  abteilungsleiter: _karteLeiter.text.trim(),
                );
                await Printing.sharePdf(
                  bytes: bytes,
                  filename: 'Korrekturkarte-KW-$week-$karteName.pdf'
                      .replaceAll(' ', '_'),
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Korrekturkarte-PDF aus Online-Formular erstellt.',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('PDF erstellen'),
            ),
          ),
          const SizedBox(height: 10),
          AppReveal(
            index: 5,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: colors.surface,
                foregroundColor: colors.ink,
              ),
              onPressed: () => _sendKarteAnLeiter(
                fallbackName: name,
                period: period,
                clock: clock,
                monday: monday,
              ),
              icon: const Icon(Icons.mark_email_read_outlined),
              label: const Text('An Abteilungsleiter senden'),
            ),
          ),
          const SizedBox(height: 88),
        ],
      ),
    );
  }

  static int _isoWeek(DateTime date) {
    final thursday = date.add(Duration(days: 3 - ((date.weekday + 6) % 7)));
    final first = DateTime(thursday.year);
    return 1 + ((thursday.difference(first).inDays) ~/ 7);
  }

  static String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.';
}

class _MetaLike extends StatelessWidget {
  const _MetaLike({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: colors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: colors.muted, fontSize: 12)),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: maxLines > 1 ? 14 : 16,
            ),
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
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _WhiteRow extends StatelessWidget {
  const _WhiteRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE6EBF2))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF3A4A5E)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
