import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../assets/app_assets.dart';
import '../../models/schicht_models.dart';
import '../../motion/app_count_up.dart';
import '../../motion/app_pressable.dart';
import '../../motion/app_reveal.dart';
import '../../providers/access_provider.dart';
import '../../providers/tour_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/schicht_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clock = ref.watch(timeClockProvider);
    final account = ref.watch(accessAccountProvider);
    final plan = ref.watch(planCatalogProvider);
    final colors = AppColors.of(context);
    final tour = ref.watch(tourProvider);
    final needsTour = account != null &&
        tour.hydrated &&
        !tour.doneFor(account.email);
    final tiles = schichtTiles
        .where((t) => account?.allowedTiles.contains(t.path) ?? true)
        .toList();
    final name = account?.displayName ?? SchichtDemo.displayName;
    final now = DateTime.now();
    final dayNames = const ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
    final todayKey =
        '${dayNames[now.weekday - 1]} ${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.';
    final email = account?.email.toLowerCase();
    final mySlots = email != null && plan.byEmail.containsKey(email)
        ? plan.byEmail[email]!
        : plan.mine;
    ShiftSlot? todaySlot;
    for (final s in mySlots) {
      if (s.year == now.year && s.day.startsWith(todayKey.split(' ').first) &&
          s.day.contains(
            '${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.',
          )) {
        todaySlot = s;
        break;
      }
    }
    final lineText = (todaySlot?.line.trim().isNotEmpty ?? false)
        ? todaySlot!.line.trim()
        : '';
    final machineText = (todaySlot?.machine.trim().isNotEmpty ?? false)
        ? todaySlot!.machine.trim()
        : '';
    final shiftText = todaySlot == null || todaySlot.label == 'Frei'
        ? 'Heute frei'
        : [
            todaySlot.label,
            if (todaySlot.detail.trim().isNotEmpty) todaySlot.detail.trim(),
            if (lineText.isNotEmpty) lineText,
            if (machineText.isNotEmpty) machineText,
          ].join(' · ');
    final assignmentParts = <String>[
      if (lineText.isNotEmpty) 'Linie $lineText',
      if (machineText.isNotEmpty) 'Maschine $machineText',
    ];

    return SchichtShell(
      currentPath: '/',
      showLogoBar: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 190,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      AppAssets.kbaPress,
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.25),
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: colors.surface,
                        child: Icon(
                          Icons.precision_manufacturing_outlined,
                          color: colors.muted,
                          size: 48,
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withAlpha(30),
                            Colors.black.withAlpha(150),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: colors.primary.withAlpha(55),
                                  border: Border.all(
                                    color: colors.primary.withAlpha(160),
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: SvgPicture.asset(
                                  AppAssets.iconFactory,
                                  width: 22,
                                  height: 22,
                                  colorFilter: ColorFilter.mode(
                                    colors.onPrimary,
                                    BlendMode.srcIn,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'SchichtZeit',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          const Text(
                            'KBA Druckmaschine',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Dein Schicht-Hintergrund in der Halle',
                            style: TextStyle(
                              color: Colors.white.withAlpha(210),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppReveal(
            index: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${SchichtDemo.greeting}, $name',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  shiftText,
                  style: TextStyle(color: colors.muted),
                ),
                if (assignmentParts.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Eingeteilt: ${assignmentParts.join(' · ')}',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ] else if (todaySlot != null && todaySlot.label != 'Frei') ...[
                  const SizedBox(height: 4),
                  Text(
                    'Noch keine Linie/Maschine eingetragen',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppReveal(
            index: 2,
            child: SchichtPanel(
              borderColor: clock.running ? colors.primary : colors.line,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Heute erfasst',
                              style: TextStyle(
                                fontSize: 14,
                                color: colors.muted,
                              ),
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                AppCountUp(
                                  value: clock.elapsed.inMinutes.toDouble(),
                                  format: (v) {
                                    final total = v.round();
                                    final h = total ~/ 60;
                                    final m = total % 60;
                                    return '$h:${m.toString().padLeft(2, '0')} h';
                                  },
                                  style: const TextStyle(
                                    fontSize: 34,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Überstunden ${SchichtDemo.overtime} • Zuschläge ${SchichtDemo.surcharge}',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row( // layout-ok
                          children: [
                            Icon(
                              Icons.circle,
                              size: 8,
                              color: clock.running
                                  ? colors.success
                                  : colors.muted,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              clock.running ? 'Läuft' : 'Beendet',
                              style: TextStyle(
                                fontSize: 12,
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.go('/zeit'),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            clock.running
                                ? 'Zeit läuft – öffnen'
                                : 'Arbeit beginnen',
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right, size: 18),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          AppReveal(
            index: 3,
            child: AppPressable(
              onTap: () async {
                final email = account?.email;
                if (email != null) {
                  await ref.read(tourProvider.notifier).reset(email);
                }
                if (context.mounted) context.go('/tour');
              },
              child: SchichtPanel(
                borderColor: colors.primary.withAlpha(110),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.primary.withAlpha(40),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.ondemand_video_outlined,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            needsTour
                                ? 'Erklär-Tour starten'
                                : 'Erklär-Tour nochmal',
                            style: TextStyle(
                              color: colors.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            needsTour
                                ? 'Kurz erklärt mit Ton — direkt von der Startseite'
                                : 'App-Erklärung mit Ton erneut anhören',
                            style: TextStyle(
                              color: colors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: colors.muted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (var i = 0; i < tiles.length; i++)
                    SizedBox(
                      width: width,
                      child: AppReveal(
                        index: 4 + i,
                        child: _TileCard(tile: tiles[i]),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TileCard extends ConsumerWidget {
  const _TileCard({required this.tile});

  final SchichtTile tile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final highlight = tile.path == '/stoerung' || tile.path == '/tour';
    return AppPressable(
      onTap: () async {
        if (tile.path == '/tour') {
          final email = ref.read(accessAccountProvider)?.email;
          if (email != null) {
            await ref.read(tourProvider.notifier).reset(email);
          }
          if (context.mounted) context.go('/tour');
          return;
        }
        if (tile.path == '/zeit' ||
            tile.path == '/maschinen' ||
            tile.path == '/berichte') {
          context.go(tile.path);
        } else {
          context.push(tile.path);
        }
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: highlight
              ? colors.primary.withAlpha(40)
              : colors.surface.withAlpha(220),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlight ? colors.primary.withAlpha(90) : colors.line,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SchichtIconBox(icon: tile.icon, accent: tile.accent),
            const SizedBox(height: 12),
            Text(
              tile.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: colors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
