import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/design-2.js `design-prompt`: a square canvas that starts as pure noise. Each field is
/// a pass of the generator (colour blots, shapes, a lighthouse under a big moon, fine detail); sending,
/// the last pass runs along the bar; when you are in the picture comes up sharp, the beam sweeps once and
/// a sparkle lands in the corner. An error dissolves it back into noise with a red edge. Offline: grey.
class DesignPromptHero extends AuVectorHero {
  const DesignPromptHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const double _x = 70, _y = 18, _s = 160;
  static const _g = 16;
  static const double _cs = _s / _g;

  /// The noise cells' colour index and the stars (one generator, `rnd(11)`, in the markup's order).
  static final (List<int>, List<(double, double, double)>) _seeded = () {
    final r = rnd(11);
    final cells = <int>[];
    for (var i = 0; i < _g * _g; i++) {
      cells.add((r() * 8).floor());
      r(); // the cell's own opacity attribute (overridden by its style)
    }
    final stars = <(double, double, double)>[
      for (var i = 0; i < 16; i++)
        (
          double.parse((_x + 8 + r() * (_s - 16)).toStringAsFixed(1)),
          double.parse((_y + 6 + r() * 60).toStringAsFixed(1)),
          double.parse((.6 + r() * .9).toStringAsFixed(2)),
        ),
    ];
    return (cells, stars);
  }();

