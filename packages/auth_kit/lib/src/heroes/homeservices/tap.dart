import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'hs_util.dart';

/// heroes/motifs/homeservices.js `homeservices-tap`: a chrome tap drips into a basin. A wrench in
/// the brand colour turns with every digit (the number half way, the code the rest) and the drip
/// slows and shrinks; when you are in the drip stops, the wrench swings away, a gleam runs down the
/// chrome and a "Fixed" pill pops. An error lets it spurt and knocks the tap.
class HomeservicesTapHero extends AuVectorHero {
  const HomeservicesTapHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _spout =
      'M143 94V70c0-30 66-30 66 0v42h-14V70c0-14-38-14-38 0v24z';
  static const _ch = [
    Color(0xFFFFFFFF),
    Color(0xFFD9DEE4),
    Color(0xFF8D96A1),
    Color(0xFFC7CDD4),
    Color(0xFF6F7782),
  ];
  static const _chS = <double>[0.0, .35, .55, .8, 1];
  static const _chX = [
    Color(0xFF6F7782),
    Color(0xFFE9EDF1),
    Color(0xFFFFFFFF),
    Color(0xFF9AA3AD),
    Color(0xFF5D6570),
  ];
  static const _chXS = <double>[0.0, .3, .45, .7, 1];
  static const _dr = [Color(0xFFFFFFFF), Color(0xFFBFE3F7), Color(0xFF6FB6E0)];

  static Paint _lin(Rect b, bool vert, List<Color> c, List<double> s) => Paint()
    ..shader = svgLinear(
      b,
      Offset.zero,
      vert ? const Offset(0, 1) : const Offset(1, 0),
      c,
      s,
    );
  static Paint _drop(Rect b) => Paint()
    ..shader = svgRadial(b, const Offset(.35, .3), .7, _dr, const [0, .45, 1]);

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final P = C.primary;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final off = bad == 'offline';
    if (off) filterLayer(cv, grayscaleM(1), .6);
    final done = sp(q, .94, 1), err = bad != null && !off;

