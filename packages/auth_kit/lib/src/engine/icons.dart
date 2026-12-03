import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'presets.g.dart';
import 'svg.dart';

/// SVG `<circle>` as path data.
String svgCircle(double cx, double cy, double r) =>
    'M${cx + r} ${cy}a$r $r 0 1 1 ${-2 * r} 0a$r $r 0 1 1 ${2 * r} 0z';

/// SVG `<rect rx>` as path data (drawn from the top-left corner's end, clockwise, as SVG does).
String svgRect(double x, double y, double w, double h, [double rx = 0]) {
  if (rx <= 0) return 'M$x ${y}h${w}v${h}h${-w}z';
  final r = math.min(rx, math.min(w, h) / 2);
  return 'M${x + r} ${y}h${w - 2 * r}a$r $r 0 0 1 $r ${r}v${h - 2 * r}a$r $r 0 0 1 ${-r} ${r}h${-(w - 2 * r)}a$r $r 0 0 1 ${-r} ${-r}v${-(h - 2 * r)}a$r $r 0 0 1 $r ${-r}z';
}

/// One stroke or fill of an engine icon: path data, stroke width (0 = fill),
/// opacity, and whether it draws on (`pathLength="1"` with a dash).
typedef AuIconPart = (String d, double sw, double op, bool draws);

/// The engine's icons (engine.js `I`), in a 24 × 24 box unless noted.
abstract final class AuIcons {
  static const List<AuIconPart> back = [('M15 5l-7 7 7 7', 2, 1, false)];
  static final List<AuIconPart> eye = [
    (
      'M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z',
      2,
      1,
      false,
    ),
    (svgCircle(12, 12, 3), 2, 1, false),
  ];
  static const AuIconPart eyeSlash = ('M4 4l16 16', 2, 1, true);
  static final List<AuIconPart> warn = [
    (svgCircle(12, 12, 9), 2, 1, false),
    ('M12 7.5v5.5', 2, 1, false),
    (svgCircle(12, 16.5, 1.2), 0, 1, false),
  ];
  static final List<AuIconPart> wifi = [
    (
      'M2.5 9a14 14 0 0 1 19 0M5.5 12.5a9.5 9.5 0 0 1 13 0M8.5 16a5 5 0 0 1 7 0',
      2,
      1,
      false,
    ),
    (svgCircle(12, 19.5, 1.3), 0, 1, false),
    ('M3 3l18 18', 2, 1, false),
  ];
  static const String checkD = 'M5 12.5l4.5 4.5L19 7.5';
  static const String xD = 'M7 7l10 10M17 7 7 17';
  static final List<AuIconPart> mail = [
    (svgRect(3, 5.5, 18, 13, 2.5), 2, 1, true),
    ('M3.5 7l8.5 6.5L20.5 7', 2, 1, true),
  ];
  static final List<AuIconPart> done = [
    (svgCircle(12, 12, 9), 2, 1, true),
    ('M7.5 12.5l3 3 6-6.5', 2, 1, true),
  ];
  static const List<AuIconPart> chev = [('M7 10l5 5 5-5', 2, 1, false)];
  static final List<AuIconPart> lock = [
    (svgRect(5, 10.5, 14, 10, 2.5), 2, 1, false),
    ('M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5', 2, 1, false),
  ];
  static const List<AuIconPart> face = [
    (
      'M4 8V6a2 2 0 0 1 2-2h2M16 4h2a2 2 0 0 1 2 2v2M20 16v2a2 2 0 0 1-2 2h-2M8 20H6a2 2 0 0 1-2-2v-2M9 9.5v1M15 9.5v1M12 9.5v3.5h-1M9.5 16a3.5 3.5 0 0 0 5 0',
      1.8,
      1,
      false,
    ),
  ];

  /// The spinner: a faint track and a bold arc (buttons.css: stroke 3, track .22).
  static List<AuIconPart> spin({double sw = 3, double track = .22}) => [
    (svgCircle(12, 12, 9), sw, track, false),
    ('M21 12a9 9 0 0 0-9-9', sw, 1, false),
  ];
}

/// Draws engine icon parts in a 24-unit box (or [vb]) at [size], in [color].
/// [draw] is the draw-on fraction of the parts that draw; [rotate] turns the
/// whole icon (the spinner); [cap] round caps and joins as the kit's `st`.
class AuIcon extends StatelessWidget {
  const AuIcon(
    this.parts, {
    super.key,
    required this.color,
    this.size = 24,
    this.draw = 1,
    this.rotate = 0,
    this.vb = 24,
    this.extra = const [],
  });
  final List<AuIconPart> parts;
  final Color color;
  final double size, draw, rotate, vb;

  /// Parts drawn with their own draw fraction (the eye's slash).
  final List<(AuIconPart, double)> extra;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _IconPainter(parts, color, draw, rotate, vb, extra),
  );
}

class _IconPainter extends CustomPainter {
  _IconPainter(
    this.parts,
    this.color,
    this.draw,
    this.rotate,
    this.vb,
    this.extra,
  );
  final List<AuIconPart> parts;
  final Color color;
  final double draw, rotate, vb;
  final List<(AuIconPart, double)> extra;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (rotate != 0) {
      canvas.translate(size.width / 2, size.height / 2);
      canvas.rotate(rotate);
      canvas.translate(-size.width / 2, -size.height / 2);
    }
    canvas.scale(size.width / vb);
    void one(AuIconPart p, double t) {
      final (d, sw, op, draws) = p;
      final c = color.withValues(alpha: color.a * op);
      if (sw == 0) {
        canvas.drawPath(svgPath(d), Paint()..color = c);
        return;
      }
      final path = draws ? svgTrim(svgPath(d), t) : svgPath(d);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = c,
      );
    }

    for (final p in parts) {
      one(p, draw);
    }
    for (final (p, t) in extra) {
      one(p, t);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter o) =>
      o.color != color ||
      o.draw != draw ||
      o.rotate != rotate ||
      o.parts != parts ||
      o.extra.toString() != extra.toString();
}

