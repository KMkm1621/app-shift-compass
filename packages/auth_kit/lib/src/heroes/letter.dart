import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/controller.dart';
import '../engine/color.dart';
import '../engine/fam_vecparts.dart';
import '../engine/fonts.dart';
import '../engine/hero.dart';
import '../engine/motion.dart';
import '../engine/svg.dart';

/// heroes/letter.js: the letter (email code / magic link). Clock q:
///   0 → .33 your email writes onto the envelope · .33 a stamp lands (a valid email) ·
///   .40 → .55 the flap folds shut (sending) · .55 → .78 sealed and postmarked ·
///   .78 → .86 the flap opens again · .86 → 1 the letter rises out, then "Welcome".
/// An error stamps the envelope (ADDRESS UNKNOWN · RETURN TO SENDER · DELAYED, NO SIGNAL).
class LetterHero extends AuVectorHero {
  const LetterHero(this.c);
  final AuthController c;

  @override
  Size get viewBox => const Size(300, 240);

  /// `.au-letter { height: 100%; max-width: 92% }`.
  @override
  double boxWidth(double w) => w * .92;

  @override
  int get errorMs => 570;

  @override
  bool get idle => false;

  static double _sp(double x, double a, double b) => heroSp(x, a, b);
  static double _io(double t) =>
      t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;
  static double _out(double t) => 1 - math.pow(1 - t, 3).toDouble();

