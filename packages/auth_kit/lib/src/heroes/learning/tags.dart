import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import 'kit.dart';

// The helpers of heroes/motifs/learning-2.js: lum / chroma / on on hex colours, vivid, deepOf and
// the shared tags (the success pill and the error pill).

List<double> _rgb(Color c) => [
  (c.r * 255).round() / 255,
  (c.g * 255).round() / 255,
  (c.b * 255).round() / 255,
];

/// `lum(h)` (the .03928 knee).
double l2Lum(Color c) {
  final v = _rgb(c);
  double f(double x) =>
      x <= .03928 ? x / 12.92 : math.pow((x + .055) / 1.055, 2.4).toDouble();
  return .2126 * f(v[0]) + .7152 * f(v[1]) + .0722 * f(v[2]);
}

/// `chroma(h)`: max − min of the channels.
double l2Chroma(Color c) {
  final v = _rgb(c);
  return v.reduce(math.max) - v.reduce(math.min);
}

/// `on(h)`: ink on [c] (luminance above .36 → near black).
Color l2On(Color c) =>
    l2Lum(c) > .36 ? const Color(0xFF14141A) : const Color(0xFFFFFFFF);

/// `vivid(C)`: the main colour when it has chroma, else the highlight, else the band.
Color l2Vivid(AuColors C) => [
  C.primary,
  C.hl,
  C.band,
].firstWhere((x) => l2Chroma(x) > .28, orElse: () => C.primary);

/// `deepOf(C)`: the darkest readable brand shade.
Color l2Deep(AuColors C) {
  final v = l2Vivid(C);
  return l2Lum(v) < .2 ? v : mix(v, .55, hx('#15141c'));
}

const Map<String, String> kL2Word = {
  'invalid': 'Check details',
  'wrong': 'Not quite',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};

/// `tags(...)` + `tagOk(k)` + `tagErr(kind)` + `popErr` (260 ms inside the hero's [errorMs]).
void l2Tags(
  Canvas canvas,
  AuHeroFrame f,
  String word,
  double x,
  double y,
  double k, {
  required int errorMs,
}) {
  final C = f.colors, bad = f.state;
  if (k > 0) {
    final w = 54 + word.length * 8.4, ink = l2On(C.ok), b = back(k);
    canvas.save();
    canvas.translate(x, y + 8 - 8 * b);
    canvas.scale(.8 + .2 * b);
    group(canvas, opacity: k, () {
      canvas.drawRRect(rrect(-w / 2, -16, w, 32, 16), fillP(C.ok));
      canvas.drawPath(
        svgPath('M${-w / 2 + 14} 0l5.5 5.5 10-10.5'),
        strokeP(ink, 3.2, cap: StrokeCap.round, join: StrokeJoin.round),
      );
      svgText(canvas, word, 14, 5, size: 14, color: ink, anchor: 'middle');
    });
    canvas.restore();
  }
  if (bad != null) {
    final w = kL2Word[bad] ?? 'Not quite';
    final wd = 30 + w.length * 7.9;
    final fill = bad == 'offline' ? C.muted : C.error;
    var a = 1.0, dy = 0.0, s = 1.0;
    if (erring(f)) {
      final e = sub(f, 260, errorMs);
      a = kf(e, const [(0, 0), (1, 1)]);
      dy = kf(e, const [(0, -10), (1, 0)]);
      s = kf(e, const [(0, .7), (1, 1)]);
    }
    canvas.save();
    canvas.translate(x, y + dy);
    canvas.scale(s);
    group(canvas, opacity: a, () {
      canvas.drawRRect(rrect(-wd / 2, -16, wd, 32, 16), fillP(fill));
      svgText(canvas, w, 0, 5, size: 14, color: l2On(fill), anchor: 'middle');
    });
    canvas.restore();
  }
}

/// The scene under `svg.style.filter = 'grayscale(1) opacity(.7)'` when offline.
void l2Offline(Canvas canvas, AuHeroFrame f, void Function() draw) => group(
  canvas,
  draw,
  filter: f.state == 'offline' ? CssFx.of([CssFx.grayscale(1)]) : null,
  opacity: f.state == 'offline' ? .7 : 1,
);

/// An SVG `feGaussianBlur` on a lone shape, clipped to its filter region
/// (x, y, w, h as fractions of the shape's bounding box [bb]).
void l2Blur(
  Canvas canvas,
  Rect bb,
  void Function() draw, {
  double fx = -.3,
  double fy = -.3,
  double fw = 1.6,
  double fh = 1.6,
}) {
  canvas.save();
  canvas.clipRect(
    Rect.fromLTWH(
      bb.left + fx * bb.width,
      bb.top + fy * bb.height,
      fw * bb.width,
      fh * bb.height,
    ),
  );
  draw();
  canvas.restore();
}
