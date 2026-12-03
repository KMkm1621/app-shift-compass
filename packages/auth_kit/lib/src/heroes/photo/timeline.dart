import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';
import 'shots.dart';

/// heroes/motifs/photo-2.js `photo-timeline`: an edit bay, a preview monitor over a timeline. Each
/// field drops a clip onto the video track and the audio grows under it; sending, the playhead lifts
/// at the start; when you are in it runs the cut, the clips join and the monitor flashes the last
/// frame. An error: the last clip pops back off the track, its slot rimmed red. Offline: grey.
class PhotoTimelineHero extends AuVectorHero {
  const PhotoTimelineHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const double _tx = 38, _tw = 224, _cw = 54, _cy = 128, _ch = 28;
  static double _cx(int i) => _tx + 2 + i * (_cw + 2);
  static final _wave = [
    for (var i = 0; i < 56; i++)
      2 + (math.sin(i * 1.7) * 5 + math.sin(i * .37) * 3).abs(),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    var n = steps(q);
    if (bad != null) n = math.max(0, n.floor() - 1).toDouble();
    final lift = bad != null ? 0.0 : eo(sp(q, .86, .9)) * (1 - sp(q, .95, 1));
    final run = bad != null ? 0.0 : io(sp(q, .93, .99));
    final done = bad != null ? 0.0 : sp(q, .97, 1);
    final glow = ell(150, 110, 140, 100);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(P, .4 * done),
          al(P, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .92)])
          : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          canvas.translate(
            kf(
              kEase.transform(f.err),
              const [0, -6, 5, 0],
              const [0, .25, .55, 1],
            ),
            0,
          );
        }
        canvas.drawOval(ell(150, 204, 120, 8), fillP(al(kBlack, .3)));
        canvas.drawRRect(
          rrect(88, 10, 124, 75, 8),
          fillP(const Color(0xFF0B0B10)),
        );
        canvas.drawRRect(
          rrect(88.5, 10.5, 123, 74, 7.5),
          strokeP(al(kWhite, .14), 1),
        );
        canvas.drawPath(
          svgPath('M144 85H156L160 96H140Z'),
          fillP(const Color(0xFF23232C)),
        );
        // the monitor shows the clip under the playhead (the newest one until it runs)
        final last = math.max(0, math.min(3, n.ceil() - 1));
        final at = run > 0
            ? math.min(3, (run * 4).floor())
            : n > 0
            ? last
            : -1;
        canvas.save();
        canvas.clipRRect(rrect(94, 16, 112, 63, 3));
        canvas.drawRect(
          const Rect.fromLTWH(94, 16, 112, 63),
          fillP(const Color(0xFF1D1D26)),
        );
        if (at >= 0) {
          canvas.save();
          canvas.translate(94, 16);
          shot(canvas, at, 112, 63, P);
          canvas.restore();
        }
        final fl = .5 * math.sin(math.pi * done);
        if (fl > 0) {
          canvas.drawRect(
            const Rect.fromLTWH(94, 16, 112, 63),
            fillP(al(kWhite, fl)),
          );
        }
        canvas.restore();
        canvas.drawPath(svgPath('M98 20H118'), roundP(al(kWhite, .25), 1.4));
        const panel = Rect.fromLTWH(26, 104, 248, 92);
        canvas.drawRRect(
          rrect(26, 104, 248, 92, 12),
          Paint()
            ..shader = boxLinear(panel, Offset.zero, const Offset(0, 1), [
              mx(P, 8, const Color(0xFF2A2A36)),
              mx(P, 8, const Color(0xFF17171F)),
            ]),
        );
        canvas.drawRRect(
          rrect(26.5, 104.5, 247, 91, 11.5),
          strokeP(al(kWhite, .1), 1),
        );
        for (var i = 0; i < 12; i++) {
          canvas.drawRect(
            Rect.fromLTWH(_tx + i * 20, 112, 1, i.isOdd ? 3 : 6),
            fillP(al(kWhite, .22)),
          );
        }
        canvas.drawRRect(rrect(_tx, _cy, _tw, _ch, 5), fillP(al(kBlack, .3)));
        canvas.drawRRect(rrect(_tx, 164, _tw, 20, 4), fillP(al(kBlack, .25)));
        // the audio grows under the clips
        final aw = double.parse((_tw * math.min(4, n) / 4).toStringAsFixed(1));
        if (aw > 0) {
          canvas.save();
          canvas.clipRect(Rect.fromLTWH(_tx, 164, aw, 20));
          final wp = Path();
          for (var i = 0; i < 56; i++) {
            final h = _wave[i];
            wp
              ..moveTo(_tx + 2 + i * 4, 174 - h)
              ..lineTo(_tx + 2 + i * 4, 174 + h);
          }
          canvas.drawPath(wp, roundP(mx(P, 70, const Color(0xFF7BE3C4)), 2.2));
          canvas.restore();
        }
        if (bad != null && bad != 'offline') {
          canvas.drawRRect(
            rrect(_cx(math.min(3, n.floor())), _cy, _cw, _ch, 4),
            strokeP(C.error, 2),
          );
        }
        // the clips
        for (var i = 0; i < 4; i++) {
          final fr = clamp01(n - i), e = back(fr);
          final o = math.min(1.0, fr * 4);
          if (o <= 0) continue;
          final x = _cx(i),
              y = double.parse(
                (_cy - 70 * (1 - e) - 4 * math.sin(math.pi * fr))
                    .toStringAsFixed(2),
              );
          canvas.save();
          canvas.translate(x, y);
          canvas.translate(_cw / 2, _ch / 2);
          canvas.rotate(
            double.parse((-8 * (1 - fr)).toStringAsFixed(2)) * math.pi / 180,
          );
          canvas.translate(-_cw / 2, -_ch / 2);
          group(canvas, o, () {
            canvas.drawRRect(rrect(0, 2, _cw, _ch, 4), fillP(al(kBlack, .35)));
            canvas.save();
            canvas.clipRRect(rrect(0, 0, _cw, _ch, 4));
            shot(canvas, i, _cw, _ch, P);
            canvas.restore();
            canvas.drawRRect(
              rrect(.5, .5, _cw - 1, _ch - 1, 3.5),
              strokeP(al(kWhite, .7 * (1 - done)), 1),
            );
            canvas.drawRRect(rrect(0, 0, _cw, 5, 2), fillP(al(kWhite, .12)));
          });
          canvas.restore();
        }
        if (done > 0) {
          canvas.drawRRect(
            rrect(_tx, _cy, _tw, _ch, 5),
            strokeP(al(P, done), 2.4),
          );
        }
        // the playhead: lifts at the start while sending, runs the cut when you are in
        canvas.save();
        canvas.translate(
          double.parse((_tx + _tw * run).toStringAsFixed(2)),
          double.parse((_cy - 6 - 6 * lift).toStringAsFixed(2)),
        );
        canvas.drawPath(svgPath('M0 -14V64'), strokeP(P, 2.4));
        canvas.drawPath(svgPath('M-7-22H7V-14L0-8L-7-14Z'), fillP(P));
        final ro = lift * (still ? 1 : .6 + .4 * math.sin(t * 5));
        if (ro > 0) {
          canvas.drawCircle(const Offset(0, -15), 10, strokeP(al(P, ro), 1.6));
        }
        canvas.restore();
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Cut ready', done, 12);
    errTag2(
      canvas,
      f,
      kErr2,
      12,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
