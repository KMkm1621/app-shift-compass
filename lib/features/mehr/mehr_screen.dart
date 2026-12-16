import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../motion/app_reveal.dart';
import '../../providers/access_provider.dart';
import '../../providers/tour_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

const _dayLabels = ['So', 'Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa'];

const _shiftTypePresets = <String>[
  'Kernzeit',
  'Frühschicht',
  'Spätschicht',
  'Nachtschicht',
  'Zusatz',
];

String _shiftDropdownValue(String note) {
  if (note.isEmpty) return 'Kernzeit';
  if (_shiftTypePresets.contains(note)) return note;
  if (note.startsWith('Zusatz')) return 'Zusatz';
  return 'Zusatz';
}

String _shiftCustomText(String note) {
  if (note.isEmpty || _shiftTypePresets.contains(note)) return '';
  if (note.startsWith('Zusatz:')) return note.substring(7).trim();
  if (note == 'Zusatz' || note == 'Zusatzschicht') return '';
  return note;
}

String _composeShiftNote(String dropdown, String custom) {
  if (dropdown != 'Zusatz') return dropdown;
  final c = custom.trim();
  if (c.isEmpty) return 'Zusatz';
  return 'Zusatz: $c';
}

int? _schichtNrFromNote(String note) {
  final m = RegExp(r'Schicht\s*(\d+)\b').firstMatch(note);
  if (m == null) return null;
  final n = int.tryParse(m.group(1)!);
  if (n == null || n < 1 || n > 7) return null;
  return n;
}


class MehrScreen extends ConsumerStatefulWidget {
  const MehrScreen({super.key});

  @override
  ConsumerState<MehrScreen> createState() => _MehrScreenState();
}

