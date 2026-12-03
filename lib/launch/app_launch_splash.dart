// SchichtZeit launch splash — factory mark + wordmark on the galaxy floor.
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../assets/app_assets.dart';
import '../motion/app_motion.dart';
import '../theme/app_colors.dart';

/// Space-floor splash: galaxy wash, blue factory mark, SchichtZeit wordmark.
class AppLaunchSplash extends StatefulWidget {
  const AppLaunchSplash({super.key, required this.child});

  final Widget child;

  static const projectName = 'SchichtZeit';

  static TransitionBuilder wrap([TransitionBuilder? inner]) =>
      (context, child) => AppLaunchSplash(
            child: inner != null
                ? inner(context, child)
                : (child ?? const SizedBox.shrink()),
          );

  static bool _opensElsewhere() {
    final base = Uri.base;
    final q = base.queryParameters;
    if (q['fg_flow'] == '1' || q['fg_gallery'] == '1') return true;
    final f = base.fragment;
    return f.startsWith('/') && f.length > 1 && !f.startsWith('/?');
  }

  static final bool _skip = _opensElsewhere();

  @override
  State<AppLaunchSplash> createState() => _AppLaunchSplashState();
}

class _AppLaunchSplashState extends State<AppLaunchSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  bool _done = AppLaunchSplash._skip;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: AppMotion.xl + AppMotion.md,
    );
    if (!_done) {
      SchedulerBinding.instance.endOfFrame.then((_) {
        if (!mounted) return;
        _ctrl.forward().whenComplete(() {
          if (!mounted) return;
          setState(() => _done = true);
        });
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;
    final colors = AppColors.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final fade = (1 - ((_ctrl.value - 0.75) / 0.25).clamp(0.0, 1.0));
            final scale = 0.92 +
                (0.08 *
                    AppMotion.enter.transform(
                      _ctrl.value.clamp(0.0, 1.0),
                    ));
            return Opacity(
              opacity: fade,
              child: ColoredBox(
                color: const Color(0xFF020202),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      AppAssets.galaxy,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.expand(),
                    ),
                    Center(
                      child: Transform.scale(
                        scale: scale,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SvgPicture.asset(
                              AppAssets.iconFactory,
                              width: 72,
                              height: 72,
                              colorFilter: ColorFilter.mode(
                                colors.primary,
                                BlendMode.srcIn,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'SchichtZeit',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
