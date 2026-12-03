import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/schicht_models.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/access_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/schicht_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class _ShiftChoice {
  const _ShiftChoice({
    required this.label,
    required this.detail,
    required this.time,
    this.count = 0,
  });

  final String label;
  final String detail;
  final String time;
  final int count;

  String get title => detail.isEmpty ? label : detail;

  String get subtitle {
    if (label == 'Frei') return 'Kein Dienst';
    if (label == 'Urlaub') return 'Urlaub';
    final nr = count > 0 ? 'Schicht $count' : detail;
    final base = nr.isEmpty ? label : nr;
    return '$base · $label · $time';
  }
}

String _nummerFromDetail(String detail) {
  final m = RegExp(r'Schicht\s*(\d+)', caseSensitive: false).firstMatch(detail);
  if (m != null) return 'Schicht ${m.group(1)}';
  return '';
}

String _nummerForSlot(ShiftSlot slot, int early, int late, int night) {
  final fromDetail = _nummerFromDetail(slot.detail);
  if (fromDetail.isNotEmpty) return fromDetail;
  final n = switch (slot.label) {
    'Früh' => early,
    'Spät' => late,
    'Nacht' => night,
    _ => 0,
  };
  if (n > 0) return 'Schicht $n';
  if (slot.label == 'Frei' || slot.label == 'Urlaub') return '';
  return slot.detail.isNotEmpty ? slot.detail : '';
}

String _cleanShiftNote(String note) {
  var n = note.trim();
  if (n.toLowerCase().startsWith('zusatz:')) {
    n = n.substring(7).trim();
  }
  if (n.toLowerCase().startsWith('zusatzschicht')) {
    n = n.substring('zusatzschicht'.length).trim();
    if (n.startsWith(':') || n.startsWith('·') || n.startsWith('-')) {
      n = n.substring(1).trim();
    }
  }
  return n.isEmpty ? 'Schicht' : n;
}

List<_ShiftChoice> _choicesFromSettings(AppSettingsState settings) {
  final out = <_ShiftChoice>[
    const _ShiftChoice(label: 'Frei', detail: '', time: 'Frei'),
    const _ShiftChoice(label: 'Urlaub', detail: 'Urlaub', time: 'Urlaub'),
  ];
  final seen = <String>{};

  void addBand(String band, List<ShiftWindow> windows, int count) {
    for (final w in windows) {
      final detail = _cleanShiftNote(w.note);
      final time = '${w.from}–${w.to}';
      final key = '$band|$detail|$time';
      if (!seen.add(key)) continue;
      out.add(
        _ShiftChoice(label: band, detail: detail, time: time, count: count),
      );
    }
  }

  addBand('Früh', settings.earlyWindows, settings.earlyCount);
  addBand('Spät', settings.lateWindows, settings.lateCount);
  addBand('Nacht', settings.nightWindows, settings.nightCount);

  // Explicit Schicht 1–7 assigned to Früh / Spät / Nacht in Mehr.
  final nums = settings.schichtNummern;
  final bands = settings.schichtBands.length == 7
      ? settings.schichtBands
      : kSchichtBandByIndex;
  for (var i = 0; i < 7; i++) {
    final nr = i < nums.length ? nums[i] : (i + 1);
    final band = bands[i];
    final label = switch (band) {
      'early' => 'Früh',
      'late' => 'Spät',
      _ => 'Nacht',
    };
    final wins = switch (band) {
      'early' => settings.earlyWindows,
      'late' => settings.lateWindows,
      _ => settings.nightWindows,
    };
    ShiftWindow? match;
    for (final w in wins) {
      if (w.schichtNr == nr || w.schichtNr == (i + 1)) {
        match = w;
        break;
      }
      final note = _cleanShiftNote(w.note);
      if (note.contains('Schicht ${i + 1}') || note.contains('Schicht $nr')) {
        match = w;
        break;
      }
    }
    match ??= wins.isNotEmpty ? wins.first : null;
    final time = match == null
        ? switch (label) {
            'Früh' => '${settings.earlyFrom}–${settings.earlyTo}',
            'Spät' => '${settings.lateFrom}–${settings.lateTo}',
            _ => '${settings.nightShiftFrom}–${settings.nightShiftTo}',
          }
        : '${match.from}–${match.to}';
    final key = '$label|Schicht $nr|$time';
    if (!seen.add(key)) continue;
    out.add(
      _ShiftChoice(
        label: label,
        detail: 'Schicht $nr',
        time: time,
        count: nr,
      ),
    );
  }

  if (out.length <= 2) {
    out.addAll([
      _ShiftChoice(
        label: 'Früh',
        detail: 'Frühschicht',
        time: '${settings.earlyFrom}–${settings.earlyTo}',
        count: settings.earlyCount,
      ),
      _ShiftChoice(
        label: 'Spät',
        detail: 'Spätschicht',
        time: '${settings.lateFrom}–${settings.lateTo}',
        count: settings.lateCount,
      ),
      _ShiftChoice(
        label: 'Nacht',
        detail: 'Nachtschicht',
        time: '${settings.nightShiftFrom}–${settings.nightShiftTo}',
        count: settings.nightCount,
      ),
    ]);
  }
  return out;
}

