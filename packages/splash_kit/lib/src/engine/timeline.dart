import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'ease.dart';

// The Web Animations model of the HTML kit, in Flutter: a splash's intro is a
// list of tracks (`Tk`, one per `c.anim(...)` call), each with keyframes
// (`Kf`) on a named part. A `Part` widget reads its values at the current
// time. Every track fills both ways (its first keyframe holds before its
// delay, its last after its end), and for each property the track created
// last wins — exactly how the browser composes `el.animate(…, {fill:'both'})`.

/// A length in CSS terms: px plus a percentage of the reference size.
@immutable
class Len {
  const Len(this.px, [this.pct = 0]);
  const Len.pct(this.pct) : px = 0;
  final double px;

  /// Fraction (50 % = .5).
  final double pct;
  double of(double ref) => px + pct * ref;
  static Len lerp(Len a, Len b, double t) => Len(a.px + (b.px - a.px) * t, a.pct + (b.pct - a.pct) * t);
}

/// A CSS transform as translate → perspective → rotateX → rotateY → rotate
/// → skew → scale (what the browser interpolates to when the lists differ).
/// [xp]/[yp] are fractions of the element's own size (`translateY(110%)` →
/// yp: 1.1). [persp] is `perspective(px)` (0 = none); a parent's CSS
/// `perspective` is written on the child the same way.
///
/// Two other orders the HTML writes: [x2] / [y2] are a second translate
/// written **after** the rotations and scale (`rotate(a) translate(x, y)`,
/// `perspective(p) rotateX(a) translateY(y)`, `scale(s) rotate(a)
/// translateX(x)`): it moves the element along its own turned axes. With
/// [perspFirst] the perspective comes before [x] / [y] (`perspective(p)
/// translate(x, y) rotateY(a)`, a translate seen through the perspective).
@immutable
class Tf {
  const Tf(
      {this.x = 0,
      this.y = 0,
      this.xp = 0,
      this.yp = 0,
      this.rot = 0,
      this.rotX = 0,
      this.rotY = 0,
      this.persp = 0,
      double? s,
      double? sx,
      double? sy,
      this.skewX = 0,
      this.skewY = 0,
      this.x2 = 0,
      this.y2 = 0,
      this.perspFirst = false})
      : sx = sx ?? s ?? 1,
        sy = sy ?? s ?? 1;
  final double x, y, xp, yp, rot, rotX, rotY, persp, sx, sy, skewX, skewY;

  /// A translate after rotate / skew / scale, in the element's turned
  /// (and scaled) axes — see the class doc.
  final double x2, y2;

  /// `perspective(p)` written before the translate (see the class doc).
  final bool perspFirst;
  static const none = Tf();

  @override
  bool operator ==(Object other) =>
      other is Tf &&
      other.x == x &&
      other.y == y &&
      other.xp == xp &&
      other.yp == yp &&
      other.rot == rot &&
      other.rotX == rotX &&
      other.rotY == rotY &&
      other.persp == persp &&
      other.sx == sx &&
      other.sy == sy &&
      other.skewX == skewX &&
      other.skewY == skewY &&
      other.x2 == x2 &&
      other.y2 == y2 &&
      other.perspFirst == perspFirst;
  @override
  int get hashCode => Object.hash(x, y, xp, yp, rot, rotX, rotY, persp, sx, sy, skewX, skewY, x2, y2, perspFirst);

  static Tf lerp(Tf a, Tf b, double t) => Tf(
        x: a.x + (b.x - a.x) * t,
        y: a.y + (b.y - a.y) * t,
        xp: a.xp + (b.xp - a.xp) * t,
        yp: a.yp + (b.yp - a.yp) * t,
        rot: a.rot + (b.rot - a.rot) * t,
        rotX: a.rotX + (b.rotX - a.rotX) * t,
        rotY: a.rotY + (b.rotY - a.rotY) * t,
        // A perspective holds (it is not animated between none and a value).
        persp: a.persp == 0 ? b.persp : (b.persp == 0 ? a.persp : a.persp + (b.persp - a.persp) * t),
        sx: a.sx + (b.sx - a.sx) * t,
        sy: a.sy + (b.sy - a.sy) * t,
        skewX: a.skewX + (b.skewX - a.skewX) * t,
        skewY: a.skewY + (b.skewY - a.skewY) * t,
        x2: a.x2 + (b.x2 - a.x2) * t,
        y2: a.y2 + (b.y2 - a.y2) * t,
        perspFirst: a.perspFirst || b.perspFirst,
      );

