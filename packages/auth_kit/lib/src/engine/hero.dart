import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'color.dart';
import 'controller.dart';
import 'fonts.dart';

/// `sp(x, a, b)`: x mapped from a..b to 0..1, clamped (the heroes' step).
double heroSp(double x, double a, double b) =>
    math.min(1, math.max(0, (x - a) / (b - a)));

/// `back(t)`: the heroes' overshooting landing (1 + 2.2 (t−1)³ + 1.2 (t−1)²).
double heroBack(double t) =>
    1 + 2.2 * math.pow(t - 1, 3) + 1.2 * math.pow(t - 1, 2);

/// One frame of a vector hero: what it needs to draw itself.
class AuHeroFrame {
  const AuHeroFrame({
    required this.q,
    required this.colors,
    this.state,
    this.t = 0,
    this.err = 1,
    this.errKind,
    this.still = false,
    this.reduced = false,
    this.type = 'sans',
  });

  /// The design's headline face (`axes.type`: sans · serif · grotesk), for words drawn in a scene
  /// with `var(--au-display)`; use [display].
  final String type;

  /// `font: <weight> <size>px var(--au-display)` in viewBox units.
  TextStyle display({
    required double size,
    double weight = 700,
    Color? color,
  }) => AuFonts.display(
    type,
    size: size,
    weight: weight,
    color: color,
    height: 1,
  );

  /// A frozen still (checks and parity): draw the finished look, no idle life, no one-off motion.
  final bool still;

  /// Reduce Motion is on: no idle life and no one-off motion either (kept looks still show).
  final bool reduced;

  /// The sign-in clock (0..1): .1 welcome · .2 → .85 the form fills · .9 sending · 1 you're in.
  final double q;
  final AuColors colors;

  /// The kept look of an error (`invalid wrong code locked failed offline`), null when calm.
  final String? state;

  /// Idle time in seconds (0 for stills and Reduce Motion).
  final double t;

  /// The one-off error answer's progress (0 → 1 over its run; 1 = finished or none).
  final double err;
  final String? errKind;
}

/// A vector hero (heroes/motifs/*.js `make(c, box)`), ported as a painter.
/// The HTML contract maps one to one:
///   `show(q)`      → [AuHeroFrame.q] (the engine's spring drives it)
///   `state(kind)`  → [AuHeroFrame.state] (kept until the user types)
///   `error(kind)`  → [AuHeroFrame.err] / [errKind] (a one-off of [errorMs])
///   idle life      → [AuHeroFrame.t] (stops for stills and Reduce Motion)
abstract class AuVectorHero {
  const AuVectorHero();

  /// The SVG's viewBox size.
  Size get viewBox;

  /// The SVG box (`style="width:min(310px,88%);…"`): its width for a hero area [w] wide.
  double boxWidth(double w) => math.min(310, w * .88);

  /// How long the one-off error answer runs.
  int get errorMs => 440;

  /// Whether the idle life moves (steam, drift): the engine ticks [AuHeroFrame.t] only then.
  bool get idle => true;

  /// Paints the scene in viewBox units (the canvas is already fitted).
  void paint(Canvas canvas, AuHeroFrame f);
}

/// The registry of ported scenes by motif id (`design.motif`).
final Map<String, AuVectorHero> kAuMotifs = {};

/// Draws a vector hero in its box and runs its clock: a critically damped
/// spring towards [AuthController.heroTarget] (k 90, never overshoots), a
/// first step of at most .03 on the very next frame (engine.js `vectorHero`),
/// the idle time and the one-off error answer.
class AuHeroView extends StatefulWidget {
  const AuHeroView({super.key, required this.c, required this.hero});
  final AuthController c;
  final AuVectorHero hero;
  @override
  State<AuHeroView> createState() => _AuHeroViewState();
}

class _AuHeroViewState extends State<AuHeroView>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  double q = 0, vq = 0, target = 0, t = 0;
  Duration? _last;
  int _errTick = 0;
  double _errAt = -1; // idle seconds when the error answer started
  final Stopwatch _clock = Stopwatch()..start();

  AuthController get c => widget.c;
  bool get calm => c.still || c.reduced;

  @override
  void initState() {
    super.initState();
    _errTick = c.heroErrTick;
    target = c.heroTarget();
    q = target; // the first frame shows the target at once (engine.js updateHero(!!opts.state) / show)
    if (!calm) q = 0;
    c.addListener(_update);
    _update();
  }

  @override
  void didUpdateWidget(AuHeroView o) {
    super.didUpdateWidget(o);
    if (o.c != c) {
      o.c.removeListener(_update);
      c.addListener(_update);
    }
  }

  void _update() {
    target = c.heroTarget();
    if (c.heroErrTick != _errTick) {
      _errTick = c.heroErrTick;
      if (!calm && c.heroErr != null && c.heroErr != 'offline') {
        _errAt = _clock.elapsedMilliseconds / 1000;
      }
    }
    if (calm) {
      q = target;
      vq = 0;
      if (mounted) setState(() {});
      return;
    }
    final dq = ((target - q) * .4).clamp(-.03, .03);
    q += dq;
    if (!_ticker.isActive) {
      _last = null;
      _ticker.start();
    }
    if (mounted) setState(() {});
  }

  void _tick(Duration now) {
    final dt = math.min(
      .05,
      _last == null ? 0.0 : (now - _last!).inMicroseconds / 1e6,
    );
    _last = now;
    const k = 90.0;
    final d = 2 * math.sqrt(k);
    vq += (-k * (q - target) - d * vq) * dt;
    q += vq * dt;
    t = _clock.elapsedMilliseconds / 1000;
    final springing = !((q - target).abs() < .001 && vq.abs() < .01);
    if (!springing) {
      q = target;
      vq = 0;
    }
    final erring = _errAt >= 0 && t - _errAt < widget.hero.errorMs / 1000;
    if (!springing && !widget.hero.idle && !erring) _ticker.stop();
    setState(() {});
  }

  @override
  void dispose() {
    c.removeListener(_update);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errP = _errAt < 0
        ? 1.0
        : ((_clock.elapsedMilliseconds / 1000 - _errAt) /
                  (widget.hero.errorMs / 1000))
              .clamp(0.0, 1.0);
    return LayoutBuilder(
      builder: (context, box) {
        final h = widget.hero, vb = h.viewBox;
        final w = h.boxWidth(box.maxWidth);
        final ht = math.min(w * vb.height / vb.width, box.maxHeight);
        return Center(
          child: SizedBox(
            width: w,
            height: ht,
            child: CustomPaint(
              painter: _HeroPainter(
                h,
                AuHeroFrame(
                  q: q,
                  colors: c.colors,
                  state: c.heroErr,
                  t: calm ? 0 : t,
                  err: errP,
                  errKind: c.heroErr,
                  still: c.still,
                  reduced: c.reduced,
                  type: c.ax.type,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroPainter extends CustomPainter {
  _HeroPainter(this.h, this.f);
  final AuVectorHero h;
  final AuHeroFrame f;
  @override
  void paint(Canvas canvas, Size size) {
    final vb = h.viewBox;
    final s = math.min(size.width / vb.width, size.height / vb.height);
    canvas.save();
    canvas.translate(
      (size.width - vb.width * s) / 2,
      (size.height - vb.height * s) / 2,
    );
    canvas.scale(s);
    h.paint(canvas, f);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeroPainter o) => true;
}
