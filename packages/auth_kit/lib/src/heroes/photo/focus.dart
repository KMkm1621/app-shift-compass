import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/photo.js `photo-focus`: a viewfinder on a ferris wheel at dusk. At first all soft
/// bokeh discs; each field pulls the focus a step closer, the discs shrink into sharp bulbs and the
/// brackets close in on the wheel. Sending, focus locks (green brackets, the shutter half pressed);
/// when you are in the shutter fires, a flash, and the shot lands as a thumbnail. An error: focus
/// hunts and blurs again, the brackets turn red. Offline: grey.
class PhotoFocusHero extends AuVectorHero {
  const PhotoFocusHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _wx = 196, _wy = 98, _r = 54;
  static final _rim = [
    for (var i = 0; i < 16; i++)
      Offset(
        math.cos(i / 16 * 2 * math.pi) * _r,
        math.sin(i / 16 * 2 * math.pi) * _r,
      ),
  ];

  static void _bld(Canvas canvas, double x, double w, double h, int c) =>
      canvas.drawRect(Rect.fromLTWH(x, 182 - h, w, h), fillP(Color(c)));

  /// `#pfScene`: the sky, the blurred city and wheel, the lights (drawn again in the thumbnail).
  void _scene(Canvas canvas, AuHeroFrame f, double fo, double ang) {
    final C = f.colors, t = f.t, still = t == 0;
    const sky = Rect.fromLTWH(36, 14, 228, 168);
    canvas.drawRect(
      sky,
      Paint()
        ..shader = boxLinear(
          sky,
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFF1C2552), Color(0xFF58468A), Color(0xFFEE9A6C)],
          const [0, .55, 1],
        ),
    );
    final star = fillP(al(kWhite, .7));
    for (final (x, y, r) in const [
      (70.0, 34.0, .9),
      (120.0, 24.0, .7),
      (244.0, 30.0, .8),
      (150.0, 44.0, .6),
    ]) {
      canvas.drawCircle(Offset(x, y), r, star);
    }
    final blur = double.parse((6 * (1 - fo)).toStringAsFixed(2));
    if (blur > 0) {
      canvas.saveLayer(
        null,
        Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      );
    }
    _bld(canvas, 36, 30, 70, 0xFF2D3164);
    _bld(canvas, 64, 22, 96, 0xFF2A2D5C);
    _bld(canvas, 84, 34, 58, 0xFF30356A);
    _bld(canvas, 116, 20, 80, 0xFF282B58);
    canvas.save();
    canvas.translate(_wx, _wy);
    canvas.rotate(double.parse(ang.toStringAsFixed(2)) * math.pi / 180);
    canvas.translate(-_wx, -_wy);
    const ink = Color(0xFF12152E);
    canvas.drawCircle(const Offset(_wx, _wy), _r, strokeP(ink, 3));
    canvas.drawCircle(const Offset(_wx, _wy), _r - 6, strokeP(ink, 1.2));
    for (var i = 0; i < 16; i += 2) {
      final p = _rim[i];
      canvas.drawPath(
        svgPath('M$_wx ${_wy}L${_wx + p.dx} ${_wy + p.dy}'),
        strokeP(ink, 1.4),
      );
    }
    for (var i = 0; i < 16; i += 2) {
      final p = _rim[i];
      canvas.drawRRect(
        rrect(_wx + p.dx * 1.08 - 4, _wy + p.dy * 1.08 - 3, 8, 7, 2),
        fillP(ink),
      );
    }
    canvas.restore();
    canvas.drawPath(
      svgPath('M$_wx ${_wy}L${_wx - 24} 182M$_wx ${_wy}L${_wx + 24} 182'),
      strokeP(ink, 4),
    );
    canvas.drawCircle(const Offset(_wx, _wy), 5, fillP(ink));
    _bld(canvas, 36, 260, 14, 0xFF141836);
    if (blur > 0) canvas.restore();
    // the wheel's lights and the street's: bokeh discs that shrink into bulbs
    final a = ang * math.pi / 180, ca = math.cos(a), sa = math.sin(a);
    for (var i = 0; i < 16; i++) {
      final p = _rim[i];
      final tw = still ? 1.0 : .85 + .15 * math.sin(t * 3 + i);
      final o = double.parse(((.42 + .58 * fo) * tw).toStringAsFixed(3));
      canvas.drawCircle(
        Offset(
          double.parse((_wx + p.dx * ca - p.dy * sa).toStringAsFixed(2)),
          double.parse((_wy + p.dx * sa + p.dy * ca).toStringAsFixed(2)),
        ),
        double.parse((1.8 + 9 * (1 - fo)).toStringAsFixed(2)),
        fillP(al(i.isOdd ? C.hl : const Color(0xFFFFD27A), o)),
      );
    }
    final street = [
      (52.0, 150.0, const Color(0xFFFFD27A)),
      (70.0, 146.0, C.hl),
      (88.0, 152.0, const Color(0xFFFF9A6A)),
      (106.0, 147.0, const Color(0xFFFFD27A)),
      (124.0, 151.0, C.hl),
      (62.0, 132.0, const Color(0xFFFFF0C0)),
      (116.0, 128.0, const Color(0xFFFFD27A)),
    ];
    final sr = double.parse((1.6 + 11 * (1 - fo)).toStringAsFixed(2));
    final so = double.parse((.4 + .6 * fo).toStringAsFixed(3));
    for (final (x, y, c) in street) {
      canvas.drawCircle(Offset(x, y), sr, fillP(al(c, so)));
    }
    canvas.drawPath(
      svgPath('M112 14v168M188 14v168M36 70h228M36 126h228'),
      strokeP(al(kWhite, .1), 1),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final hurt = bad != null && bad != 'offline';
    var fo =
        .06 +
        .22 * io(sp(q, .24, .32)) +
        .22 * io(sp(q, .4, .48)) +
        .22 * io(sp(q, .56, .64)) +
        .2 * io(sp(q, .72, .82)) +
        .08 * sp(q, .86, .9);
    if (hurt) fo *= .4;
    final ang = still ? 8.0 : t * 5;
    final lock = sp(q, .86, .9), done = sp(q, .96, 1);
    filtered(canvas, dimFilter(bad), () {
      // the shadow, inside its filter region (x/y −20 %, 140 % × 160 %)
      canvas.save();
      canvas.clipRect(
        const Rect.fromLTWH(44 - 212 * .2, 28 - 164 * .2, 212 * 1.4, 164 * 1.6),
      );
      canvas.drawRRect(
        rrect(44, 28, 212, 164, 16),
        fillP(al(kBlack, .3))..maskFilter = blurF(6),
      );
      canvas.restore();
      canvas.save();
      canvas.clipRRect(rrect(36, 14, 228, 168, 14));
      _scene(canvas, f, fo, ang);
      const fr = Rect.fromLTWH(36, 14, 228, 168);
      canvas.drawRect(
        fr,
        Paint()
          ..shader = boxLinear(
            fr,
            Offset.zero,
            const Offset(1, 1),
            [al(kWhite, .16), al(kWhite, 0)],
            const [0, .4],
          ),
      );
      final fl = double.parse(
        (.9 * math.sin(math.pi * sp(q, .93, 1))).toStringAsFixed(3),
      );
      if (fl > 0) canvas.drawRect(fr, fillP(al(kWhite, fl)));
      canvas.restore();
      canvas.drawRRect(
        rrect(36, 14, 228, 168, 14),
        strokeP(al(kBlack, .35), 1.5),
      );
      // the brackets close from the whole frame onto the wheel; green when focus locks
      final x0 = lerp(52, _wx - 66, fo),
          y0 = lerp(28, _wy - 66, fo),
          x1 = lerp(248, _wx + 66, fo),
          y1 = lerp(168, _wy + 66, fo);
      const l = 14.0;
      final bc = hurt
          ? C.error
          : lock > .5
          ? const Color(0xFF5EE08A)
          : C.hl;
      canvas.save();
      if (hurt && f.err < 1) {
        canvas.scale(
          kf(
            kEase.transform(f.err),
            const [1, 1.06, .97, 1],
            const [0, .3, .65, 1],
          ),
        );
      }
      group(canvas, 1 - done, () {
        String g(double x) => x.toStringAsFixed(1);
        for (final (x, y, dx, dy) in [
          (x0, y0, 1, 1),
          (x1, y0, -1, 1),
          (x0, y1, 1, -1),
          (x1, y1, -1, -1),
        ]) {
          canvas.drawPath(
            svgPath('M${g(x)} ${g(y + dy * l)}V${g(y)}H${g(x + dx * l)}'),
            roundP(bc, 2.6),
          );
        }
      });
      canvas.restore();
      canvas.drawCircle(const Offset(150, 208), 17, strokeP(C.ink, 3));
      canvas.drawCircle(
        const Offset(150, 208),
        double.parse((12.5 - 2.5 * lock * (1 - done)).toStringAsFixed(2)),
        fillP(C.primary),
      );
      canvas.drawRRect(rrect(84, 194, 28, 28, 7), strokeP(C.line, 1.5));
      // the thumbnail: the same scene, small
      if (done > 0) {
        canvas.save();
        canvas.translate(98, 208);
        canvas.scale(double.parse((.6 + .4 * back(done)).toStringAsFixed(3)));
        canvas.translate(-98, -208);
        group(canvas, done, () {
          canvas.save();
          canvas.clipRRect(rrect(84, 194, 28, 28, 7));
          canvas.translate(84, 194);
          canvas.scale(.1667);
          canvas.translate(-66, -14);
          _scene(canvas, f, fo, ang);
          canvas.restore();
          canvas.drawRRect(rrect(84, 194, 28, 28, 7), strokeP(kWhite, 2));
        });
        canvas.restore();
      }
      okTag1(canvas, f, 'Got it', 150, 38, done);
      errTag1(canvas, f, 150, 38, pop: popOf(f, errorMs));
    });
  }
}
