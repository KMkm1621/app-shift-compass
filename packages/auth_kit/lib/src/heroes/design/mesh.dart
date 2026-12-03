import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/design-2.js `design-mesh`: a model on a turntable in a 3D viewport. Each field is a
/// modelling step (a box, its faces subdivided, pulled halfway to round, then a sphere); sending, the
/// move gizmo appears; when you are in it renders glossy in the brand colour with a highlight and a soft
/// shadow. An error collapses it a step back to a hard box with red edges. Offline: grey.
class DesignMeshHero extends AuVectorHero {
  const DesignMeshHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _n = 4;
  static const double _r = 64, _cx = 150, _cy = 100;

  /// A cube-sphere: six faces of an N × N grid (corners, and whether each side is on the cube's edge).
  static final List<(List<List<double>>, bool)> _faces = () {
    const axes = [
      [
        [1, 0, 0],
        [0, 1, 0],
        [0, 0, 1],
      ],
      [
        [-1, 0, 0],
        [0, 1, 0],
        [0, 0, -1],
      ],
      [
        [0, 0, 1],
        [0, 1, 0],
        [-1, 0, 0],
      ],
      [
        [0, 0, -1],
        [0, 1, 0],
        [1, 0, 0],
      ],
      [
        [1, 0, 0],
        [0, 0, 1],
        [0, -1, 0],
      ],
      [
        [1, 0, 0],
        [0, 0, -1],
        [0, 1, 0],
      ],
    ];
    final out = <(List<List<double>>, bool)>[];
    for (final ax in axes) {
      final a = ax[0], b = ax[1], n = ax[2];
      for (var i = 0; i < _n; i++) {
        for (var j = 0; j < _n; j++) {
          List<double> v(int s, int t2) => [
            for (var k = 0; k < 3; k++)
              n[k] + a[k] * (2 * s / _n - 1) + b[k] * (2 * t2 / _n - 1),
          ];
          out.add((
            [v(i, j), v(i + 1, j), v(i + 1, j + 1), v(i, j + 1)],
            i == 0 || j == 0 || i == _n - 1 || j == _n - 1,
          ));
        }
      }
    }
    return out;
  }();

  static final List<double> _light = () {
    const v = [-.55, .7, -.5];
    final m = math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    return [for (final x in v) x / m];
  }();

  static double _hyp(List<double> v) =>
      math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final red = bad != null && bad != 'offline';
    var e = steps(q);
    if (red) e = math.min(1, e.floor()).toDouble();
    final appear = sp(q, 0, .1), sub = sp(e, 0, 1);
    final round = io(sp(e, 1, 2)) * .5 + io(sp(e, 2, 3)) * .5,
        matte = sp(e, 3, 4);
    final rend = bad != null ? 0.0 : io(sp(q, .93, .99));
    final yaw = .6 + e * .35 + (still ? 0 : t * .25) + rend * .6, pitch = .42;
    final cy = math.cos(yaw),
        sy = math.sin(yaw),
        cp = math.cos(pitch),
        spp = math.sin(pitch);
    List<double> tf(List<double> v) {
      final m = _hyp(v);
      final s = .62 * (.5 + .5 * eo(appear));
      var x = (v[0] * (1 - round) + v[0] / m * round * 1.18) * s;
      var y = (v[1] * (1 - round) + v[1] / m * round * 1.18) * s;
      var z = (v[2] * (1 - round) + v[2] / m * round * 1.18) * s;
      final x2 = x * cy - z * sy, z2 = x * sy + z * cy;
      x = x2;
      z = z2;
      final y2 = y * cp - z * spp, z3 = y * spp + z * cp;
      return [x, y2, z3];
    }

