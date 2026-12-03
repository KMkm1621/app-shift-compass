import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/css.dart';
import '../engine/fonts.dart';
import '../engine/hero.dart';
import '../engine/svg.dart';
import 'food/food_scenes.dart';

/// heroes/motifs/food.js `food-bowl`: a ramen bowl in the brand colour.
/// Toppings land one by one as the form fills (egg .28, greens .44, fish
/// cake .56, nori .68, chopsticks .8), the steam thickens while it sends, and
/// a "Ready" tag pops when you are in (q .95 → 1). An error lets the steam
/// die, shows a red tag with the error's word and knocks the bowl once;
/// offline only cools it. The worked example of PORTING.md "A vector scene".
class FoodBowlHero extends AuVectorHero {
  const FoodBowlHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static const _word = {
    'invalid': 'Check details',
    'wrong': 'Not quite',
    'code': 'Wrong code',
    'locked': 'Locked',
    'failed': 'Try again',
    'offline': 'Offline',
  };

  // ids → none: the SVG's <defs> become local values below; nothing is shared between drawings.
  static const _waves = [
    'M118 96c-10-14 10-22 0-38s8-24 2-36',
    'M150 92c-12-16 12-24 0-42s10-26 2-40',
    'M182 96c-10-14 10-22 0-38s8-24 2-36',
  ];
  static const _noodles = [
    'M70 120c14-8 22 8 36 0s22 8 36 0 22 8 36 0 22 8 36 0',
    'M76 128c14-8 22 8 36 0s22 8 36 0 22 8 36 0 22 8 36 0',
    'M90 112c14-8 22 8 36 0s22 8 36 0 22 8 36 0',
  ];

  static Paint _fill(Color c) => Paint()..color = c;
  static Paint _stroke(Color c, double w, {StrokeCap cap = StrokeCap.round}) =>
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = cap
        ..strokeJoin = StrokeJoin.miter
        ..color = c;
  static Rect _ell(double cx, double cy, double rx, double ry) =>
      Rect.fromLTRB(cx - rx, cy - ry, cx + rx, cy + ry);

  /// A topping's landing at clock q: (opacity, y offset) — `sp(q, at − .06, at)`, dropped 26 units with [heroBack].
  static (double, double) _land(double q, double at) {
    final k = heroSp(q, at - .06, at);
    return (k, (1 - heroBack(k)) * -26);
  }

