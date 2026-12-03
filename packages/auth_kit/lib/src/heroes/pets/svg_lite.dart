// A tiny SVG markup painter for the static parts of the pets scenes (a copy of realestate's,
// kept per category): `<g>`, `<rect>`, `<circle>`, `<ellipse>` and `<path>` with fill / stroke / opacity /
// stroke-width / linecap / linejoin / dasharray and translate / rotate / scale transforms, inherited
// as SVG inherits them. The markup is pasted from the HTML scene with its colours as `#rrggbb`, so
// the drawing stays one for one. Parsed trees are cached by their text.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';

class _El {
  _El(this.tag, this.at);
  final String tag;
  final Map<String, String> at;
  final List<_El> kids = [];
}

final Map<String, _El> _cache = {};

_El _parse(String src) => _cache.putIfAbsent(src, () {
  final root = _El('g', {});
  final stack = [root];
  final re = RegExp(r'<(/?)([a-zA-Z]+)([^>]*?)(/?)>');
  final attr = RegExp(r'([a-zA-Z:-]+)="([^"]*)"');
  for (final m in re.allMatches(src)) {
    if (m.group(1) == '/') {
      if (stack.length > 1) stack.removeLast();
      continue;
    }
    final el = _El(m.group(2)!, {
      for (final a in attr.allMatches(m.group(3)!)) a.group(1)!: a.group(2)!,
    });
    stack.last.kids.add(el);
    if (m.group(4) != '/' && el.tag == 'g') stack.add(el);
  }
  return root;
});

/// `#rrggbb` of a colour (for interpolating brand colours into markup).
String hexOf(Color c) {
  String h(double v) =>
      (v * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
  return '#${h(c.r)}${h(c.g)}${h(c.b)}';
}

class _St {
  const _St({
    this.fill = 'black',
    this.stroke = 'none',
    this.sw = 1,
    this.so = 1,
    this.fo = 1,
    this.cap = 'butt',
    this.join = 'miter',
    this.dash,
  });
  final String fill, stroke, cap, join;
  final double sw, so, fo;
  final String? dash;
  _St over(Map<String, String> a) => _St(
    fill: a['fill'] ?? fill,
    stroke: a['stroke'] ?? stroke,
    sw: double.tryParse(a['stroke-width'] ?? '') ?? sw,
    so: double.tryParse(a['stroke-opacity'] ?? '') ?? so,
    fo: double.tryParse(a['fill-opacity'] ?? '') ?? fo,
    cap: a['stroke-linecap'] ?? cap,
    join: a['stroke-linejoin'] ?? join,
    dash: a['stroke-dasharray'] ?? dash,
  );
}

Color? _col(String v) {
  if (v == 'none') return null;
  if (v == 'black') return const Color(0xFF000000);
  if (v == 'white') return const Color(0xFFFFFFFF);
  var h = v.replaceFirst('#', '');
  if (h.length == 3) h = h.split('').map((c) => '$c$c').join();
  return Color(0xFF000000 | int.parse(h, radix: 16));
}

double _n(Map<String, String> a, String k) => double.tryParse(a[k] ?? '') ?? 0;

void _transform(Canvas cv, String? t) {
  if (t == null) return;
  for (final m in RegExp(
    r'(translate|rotate|scale)\(([^)]*)\)',
  ).allMatches(t)) {
    final v = m
        .group(2)!
        .trim()
        .split(RegExp(r'[\s,]+'))
        .map(double.parse)
        .toList();
    switch (m.group(1)) {
      case 'translate':
        cv.translate(v[0], v.length > 1 ? v[1] : 0);
      case 'rotate':
        if (v.length == 3) {
          cv.translate(v[1], v[2]);
          cv.rotate(v[0] * math.pi / 180);
          cv.translate(-v[1], -v[2]);
        } else {
          cv.rotate(v[0] * math.pi / 180);
        }
      case 'scale':
        cv.scale(v[0], v.length > 1 ? v[1] : v[0]);
    }
  }
}

Path? _shape(_El e) {
  final a = e.at;
  switch (e.tag) {
    case 'rect':
      final w = _n(a, 'width'), h = _n(a, 'height');
      final r = math.min(_n(a, 'rx'), math.min(w, h) / 2);
      return Path()..addRRect(rr(_n(a, 'x'), _n(a, 'y'), w, h, r));
    case 'circle':
      final r = _n(a, 'r');
      return Path()..addOval(
        Rect.fromCircle(center: Offset(_n(a, 'cx'), _n(a, 'cy')), radius: r),
      );
    case 'ellipse':
      return Path()
        ..addOval(ell(_n(a, 'cx'), _n(a, 'cy'), _n(a, 'rx'), _n(a, 'ry')));
    case 'path':
      return svgPath(a['d']!);
  }
  return null;
}

void _draw(Canvas cv, _El e, _St st, {Color Function(Color)? tint}) {
  final s = st.over(e.at);
  final op = double.tryParse(e.at['opacity'] ?? '') ?? 1;
  final tr = e.at['transform'];
  if (tr != null) {
    cv.save();
    _transform(cv, tr);
  }
  if (e.tag == 'g') {
    if (op < 1) groupAlpha(cv, op);
    for (final k in e.kids) {
      _draw(cv, k, s, tint: tint);
    }
    if (op < 1) cv.restore();
  } else {
    final p = _shape(e);
    if (p != null) {
      final fc = _col(s.fill), sc = _col(s.stroke);
      final layer = op < 1 && fc != null && sc != null;
      if (layer) groupAlpha(cv, op);
      final o = layer ? 1.0 : op;
      Color t(Color c) => tint == null ? c : tint(c);
      if (fc != null) cv.drawPath(p, fillP(a(t(fc), s.fo * o)));
      if (sc != null && s.sw > 0) {
        final paint = strokeP(
          a(t(sc), s.so * o),
          s.sw,
          cap: switch (s.cap) {
            'round' => StrokeCap.round,
            'square' => StrokeCap.square,
            _ => StrokeCap.butt,
          },
          join: switch (s.join) {
            'round' => StrokeJoin.round,
            'bevel' => StrokeJoin.bevel,
            _ => StrokeJoin.miter,
          },
        );
        final d = s.dash;
        final path = d == null || d == 'none'
            ? p
            : dashPath(
                p,
                d.trim().split(RegExp(r'[\s,]+')).map(double.parse).toList(),
                0,
                unit: null,
              );
        cv.drawPath(path, paint);
      }
      if (layer) cv.restore();
    }
  }
  if (tr != null) cv.restore();
}

/// Paints SVG markup (no `<svg>` wrapper) onto a canvas already in viewBox units. [attrs] are the
/// wrapping group's own attributes (e.g. `fill="…" stroke="…"` on the HTML's `<g>`). [tint] maps
/// every paint colour (a CSS `filter` on the group).
void svgLite(
  Canvas cv,
  String markup, {
  String attrs = '',
  Color Function(Color)? tint,
}) {
  final root = _parse('<g $attrs>$markup</g>');
  for (final k in root.kids) {
    _draw(cv, k, const _St(), tint: tint);
  }
}

/// CSS `brightness(b)` on a colour.
Color Function(Color) brightnessTint(double b) =>
    (c) => Color.from(
      alpha: c.a,
      red: (c.r * b).clamp(0, 1),
      green: (c.g * b).clamp(0, 1),
      blue: (c.b * b).clamp(0, 1),
    );
