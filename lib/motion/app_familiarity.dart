import 'package:flutter/widgets.dart';

import 'app_motion.dart';

/// How well the user knows a screen: motion is richest the first time and
/// calms down as a screen becomes routine (a full entrance on visit 1, a
/// shorter, closer one on visits 2–4, a quick fade-in from visit 5).
enum MotionFamiliarity { fresh, familiar, habitual }

/// Counts visits per route so entrances calm down with use.
///
/// Wire it once: `GoRouter(observers: [AppFamiliarity.newObserver()], …)`
/// (and `observers:` on each `StatefulShellBranch` / `ShellRoute` whose
/// screens should calm down too — one observer per navigator).
/// `AppReveal` reads it automatically; pass `keepFresh: true` for the
/// screen's signature moment so it always plays in full.
///
/// Counts live in memory for the session. To remember them across launches,
/// call [restore] at start-up with saved counts and save from [onChanged].
/// Turned off from the builder with Tuning → "Calm with use".
abstract final class AppFamiliarity {
  static final Map<String, int> _visits = <String, int>{};

  /// Called after every counted visit (for apps that persist the counts).
  static void Function(Map<String, int> visits)? onChanged;

  static Map<String, int> get visits => Map<String, int>.unmodifiable(_visits);

  static void restore(Map<String, int> visits) {
    _visits
      ..clear()
      ..addAll(visits);
  }

  static void reset() => _visits.clear();

  /// A fresh observer; a NavigatorObserver can watch one navigator only.
  static NavigatorObserver newObserver() => _FamiliarityObserver();

  static String? idOf(Route<dynamic>? route) {
    if (route == null) return null;
    final name = route.settings.name;
    if (name != null && name.isNotEmpty) return name;
    return null;
  }

  static int visitsOf(Route<dynamic>? route) {
    final id = idOf(route);
    if (id == null) return 1;
    return _visits[id] ?? 1;
  }

  static MotionFamiliarity of(BuildContext context) {
    if (!AppMotion.tuning.familiarity) return MotionFamiliarity.fresh;
    final n = visitsOf(ModalRoute.of(context));
    if (n <= 1) return MotionFamiliarity.fresh;
    if (n <= 4) return MotionFamiliarity.familiar;
    return MotionFamiliarity.habitual;
  }

  static void _count(Route<dynamic> route) {
    if (route is! PageRoute) return;
    final id = idOf(route);
    if (id == null) return;
    _visits[id] = (_visits[id] ?? 0) + 1;
    onChanged?.call(visits);
  }
}

class _FamiliarityObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => AppFamiliarity._count(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (newRoute != null) AppFamiliarity._count(newRoute);
  }
}
