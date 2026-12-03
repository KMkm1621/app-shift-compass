import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// A `<pattern patternUnits="userSpaceOnUse" patternTransform="rotate(20)">` of dots: a dot of
/// radius [r] at ([c], [c]) of every [tile] square, drawn over [area] (clip first).
void dotPattern(
  Canvas canvas,
  Rect area,
  double tile,
  double c,
  double r,
  Color color,
) {
  canvas.save();
  canvas.rotate(20 * math.pi / 180);
  // the area's corners in the pattern's (unrotated) space
  final a = -20 * math.pi / 180, ca = math.cos(a), sa = math.sin(a);
  var x0 = double.infinity, y0 = double.infinity;
  var x1 = -double.infinity, y1 = -double.infinity;
  for (final p in [
    area.topLeft,
    area.topRight,
    area.bottomLeft,
    area.bottomRight,
  ]) {
    final x = p.dx * ca - p.dy * sa, y = p.dx * sa + p.dy * ca;
    x0 = math.min(x0, x);
    y0 = math.min(y0, y);
    x1 = math.max(x1, x);
    y1 = math.max(y1, y);
  }
  final p = fillP(color);
  for (var i = (x0 / tile).floor() - 1; i <= (x1 / tile).ceil(); i++) {
    for (var j = (y0 / tile).floor() - 1; j <= (y1 / tile).ceil(); j++) {
      canvas.drawCircle(Offset(c + tile * i, c + tile * j), r, p);
    }
  }
  canvas.restore();
}

/// A path dashed `stroke-dasharray="[on] [off]"`, restarting on each contour (as Skia does).
Path dashed(Path src, double on, double off) {
  final out = Path();
  for (final m in src.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      out.addPath(m.extractPath(d, math.min(d + on, m.length)), Offset.zero);
      d += on + off;
    }
  }
  return out;
}

String _f1(double v) => v.toStringAsFixed(1);

/// heroes/motifs/entertainment.js `entertainment-panels`: a comic page that inks itself panel by
/// panel; sending, the page lifts; you're in: a jagged burst slaps onto the corner. An error slaps
/// a red burst and the page jumps; offline greys the page.
class EntertainmentPanelsHero extends AuVectorHero {
  const EntertainmentPanelsHero({this.type = 'grotesk'});

  /// The design's headline face (`var(--au-display)`), which the burst's words use.
  final String type;

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 540;

  static const _ink = Color(0xFF1A1614);
  static const _panels = [
    (58.0, 24.0, 184.0, 62.0, .26),
    (58.0, 92.0, 84.0, 58.0, .44),
    (148.0, 92.0, 94.0, 58.0, .6),
    (58.0, 156.0, 184.0, 50.0, .76),
  ];
  static const _words = {
    'invalid': 'Check it!',
    'wrong': 'Not quite!',
    'code': 'Wrong code!',
    'locked': 'Locked!',
    'failed': 'Try again!',
    'offline': 'Offline',
  };

  static final String _burst = () {
    const r = 42.0, n = 16;
    final b = StringBuffer();
    for (var i = 0; i < n * 2; i++) {
      final a = (i / (n * 2)) * math.pi * 2 - math.pi / 2;
      final rr = i % 2 == 1 ? r * .72 : r * (i % 4 != 0 ? 1 : 1.08);
      b.write(
        '${i > 0 ? 'L' : 'M'}${_f1(math.cos(a) * rr * 1.28)} ${_f1(math.sin(a) * rr)}',
      );
    }
    return '${b}Z';
  }();

  static final List<String> _rays = () {
    const cx = 100.0, cy = 121.0, n = 22, r0 = 18.0, r1 = 70.0;
    return [
      for (var i = 0; i < n; i++)
        () {
          final a = (i / n) * math.pi * 2;
          return 'M${_f1(cx + math.cos(a) * r0)} ${_f1(cy + math.sin(a) * r0)} '
              'L${_f1(cx + math.cos(a + .05) * r1)} ${_f1(cy + math.sin(a + .05) * r1)} '
              'L${_f1(cx + math.cos(a - .05) * r1)} ${_f1(cy + math.sin(a - .05) * r1)} Z';
        }(),
    ];
  }();

