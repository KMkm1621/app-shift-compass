import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/design-2.js `design-room`: an empty corner of a room in three-quarter view, a window
/// on one wall. Each field places the next piece (a rug rolls out, the sofa in the brand colour drops
/// in, a plant and a side table, a print on the wall); sending, the floor lamp hovers as evening comes;
/// when you are in it lands, switches on and warm light pools across the room. An error lifts the last
/// piece back up and its spot shows a red outline. Offline: grey.
class DesignRoomHero extends AuVectorHero {
  const DesignRoomHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const double _s = 10.5, _ox = 150, _oy = 96, _si = .5;
  static final double _co = math.cos(math.pi / 6);

  /// `iso(x, y, z)`, rounded as `pt()` writes it.
  static Offset _iso(double x, double y, [double z = 0]) => Offset(
    double.parse((_ox + (x - y) * _co * _s).toStringAsFixed(2)),
    double.parse((_oy + (x + y) * _si * _s - z * _s).toStringAsFixed(2)),
  );

  static Path _poly(List<List<double>> ps) {
    final p = Path();
    for (final (i, v) in ps.indexed) {
      final o = _iso(v[0], v[1], v.length > 2 ? v[2] : 0);
      i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
    }
    return p..close();
  }

  static void _cube(
    Canvas canvas,
    double x,
    double y,
    double z,
    double w,
    double d,
    double h,
    List<Color> c,
  ) {
    canvas.drawPath(
      _poly([
        [x, y, z + h],
        [x + w, y, z + h],
        [x + w, y + d, z + h],
        [x, y + d, z + h],
      ]),
      fillP(c[0]),
    );
    canvas.drawPath(
      _poly([
        [x, y + d, z],
        [x + w, y + d, z],
        [x + w, y + d, z + h],
        [x, y + d, z + h],
      ]),
      fillP(c[1]),
    );
    canvas.drawPath(
      _poly([
        [x + w, y, z],
        [x + w, y + d, z],
        [x + w, y + d, z + h],
        [x + w, y, z + h],
      ]),
      fillP(c[2]),
    );
  }

  static List<Color> _shade(Color c) => [
    c,
    mx(c, 82, kBlack),
    mx(c, 66, kBlack),
  ];

  static Paint _lin(Path p, List<Color> c, Offset to) =>
      Paint()..shader = boxLinear(p.getBounds(), Offset.zero, to, c);

  static final _foot = [
    _poly([
      [2.2, 3.2],
      [8.6, 3.2],
      [8.6, 8.8],
      [2.2, 8.8],
    ]),
    _poly([
      [2.2, .6],
      [8.8, .6],
      [8.8, 3.8],
      [2.2, 3.8],
    ]),
    _poly([
      [.6, 5.6],
      [2.4, 5.6],
      [2.4, 9.8],
      [.6, 9.8],
    ]),
    _poly([
      [4.6, 0, 6.6],
      [7.8, 0, 6.6],
      [7.8, 0, 4.2],
      [4.6, 0, 4.2],
    ]),
  ];

  void _rug(Canvas canvas, AuHeroFrame f) {
    final P = f.colors.primary;
    canvas.drawPath(
      _poly([
        [2.2, 3.2],
        [8.6, 3.2],
        [8.6, 8.8],
        [2.2, 8.8],
      ]),
      fillP(mx(f.colors.accent, 30, const Color(0xFFEFE4D2))),
    );
    final st = mx(P, 50, const Color(0xFFC9B79C));
    canvas.drawPath(
      _poly([
        [2.7, 3.7],
        [8.1, 3.7],
        [8.1, 8.3],
        [2.7, 8.3],
      ]),
      strokeP(st, 1.6),
    );
    canvas.drawPath(
      dashPath(
        _poly([
          [3.4, 4.4],
          [7.4, 4.4],
          [7.4, 7.6],
          [3.4, 7.6],
        ]),
        const [3, 3],
      ),
      strokeP(st, 1),
    );
  }

