import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/color.dart';
import '../engine/controller.dart';
import '../engine/fam_vecparts.dart';
import '../engine/fonts.dart';
import '../engine/hero.dart';
import '../engine/motion.dart';
import '../engine/svg.dart';

/// heroes/ticket.js: a ticket on the brand colour. Your email prints onto it as you type; it is
/// punched when you send; the stub tears off along the perforation when you are in. Clock q:
/// .1 welcome · → .6 the form fills · .75 punched · .8 → 1 the stub tears and falls away.
/// An error voids it (a stamp across the face); offline puts it ON HOLD.
class TicketHero extends AuVectorHero {
  const TicketHero(this.c);
  final AuthController c;

  static const _body =
      'M14 20 h196 a10 10 0 0 0 20 0 h56 a10 10 0 0 1 10 10 v80 a10 10 0 0 1 -10 10 h-56 a10 10 0 0 0 -20 0 h-196 a10 10 0 0 1 -10 -10 v-80 a10 10 0 0 1 10 -10 z';

  static final List<double> _bars = () {
    var seed = 9;
    double r() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    return [for (var i = 0; i < 22; i++) r() > .5 ? 1.6 : .9];
  }();

  @override
  Size get viewBox => const Size(300, 140);

  /// `.au-ticket { width: 92%; max-height: 100% }`.
  @override
  double boxWidth(double w) => w * .92;

  @override
  int get errorMs => 570;

  @override
  bool get idle => false;

  static double _io(double t) =>
      t < .5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

