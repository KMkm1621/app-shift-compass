import 'dart:math' as math;

import 'package:flutter/animation.dart';

import 'ease.dart';
import 'timeline.dart';

/// The small motion helpers most HTML variant files define at their top
/// (`draw`, `fadeIn`, `fadeUp` / `rise`, `blurIn`, `show`, `pop`, `ripple`),
/// with the same keyframes. Their default durations differ from file to
/// file, so every duration here is passed in — copy it from the file.
abstract final class Moves {
  /// `draw(c, el, delay, dur, ease)`: a stroke drawn on (see [Tk.draw]).
  static Tk draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Tk.draw(part, dur: dur, ease: ease, delay: delay);

  /// `fadeIn`: opacity 0 → 1 on [Ease.out].
  static Tk fadeIn(String part, num delay, int dur) => Tk(part, const [Kf(o: 0), Kf(o: 1)], dur: dur, ease: Ease.out, delay: delay);

  /// `fadeUp` / `rise`: opacity 0 → 1 and translateY(dy) → none on [Ease.out].
  static Tk fadeUp(String part, num delay, int dur, double dy) => Tk(part, [Kf(o: 0, t: Tf(y: dy)), const Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);

  /// `blurIn`: [fadeUp] plus blur(b) → 0.
  static Tk blurIn(String part, num delay, int dur, double dy, [double blur = 6]) =>
      Tk(part, [Kf(o: 0, t: Tf(y: dy), blur: blur), const Kf(o: 1, t: Tf(), blur: 0)], dur: dur, ease: Ease.out, delay: delay);

  /// `fadeOut`: opacity 1 → 0 on [Ease.out].
  static Tk fadeOut(String part, num delay, int dur) => Tk(part, const [Kf(o: 1), Kf(o: 0)], dur: dur, ease: Ease.out, delay: delay);

  /// `growX`: scaleX(0) → scaleX(1) (a bar or a rule growing from its
  /// `transform-origin`; give the part `origin: Alignment.centerLeft` for
  /// `0 50%`).
  static Tk growX(String part, num delay, int dur, [Curve ease = Ease.out]) => Tk(part, const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: dur, ease: ease, delay: delay);

  /// `show(c, el, delay)`: appears at once (1 ms, linear) — or over [dur]
  /// with [ease].
  static Tk show(String part, num delay, [int dur = 1, Curve ease = Ease.linear]) => Tk(part, const [Kf(o: 0), Kf(o: 1)], dur: dur, ease: ease, delay: delay);

  /// A spring pop: scale [from] → 1 on [spring], opacity on its own short
  /// [Ease.out] of [fadeMs].
  static List<Tk> pop(String part, num delay, {Spring? spring, double from = .8, int fadeMs = 160}) => [
        Tk(part, const [Kf(o: 0), Kf(o: 1)], dur: fadeMs, ease: Ease.out, delay: delay),
        Tk(part, [Kf(t: Tf(s: from)), const Kf(t: Tf())], spring: spring ?? Spring.pop, delay: delay),
      ];

  /// One track, opacity 0 → 1 and scale [from] → 1 together on the same
  /// timing (`{opacity: 0, transform: scale(s)} → {opacity: 1, transform:
  /// none}` in one `c.anim`): on a [spring] the opacity rides the spring
  /// too (clamped at 1 while it overshoots) — unlike [pop], whose fade has
  /// its own short ease.
  static Tk scaleIn(String part, num delay, {double from = .8, int dur = 300, Curve ease = Ease.out, Spring? spring}) =>
      Tk(part, [Kf(o: 0, t: Tf(s: from)), const Kf(o: 1, t: Tf())], dur: dur, ease: ease, delay: delay, spring: spring);

  /// A ring that appears at its delay at [opacity] and spreads from scale
  /// [s0] to [s1], fading out (hidden before it starts).
  static Tk ripple(String part, num delay, int dur, double s0, double s1, double opacity) => Tk(
      part,
      [
        Kf(o: 0, t: Tf(s: s0), off: 0),
        Kf(o: opacity, t: Tf(s: s0), off: .01, ease: Ease.out),
        Kf(o: 0, t: Tf(s: s1), off: 1),
      ],
      dur: dur,
      ease: Ease.linear,
      delay: delay);

  /// The dasharray of a `pathLength="1"` stroke moved by its offset:
  /// `stroke-dasharray: 1 2` (one dash the path's length, a longer gap).
  static const List<double> lineDash = [1, 2];

  /// A moving dash: `stroke-dashoffset` [from] → [to] (`c.anim(el,
  /// [{strokeDashoffset: a}, {strokeDashoffset: b}])`), carried by `Kf(v:)`.
  /// Read it where the stroke is painted:
  /// `Part.builder(part, builder: (_, v) => SvgPaint(shapes: [SvgShape.path(d,
  /// dash: Moves.lineDash, dashOffset: v.v ?? rest, pathLength: 1)]))` —
  /// `rest` is the offset with no track (e.g. 1.02 = not drawn yet). With
  /// [Moves.lineDash] on pathLength 1, offset 1 → 0 draws the line on and
  /// 0 → −1 runs it off its end (a timer pie sweeping shut); any fixed
  /// dasharray scrolls by the offset (a tape running).
  static Tk dashMove(String part, double from, double to, num delay, int dur, [Curve ease = Ease.inOut]) => Tk(part, [Kf(v: from), Kf(v: to)], dur: dur, ease: ease, delay: delay);

  /// One `pathLength="1"` dash track that draws a stroke on (offset 1.02 →
  /// 0, on [ease]), holds it from [holdFrom] to [holdTo] (fractions of
  /// [dur]), then runs it off its end (0 → [end], on [ease]); the track
  /// itself is linear. Read it as in [dashMove] (rest 1.02, or [end] when
  /// the stroke should stay gone without the track).
  static Tk drawErase(String part, int dur, {required double holdFrom, required double holdTo, double end = -1, Curve ease = Ease.inOut, num delay = 0}) => Tk(
      part,
      [
        Kf(v: 1.02, off: 0, ease: ease),
        Kf(v: 0, off: holdFrom),
        Kf(v: 0, off: holdTo, ease: ease),
        Kf(v: end, off: 1),
      ],
      dur: dur,
      ease: Ease.linear,
      delay: delay);

  /// Damped pendulum angles (deg) for evenly spaced keyframes:
  /// base + A·e^(−kt)·cos(ωt), the last one exactly at [base].
  static List<double> pendulum(double amp, double secs, {double k = 5, double w = 12, int n = 24, double base = 0}) => List.generate(n + 1, (i) {
        final t = i / n * secs;
        final th = i == n ? 0.0 : amp * math.exp(-k * t) * math.cos(w * t);
        return double.parse((base + th).toStringAsFixed(2));
      });
}