  void _sofa(Canvas canvas, Color P) {
    final s = _shade(P), top = mx(P, 85, kWhite);
    _cube(canvas, 2.6, 1.2, 0, 5.8, 2.6, 1.3, s);
    _cube(canvas, 2.6, .6, 0, 5.8, .9, 3, s);
    _cube(canvas, 2.2, .6, 0, .7, 3.2, 2, s);
    _cube(canvas, 8.1, .6, 0, .7, 3.2, 2, s);
    _cube(canvas, 3, 1.5, 1.3, 2.4, 2, .45, [top, s[1], s[2]]);
    _cube(canvas, 5.6, 1.5, 1.3, 2.4, 2, .45, [top, s[1], s[2]]);
  }

  void _plant(Canvas canvas) {
    _cube(canvas, .6, 8.2, 0, 1.6, 1.6, 1.6, _shade(const Color(0xFFE8E2D8)));
    final a = _iso(1.4, 9, 1.6);
    canvas.save();
    canvas.translate(a.dx, a.dy);
    for (final (cx, cy, rx, ry, r, c) in const [
      (-8.0, -14.0, 6.0, 13.0, -24.0, 0xFF3F8A55),
      (7.0, -16.0, 6.0, 14.0, 20.0, 0xFF4F9E63),
      (0.0, -22.0, 5.5, 15.0, 0.0, 0xFF5CB072),
    ]) {
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(r * math.pi / 180);
      canvas.drawOval(ell(0, 0, rx, ry), fillP(Color(c)));
      canvas.restore();
    }
    canvas.drawLine(
      const Offset(0, -6),
      const Offset(0, -34),
      strokeP(const Color(0xFF2F6B40), 1.2),
    );
    canvas.restore();
    _cube(canvas, .8, 5.6, 0, 1.6, 1.6, 2.2, _shade(const Color(0xFFB58456)));
    final b = _iso(1.6, 6.4, 2.2);
    canvas.save();
    canvas.translate(b.dx, b.dy);
    canvas.drawRRect(rrect(-4, -9, 8, 9, 1.5), fillP(kWhite));
    canvas.drawOval(ell(0, -9, 4, 1.4), fillP(const Color(0xFFE6DFD2)));
    canvas.restore();
  }

