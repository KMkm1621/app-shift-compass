import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';

// The shared helpers of heroes/motifs/entertainment.js and entertainment-2.js, as Dart.

/// `sp(x, a, b)`.
double esp(double x, double a, double b) => heroSp(x, a, b);

/// `back(t)`.
double eback(double t) => heroBack(t);

/// `out(t)`: 1 − (1 − t)³.
double eout(double t) => 1 - math.pow(1 - t, 3).toDouble();

/// `io(t)`: cubic in-out.
double eio(double t) =>
    t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3).toDouble() / 2;

/// `cubic-bezier(.23,1,.32,1)` (EASE).
const Cubic kEase = Cubic(.23, 1, .32, 1);

const Map<String, String> kEntWord = {
  'invalid': 'Check details',
  'wrong': 'Not quite',
  'code': 'Wrong code',
  'locked': 'Locked',
  'failed': 'Try again',
  'offline': 'Offline',
};

const Color kBlack = Color(0xFF000000);
const Color kWhite = Color(0xFFFFFFFF);

Color hx(int rgb) => Color(0xFF000000 | rgb);

/// A colour at an extra opacity (an SVG `opacity` / `stop-opacity`).
Color op(Color c, double o) => c.withValues(alpha: c.a * clamp01(o));

Paint fillP(Color c) => Paint()..color = c;
Paint strokeP(
  Color c,
  double w, {
  StrokeCap cap = StrokeCap.butt,
  StrokeJoin join = StrokeJoin.miter,
}) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = cap
  ..strokeJoin = join
  ..color = c;

Rect ell(double cx, double cy, double rx, double ry) =>
    Rect.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry);

RRect rrect(double x, double y, double w, double h, double r) =>
    RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r));

/// An ellipse blurred by `feGaussianBlur stdDeviation=[sigma]`, clipped to the
/// filter region (`x y width height` as fractions of the ellipse's box).
void blurEllipse(
  Canvas canvas,
  double cx,
  double cy,
  double rx,
  double ry,
  Color c,
  double sigma, {
  double fx = -.3,
  double fy = -.3,
  double fw = 1.6,
  double fh = 1.6,
}) {
  final w = rx * 2, h = ry * 2, x = cx - rx, y = cy - ry;
  canvas.save();
  canvas.clipRect(Rect.fromLTWH(x + fx * w, y + fy * h, fw * w, fh * h));
  canvas.drawOval(
    ell(cx, cy, rx, ry),
    Paint()
      ..color = c
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma),
  );
  canvas.restore();
}

/// CSS `filter: grayscale(1) opacity(o)` on the whole drawing: a layer.
void greyLayer(Canvas canvas, double o) {
  const r = .2126, g = .7152, b = .0722;
  canvas.saveLayer(
    null,
    Paint()
      ..color = Color.fromRGBO(0, 0, 0, o)
      ..colorFilter = const ColorFilter.matrix([
        r, g, b, 0, 0, //
        r, g, b, 0, 0, //
        r, g, b, 0, 0, //
        0, 0, 0, 1, 0, //
      ]),
  );
}

/// A group `opacity` over overlapping shapes.
void alphaLayer(Canvas canvas, double o) {
  canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, clamp01(o)));
}