  static const _word = {'invalid': 'CHECK', 'offline': 'ON HOLD'};

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final k = f.colors;
    final s = canvas.getTransform()[0];
    final live = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    if (live) {
      final t = f.err * errorMs - 150;
      if (t > 0 && t < 420) {
        final p = kAuEase.transform(t / 420);
        final dy = _keys(p, const [0, .5, .75, 1], const [0, 4, -1, 0]);
        final r = _keys(p, const [0, .5, .75, 1], const [0, -.6, 0, 0]);
        canvas.translate(150, 70 + dy / s);
        canvas.rotate(r * math.pi / 180);
        canvas.translate(-150, -70);
      }
    }
    // feDropShadow in user units: (0 2, σ 1.5, .25) and (0 14, σ 12, .35) of #2a0006
    vxDropShadows(canvas, (cv) => _ticket(cv, f, k), [
      (0, 2 * s, 3 * s, const Color.fromRGBO(42, 0, 6, .25)),
      (0, 14 * s, 24 * s, const Color.fromRGBO(42, 0, 6, .35)),
    ]);
    _void(canvas, f, k);
  }

  void _ticket(Canvas canvas, AuHeroFrame f, AuColors k) {
    final q = f.q;
    final body = svgPath(_body);
    const paper = Color(0xFFFFFDF8);
    // the left part
    canvas.save();
    canvas.clipRect(const Rect.fromLTWH(0, 0, 220, 140));
    canvas.drawPath(body, Paint()..color = paper);
    vxText(
      canvas,
      c.app.brand.toUpperCase(),
      AuFonts.text(size: 11, weight: 700, color: k.accent, ls: 2 / 11),
      30,
      46,
    );
    vxText(
      canvas,
      'ADMIT ONE',
      f
          .display(size: 30, weight: 800, color: k.ink)
          .copyWith(letterSpacing: -1),
      30,
      80,
    );
    canvas.drawLine(
      const Offset(30, 98),
      const Offset(196, 98),
      Paint()
        ..color = k.line
        ..strokeWidth = 1,
    );
    final foil = RRect.fromRectAndRadius(
      const Rect.fromLTWH(200, 14, 9, 112),
      const Radius.circular(2),
    );
    canvas.drawRRect(
      foil,
      Paint()
        ..shader = svgLinear(
          foil.outerRect,
          Offset.zero,
          const Offset(1, 1),
          const [
            Color(0xFFFFD1F0),
            Color(0xFFB8F2FF),
            Color(0xFFFFF6B0),
            Color(0xFFC9B8FF),
            Color(0xFFB6FFD8),
            Color(0xFFFFD1F0),
          ],
          const [0, .22, .45, .68, .86, 1],
        ),
    );
    canvas.saveLayer(null, Paint()..color = const Color.fromRGBO(0, 0, 0, .7));
    canvas.drawRRect(
      foil,
      Paint()
        ..shader = svgLinear(
          foil.outerRect,
          Offset.zero,
          const Offset(1, .4),
          const [
            Color.fromRGBO(255, 255, 255, 0),
            Color.fromRGBO(255, 255, 255, .55),
            Color.fromRGBO(255, 255, 255, 0),
          ],
          const [0, .5, 1],
        ),
    );
    canvas.restore();
    final email = ((c.vals['email'] as String?) ?? '').trim();
    vxText(
      canvas,
      email.isEmpty
          ? 'Your email'
          : email.length > 30
          ? '${email.substring(0, 29)}…'
          : email,
      AuFonts.text(size: 11, color: email.isEmpty ? k.muted : k.ink),
      30,
      114,
    );
    final punch = heroSp(q, .66, .76);
    if (punch > 0) {
      canvas.drawCircle(
        const Offset(196, 46),
        7,
        Paint()..color = k.band.withValues(alpha: punch),
      );
    }
    canvas.restore();
    // the stub, tearing away about (220, 110)
    final tear = _io(heroSp(q, .8, 1));
    final op = 1 - .9 * heroSp(q, .9, 1);
    canvas.save();
    canvas.translate(220, 110);
    canvas.translate(tear * 18, tear * 46);
    canvas.rotate(tear * 16 * math.pi / 180);
    canvas.translate(-220, -110);
    if (op < 1) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, op));
    }
    canvas.clipRect(const Rect.fromLTWH(220, 0, 80, 140));
    canvas.drawPath(body, Paint()..color = paper);
    final bar = Paint()..color = k.ink;
    for (var i = 0; i < 22; i++) {
      canvas.drawRect(Rect.fromLTWH(236 + i * 2.6, 40, _bars[i], 60), bar);
    }
    vxText(
      canvas,
      'No. 0042',
      AuFonts.text(size: 8, color: k.muted, features: AuFonts.tabular),
      263,
      118,
      anchor: 'middle',
    );
    if (op < 1) canvas.restore();
    canvas.restore();
    // the perforation
    final perf = Paint()
      ..color = k.line
      ..strokeWidth = 1.4;
    for (var y = 30.0; y < 110; y += 7) {
      canvas.drawLine(Offset(220, y), Offset(220, math.min(110, y + 3)), perf);
    }
  }

  void _void(Canvas canvas, AuHeroFrame f, AuColors k) {
    final kind = f.state;
    if (kind == null) return;
    final col = kind == 'offline' ? k.muted : k.error;
    var sc = 1.0, rot = 0.0, op = 1.0;
    if (f.err < 1 && f.errKind != null) {
      final t = f.err * errorMs;
      if (kind == 'offline') {
        op = kAuEase.transform((t / 240).clamp(0, 1));
      } else if (t < 300) {
        final p = const Cubic(.5, 0, .75, 0).transform(t / 300);
        sc = _keys(p, const [0, .55, 1], const [1.8, .95, 1]);
        rot = _keys(p, const [0, .55, 1], const [6, 0, 0]);
        op = _keys(p, const [0, .55, 1], const [0, 1, 1]);
      }
    }
    final a = (kind == 'offline' ? .6 : .92) * op * .86;
    canvas.save();
    canvas.translate(112, 72);
    canvas.rotate(-12 * math.pi / 180);
    canvas.scale(sc);
    canvas.rotate(rot * math.pi / 180);
    canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, a));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-74, -27, 148, 54),
        const Radius.circular(8),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = col,
    );
    vxText(
      canvas,
      _word[kind] ?? 'VOID',
      f.display(size: 38, weight: 800, color: col),
      0,
      13,
      anchor: 'middle',
      length: 118,
    );
    canvas.restore();
    canvas.restore();
  }

  static double _keys(double p, List<double> at, List<double> v) {
    for (var i = 0; i < at.length - 1; i++) {
      if (p <= at[i + 1]) {
        return v[i] + (v[i + 1] - v[i]) * (p - at[i]) / (at[i + 1] - at[i]);
      }
    }
    return v.last;
  }
}