  Matrix4 matrix(Size size) {
    final Matrix4 m;
    if (perspFirst && persp > 0) {
      m = Matrix4.identity()
        ..setEntry(3, 2, -1 / persp)
        ..translateByDouble(x + xp * size.width, y + yp * size.height, 0, 1);
    } else {
      m = Matrix4.identity()..translateByDouble(x + xp * size.width, y + yp * size.height, 0, 1);
      if (persp > 0) m.multiply(Matrix4.identity()..setEntry(3, 2, -1 / persp));
    }
    if (rotX != 0) m.rotateX(rotX * math.pi / 180);
    if (rotY != 0) m.rotateY(rotY * math.pi / 180);
    if (rot != 0) m.rotateZ(rot * math.pi / 180);
    if (skewX != 0 || skewY != 0) m.multiply(Matrix4.skew(skewX * math.pi / 180, skewY * math.pi / 180));
    m.scaleByDouble(sx, sy, 1, 1);
    if (x2 != 0 || y2 != 0) m.translateByDouble(x2, y2, 0, 1);
    return m;
  }
}

/// A CSS clip-path shape. Two shapes interpolate when they are the same kind
/// (and, for polygons, have the same number of points).
@immutable
sealed class ClipShape {
  const ClipShape();
  Path path(Size s);
  static ClipShape lerp(ClipShape a, ClipShape b, double t) {
    if (a is ClipInset && b is ClipInset) {
      final ra = a.cornerRadii, rb = b.cornerRadii;
      return ClipInset(Len.lerp(a.top, b.top, t), Len.lerp(a.right, b.right, t), Len.lerp(a.bottom, b.bottom, t), Len.lerp(a.left, b.left, t),
          radius: a.radius + (b.radius - a.radius) * t,
          radii: a.radii == null && b.radii == null ? null : [for (var i = 0; i < 4; i++) ra[i] + (rb[i] - ra[i]) * t]);
    }
    if (a is ClipCircle && b is ClipCircle) {
      return ClipCircle(Len.lerp(a.r, b.r, t), cx: Len.lerp(a.cx, b.cx, t), cy: Len.lerp(a.cy, b.cy, t));
    }
    if (a is ClipEllipse && b is ClipEllipse) {
      return ClipEllipse(Len.lerp(a.rx, b.rx, t), Len.lerp(a.ry, b.ry, t), cx: Len.lerp(a.cx, b.cx, t), cy: Len.lerp(a.cy, b.cy, t));
    }
    if (a is ClipPoly && b is ClipPoly && a.points.length == b.points.length) {
      return ClipPoly([for (var i = 0; i < a.points.length; i++) (Len.lerp(a.points[i].$1, b.points[i].$1, t), Len.lerp(a.points[i].$2, b.points[i].$2, t))]);
    }
    return t < .5 ? a : b; // discrete, as in CSS
  }
}

/// `inset(top right bottom left round radius)`; [radii] is the per-corner
/// form `round tl tr br bl` (it replaces [radius]; each corner interpolates).
class ClipInset extends ClipShape {
  const ClipInset(this.top, this.right, this.bottom, this.left, {this.radius = 0, this.radii});

  /// `inset(t r b l)` with every side in % (fractions).
  ClipInset.pct(double t, double r, double b, double l, {this.radius = 0, this.radii})
      : top = Len.pct(t),
        right = Len.pct(r),
        bottom = Len.pct(b),
        left = Len.pct(l);
  static final full = ClipInset.pct(0, 0, 0, 0);
  final Len top, right, bottom, left;
  final double radius;

  /// Corner radii `[topLeft, topRight, bottomRight, bottomLeft]` (CSS order).
  final List<double>? radii;