    // glow
    if (done > 0) {
      final g = ell(160, 110, 140, 100);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(P, .45), a(P, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, done),
      );
    }
    // the tiled wall
    cv.save();
    cv.clipRRect(rr(22, 12, 256, 176, 18));
    final tile = fillP(a(C.ink, .07));
    for (var y = 0; y < 6; y++) {
      for (var x = -1; x < 8; x++) {
        rect(cv, 34.0 + x * 36 + (y % 2) * 18, 18.0 + y * 26, 34, 24, 3, tile);
      }
    }
    cv.drawRect(
      const Rect.fromLTWH(22, 12, 256, 176),
      strokeP(a(C.ink, .12), 1),
    );
    cv.restore();
    cv.drawOval(
      ell(166, 216, 106, 9),
      fillP(a(black, .22))..maskFilter = blur(5),
    );
    // the basin
    final basin = svgPath('M70 186h196c-4 18-30 28-98 28S74 204 70 186z');
    cv.drawPath(
      basin,
      _lin(
        basin.getBounds(),
        true,
        const [Color(0xFFFFFFFF), Color(0xFFDFE3E8)],
        const [0, 1],
      ),
    );
    cv.drawOval(ell(168, 186, 98, 14), fillP(const Color(0xFFF4F6F8)));
    cv.drawOval(ell(170, 188, 84, 9), fillP(const Color(0xFFCDD5DD)));
    // the drip's timing
    final turn = .5 * sp(q, .02, .45) + .5 * sp(q, .5, .85);
    final loose = err ? 1.0 : 1 - turn, size = .45 + .75 * loose;
    final live2 = !still && done < .01 && !off;
    final period = 1.1 + 2.6 * (1 - loose);
    final fr = live2 ? (t % period) / period : .35;
    final rf = live2 ? (t % period) / period : 0.0;
    final ro = rf < .25 && live2 ? (1 - rf / .25) * .8 : 0.0;
    if (ro > 0) {
      cv.drawOval(
        ell(202, 189, 4 + 40 * rf, 1.4 + 5 * rf),
        strokeP(a(const Color(0xFF7FBFE4), ro), 1.4),
      );
    }
    cv.drawCircle(const Offset(216, 189), 3.2, fillP(const Color(0xFF8D96A1)));
    cv.drawPath(svgPath('M70 186c10 6 40 10 98 10'), strokeP(a(white, .8), 2));

    // the tap (an error knocks it)
    cv.save();
    if (jolting(f)) {
      cv.translate(
        0,
        kf(const [0, -3, 2, 0], f.err, offs: const [0, .3, .6, 1]),
      );
    }
    final fl = ell(78, 92, 17, 17);
    cv.drawOval(
      fl,
      Paint()
        ..shader = svgRadial(
          fl,
          const Offset(.38, .35),
          .7,
          const [Color(0xFFFFFFFF), Color(0xFFC3C9D0), Color(0xFF6C7480)],
          const [0, .5, 1],
        ),
    );
    cv.drawOval(fl, strokeP(a(const Color(0xFF5D6570), .4), 1));
    const arm = Rect.fromLTWH(78, 82, 80, 20);
    cv.drawRRect(rr(78, 82, 80, 20, 4), _lin(arm, true, _ch, _chS));
    final spout = svgPath(_spout);
    cv.drawPath(spout, _lin(spout.getBounds(), false, _chX, _chXS));
    rect(cv, 193, 108, 18, 8, 2, fillP(const Color(0xFF7A838E)));
    rect(cv, 195, 114, 14, 3, 1.5, fillP(const Color(0xFF4B525B)));
    cv.save();
    cv.translate(110, 82);
    const stem = Rect.fromLTWH(-5, -12, 10, 12);
    cv.drawRRect(rr(-5, -12, 10, 12, 2), _lin(stem, false, _chX, _chXS));
    final handle = svgPath('M-3-12l-30-14a5 5 0 0 1 4-8l30 14z');
    cv.drawPath(handle, _lin(handle.getBounds(), true, _ch, _chS));
    cv.restore();
    final nut = svgPath('M150 81l9.5 5.5v11L150 103l-9.5-5.5v-11z');
    cv.drawPath(nut, _lin(nut.getBounds(), false, _chX, _chXS));
    cv.drawPath(nut, strokeP(a(const Color(0xFF5D6570), .5), 1));
    final go = math.sin(math.pi * done);
    if (go > 0) {
      cv.save();
      cv.clipPath(
        Path()
          ..addOval(fl)
          ..addRect(const Rect.fromLTWH(78, 82, 80, 20))
          ..addPath(spout, Offset.zero),
      );
      skewX(cv, -24);
      final g = Rect.fromLTWH(30 + 200 * eo(done), 0, 34, 130);
      cv.drawRect(
        g,
        Paint()
          ..shader = bboxLinear(
            g,
            0,
            0,
            1,
            1,
            const [Color(0x00FFFFFF), Color(0xF2FFFFFF), Color(0x00FFFFFF)],
            const [0, .5, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, go),
      );
      cv.restore();
    }
    cv.restore();

    // the drop
    final grow = math.min(1.0, fr / .62),
        fall = math.max(0.0, (fr - .62) / .38);
    final dy = 120 + 70 * fall * fall;
    final dop = (1 - done) * (fall > .96 ? 0 : 1);
    if (dop > 0) {
      cv.save();
      cv.translate(202, dy);
      cv.scale(
        size * (fall > 0 ? 1 : .35 + .65 * grow),
        size * (fall > 0 ? 1.15 : .35 + .7 * grow),
      );
      final d = svgPath('M0-7C3-3 5 0 5 3a5 5 0 0 1-10 0c0-3 2-6 5-10z');
      final p = _drop(d.getBounds());
      if (dop < 1) p.color = Color.fromRGBO(0, 0, 0, dop);
      cv.drawPath(d, p);
      cv.restore();
    }
    // the spurt (an error)
    if (err) {
      var ty = 116.0, s = 1.0, o = 1.0;
      if (jolting(f)) {
        final e = sub(f.err, 320, errorMs);
        ty = kf(const [112, 116, 116], e);
        s = kf(const [.3, 1.1, 1], e);
        o = kf(const [0, 1, 1], e);
      }
      cv.save();
      cv.translate(202, ty);
      cv.scale(s);
      if (o < 1) groupAlpha(cv, o);
      for (final (x, y, r) in const [
        (-10.0, 12.0, 3.0),
        (9.0, 16.0, 2.6),
        (-3.0, 24.0, 3.4),
        (12.0, 30.0, 2.0),
      ]) {
        final b = ell(x, y, r, r);
        cv.drawOval(b, _drop(b));
      }
      if (o < 1) cv.restore();
      cv.restore();
    }

    // the wrench
    final wo = 1 - sp(done, .3, 1);
    if (wo > 0) {
      final ang = 150 - 75 * turn - 60 * eo(done);
      cv.save();
      cv.translate(-14 * eo(done), 16 * eo(done));
      groupAlpha(cv, wo);
      cv.translate(150, 92);
      cv.rotate(rad(ang));
      final wc = [mixc(P, 70, white), P, mixc(P, 65, black)];
      const ws = <double>[0.0, .5, 1];
      final jaw = svgPath('M-13 -7.5A15 15 0 1 1 -13 7.5');
      cv.drawPath(
        jaw,
        roundP(const Color(0xFF000000), 9)
          ..shader = svgLinear(
            _tight(jaw),
            Offset.zero,
            const Offset(0, 1),
            wc,
            ws,
          ),
      );
      cv.drawPath(
        svgPath('M-9 -12A15 15 0 0 1 10 -12'),
        roundP(a(white, .35), 2),
      );
      const bar = Rect.fromLTWH(14, -7, 104, 14);
      cv.drawRRect(rr(14, -7, 104, 14, 7), _lin(bar, true, wc, ws));
      rect(cv, 18, -5.5, 96, 3, 1.5, fillP(a(white, .35)));
      cv.drawCircle(const Offset(108, 0), 3.4, fillP(mixc(P, 55, black)));
      rect(cv, 30, -2, 36, 4, 2, fillP(a(mixc(P, 60, black), .5)));
      cv.restore();
      cv.restore();
    }

    okPill(cv, C, 'Fixed', 150, 22, done);
    errPill(cv, f, 150, 22, errorMs);
    if (off) cv.restore();
  }

  /// A path's tight bounds (SVG's bbox), from its outline.
  static Rect _tight(Path p) {
    var r = Rect.zero;
    var first = true;
    for (final m in p.computeMetrics()) {
      for (var d = 0.0; d <= m.length; d += .5) {
        final o = m.getTangentForOffset(d)!.position;
        r = first
            ? Rect.fromLTWH(o.dx, o.dy, 0, 0)
            : r.expandToInclude(Rect.fromLTWH(o.dx, o.dy, 0, 0));
        first = false;
      }
    }
    return r;
  }
}
