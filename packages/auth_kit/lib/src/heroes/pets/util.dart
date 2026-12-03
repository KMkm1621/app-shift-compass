import 'dart:ui';

/// A path's tight bounding box (SVG's objectBoundingBox for gradients): the outline sampled along
/// its length, not the control points `Path.getBounds` counts.
Rect tightBounds(Path p) {
  var l = double.infinity, t = double.infinity;
  var r = -double.infinity, b = -double.infinity;
  for (final m in p.computeMetrics()) {
    final n = (m.length / .25).ceil().clamp(1, 4000);
    for (var i = 0; i <= n; i++) {
      final o = m.getTangentForOffset(m.length * i / n)?.position;
      if (o == null) continue;
      if (o.dx < l) l = o.dx;
      if (o.dy < t) t = o.dy;
      if (o.dx > r) r = o.dx;
      if (o.dy > b) b = o.dy;
    }
  }
  return Rect.fromLTRB(l, t, r, b);
}
