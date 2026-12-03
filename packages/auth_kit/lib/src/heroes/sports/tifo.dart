import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import 'common.dart';

/// heroes/motifs/sports-2.js `sports-tifo`: the home end under the floodlights, every fan holding up
/// a card. As you fill the form the cards are turned over, column by column, and the club's crest
/// grows across the stand in the brand colours; sending, a ripple runs along the rows. You're in:
/// the crest is whole, the floodlights flare and a "Matchday" tag lights. An error drops the cards
/// back face down; offline the stand greys.
class SportsTifoHero extends AuVectorHero {
  const SportsTifoHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The cards' jolt (340 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 340;

  static const int cols = 21, rows = 11;
  static const _back = Color(0xFF4B5262);

  /// A card: its box (unrounded, as the JS keeps it), column, row and its face's role
  /// (0 stand-a, 1 white, 2 gold, 3 brand).
  static final List<(double, double, double, double, int, int, int)>
  _cells = () {
    final out = <(double, double, double, double, int, int, int)>[];
    var yy = 44.0;
    for (var r = 0; r < rows; r++) {
      final w = 7 + r * .45, h = 8.5 + r * .8, x0 = 150 - (cols * (w + 1)) / 2;
      for (var col = 0; col < cols; col++) {
        final uu = (col + .5) / cols, vv = (r + .5) / rows;
        final half = vv < .42
            ? .37
            : .37 * math.max(0, 1 - math.pow((vv - .42) / .58, 1.5));
        final inShield = (uu - .5).abs() < half;
        final edge = inShield && ((uu - .5).abs() > half - .05 || vv < .06);
        final sash = ((uu - .5) - (vv - .5) * .8).abs() < .075, crown = vv < .2;
        final role = !inShield
            ? (col.isOdd ? 1 : 0)
            : edge
            ? 1
            : crown
            ? 2
            : sash
            ? 1
            : 3;
        out.add((x0 + col * (w + 1), yy, w, h, col, r, role));
      }
      yy += h + 1.1;
    }
    return out;
  }();

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final p = brandPaint(c);
    // the JS reads lum() of the brand paint; a color-mix() string reads as .5
    final lp = AuHex.lum(c.hex['primary']!);
    final mixed = lp > .45 || lp < .03;
    final gold = (mixed ? .5 : lp) > .4
        ? const Color(0xFF1B2340)
        : const Color(0xFFFFCC33);
    final faces = [cmix(p, .35, const Color(0xFF0B1430)), kWhite, gold, p];
    final done = sp(q, .93, 1),
        off = bad == 'offline',
        fail = bad != null && !off;
    final turn = fail ? 0.0 : sp(q, .14, .86) * 1.08 + .1 * done;
    final wave = !still && q > .85 && q < .97 && !fail;
    final flareO = fail
        ? 0.0
        : done * (still ? 1 : .85 + .15 * math.sin(t * 3));
    final jo = joltOf(f, errorMs, 340);
    final jy = jo == null
        ? 0.0
        : waapi(
            jo,
            const [0, .3, .7, 1],
            const [
              [0],
              [3],
              [-1],
              [0],
            ],
          )[0];

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : 1,
      () {
        final sh = ell(150, 214, 146, 10);
        canvas.drawOval(sh, Paint()..shader = fade(sh, kBlack, .45));
        _vfill(
          canvas,
          'M58 40L242 40L286 200H14Z',
          const Color(0xFF262C38),
          const Color(0xFF3A4150),
        );
        _vfill(
          canvas,
          'M2 200H298V214H2Z',
          const Color(0xFF3F8F46),
          const Color(0xFF2F7438),
        );
        canvas.drawLine(
          const Offset(2, 200),
          const Offset(298, 200),
          strokeP(op(kWhite, .5), 1.4),
        );
        _vfill(
          canvas,
          'M40 40L260 40L250 28H50Z',
          const Color(0xFF3A4252),
          const Color(0xFF1E232D),
        );
        canvas.drawLine(
          const Offset(50, 28),
          const Offset(250, 28),
          strokeP(const Color(0xFF5A6375), 2),
        );
        // the cards
        canvas.save();
        canvas.translate(0, jy);
        for (final (kx, ky, kw, kh, col, r, role) in _cells) {
          final th = (col + (r % 2) * .5) / cols;
          final fk = sp(turn, th - .06, th + .02);
          // a card flips: it narrows to an edge, then opens on its new face
          final sx = (1 - 2 * fk).abs(), face = fk > .5;
          final rip = wave ? math.max(0, math.sin(t * 6 - col * .45)) * 2 : 0.0;
          canvas.save();
          canvas.translate(tf(kx + kw / 2, 1), tf(ky - rip, 1));
          canvas.scale(tf(math.max(.08, sx), 3), 1);
          canvas.translate(tf(-kx - kw / 2, 1), tf(-ky, 1));
          canvas.drawRRect(
            rrect(tf(kx, 1), tf(ky, 1), tf(kw, 1), tf(kh, 1), 1.4),
            fillP(face ? faces[role] : _back),
          );
          canvas.restore();
        }
        canvas.restore();
        // the floodlights
        for (final lx in const [30.0, 270.0]) {
          canvas.save();
          canvas.translate(lx, 20);
          canvas.drawLine(
            const Offset(0, 8),
            const Offset(0, 40),
            strokeP(const Color(0xFF5A6375), 3),
          );
          canvas.drawRRect(
            rrect(-14, -6, 28, 14, 2),
            fillP(const Color(0xFF2B313D)),
          );
          for (final dx in const [-9.0, -3.0, 3.0, 9.0]) {
            canvas.drawCircle(
              Offset(dx, 1),
              2.4,
              fillP(const Color(0xFFE9ECF1)),
            );
          }
          if (flareO > 0) {
            final fr = Rect.fromCircle(center: Offset.zero, radius: 30);
            canvas.drawOval(
              fr,
              Paint()
                ..shader = svgRadial(
                  fr,
                  const Offset(.5, .5),
                  .5,
                  [
                    kWhite.withValues(alpha: .95 * flareO),
                    const Color(0xFFFFF6D6).withValues(alpha: .5 * flareO),
                    const Color(0xFFFFF6D6).withValues(alpha: 0),
                  ],
                  const [0, .3, 1],
                ),
            );
          }
          canvas.restore();
        }
      },
    );
    popPill(canvas, 150, 14, 'Matchday', c.ok, bad != null ? 0 : done);
    if (bad != null) errPill(canvas, 150, 14, bad, c, e: errIn(f, errorMs));
  }

  static void _vfill(Canvas canvas, String d, Color a, Color b) {
    final path = svgPath(d);
    canvas.drawPath(
      path,
      Paint()
        ..shader = svgLinear(
          path.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          [a, b],
          const [0, 1],
        ),
    );
  }
}