  void _img(Canvas canvas, Color P, double sw) {
    const sky = Rect.fromLTWH(_x, _y, _s, _s);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = boxLinear(
          sky,
          Offset.zero,
          const Offset(0, 1),
          [
            const Color(0xFF1A1240),
            mx(P, 55, const Color(0xFF5A3A9A)),
            const Color(0xFFF3A5C8),
          ],
          const [0, .6, 1],
        ),
    );
    for (final (x, y, r) in _seeded.$2) {
      canvas.drawCircle(Offset(x, y), r, fillP(kWhite));
    }
    final halo = ell(_x + 104, _y + 52, 46, 46);
    canvas.drawOval(
      halo,
      Paint()
        ..shader = boxRadial(halo, const Offset(.5, .5), .5, [
          al(const Color(0xFFFFF3C8), .6),
          al(const Color(0xFFFFF3C8), 0),
        ]),
    );
    final moon = ell(_x + 104, _y + 52, 26, 26);
    canvas.drawOval(
      moon,
      Paint()
        ..shader = boxRadial(
          moon,
          const Offset(.5, .5),
          .5,
          const [Color(0xFFFFFDF0), Color(0xFFFFF1C8), Color(0xFFFFD9A0)],
          const [0, .7, 1],
        ),
    );
    canvas.drawCircle(
      const Offset(_x + 96, _y + 46),
      4,
      fillP(al(const Color(0xFFF1E2B8), .7)),
    );
    canvas.drawCircle(
      const Offset(_x + 112, _y + 60),
      6,
      fillP(al(const Color(0xFFF1E2B8), .55)),
    );
    const sea = Rect.fromLTWH(_x, _y + 104, _s, _s - 104);
    canvas.drawRect(
      sea,
      Paint()
        ..shader = boxLinear(sea, Offset.zero, const Offset(0, 1), [
          mx(P, 30, const Color(0xFF2A3D7A)),
          const Color(0xFF0F1638),
        ]),
    );
    group(canvas, .7, () {
      canvas.drawPath(
        svgPath(
          'M${_x + 80} ${_y + 108}H${_x + 128}M${_x + 88} ${_y + 118}H${_x + 122}M${_x + 94} ${_y + 128}H${_x + 116}',
        ),
        roundP(const Color(0xFFFFF3C8), 2.4),
      );
    });
    canvas.drawPath(
      svgPath(
        'M$_x ${_y + 132}Q${_x + 30} ${_y + 112} ${_x + 62} ${_y + 126}L${_x + 70} ${_y + _s}H${_x}Z',
      ),
      fillP(const Color(0xFF141028)),
    );
    canvas.save();
    canvas.translate(_x + 40, _y + 118);
    canvas.drawPath(
      svgPath('M-7 0L-5-48H5L7 0Z'),
      fillP(const Color(0xFFF4EFE6)),
    );
    canvas.drawPath(
      svgPath('M-6.4-14H6.4L6.6-8H-6.6ZM-5.6-34H5.6L5.8-28H-5.8Z'),
      fillP(P),
    );
    canvas.drawPath(svgPath('M1-48H5L7 0H2Z'), fillP(al(kBlack, .15)));
    canvas.drawRRect(rrect(-7, -58, 14, 10, 2), fillP(const Color(0xFF20203A)));
    canvas.drawRect(
      const Rect.fromLTWH(-5, -56, 10, 6),
      fillP(const Color(0xFFFFE7A0)),
    );
    canvas.drawPath(svgPath('M-9-58L0-66L9-58Z'), fillP(P));
    canvas.restore();
    // the beam sweeps once when you are in
    canvas.save();
    canvas.translate(_x + 40, _y + 65);
    canvas.rotate(
      double.parse((-26 + 26 * eo(sw)).toStringAsFixed(2)) * math.pi / 180,
    );
    canvas.translate(-_x - 40, -_y - 65);
    final beam = svgPath(
      'M${_x + 40} ${_y + 65}L${_x + _s + 10} ${_y + 40}V${_y + 80}Z',
    );
    final bo = .25 + .45 * sw;
    canvas.drawPath(
      beam,
      Paint()
        ..shader = boxLinear(
          beam.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          [
            al(const Color(0xFFFFF3C8), .8 * bo),
            al(const Color(0xFFFFF3C8), 0),
          ],
        ),
    );
    canvas.restore();
  }

  /// The img group's box (the beam at rest included), for its filter region.
  static final Rect _imgBox = () {
    const b = Rect.fromLTWH(_x, _y, _s, _s);
    return b.expandToInclude(
      const Rect.fromLTRB(_x + 40, _y + 40, _x + _s + 10, _y + 80),
    );
  }();

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final red = bad != null && bad != 'offline';
    var e = steps(q);
    if (red) e = .4;
    final done = bad != null ? 0.0 : sp(q, .955, 1);
    final sh = math.max(0.0, 1 - e / 4.4 - done);
    final blur = double.parse((10 * math.pow(sh, 1.3)).toStringAsFixed(2));
    final lvl = 1 - e / 4.3 - .2 * done;
    final tw = still ? 0.0 : t * 7;
    final sw = bad != null ? 0.0 : sp(q, .95, 1);
    final pal = [
      P,
      const Color(0xFFFFD27A),
      const Color(0xFF5B3FA8),
      const Color(0xFF1E2A5A),
      const Color(0xFFF08AC0),
      const Color(0xFF7FD3E8),
      const Color(0xFF2B1748),
      kWhite,
    ];
    final glow = ell(150, 98, 140, 110);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(P, .45 * done),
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
        canvas.drawOval(ell(150, 198, 78, 8), fillP(al(kBlack, .35)));
        canvas.drawRRect(
          rrect(_x - 6, _y - 6, _s + 12, _s + 12, 14),
          fillP(mx(P, 14, const Color(0xFF1B1530))),
        );
        // the picture, blurred inside its filter region, then clipped to the canvas (a mask layer)
        canvas.saveLayer(null, Paint());
        final b = _imgBox;
        final region = Rect.fromLTWH(
          b.left - b.width * .1,
          b.top - b.height * .1,
          b.width * 1.2,
          b.height * 1.2,
        );
        if (blur > 0) {
          canvas.saveLayer(
            region,
            Paint()
              ..imageFilter = ui.ImageFilter.blur(
                sigmaX: blur,
                sigmaY: blur,
                tileMode: TileMode.decal,
              ),
          );
          canvas.clipRect(region);
          _img(canvas, P, sw);
          canvas.restore();
        } else {
          _img(canvas, P, sw);
        }
        // the noise thins pass by pass: each cell has its own threshold, so it clears in grains
        group(canvas, clamp01(lvl + .15), () {
          final cells = _seeded.$1;
          for (var i = 0; i < _g * _g; i++) {
            final th = ((i * 9301 + 49297) % 233280) / 233280;
            if (th >= lvl) continue;
            final o =
                .35 +
                .5 * math.sin(th * 40 + (e < 4 && q < .86 ? tw : 0)).abs();
            canvas.drawRect(
              Rect.fromLTWH(
                _x + (i % _g) * _cs,
                _y + (i ~/ _g) * _cs,
                _cs + .3,
                _cs + .3,
              ),
              fillP(al(pal[cells[i]], o)),
            );
          }
        });
        canvas.saveLayer(null, Paint()..blendMode = BlendMode.dstIn);
        canvas.drawRRect(rrect(_x, _y, _s, _s, 10), fillP(kWhite));
        canvas.restore();
        canvas.restore();
        canvas.drawRRect(
          rrect(_x - 6, _y - 6, _s + 12, _s + 12, 14),
          strokeP(
            al(
              red
                  ? C.error
                  : done > 0
                  ? P
                  : kWhite,
              red ? 1 : .14 + .86 * done,
            ),
            red || done > 0 ? 2 : 1.2,
          ),
        );
        canvas.drawRRect(
          rrect(_x + 10, _y + _s + 14, _s - 20, 4, 2),
          fillP(al(kWhite, .14)),
        );
        final bw = double.parse(
          ((_s - 20) *
                  math.min(
                    1,
                    e / 4 * .8 +
                        .2 * eo(sp(q, .86, .95)) * (bad != null ? 0 : 1),
                  ))
              .toStringAsFixed(1),
        );
        if (bw > 0) {
          canvas.drawRRect(
            rrect(_x + 10, _y + _s + 14, bw, 4, 2),
            fillP(al(P, 1 - done)),
          );
        }
        if (done > 0) {
          canvas.save();
          canvas.translate(_x + _s - 2, _y + 2);
          canvas.rotate(
            double.parse((90 * (1 - done)).toStringAsFixed(1)) * math.pi / 180,
          );
          canvas.scale(double.parse((.3 + .7 * back(done)).toStringAsFixed(3)));
          group(canvas, math.min(1, done * 3), () {
            final s = svgPath(
              'M0-14C1.5-4 4-1.5 14 0C4 1.5 1.5 4 0 14C-1.5 4-4 1.5-14 0C-4-1.5-1.5-4 0-14Z',
            );
            canvas.drawPath(s, fillP(kWhite));
            canvas.drawPath(s, fillP(al(P, .35)));
          });
          canvas.restore();
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Dreamt up', done, 8);
    errTag2(
      canvas,
      f,
      kErr2,
      8,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
