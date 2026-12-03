// Small helpers the health scenes need on top of shopping/scene_kit.dart.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// SVG `stroke-dasharray` (no offset): [p] cut into dashes of [pattern].
Path dashed(Path p, List<double> pattern) {
  final out = Path();
  for (final m in p.computeMetrics()) {
    var d = 0.0, i = 0;
    while (d < m.length) {
      final len = pattern[i % pattern.length];
      if (i.isEven) {
        out.addPath(m.extractPath(d, math.min(d + len, m.length)), Offset.zero);
      }
      d += len;
      i++;
    }
  }
  return out;
}

/// JS `toFixed(n)` as a number.
double fx(double v, int n) => double.parse(v.toStringAsFixed(n));
