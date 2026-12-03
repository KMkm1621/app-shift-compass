import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'app_motion.dart';
import 'motion_experiment.g.dart';
import 'src/motion_experiment_transport.dart'
    if (dart.library.io) 'src/motion_experiment_transport_io.dart' as transport;

// motion_experiment.g.dart builds MotionTuning variants through this import.
export 'motion_tuning.dart' show MotionHapticsLevel, MotionQuality, MotionTuning;

/// A motion A/B test, host-written to `motion_experiment.g.dart` from the
/// builder (Preview → Feel → A/B test). Inactive by default.
class MotionExperimentConfig {
  const MotionExperimentConfig({
    this.id = '',
    this.projectId = '',
    this.endpoint = '',
    this.goal = '',
    this.variants = const <MotionTuning>[],
  });

  final String id;
  final String projectId;

  /// Where the app reports `exposure` and the goal event.
  final String endpoint;

  /// The event that counts as success, e.g. `checkout_done`.
  final String goal;

  /// Version A and version B of the motion feel.
  final List<MotionTuning> variants;

  bool get active => id.isNotEmpty && endpoint.isNotEmpty && goal.isNotEmpty && variants.length == 2;
}

/// Motion that learns from real users.
///
/// When the builder started an A/B test, each session of the published app
/// plays version A or B of the motion feel (`AppMotion.tuning`) and reports
/// an `exposure`. Call [goal] once where the user completes the flow that
/// matters (order placed, booking confirmed, habit logged) — the builder
/// compares how often each version gets there and applies the winner.
///
/// `start()` runs in `main()` (seeded). Debug builds and the web preview never
/// test: they show the designed feel. Nothing is sent when no test runs.
abstract final class AppMotionExperiment {
  static MotionExperimentConfig? _config;
  static String _session = '';
  static final Set<String> _sent = <String>{};

  /// 0 = version A, 1 = version B, null = no test running.
  static int? variant;

  static void start({MotionExperimentConfig config = appMotionExperiment, math.Random? random}) {
    if (!config.active || variant != null) return;
    if (kDebugMode || kIsWeb) return;
    final r = random ?? math.Random.secure();
    variant = r.nextInt(2);
    _session = List<String>.generate(20, (_) => r.nextInt(36).toRadixString(36)).join();
    _config = config;
    AppMotion.tuning = config.variants[variant!];
    _send('exposure');
  }

  /// The user reached the goal. Counted once per session.
  static void goal([String? name]) {
    final c = _config;
    if (c == null || variant == null) return;
    final event = name ?? c.goal;
    if (event != c.goal || !_sent.add(event)) return;
    _send(event);
  }

  static void _send(String event) {
    final c = _config!;
    transport.postMotionEvent(c.endpoint, <String, Object?>{
      'projectId': c.projectId,
      'experiment': c.id,
      'variant': variant,
      'event': event,
      'session': _session,
    });
  }
}
