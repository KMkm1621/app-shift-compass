import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../assets/app_assets.dart';
import '../../models/schicht_models.dart';
import '../../motion/app_reveal.dart';
import '../../providers/access_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class BerichteScreen extends ConsumerWidget {
  const BerichteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final name =
        ref.watch(accessAccountProvider)?.displayName ?? SchichtDemo.displayName;
    final now = DateTime.now();
    final week = _isoWeek(now);
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    final period =
        'KW $week (${_fmt(monday)} – ${_fmt(sunday)})';

    final surchargeRows = const [
      ('Nachtzuschlag 25 %', '0,00 €'),
      ('Überstundenzuschlag 0 %', '0,00 €'),
      ('Sonntagszuschlag 25 %', '0,00 €'),
      ('Samstagszuschlag 40 %', '0,00 €'),
      ('Spätschichtzuschlag 65 %', '0,00 €'),
      ('Zuschlag 80 %', '0,00 €'),
      ('Zuschlag 105 %', '0,00 €'),
      ('Zuschlag 120 %', '0,00 €'),
    ];

    return SchichtShell(
      currentPath: '/berichte',
      title: 'Wochenbericht (DIN A6)',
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
                    'KI-Erklärung: steuerfrei oder steuerpflichtig?',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Diese Woche gibt es noch keine abgeschlossenen Schichten',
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
            index: 1,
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
                    const _WhiteRow(
                      label: 'Arbeitszeit gesamt',
                      value: '0:00 h',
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
            index: 2,
            child: FilledButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('PDF-Vorschau folgt in der nächsten Version.'),
                  ),
                );
              },
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('PDF erstellen'),
            ),
          ),
          const SizedBox(height: 10),
          AppReveal(
            index: 3,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: colors.surface,
                foregroundColor: colors.ink,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bericht an Abteilungsleiter vorgemerkt.'),
                  ),
                );
              },
              icon: const Icon(Icons.send_outlined),
              label: const Text('An Abteilungsleiter senden'),
            ),
          ),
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
