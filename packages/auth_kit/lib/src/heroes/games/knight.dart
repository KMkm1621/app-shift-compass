import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/games.js `games-knight`: a little wooden board in three-quarter view. The knight, in
/// the brand colour, hops one L per field and lights each square it lands on (.32 .5 .68); sending, it
/// hangs at the top of its last leap; when you are in it lands on the gold square and the square lights
/// up. An error: the knight rears back and the gold square turns red. Offline: the board goes grey.
class GamesKnightHero extends AuVectorHero {
  const GamesKnightHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static Offset _t(int i, int j) =>
      Offset(150 + (i - j) * 30.0, 78 + (i + j) * 17.0);
  static String _dia(Offset p, [double s = 1]) {
    final x = p.dx, y = p.dy;
    return 'M$x ${y - 17 * s}L${x + 30 * s} ${y}L$x ${y + 17 * s}L${x - 30 * s} ${y}Z';
  }

  static final _path = [
    for (final (i, j) in const [(0, 0), (2, 1), (3, 3), (1, 2), (3, 1)])
      _t(i, j),
  ];
  static const _at = [.32, .5, .68];

  static const _light = [Color(0xFFF4E3C1), Color(0xFFE0C290)];
  static const _dark = [Color(0xFFB9824D), Color(0xFF8D5A30)];
  static const _ivory = [
    Color(0xFFFFFAF0),
    Color(0xFFEADFCA),
    Color(0xFFB9A688),
  ];
  static const _ebony = [
    Color(0xFF76604D),
    Color(0xFF3D2C20),
    Color(0xFF21160F),
  ];

  static const _baseSide = 'M-15 -2v-6a15 5.6 0 0 0 30 0v6a15 5.6 0 0 1-30 0z';
  static const _ring =
      'M-12.5 -9.5a12.5 4.4 0 0 0 25 0v-3a12.5 4.4 0 0 1-25 0z';
  static const _body =
      'M-10 -10C-11 -17 -7 -22 -6 -26C-10 -25 -15 -24 -17.5 -27.5C-19.5 -31.5 -14 -37 -9.5 -42C-7.5 -45 -5.5 -48.5 -4 -53L-.5 -47.5C6.5 -47 13.5 -40 13.5 -28C13.5 -19 10 -14.5 11 -10Z';
  static const _mane =
      'M-1 -46.5C6.5 -45 11.5 -37 11.5 -28C11.5 -21 9 -16 9.5 -11';
  static const _hi = 'M-8.5 -41.5C-12 -38 -16 -33 -16 -29.5';

  /// The knight's geometry box (fill-box, for the rear's transform-origin 50% 100%).
  static final Rect _kBox = tightBounds([
    Path()..addOval(ell(0, -2, 15, 5.6)),
    svgPath(_baseSide),
    Path()..addOval(ell(0, -8, 15, 5.6)),
    svgPath(_ring),
    svgPath(_body),
    svgPath(_mane),
    svgPath(_hi),
  ]);

  /// `baseOf(g, d)`: a round base in gradient [g] with its dark rim [d].
  static void _base(Canvas canvas, List<Color> g, Color d) {
    canvas.drawOval(ell(0, -2, 15, 5.6), fillP(d));
    final side = svgPath(_baseSide);
    canvas.drawPath(
      side,
      Paint()
        ..shader = boxLinear(
          tightBounds([side]),
          Offset.zero,
          const Offset(1, 1),
          g,
          const [0, .5, 1],
        ),
    );
    final top = ell(0, -8, 15, 5.6);
    canvas.drawOval(
      top,
      Paint()
        ..shader = boxLinear(top, Offset.zero, const Offset(1, 1), g, const [
          0,
          .5,
          1,
        ]),
    );
    canvas.drawOval(ell(0, -11, 10, 3.6), fillP(al(d, .5)));
  }

  static Paint _grad(Rect b, List<Color> g, [Offset to = const Offset(1, 1)]) =>
      Paint()
        ..shader = boxLinear(
          b,
          Offset.zero,
          to,
          g,
          g.length == 3 ? const [0, .5, 1] : const [0, 1],
        );

