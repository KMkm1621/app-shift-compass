import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/widgets.dart';

import 'args.dart';
import 'logo.dart';
import 'svg.dart';
import 'text.dart';

/// The app's logo mark — `Splash.mark()` in engine.js: the same 18 drawn
/// marks in a 64 × 64 box, stroked so draw-on motions can trace them.
/// [draw] / [drawEach] draw the strokes on (0..1).
class Mark extends StatelessWidget {
  const Mark(this.a, {super.key, this.size = 64, this.color, this.kind, this.draw = 1, this.drawEach, this.paths = true, this.letter = true, this.strokeWidth});
  final SplashArgs a;
  final double size;
  final Color? color;

  /// Every stroke this wide (viewBox units) instead of the mark's own —
  /// the HTML rewriting each `stroke-width` (dsn-a.js `markW`). Fills and
  /// the monogram's letter are left as they are.
  final double? strokeWidth;

  /// Overrides `a.mark` (e.g. the bag icon on the home screen).
  final String? kind;
  final double draw;
  final List<double>? drawEach;

  /// Paint the stroked / filled shapes (false: the monogram's letter alone,
  /// for a letter animated apart from its square).
  final bool paths;

  /// Paint the monogram's letter (false: the shapes alone; drawn marks have
  /// no letter).
  final bool letter;

  /// The drawn marks; any other kind is the monogram (a rounded square and
  /// the brand's initial).
  static const drawn = {'bag', 'tag', 'arch', 'knot', 'leaf', 'star', 'bowl', 'cup', 'pin', 'shield', 'spark', 'check', 'chat', 'globe', 'book', 'wave', 'play', 'note', 'pad', 'paper', 'lens', 'brush', 'sun', 'cloud', 'house', 'wrench', 'key', 'cross', 'pill', 'paw', 'heart', 'tooth', 'car', 'bolt', 'case', 'ticket', 'ball', 'trophy', 'rings'};

  /// Whether [kind] (a `mark` arg) is the monogram (not a drawn mark and
  /// not the app's own logo).
  static bool isMonogram(String kind) => !drawn.contains(kind) && !SplashLogos.isLogo(kind);

  /// Whether [kind] is an app logo given as an image (it has no lines to
  /// trace: [shapes] is empty and [Mark] shows the image, fading with the draw).
  static bool isImageLogo(String kind) => SplashLogos.of(kind)?.isImage ?? false;

  /// The monogram's letter for [a] (the brand's initial, upper case; 'S'
  /// when the brand is empty).
  static String letterOf(SplashArgs a) {
    final t = a.brand.trim();
    return t.isEmpty ? 'S' : t[0].toUpperCase();
  }

  /// Whether engine.js gives this piece of a mark `pathLength="1"` (a
  /// stroke that draws on): the stroked paths and circles, the monogram's
  /// square, an app logo's paths — not the filled dots, nor the letter.
  static bool drawsOn(SvgShape s) => s.stroke != null || s.fillFollowsDraw || s.asPath;

  /// For each of [shapes] of [kind]: its turn among the pieces that draw on
  /// ([drawsOn]; 0, 1, 2 … in DOM order), null for a piece that does not.
  /// [rects] false leaves the monogram's `<rect>` out (a
  /// `path[pathLength], circle[pathLength]` selector). Read with
  /// `c.mark(drawEach: [for (final s in slots) s == null ? 1 : draw(s)])`.
  static List<int?> drawSlots(String kind, {bool rects = true}) {
    var n = 0;
    return [for (final s in shapes(kind, const Color(0xFF000000))) drawsOn(s) && (rects || s.rect == null) ? n++ : null];
  }

  /// [shapes] with every stroke [width] wide (null: [shapes] as they are) —
  /// see [strokeWidth].
  static List<SvgShape> widened(List<SvgShape> shapes, double? width) =>
      width == null ? shapes : [for (final s in shapes) s.stroke == null ? s : s.copyWith(width: width)];