  /// CSS `filter: saturate(s) brightness(b)` as a colour matrix (the broth on an error).
  static ColorFilter _satBright(double s, double b) {
    const lr = .2126, lg = .7152, lb = .0722;
    List<double> row(double r, double g, double bl) => [
      r * b,
      g * b,
      bl * b,
      0,
      0,
    ];
    return ColorFilter.matrix([
      ...row(lr + (1 - lr) * s, lg - lg * s, lb - lb * s),
      ...row(lr - lr * s, lg + (1 - lg) * s, lb - lb * s),
      ...row(lr - lr * s, lg - lg * s, lb + (1 - lb) * s),
      0,
      0,
      0,
      1,
      0,
    ]);
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final primary = C.primary;
    // the one-off answer to an error (error(kind)): the tag drops in over 260 ms, the bowl knocks over 440 ms
    final e = f.err;

    // glow (fb-glow): the accent under the bowl when you are in
    final done = heroSp(q, .95, 1);
    canvas.drawOval(
      _ell(150, 150, 140, 70),
      _fill(C.accent.withValues(alpha: .18 * done)),
    );
    // the shadow under the bowl
    canvas.drawOval(
      _ell(150, 212, 96, 9),
      _fill(const Color(0xFF000000).withValues(alpha: .14)),
    );

    // steam (fb-steam): three blurred waves rising; heat follows the clock, an error kills it
    final heat = bad != null && bad != 'offline'
        ? 0.0
        : bad == 'offline'
        ? .15
        : .25 + .55 * heroSp(q, .1, .85) + .2 * heroSp(q, .86, .95);
    if (heat > 0) {
      final p = _stroke(C.ink.withValues(alpha: heat * .32), 5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4);
      for (final (i, d) in _waves.indexed) {
        canvas.save();
        canvas.translate(
          math.sin(f.t * 1.3 + i * 2) * 4,
          -((f.t * 14 + i * 9) % 18),
        );
        canvas.drawPath(svgPath(d), p);
        canvas.restore();
      }
    }

    // the bowl (fb-bowl); an error knocks it (transform-origin 0 0 of the viewBox, as SVG does)
    canvas.save();
    if (e < 1 && bad != null && bad != 'offline') {
      final (dy, rot) = _knock(e);
      canvas.translate(0, dy);
      canvas.rotate(rot * math.pi / 180);
    }
    final body = svgPath('M46 118h208c0 52-46 88-104 88S46 170 46 118z');
    canvas.drawPath(
      body,
      Paint()
        ..shader = svgLinear(
          body.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          [primary, cmix(primary, .7, const Color(0xFF000000))],
          const [0, 1],
        ),
    );
    canvas.drawPath(
      svgPath('M62 132c10 34 44 58 88 58'),
      _stroke(const Color(0x38FFFFFF), 5),
    );
    canvas.drawPath(
      svgPath('M120 200h60l-6 10h-48z'),
      _fill(cmix(primary, .6, const Color(0xFF000000))),
    );
    canvas.drawOval(_ell(150, 118, 106, 26), _fill(const Color(0xFFFFFAF2)));
    final broth = _ell(150, 118, 98, 21);
    final bp = Paint()
      ..shader = svgRadial(
        broth,
        const Offset(.5, .4),
        .7,
        const [Color(0xFFF6C77A), Color(0xFFE0953D), Color(0xFFB8692A)],
        const [0, .7, 1],
      );
    if (bad != null) bp.colorFilter = _satBright(.55, .92);
    canvas.drawOval(broth, bp);

    // inside the broth (clip-path ellipse 150 118 104 24): noodles and the toppings that sit in it
    canvas.save();
    canvas.clipPath(Path()..addOval(_ell(150, 118, 104, 24)));
    final np = _stroke(const Color(0xFFF8DC8C).withValues(alpha: .95), 3.2);
    for (final d in _noodles) {
      canvas.drawPath(svgPath(d), np);
    }
    _topping(canvas, q, .28, (a) {
      canvas.drawOval(
        _ell(112, 112, 17, 12),
        _fill(const Color(0xFFFFFFFF).withValues(alpha: a)),
      );
      canvas.drawOval(
        _ell(114, 113, 8, 6),
        _fill(const Color(0xFFF2A12B).withValues(alpha: a)),
      );
    });
    _topping(canvas, q, .44, (a) {
      final g = _fill(const Color(0xFF3F9A4B).withValues(alpha: a));
      for (final (x, y, r) in const [
        (176.0, 108.0, 5.0),
        (186.0, 114.0, 4.0),
        (168.0, 117.0, 4.0),
        (192.0, 104.0, 3.5),
        (180.0, 121.0, 3.0),
      ]) {
        canvas.drawCircle(Offset(x, y), r, g);
      }
    });
    _topping(canvas, q, .56, (a) {
      canvas.drawCircle(
        const Offset(146, 104),
        9,
        _fill(const Color(0xFFFFFFFF).withValues(alpha: a)),
      );
      canvas.drawPath(
        svgPath('M146 98a6 6 0 1 1-5 6'),
        _stroke(const Color(0xFFE5577A).withValues(alpha: a), 2.4),
      );
    });
    canvas.restore();
    // the nori and the chopsticks stand out of the bowl (not clipped)
    _topping(canvas, q, .68, (a) {
      canvas.drawPath(
        svgPath('M214 78l22 6-14 46-20-4z'),
        _fill(const Color(0xFF1D2B22).withValues(alpha: a)),
      );
      canvas.drawPath(
        svgPath('M216 84l14 4'),
        _stroke(
          const Color(0xFF3B5A45).withValues(alpha: a),
          2,
          cap: StrokeCap.butt,
        ),
      );
    });
    _topping(canvas, q, .8, (a) {
      canvas.drawPath(
        svgPath('M70 64l132 58'),
        _stroke(const Color(0xFFC99A5B).withValues(alpha: a), 6),
      );
      canvas.drawPath(
        svgPath('M58 80l140 48'),
        _stroke(const Color(0xFFB5864A).withValues(alpha: a), 6),
      );
    });
    // the rim's highlight (a white gradient along the rim)
    final rim = svgPath('M48 112c40-10 164-10 204 0');
    canvas.drawPath(
      rim,
      _stroke(const Color(0xFFFFFFFF), 4, cap: StrokeCap.butt)
        ..shader = svgLinear(
          rim.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          const [Color(0x00FFFFFF), Color(0x59FFFFFF), Color(0x00FFFFFF)],
          const [0, .5, 1],
        ),
    );
    canvas.restore();

    // the Ready tag (fb-tag): pops in on q .95 → 1
    if (done > 0) {
      final b = heroBack(done);
      canvas.save();
      canvas.translate(150, 40 - 8 * b + 8);
      canvas.scale(.8 + .2 * b);
      _pill(
        canvas,
        C.ok.withValues(alpha: done),
        'Ready',
        check: true,
        alpha: done,
      );
      canvas.restore();
    }
    // the error tag (fb-err): its word, red (offline: muted); drops in over 260 ms
    if (bad != null) {
      final te = bad == 'offline' ? 1.0 : clamp01(e * 440 / 260);
      final ee = Curves.easeOut.transform(
        te,
      ); // cubic-bezier(.23,1,.32,1) ≈ ease-out
      canvas.save();
      canvas.translate(150, 30 + 10 * ee);
      canvas.scale(.7 + .3 * ee);
      _pill(
        canvas,
        (bad == 'offline' ? C.muted : C.error).withValues(alpha: ee),
        _word[bad] ?? 'Not quite',
        alpha: ee,
        size: 14,
      );
      canvas.restore();
    }
  }

