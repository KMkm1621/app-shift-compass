import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../assets/app_assets.dart';
import '../models/schicht_models.dart';
import '../motion/app_motion.dart';
import '../motion/app_pressable.dart';
import '../providers/access_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_chrome.dart';
import '../theme/app_colors.dart';

class SchichtShell extends ConsumerWidget {
  const SchichtShell({
    super.key,
    required this.child,
    required this.currentPath,
    this.title,
    this.titleIcon,
    this.showBottomNav = true,
    this.showLogoBar = true,
    this.expandBody = false,
  });

  final Widget child;
  final String currentPath;
  final String? title;
  final IconData? titleIcon;
  final bool showBottomNav;
  final bool showLogoBar;
  /// When true, [child] fills the body and scrolls itself (no outer scroll).
  final bool expandBody;

  static const _tabs = <_TabSpec>[
    _TabSpec('/', 'Home', Icons.home_outlined),
    _TabSpec('/zeit', 'Zeit', Icons.access_time),
    _TabSpec('/maschinen', 'Maschinen', Icons.settings_outlined),
    _TabSpec('/berichte', 'Berichte', Icons.description_outlined),
    _TabSpec('/einstellungen', 'Mehr', Icons.more_horiz),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final account = ref.watch(accessAccountProvider);
    final space = ref.watch(appSettingsProvider);
    final allowed = account?.allowedNavigation ??
        const {'/', '/zeit', '/maschinen', '/berichte', '/einstellungen'};
    return ChromeScope(
      top: colors.background,
      bottom: AppColors.navigation,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned.fill(
              child: _GalaxyFloor(
                brightness: space.galaxyBrightness / 100,
                emphasize: currentPath == '/',
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _StarsPainter(
                    // Soft sparkle only — press photo is the main backdrop.
                    intensity: (space.starIntensity / 100) * 0.25,
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Expanded(
                    child: expandBody
                        ? Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 448),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 20),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (showLogoBar)
                                      _LogoBar(
                                        displayName: account?.displayName ??
                                            SchichtDemo.displayName,
                                        onSignOut: () {
                                          ref
                                              .read(accessProvider.notifier)
                                              .signOut();
                                          context.go('/anmelden');
                                        },
                                      ),
                                    if (title != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 8,
                                          bottom: 12,
                                        ),
                                        child: Row(
                                          children: [
                                            if (titleIcon != null) ...[
                                              Icon(
                                                titleIcon,
                                                color: colors.primary,
                                                size: 28,
                                              ),
                                              const SizedBox(width: 12),
                                            ],
                                            Expanded(
                                              child: Text(
                                                title!,
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    Expanded(child: child),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            child: Center(
                              child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 448),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (showLogoBar)
                                        _LogoBar(
                                          displayName: account?.displayName ??
                                              SchichtDemo.displayName,
                                          onSignOut: () {
                                            ref
                                                .read(accessProvider.notifier)
                                                .signOut();
                                            context.go('/anmelden');
                                          },
                                        ),
                                      if (title != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 8,
                                            bottom: 20,
                                          ),
                                          child: Row(
                                            children: [
                                              if (titleIcon != null) ...[
                                                Icon(
                                                  titleIcon,
                                                  color: colors.primary,
                                                  size: 28,
                                                ),
                                                const SizedBox(width: 12),
                                              ],
                                              Expanded(
                                                child: Text(
                                                  title!,
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      child,
                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                  if (showBottomNav)
                    _BottomNav(
                      currentPath: currentPath,
                      allowed: allowed,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoBar extends StatelessWidget {
  const _LogoBar({required this.displayName, required this.onSignOut});

  final String displayName;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return SizedBox(
      height: 56,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              displayName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: colors.muted),
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: onSignOut,
            icon: const Icon(Icons.logout, size: 15),
            label: const Text('Abmelden'),
            style: TextButton.styleFrom(
              foregroundColor: colors.muted,
              textStyle: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentPath, required this.allowed});

  final String currentPath;
  final Set<String> allowed;

  @override
  Widget build(BuildContext context) {
    final tabs =
        SchichtShell._tabs.where((t) => allowed.contains(t.path)).toList();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.navigation,
        border: Border(top: BorderSide(color: AppColors.of(context).line)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Row(
              children: [
                for (final tab in tabs)
                  Expanded(
                    child: _NavItem(
                      label: tab.label,
                      icon: tab.icon,
                      active: currentPath == tab.path,
                      onTap: () {
                        if (currentPath != tab.path) {
                          context.go(tab.path);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final color = active ? colors.primary : colors.muted;
    return AppPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.md,
        curve: AppMotion.out,
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
        decoration: BoxDecoration(
          color: active ? colors.primary.withAlpha(26) : Colors.transparent,
          border: Border(
            top: BorderSide(
              width: 2,
              color: active ? colors.primary : Colors.transparent,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabSpec {
  const _TabSpec(this.path, this.label, this.icon);
  final String path;
  final String label;
  final IconData icon;
}

class _GalaxyFloor extends StatelessWidget {
  const _GalaxyFloor({this.brightness = 1, this.emphasize = false});

  final double brightness;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final dim = emphasize
        ? (0.72 + 0.28 * brightness.clamp(0.0, 1.0)).clamp(0.72, 1.0)
        : (0.35 + 0.45 * brightness.clamp(0.0, 1.0)).clamp(0.35, 0.9);
    final topA = emphasize ? 70 : 150;
    final midA = emphasize ? 40 : 120;
    final botA = emphasize ? 160 : 190;
    return ColoredBox(
      color: const Color(0xFF0A1018),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Opacity(
            opacity: dim,
            child: Image.asset(
              AppAssets.kbaPress,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.2),
              errorBuilder: (_, _, _) => Image.asset(
                AppAssets.galaxy,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.expand(),
              ),
            ),
          ),
          // Keep panels readable over the press hall.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0A1018).withAlpha(topA),
                  const Color(0xFF0A1018).withAlpha(midA),
                  const Color(0xFF0A1018).withAlpha(botA),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  const _StarsPainter({this.intensity = 1});

  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFF4F6F9)
          .withAlpha((210 * intensity.clamp(0.0, 1.0)).round());
    const points = <Offset>[
      Offset(20, 30),
      Offset(120, 80),
      Offset(200, 150),
      Offset(60, 190),
      Offset(260, 40),
      Offset(160, 230),
      Offset(43, 106),
      Offset(91, 248),
      Offset(236, 214),
      Offset(285, 125),
      Offset(146, 14),
      Offset(8, 253),
    ];
    for (double x = 0; x < size.width; x += 307) {
      for (double y = 0; y < size.height; y += 277) {
        for (final point in points) {
          canvas.drawCircle(Offset(x + point.dx, y + point.dy), 0.8, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StarsPainter oldDelegate) =>
      oldDelegate.intensity != intensity;
}

class SchichtPanel extends StatelessWidget {
  const SchichtPanel({
    super.key,
    required this.child,
    this.borderColor,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final Color? borderColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface.withAlpha(220),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor ?? colors.line),
      ),
      child: child,
    );
  }
}

class SchichtIconBox extends StatelessWidget {
  const SchichtIconBox({
    super.key,
    required this.icon,
    required this.accent,
    this.size = 36,
  });

  final IconData icon;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withAlpha(38),
        border: Border.all(color: accent.withAlpha(130)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, color: accent, size: size == 44 ? 24 : 20),
    );
  }
}

class SchichtSegmented extends StatelessWidget {
  const SchichtSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: colors.ink,
                  backgroundColor: value == option
                      ? colors.primary
                      : Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                onPressed: () => onChanged(option),
                child: Text(option, textAlign: TextAlign.center),
              ),
            ),
        ],
      ),
    );
  }
}