  /// The four corner radii (from [radii], else [radius] on each).
  List<double> get cornerRadii => radii ?? [radius, radius, radius, radius];
  @override
  Path path(Size s) {
    final r = Rect.fromLTRB(left.of(s.width), top.of(s.height), s.width - right.of(s.width), s.height - bottom.of(s.height));
    if (r.width <= 0 || r.height <= 0) return Path();
    final q = radii;
    if (q == null) return Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)));
    return Path()
      ..addRRect(RRect.fromRectAndCorners(r,
          topLeft: Radius.circular(q[0]), topRight: Radius.circular(q[1]), bottomRight: Radius.circular(q[2]), bottomLeft: Radius.circular(q[3])));
  }
}

/// `circle(r at cx cy)`; % of r is of the box diagonal / √2 (CSS).
class ClipCircle extends ClipShape {
  const ClipCircle(this.r, {this.cx = const Len.pct(.5), this.cy = const Len.pct(.5)});
  final Len r, cx, cy;
  @override
  Path path(Size s) {
    final ref = math.sqrt(s.width * s.width + s.height * s.height) / math.sqrt2;
    final rr = r.of(ref);
    if (rr <= 0) return Path();
    return Path()..addOval(Rect.fromCircle(center: Offset(cx.of(s.width), cy.of(s.height)), radius: rr));
  }
}

/// `ellipse(rx ry at cx cy)`.
class ClipEllipse extends ClipShape {
  const ClipEllipse(this.rx, this.ry, {this.cx = const Len.pct(.5), this.cy = const Len.pct(.5)});
  final Len rx, ry, cx, cy;
  @override
  Path path(Size s) {
    final a = rx.of(s.width), b = ry.of(s.height);
    if (a <= 0 || b <= 0) return Path();
    return Path()..addOval(Rect.fromCenter(center: Offset(cx.of(s.width), cy.of(s.height)), width: a * 2, height: b * 2));
  }
}

/// `path('…')` in px (a fixed path; two of them switch discretely). Build
/// the [Path] once (e.g. with `parseSvgPath`) and reuse it.
class ClipSvg extends ClipShape {
  const ClipSvg(this.shape);
  final Path shape;
  @override
  Path path(Size s) => shape;
}

/// `polygon(x y, …)`.
class ClipPoly extends ClipShape {
  const ClipPoly(this.points);

  /// Every point in px.
  ClipPoly.px(List<(double, double)> pts) : points = [for (final p in pts) (Len(p.$1), Len(p.$2))];

  /// Every point in % (fractions).
  ClipPoly.pct(List<(double, double)> pts) : points = [for (final p in pts) (Len.pct(p.$1), Len.pct(p.$2))];
  final List<(Len, Len)> points;
  @override
  Path path(Size s) => Path()..addPolygon([for (final p in points) Offset(p.$1.of(s.width), p.$2.of(s.height))], true);
}

/// One keyframe: only the properties it names are animated from it. [off]
/// is the CSS `offset` (null = spaced evenly); [ease] is the easing of the
/// segment that starts here (CSS keyframe `easing`).
@immutable
class Kf {
  const Kf({this.off, this.ease, this.o, this.t, this.clip, this.blur, this.draw, this.color, this.color2, this.v, this.tr});
  final double? off;
  final Curve? ease;

  /// opacity
  final double? o;

  /// transform
  final Tf? t;

  /// The CSS `translate` property (and `rotate` / `scale`, the individual
  /// transform properties), animated apart from `transform`: applied
  /// before [t] (outside it), so `translate: 0 12px` moves the element on
  /// screen whatever its `transform` turns or scales. `translate: 0 12px`
  /// → `Kf(tr: Tf(y: 12))`; a `%` → `Tf(yp:)`. Its own property: a track
  /// that animates only [t] leaves it alone, and the other way round.
  final Tf? tr;
  final ClipShape? clip;

  /// filter: blur(px)
  final double? blur;

  /// Stroke drawn, 0..1 (`strokeDashoffset` 1 → 0 with pathLength 1).
  final double? draw;

  /// background / fill colour
  final Color? color;

  /// a second colour (text colour, stroke colour …)
  final Color? color2;

  /// A free number a part can read (e.g. a counter's value, a width).
  final double? v;
}

