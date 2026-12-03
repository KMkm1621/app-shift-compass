import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';

/// heroes/motifs/events.js `events-neon`: a sign on a dark brick wall, glass tubes in the brand's
/// light. The tubes ignite one by one with a flicker as the form fills (a moon, two stars, a
/// cocktail glass, its drink, the stem, an olive, an arrow to the door); sending, the sign hums;
/// you're in, it blooms full bright with sparkles and a "You're on" tag. An error makes it stutter
/// and go dark; offline every tube is cold glass.
class EventsNeonHero extends AuVectorHero {
  const EventsNeonHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The sign's stutter (420 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 420;

  static Path _star(double x, double y, double s) => Path()
    ..moveTo(x, y - 8 * s)
    ..lineTo(x + 2 * s, y - 2 * s)
    ..lineTo(x + 8 * s, y)
    ..lineTo(x + 2 * s, y + 2 * s)
    ..lineTo(x, y + 8 * s)
    ..lineTo(x - 2 * s, y + 2 * s)
    ..lineTo(x - 8 * s, y)
    ..lineTo(x - 2 * s, y - 2 * s)
    ..close();

  // (path, colour key 0 pale · 1 primary · 2 olive, at, width)
  static final List<(Path, int, double, double)> _tubes = [
    (svgPath('M100 44a20 20 0 1 0 12 34a16 16 0 1 1 -12 -34z'), 0, .2, 3.4),
    (_star(208, 50, 1.4), 0, .28, 2.6),
    (_star(234, 86, 1), 0, .36, 2.4),
    (svgPath('M110 76H190L150 122Z'), 1, .46, 3.4),
    (svgPath('M121 86H179'), 0, .55, 2.6),
    (svgPath('M150 122V158M126 164Q150 154 174 164'), 1, .63, 3.4),
    (svgPath('M172 60L146 96'), 2, .71, 2.4),
    (
      svgPath('M146 96m-5.5 0a5.5 5.5 0 1 0 11 0a5.5 5.5 0 1 0 -11 0'),
      2,
      .71,
      2.8,
    ),
    (svgPath('M88 190H204M192 179L206 190L192 201'), 1, .8, 3.4),
  ];
  static final List<Rect> _boxes = [for (final t in _tubes) tightBounds(t.$1)];

  static const _clips = [
    (110.0, 76.0),
    (190.0, 76.0),
    (150.0, 140.0),
    (92.0, 190.0),
    (200.0, 190.0),
    (100.0, 62.0),
  ];
  static const _sp = [
    (118.0, 74.0),
    (186.0, 74.0),
    (206.0, 50.0),
    (150.0, 122.0),
    (88.0, 190.0),
    (230.0, 82.0),
  ];
  static final Path _spark = svgPath(
    'M0 -5L1.2 -1.2L5 0L1.2 1.2L0 5L-1.2 1.2L-5 0L-1.2 -1.2Z',
  );

  /// The ignition flicker as a pure function of k: blink, dark, catch, dip, on.
  static double _flick(double k) => k <= 0
      ? 0
      : k >= 1
      ? 1
      : k < .25
      ? .7
      : k < .4
      ? .08
      : k < .6
      ? .85
      : k < .7
      ? .25
      : 1;