  /// The bowl's knock (bowl.animate: translateY 5 / rotate −1.4° at 35 %, −2 / .8° at 70 %), at progress e.
  static (double, double) _knock(double e) {
    final x = const Cubic(.23, 1, .32, 1).transform(e);
    double lerp(double a, double b, double t) => a + (b - a) * t;
    if (x < .35) return (lerp(0, 5, x / .35), lerp(0, -1.4, x / .35));
    if (x < .7) {
      return (lerp(5, -2, (x - .35) / .35), lerp(-1.4, .8, (x - .35) / .35));
    }
    return (lerp(-2, 0, (x - .7) / .3), lerp(.8, 0, (x - .7) / .3));
  }

  void _topping(
    Canvas canvas,
    double q,
    double at,
    void Function(double alpha) draw,
  ) {
    final (a, dy) = _land(q, at);
    if (a <= 0) return;
    canvas.save();
    canvas.translate(0, dy);
    draw(a);
    canvas.restore();
  }

  /// A 112 × 34 pill (rx 17) centred on the origin: an optional check and a word in white Inter 700.
  void _pill(
    Canvas canvas,
    Color fill,
    String word, {
    bool check = false,
    double alpha = 1,
    double size = 15,
  }) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-56, -17, 112, 34),
        const Radius.circular(17),
      ),
      _fill(fill),
    );
    final white = const Color(0xFFFFFFFF).withValues(alpha: alpha);
    if (check) {
      canvas.drawPath(
        svgPath('M-40 0l7 7 13-13'),
        _stroke(white, 4)..strokeJoin = StrokeJoin.round,
      );
    }
    final tp = TextPainter(
      text: TextSpan(
        text: word,
        style: AuFonts.text(size: size, weight: 700, color: white),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final base = tp.computeDistanceToActualBaseline(ui.TextBaseline.alphabetic);
    // <text x y=6>: the baseline at y 6; Ready starts at x −12, the error word is centred (text-anchor middle)
    tp.paint(canvas, Offset(check ? -12 : -tp.width / 2, 6 - base));
    tp.dispose();
  }
}

/// Registers the food scenes (call once; `AuthKit.ensureScenes` does it).
void registerFoodScenes() {
  kAuMotifs['food-bowl'] = const FoodBowlHero();
  registerFoodScenes2(kAuMotifs);
}