  void _knight(Canvas canvas, Color primary) {
    _base(canvas, _ivory, const Color(0xFF9C8A6E));
    final rim = [mx(primary, 70, kWhite), primary, mx(primary, 60, kBlack)];
    final ring = svgPath(_ring);
    canvas.drawPath(ring, _grad(ring.getBounds(), rim, const Offset(1, 0)));
    final body = svgPath(_body);
    canvas.drawPath(body, _grad(tightBounds([body]), _ivory));
    final mane = svgPath(_mane);
    canvas.drawPath(
      mane,
      roundP(kWhite, 3)
        ..shader = boxLinear(
          tightBounds([mane]),
          Offset.zero,
          const Offset(1, 0),
          rim,
          const [0, .5, 1],
        ),
    );
    canvas.drawPath(svgPath(_hi), roundP(al(kWhite, .8), 1.8));
    canvas.drawCircle(
      const Offset(-7, -37),
      1.8,
      fillP(const Color(0xFF2A2018)),
    );
    canvas.drawCircle(
      const Offset(-15.2, -29.2),
      1,
      fillP(const Color(0xFF2A2018)),
    );
  }

  void _rook(Canvas canvas) {
    _base(canvas, _ebony, const Color(0xFF1A120C));
    final a = svgPath('M-9 -10L-7.5 -31h15L9 -10z');
    canvas.drawPath(a, _grad(a.getBounds(), _ebony));
    final b = svgPath(
      'M-11 -31h22v-9h-5.5v3.5h-3.2v-3.5h-4.6v3.5h-3.2v-3.5H-11z',
    );
    canvas.drawPath(b, _grad(b.getBounds(), _ebony));
    canvas.drawPath(svgPath('M-6 -12l1-17'), roundP(al(kWhite, .22), 1.6));
  }

  void _pawn(Canvas canvas) {
    _base(canvas, _ebony, const Color(0xFF1A120C));
    final a = svgPath('M-8 -10C-6.5 -15 -4 -19 -4 -22h8c0 3 2.5 7 4 12z');
    canvas.drawPath(a, _grad(tightBounds([a]), _ebony));
    final e = ell(0, -22, 7, 2.4);
    canvas.drawOval(e, _grad(e, _ebony));
    final h = ell(0, -29, 7.4, 7.4);
    canvas.drawOval(h, _grad(h, _ebony));
    canvas.drawCircle(const Offset(-2.6, -31.5), 2.4, fillP(al(kWhite, .2)));
  }