/// One key of an absolute-time timeline ([Tk.tl]): its time [ms] from the
/// start of the intro and the properties at it (as [Kf]); [ease] is the
/// segment from this key to the next.
@immutable
class At {
  const At(this.ms, {this.ease, this.o, this.t, this.tr, this.clip, this.blur, this.draw, this.color, this.color2, this.v});
  final double ms;
  final Curve? ease;
  final double? o;
  final Tf? t, tr;
  final ClipShape? clip;
  final double? blur, draw;
  final Color? color, color2;
  final double? v;
}

/// One animation on one part — `c.anim(el, frames, {dur, ease, delay})`.
@immutable
class Tk {
  Tk(this.part, this.frames, {int dur = 400, Curve ease = Ease.out, num delay = 0, Spring? spring, this.iterations = 1, this.alternate = false, this.add = false, this.oklab = false})
      : dur = spring?.durationMs ?? dur,
        ease = spring?.curve ?? ease,
        delay = delay.toDouble();

  /// A stroke drawn on: `strokeDasharray '1 1'`, `strokeDashoffset` 1 → 0.
  /// engine.js turns that into dash '1 2' from offset 1.02, so nothing shows
  /// for the first 2 % of the timing — draw −.02 → 1 here.
  Tk.draw(String part, {required int dur, Curve ease = Ease.inOut, num delay = 0})
      : this(part, const [Kf(draw: -.02), Kf(draw: 1)], dur: dur, ease: ease, delay: delay);

  /// A variant file's `tl(c, el, keys)`: one multi-step animation written
  /// in absolute times ([At.ms]) — it starts at the first key, ends at the
  /// last, and each segment eases on its key's `ease` ([ease] when the key
  /// sets none; the track itself is linear).
  factory Tk.tl(String part, List<At> keys, {Curve ease = Ease.out}) {
    final t0 = keys.first.ms, t1 = keys.last.ms;
    return Tk(
      part,
      [
        for (final k in keys)
          Kf(off: (k.ms - t0) / (t1 - t0), ease: k.ease ?? ease, o: k.o, t: k.t, tr: k.tr, clip: k.clip, blur: k.blur, draw: k.draw, color: k.color, color2: k.color2, v: k.v),
      ],
      dur: (t1 - t0).round(),
      ease: Ease.linear,
      delay: t0,
    );
  }

  /// A variant file's `cut(c, el, on, off, end)`: a hard cut — the part
  /// switches on (opacity 0 → 1 in 1 ms) at [on] and, with [off], off again
  /// at [off]; one linear [Tk.tl] from 0 to [end].
  factory Tk.cut(String part, double on, double? off, double end) => Tk.tl(part, [
        const At(0, o: 0, ease: Ease.linear),
        At(on, o: 0, ease: Ease.linear),
        At(on + 1, o: 1, ease: Ease.linear),
        if (off != null) ...[At(off, o: 1, ease: Ease.linear), At(off + 1, o: 0, ease: Ease.linear)],
        At(end, o: off != null ? 0 : 1, ease: Ease.linear),
      ]);
  final String part;
  final List<Kf> frames;
  final int dur;
  final Curve ease;

  /// ms before it starts; may be fractional (the HTML computes some delays,
  /// e.g. 267.5 ms). The timeline's reported lengths round, as engine.js.
  final double delay;

  /// `double.infinity` for loops.
  final double iterations;
  final bool alternate;

  /// `composite: 'add'` — its transform is applied on top of the winner's,
  /// and its opacity is added to the opacity underneath (the sum is clamped
  /// to 0..1 at the end, as the browser does: `[{opacity: 0}, {opacity: -1}]`
  /// fades out an element at 1).
  final bool add;

  /// Colours interpolate in Oklab, as the browser does when a keyframe
  /// colour is a `color-mix()` (non-legacy) result; hex / rgb stay sRGB.
  final bool oklab;

  double get end => iterations.isInfinite ? double.infinity : delay + dur * iterations;

