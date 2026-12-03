import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/photo-2.js `photo-straighten`: a sea photo under the crop tool, horizon crooked, dark
/// and cold, the angle dial beneath. Each field turns the dial a notch: the horizon levels, the exposure
/// lifts and the colour warms; sending, the crop corners pull in; when you are in the crop applies, the
/// grid goes and the photo stands level and bright. An error swings it crooked again, the marker red.
class PhotoStraightenHero extends AuVectorHero {
  const PhotoStraightenHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const double _x = 54, _y = 20, _w = 192, _hh = 126, _a0 = -9;

  void _photo(Canvas canvas, Color P) {
    const sky = Rect.fromLTWH(_x - 60, _y - 60, _w + 120, _hh / 2 + 66);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = boxLinear(
          sky,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF6AA4D8), Color(0xFFF2B38A), Color(0xFFFFD9A0)],
          const [0, .55, 1],
        ),
    );
    final sun = ell(_x + _w * .66, _y + _hh * .48, 30, 30);
    canvas.drawOval(
      sun,
      Paint()
        ..shader = boxRadial(
          sun,
          const Offset(.5, .5),
          .5,
          const [Color(0xFFFFFBE9), Color(0xFFFFE3A0), Color(0x00FFB870)],
          const [0, .6, 1],
        ),
    );
    canvas.drawCircle(
      const Offset(_x + _w * .66, _y + _hh * .48),
      13,
      fillP(const Color(0xFFFFFBE9)),
    );
    final sea = const Rect.fromLTWH(_x - 60, _y + _hh * .56, _w + 120, _hh);
    canvas.drawRect(
      sea,
      Paint()
        ..shader = boxLinear(sea, Offset.zero, const Offset(0, 1), const [
          Color(0xFF2A6F98),
          Color(0xFF12405E),
        ]),
    );
    canvas.drawLine(
      const Offset(_x + _w * .5, _y + _hh * .58),
      const Offset(_x + _w * .82, _y + _hh * .58),
      strokeP(al(const Color(0xFFFFE3A0), .8), 3),
    );
    final g2 = strokeP(al(const Color(0xFFFFE3A0), .55), 2);
    canvas.drawLine(
      const Offset(_x + _w * .55, _y + _hh * .66),
      const Offset(_x + _w * .78, _y + _hh * .66),
      g2,
    );
    canvas.drawLine(
      const Offset(_x + _w * .6, _y + _hh * .74),
      const Offset(_x + _w * .72, _y + _hh * .74),
      g2,
    );
    canvas.drawLine(
      const Offset(_x - 60, _y + _hh * .56),
      const Offset(_x + _w + 60, _y + _hh * .56),
      strokeP(al(kWhite, .5), 1),
    );
    canvas.save();
    canvas.translate(_x + _w * .3, _y + _hh * .56);
    canvas.drawPath(
      svgPath('M-14 0H14L10 6H-10Z'),
      fillP(const Color(0xFF20252E)),
    );
    canvas.drawPath(svgPath('M0 0V-26L13-3Z'), fillP(kWhite));
    canvas.drawPath(svgPath('M-1 0V-22L-10-3Z'), fillP(mx(P, 80, kWhite)));
    canvas.restore();
    canvas.drawPath(
      Path()
        ..moveTo(_x - 60, _y + _hh * .9)
        ..quadraticBezierTo(
          _x + _w * .3,
          _y + _hh * .78,
          _x + _w + 60,
          _y + _hh * .92,
        )
        ..lineTo(_x + _w + 60, _y + _hh + 60)
        ..lineTo(_x - 60, _y + _hh + 60)
        ..close(),
      fillP(const Color(0xFFE8CF9E)),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, bad = f.state;
    final red = bad != null && bad != 'offline';
    var n = steps(q) / 4;
    if (red) n = math.max(0, n - .5);
    final done = bad != null ? 0.0 : sp(q, .955, 1);
    var ang = _a0 * (1 - n) * (1 - done);
    if (red) ang = _a0 * .8;
    final sc = 1 + ang.abs() * .036;
    final lit = math.min(1.0, n + done);
    final pull = bad != null ? 0.0 : eo(sp(q, .86, .9)) * (1 - done);
    final glow = ell(150, 86, 140, 90);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(P, .35 * done),
          al(P, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .9)])
          : null,
      () {
        canvas.drawRRect(
          rrect(_x + 3, _y + 8, _w, _hh, 2),
          fillP(al(kBlack, .35)),
        );
        // the photo and its grade (the whole clipped group shakes on an error)
        canvas.save();
        if (red && f.err < 1) {
          canvas.translate(
            kf(
              kEase.transform(f.err),
              const [0, -5, 4, 0],
              const [0, .25, .55, 1],
            ),
            0,
          );
        }
        const r = Rect.fromLTWH(_x, _y, _w, _hh);
        canvas.clipRect(r);
        canvas.save();
        // one pivot, at the photo's centre (the HTML's double pivot is fixed there too)
        canvas.translate(_x + _w / 2, _y + _hh / 2);
        canvas.rotate(double.parse(ang.toStringAsFixed(2)) * math.pi / 180);
        canvas.scale(double.parse(sc.toStringAsFixed(4)));
        canvas.translate(-_x - _w / 2, -_y - _hh / 2);
        _photo(canvas, P);
        canvas.restore();
        canvas.drawRect(r, fillP(al(const Color(0xFF0D1622), .5 * (1 - lit))));
        canvas.drawRect(
          r,
          fillP(al(const Color(0xFF3A6FB0), .35 * (1 - lit)))
            ..blendMode = BlendMode.color,
        );
        final vo = .45 * (1 - .6 * lit);
        canvas.drawRect(
          r,
          Paint()
            ..shader = boxLinear(
              r,
              Offset.zero,
              const Offset(1, 0),
              [
                al(kBlack, .7 * vo),
                al(kBlack, 0),
                al(kBlack, 0),
                al(kBlack, .7 * vo),
              ],
              const [0, .2, .8, 1],
            ),
        );
        canvas.restore();
        // the grid, the frame and the crop corners
        final go = (1 - done) * (.6 + .4 * pull);
        canvas.drawPath(
          svgPath(
            'M${_x + _w / 3} ${_y}V${_y + _hh}M${_x + 2 * _w / 3} ${_y}V${_y + _hh}M$_x ${_y + _hh / 3}H${_x + _w}M$_x ${_y + 2 * _hh / 3}H${_x + _w}',
          ),
          strokeP(al(kWhite, .55 * go), .9),
        );
        canvas.drawRect(
          const Rect.fromLTWH(_x, _y, _w, _hh),
          strokeP(al(kWhite, .8 * (1 - done)), 1.2),
        );
        final co = 1 - done;
        if (co > 0) {
          for (final pass in [0, 1]) {
            for (final (i, (a, b, dx, dy)) in const [
              (0, 0, 1, 1),
              (1, 0, -1, 1),
              (0, 1, 1, -1),
              (1, 1, -1, -1),
            ].indexed) {
              final mdx = i.isOdd ? -1 : 1, mdy = i > 1 ? -1 : 1;
              canvas.save();
              canvas.translate(
                double.parse((mdx * 6 * pull).toStringAsFixed(2)),
                double.parse((mdy * 4 * pull).toStringAsFixed(2)) +
                    (pass == 0 ? 1 : 0),
              );
              final p = svgPath(
                'M${_x + a * _w} ${_y + b * _hh + dy * 16}V${_y + b * _hh}H${_x + a * _w + dx * 16}',
              );
              final paint = strokeP(
                pass == 0 ? al(kBlack, .45 * co) : al(kWhite, co),
                4,
                cap: StrokeCap.square,
              );
              if (pass == 0) paint.maskFilter = blurF(1.5);
              canvas.drawPath(p, paint);
              canvas.restore();
            }
          }
        }
        // the angle dial
        canvas.save();
        canvas.translate(150, 182);
        canvas.drawRRect(
          rrect(-96, -14, 192, 30, 15),
          fillP(const Color(0xFF15161B)),
        );
        canvas.drawRRect(
          rrect(-96, -14, 192, 30, 15),
          strokeP(al(kWhite, .1), 1),
        );
        canvas.save();
        canvas.clipRect(const Rect.fromLTWH(-88, -14, 176, 30));
        canvas.translate(double.parse((-ang * 6).toStringAsFixed(2)), 0);
        for (var i = 0; i < 61; i++) {
          final major = i % 5 == 0;
          canvas.drawRect(
            Rect.fromLTWH(
              (i - 30) * 6 - .6,
              major ? -6 : -2,
              1.2,
              major ? 12 : 6,
            ),
            fillP(al(kWhite, major ? .7 : .35)),
          );
        }
        canvas.restore();
        final mc = red ? C.error : P;
        canvas.drawPath(svgPath('M0-11V11'), roundP(mc, 2.6));
        canvas.drawPath(svgPath('M-5-14H5L0-8Z'), fillP(mc));
        canvas.restore();
        // the badge when the crop applies
        if (done > 0) {
          canvas.save();
          canvas.translate(_x + _w - 6, _y + _hh - 6);
          canvas.scale(double.parse((.3 + .7 * back(done)).toStringAsFixed(3)));
          group(canvas, math.min(1, done * 3), () {
            canvas.drawCircle(Offset.zero, 15, fillP(P));
            canvas.drawCircle(Offset.zero, 15, strokeP(al(kWhite, .6), 1.4));
            canvas.drawPath(
              svgPath('M-6 0l4 4 8-8'),
              roundP(onTag(P), 2.8, roundJoin: true),
            );
          });
          canvas.restore();
        }
      },
    );
    okTag2(canvas, f, 'Straight', done, 6);
    errTag2(
      canvas,
      f,
      kErr2,
      6,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