  /// The brick pattern (28 × 14, user space), tiled over the wall.
  static void _bricks(Canvas canvas) {
    for (var ty = 0.0; ty < 230; ty += 14) {
      for (var tx = 0.0; tx < 300; tx += 28) {
        canvas.save();
        canvas.clipRect(Rect.fromLTWH(tx, ty, 28, 14));
        canvas.translate(tx, ty);
        canvas.drawRect(
          const Rect.fromLTWH(0, 0, 28, 14),
          fillP(const Color(0xFF2B2026)),
        );
        canvas.drawRRect(
          rrect(1, 1, 26, 5.6, 1),
          fillP(const Color(0xFF33262D)),
        );
        canvas.drawRRect(
          rrect(-13, 8, 26, 5.6, 1),
          fillP(const Color(0xFF30242A)),
        );
        canvas.drawRRect(
          rrect(15, 8, 26, 5.6, 1),
          fillP(const Color(0xFF2E2228)),
        );
        canvas.restore();
      }
    }
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, t = f.t, still = f.t == 0;
    final erring = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    // during the stutter the sign is drawn calm (bad = null), then it goes dark
    final bad = erring ? null : f.state;
    final done = sp(q, .93, 1), off = bad == 'offline';
    final hum = still
        ? 1.0
        : 1 - .05 * math.max(0, math.sin(t * 13) * math.sin(t * 3.1));
    final cols = [
      cmix(c.primary, .42, kWhite),
      c.primary,
      cmix(c.ok, .55, kWhite),
    ];
    final signO = erring
        ? waapi(
            f.err,
            const [0, .2, .4, .6, .8, 1],
            const [
              [1],
              [.15],
              [.9],
              [.1],
              [1],
              [1],
            ],
            ease: null,
          )[0]
        : 1.0;

    filtered(canvas, sat: off ? 0 : null, bright: off ? .85 : 1, () {
      // the wall, masked to a soft oval
      const all = Rect.fromLTWH(0, 0, 300, 230);
      canvas.save();
      canvas.clipRect(all);
      canvas.saveLayer(all, Paint());
      _bricks(canvas);
      final washO = bad != null ? 0.0 : .25 * sp(q, .2, .85) + .45 * done;
      if (washO > 0) {
        final wr = ell(150, 116, 130, 100);
        canvas.drawOval(
          wr,
          Paint()
            ..shader = bbRadial(
              wr,
              .5,
              .5,
              .5,
              [op(c.primary, .55 * washO), op(c.primary, 0)],
              const [0, 1],
            ),
        );
      }
      canvas.drawRect(
        all,
        Paint()
          ..shader = bbRadial(
            all,
            .5,
            .45,
            .62,
            const [Color(0x00000000), Color(0xB8000000)],
            const [.5, 1],
          ),
      );
      canvas.drawRect(
        all,
        Paint()
          ..blendMode = BlendMode.dstIn
          ..shader = bbRadial(
            all,
            .5,
            .48,
            .5,
            const [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
            const [.55, 1],
          ),
      );
      canvas.restore();
      canvas.restore();
      for (final (x, y) in _clips) {
        canvas.drawRRect(
          rrect(x - 2.5, y - 1.5, 5, 3, 1),
          fillP(const Color(0xFF6B6570)),
        );
      }
      // the sign
      canvas.save();
      scaleAbout(canvas, 1.08, 1.08, 150, 120);
      layer(canvas, signO, () {
        for (var i = 0; i < _tubes.length; i++) {
          final (p, ck, at, w) = _tubes[i];
          final col = cols[ck];
          var lit = _flick(sp(q, at - .06, at)) * hum;
          if (bad != null) lit = 0;
          final boost = 1 + .35 * done;
          final gO = math.min(1.0, .7 * lit * boost);
          final b = _boxes[i];
          if (gO > 0 && b.width > 0 && b.height > 0) {
            clipped(canvas, filterRegion(b, .4), () {
              canvas.drawPath(
                p,
                strokeP(
                  op(col, gO),
                  w + 8,
                  cap: StrokeCap.round,
                  join: StrokeJoin.round,
                )..maskFilter = blurM(4.5),
              );
            });
          }
          canvas.drawPath(
            p,
            strokeP(
              op(kWhite, off ? .08 : .14),
              w + 1.4,
              cap: StrokeCap.round,
              join: StrokeJoin.round,
            ),
          );
          if (lit > 0) {
            canvas.drawPath(
              p,
              strokeP(
                op(col, lit),
                w,
                cap: StrokeCap.round,
                join: StrokeJoin.round,
              ),
            );
            canvas.drawPath(
              p,
              strokeP(
                op(kWhite, .75 * lit),
                1.1,
                cap: StrokeCap.round,
                join: StrokeJoin.round,
              ),
            );
          }
        }
      });
      canvas.restore();
      // the sparkles
      if (bad == null && done > 0) {
        for (var i = 0; i < 6; i++) {
          final (x, y) = _sp[i];
          final tw = still ? 1.0 : .6 + .4 * math.sin(t * 5 + i * 2);
          final s = fx(done * tw * (.7 + (i % 2) * .4), 3);
          canvas.save();
          canvas.translate(x, y);
          canvas.scale(s);
          canvas.rotate(((t * 40 + i * 30) % 360) * math.pi / 180);
          canvas.drawPath(_spark, fillP(op(kWhite, done)));
          canvas.restore();
        }
      }
      // the tags (round 1: the tag's opacity is done itself)
      final d = bad != null ? 0.0 : done;
      popPill(canvas, 150, 8, "You're on", c.ok, d, opacity: d);
      if (f.state != null) {
        errPill(canvas, 150, 8, f.state!, c, e: runOf(f.err, errorMs, 260));
      }
    });
  }
}