  /// Progress through the keyframes at [ms] after the timeline started.
  double progress(double ms) {
    final local = ms - delay;
    if (local <= 0 || dur <= 0) return local <= 0 ? ease.transform(0) : ease.transform(1);
    final total = dur * iterations;
    if (local >= total) {
      final odd = alternate && iterations.isFinite && iterations.round().isEven;
      return ease.transform(odd ? 0 : 1);
    }
    final it = (local / dur).floor();
    var p = (local - it * dur) / dur;
    if (alternate && it.isOdd) p = 1 - p;
    return ease.transform(p);
  }
}

/// The values of one part at one moment.
@immutable
class PartValues {
  const PartValues({this.o = 1, this.t = Tf.none, this.adds = const [], this.clip, this.blur = 0, this.draw = 1, this.color, this.color2, this.v, this.tr = Tf.none});
  final double o;
  final Tf t;

  /// The CSS `translate` (/ `rotate` / `scale`) property ([Kf.tr]).
  final Tf tr;
  final List<Tf> adds;
  final ClipShape? clip;
  final double blur, draw;
  final Color? color, color2;
  final double? v;
  static const rest = PartValues();
}

double _lerp(double a, double b, double t) => a + (b - a) * t;

/// Evaluates every track of a timeline at a moment.
class Timeline {
  Timeline(this.tracks) {
    for (final tk in tracks) {
      (_byPart[tk.part] ??= []).add(tk);
    }
  }
  final List<Tk> tracks;
  final Map<String, List<Tk>> _byPart = {};

  bool has(String part) => _byPart.containsKey(part);

  /// When the last finite track ends (the intro length).
  int get endMs => tracks.isEmpty ? 0 : tracks.map((t) => t.end).where((e) => e.isFinite).fold<double>(0, math.max).round();

  /// When the first track starts moving (its delay).
  int get firstChangeMs => tracks.isEmpty ? 0 : tracks.map((t) => t.delay).reduce(math.min).round();

  PartValues at(String part, double ms, [PartValues base = PartValues.rest]) {
    final list = _byPart[part];
    if (list == null) return base;
    double o = base.o, blur = base.blur, draw = base.draw;
    double? v = base.v;
    Tf t = base.t, tr = base.tr;
    ClipShape? clip = base.clip;
    Color? color = base.color, color2 = base.color2;
    final adds = <Tf>[...base.adds];
    for (final tk in list) {
      final p = tk.progress(ms);
      T? prop<T>(T? Function(Kf) get, T Function(T, T, double) lerp, T rest) => _sample<T>(tk.frames, p, get, lerp, rest);
      if (tk.add) {
        final x = prop<Tf>((k) => k.t, Tf.lerp, Tf.none);
        if (x != null) adds.add(x);
        final ao = prop<double>((k) => k.o, _lerp, 0);
        if (ao != null) o += ao;
        continue;
      }
      o = prop<double>((k) => k.o, _lerp, 1) ?? o;
      t = prop<Tf>((k) => k.t, Tf.lerp, Tf.none) ?? t;
      tr = prop<Tf>((k) => k.tr, Tf.lerp, Tf.none) ?? tr;
      clip = prop<ClipShape>((k) => k.clip, ClipShape.lerp, ClipInset.full) ?? clip;
      blur = prop<double>((k) => k.blur, _lerp, 0) ?? blur;
      draw = prop<double>((k) => k.draw, _lerp, 1) ?? draw;
      v = prop<double>((k) => k.v, _lerp, 0) ?? v;
      final cl = tk.oklab ? oklabLerp : (Color a, Color b, double x) => Color.lerp(a, b, x)!;
      color = prop<Color>((k) => k.color, cl, transparent) ?? color;
      color2 = prop<Color>((k) => k.color2, cl, transparent) ?? color2;
    }
    return PartValues(o: o.clamp(0.0, 1.0), t: t, adds: adds, clip: clip, blur: math.max(0, blur), draw: draw.clamp(0.0, 1.0), color: color, color2: color2, v: v, tr: tr);
  }

  static const transparent = Color(0x00000000);