  void _art(Canvas canvas, Color P) {
    final a = _iso(4.6, 0, 6.6),
        b = _iso(7.8, 0, 6.6),
        cc = _iso(7.8, 0, 4.2),
        d = _iso(4.6, 0, 4.2);
    Offset i(Offset p, Offset q2, double f) =>
        Offset(p.dx + (q2.dx - p.dx) * f, p.dy + (q2.dy - p.dy) * f);
    Offset r2(Offset o) => Offset(
      double.parse(o.dx.toStringAsFixed(2)),
      double.parse(o.dy.toStringAsFixed(2)),
    );
    final frame = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(cc.dx, cc.dy)
      ..lineTo(d.dx, d.dy)
      ..close();
    canvas.drawPath(frame, fillP(const Color(0xFFF7F3EA)));
    canvas.drawPath(frame, strokeP(const Color(0xFF3A3028), 2));
    final pts = [
      i(a, d, .7),
      i(i(a, b, .4), i(d, cc, .4), .45),
      i(i(a, b, .65), i(d, cc, .65), .62),
      i(b, cc, .52),
      i(b, cc, .85),
      i(a, d, .85),
    ].map(r2).toList();
    final hill = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (final p in pts.skip(1)) {
      hill.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(hill..close(), fillP(mx(P, 70, const Color(0xFFC9A27A))));
    final sun = i(i(a, b, .72), i(d, cc, .72), .32);
    canvas.drawCircle(
      Offset(
        double.parse(sun.dx.toStringAsFixed(1)),
        double.parse(sun.dy.toStringAsFixed(1)),
      ),
      3.4,
      fillP(const Color(0xFFF2B84B)),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final hurt = bad != null && bad != 'offline';
    var n = steps(q);
    var miss = -1;
    if (hurt) {
      final m = n.floor();
      miss = m - 1;
      n = math.max(0, m - 1).toDouble();
    }
    final eve = bad != null ? 0.0 : eo(sp(q, .86, .9));
    final land = bad != null ? 0.0 : io(sp(q, .92, .965));
    final on = bad != null ? 0.0 : sp(q, .965, 1);
    final show = bad != null ? 0.0 : math.max(eve, land);
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .97)])
          : null,
      () {
        canvas.save();
        if (hurt && f.err < 1) {
          canvas.translate(
            kf(
              kEase.transform(f.err),
              const [0, -5, 4, 0],
              const [0, .25, .55, 1],
            ),
            0,
          );
        }
        canvas.drawOval(
          ell(150, _oy + 10 * _s + 6, 70, 7),
          fillP(al(kBlack, .16)),
        );
        final lw = _poly([
          [0, 0, 0],
          [0, 10, 0],
          [0, 10, 8],
          [0, 0, 8],
        ]);
        final rw = _poly([
          [0, 0, 0],
          [10, 0, 0],
          [10, 0, 8],
          [0, 0, 8],
        ]);
        final fl = _poly([
          [0, 0, 0],
          [10, 0, 0],
          [10, 10, 0],
          [0, 10, 0],
        ]);
        canvas.drawPath(
          lw,
          _lin(lw, [
            mx(P, 6, const Color(0xFFEFE7DC)),
            mx(P, 6, const Color(0xFFE3D9CB)),
          ], const Offset(1, 0)),
        );
        canvas.drawPath(
          rw,
          _lin(rw, [
            mx(P, 6, const Color(0xFFF7F1E8)),
            mx(P, 6, const Color(0xFFECE4D8)),
          ], const Offset(1, 0)),
        );
        canvas.drawPath(
          fl,
          _lin(fl, const [
            Color(0xFFD9B88F),
            Color(0xFFC49C6E),
          ], const Offset(0, 1)),
        );
        final c0 = _iso(0, 10), c1 = _iso(0, 0), c2 = _iso(10, 0);
        canvas.drawPath(
          Path()
            ..moveTo(c0.dx, c0.dy)
            ..lineTo(c1.dx, c1.dy)
            ..lineTo(c2.dx, c2.dy),
          strokeP(al(kBlack, .1), 1.2),
        );
        for (final k in const [2.0, 4.0, 6.0, 8.0]) {
          canvas.drawLine(_iso(k, 0), _iso(k, 10), strokeP(al(kBlack, .05), 1));
        }
        canvas.drawPath(
          _poly([
            [0, 10, 0],
            [10, 10, 0],
            [10, 10, -.6],
            [0, 10, -.6],
          ]),
          fillP(const Color(0xFFA9824F)),
        );
        canvas.drawPath(
          _poly([
            [10, 0, 0],
            [10, 10, 0],
            [10, 10, -.6],
            [10, 0, -.6],
          ]),
          fillP(const Color(0xFF946F40)),
        );
        // the window
        final win = _poly([
          [0, 3.6, 2.8],
          [0, 7.4, 2.8],
          [0, 7.4, 6.6],
          [0, 3.6, 6.6],
        ]);
        canvas.drawPath(
          win,
          _lin(win, const [
            Color(0xFF9CC8EE),
            Color(0xFFE7F1FA),
          ], const Offset(0, 1)),
        );
        if (eve > 0) {
          canvas.drawPath(
            win,
            _lin(win, [
              al(const Color(0xFF3B3A6A), eve),
              al(const Color(0xFFF0A37A), eve),
            ], const Offset(0, 1)),
          );
        }
        final m1 = _iso(0, 5.5, 2.8),
            m2 = _iso(0, 5.5, 6.6),
            m3 = _iso(0, 3.6, 4.7),
            m4 = _iso(0, 7.4, 4.7);
        canvas.drawPath(
          Path()
            ..moveTo(m1.dx, m1.dy)
            ..lineTo(m2.dx, m2.dy)
            ..moveTo(m3.dx, m3.dy)
            ..lineTo(m4.dx, m4.dy),
          strokeP(kWhite, 2.4),
        );
        canvas.drawPath(win, strokeP(kWhite, 3));
        canvas.drawPath(
          _poly([
            [0, 3.4, 2.8],
            [.5, 3.4, 2.8],
            [.5, 7.6, 2.8],
            [0, 7.6, 2.8],
          ]),
          fillP(kWhite),
        );
        // evening dims the room
        group(canvas, .28 * eve * (1 - .55 * on), () {
          final d = fillP(const Color(0xFF1E1A30));
          canvas.drawPath(lw, d);
          canvas.drawPath(rw, d);
          canvas.drawPath(fl, d);
        });
        if (miss >= 0) {
          canvas.drawPath(
            dashPath(_foot[miss], const [4, 3]),
            strokeP(C.error, 2),
          );
        }
        // the pieces: the rug rolls out from the back corner; the others drop in
        for (final k in const [0, 3, 2, 1]) {
          final fr = clamp01(n - k);
          if (k == 0) {
            final o = math.min(1.0, fr * 3);
            if (o <= 0) continue;
            final s = .2 + .8 * eo(fr), a = _iso(2.2, 3.2);
            canvas.save();
            canvas.translate(a.dx, a.dy);
            canvas.scale(double.parse(s.toStringAsFixed(3)));
            canvas.translate(-a.dx, -a.dy);
            group(canvas, o, () => _rug(canvas, f));
            canvas.restore();
          } else {
            final drop = (1 - back(fr)) * 46 + (k == miss ? -26 : 0);
            final o = k == miss ? .45 : math.min(1.0, fr * 3);
            if (o <= 0) continue;
            canvas.save();
            canvas.translate(0, double.parse((-drop).toStringAsFixed(2)));
            group(canvas, o, () {
              if (k == 3) _art(canvas, P);
              if (k == 2) _plant(canvas);
              if (k == 1) _sofa(canvas, P);
            });
            canvas.restore();
          }
        }
        // the lamp's light pool, then the lamp
        final la = _iso(8.4, 6.6);
        if (on > 0) {
          final pool = ell(la.dx - 30, la.dy - 8, 90, 44);
          canvas.drawOval(
            pool,
            Paint()
              ..shader = boxRadial(pool, const Offset(.5, .3), .7, [
                al(const Color(0xFFFFD98A), .75 * on),
                al(const Color(0xFFFFD98A), 0),
              ]),
          );
        }
        if (show > 0) {
          canvas.save();
          canvas.translate(
            0,
            double.parse(
              (-30 * (1 - land) * show +
                      (still ? 0 : math.sin(t * 2.4) * 1.5 * (1 - land) * eve))
                  .toStringAsFixed(2),
            ),
          );
          group(canvas, show, () {
            canvas.translate(la.dx, la.dy);
            canvas.drawOval(ell(0, 0, 9, 4.5), fillP(al(kBlack, .2)));
            canvas.drawOval(ell(0, -2, 8, 3.4), fillP(const Color(0xFF3A3530)));
            canvas.drawRect(
              const Rect.fromLTWH(-1.2, -60, 2.4, 58),
              fillP(const Color(0xFF3A3530)),
            );
            canvas.drawPath(
              svgPath('M-13-58L-8-78H8L13-58Z'),
              fillP(const Color(0xFFF2E6CF)),
            );
            canvas.drawPath(
              svgPath('M2-78H8L13-58H4Z'),
              fillP(al(kBlack, .08)),
            );
            if (on > 0) {
              canvas.drawOval(
                ell(0, -58, 13, 3.2),
                fillP(al(const Color(0xFFFFE3A0), on)),
              );
              canvas.drawPath(
                svgPath('M-13-58L-40 0H40L13-58Z'),
                fillP(al(const Color(0xFFFFE3A0), .18 * on)),
              );
            }
          });
          canvas.restore();
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Feels like home', on, 16);
    errTag2(
      canvas,
      f,
      kErr2,
      16,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