    final glow = ell(_cx, _cy, 140, 100);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(P, .25 * rend),
          al(P, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .9)])
          : null,
      () {
        canvas.save();
        if (red && f.err < 1) {
          canvas.translate(
            kf(
              kEase.transform(f.err),
              const [0, -6, 5, 0],
              const [0, .25, .55, 1],
            ),
            0,
          );
        }
        final floor = ell(_cx, 182, 134, 40);
        canvas.drawOval(
          floor,
          Paint()
            ..shader = boxRadial(floor, const Offset(.5, .5), .5, [
              al(C.ink, .09),
              al(C.ink, 0),
            ]),
        );
        canvas.save();
        canvas.clipPath(Path()..addOval(floor));
        final gp = strokeP(al(C.ink, .14), 1);
        for (var i = 0; i < 15; i++) {
          final x = (i - 7) * 22.0;
          canvas.drawLine(
            Offset(_cx + x * .6, 142),
            Offset(_cx + x * 1.8, 222),
            gp,
          );
        }
        for (var i = 0; i < 6; i++) {
          final y = 150 + i * i * 2.6 + i * 4;
          canvas.drawLine(Offset(0, y), Offset(300, y), gp);
        }
        canvas.restore();
        canvas.drawLine(
          const Offset(_cx - 120, 182),
          const Offset(_cx + 120, 182),
          strokeP(al(const Color(0xFFE5484D), .35), 1.2),
        );
        canvas.drawLine(
          const Offset(_cx, 150),
          const Offset(_cx, 222),
          strokeP(al(const Color(0xFF4ADE80), .3), 1.2),
        );
        canvas.drawOval(
          ell(_cx, 176, 30 + 22 * appear, 10),
          fillP(al(kBlack, .12 + .3 * rend)),
        );
        // the faces, far first (a stable sort, as the JS's)
        final list = <(int, List<List<double>>, List<double>, double)>[];
        for (var i = 0; i < _faces.length; i++) {
          final v = [for (final c in _faces[i].$1) tf(c)];
          final ctr = [
            for (var k = 0; k < 3; k++)
              (v[0][k] + v[1][k] + v[2][k] + v[3][k]) / 4,
          ];
          final a = [for (var k = 0; k < 3; k++) v[1][k] - v[0][k]];
          final b = [for (var k = 0; k < 3; k++) v[3][k] - v[0][k]];
          var n = [
            a[1] * b[2] - a[2] * b[1],
            a[2] * b[0] - a[0] * b[2],
            a[0] * b[1] - a[1] * b[0],
          ];
          final nm = _hyp(n) == 0 ? 1.0 : _hyp(n);
          n = [for (final x in n) x / nm];
          if (n[0] * ctr[0] + n[1] * ctr[1] + n[2] * ctr[2] < 0) {
            n = [for (final x in n) -x];
          }
          list.add((i, v, n, ctr[2]));
        }
        final order = [for (var k = 0; k < list.length; k++) k]
          ..sort((m, o) {
            final d = list[o].$4.compareTo(list[m].$4);
            return d != 0 ? d : m.compareTo(o);
          });
        final solid = rend;
        for (final k in order) {
          final (i, v, n, _) = list[k];
          final front = n[2] < 0;
          if (!front && solid > .9) continue;
          final path = Path();
          for (final (j, p) in v.indexed) {
            final x = double.parse((_cx + p[0] * _r).toStringAsFixed(2));
            final y = double.parse((_cy - p[1] * _r).toStringAsFixed(2));
            j == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
          }
          path.close();
          final li = clamp01(
            .2 +
                .85 *
                    math.max(
                      0,
                      n[0] * _light[0] + n[1] * _light[1] + n[2] * _light[2],
                    ),
          );
          final Color fill = solid <= .02 && matte > 0
              ? mx(kWhite, (30 + 60 * li).roundToDouble(), kBlack)
              : solid > .02
              ? (li > .62
                    ? mx(P, (100 - (li - .62) * 120).roundToDouble(), kWhite)
                    : mx(P, (35 + li * 105).roundToDouble(), kBlack))
              : kWhite;
          final fo = double.parse(
            ((front ? 1 : 0) *
                    (.05 + .08 * sub + .3 * matte * (1 - solid) + .87 * solid))
                .toStringAsFixed(3),
          );
          if (fo > 0) canvas.drawPath(path, fillP(al(fill, fo)));
          final edgeK = _faces[i].$2 || sub > .5;
          final so =
              (front ? .95 : .2) *
              appear *
              (edgeK ? 1 : sub) *
              (1 - .9 * solid);
          if (so > 0) {
            canvas.drawPath(
              path,
              strokeP(
                al(red ? C.error : P, so),
                front ? 1.2 : .8,
                join: StrokeJoin.round,
              ),
            );
          }
        }
        // the highlight when it renders
        final ho = .9 * rend * round;
        if (ho > 0) {
          canvas.save();
          canvas.translate(_cx - 20, _cy - 22);
          canvas.rotate(-30 * math.pi / 180);
          final h = ell(0, 0, 16, 10);
          canvas.drawOval(
            h,
            Paint()
              ..shader = boxRadial(h, const Offset(.5, .5), .5, [
                al(kWhite, .85 * ho),
                al(kWhite, 0),
              ]),
          );
          canvas.restore();
        }
        // the move gizmo while sending
        final go = bad != null
            ? 0.0
            : eo(sp(q, .86, .9)) * (1 - sp(q, .93, .97));
        group(canvas, go, () {
          canvas.drawLine(
            const Offset(_cx, _cy),
            const Offset(_cx + 34, _cy + 14),
            roundP(const Color(0xFFFF5A5F), 2.6),
          );
          canvas.drawLine(
            const Offset(_cx, _cy),
            const Offset(_cx, _cy - 40),
            roundP(const Color(0xFF4ADE80), 2.6),
          );
          canvas.drawLine(
            const Offset(_cx, _cy),
            const Offset(_cx - 32, _cy + 16),
            roundP(const Color(0xFF60A5FA), 2.6),
          );
          canvas.drawPath(
            svgPath('M${_cx + 34} ${_cy + 14}l-8 1 4-6Z'),
            fillP(const Color(0xFFFF5A5F)),
          );
          canvas.drawPath(
            svgPath('M$_cx ${_cy - 44}l-4 6h8Z'),
            fillP(const Color(0xFF4ADE80)),
          );
          canvas.drawPath(
            svgPath('M${_cx - 32} ${_cy + 16}l7-.5-3 6Z'),
            fillP(const Color(0xFF60A5FA)),
          );
          canvas.drawCircle(const Offset(_cx, _cy), 3.4, fillP(kWhite));
        });
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Rendered', bad != null ? 0 : sp(q, .97, 1), 14);
    errTag2(
      canvas,
      f,
      kErr2,
      14,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