  /// The value of one property at keyframe progress [p] (null = this track
  /// does not animate it). Offsets are computed as the browser does; a
  /// missing first / last keyframe takes the property's resting value.
  static T? _sample<T>(List<Kf> frames, double p, T? Function(Kf) get, T Function(T, T, double) lerp, T rest) {
    final offs = _offsets(frames);
    final pts = <(double, T, Curve?)>[];
    for (var i = 0; i < frames.length; i++) {
      final v = get(frames[i]);
      if (v != null) pts.add((offs[i], v, frames[i].ease));
    }
    if (pts.isEmpty) return null;
    if (pts.first.$1 > 0) pts.insert(0, (0, rest, frames.first.ease));
    if (pts.last.$1 < 1) pts.add((1, rest, null));
    if (p <= pts.first.$1) {
      // Before the first keyframe (or overshoot below 0): extrapolate the first segment.
      if (pts.length > 1 && p < 0) return _seg<T>(pts[0], pts[1], p, lerp);
      return pts.first.$2;
    }
    if (p >= pts.last.$1) {
      if (pts.length > 1 && p > 1) return _seg<T>(pts[pts.length - 2], pts.last, p, lerp);
      return pts.last.$2;
    }
    for (var i = 0; i < pts.length - 1; i++) {
      if (p >= pts[i].$1 && p <= pts[i + 1].$1) return _seg<T>(pts[i], pts[i + 1], p, lerp);
    }
    return pts.last.$2;
  }

  static T _seg<T>((double, T, Curve?) a, (double, T, Curve?) b, double p, T Function(T, T, double) lerp) {
    final span = b.$1 - a.$1;
    var local = span <= 0 ? 1.0 : (p - a.$1) / span;
    final c = a.$3;
    if (c != null && local >= 0 && local <= 1) local = c.transform(local);
    return lerp(a.$2, b.$2, local);
  }

  static List<double> _offsets(List<Kf> frames) {
    final n = frames.length;
    final out = List<double?>.generate(n, (i) => frames[i].off);
    if (n == 1) return [out[0] ?? 1];
    out[0] ??= 0;
    out[n - 1] ??= 1;
    var i = 0;
    while (i < n) {
      if (out[i] != null) {
        i++;
        continue;
      }
      final a = i - 1;
      var b = i;
      while (out[b] == null) {
        b++;
      }
      for (var k = a + 1; k < b; k++) {
        out[k] = out[a]! + (out[b]! - out[a]!) * (k - a) / (b - a);
      }
      i = b;
    }
    return out.cast<double>();
  }
}

/// Provides the running timeline and its time to every [Part] below, plus
/// later [layers] (wait loop, exit) on their own clocks, each overriding the
/// properties it animates.
class TimelineScope extends InheritedWidget {
  const TimelineScope({super.key, required this.timeline, required this.ms, this.layers = const [], required super.child});
  final Timeline timeline;
  final double ms;
  final List<(Timeline, double)> layers;

  static TimelineScope? maybeOf(BuildContext c) => c.dependOnInheritedWidgetOfExactType<TimelineScope>();

  /// Whether any of the timelines in play has a track for [part].
  bool animates(String part) => timeline.has(part) || layers.any((l) => l.$1.has(part));

  PartValues values(String part) {
    var v = timeline.at(part, ms);
    for (final (tl, t) in layers) {
      if (tl.has(part)) v = tl.at(part, t, v);
    }
    return v;
  }

  @override
  bool updateShouldNotify(TimelineScope old) => true;
}

/// An element of a splash: applies its part's opacity, transform (about
/// [origin], like CSS `transform-origin`), clip-path and blur to [child].
class Part extends StatelessWidget {
  const Part(this.name, {super.key, required this.child, this.origin = Alignment.center, this.hiddenUntilAnimated = false}) : _builder = null;

  /// A part whose look depends on its values (stroke draw, colour, counters):
  /// [builder] gets them; opacity / transform / clip / blur are still applied.
  const Part.builder(this.name, {super.key, required Widget Function(BuildContext, PartValues) builder, this.origin = Alignment.center, this.hiddenUntilAnimated = false})
      : child = null,
        _builder = builder;

  /// Not painted (its size kept) while no timeline in play has a track for
  /// it — e.g. a mask or ring only the exit uses (the HTML adds it then).
  final bool hiddenUntilAnimated;

