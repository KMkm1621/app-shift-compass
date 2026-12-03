import 'package:flutter/material.dart';

import '../../models/schicht_models.dart';
import '../../motion/app_count_up.dart';
import '../../motion/app_progress.dart';
import '../../motion/app_reveal.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class StatistikScreen extends StatelessWidget {
  const StatistikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final total = SchichtDemo.weekHours.fold<double>(0, (a, b) => a + b);
    final maxH = SchichtDemo.weekHours.reduce((a, b) => a > b ? a : b);

    return SchichtShell(
      currentPath: '/einstellungen',
      title: 'Statistik',
      titleIcon: Icons.bar_chart_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: SchichtPanel(
              child: Row(
                children: [
                  AppProgressRing(
                    value: (total / 40).clamp(0.0, 1.0),
                    size: 88,
                    stroke: 8,
                    color: colors.primary,
                    track: colors.line,
                    child: AppCountUp(
                      value: total,
                      format: (v) => v.toStringAsFixed(1),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Stunden diese Woche',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Ziel 40 h · Überstunden ${SchichtDemo.overtime}',
                          style: TextStyle(color: colors.muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppReveal(
            index: 1,
            child: SchichtPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tagesverlauf',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 140,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var i = 0; i < SchichtDemo.weekHours.length; i++)
                          Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: FractionallySizedBox(
                                        heightFactor: maxH == 0
                                            ? 0
                                            : (SchichtDemo.weekHours[i] / maxH)
                                                .clamp(0.05, 1.0),
                                        widthFactor: 1,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: i == 4
                                                ? colors.primary
                                                : colors.primary.withAlpha(90),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    SchichtDemo.weekLabels[i],
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: colors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppReveal(
            index: 2,
            child: SchichtPanel(
              child: Column(
                children: [
                  _StatRow(label: 'Anwesenheit', value: '98 %'),
                  _StatRow(label: 'Durchschnitt / Tag', value: '7,4 h'),
                  _StatRow(label: 'Zuschläge Spät', value: '12,5 h'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(color: colors.muted))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