/// A drawn check or cross (buttons, checkbox, code): one stroked path in a 24 box.
class AuStroke extends StatelessWidget {
  const AuStroke(
    this.d, {
    super.key,
    required this.color,
    required this.size,
    this.width = 3,
    this.draw = 1,
  });
  final String d;
  final Color color;
  final double size, width, draw;
  @override
  Widget build(BuildContext context) =>
      AuIcon([(d, width, 1, true)], color: color, size: size, draw: draw);
}

/// Google's "G" (its four colours, 48 box) and Apple's logo (814 × 1000), as engine.js draws them.
class AuProviderLogo extends StatelessWidget {
  const AuProviderLogo.google({super.key, this.size = const Size(20, 20)})
    : apple = false,
      color = const Color(0xFF000000);
  const AuProviderLogo.apple({
    super.key,
    required this.color,
    this.size = const Size(18, 20),
  }) : apple = true;
  final bool apple;
  final Color color;
  final Size size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: size, painter: _LogoPainter(apple, color));
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.apple, this.color);
  final bool apple;
  final Color color;
  static const _g = [
    (
      'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z',
      Color(0xFFEA4335),
    ),
    (
      'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z',
      Color(0xFF4285F4),
    ),
    (
      'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z',
      Color(0xFFFBBC05),
    ),
    (
      'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z',
      Color(0xFF34A853),
    ),
  ];
  static const _apple =
      'M788.1 340.9c-5.8 4.5-108.2 62.2-108.2 190.5 0 148.4 130.3 200.9 134.2 202.2-.6 3.2-20.7 71.9-68.7 141.9-42.8 61.6-87.5 123.1-155.5 123.1s-85.5-39.5-164-39.5c-76.5 0-103.7 40.8-165.9 40.8s-105.6-57-155.5-127C46.7 790.7 0 663 0 541.8c0-194.4 126.4-297.5 250.8-297.5 66.1 0 121.2 43.4 162.7 43.4 39.5 0 101.1-46 176.3-46 28.5 0 130.9 2.6 198.3 99.2zm-234-181.5c31.1-36.9 53.1-88.1 53.1-139.3 0-7.1-.6-14.3-1.9-20.1-50.6 1.9-110.8 33.7-147.1 75.8-28.5 32.4-55.1 83.6-55.1 135.5 0 7.8 1.3 15.6 1.9 18.1 3.2.6 8.4 1.3 13.6 1.3 45.4 0 102.5-30.4 135.5-71.3z';

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (apple) {
      svgFit(canvas, size, const Size(814, 1000));
      canvas.drawPath(svgPath(_apple), Paint()..color = color);
    } else {
      svgFit(canvas, size, const Size(48, 48));
      for (final (d, c) in _g) {
        canvas.drawPath(svgPath(d), Paint()..color = c);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter o) => o.color != color;
}

/// The app's logo mark (Splash.mark) in a 64 box at [size], in [color]
/// (strokes round-capped as the splash kit draws them).
class AuMark extends StatelessWidget {
  const AuMark({
    super.key,
    required this.mark,
    required this.color,
    required this.size,
    this.letter = 'S',
    this.font,
    this.fillCircles = false,
  });
  final String mark;

  /// Every circle filled (auth.css on a deep stage: `.au-stage-brand svg circle[fill] { fill: #fff }`
  /// matches the marks' `fill="none"` rings too, so a ring draws as a solid dot, as in Chrome).
  final bool fillCircles;
  final Color color;
  final double size;
  final String letter;
  final TextStyle? font;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _MarkPainter(
      kSplashMarks[mark] ?? kSplashMarks['monogram']!,
      color,
      letter,
      font,
      fillCircles,
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(
    this.shapes,
    this.color,
    this.letter,
    this.font, [
    this.fillCircles = false,
  ]);
  final bool fillCircles;
  final List<(String, String, double, double)> shapes;
  final Color color;
  final String letter;
  final TextStyle? font;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64);
    for (final (kind, g, sw, op) in shapes) {
      if (op == 0) continue;
      final n = kind == 'p'
          ? const <double>[]
          : g.split(' ').map(double.parse).toList();
      final c = color.withValues(alpha: color.a * op);
      if (kind == 't') {
        final tp = TextPainter(
          text: TextSpan(
            text: letter,
            style: (font ?? const TextStyle()).copyWith(
              fontSize: n[2],
              color: c,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            n[0] - tp.width / 2,
            n[1] - tp.computeDistanceToActualBaseline(TextBaseline.alphabetic),
          ),
        );
        tp.dispose();
        continue;
      }
      final d = switch (kind) {
        'c' => svgCircle(n[0], n[1], n[2]),
        'r' => svgRect(n[0], n[1], n[2], n[3], n[4]),
        _ => g,
      };
      final p = Paint()..color = c;
      if (fillCircles && kind == 'c') {
        canvas.drawPath(svgPath(d), p);
      }
      if (sw > 0) {
        p
          ..style = PaintingStyle.stroke
          ..strokeWidth = sw
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      canvas.drawPath(svgPath(d), p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter o) => o.color != color || o.shapes != shapes;
}