  final String name;
  final Widget? child;
  final Alignment origin;
  final Widget Function(BuildContext, PartValues)? _builder;

  /// A part's values at this moment, without applying them — for effects
  /// [applyValues] does not cover (a parent's perspective, a colour filter).
  static PartValues valuesOf(BuildContext context, String name) => TimelineScope.maybeOf(context)?.values(name) ?? PartValues.rest;

  @override
  Widget build(BuildContext context) {
    final scope = TimelineScope.maybeOf(context);
    if (hiddenUntilAnimated && !(scope?.animates(name) ?? false)) return Visibility.maintain(visible: false, child: child ?? _builder!(context, PartValues.rest));
    final v = scope?.values(name) ?? PartValues.rest;
    return applyValues(v, _builder != null ? _builder(context, v) : child!, origin: origin);
  }
}

/// Wraps [child] in the visual effect of [v] (shared by [Part]). With
/// [stable] the wrappers are always there (identity at rest), so the
/// child's state survives when the values start or stop changing (used for
/// the first screen under the splash, which must not be rebuilt).
Widget applyValues(PartValues v, Widget child, {Alignment origin = Alignment.center, bool stable = false}) {
  if (stable) {
    final clip = v.clip;
    return Opacity(
      opacity: v.o,
      child: _TfBox(
        tf: v.t,
        adds: v.adds,
        tr: v.tr,
        origin: origin,
        child: ClipPath(
          clipper: clip == null ? null : _ShapeClipper(clip),
          clipBehavior: clip == null ? Clip.none : Clip.antiAlias,
          child: ImageFiltered(enabled: v.blur > .01, imageFilter: ui.ImageFilter.blur(sigmaX: v.blur, sigmaY: v.blur, tileMode: TileMode.decal), child: child),
        ),
      ),
    );
  }
  Widget w = child;
  if (v.blur > .01) {
    w = ImageFiltered(imageFilter: ui.ImageFilter.blur(sigmaX: v.blur, sigmaY: v.blur, tileMode: TileMode.decal), child: w);
  }
  final clip = v.clip;
  if (clip != null) w = ClipPath(clipper: _ShapeClipper(clip), child: w);
  final hasT = v.t != Tf.none || v.adds.isNotEmpty || v.tr != Tf.none;
  if (hasT) w = _TfBox(tf: v.t, adds: v.adds, tr: v.tr, origin: origin, child: w);
  if (v.o < 1) w = Opacity(opacity: v.o, child: w);
  return w;
}

class _ShapeClipper extends CustomClipper<Path> {
  _ShapeClipper(this.clip);
  final ClipShape clip;
  @override
  Path getClip(Size size) => clip.path(size);
  @override
  bool shouldReclip(_ShapeClipper old) => old.clip != clip;
}

/// Transform that knows its own size (for % translations and the origin).
class _TfBox extends SingleChildRenderObjectWidget {
  const _TfBox({required this.tf, required this.adds, this.tr = Tf.none, required this.origin, super.child});
  final Tf tf;
  final List<Tf> adds;
  final Tf tr;
  final Alignment origin;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTf(tf, adds, origin, tr);
  @override
  void updateRenderObject(BuildContext context, _RenderTf r) => r
    ..tf = tf
    ..adds = adds
    ..tr = tr
    ..origin = origin;
}

class _RenderTf extends RenderProxyBox {
  _RenderTf(this._tf, this._adds, this._origin, this._tr);
  Tf _tf;
  List<Tf> _adds;
  Alignment _origin;
  Tf _tr;
  set tf(Tf v) {
    if (v == _tf) return;
    _tf = v;
    markNeedsPaint();
  }

  set tr(Tf v) {
    if (v == _tr) return;
    _tr = v;
    markNeedsPaint();
  }

  set adds(List<Tf> v) {
    _adds = v;
    markNeedsPaint();
  }

  set origin(Alignment v) {
    _origin = v;
    markNeedsPaint();
  }