/// `<text>` painted with its baseline at [y]; [anchor] 'start' or 'middle'.
void svgText(
  Canvas canvas,
  String s,
  double x,
  double y, {
  required double size,
  required double weight,
  required Color color,
  String face = 'text',
  bool middle = true,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: s,
      style: AuFonts.face(face, size: size, weight: weight, color: color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final base = tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic);
  tp.paint(canvas, Offset(middle ? x - tp.width / 2 : x, y - base));
  tp.dispose();
}

// ---- colour helpers of entertainment-2.js (hex, lum, chroma, on, vivid) ----
List<double>? _rgb(String? h) {
  final m = RegExp(
    r'^#?([0-9a-f]{6})$',
    caseSensitive: false,
  ).firstMatch((h ?? '').trim());
  if (m == null) return null;
  final s = m.group(1)!;
  return [
    for (final i in [0, 2, 4])
      int.parse(s.substring(i, i + 2), radix: 16) / 255,
  ];
}

double entLum(String? h) {
  final v = _rgb(h);
  if (v == null) return .5;
  const w = [.2126, .7152, .0722];
  var a = 0.0;
  for (var i = 0; i < 3; i++) {
    final x = v[i];
    a += (x <= .03928 ? x / 12.92 : math.pow((x + .055) / 1.055, 2.4)) * w[i];
  }
  return a;
}

double entChroma(String? h) {
  final v = _rgb(h);
  return v == null ? 0 : v.reduce(math.max) - v.reduce(math.min);
}

/// `on(h)`: the readable ink on [h].
Color entOn(String h) => entLum(h) > .36 ? hx(0x14141a) : kWhite;

/// `vivid(C)`: the brand's vivid colour (hex).
String entVivid(AuColors C) => [
  C.hex['primary'],
  C.hex['hl'],
  C.hex['band'],
].firstWhere((x) => entChroma(x) > .28, orElse: () => C.hex['primary'])!;

/// WAAPI keyframes ([offsets] 0..1, [values]) at progress [p] after one [easing] over the whole run.
double keyframes(
  double p,
  List<double> offsets,
  List<double> values, {
  Curve easing = kEase,
}) {
  final x = easing.transform(clamp01(p));
  for (var i = 1; i < offsets.length; i++) {
    if (x <= offsets[i]) {
      final k = (x - offsets[i - 1]) / (offsets[i] - offsets[i - 1]);
      return values[i - 1] + (values[i] - values[i - 1]) * k;
    }
  }
  return values.last;
}

/// A sub-animation's own progress inside the error run ([e] over [total] ms).
double subP(double e, int total, int dur, [int delay = 0]) =>
    clamp01((e * total - delay) / dur);

// ---- entertainment-2.js tags(): the ok pill and the error pill ----

/// The ok pill (`tagOk`): check + word, at (x, y) for clock [k].
void tagOk(
  Canvas canvas,
  AuColors C,
  String word,
  double x,
  double y,
  double k,
) {
  if (k <= 0) return;
  final w = 54 + word.length * 8.4, f = entOn(C.hex['ok']!);
  final b = eback(k);
  canvas.save();
  canvas.translate(x, y + 8 - 8 * b);
  canvas.scale(.8 + .2 * b);
  alphaLayer(canvas, k);
  canvas.drawRRect(rrect(-w / 2, -16, w, 32, 16), fillP(C.ok));
  canvas.drawPath(
    svgPath('M${-w / 2 + 14} 0l5.5 5.5 10-10.5'),
    strokeP(f, 3.2, cap: StrokeCap.round, join: StrokeJoin.round),
  );
  svgText(canvas, word, 14, 5, size: 14, weight: 700, color: f);
  canvas.restore();
  canvas.restore();
}

/// The error pill (`tagErr` + `popErr`): its word on red (offline: muted), popping in over 260 ms.
void tagErr(
  Canvas canvas,
  AuColors C,
  String? kind,
  double x,
  double y,
  double e,
  int total,
) {
  if (kind == null) return;
  final w = kEntWord[kind] ?? 'Not quite';
  final wd = 30 + w.length * 7.9;
  final fh = kind == 'offline' ? C.hex['muted']! : C.hex['error']!;
  var dy = 0.0, s = 1.0, o = 1.0;
  if (kind != 'offline' && e < 1) {
    final p = kEase.transform(subP(e, total, 260));
    dy = -10 * (1 - p);
    s = .7 + .3 * p;
    o = p;
  }
  if (o <= 0) return;
  canvas.save();
  canvas.translate(x, y + dy);
  canvas.scale(s);
  alphaLayer(canvas, o);
  canvas.drawRRect(rrect(-wd / 2, -16, wd, 32, 16), fillP(AuHex.color(fh)));
  svgText(canvas, w, 0, 5, size: 14, weight: 700, color: entOn(fh));
  canvas.restore();
  canvas.restore();
}

// ---- feTurbulence (type fractalNoise, numOctaves 1, seed 0), the SVG spec's reference code ----
class _Turb {
  _Turb() {
    var seed = 1; // setup_seed(0)
    int rnd(int s) {
      var r = 16807 * (s % 127773) - 2836 * (s ~/ 127773);
      if (r <= 0) r += 2147483647;
      return r;
    }

    for (var k = 0; k < 4; k++) {
      for (var i = 0; i < 256; i++) {
        lat[i] = i;
        for (var j = 0; j < 2; j++) {
          seed = rnd(seed);
          grad[k][i][j] = ((seed % 512) - 256) / 256;
        }
        final s = math.sqrt(
          grad[k][i][0] * grad[k][i][0] + grad[k][i][1] * grad[k][i][1],
        );
        grad[k][i][0] /= s;
        grad[k][i][1] /= s;
      }
    }
    for (var i = 255; i > 0; i--) {
      final k = lat[i];
      seed = rnd(seed);
      final j = seed % 256;
      lat[i] = lat[j];
      lat[j] = k;
    }
    for (var i = 0; i < 258; i++) {
      lat[256 + i] = lat[i];
      for (var k = 0; k < 4; k++) {
        grad[k][256 + i][0] = grad[k][i][0];
        grad[k][256 + i][1] = grad[k][i][1];
      }
    }
  }
  final lat = List<int>.filled(514, 0);
  final grad = List.generate(
    4,
    (_) => List.generate(514, (_) => List<double>.filled(2, 0)),
  );

  double noise(int ch, double x, double y) {
    double sc(double t) => t * t * (3 - 2 * t);
    var t = x + 4096;
    final bx0 = t.toInt() & 255, bx1 = (bx0 + 1) & 255;
    final rx0 = t - t.toInt(), rx1 = rx0 - 1;
    t = y + 4096;
    final by0 = t.toInt() & 255, by1 = (by0 + 1) & 255;
    final ry0 = t - t.toInt(), ry1 = ry0 - 1;
    final i = lat[bx0], j = lat[bx1];
    final b00 = lat[i + by0], b10 = lat[j + by0];
    final b01 = lat[i + by1], b11 = lat[j + by1];
    final sx = sc(rx0), sy = sc(ry0);
    final g = grad[ch];
    var u = rx0 * g[b00][0] + ry0 * g[b00][1];
    var v = rx1 * g[b10][0] + ry0 * g[b10][1];
    final a = u + sx * (v - u);
    u = rx0 * g[b01][0] + ry1 * g[b01][1];
    v = rx1 * g[b11][0] + ry1 * g[b11][1];
    final b = u + sx * (v - u);
    return a + sy * (b - a);
  }
}

final Map<String, ui.Picture> _fuzz = {};

/// A `<rect>` filled by `feTurbulence fractalNoise baseFrequency=[freq]` then
/// `feColorMatrix saturate 0` (linearRGB, as SVG filters compute), cells of [cell] units.
ui.Picture fuzzPicture(Rect r, double freq, {double cell = 1}) =>
    _fuzz.putIfAbsent('$r $freq $cell', () {
      final tb = _Turb();
      final rec = ui.PictureRecorder();
      final cv = Canvas(rec);
      double toS(double l) =>
          l <= .0031308 ? 12.92 * l : 1.055 * math.pow(l, 1 / 2.4) - .055;
      for (var y = r.top; y < r.bottom; y += cell) {
        for (var x = r.left; x < r.right; x += cell) {
          final px = (x + cell / 2) * freq, py = (y + cell / 2) * freq;
          double ch(int k) =>
              clamp01((tb.noise(k, px, py) * 255 + 255) / 2 / 255);
          final gl = .213 * ch(0) + .715 * ch(1) + .072 * ch(2);
          final g = clamp01(toS(clamp01(gl)));
          cv.drawRect(
            Rect.fromLTWH(x, y, cell, cell),
            Paint()
              ..color = Color.from(alpha: ch(3), red: g, green: g, blue: g),
          );
        }
      }
      return rec.endRecording();
    });