  static const _word = {
    'invalid': 'ADDRESS UNKNOWN',
    'offline': 'DELAYED · NO SIGNAL',
  };

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final k = f.colors, q = f.q;
    // the stamp's knock: the whole envelope gives under it (420 ms after 150 ms)
    final live = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    if (live) {
      final t = f.err * errorMs - 150;
      if (t > 0 && t < 420) {
        final p = kAuEase.transform(t / 420);
        final dy = _keys(p, const [0, .5, .75, 1], const [0, 5, -2, 0]);
        final sy = _keys(p, const [0, .5, .75, 1], const [1, .985, 1, 1]);
        final m = canvas.getTransform(), s = m[0];
        canvas.translate(150, 120);
        canvas.translate(0, dy / s);
        canvas.scale(1, sy);
        canvas.translate(-150, -120);
      }
    }
    vxDropShadows(canvas, (cv) => _draw(cv, f, k, q), const [
      (-2, 3, 2, Color.fromRGBO(90, 50, 20, .12)),
      (-14, 22, 22, Color.fromRGBO(110, 60, 20, .22)),
    ]);
  }

  void _draw(Canvas canvas, AuHeroFrame f, AuColors k, double q) {
    const paper = Color(0xFFFBF7EF),
        fold = Color(0xFFF3EAD9),
        edge = Color(0xFFE2D6C0);
    final Color ink = k.ink, primary = k.primary, onPrimary = k.onPrimary;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = edge;
    // the soft shadow under the envelope
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(150, 214), width: 236, height: 20),
      Paint()
        ..color = const Color(0xFF1A1408).withValues(alpha: .10)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    final shut = _io(_sp(q, .40, .55)) * (1 - _io(_sp(q, .78, .86)));
    final s = shut * 2 - 1;
    final st = _out(_sp(q, .30, .38));
    final rise = _io(_sp(q, .84, 1));
    final lift = math.sin(math.pi * _sp(q, .45, .65));
    canvas.save();
    canvas.translate(lift * 10, -lift * 12);
    canvas.rotate(-lift * 3 * math.pi / 180);
    // the envelope's back
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 58, 260, 150),
      const Radius.circular(10),
    );
    canvas.drawRRect(body, Paint()..color = paper);
    canvas.drawRRect(body, stroke);
    // the open flap behind (pointing up when open)
    if (s <= 0) {
      canvas.save();
      canvas.translate(0, 66);
      canvas.scale(1, math.max(.0001, -s));
      canvas.translate(0, -66);
      final fb = svgPath('M20 66 L150 150 L280 66 Z');
      canvas.drawPath(fb, Paint()..color = fold);
      canvas.drawPath(
        fb,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..strokeJoin = StrokeJoin.round
          ..color = edge,
      );
      canvas.restore();
    }
    // the letter inside (clipped to the pocket's top), rising at the end
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(20, -200, 260, 378));
    canvas.translate(0, -96 * rise);
    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(38, 70, 224, 132),
      const Radius.circular(8),
    );
    canvas.drawRRect(card, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0xFFECE6DA),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(58, 88, 30, 30),
        const Radius.circular(9),
      ),
      Paint()..color = primary,
    );
    canvas.save();
    canvas.translate(62, 92);
    _mark(canvas, onPrimary, f);
    canvas.restore();
    final hello = _sp(q, .92, 1);
    if (hello > 0) {
      vxText(
        canvas,
        'Welcome',
        f
            .display(size: 22, weight: 600, color: ink)
            .copyWith(color: ink.withValues(alpha: ink.a * hello)),
        58,
        148,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(58, 162, 150, 7),
        const Radius.circular(3.5),
      ),
      Paint()..color = const Color(0xFFEBE5DA),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(58, 176, 104, 7),
        const Radius.circular(3.5),
      ),
      Paint()..color = const Color(0xFFF1ECE3),
    );
    canvas.restore();
    // the pocket
    final pocket = svgPath(
      'M20 82 L120 150 Q150 170 180 150 L280 82 L280 198 Q280 208 270 208 L30 208 Q20 208 20 198 Z',
    );
    canvas.drawPath(pocket, Paint()..color = paper);
    canvas.drawPath(
      pocket,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeJoin = StrokeJoin.round
        ..color = edge,
    );
    // the address: what you typed, until the letter comes out
    final email = ((c.vals['email'] as String?) ?? '').trim();
    final to = email.length > 34 ? '${email.substring(0, 33)}…' : email;
    final toOp = 1 - _sp(q, .80, .86);
    if (to.isNotEmpty && toOp > 0) {
      vxText(
        canvas,
        to,
        AuFonts.text(size: 13, color: ink.withValues(alpha: ink.a * toOp)),
        150,
        186,
        anchor: 'middle',
      );
    }
    // the flap in front once it folds shut
    if (s > 0) {
      canvas.save();
      canvas.translate(0, 58);
      canvas.scale(1, s);
      canvas.translate(0, -58);
      final fp = svgPath(
        'M20 66 Q20 58 28 58 L272 58 Q280 58 280 66 L158 146 Q150 151 142 146 Z',
      );
      canvas.drawPath(fp, Paint()..color = fold);
      canvas.drawPath(
        fp,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..strokeJoin = StrokeJoin.round
          ..color = edge,
      );
      canvas.restore();
    }
    // the stamp lands with a small turn
    if (st > 0) {
      canvas.save();
      canvas.translate(222, 92);
      canvas.rotate(((1 - st) * -18 + 4) * math.pi / 180);
      canvas.scale(.4 + .6 * st);
      canvas.saveLayer(
        null,
        Paint()..color = Color.fromRGBO(0, 0, 0, st.clamp(0, 1)),
      );
      final outer = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -26, 44, 52),
        const Radius.circular(3),
      );
      canvas.drawRRect(outer, Paint()..color = const Color(0xFFFFFFFF));
      _dashed(canvas, Path()..addRRect(outer), edge, 1, 3, 2.4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-17, -21, 34, 42),
          const Radius.circular(2),
        ),
        Paint()..color = primary,
      );
      canvas.translate(-11, -11);
      _mark(canvas, onPrimary, f);
      canvas.restore();
      canvas.restore();
    }
    // the postmark while sealed
    final post = .9 * _sp(q, .52, .58) * (1 - _sp(q, .80, .84));
    if (post > 0) {
      canvas.save();
      canvas.translate(196, 104);
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, post));
      Paint ring(double op, double w) => Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..color = ink.withValues(alpha: ink.a * op);
      canvas.drawCircle(Offset.zero, 22, ring(.38, 1.5));
      canvas.drawCircle(Offset.zero, 16, ring(.22, 1));
      canvas.drawPath(svgPath('M24 -8 h46 M24 0 h52 M24 8 h46'), ring(.3, 1.5));
      canvas.restore();
      canvas.restore();
    }
    // the rubber stamp of an error
    final kind = f.state;
    if (kind != null) {
      final col = kind == 'offline' ? k.muted : k.error;
      var sc = 1.0, op = 1.0;
      if (f.err < 1 && f.errKind != null) {
        final t = f.err * errorMs;
        if (kind == 'offline') {
          op = kAuEase.transform((t / 240).clamp(0, 1));
        } else if (t < 300) {
          final p = const Cubic(.5, 0, .75, 0).transform(t / 300);
          sc = _keys(p, const [0, .55, 1], const [1.7, .96, 1]);
          op = _keys(p, const [0, .55, 1], const [0, 1, 1]);
        }
      }
      // the ink's speckle (feTurbulence) reads as a little lighter
      final a = (kind == 'offline' ? .55 : .92) * op * .86;
      canvas.save();
      canvas.translate(150, 178);
      canvas.rotate(-8 * math.pi / 180);
      canvas.scale(sc);
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, a));
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..color = col;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-92, -19, 184, 38),
          const Radius.circular(6),
        ),
        p..strokeWidth = 3.4,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-86, -13, 172, 26),
          const Radius.circular(3),
        ),
        p..strokeWidth = 1.2,
      );
      vxText(
        canvas,
        _word[kind] ?? 'RETURN TO SENDER',
        AuFonts.text(size: 14, weight: 800, color: col),
        0,
        5,
        anchor: 'middle',
        length: 150,
      );
      canvas.restore();
      canvas.restore();
    }
    canvas.restore();
  }

  void _mark(Canvas canvas, Color color, AuHeroFrame f) => vxMark(
    canvas,
    c.app.mark,
    color,
    22,
    letter: c.app.brand.trim().isEmpty
        ? 'S'
        : c.app.brand.trim()[0].toUpperCase(),
    font: f.display(size: 30, weight: 700),
  );

  static void _dashed(
    Canvas canvas,
    Path path,
    Color color,
    double w,
    double on,
    double off,
  ) {
    final out = Path();
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        out.addPath(m.extractPath(d, math.min(d + on, m.length)), Offset.zero);
        d += on + off;
      }
    }
    canvas.drawPath(
      out,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..color = color,
    );
  }

  /// Keyframes at [at] offsets (one easing over the whole run, as WAAPI applies it).
  static double _keys(double p, List<double> at, List<double> v) {
    for (var i = 0; i < at.length - 1; i++) {
      if (p <= at[i + 1]) {
        final t = (p - at[i]) / (at[i + 1] - at[i]);
        return v[i] + (v[i + 1] - v[i]) * t;
      }
    }
    return v.last;
  }
}