  Matrix4 get _matrix {
    final o = _origin.alongSize(size);
    final m = Matrix4.translationValues(o.dx, o.dy, 0);
    // The individual `translate` / `rotate` / `scale` properties come first.
    if (_tr != Tf.none) m.multiply(_tr.matrix(size));
    m.multiply(_tf.matrix(size));
    for (final a in _adds) {
      m.multiply(a.matrix(size));
    }
    m.translateByDouble(-o.dx, -o.dy, 0, 1);
    return m;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(transform: _matrix, position: position, hitTest: (r, p) => super.hitTest(r, position: p));

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    final m = _matrix;
    final det = m.determinant();
    if (det.abs() < 1e-9) return; // scale 0: nothing to paint
    layer = context.pushTransform(needsCompositing, offset, m, super.paint, oldLayer: layer is TransformLayer ? layer as TransformLayer : null);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.multiply(_matrix);
}

/// CSS `perspective: depth` with `perspective-origin` on a parent: its
/// transformed children are seen through it (flat children are unchanged).
class Perspective extends StatelessWidget {
  const Perspective({super.key, required this.depth, this.origin = Alignment.center, required this.child});
  final double depth;
  final Alignment origin;
  final Widget child;
  @override
  Widget build(BuildContext context) => Transform(alignment: origin, transform: Matrix4.identity()..setEntry(3, 2, -1 / depth), child: child);
}

/// Colour interpolation in Oklab (the browser's for `color-mix()` colours),
/// with premultiplied alpha as CSS Color 4 and Chrome do: L, a, b are
/// weighted by each side's alpha, so a semi-transparent end pulls the hue
/// less (measured in Chrome: `color-mix(in srgb, #fff 35%, transparent)` →
/// `#b9f19d` at 50 % is `oklab(.9257 −.0659 .0645 / .675)`, this exactly).
/// Two colours of the same alpha (every opaque pair) blend as before.
Color oklabLerp(Color a, Color b, double t) {
  final alpha = a.a + (b.a - a.a) * t;
  if (alpha <= 0) return const Color(0x00000000);
  if (a.a == b.a) return _oklabStraight(a, b, t);
  return _oklabStraight(a.withValues(alpha: 1), b.withValues(alpha: 1), b.a * t / alpha).withValues(alpha: alpha);
}

Color _oklabStraight(Color a, Color b, double t) {
  List<double> lab(Color c) {
    double lin(double x) => x <= .04045 ? x / 12.92 : math.pow((x + .055) / 1.055, 2.4).toDouble();
    final r = lin(c.r), g = lin(c.g), bl = lin(c.b);
    final l = math.pow(.4122214708 * r + .5363325363 * g + .0514459929 * bl, 1 / 3).toDouble();
    final m = math.pow(.2119034982 * r + .6806995451 * g + .1073969566 * bl, 1 / 3).toDouble();
    final s = math.pow(.0883024619 * r + .2817188376 * g + .6299787005 * bl, 1 / 3).toDouble();
    return [
      .2104542553 * l + .7936177850 * m - .0040720468 * s,
      1.9779984951 * l - 2.4285922050 * m + .4505937099 * s,
      .0259040371 * l + .7827717662 * m - .8086757660 * s,
    ];
  }

  final x = lab(a), y = lab(b);
  final ll = x[0] + (y[0] - x[0]) * t, aa = x[1] + (y[1] - x[1]) * t, bb = x[2] + (y[2] - x[2]) * t;
  final l = math.pow(ll + .3963377774 * aa + .2158037573 * bb, 3).toDouble();
  final m = math.pow(ll - .1055613458 * aa - .0638541728 * bb, 3).toDouble();
  final s = math.pow(ll - .0894841775 * aa - 1.2914855480 * bb, 3).toDouble();
  double enc(double v) {
    final c = v.clamp(0.0, 1.0);
    return c <= .0031308 ? c * 12.92 : 1.055 * math.pow(c, 1 / 2.4) - .055;
  }

  return Color.from(
    alpha: a.a + (b.a - a.a) * t,
    red: enc(4.0767416621 * l - 3.3077115913 * m + .2309699292 * s),
    green: enc(-1.2684380046 * l + 2.6097574011 * m - .3413193965 * s),
    blue: enc(-.0041960863 * l - .7034186147 * m + 1.7076147010 * s),
  );
}