  /// [n] points spread evenly along the drawn shapes of mark [kind]
  /// (`Mark.shapes` with opacity > 0, walked one after another), in px of
  /// the mark drawn at [size] — the variant files' `sample(svg, n, {first,
  /// start})` over `getTotalLength` / `getPointAtLength`. [first] keeps the
  /// first shape only (the outline); [start] puts point 0 on the shape's
  /// start (where a draw begins) instead of half a step in. A mark with
  /// nothing to trace (an image logo) gives a ring of radius .4 × [size].
  static List<Offset> samplePoints(String kind, double size, int n, {bool first = false, bool start = false}) {
    final k = size / 64; // the mark's viewBox is 64 wide
    var els = shapes(kind, const Color(0xFF000000)).where((s) => s.opacity > 0).toList();
    if (first && els.isNotEmpty) els = [els.first];
    final ms = [for (final e in els) e.path.computeMetrics().toList()];
    final lens = [for (final m in ms) m.fold<double>(0, (t, x) => t + x.length)];
    final total = lens.fold<double>(0, (t, x) => t + x);
    if (total <= 0) {
      return [for (var i = 0; i < n; i++) Offset(size / 2 + math.cos(i / n * 6.283) * size * .4, size / 2 + math.sin(i / n * 6.283) * size * .4)];
    }
    return [
      for (var i = 0; i < n; i++)
        () {
          var d = ((i + (start ? 0 : .5)) / n) * total;
          var j = 0;
          while (j < els.length - 1 && d > lens[j]) {
            d -= lens[j];
            j++;
          }
          final p = pointAlong(ms[j], math.min(d, lens[j]));
          return Offset(p.dx * k, p.dy * k);
        }(),
    ];
  }

  /// The point [d] along [contours] walked one after another (SVG
  /// `getPointAtLength` on a path of several sub-paths: the moves add
  /// nothing); past the end, the last point.
  static Offset pointAlong(List<PathMetric> contours, double d) {
    for (final m in contours) {
      if (d <= m.length) return m.getTangentForOffset(d)?.position ?? Offset.zero;
      d -= m.length;
    }
    if (contours.isEmpty) return Offset.zero;
    final last = contours.last;
    return last.getTangentForOffset(last.length)?.position ?? Offset.zero;
  }

