import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../games/scene_kit.dart';

/// photo-2.js `shot(k, w, h, P)`: little photographs drawn in a w × h box (dawn, sea, city at dusk,
/// forest, a flower, a coffee).
void shot(Canvas canvas, int k, double w, double h, Color P) {
  Paint f(int c) => fillP(Color(c));
  switch (k % 6) {
    case 0:
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), f(0xFFF6B48A));
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h * .55), f(0xFFF9D6A8));
      canvas.drawCircle(Offset(w * .62, h * .52), h * .2, f(0xFFFFF4D0));
      canvas.drawPath(
        Path()
          ..moveTo(0, h * .7)
          ..lineTo(w * .3, h * .48)
          ..lineTo(w * .55, h * .66)
          ..lineTo(w * .8, h * .5)
          ..lineTo(w, h * .62)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        fillP(mx(P, 30, const Color(0xFF7A4A62))),
      );
    case 1:
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), f(0xFF8FD0EA));
      canvas.drawRect(Rect.fromLTWH(0, h * .55, w, h * .45), f(0xFF2F86B8));
      // Q then T (the reflected control point)
      canvas.drawPath(
        Path()
          ..moveTo(0, h * .7)
          ..quadraticBezierTo(w * .25, h * .64, w * .5, h * .7)
          ..quadraticBezierTo(w * .75, h * .76, w, h * .7),
        strokeP(al(kWhite, .6), 1.4),
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * .55, h * .55)
          ..relativeLineTo(w * .08, -h * .22)
          ..relativeLineTo(0, h * .22)
          ..close(),
        f(0xFFFFFFFF),
      );
      canvas.drawCircle(Offset(w * .2, h * .25), h * .1, f(0xFFFFF8DE));
    case 2:
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), f(0xFF5B4A8A));
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h * .5),
        fillP(al(const Color(0xFFF19A7A), .55)),
      );
      for (final (x, y, bw) in const [
        (.05, .45, .18),
        (.25, .3, .16),
        (.43, .52, .2),
        (.66, .38, .14),
        (.82, .5, .2),
      ]) {
        canvas.drawRect(Rect.fromLTWH(w * x, h * y, w * bw, h), f(0xFF2C2448));
      }
      for (final (x, y) in const [
        (.3, .4),
        (.48, .6),
        (.7, .5),
        (.1, .6),
        (.86, .65),
      ]) {
        canvas.drawRect(Rect.fromLTWH(w * x, h * y, 2, 2), f(0xFFFFD27A));
      }
    case 3:
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), f(0xFFCFE8C4));
      canvas.drawPath(
        Path()
          ..moveTo(0, h * .62)
          ..quadraticBezierTo(w * .5, h * .5, w, h * .6)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        f(0xFF4F9A5E),
      );
      for (final (i, x) in const [.15, .38, .62, .85].indexed) {
        canvas.drawPath(
          Path()
            ..moveTo(w * x, h * (.22 + (i % 2) * .08))
            ..relativeLineTo(w * .1, h * .45)
            ..relativeLineTo(-w * .2, 0)
            ..close(),
          f(i.isOdd ? 0xFF2F6E44 : 0xFF26583A),
        );
      }
    case 4:
      canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h),
        fillP(mx(P, 18, const Color(0xFFFDE8EF))),
      );
      canvas.save();
      canvas.translate(w * .5, h * .45);
      for (final a in const [0, 72, 144, 216, 288]) {
        canvas.save();
        canvas.rotate(a * math.pi / 180);
        canvas.drawOval(
          ell(0, -h * .14, h * .12, h * .2),
          fillP(mx(P, 70, const Color(0xFFFFB3C8))),
        );
        canvas.restore();
      }
      canvas.drawCircle(Offset.zero, h * .08, f(0xFFFFD36B));
      canvas.restore();
      canvas.drawLine(
        Offset(w * .5, h * .62),
        Offset(w * .5, h),
        strokeP(const Color(0xFF4F9A5E), 2),
      );
    default:
      canvas.drawRect(Rect.fromLTWH(0, 0, w, h), f(0xFFE9D8C4));
      canvas.drawOval(ell(w * .5, h * .58, w * .32, h * .26), f(0xFFFFFFFF));
      canvas.drawOval(ell(w * .5, h * .55, w * .24, h * .18), f(0xFF7A4B2E));
      canvas.drawPath(
        Path()
          ..moveTo(w * .42, h * .55)
          ..relativeQuadraticBezierTo(w * .08, -h * .1, w * .16, 0)
          ..relativeQuadraticBezierTo(-w * .08, h * .1, -w * .16, 0),
        f(0xFFF4E3CC),
      );
  }
}