  /// The knight's rear on an error (kin.animate): rotate 14° / up 6 at 30 %, −5° at 65 %, over 440 ms.
  static (double, double) _rear(double e) {
    final p = kEase.transform(e);
    const o = [0.0, .3, .65, 1.0];
    return (kf(p, const [0, 14, -5, 0], o), kf(p, const [0, -6, 0, 0], o));
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    filtered(canvas, dimFilter(bad), () {
      // the board's shadow (blurred, inside its filter region)
      canvas.save();
      canvas.clipRect(const Rect.fromLTRB(-18, 196, 318, 232));
      canvas.drawOval(
        ell(150, 214, 120, 9),
        fillP(al(kBlack, .2))..maskFilter = blurF(4),
      );
      canvas.restore();
      canvas.drawPath(
        svgPath('M30 129L150 197V210L30 142Z'),
        fillP(const Color(0xFF7D4C28)),
      );
      canvas.drawPath(
        svgPath('M150 197L270 129V142L150 210Z'),
        fillP(const Color(0xFF5A3418)),
      );
      canvas.drawPath(
        svgPath('M30 129L150 197L270 129'),
        strokeP(al(kWhite, .28), 1.2),
      );
      for (var i = 0; i < 4; i++) {
        for (var j = 0; j < 4; j++) {
          final d = svgPath(_dia(_t(i, j)));
          canvas.drawPath(
            d,
            _grad(d.getBounds(), (i + j) % 2 == 1 ? _dark : _light),
          );
        }
      }
      final top = svgPath('M150 61L270 129L150 197L30 129Z');
      canvas.drawPath(
        top,
        Paint()
          ..shader = boxLinear(
            top.getBounds(),
            Offset.zero,
            const Offset(1, 1),
            const [Color(0x42FFFFFF), Color(0x00FFFFFF)],
            const [0, .55],
          ),
      );
      canvas.drawPath(top, strokeP(al(const Color(0xFF5A3418), .35), 1));

      // where the knight is: square s, hopping towards s+1 by k
      var s = 0;
      var k = 0.0;
      for (var h = 0; h < 3; h++) {
        final e = sp(q, _at[h] - .1, _at[h]);
        if (e >= 1) {
          s = h + 1;
        } else {
          if (e > 0) k = e;
          break;
        }
      }
      if (s == 3) k = .5 * sp(q, .84, .9) + .5 * sp(q, .95, 1);
      final a = _path[s], b = _path[math.min(4, s + 1)], e = io(k);
      final lift = math.sin(math.pi * k) * (s == 3 ? 40 : 30);
      final x = lerp(a.dx, b.dx, e), y = lerp(a.dy, b.dy, e);
      final dir = b.dx >= a.dx ? -1.0 : 1.0;
      final bob = bad == null && k == 0 ? math.sin(t * 2.2) * 1.2 - 1.2 : 0.0;

      // the lit squares
      final arrived = [
        sp(q, .1, .2),
        for (final at in _at) sp(q, at - .02, at + .02),
      ];
      for (var i = 0; i < 4; i++) {
        final o = (bad != null ? .3 : .85) * arrived[i];
        group(canvas, o, () {
          final d = svgPath(_dia(_path[i], .84));
          canvas.drawPath(d, fillP(C.hl));
          canvas.drawPath(d, strokeP(al(kWhite, .7), 1.4));
        });
      }
      final g = _path[4];
      final done = sp(q, .96, 1);
      // the glow, the goal's fill and its marching dashes
      final glow = ell(g.dx, g.dy, 70, 44);
      canvas.drawOval(
        glow,
        Paint()
          ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
            al(C.accent, .55 * done),
            al(C.accent, 0),
          ]),
      );
      canvas.drawPath(svgPath(_dia(g, .9)), fillP(al(C.accent, .85 * done)));
      final dash = dashPath(svgPath(_dia(g, .74)), const [
        6,
        4,
      ], still || bad != null ? 0 : -t * 12);
      canvas.drawPath(
        dash,
        strokeP(
          al(bad != null && bad != 'offline' ? C.error : C.accent, 1 - done),
          2.6,
          join: StrokeJoin.round,
        ),
      );
      canvas.save();
      canvas.translate(60, 129);
      canvas.scale(1.18);
      _rook(canvas);
      canvas.restore();
      canvas.save();
      canvas.translate(240, 129);
      canvas.scale(1.18);
      _pawn(canvas);
      canvas.restore();
      // the knight's shadow
      final l = math.min(1.0, lift / 30);
      canvas.drawOval(
        ell(x, y, 15 - 6 * l, 6),
        fillP(al(kBlack, .22 - .1 * l)),
      );
      // the knight
      canvas.save();
      canvas.translate(x, y - lift + bob);
      canvas.rotate(-dir * 9 * math.sin(math.pi * k) * math.pi / 180);
      canvas.scale(1.18);
      if (bad != null && bad != 'offline' && f.err < 1) {
        final (r, ty) = _rear(f.err);
        // transform-box fill-box, origin 50% 100% (the box as the face's flip leaves it)
        final ox = dir * (_kBox.left + _kBox.right) / 2, oy = _kBox.bottom;
        canvas.translate(ox, oy);
        canvas.rotate(r * math.pi / 180);
        canvas.translate(0, ty);
        canvas.translate(-ox, -oy);
      }
      canvas.scale(dir, 1);
      _knight(canvas, C.primary);
      canvas.restore();
      // the sparks round the gold square
      group(canvas, done, () {
        canvas.save();
        canvas.translate(0, (1 - back(done)) * 10);
        for (final (i, (sx, sy)) in const [
          (-30.0, -30.0),
          (32.0, -24.0),
          (-24.0, 6.0),
          (30.0, 10.0),
        ].indexed) {
          canvas.save();
          canvas.translate(g.dx + sx, g.dy - 30 + sy);
          canvas.scale(i.isOdd ? .7 : 1);
          canvas.drawPath(
            svgPath('M0 -7L1.8 -1.8L7 0L1.8 1.8L0 7L-1.8 1.8L-7 0L-1.8 -1.8Z'),
            fillP(C.accent),
          );
          canvas.restore();
        }
        canvas.restore();
      });
      okTag1(canvas, f, 'Your move', 150, 24, done);
      errTag1(canvas, f, 150, 24, pop: popOf(f, errorMs));
    });
  }
}
