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

  String get groupKey {
    if (label == 'Frei' || label == 'Urlaub') return label;
    if (count > 0) return 'nr:$count';
    if (detail.trim().isNotEmpty) return 'd:$detail';
    return 'l:$label';
  }

  String get groupTitle {
    if (label == 'Frei') return 'Frei';
    if (label == 'Urlaub') return 'Urlaub';
    if (label == 'Krank') return 'Krank';
    if (count > 0) return 'Schicht $count · $label';
    if (detail.trim().isNotEmpty) return '$detail · $label';
    return label;
  }
}

String _nummerFromDetail(String detail) {
  final m = RegExp(r'Schicht\s*(\d+)', caseSensitive: false).firstMatch(detail);
  if (m != null) return 'Schicht ${m.group(1)}';
  return '';
}

int? _nrFromWindow(ShiftWindow w) {
  if (w.schichtNr != null && w.schichtNr! > 0) return w.schichtNr;
  final m = RegExp(r'Schicht\s*(\d+)', caseSensitive: false).firstMatch(w.note);
  if (m == null) return null;
  return int.tryParse(m.group(1)!);
}

String _nummerForSlot(ShiftSlot slot, int early, int late, int night) {
  final fromDetail = _nummerFromDetail(slot.detail);
  if (fromDetail.isNotEmpty) return fromDetail;
  if (slot.label == 'Frei' || slot.label == 'Urlaub') return '';
  if (slot.detail.trim().isNotEmpty) return slot.detail.trim();
  return '';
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
    const _ShiftChoice(label: 'Krank', detail: 'Krank', time: 'Krank'),
  ];
  final seen = <String>{};
  // Always: 1 Früh · 3+5 Spät · 2/4/6/7 Nacht
  final bands = kSchichtBandByIndex;

  void addChoice({
    required String label,
    required String detail,
    required String time,
    required int count,
  }) {
    final key = '$label|$count|$time|$detail';
    if (!seen.add(key)) return;
    out.add(
      _ShiftChoice(label: label, detail: detail, time: time, count: count),
    );
  }

  final allWindows = <ShiftWindow>[
    ...settings.earlyWindows,
    ...settings.lateWindows,
    ...settings.nightWindows,
  ];

  for (var i = 0; i < 7; i++) {
    final nr = i + 1;
    final band = bands[i];
    final label = kLabelForBand(band);
    final matches = <ShiftWindow>[
      for (final w in allWindows)
        if (_nrFromWindow(w) == nr) w,
    ];
    if (matches.isEmpty) {
      final time = switch (label) {
        'Früh' => '${settings.earlyFrom}–${settings.earlyTo}',
        'Spät' => '${settings.lateFrom}–${settings.lateTo}',
        _ => '${settings.nightShiftFrom}–${settings.nightShiftTo}',
      };
      addChoice(
        label: label,
        detail: 'Schicht $nr',
        time: time,
        count: nr,
      );
    } else {
      for (final w in matches) {
        addChoice(
          label: label,
          detail: 'Schicht $nr',
          time: '${w.from}–${w.to}',
          count: nr,
        );
      }
    }
  }

  // Extra times without Schichtnummer stay under their list band.
  void addExtras(String label, List<ShiftWindow> windows) {
    for (final w in windows) {
      final nr = _nrFromWindow(w);
      if (nr != null && nr >= 1 && nr <= 7) continue;
      addChoice(
        label: label,
        detail: _cleanShiftNote(w.note),
        time: '${w.from}–${w.to}',
        count: 0,
      );
    }
  }

  addExtras('Früh', settings.earlyWindows);
  addExtras('Spät', settings.lateWindows);
  addExtras('Nacht', settings.nightWindows);

  return out;
}

