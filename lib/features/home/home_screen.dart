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
import '../../providers/schicht_provider.dart';
import '../../theme/app_colors.dart';
import '../../ui/schicht_shell.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final clock = ref.watch(timeClockProvider);
    final account = ref.watch(accessAccountProvider);
    final colors = AppColors.of(context);
    final tiles = schichtTiles
        .where((t) => account?.allowedTiles.contains(t.path) ?? true)
        .toList();
    final name = account?.displayName ?? SchichtDemo.displayName;

    return SchichtShell(
      currentPath: '/',
      showLogoBar: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppReveal(
            index: 0,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.primary.withAlpha(38),
                    border: Border.all(color: colors.primary.withAlpha(130)),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: SvgPicture.asset(
                    AppAssets.iconFactory,
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      colors.primary,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'SchichtZeit',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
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
                  SchichtDemo.shiftLabel,
                  style: TextStyle(color: colors.muted),
                ),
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

class _TileCard extends StatelessWidget {
  const _TileCard({required this.tile});

  final SchichtTile tile;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final highlight = tile.path == '/stoerung';
    return AppPressable(
      onTap: () {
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
