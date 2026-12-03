import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'timeline.dart';

/// CSS `box-shadow` (outer shadows) on a box that has no background of its
/// own: CSS never paints an outer shadow under its own border box, so the
/// box's inside stays clear (a ring `0 0 0 w c`, a glow round a hole, a
/// disc's shadow under a transparent disc). Fills its parent, which is the
/// box. The shape is a rounded box of [radius], or an ellipse with [oval]
/// (`border-radius: 50%`). [shadows] are Flutter's `BoxShadow`s
/// (`cssShadow(x, y, blur, c, spread:)`), listed as Flutter paints them:
/// the first is at the bottom (CSS lists the top one first).
class OuterShadow extends StatelessWidget {
  const OuterShadow({super.key, required this.shadows, this.radius = BorderRadius.zero, this.oval = false});
  final List<BoxShadow> shadows;
  final BorderRadius radius;
  final bool oval;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final r = oval ? BorderRadius.all(Radius.elliptical(box.maxWidth / 2, box.maxHeight / 2)) : radius;
        return ClipPath(
          clipper: _Outside(r),
          child: SizedBox.expand(child: DecoratedBox(decoration: BoxDecoration(borderRadius: r, boxShadow: shadows))),
        );
      });
}

class _Outside extends CustomClipper<Path> {
  _Outside(this.r);
  final BorderRadius r;
  @override
  Path getClip(Size s) => Path()
    ..fillType = PathFillType.evenOdd
    ..addRect(Rect.fromLTWH(-4000, -4000, s.width + 8000, s.height + 8000))
    ..addRRect(r.toRRect(Offset.zero & s));
  @override
  bool shouldReclip(_Outside o) => o.r != r;
}

/// A round avatar frame (`border-radius: 50%; overflow: hidden;
/// background: fill`) with a [ring] px ring in [ringColor] — usually the
/// splash's background, so overlapping faces read apart — and [child] (a
/// photo, `c.avatar(i)`; a label) in the circle over [fill]. Fills its
/// parent, which is the box.
/// - `border: 3px solid var(--sp-bg); box-sizing: border-box` (the default):
///   the ring is inside the box, the photo in the circle [ring] in.
/// - `box-shadow: 0 0 0 3px var(--sp-bg)` ([outside]): the ring is outside
///   the box, the photo fills it.
class AvatarFrame extends StatelessWidget {
  const AvatarFrame({super.key, required this.fill, required this.ringColor, this.ring = 3, this.outside = false, this.child});
  final Color fill, ringColor;
  final double ring;
  final bool outside;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    if (outside) {
      return DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: fill, boxShadow: [BoxShadow(color: ringColor, spreadRadius: ring)]),
        child: ClipOval(child: SizedBox.expand(child: child)),
      );
    }
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(decoration: BoxDecoration(color: ringColor, shape: BoxShape.circle)),
      Padding(
        padding: EdgeInsets.all(ring),
        child: ClipOval(child: Stack(fit: StackFit.expand, children: [ColoredBox(color: fill), ?child])),
      ),
    ]);
  }
}

/// CSS `mix-blend-mode` (multiply, screen, …) on one element: [child] is
/// painted in a layer that blends with what is under it. Flutter's
/// `Opacity` / transform layers would isolate it, so the element's part
/// values (opacity, transform and blur, from `Part.valuesOf`) are applied here,
/// on the canvas: put this in place of the `Part`, not inside one. Its
/// children must paint on the canvas (shapes, text, images — no `Opacity`
/// or other compositing layers below it).
///
/// What it blends with: everything painted before it up to the nearest
/// [BlendGroup] (CSS: the nearest stacking context — an ancestor with a
/// transform, opacity < 1 or `isolation: isolate`).
class BlendLayer extends SingleChildRenderObjectWidget {
  const BlendLayer({super.key, required this.mode, this.values = PartValues.rest, this.origin = Alignment.center, super.child});
  final BlendMode mode;

  /// The element's opacity and transform (its `Part`'s values).
  final PartValues values;

  /// Transform origin, as `Part.origin`.
  final Alignment origin;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBlend(mode, values, origin);
  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderBlend)
    ..mode = mode
    ..values = values
    ..origin = origin;
}

class _RenderBlend extends RenderProxyBox {
  _RenderBlend(this._mode, this._values, this._origin);
  BlendMode _mode;
  PartValues _values;
  Alignment _origin;
  set mode(BlendMode v) {
    if (v == _mode) return;
    _mode = v;
    markNeedsPaint();
  }

  set values(PartValues v) {
    _values = v;
    markNeedsPaint();
  }