  void _art(Canvas canvas, int i, AuHeroFrame f) {
    final C = f.colors;
    switch (i) {
      case 0:
        const r = Rect.fromLTWH(58, 24, 184, 62);
        canvas.drawRect(r, fillP(cmix(C.primary, .55, hx(0x1b1a3a))));
        dotPattern(canvas, r, 5, 2.5, 1.05, op(C.primary, .5));
        canvas.drawCircle(const Offset(200, 44), 14, fillP(C.hl));
        canvas.drawCircle(const Offset(200, 44), 14, strokeP(_ink, 1.6));
        canvas.drawCircle(const Offset(195, 40), 3, fillP(op(kBlack, .1)));
        canvas.drawPath(
          svgPath(
            'M58 86 V62 H70 V52 H82 V66 H92 V44 H108 V60 H118 V56 H132 V70 H140 V48 H150 V40 H160 V64 H172 V58 H184 V72 H196 V62 H210 V54 H224 V68 H242 V86 Z',
          ),
          fillP(_ink),
        );
        for (final (x, y) in const [
          (74.0, 70.0),
          (98.0, 52.0),
          (98.0, 60.0),
          (144.0, 54.0),
          (154.0, 46.0),
          (154.0, 56.0),
          (214.0, 62.0),
          (176.0, 64.0),
        ]) {
          canvas.drawRect(Rect.fromLTWH(x, y, 3, 4), fillP(C.hl));
        }
      case 1:
        canvas.drawRect(const Rect.fromLTWH(58, 92, 84, 58), fillP(C.hl));
        final rp = fillP(op(_ink, .85));
        for (final d in _rays) {
          canvas.drawPath(svgPath(d), rp);
        }
        final bolt = svgPath(
          'M106 98 L86 124 H98 L90 146 L116 116 H104 L112 98 Z',
        );
        canvas.drawPath(bolt, fillP(kWhite));
        canvas.drawPath(bolt, strokeP(_ink, 2, join: StrokeJoin.round));
        canvas.drawPath(
          svgPath('M106 98 L86 124 H98 L90 146'),
          strokeP(op(C.primary, .8), 2.4, join: StrokeJoin.round),
        );
      case 2:
        const r = Rect.fromLTWH(148, 92, 94, 58);
        canvas.drawRect(r, fillP(cmix(C.primary, .22, kWhite)));
        dotPattern(canvas, r, 6, 3, 1.3, op(C.primary, .35));
        final eye = svgPath('M158 121 Q195 92 232 121 Q195 150 158 121 Z');
        canvas.drawPath(eye, fillP(kWhite));
        canvas.drawPath(eye, strokeP(_ink, 2.2));
        canvas.drawCircle(const Offset(195, 121), 13, fillP(C.primary));
        canvas.drawCircle(const Offset(195, 121), 13, strokeP(_ink, 1.6));
        canvas.drawCircle(const Offset(195, 121), 6, fillP(_ink));
        canvas.drawCircle(const Offset(199, 116), 3, fillP(kWhite));
        canvas.drawPath(
          svgPath(
            'M166 112 l-6 -8 M178 105 l-3 -9 M195 102 v-9 M212 105 l3 -9 M224 112 l6 -8',
          ),
          strokeP(_ink, 2, cap: StrokeCap.round),
        );
      case 3:
        const r = Rect.fromLTWH(58, 156, 184, 50);
        canvas.drawRect(r, fillP(kWhite));
        dotPattern(canvas, r, 5, 2.5, 1.05, op(C.primary, .28));
        canvas.drawPath(
          svgPath('M58 206 Q100 170 150 190 T242 176 V206 Z'),
          fillP(op(cmix(C.primary, .7, kBlack), .85)),
        );
        final bub = svgPath(
          'M86 166 H170 Q178 166 178 174 V184 Q178 192 170 192 H118 L104 202 L108 192 H86 Q78 192 78 184 V174 Q78 166 86 166 Z',
        );
        canvas.drawPath(bub, fillP(kWhite));
        canvas.drawPath(bub, strokeP(_ink, 2, join: StrokeJoin.round));
        for (final x in const [114.0, 128.0, 142.0]) {
          canvas.drawCircle(Offset(x, 179), 2.6, fillP(_ink));
        }
    }
  }