Future<void> _pickShift({
  required BuildContext context,
  required List<_ShiftChoice> choices,
  required ShiftSlot slot,
  required void Function(
    _ShiftChoice choice,
    List<String> emails,
    String line,
    String machine,
  ) onPicked,
  bool canAssign = false,
  List<ManagedUser> people = const [],
  List<ShiftCrewMember> dayCrew = const [],
  List<String> lines = const [],
  List<String> machines = const [],
  String? selfEmail,
}) async {
  final colors = AppColors.of(context);
  final selectedEmails = <String>{
    if (selfEmail != null && selfEmail.trim().isNotEmpty)
      selfEmail.trim().toLowerCase(),
  };
  var selectedLine = slot.line.trim();
  if (selectedLine.isNotEmpty &&
      lines.isNotEmpty &&
      !lines.contains(selectedLine)) {
    selectedLine = '';
  }
  var selectedMachine = slot.machine.trim();
  if (selectedMachine.isNotEmpty &&
      machines.isNotEmpty &&
      !machines.contains(selectedMachine)) {
    selectedMachine = '';
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      String group = 'Frei';
      String? choiceKey;
      for (final c in choices) {
        final key = '${c.label}|${c.detail}|${c.time}|${c.count}';
        final selected = slot.label == c.label &&
            (slot.detail.isEmpty ? c.detail.isEmpty : slot.detail == c.detail) &&
            (c.label == 'Frei' ||
                c.label == 'Urlaub' ||
                slot.time == c.time ||
                _nummerFromDetail(slot.detail) ==
                    (c.count > 0 ? 'Schicht ${c.count}' : ''));
        if (selected ||
            (slot.detail.isNotEmpty &&
                c.count > 0 &&
                slot.detail.contains('Schicht ${c.count}') &&
                slot.label == c.label)) {
          choiceKey = key;
          group = c.groupKey;
          if (slot.detail.contains('Schicht ${c.count}') ||
              slot.time == c.time) {
            break;
          }
        }
      }
      if (choiceKey == null) {
        final wanted = _nummerFromDetail(slot.detail);
        if (wanted.isNotEmpty) {
          for (final c in choices) {
            if (c.count > 0 && 'Schicht ${c.count}' == wanted) {
              group = c.groupKey;
              choiceKey = '${c.label}|${c.detail}|${c.time}|${c.count}';
              break;
            }
          }
        } else if (slot.label == 'Urlaub') {
          group = 'Urlaub';
        } else if (slot.label != 'Frei') {
          for (final c in choices) {
            if (c.label == slot.label && c.count > 0) {
              group = c.groupKey;
              break;
            }
          }
        }
      }

      return StatefulBuilder(
        builder: (ctx, setModal) {
          String choiceValueOf(_ShiftChoice c) =>
              '${c.label}|${c.detail}|${c.time}|${c.count}';

          final groupOrder = <String>[];
          final groupTitles = <String, String>{};
          for (final c in choices) {
            if (!groupOrder.contains(c.groupKey)) {
              groupOrder.add(c.groupKey);
              groupTitles[c.groupKey] = c.groupTitle;
            }
          }
          if (!groupOrder.contains(group) && groupOrder.isNotEmpty) {
            group = groupOrder.first;
          }

          final filtered = [
            for (final c in choices)
              if (c.groupKey == group) c,
          ];
          if (choiceKey != null &&
              !filtered.any((c) => choiceValueOf(c) == choiceKey)) {
            choiceKey = filtered.isEmpty ? null : choiceValueOf(filtered.first);
          }

          final maxH = MediaQuery.sizeOf(ctx).height * 0.88;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                16 + MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxH),
                child: SingleChildScrollView(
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
                        ? 'Personen, Schicht, Linie und Maschine festlegen — nach unten scrollen.'
                        : 'Hier siehst du Schicht, Linie und Maschine der Einteilung.',
                    style: TextStyle(color: colors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  const SizedBox(height: 10),
                  Text(
                    'Linie (Einteilung)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (lines.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: selectedLine.isEmpty || !lines.contains(selectedLine)
                          ? ''
                          : selectedLine,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Linie wählen',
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
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Keine Linie'),
                        ),
                        for (final l in lines)
                          DropdownMenuItem(value: l, child: Text(l)),
                      ],
                      onChanged: (v) =>
                          setModal(() => selectedLine = v ?? ''),
                    )
                  else
                    TextFormField(
                      initialValue: selectedLine,
                      decoration: InputDecoration(
                        labelText: 'Linie',
                        hintText: 'z. B. Linie 1',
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
                      onChanged: (v) =>
                          setModal(() => selectedLine = v.trim()),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    'Maschine (Einteilung)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (machines.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: selectedMachine.isEmpty ||
                              !machines.contains(selectedMachine)
                          ? ''
                          : selectedMachine,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Maschine wählen',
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
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Keine Maschine'),
                        ),
                        for (final m in machines)
                          DropdownMenuItem(value: m, child: Text(m)),
                      ],
                      onChanged: (v) =>
                          setModal(() => selectedMachine = v ?? ''),
                    )
                  else
                    TextFormField(
                      initialValue: selectedMachine,
                      decoration: InputDecoration(
                        labelText: 'Maschine',
                        hintText: 'z. B. Heidelberg XL 106',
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
                      onChanged: (v) =>
                          setModal(() => selectedMachine = v.trim()),
                    ),
                  const SizedBox(height: 12),
                  Text(
                    'Bereits eingeteilt',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (dayCrew.isEmpty)
                    Text(
                      'Noch niemand für diesen Tag eingetragen.',
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    )
                  else
                    for (final c in dayCrew)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          '• ${c.shortLine}',
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  if (canAssign && people.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Wer hat Schicht? (auswählen)',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 160),
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final p in people)
                            CheckboxListTile(
                              dense: true,
                              value: selectedEmails
                                  .contains(p.email.toLowerCase()),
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
                    initialValue: groupOrder.contains(group) ? group : groupOrder.first,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Schichtnummer',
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
                      for (final g in groupOrder)
                        DropdownMenuItem(
                          value: g,
                          child: Text(groupTitles[g] ?? g),
                        ),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setModal(() {
                        group = v;
                        choiceKey = null;
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: choiceKey != null &&
                            filtered.any((c) => choiceValueOf(c) == choiceKey)
                        ? choiceKey
                        : (filtered.isEmpty
                            ? null
                            : choiceValueOf(filtered.first)),
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Uhrzeit',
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
                          child: Text(
                            c.label == 'Frei' || c.label == 'Urlaub'
                                ? c.subtitle
                                : c.time,
                          ),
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
                        selectedLine,
                        selectedMachine,
                      );
                    },
                    child: const Text('Übernehmen'),
                  ),
                ],
                  ),
                ),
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
  int _month = () {
    final now = DateTime.now();
    if (now.year == 2026 && now.month < 12) return 12;
    return now.month;
  }();
  bool _ensured = false;
  final ScrollController _weekScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _ensured) return;
      _ensured = true;
      ref.read(appSettingsProvider.notifier).applyCanonicalSchichtBands();
      final n = ref.read(planCatalogProvider.notifier);
      n.ensureEmptyYears();
      final all = ref.read(planCatalogProvider).mine;
      if (!all.any((s) => s.year == _year && s.weekNumber >= planStartWeek(_year))) {
        n.clearYear(_year);
      }
      _goToToday();
    });
  }

  @override
  void dispose() {
    _weekScroll.dispose();
    super.dispose();
  }

  void _goToToday() {
    if (!mounted) return;
    final now = DateTime.now();
    var y = now.year;
    var m = now.month;
    if (!kPlanYears.contains(y)) {
      y = kPlanYears.first;
      m = y == 2026 ? 12 : 1;
    } else if (y == 2026 && m < 12) {
      m = 12;
    }
    setState(() {
      _year = y;
      _month = m;
    });
  }

  void _shiftMonth(int delta) {
    var y = _year;
    var m = _month + delta;
    while (m < 1) {
      m += 12;
      y -= 1;
    }
    while (m > 12) {
      m -= 12;
      y += 1;
    }
    if (!kPlanYears.contains(y)) return;
    if (y == 2026 && m < 12) {
      y = 2026;
      m = 12;
    }
    setState(() {
      _year = y;
      _month = m;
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
    final startWeek = planStartWeek(_year);
    var plan = [
      for (final s in planAll)
        if (s.year == _year && s.weekNumber >= startWeek) s,
    ];
    if (plan.isEmpty) {
      // Show empty weeks immediately while ensure runs.
      plan = buildEmptyShiftWeeks(_year);
    }
    final lineItems = ref.watch(linesCatalogProvider);
    final lineNames = [
      for (final l in lineItems)
        if (l.name.trim().isNotEmpty) l.name.trim(),
    ];
    final machineItems = ref.watch(machinesCatalogProvider);
    final machineNames = [
      for (final m in machineItems)
        if (m.name.trim().isNotEmpty) m.name.trim(),
    ];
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
    final weekNumbers = [
      for (final w in (weeks.keys.toList()..sort()))
        if (w >= startWeek) w,
    ];
    final year = _year;
    final currentKw = _isoWeekOf(DateTime.now());
    final monthWeekNumbers = _weekNumbersForMonth(
      year: year,
      month: _month,
      available: weekNumbers,
    );

    return SchichtShell(
      currentPath: '/schichtplan',
      title: 'Schichtplan',
      titleIcon: Icons.calendar_month_outlined,
      showBottomNav: true,
      expandBody: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SchichtPanel(
            borderColor: colors.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monatsansicht: Tag tippen = Schicht vergeben. KW-Zeile = ganze Woche setzen.',
                  style: TextStyle(color: colors.muted, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  'Zuteilung: 1 Früh · 3+5 Spät · 2/4/6/7 Nacht · Linie · Maschine',
                  style: TextStyle(color: colors.muted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final y in kPlanYears)
                      FilledButton(
                        onPressed: () {
                          setState(() {
                            _year = y;
                            _month = y == 2026 ? 12 : 1;
                                                });
                          final all = ref.read(planCatalogProvider).mine;
                          if (!all.any((s) => s.year == y)) {
                            notifier.clearYear(y);
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor:
                              _year == y ? colors.primary : colors.surface,
                          foregroundColor:
                              _year == y ? colors.onPrimary : colors.ink,
                        ),
                        child: Text('$y'),
                      ),
                    OutlinedButton(
                      onPressed: _goToToday,
                      child: const Text('Heute'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: weekNumbers.isEmpty
                ? Center(
                    child: Text(
                      'Kalender wird geladen…',
                      style: TextStyle(color: colors.muted),
                    ),
                  )
                : ListView(
                    controller: _weekScroll,
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      AppReveal(
                        index: 0,
                        child: _CalendarMonthPanel(
                          year: year,
                          month: _month,
                          weeks: weeks,
                          weekNumbersInMonth: monthWeekNumbers,
                          shift: shift,
                          currentKw: currentKw,
                          canAssign: canAssign,
                          crewByWeek: {
                            for (final wn in monthWeekNumbers)
                              wn: crewForWeek(
                                byEmail: planState.byEmail,
                                namesByEmail: namesByEmail,
                                year: year,
                                weekNumber: wn,
                              ),
                          },
                          onPrev: () => _shiftMonth(-1),
                          onNext: () => _shiftMonth(1),
                          onSetWeek: (wn, label) {
                            final nr = switch (label) {
                              'Früh' => settings.earlyCount,
                              'Spät' => settings.lateCount,
                              'Nacht' => settings.nightCount,
                              _ => 0,
                            };
                            final detail = switch (label) {
                              'Frei' || 'Urlaub' =>
                                label == 'Urlaub' ? 'Urlaub' : '',
                              _ when nr > 0 => 'Schicht $nr',
                              'Früh' => 'Frühschicht',
                              'Spät' => 'Spätschicht',
                              'Nacht' => 'Nachtschicht',
                              _ => label,
                            };
                            notifier.setWeekLabel(
                              weekNumber: wn,
                              year: year,
                              label: label,
                              earlyTime: earlyTime,
                              lateTime: lateTime,
                              nightTime: nightTime,
                              detail: detail,
                              time: label == 'Urlaub' ? 'Urlaub' : null,
                            );
                          },
                          onTapDay: (slot) async {
                            final wn = slot.weekNumber;
                            final weekCrew = crewForWeek(
                              byEmail: planState.byEmail,
                              namesByEmail: namesByEmail,
                              year: year,
                              weekNumber: wn,
                            );
                            final dayKey = slot.day.split(' ').first;
                            await _pickShift(
                              context: context,
                              choices: choices,
                              slot: slot,
                              canAssign: canAssign,
                              people: assignable,
                              lines: lineNames,
                              machines: machineNames,
                              dayCrew: [
                                for (final c in weekCrew)
                                  if (c.day == dayKey) c,
                              ],
                              selfEmail: access.account?.email,
                              onPicked: (c, emails, line, machine) {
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
                                  line: line,
                                  machine: machine,
                                  forEmails: emails,
                                );
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (var i = 0; i < monthWeekNumbers.length; i++) ...[
                        AppReveal(
                          index: i + 1,
                          child: _WeekCard(
                            weekNumber: monthWeekNumbers[i],
                            year: year,
                            slots: weeks[monthWeekNumbers[i]] ?? const [],
                            shift: shift,
                            earlyCount: settings.earlyCount,
                            lateCount: settings.lateCount,
                            nightCount: settings.nightCount,
                            highlight: monthWeekNumbers[i] == currentKw &&
                                year == DateTime.now().year,
                            compact: false,
                            crew: crewForWeek(
                              byEmail: planState.byEmail,
                              namesByEmail: namesByEmail,
                              year: year,
                              weekNumber: monthWeekNumbers[i],
                            ),
                            onPickDay: (slot) async {
                              final wn = slot.weekNumber;
                              final weekCrew = crewForWeek(
                                byEmail: planState.byEmail,
                                namesByEmail: namesByEmail,
                                year: year,
                                weekNumber: wn,
                              );
                              final dayKey = slot.day.split(' ').first;
                              await _pickShift(
                                context: context,
                                choices: choices,
                                slot: slot,
                                canAssign: canAssign,
                                people: assignable,
                                lines: lineNames,
                                machines: machineNames,
                                dayCrew: [
                                  for (final c in weekCrew)
                                    if (c.day == dayKey) c,
                                ],
                                selfEmail: access.account?.email,
                                onPicked: (c, emails, line, machine) {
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
                                    line: line,
                                    machine: machine,
                                    forEmails: emails,
                                  );
                                },
                              );
                            },
                            onSetWeek: (label) {
                              final wn = monthWeekNumbers[i];
                              final nr = switch (label) {
                                'Früh' => settings.earlyCount,
                                'Spät' => settings.lateCount,
                                'Nacht' => settings.nightCount,
                                _ => 0,
                              };
                              final detail = switch (label) {
                                'Frei' || 'Urlaub' =>
                                  label == 'Urlaub' ? 'Urlaub' : '',
                                _ when nr > 0 => 'Schicht $nr',
                                'Früh' => 'Frühschicht',
                                'Spät' => 'Spätschicht',
                                'Nacht' => 'Nachtschicht',
                                _ => label,
                              };
                              notifier.setWeekLabel(
                                weekNumber: wn,
                                year: year,
                                label: label,
                                earlyTime: earlyTime,
                                lateTime: lateTime,
                                nightTime: nightTime,
                                detail: detail,
                                time: label == 'Urlaub' ? 'Urlaub' : null,
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
          ),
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

const _deMonths = <String>[
  'Januar',
  'Februar',
  'März',
  'April',
  'Mai',
  'Juni',
  'Juli',
  'August',
  'September',
  'Oktober',
  'November',
  'Dezember',
];



List<int> _weekNumbersForMonth({
  required int year,
  required int month,
  required List<int> available,
}) {
  final first = DateTime(year, month, 1);
  final last = DateTime(year, month + 1, 0);
  final set = <int>{};
  for (var d = first; !d.isAfter(last); d = d.add(const Duration(days: 1))) {
    final kw = _isoWeekOf(d);
    // ISO week can belong to adjacent year; only keep weeks present in plan year.
    if (available.contains(kw)) set.add(kw);
  }
  final out = set.toList()..sort();
  return out;
}

class _CalendarMonthPanel extends StatefulWidget {
  const _CalendarMonthPanel({
    required this.year,
    required this.month,
    required this.weeks,
    required this.weekNumbersInMonth,
    required this.shift,
    required this.currentKw,
    required this.onPrev,
    required this.onNext,
    required this.onTapDay,
    required this.onSetWeek,
    this.canAssign = false,
    this.crewByWeek = const {},
  });

  final int year;
  final int month;
  final Map<int, List<ShiftSlot>> weeks;
  final List<int> weekNumbersInMonth;
  final ShiftColorTheme shift;
  final int currentKw;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final ValueChanged<ShiftSlot> onTapDay;
  final void Function(int weekNumber, String label) onSetWeek;
  final bool canAssign;
  final Map<int, List<ShiftCrewMember>> crewByWeek;

  @override
  State<_CalendarMonthPanel> createState() => _CalendarMonthPanelState();
}

class _CalendarMonthPanelState extends State<_CalendarMonthPanel> {
  int? _activeWeek;

  @override
  void didUpdateWidget(covariant _CalendarMonthPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.month != widget.month || oldWidget.year != widget.year) {
      _activeWeek = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final year = widget.year;
    final month = widget.month;
    final title = '${_deMonths[month - 1]} $year';
    final now = DateTime.now();
    final isCurrentMonth = year == now.year && month == now.month;
    final active = _activeWeek ??
        (widget.weekNumbersInMonth.contains(widget.currentKw) &&
                year == now.year
            ? widget.currentKw
            : (widget.weekNumbersInMonth.isEmpty
                ? null
                : widget.weekNumbersInMonth.first));
    final activeSlots = active == null
        ? const <ShiftSlot>[]
        : (widget.weeks[active] ?? const <ShiftSlot>[]);
    final activeLabel =
        activeSlots.isEmpty ? 'Frei' : activeSlots.first.label;

    return SchichtPanel(
      borderColor:
          isCurrentMonth ? colors.primary : colors.primary.withAlpha(120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Vorheriger Monat',
                onPressed: widget.onPrev,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        color: isCurrentMonth ? colors.primary : colors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.weekNumbersInMonth.isEmpty
                          ? 'Keine Planwochen'
                          : 'KW ${widget.weekNumbersInMonth.first}–${widget.weekNumbersInMonth.last} · Schichten tippen',
                      style: TextStyle(color: colors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Nächster Monat',
                onPressed: widget.onNext,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.canAssign
                ? 'Tag tippen: Personen, Linie, Maschine. KW wählen: ganze Woche setzen.'
                : 'Tag tippen: eigene Schicht setzen.',
            style: TextStyle(color: colors.muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const SizedBox(width: 44),
              for (final d in const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'])
                Expanded(
                  child: Text(
                    d,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: colors.muted,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final wn in widget.weekNumbersInMonth)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: AppPressable(
                      onTap: () => setState(() => _activeWeek = wn),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: active == wn
                              ? colors.primary.withAlpha(40)
                              : colors.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: active == wn
                                ? colors.primary
                                : colors.primary.withAlpha(60),
                          ),
                        ),
                        child: Text(
                          'KW\n$wn',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            height: 1.1,
                            fontWeight: FontWeight.w900,
                            color: active == wn ? colors.primary : colors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                  for (final day in const [
                    'Mo',
                    'Di',
                    'Mi',
                    'Do',
                    'Fr',
                    'Sa',
                    'So',
                  ])
                    Expanded(child: _dayCell(wn, day, colors, now, active)),
                ],
              ),
            ),
          if (widget.weekNumbersInMonth.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'In diesem Monat liegen keine Planwochen. Mit den Pfeilen weiterblättern.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.muted, fontSize: 13),
              ),
            )
          else if (active != null) ...[
            const SizedBox(height: 8),
            Text(
              'KW $active · ganze Woche setzen',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 13,
                color: colors.ink,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: kShiftLabels.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, i) {
                  final option = kShiftLabels[i];
                  return ChoiceChip(
                    label: Text(option),
                    selected: activeLabel == option,
                    onSelected: (_) => widget.onSetWeek(active, option),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Oder einzelnen Tag im Raster tippen, um Schicht und Besetzung zu vergeben.',
              style: TextStyle(color: colors.muted, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }

  Widget _dayCell(
    int wn,
    String day,
    AppColors colors,
    DateTime now,
    int? active,
  ) {
    final slots = widget.weeks[wn] ?? const <ShiftSlot>[];
    ShiftSlot? slot;
    for (final s in slots) {
      if (s.day.startsWith(day)) {
        slot = s;
        break;
      }
    }
    if (slot == null) {
      return const SizedBox(height: 58);
    }
    final datePart = slot.day.split(' ').skip(1).join(' ');
    final bits = datePart.split('.');
    final dayNum = int.tryParse(bits.isNotEmpty ? bits[0] : '') ?? 0;
    final monNum = bits.length > 1 ? int.tryParse(bits[1]) ?? 0 : 0;
    final inMonth = monNum == widget.month;
    final label = slot.label;
    final accent = widget.shift.forLabel(label);
    final isToday = now.year == widget.year &&
        now.month == widget.month &&
        now.day == dayNum &&
        inMonth;
    final crew = widget.crewByWeek[wn] ?? const <ShiftCrewMember>[];
    final dayCrew = [
      for (final c in crew)
        if (c.day == day) c,
    ];
    final crewHint = dayCrew.isEmpty
        ? ''
        : (dayCrew.length == 1
            ? dayCrew.first.name.split(' ').first
            : '${dayCrew.length} Pers.');

    final child = Container(
      height: 58,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
      decoration: BoxDecoration(
        color: inMonth
            ? accent.withAlpha(label == 'Frei' ? 28 : 90)
            : colors.surface.withAlpha(80),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isToday
              ? colors.primary
              : (active == wn && inMonth
                  ? colors.primary.withAlpha(160)
                  : accent.withAlpha(inMonth ? 160 : 40)),
          width: isToday ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            dayNum > 0 ? '$dayNum' : '·',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: inMonth ? colors.ink : colors.muted.withAlpha(120),
            ),
          ),
          Text(
            inMonth
                ? (label == 'Frei'
                    ? 'frei'
                    : (label.length <= 5 ? label : label.substring(0, 4)))
                : '',
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: inMonth ? accent : colors.muted,
            ),
          ),
          if (inMonth && crewHint.isNotEmpty)
            Text(
              crewHint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: colors.ink.withAlpha(180),
              ),
            ),
        ],
      ),
    );

    if (!inMonth) return child;
    final tapped = slot;
    return AppPressable(
      onTap: () {
        setState(() => _activeWeek = wn);
        widget.onTapDay(tapped);
      },
      child: child,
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
    this.compact = false,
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
  final bool compact;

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

    final ordered = [
      for (final day in const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'])
        ...slots.where((s) => s.day.startsWith(day)),
    ];
    final dayRows = ordered.isEmpty ? slots : ordered;

    final header = Row(
            children: [
              Expanded(
                child: Text(
                  'KW $weekNumber · $year${highlight ? ' · diese Woche' : ''}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: highlight ? colors.primary : accent,
                  ),
                ),
              ),
              if (headBits.isNotEmpty)
                Flexible(
                  child: Text(
                    headBits.join(' · '),
                    textAlign: TextAlign.end,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: colors.muted, fontSize: 11),
                  ),
                ),
            ],
          );

    return SchichtPanel(
      borderColor: highlight ? colors.primary : accent.withAlpha(160),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (compact) ...[
            const SizedBox(height: 6),
            Text(
              'Tippen zum Aufklappen · ${dayRows.length} Tage',
              style: TextStyle(color: colors.muted, fontSize: 12),
            ),
          ] else ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: kShiftLabels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, i) {
                final option = kShiftLabels[i];
                return ChoiceChip(
                  label: Text(option),
                  selected: label == option,
                  onSelected: (_) => onSetWeek(option),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < dayRows.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _PhoneDayRow(
              slot: dayRows[i],
              shift: shift,
              nummer: _dayNummer(dayRows[i]),
              timeLabel: _dayTime(dayRows[i]),
              assignment: [
                if (dayRows[i].line.trim().isNotEmpty)
                  'Linie ${dayRows[i].line.trim()}',
                if (dayRows[i].machine.trim().isNotEmpty)
                  'Maschine ${dayRows[i].machine.trim()}',
              ].join(' · '),
              people: [
                for (final c in crew)
                  if (c.day == dayRows[i].day.split(' ').first) c.shortLine,
              ],
              onTap: () => onPickDay(dayRows[i]),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Besetzung diese Woche',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 6),
          if (crew.isEmpty)
            Text(
              'Noch niemand eingeteilt — Leitung / Schichtführer tippt einen Tag und wählt Personen.',
              style: TextStyle(color: colors.muted, fontSize: 12),
            )
          else
            for (final day in const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'])
              if (crew.any((c) => c.day == day))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 28,
                        child: Text(
                          day,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          [
                            for (final c in crew.where((e) => e.day == day))
                              c.nameAndShift,
                          ].join(' · '),
                          style: TextStyle(
                            color: colors.ink,
                            fontSize: 12,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          const SizedBox(height: 8),
          Text(
            'Tag tippen = Details · Monat oben blättern',
            style: TextStyle(color: colors.muted, fontSize: 11),
          ),
          ],
        ],
      ),
    );
  }

  String _dayNummer(ShiftSlot slot) {
    if (slot.label == 'Frei') return 'Frei';
    if (slot.label == 'Urlaub') return 'Urlaub';
    final n = _nummerForSlot(slot, earlyCount, lateCount, nightCount);
    if (n.isNotEmpty) return n;
    return slot.label;
  }

  String _dayTime(ShiftSlot slot) {
    if (slot.label == 'Frei' || slot.time == 'Frei') return '';
    if (slot.label == 'Urlaub') return '';
    return slot.time;
  }
}

class _PhoneDayRow extends StatelessWidget {
  const _PhoneDayRow({
    required this.slot,
    required this.shift,
    required this.nummer,
    required this.timeLabel,
    required this.people,
    required this.onTap,
    this.assignment = '',
  });

  final ShiftSlot slot;
  final ShiftColorTheme shift;
  final String nummer;
  final String timeLabel;
  final String assignment;
  final List<String> people;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final accent = shift.forLabel(slot.label);
    final dayTitle = slot.day.trim().isEmpty ? 'Tag' : slot.day.trim();
    final band = slot.label == 'Frei'
        ? 'frei'
        : (slot.label == 'Urlaub' ? 'Urlaub' : slot.label);

    return AppPressable(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: accent.withAlpha(slot.label == 'Frei' ? 28 : 55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accent.withAlpha(170)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 54,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dayTitle.split(' ').first,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      color: accent,
                    ),
                  ),
                  if (dayTitle.contains(' '))
                    Text(
                      dayTitle.split(' ').skip(1).join(' '),
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nummer,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      band,
                      if (timeLabel.isNotEmpty) timeLabel,
                    ].join(' · '),
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (assignment.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      assignment,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                  if (people.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Wer: ${people.join(' · ')}',
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 12,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ] else if (slot.label != 'Frei' && slot.label != 'Urlaub') ...[
                    const SizedBox(height: 4),
                    Text(
                      'Wer: noch offen',
                      style: TextStyle(
                        color: colors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: colors.muted),
          ],
        ),
      ),
    );
  }
}