  set origin(Alignment v) {
    _origin = v;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final v = _values;
    if (child == null || v.o <= 0) return;
    final canvas = context.canvas;
    final o = _origin.alongSize(size);
    final m = Matrix4.translationValues(o.dx, o.dy, 0)..multiply(v.t.matrix(size));
    for (final a in v.adds) {
      m.multiply(a.matrix(size));
    }
    m.translateByDouble(-o.dx, -o.dy, 0, 1);
    if (m.determinant().abs() < 1e-9) return;
    canvas.saveLayer(null, Paint()
      ..blendMode = _mode
      ..color = Color.fromRGBO(0, 0, 0, v.o.clamp(0.0, 1.0)));
    canvas.translate(offset.dx, offset.dy);
    canvas.transform(m.storage);
    // The part's `filter: blur()` too (a canvas layer, so the blend still
    // sees what is under it; an `ImageFiltered` would isolate it).
    final blur = v.blur > .01;
    if (blur) canvas.saveLayer(null, Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: v.blur, sigmaY: v.blur, tileMode: TileMode.decal));
    context.paintChild(child!, Offset.zero);
    if (blur) canvas.restore();
    canvas.restore();
  }
}

/// An isolated group for [BlendLayer]s (CSS: a stacking context): the
/// blended children mix with each other only, and the group is then drawn
/// normally over what is under it.
class BlendGroup extends SingleChildRenderObjectWidget {
  const BlendGroup({super.key, super.child});
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderGroup();
}

class _RenderGroup extends RenderProxyBox {
  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    context.canvas.saveLayer(null, Paint());
    context.paintChild(child!, offset);
    context.canvas.restore();
  }
}

/// SVG `<text x y text-anchor>` in a `Stack` laid out in viewBox units
/// (1:1): the text's baseline at [y], its advance box placed by [anchor]
/// (0 = start, .5 = middle, 1 = end) at [x]. The box is exactly the text's
/// advance width and line height, so a [wrap] (e.g. a `Part`) scales it
/// about the glyphs' own box (`transform-box: fill-box`, horizontally).
/// Must be a direct child of a `Stack`.
class SvgText extends StatelessWidget {
  const SvgText(this.text, {super.key, required this.x, required this.y, required this.style, this.anchor = .5, this.wrap});
  final String text;
  final double x, y;
  final TextStyle style;
  final double anchor;
  final Widget Function(Widget text)? wrap;

  @override
  Widget build(BuildContext context) {
    // Measured with the style the Text will paint with (the inherited
    // DefaultTextStyle under [style]), so the baseline lands exactly on [y].
    final st = DefaultTextStyle.of(context).style.merge(style);
    final tp = TextPainter(text: TextSpan(text: text, style: st), textDirection: TextDirection.ltr, textScaler: TextScaler.noScaling)..layout();
    final w = tp.width, h = tp.height;
    final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.dispose();
    final t = Text(text, style: st, textScaler: TextScaler.noScaling, softWrap: false, overflow: TextOverflow.visible);
    return Positioned(left: x - w * anchor, top: y - base, width: w, height: h, child: wrap == null ? t : wrap!(t));
  }
}

/// One child of a [DepthStack]: its box ([rect], in the stack's px), the
/// [part] whose transform turns it (about [origin], as on that `Part`), and
/// the widget (usually that `Part`).
class DepthChild {
  const DepthChild(this.part, this.rect, this.child, {this.origin = Alignment.center});
  final String part;
  final Rect rect;
  final Alignment origin;
  final Widget child;
}

/// CSS `transform-style: preserve-3d` on a parent of turned children (book
/// leaves on one spine, cards fanned in 3D): Chrome paints them by depth,
/// not in DOM order — the one whose centre comes nearest the viewer on
/// top; equal depths keep DOM order. Flutter paints in list order, so this
/// re-sorts [children] every frame from their parts' transforms. [under]
/// are painted first, flat (a page the leaves lie on).
class DepthStack extends StatelessWidget {
  const DepthStack({super.key, required this.children, this.under = const []});
  final List<DepthChild> children;
  final List<Widget> under;

  /// How near the viewer the centre of a [size] box comes under [t] about
  /// [origin] (CSS z: + towards the viewer), rounded to 1/1000 px so a
  /// rounding error does not break a tie.
  static double depthOf(Tf t, Size size, Alignment origin) {
    final o = origin.alongSize(size);
    final c = Offset(size.width / 2, size.height / 2) - o;
    final m = t.matrix(size);
    final z = m.entry(2, 0) * c.dx + m.entry(2, 1) * c.dy + m.entry(2, 3);
    return (z * 1e3).roundToDouble() / 1e3;
  }

  @override
  Widget build(BuildContext context) => Builder(builder: (ctx) {
        final z = [for (final d in children) depthOf(Part.valuesOf(ctx, d.part).t, d.rect.size, d.origin)];
        final order = [for (var i = 0; i < children.length; i++) i]..sort((a, b) {
            final d = z[a].compareTo(z[b]);
            return d != 0 ? d : a.compareTo(b);
          });
        return Stack(clipBehavior: Clip.none, children: [
          ...under,
          for (final i in order) Positioned.fromRect(key: ValueKey(children[i].part), rect: children[i].rect, child: children[i].child),
        ]);
      });
}