class _MehrScreenState extends ConsumerState<MehrScreen> {
  final _earlyKey = GlobalKey<_ShiftWindowsBlockState>();
  final _lateKey = GlobalKey<_ShiftWindowsBlockState>();
  final _nightKey = GlobalKey<_ShiftWindowsBlockState>();
  /// Dropdown: which Schichtart is open for editing.
  String _bandKind = 'early';

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Einstellungen',
      titleIcon: Icons.settings_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Zuschläge anpassen',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  _NumField(
                    label: 'Nachtzuschlag %',
                    value: settings.nightPercent,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(nightPercent: v)),
                  ),
                  _NumField(
                    label: 'Überstundenzuschlag %',
                    value: settings.overtimePercent,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(overtimePercent: v)),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _TimeField(
                          label: 'Nacht von',
                          value: settings.nightFrom,
                          onChanged: (v) =>
                              notifier.update(settings.copyWith(nightFrom: v)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TimeField(
                          label: 'Nacht bis',
                          value: settings.nightTo,
                          onChanged: (v) =>
                              notifier.update(settings.copyWith(nightTo: v)),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _NumField(
                          label: 'Sollarbeit / Tag (h)',
                          value: settings.targetDayHours,
                          onChanged: (v) => notifier
                              .update(settings.copyWith(targetDayHours: v)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _NumField(
                          label: 'Sollarbeit / Woche (h)',
                          value: settings.targetWeekHours,
                          onChanged: (v) => notifier
                              .update(settings.copyWith(targetWeekHours: v)),
                        ),
                      ),
                    ],
                  ),
                  _NumField(
                    label: 'Stundenlohn (€)',
                    value: settings.hourlyWage,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(hourlyWage: v)),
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
                    'Weitere Zuschläge',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Feiertage ${settings.resolvedHolidays.length} · 2026/2027',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final h in settings.resolvedHolidays)
                        Chip(
                          label: Text(
                            h,
                            style: const TextStyle(fontSize: 11),
                          ),
                          backgroundColor: colors.secondaryContainer,
                          side: BorderSide(color: colors.line),
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final rule in settings.extraRules) ...[
                    _SurchargeCard(
                      rule: rule,
                      onChanged: notifier.setRule,
                      onDelete: () => notifier.removeRule(rule.id),
                    ),
                    const SizedBox(height: 12),
                  ],
                  OutlinedButton(
                    onPressed: () => notifier.addRule(),
                    child: const Text('+ Zuschlag hinzufügen'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => notifier.addRule(holiday: true),
                    child: const Text('+ Feiertagszuschlag'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () {
                      notifier.applyGermanHolidays();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Deutsche Feiertage 2026/2027 eingetragen.',
                          ),
                        ),
                      );
                    },
                    child: const Text('Deutsche Feiertage eintragen'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonal(
                    onPressed: () async {
                      await notifier.applyStatutorySurcharges();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Zuschläge laut Vertrag gesetzt: Nacht 25/40 %, '
                            'Samstag 65/80 %, Sonntag 80/105/120 %, '
                            'Feiertag 110/135/150 %. Steuerabzug geschätzt '
                            'auf den Anteil über § 3b.',
                          ),
                        ),
                      );
                    },
                    child: const Text(
                      'Zuschläge laut Vertrag setzen',
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Zuschläge gespeichert.')),
                      );
                    },
                    child: const Text('Zuschläge speichern'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SchichtPanel(
                  borderColor: colors.line,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Schichtzeiten',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Schichtart im Menü wählen — Zeiten erscheinen darunter.',
                        style: TextStyle(color: colors.muted, fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      _SchichtNummernBlock(
                        bands: settings.schichtBands.length == 7
                            ? settings.schichtBands
                            : kSchichtBandByIndex,
                        notifier: notifier,
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _bandKind,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: 'Schicht auswählen',
                          isDense: true,
                          filled: true,
                          fillColor: colors.surface.withAlpha(180),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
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
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'early',
                            child: Text('Frühschicht'),
                          ),
                          DropdownMenuItem(
                            value: 'late',
                            child: Text('Spätschicht'),
                          ),
                          DropdownMenuItem(
                            value: 'night',
                            child: Text('Nachtschicht'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v == null) return;
                          setState(() => _bandKind = v);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                IndexedStack(
                  index: switch (_bandKind) {
                    'late' => 1,
                    'night' => 2,
                    _ => 0,
                  },
                  sizing: StackFit.loose,
                  children: [
                    Offstage(
                      offstage: _bandKind != 'early',
                      child: _ShiftWindowsBlock(
                        key: _earlyKey,
                        title: 'Frühschicht',
                        kind: 'early',
                        windows: settings.earlyWindows,
                        count: settings.earlyCount,
                        notifier: notifier,
                        accent: AppColors.early,
                      ),
                    ),
                    Offstage(
                      offstage: _bandKind != 'late',
                      child: _ShiftWindowsBlock(
                        key: _lateKey,
                        title: 'Spätschicht',
                        kind: 'late',
                        windows: settings.lateWindows,
                        count: settings.lateCount,
                        notifier: notifier,
                        accent: AppColors.late,
                      ),
                    ),
                    Offstage(
                      offstage: _bandKind != 'night',
                      child: _ShiftWindowsBlock(
                        key: _nightKey,
                        title: 'Nachtschicht',
                        kind: 'night',
                        windows: settings.nightWindows,
                        count: settings.nightCount,
                        notifier: notifier,
                        accent: AppColors.night,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      await Future<void>.delayed(
                        const Duration(milliseconds: 30),
                      );
                      _earlyKey.currentState?.flushToNotifier();
                      _lateKey.currentState?.flushToNotifier();
                      _nightKey.currentState?.flushToNotifier();
                      await notifier.saveShiftTimes();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Schichtzeiten gespeichert – bleiben erhalten.',
                          ),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: colors.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Schichtzeiten speichern',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 3,
            child: SchichtPanel(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Benachrichtigungen'),
                    subtitle: Text(
                      'Browser-Hinweise zu Schicht und Störungen',
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                    value: settings.notifications,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(notifications: v)),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.tour_outlined, color: colors.primary),
                    title: const Text('Erklär-Tour'),
                    subtitle: Text(
                      'App-Erklärung mit Ton nochmal anhören',
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                    trailing: Icon(Icons.chevron_right, color: colors.muted),
                    onTap: () async {
                      final email = ref.read(accessAccountProvider)?.email;
                      if (email != null) {
                        await ref.read(tourProvider.notifier).reset(email);
                      }
                      if (context.mounted) context.go('/tour');
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mitarbeiterverwaltung'),
                    trailing: Icon(Icons.chevron_right, color: colors.muted),
                    onTap: () => context.push('/mitarbeiter'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Zentraldatenbank / Server'),
                    subtitle: Row(
                      children: [
                        Icon(Icons.circle, size: 8, color: colors.success),
                        const SizedBox(width: 6),
                        Text(
                          'Verbunden',
                          style: TextStyle(color: colors.muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.cloud_outlined, color: colors.primary),
                    title: const Text('Daten sichern'),
                    subtitle: Text(
                      'Automatische Anbieter-Backups',
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Entwickler-Dashboard'),
                    trailing: Icon(Icons.chevron_right, color: colors.muted),
                    onTap: () => context.push('/entwicklung'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'SchichtZeit • App • Version 0.1',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 4,
            child: OutlinedButton.icon(
              onPressed: () {
                ref.read(accessProvider.notifier).signOut();
                context.go('/anmelden');
              },
              icon: const Icon(Icons.logout),
              label: const Text('Abmelden'),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 5,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Weltraum-Design',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sternenintensität ${settings.starIntensity.round()} %',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                  Slider(
                    value: settings.starIntensity,
                    min: 0,
                    max: 100,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(starIntensity: v)),
                  ),
                  Text(
                    'Galaxienhelligkeit ${settings.galaxyBrightness.round()} %',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                  Slider(
                    value: settings.galaxyBrightness,
                    min: 0,
                    max: 100,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(galaxyBrightness: v)),
                  ),
                  Text(
                    'Abstände ${settings.spacingPx.round()} px',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                  Slider(
                    value: settings.spacingPx,
                    min: 8,
                    max: 32,
                    onChanged: (v) =>
                        notifier.update(settings.copyWith(spacingPx: v)),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: notifier.resetSpace,
                      child: const Text('Zurücksetzen'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SurchargeCard extends StatelessWidget {
  const _SurchargeCard({
    required this.rule,
    required this.onChanged,
    required this.onDelete,
  });

  final SurchargeRule rule;
  final ValueChanged<SurchargeRule> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final overnight = _crossesMidnight(rule.from, rule.to);
    final rangeLabel = overnight
        ? 'Gilt von ${rule.from} Uhr bis ${rule.to} Uhr (über Mitternacht)'
        : 'Gilt von ${rule.from} Uhr bis ${rule.to} Uhr';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withAlpha(120),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 72,
                child: TextFormField(
                  initialValue: rule.percent.toStringAsFixed(0),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    isDense: true,
                    suffixText: '%',
                  ),
                  onChanged: (raw) {
                    final v = double.tryParse(raw.replaceAll(',', '.'));
                    if (v != null) onChanged(rule.copyWith(percent: v));
                  },
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: colors.muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 7,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, i) {
                return ChoiceChip(
                  label: Text(_dayLabels[i]),
                  selected: rule.days.contains(i),
                  onSelected: (sel) {
                    final next = {...rule.days};
                    if (sel) {
                      next.add(i);
                    } else {
                      next.remove(i);
                    }
                    onChanged(rule.copyWith(days: next));
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _TimeField(
                  label: 'Von (Uhr)',
                  value: rule.from,
                  onChanged: (v) => onChanged(rule.copyWith(from: v)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TimeField(
                  label: 'Bis (Uhr)',
                  value: rule.to,
                  onChanged: (v) => onChanged(rule.copyWith(to: v)),
                ),
              ),
            ],
          ),
          Text(
            rangeLabel,
            style: TextStyle(color: colors.primary, fontSize: 12),
          ),
          const SizedBox(height: 8),
          _NumField(
            label: 'Steuerabzug % (0 = steuerfrei)',
            value: rule.taxDeduction,
            onChanged: (v) => onChanged(rule.copyWith(taxDeduction: v)),
          ),
          Text(
            'Schätzung auf den Anteil über der steuerfreien Grenze (§ 3b). '
            'Kein Ersatz für die Lohnbuchhaltung.',
            style: TextStyle(color: colors.muted, fontSize: 11),
          ),
          const SizedBox(height: 8),
          Text(
            'Feiertage (genaue Tage)',
            style: TextStyle(color: colors.muted, fontSize: 12),
          ),
          const SizedBox(height: 6),
          if (rule.holidays.isEmpty)
            Text(
              'Noch keine Feiertage eingetragen',
              style: TextStyle(color: colors.ink, fontSize: 12),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final h in rule.holidays)
                  InputChip(
                    label: Text(h, style: const TextStyle(fontSize: 11)),
                    onDeleted: () {
                      onChanged(
                        rule.copyWith(
                          holidays: [
                            for (final x in rule.holidays)
                              if (x != h) x,
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          if (rule.holidays.isEmpty || rule.id == 'r-feiertag') ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => onChanged(
                  rule.copyWith(holidays: kGermanPublicHolidays),
                ),
                child: const Text('Deutsche Feiertage laden'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static bool _crossesMidnight(String from, String to) {
    final f = _toMinutes(from);
    final t = _toMinutes(to);
    return f != null && t != null && t <= f;
  }

  static int? _toMinutes(String raw) {
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }
}

class _SchichtNummernBlock extends StatelessWidget {
  const _SchichtNummernBlock({
    required this.bands,
    required this.notifier,
  });

  final List<String> bands;
  final AppSettingsNotifier notifier;

  static const _options = <(String, String)>[
    ('early', 'Früh'),
    ('late', 'Spät'),
    ('night', 'Nacht'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final list = [
      for (var i = 0; i < 7; i++)
        i < bands.length ? bands[i] : kSchichtBandByIndex[i],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Schichtnummern zuweisen',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          'Schicht 1–7 → Früh, Spät oder Nacht. Passende Zeiten wandern mit.',
          style: TextStyle(color: colors.muted, fontSize: 12),
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 88,
                child: Text(
                  'Schicht ${i + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: list[i],
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Früh / Spät / Nacht',
                    isDense: true,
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
                  ),
                  items: [
                    for (final o in _options)
                      DropdownMenuItem(value: o.$1, child: Text(o.$2)),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    notifier.setSchichtBand(i, v);
                  },
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ShiftWindowsBlock extends StatefulWidget {
  const _ShiftWindowsBlock({
    super.key,
    required this.title,
    required this.kind,
    required this.windows,
    required this.count,
    required this.notifier,
    required this.accent,
  });

  final String title;
  final String kind;
  final List<ShiftWindow> windows;
  final int count;
  final AppSettingsNotifier notifier;
  final Color accent;

  @override
  State<_ShiftWindowsBlock> createState() => _ShiftWindowsBlockState();
}

class _ShiftWindowsBlockState extends State<_ShiftWindowsBlock> {
  late List<ShiftWindow> _local;
  /// null = alle Nummern in diesem Band.
  int? _filterNr;

  String _sig(List<ShiftWindow> list) => [
        for (final w in list)
          '${w.id}|${w.from}|${w.to}|${w.note}|${w.schichtNr}',
      ].join(';');

  @override
  void initState() {
    super.initState();
    _local = [for (final w in widget.windows) w];
  }

  @override
  void didUpdateWidget(covariant _ShiftWindowsBlock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_sig(widget.windows) == _sig(_local)) return;
    final focusCtx = FocusManager.instance.primaryFocus?.context;
    final editingHere = focusCtx != null &&
        focusCtx.findAncestorStateOfType<_ShiftWindowsBlockState>() == this;
    if (!editingHere) {
      _local = [for (final w in widget.windows) w];
    }
  }

  void flushToNotifier() {
    widget.notifier.replaceShiftWindows(widget.kind, [
      for (final w in _local) w,
    ]);
  }

  void _patch(int index, ShiftWindow next) {
    setState(() {
      _local = [
        for (var i = 0; i < _local.length; i++)
          if (i == index) next else _local[i],
      ];
    });
  }

  void _commitWindow(ShiftWindow window) {
    widget.notifier.setShiftWindow(widget.kind, window);
  }

  List<MapEntry<int?, List<int>>> _groupedIndices() {
    final map = <int?, List<int>>{};
    for (var i = 0; i < _local.length; i++) {
      final nr = _local[i].schichtNr;
      (map[nr] ??= []).add(i);
    }
    final keys = map.keys.toList()
      ..sort((a, b) {
        if (a == null && b == null) return 0;
        if (a == null) return 1;
        if (b == null) return -1;
        return a.compareTo(b);
      });
    return [for (final k in keys) MapEntry(k, map[k]!)];
  }

  Widget _rowForIndex(int i) {
    return _ShiftTimeRow(
      key: ValueKey(_local[i].id),
      windowId: _local[i].id,
      kind: widget.kind,
      notifier: widget.notifier,
      label: _local[i].note.isEmpty ? 'Kernzeit' : _local[i].note,
      schichtNr: _local[i].schichtNr,
      from: _local[i].from,
      to: _local[i].to,
      canDelete: _local.length > 1,
      onLabel: (v) {
        final next = _local[i].copyWith(note: v);
        _patch(i, next);
        _commitWindow(next);
      },
      onFrom: (v) {
        final next = _local[i].copyWith(from: v);
        _patch(i, next);
        _commitWindow(next);
      },
      onTo: (v) {
        final next = _local[i].copyWith(to: v);
        _patch(i, next);
        _commitWindow(next);
      },
      onFromDone: (v) {
        final next = _local[i].copyWith(from: v);
        _patch(i, next);
        _commitWindow(next);
      },
      onToDone: (v) {
        final next = _local[i].copyWith(to: v);
        _patch(i, next);
        _commitWindow(next);
      },
      onDelete: () {
        final id = _local[i].id;
        setState(() {
          _local = [for (final w in _local) if (w.id != id) w];
        });
        widget.notifier.removeShiftWindow(widget.kind, id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accent = widget.accent;
    final allGroups = _groupedIndices();
    final nrOptions = <int>[
      for (final g in allGroups)
        if (g.key != null) g.key!,
    ];
    final groups = [
      for (final g in allGroups)
        if (_filterNr == null || g.key == _filterNr) g,
    ];
    return SchichtPanel(
      borderColor: accent.withAlpha(160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: accent,
                  ),
                ),
              ),
              Text(
                '${_local.length} Zeiten',
                style: TextStyle(color: colors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            initialValue: _filterNr,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Schichtnummer',
              isDense: true,
              filled: true,
              fillColor: colors.surface.withAlpha(180),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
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
                borderSide: BorderSide(color: accent, width: 1.5),
              ),
            ),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Alle Nummern'),
              ),
              for (final n in nrOptions)
                DropdownMenuItem<int?>(
                  value: n,
                  child: Text('Schicht $n'),
                ),
            ],
            onChanged: (v) => setState(() => _filterNr = v),
          ),
          const SizedBox(height: 10),
          if (groups.isEmpty)
            Text(
              'Keine Zeiten für diese Auswahl.',
              style: TextStyle(color: colors.muted, fontSize: 12),
            )
          else
            for (final group in groups) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 6),
                child: Text(
                  group.key == null
                      ? 'Ohne Schichtnummer'
                      : 'Schicht ${group.key}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: colors.ink,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 2),
                decoration: BoxDecoration(
                  color: accent.withAlpha(28),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accent.withAlpha(90)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final i in group.value) _rowForIndex(i),
                  ],
                ),
              ),
            ],
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                for (final w in _local) {
                  _commitWindow(w);
                }
                widget.notifier.addShiftWindow(widget.kind);
              },
              icon: Icon(Icons.add, size: 18, color: accent),
              label: Text(
                'Zeit bei ${widget.title} hinzufügen',
                style: TextStyle(color: accent),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShiftTimeRow extends StatefulWidget {
  const _ShiftTimeRow({
    super.key,
    required this.windowId,
    required this.kind,
    required this.notifier,
    required this.label,
    this.schichtNr,
    required this.from,
    required this.to,
    required this.onLabel,
    required this.onFrom,
    required this.onTo,
    required this.onFromDone,
    required this.onToDone,
    this.canDelete = false,
    this.onDelete,
  });

  final String windowId;
  final String kind;
  final AppSettingsNotifier notifier;
  final String label;
  final int? schichtNr;
  final String from;
  final String to;
  final ValueChanged<String> onLabel;
  final ValueChanged<String> onFrom;
  final ValueChanged<String> onTo;
  final ValueChanged<String> onFromDone;
  final ValueChanged<String> onToDone;
  final bool canDelete;
  final VoidCallback? onDelete;

  @override
  State<_ShiftTimeRow> createState() => _ShiftTimeRowState();
}

class _ShiftTimeRowState extends State<_ShiftTimeRow> {
  late String _dropdown;
  late final TextEditingController _customCtrl;
  late final FocusNode _customFocus;

  bool _emitting = false;

  @override
  void initState() {
    super.initState();
    _dropdown = _shiftDropdownValue(widget.label);
    _customCtrl = TextEditingController(text: _shiftCustomText(widget.label));
    _customFocus = FocusNode()
      ..addListener(() {
        if (!mounted || _emitting) return;
        if (!_customFocus.hasFocus) _emitLabel();
      });
  }

  @override
  void didUpdateWidget(covariant _ShiftTimeRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.windowId != widget.windowId) {
      _dropdown = _shiftDropdownValue(widget.label);
      _customCtrl.text = _shiftCustomText(widget.label);
      return;
    }
    // Never reset while the user is typing a Zusatz name.
    if (_customFocus.hasFocus) return;
    final composed = _composeShiftNote(_dropdown, _customCtrl.text);
    if (widget.label != composed && oldWidget.label != widget.label) {
      _dropdown = _shiftDropdownValue(widget.label);
      final next = _shiftCustomText(widget.label);
      if (_customCtrl.text != next) _customCtrl.text = next;
    }
  }

  @override
  void dispose() {
    _emitting = true;
    _customFocus.dispose();
    _customCtrl.dispose();
    super.dispose();
  }

  void _emitLabel() {
    if (!mounted || _emitting) return;
    widget.onLabel(_composeShiftNote(_dropdown, _customCtrl.text));
  }

  InputDecoration _box(AppColors colors, {required String label, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: colors.surface.withAlpha(180),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _shiftTypePresets.contains(_dropdown) ? _dropdown : 'Zusatz',
            isExpanded: true,
            decoration: _box(colors, label: 'Welche Schicht'),
            items: [
              for (final option in _shiftTypePresets)
                DropdownMenuItem(
                  value: option,
                  child: Text(option),
                ),
            ],
            onChanged: (v) {
              if (v == null) return;
              setState(() => _dropdown = v);
              _emitLabel();
            },
          ),
          if (_dropdown == 'Zusatz' &&
              (widget.schichtNr == null && _schichtNrFromNote(widget.label) == null)) ...[
            const SizedBox(height: 8),
            TextField(
              controller: _customCtrl,
              focusNode: _customFocus,
              magnifierConfiguration: TextMagnifierConfiguration.disabled,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              decoration: _box(
                colors,
                label: 'Zusatz – Bezeichnung',
                hint: 'z. B. Montage, Team A, Rufbereitschaft',
              ),
              onChanged: (_) {
                // Keep local only while typing; commit when focus leaves.
              },
              onEditingComplete: _emitLabel,
              onSubmitted: (_) => _emitLabel(),
            ),
          ],
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: widget.schichtNr ?? _schichtNrFromNote(widget.label),
            isExpanded: true,
            decoration: _box(colors, label: 'Schichtnummer'),
            hint: const Text('Nummer zuweisen'),
            items: [
              for (var n = 1; n <= 7; n++)
                DropdownMenuItem<int>(
                  value: n,
                  child: Text('Schicht $n'),
                ),
            ],
            onChanged: (v) {
              if (v == null) return;
              widget.notifier.setWindowSchichtNummer(
                widget.kind,
                widget.windowId,
                v,
              );
            },
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: _TimeField(
                  key: ValueKey('${widget.windowId}-from'),
                  label: 'Von',
                  value: widget.from,
                  onChanged: widget.onFrom,
                  onEditingComplete: widget.onFromDone,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TimeField(
                  key: ValueKey('${widget.windowId}-to'),
                  label: 'Bis',
                  value: widget.to,
                  onChanged: widget.onTo,
                  onEditingComplete: widget.onToDone,
                ),
              ),
              if (widget.canDelete && widget.onDelete != null)
                IconButton(
                  onPressed: widget.onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: colors.danger,
                    size: 20,
                  ),
                  tooltip: 'Zeit entfernen',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShiftCountField extends StatefulWidget {
  const _ShiftCountField({
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_ShiftCountField> createState() => _ShiftCountFieldState();
}

class _ShiftCountFieldState extends State<_ShiftCountField> {
  late final TextEditingController _ctrl;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: '${widget.value}');
    _focus = FocusNode();
  }

  @override
  void didUpdateWidget(covariant _ShiftCountField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && oldWidget.value != widget.value) {
      final next = '${widget.value}';
      if (_ctrl.text != next) _ctrl.text = next;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Schicht-Nr.',
          style: TextStyle(color: colors.muted, fontSize: 11),
        ),
        const SizedBox(height: 4),
        TextField(
          magnifierConfiguration: TextMagnifierConfiguration.disabled,
          controller: _ctrl,
          focusNode: _focus,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            isDense: true,
            hintText: '0',
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 12,
            ),
            filled: true,
            fillColor: colors.primary.withAlpha(40),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.primary.withAlpha(180)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.primary.withAlpha(180)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.primary, width: 1.5),
            ),
          ),
          onChanged: (raw) {
            final v = int.tryParse(raw.trim());
            if (v != null) widget.onChanged(v);
          },
          onEditingComplete: () {
            final v = int.tryParse(_ctrl.text.trim()) ?? 0;
            widget.onChanged(v);
            _focus.unfocus();
          },
        ),
      ],
    );
  }
}

class _NumField extends StatefulWidget {
  const _NumField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_NumField> createState() => _NumFieldState();
}

class _NumFieldState extends State<_NumField> {
  late final TextEditingController _ctrl;
  late final FocusNode _focus;

  String _fmt(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toString().replaceAll('.', ',');

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: _fmt(widget.value));
    _focus = FocusNode();
  }

  @override
  void didUpdateWidget(covariant _NumField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus && oldWidget.value != widget.value) {
      final next = _fmt(widget.value);
      if (_ctrl.text != next) _ctrl.text = next;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
          magnifierConfiguration: TextMagnifierConfiguration.disabled,
        controller: _ctrl,
        focusNode: _focus,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: widget.label, isDense: true),
        onChanged: (raw) {
          final v = double.tryParse(raw.replaceAll(',', '.'));
          if (v != null) widget.onChanged(v);
        },
      ),
    );
  }
}

class _TimeField extends StatefulWidget {
  const _TimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onEditingComplete,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onEditingComplete;

  @override
  State<_TimeField> createState() => _TimeFieldState();
}

class _TimeFieldState extends State<_TimeField> {
  late final TextEditingController _ctrl;
  late final FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.value);
    _focus = FocusNode()
      ..addListener(() {
        if (!_focus.hasFocus) {
          widget.onEditingComplete?.call(_ctrl.text);
        }
      });
  }

  @override
  void didUpdateWidget(covariant _TimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focus.hasFocus &&
        oldWidget.value != widget.value &&
        _ctrl.text != widget.value) {
      _ctrl.text = widget.value;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(color: colors.muted, fontSize: 11),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: _ctrl,
          focusNode: _focus,
          magnifierConfiguration: TextMagnifierConfiguration.disabled,
          keyboardType: TextInputType.datetime,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            isDense: true,
            hintText: '00:00',
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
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
          onChanged: widget.onChanged,
          onEditingComplete: () {
            widget.onEditingComplete?.call(_ctrl.text);
            _focus.unfocus();
          },
          onSubmitted: (v) => widget.onEditingComplete?.call(v),
        ),
      ],
    );
  }
}
