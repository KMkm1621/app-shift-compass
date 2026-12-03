import 'dart:math' as math;
import 'dart:ui';

import '../../engine/svg.dart';

/// The SVG bounding box (objectBoundingBox) of path data [d]: the geometry's tight box, sampled
/// along the outline (`Path.getBounds` also counts the curves' control points). Cached by [d].
Rect tightBox(String d) => _tight.putIfAbsent(d, () {
  var l = double.infinity, t = double.infinity;
  var r = -double.infinity, b = -double.infinity;
  for (final m in svgPath(d).computeMetrics()) {
    final n = math.max(8, (m.length / .5).ceil());
    for (var i = 0; i <= n; i++) {
      final p = m.getTangentForOffset(m.length * i / n)?.position;
      if (p == null) continue;
      l = math.min(l, p.dx);
      t = math.min(t, p.dy);
      r = math.max(r, p.dx);
      b = math.max(b, p.dy);
    }
  }
  return Rect.fromLTRB(l, t, r, b);
});
final Map<String, Rect> _tight = {};