  static List<SvgShape> shapes(String kind, Color c, {bool stroke = false}) {
    final logo = SplashLogos.of(kind);
    if (logo != null) return logo.isImage ? const [] : logoShapes(logo, c);
    SvgShape p(String d, double w, {double opacity = 1}) => SvgShape.path(d, stroke: c, width: w, opacity: opacity);
    SvgShape circ(double x, double y, double r, double w, {double opacity = 1}) => SvgShape.circle(x, y, r, stroke: c, width: w, opacity: opacity);
    switch (kind) {
      case 'bag':
        return [p('M14 22h36l-3 32H17z', 4), p('M24 22v-4a8 8 0 0 1 16 0v4', 4)];
      case 'tag':
        return [p('M10 32 32 10h20v20L30 52z', 4), SvgShape.circle(43, 21, 4, fill: c)];
      case 'arch':
        return [p('M14 54V30a18 18 0 0 1 36 0v24', 5), p('M26 54V34a6 6 0 0 1 12 0v20', 5)];
      case 'knot':
        return [p('M32 32C24 22 8 20 8 32s16 10 24 0 24-10 24 0-16 10-24 0z', 5.5), circ(32, 32, 26, 3, opacity: .35)];
      case 'leaf':
        return [p('M14 50C14 26 30 14 52 12c0 24-14 38-38 38zM14 50 38 26', 4.5)];
      case 'star':
        return [p('M32 8l6.5 15.5L55 25l-12.5 11 4 17L32 44l-14.5 9 4-17L9 25l16.5-1.5z', 4.5)];
      case 'bowl':
        return [p('M8 30h48a24 24 0 0 1-48 0z', 4.5), p('M24 22c-2-4 2-6 0-10M34 22c-2-4 2-6 0-10M44 22c-2-4 2-6 0-10', 4)];
      case 'cup':
        return [p('M12 24h34v14a17 17 0 0 1-34 0z', 4.5), p('M46 28h4a7 7 0 0 1 0 14h-5M10 58h38', 4)];
      case 'pin':
        return [p('M32 58S12 38 12 25a20 20 0 0 1 40 0c0 13-20 33-20 33z', 4.5), circ(32, 25, 7, 4.5)];
      case 'shield':
        return [p('M32 6 54 14v16c0 14-9 24-22 28C19 54 10 44 10 30V14z', 4.5), p('M22 31l7 7 13-14', 4.5)];
      case 'spark':
        return [p('M32 6c2 14 8 20 22 26-14 6-20 12-22 26-2-14-8-20-22-26 14-6 20-12 22-26z', 4.5)];
      case 'check':
        return [circ(32, 32, 25, 4.5), p('M20 33l8 8 16-17', 5)];
      case 'chat':
        return [p('M10 16a8 8 0 0 1 8-8h28a8 8 0 0 1 8 8v20a8 8 0 0 1-8 8H28L16 56V44h0a8 8 0 0 1-6-8z', 4.5)];
      case 'globe':
        return [circ(32, 32, 25, 4.5), p('M7 32h50M32 7c-9 8-9 42 0 50M32 7c9 8 9 42 0 50', 3.5)];
      case 'book':
        return [p('M8 14c8-3 16-3 24 3 8-6 16-6 24-3v38c-8-3-16-3-24 3-8-6-16-6-24-3zM32 17v38', 4.5)];
      case 'wave':
        return [p('M6 34h10l6-14 8 28 8-22 6 8h14', 5)];
      // Media & fun: play, a note, a game pad, a newspaper.
      case 'play':
        return [circ(32, 32, 25, 4.5), p('M27 21.5v21l17-10.5z', 4.5)];
      case 'note':
        return [p('M24 46V16l26-6v30', 4.5), circ(18, 46, 6, 4.5), circ(44, 40, 6, 4.5)];
      case 'pad':
        return [
          p('M20 22h24a12 12 0 0 1 11.6 9l3 12a6 6 0 0 1-10.4 5.2L44 44H20l-4.2 4.2A6 6 0 0 1 5.4 43l3-12A12 12 0 0 1 20 22z', 4.5),
          p('M19 29v9M14.5 33.5h9', 4),
          SvgShape.circle(42, 30.5, 2.6, fill: c),
          SvgShape.circle(47, 36, 2.6, fill: c),
        ];
      // Create & everyday: a camera, a brush, the sun, a cloud.
      case 'lens':
        return [p('M8 24a6 6 0 0 1 6-6h8l4-6h12l4 6h8a6 6 0 0 1 6 6v22a6 6 0 0 1-6 6H14a6 6 0 0 1-6-6z', 4.5), circ(32, 34, 10, 4.5)];
      case 'brush':
        return [p('M53 9c2 2 2 5 0 7L35 34l-6-6L47 9c2-2 4-2 6 0z', 4.5), p('M28 31c-6-1-11 3-11 9 0 4-2 7-6 8 5 4 13 5 18 1 4-3 5-7 4-12z', 4.5)];
      case 'sun':
        return [circ(32, 32, 11, 4.5), p('M32 6v7M32 51v7M6 32h7M51 32h7M13.6 13.6l5 5M45.4 45.4l5 5M13.6 50.4l5-5M45.4 18.6l5-5', 4.5)];
      case 'cloud':
        return [p('M19 48h27a11 11 0 0 0 1-22 15 15 0 0 0-28 4 9 9 0 0 0 0 18z', 4.5)];
      case 'paper':
        return [p('M10 14h34v32a6 6 0 0 0 6 6H16a6 6 0 0 1-6-6z', 4.5), p('M44 24h10v22a6 6 0 0 1-6 6', 4.5), p('M18 22h18M18 30h18M18 38h12', 4)];
      case 'house':
        return [p('M8 30 32 9l24 21M15 25v29h34V25', 4.5), p('M27 54V40h10v14', 4.5)];
      case 'wrench':
        return [p('M44 8a13 13 0 0 0-12 17L10 47a5 5 0 0 0 7 7l22-22a13 13 0 0 0 17-12l-8 6-7-2-2-7z', 4.5)];
      case 'key':
        return [circ(21, 43, 11, 4.5), p('M29 35 54 10M45 19l7 7M38 26l5 5', 4.5)];
      case 'cross':
        return [p('M25 8h14v17h17v14H39v17H25V39H8V25h17z', 4.5)];
      case 'pill':
        return [p('M25 53 53 25a10 10 0 0 0-14-14L11 39a10 10 0 0 0 14 14z', 4.5), p('M25 25l14 14', 4.5)];
      case 'paw':
        return [p('M32 33c-9 0-16 10-16 16 0 5 4 7 8 7 3 0 5-2 8-2s5 2 8 2c4 0 8-2 8-7 0-6-7-16-16-16z', 4.5), circ(15, 27, 5, 4), circ(25, 15, 5, 4), circ(39, 15, 5, 4), circ(49, 27, 5, 4)];
      case 'heart':
        return [p('M32 54S8 40 8 23a12 12 0 0 1 24-5 12 12 0 0 1 24 5c0 17-24 31-24 31z', 4.5)];
      case 'tooth':
        return [p('M20 9c-7 0-11 6-10 14 1 7 4 11 5 18 1 6 2 13 6 13s4-12 11-12 7 12 11 12 5-7 6-13c1-7 4-11 5-18 1-8-3-14-10-14-5 0-8 3-12 3s-7-3-12-3z', 4.5)];
      case 'car':
        return [p('M11 44H6v-9l7-3 8-11h20l10 11 7 3v9h-5M25 44h14', 4.5), p('M15 32h36M32 21v11', 4), circ(18, 44, 6, 4.5), circ(46, 44, 6, 4.5)];
      case 'bolt':
        return [p('M36 6 14 36h16l-4 22 24-32H34z', 4.5)];
      case 'case':
        return [p('M12 22h40a4 4 0 0 1 4 4v24a4 4 0 0 1-4 4H12a4 4 0 0 1-4-4V26a4 4 0 0 1 4-4z', 4.5), p('M24 22v-6a4 4 0 0 1 4-4h8a4 4 0 0 1 4 4v6', 4.5), p('M8 36h48', 4.5)];
      case 'ticket':
        return [p('M8 18h48v9a5 5 0 0 0 0 10v9H8v-9a5 5 0 0 0 0-10z', 4.5), p('M40 22v20', 4)];
      case 'ball':
        return [circ(32, 32, 24, 4.5), p('M14 16c8 8 8 24 0 32M50 16c-8 8-8 24 0 32', 4.5)];
      case 'trophy':
        return [p('M20 10h24v14a12 12 0 0 1-24 0z', 4.5), p('M20 14h-8v4a8 8 0 0 0 8 8M44 14h8v4a8 8 0 0 1-8 8', 4.5), p('M32 36v10M24 54h16M28 46h8v8h-8z', 4)];
      case 'rings':
        return [circ(24, 34, 14, 4.5), circ(40, 34, 14, 4.5), p('M32 8l3 5-3 4-3-4z', 4)];
      default: // monogram: the rounded square (the letter is drawn as text)
        return [SvgShape.rect(6, 6, 52, 52, rx: 16, stroke: c, width: 3.5)];
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = color ?? a.ink;
    final k = kind ?? a.mark;
    final logo = SplashLogos.of(k);
    if (logo != null && logo.isImage) {
      // An image cannot be traced: it shows as the drawing completes.
      final d = drawEach == null || drawEach!.isEmpty ? draw : drawEach!.reduce((x, y) => x > y ? x : y);
      final o = paths ? d.clamp(0.0, 1.0) : 0.0;
      // The image's own opacity (no layer: a mark may be painted inside a
      // blend layer, which a pushed layer would break).
      return SizedBox.square(
          dimension: size, child: o <= 0 ? null : Image(image: logo.logo.image!, fit: BoxFit.contain, gaplessPlayback: true, opacity: AlwaysStoppedAnimation(o)));
    }
    final paint = paths ? SvgPaint(shapes: widened(shapes(k, c), strokeWidth), draw: draw, drawEach: drawEach, width: size, height: size) : SizedBox.square(dimension: size);
    if (isMonogram(k)) {
      if (!this.letter) return paint;
      // monogram: the brand's initial, display 700 30 / 64, baseline at y 43.
      final s = size / 64;
      final letter = letterOf(a);
      return SizedBox.square(
        dimension: size,
        child: Stack(clipBehavior: Clip.none, children: [
          paint,
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Center(
              child: Baseline(
                baseline: 43 * s,
                baselineType: TextBaseline.alphabetic,
                child: Text(letter, textAlign: TextAlign.center, style: SplashFonts.display(size: 30 * s, weight: FontWeight.w700, color: c, height: 1)),
              ),
            ),
          ),
        ]),
      );
    }
    return paint;
  }
}