  void _burstAt(
    Canvas canvas,
    Color fill,
    String word,
    double size,
    Color ink, {
    bool dots = false,
    Color? dot,
  }) {
    final b = svgPath(_burst);
    canvas.drawPath(b, fillP(fill));
    canvas.drawPath(b, strokeP(_ink, 2.4, join: StrokeJoin.round));
    if (dots) {
      canvas.save();
      canvas.clipPath(b);
      dotPattern(canvas, b.getBounds(), 5, 2.5, 1.05, dot!);
      canvas.restore();
    }
    canvas.save();
    canvas.rotate(-8 * math.pi / 180);
    svgText(
      canvas,
      word,
      0,
      5,
      size: size,
      weight: 900,
      color: ink,
      face: type,
    );
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state, e = f.err;
    final erring = bad != null && bad != 'offline' && e < 1;
    if (bad == 'offline') greyLayer(canvas, .75);

    final lift = esp(q, .86, .92) * (1 - esp(q, .95, 1));
    blurEllipse(
      canvas,
      152,
      218,
      104 - 10 * lift,
      8,
      op(kBlack, .2 - .08 * lift),
      6,
      fx: -.2,
      fy: -.2,
      fw: 1.4,
      fh: 1.6,
    );

    // the page
    canvas.save();
    if (erring) {
      canvas.translate(
        0,
        keyframes(
          subP(e, 540, 420, 120),
          const [0, .35, .7, 1],
          const [0, 5, -2, 0],
        ),
      );
    }
    canvas.translate(150, 120);
    canvas.rotate((-2.5 + 2.5 * esp(q, .86, .92)) * math.pi / 180);
    canvas.translate(0, -6 * lift);
    canvas.scale(1 + .02 * lift);
    canvas.translate(-150, -120);
    final pg = svgPath('M46 14 H254 V206 L236 220 H46 Z');
    canvas.drawPath(
      pg,
      Paint()
        ..shader = svgLinear(
          pg.getBounds(),
          Offset.zero,
          const Offset(1, 1),
          [hx(0xfffef9), hx(0xf3ecdc)],
          const [0, 1],
        ),
    );
    canvas.drawPath(
      svgPath('M236 220 L254 206 H240 Q236 206 236 210 Z'),
      fillP(hx(0xe3d9c4)),
    );
    canvas.drawPath(svgPath('M46 14 H254'), strokeP(kWhite, 1.5));
    final po = .9 - .7 * esp(q, .2, .85);
    final pencil = Path();
    for (final (x, y, w, h, _) in _panels) {
      pencil.addPath(svgPath('M$x ${y}h${w}v${h}h${-w}Z'), Offset.zero);
    }
    pencil.addPath(
      svgPath(
        'M70 76 l20 -20 l18 14 M180 120 q15 -14 30 0 q-15 14 -30 0 M92 178 h60',
      ),
      Offset.zero,
    );
    canvas.drawPath(dashed(pencil, 3, 2.5), strokeP(op(hx(0x7fb2e8), po), 1));
    for (final (i, (x, y, w, h, at)) in _panels.indexed) {
      final b = esp(q, at - .14, at - .04), fo = esp(q, at - .06, at);
      final r = Rect.fromLTWH(x, y, w, h);
      if (fo > 0) {
        canvas.save();
        canvas.clipRect(r);
        alphaLayer(canvas, fo);
        _art(canvas, i, f);
        canvas.restore();
        canvas.restore();
      }
      if (b > 0) {
        final bp = strokeP(_ink, 2.6, join: StrokeJoin.round);
        canvas.drawPath(
          b >= 1
              ? (Path()..addRect(r))
              : svgTrim(svgPath('M$x ${y}h${w}v${h}h${-w}Z'), b),
          bp,
        );
      }
    }
    canvas.restore();

    // the bursts
    final k = esp(q, .95, 1);
    if (bad == null && k > 0) {
      canvas.save();
      canvas.translate(228, 36);
      canvas.rotate((1 - k) * 30 * math.pi / 180);
      canvas.scale(1.6 - .6 * eback(k));
      alphaLayer(canvas, k);
      _burstAt(
        canvas,
        C.hl,
        "You're in!",
        14,
        _ink,
        dots: true,
        dot: op(C.primary, .22),
      );
      canvas.restore();
      canvas.restore();
    }
    if (bad != null) {
      var rot = 0.0, s = 1.0, o = 1.0;
      if (erring) {
        const ez = Cubic(.5, 0, .75, 0);
        final p = subP(e, 540, 320);
        rot = keyframes(p, const [0, .6, 1], const [30, -4, 0], easing: ez);
        s = keyframes(p, const [0, .6, 1], const [1.7, .95, 1], easing: ez);
        o = keyframes(p, const [0, .6, 1], const [0, 1, 1], easing: ez);
      }
      canvas.save();
      canvas.translate(228, 36);
      canvas.rotate(rot * math.pi / 180);
      canvas.scale(s);
      alphaLayer(canvas, o);
      _burstAt(
        canvas,
        bad == 'offline' ? C.muted : C.error,
        _words[bad] ?? 'Not quite!',
        12.5,
        kWhite,
      );
      canvas.restore();
      canvas.restore();
    }
    if (bad == 'offline') canvas.restore();
  }
}