Future<void> _pickShift({
  required BuildContext context,
  required List<_ShiftChoice> choices,
  required ShiftSlot slot,
  required void Function(_ShiftChoice choice, List<String> emails) onPicked,
  bool canAssign = false,
  List<ManagedUser> people = const [],
  String? selfEmail,
}) async {
  final colors = AppColors.of(context);
  final selectedEmails = <String>{
    if (selfEmail != null && selfEmail.trim().isNotEmpty)
      selfEmail.trim().toLowerCase(),
  };
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      String band = switch (slot.label) {
        'Spät' => 'Spät',
        'Nacht' => 'Nacht',
        'Urlaub' => 'Urlaub',
        'Frei' => 'Frei',
        _ => 'Früh',
      };
      String? choiceKey;
      for (final c in choices) {
        final key = '${c.label}|${c.detail}|${c.time}|${c.count}';
        final selected = slot.label == c.label &&
            (slot.detail.isEmpty ? c.detail.isEmpty : slot.detail == c.detail) &&
            (c.label == 'Frei' || slot.time == c.time);
        if (selected) {
          choiceKey = key;
          band = c.label;
          break;
        }
      }
      return StatefulBuilder(
        builder: (ctx, setModal) {
          final bandOrder = <String>[];
          for (final c in choices) {
            if (!bandOrder.contains(c.label)) bandOrder.add(c.label);
          }
          final filtered = [
            for (final c in choices)
              if (c.label == band) c,
          ];
          String choiceValueOf(_ShiftChoice c) =>
              '${c.label}|${c.detail}|${c.time}|${c.count}';
          if (choiceKey != null &&
              !filtered.any((c) => choiceValueOf(c) == choiceKey)) {
            choiceKey = filtered.isEmpty ? null : choiceValueOf(filtered.first);
          }
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                16 + MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Schicht wählen · ${slot.day}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    canAssign
                        ? 'Schicht im Menü wählen und Personen zuweisen'
                        : 'Schichtart und Zeitfenster per Menü wählen',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                  if (canAssign && people.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Wer hat diese Schicht?',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 140),
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final p in people)
                            CheckboxListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              value: selectedEmails.contains(p.email.toLowerCase()),
                              onChanged: (v) {
                                setModal(() {
                                  final key = p.email.toLowerCase();
                                  if (v == true) {
                                    selectedEmails.add(key);
                                  } else {
                                    selectedEmails.remove(key);
                                  }
                                });
                              },
                              title: Text(p.displayName),
                              subtitle: Text(
                                p.roleLabel,
                                style: TextStyle(
                                  color: colors.muted,
                                  fontSize: 11,
                                ),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: bandOrder.contains(band) ? band : bandOrder.first,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Schichtart',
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
                    items: [
                      for (final b in bandOrder)
                        DropdownMenuItem(value: b, child: Text(b)),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setModal(() {
                        band = v;
                        choiceKey = null;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: choiceKey != null &&
                            filtered.any((c) => choiceValueOf(c) == choiceKey)
                        ? choiceKey
                        : (filtered.isEmpty
                            ? null
                            : choiceValueOf(filtered.first)),
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Zeit / Schichtnummer',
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
                    items: [
                      for (final c in filtered)
                        DropdownMenuItem(
                          value: choiceValueOf(c),
                          child: Text(c.subtitle),
                        ),
                    ],
                    onChanged: (v) => setModal(() => choiceKey = v),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () {
                      final key = choiceKey ??
                          (filtered.isEmpty
                              ? null
                              : choiceValueOf(filtered.first));
                      if (key == null) return;
                      final match = filtered.cast<_ShiftChoice?>().firstWhere(
                            (c) => choiceValueOf(c!) == key,
                            orElse: () => null,
                          );
                      if (match == null) return;
                      Navigator.of(ctx).pop();
                      final emails = selectedEmails.toList();
                      onPicked(
                        match,
                        emails.isEmpty && selfEmail != null
                            ? [selfEmail.toLowerCase()]
                            : emails,
                      );
                    },
                    child: const Text('Übernehmen'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class SchichtplanScreen extends ConsumerStatefulWidget {
  const SchichtplanScreen({super.key});

  @override
  ConsumerState<SchichtplanScreen> createState() => _SchichtplanScreenState();
}

class _SchichtplanScreenState extends ConsumerState<SchichtplanScreen> {
  int _year = () {
    final now = DateTime.now().year;
    if (kPlanYears.contains(now)) return now;
    return kPlanYears.first;
  }();
  bool _ensured = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _ensured) return;
      _ensured = true;
      final n = ref.read(planCatalogProvider.notifier);
      n.ensureEmptyYears();
      final all = ref.read(planCatalogProvider).mine;
      if (!all.any((s) => s.year == _year)) {
        n.clearYear(_year);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final colors = AppColors.of(context);
    final shift = ref.watch(shiftColorsProvider);
    final settings = ref.watch(appSettingsProvider);
    final now = ref.watch(wallClockProvider);
    final planState = ref.watch(planCatalogProvider);
    final planAll = planState.mine;
    final notifier = ref.read(planCatalogProvider.notifier);
    final access = ref.watch(accessProvider);
    final namesByEmail = <String, String>{
      for (final u in access.users.values)
        if (!isPendingInviteEmail(u.email))
          u.email.toLowerCase(): u.displayName,
    };
    if (access.account != null) {
      namesByEmail[access.account!.email.toLowerCase()] =
          access.account!.displayName;
    }
    final canAssign = access.account?.role == AccessRole.entwickler ||
        access.account?.role == AccessRole.leitung ||
        access.account?.role == AccessRole.schichtfuehrer;
    final assignable = [
      for (final u in access.users.values)
        if (u.active && !isPendingInviteEmail(u.email) && !u.isProtectedDeveloper)
          u,
    ]..sort((a, b) => a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
    var plan = [for (final s in planAll) if (s.year == _year) s];
    if (plan.isEmpty) {
      // Show empty weeks immediately while ensure runs.
      plan = buildEmptyShiftWeeks(_year);
    }
    final choices = _choicesFromSettings(settings);
    final currentShift = settings.autoEconomicsReady
        ? settings.shiftLabelAt(now)
        : '—';
    final currentWindow = settings.shiftWindowAt(now);
    var currentNummer = currentWindow == null
        ? ''
        : _nummerFromDetail(_cleanShiftNote(currentWindow.note));
    if (currentNummer.isEmpty) {
      currentNummer = _nummerFromDetail(currentShift);
    }
    if (currentNummer.isEmpty && currentWindow != null) {
      if (settings.earlyWindows.any((w) => w.id == currentWindow.id) &&
          settings.earlyCount > 0) {
        currentNummer = 'Schicht ${settings.earlyCount}';
      } else if (settings.lateWindows.any((w) => w.id == currentWindow.id) &&
          settings.lateCount > 0) {
        currentNummer = 'Schicht ${settings.lateCount}';
      } else if (settings.nightWindows.any((w) => w.id == currentWindow.id) &&
          settings.nightCount > 0) {
        currentNummer = 'Schicht ${settings.nightCount}';
      }
    }

    final earlyTime = '${settings.earlyFrom}–${settings.earlyTo}';
    final lateTime = '${settings.lateFrom}–${settings.lateTo}';
    final nightTime = '${settings.nightShiftFrom}–${settings.nightShiftTo}';

    final weeks = <int, List<ShiftSlot>>{};
    for (final slot in plan) {
      weeks.putIfAbsent(slot.weekNumber, () => []).add(slot);
    }
    final weekNumbers = weeks.keys.toList()..sort();
    final year = _year;
    final currentKw = _isoWeekOf(DateTime.now());

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Schichtplan',
      titleIcon: Icons.calendar_month_outlined,
      showBottomNav: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              borderColor: colors.primary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.primary.withAlpha(48),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colors.primary,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Schichtnummer jetzt',
                          style: TextStyle(
                            color: colors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          currentNummer.isNotEmpty
                              ? currentNummer
                              : (currentShift == '—' ||
                                      currentShift == 'Außerhalb'
                                  ? 'Keine aktive Schicht'
                                  : currentShift),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 26,
                            color: colors.primary,
                          ),
                        ),
                        if (currentNummer.isNotEmpty &&
                            currentShift.isNotEmpty &&
                            currentShift != '—' &&
                            currentShift != currentNummer) ...[
                          const SizedBox(height: 2),
                          Text(
                            currentShift,
                            style: TextStyle(
                              color: colors.muted,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Eigenen Schichtplan machen',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '1. Tag tippen → Schichtnummer wählen\n'
                    '2. Oder ganze KW mit Chip setzen\n'
                    '3. Alles wird automatisch gespeichert',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _LegendDot(
                        color: shift.early,
                        label: settings.earlyCount > 0
                            ? 'Früh · Schicht ${settings.earlyCount}'
                            : 'Früh',
                      ),
                      _LegendDot(
                        color: shift.late,
                        label: settings.lateCount > 0
                            ? 'Spät · Schicht ${settings.lateCount}'
                            : 'Spät',
                      ),
                      _LegendDot(
                        color: shift.night,
                        label: settings.nightCount > 0
                            ? 'Nacht · Schicht ${settings.nightCount}'
                            : 'Nacht',
                      ),
                      const _LegendDot(
                        color: Color(0xFF98A7BC),
                        label: 'Frei',
                      ),
                      const _LegendDot(
                        color: Color(0xFF61DB69),
                        label: 'Urlaub',
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Jahr wählen — Kalender ist leer zum selbst Eintragen',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final y in kPlanYears)
                        SizedBox(
                          width: 88,
                          child: FilledButton(
                            onPressed: () {
                              setState(() => _year = y);
                              final all = ref.read(planCatalogProvider).mine;
                              if (!all.any((s) => s.year == y)) {
                                notifier.clearYear(y);
                              }
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: _year == y
                                  ? colors.primary
                                  : colors.surface,
                              foregroundColor: _year == y
                                  ? colors.onPrimary
                                  : colors.ink,
                            ),
                            child: Text('$y'),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            notifier.clearYear(_year);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Kalender $_year geleert — Tage selbst eintragen.',
                                ),
                              ),
                            );
                          },
                          child: Text('$_year leeren'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 1,
            child: SchichtPanel(
              child: Text(
                'Jahr $_year: alle Tage sind Frei — tippe einen Tag oder eine KW, um einzutragen.',
                style: TextStyle(color: colors.muted, fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (var wi = 0; wi < weekNumbers.length; wi++) ...[
              _WeekCard(
                  weekNumber: weekNumbers[wi],
                  year: year,
                  slots: weeks[weekNumbers[wi]]!,
                  shift: shift,
                  earlyCount: settings.earlyCount,
                  lateCount: settings.lateCount,
                  nightCount: settings.nightCount,
                  highlight: weekNumbers[wi] == currentKw &&
                      year == DateTime.now().year,
                  onPickDay: (slot) async {
                    await _pickShift(
                      context: context,
                      choices: choices,
                      slot: slot,
                      canAssign: canAssign,
                      people: assignable,
                      selfEmail: access.account?.email,
                      onPicked: (c, emails) {
                        final detail = c.count > 0
                            ? 'Schicht ${c.count}'
                            : (c.detail.isEmpty
                                ? (c.label == 'Frei' ? '' : c.label)
                                : c.detail);
                        notifier.applyChoice(
                          slot: slot,
                          label: c.label,
                          time: c.time,
                          detail: detail,
                          forEmails: emails,
                        );
                      },
                    );
                  },
                  crew: crewForWeek(
                    byEmail: planState.byEmail,
                    namesByEmail: namesByEmail,
                    year: year,
                    weekNumber: weekNumbers[wi],
                  ),
                  onSetWeek: (label) {
                    final nr = switch (label) {
                      'Früh' => settings.earlyCount,
                      'Spät' => settings.lateCount,
                      'Nacht' => settings.nightCount,
                      _ => 0,
                    };
                    final detail = switch (label) {
                      'Frei' || 'Urlaub' => label == 'Urlaub' ? 'Urlaub' : '',
                      _ when nr > 0 => 'Schicht $nr',
                      'Früh' => 'Frühschicht',
                      'Spät' => 'Spätschicht',
                      'Nacht' => 'Nachtschicht',
                      _ => label,
                    };
                    notifier.setWeekLabel(
                      weekNumber: weekNumbers[wi],
                      year: year,
                      label: label,
                      earlyTime: earlyTime,
                      lateTime: lateTime,
                      nightTime: nightTime,
                      detail: detail,
                      time: label == 'Urlaub'
                          ? 'Urlaub'
                          : null,
                    );
                  },
              ),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

int _isoWeekOf(DateTime date) {
  final thursday = date.add(Duration(days: 4 - date.weekday));
  final firstThursday = DateTime(thursday.year, 1, 4);
  final firstMonday =
      firstThursday.subtract(Duration(days: firstThursday.weekday - 1));
  return ((thursday.difference(firstMonday).inDays) ~/ 7) + 1;
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.weekNumber,
    required this.year,
    required this.slots,
    required this.shift,
    required this.earlyCount,
    required this.lateCount,
    required this.nightCount,
    required this.onPickDay,
    required this.onSetWeek,
    this.crew = const [],
    this.highlight = false,
  });

  final int weekNumber;
  final int year;
  final List<ShiftSlot> slots;
  final ShiftColorTheme shift;
  final int earlyCount;
  final int lateCount;
  final int nightCount;
  final ValueChanged<ShiftSlot> onPickDay;
  final ValueChanged<String> onSetWeek;
  final List<ShiftCrewMember> crew;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final label = slots.isEmpty ? '—' : slots.first.label;
    final accent = shift.forLabel(label);
    final time = slots.isEmpty ? '' : slots.first.time;
    final nummer = _nummerForSlot(
      slots.isEmpty
          ? const ShiftSlot(
              week: '',
              weekNumber: 0,
              year: 0,
              day: '',
              label: 'Frei',
              time: '',
              accent: Color(0xFF98A7BC),
            )
          : slots.first,
      earlyCount,
      lateCount,
      nightCount,
    );
    final headBits = <String>[
      if (nummer.isNotEmpty) nummer,
      if (time.isNotEmpty && time != 'Frei' && time != 'Urlaub') time,
    ];

    return SchichtPanel(
      borderColor: highlight ? colors.primary : accent.withAlpha(160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'KW $weekNumber · $year${highlight ? ' · diese Woche' : ''}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: highlight ? colors.primary : accent,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  headBits.join(' · '),
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.muted, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final option in kShiftLabels)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(option),
                      selected: label == option,
                      onSelected: (_) => onSetWeek(option),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final slot in slots)
                Expanded(
                  child: AppPressable(
                    onTap: () => onPickDay(slot),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 2,
                      ),
                      decoration: BoxDecoration(
                        color: shift
                            .forLabel(slot.label)
                            .withAlpha(slot.label == 'Frei' ? 40 : 70),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: shift.forLabel(slot.label).withAlpha(180),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            slot.day.split(' ').first,
                            style: TextStyle(
                              fontSize: 10,
                              color: colors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _dayNummer(slot),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: shift.forLabel(slot.label),
                              fontSize: 12,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            slot.label == 'Frei'
                                ? 'frei'
                                : (slot.label == 'Urlaub' ? 'Urlaub' : slot.label),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.muted,
                              fontSize: 9,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _dayTime(slot),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.muted,
                              fontSize: 9,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Wer hat Schicht',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 4),
          if (crew.isEmpty)
            Text(
              'Noch niemand eingetragen — Tag tippen und Personen wählen.',
              style: TextStyle(color: colors.muted, fontSize: 11),
            )
          else
            for (final day in const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'])
              if (crew.any((c) => c.day == day))
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          day,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          [
                            for (final c in crew.where((e) => e.day == day))
                              c.shortLine,
                          ].join(' · '),
                          style: TextStyle(
                            color: colors.muted,
                            fontSize: 11,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          const SizedBox(height: 6),
          Text(
            'Tag tippen = Schicht & Personen · Chip = ganze Woche (nur du)',
            style: TextStyle(color: colors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  String _dayNummer(ShiftSlot slot) {
    if (slot.label == 'Frei') return '–';
    if (slot.label == 'Urlaub') return 'U';
    final n = _nummerForSlot(slot, earlyCount, lateCount, nightCount);
    if (n.isNotEmpty) return n;
    return slot.label;
  }

  String _dayTime(ShiftSlot slot) {
    if (slot.label == 'Frei' || slot.time == 'Frei') return '';
    if (slot.label == 'Urlaub') return '';
    return slot.time.replaceAll('–', '\n');
  }
}
