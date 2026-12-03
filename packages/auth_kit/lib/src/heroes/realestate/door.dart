import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';

/// heroes/motifs/realestate.js `realestate-door`: a rentals app, by phone, at night. A front door in
/// the brand colour with a key lockbox beside it. The porch lamp warms as you type your number;
/// each digit of the code lights one light on the lockbox; when you are in the lid clicks open, the
/// door swings in and warm hall light spills down the steps ("Welcome home"). A wrong code turns
/// the lights red and rattles the lockbox.
class RealestateDoorHero extends AuVectorHero {
  const RealestateDoorHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 360;

  /// The house number's face: `var(--au-display)` of the design using it (au-realestate-door: grotesk).
  static const _display = 'grotesk';

  static const _plant =
      '<path d="M-12 8h24l-3 30h-18z" fill="#b8693f"/><rect x="-14" y="4" width="28" height="7" rx="2" fill="#a65a33"/>'
      '<path d="M0 6c-6-16-20-22-26-18 4 10 14 16 26 18zM0 6c2-20 14-30 22-26-2 12-10 20-22 26zM0 6c-2-14 0-26 4-32 6 10 4 22-4 32z" fill="#3f8a4e"/><path d="M0 6c-10-8-16-20-12-26 6 6 10 16 12 26z" fill="#52a35f"/>';

  static Paint _brass(Rect r) => Paint()
    ..shader = svgLinear(
      r,
      Offset.zero,
      const Offset(1, 1),
      const [Color(0xFFFFE7A3), Color(0xFFD9A441), Color(0xFF9C6C1C)],
      const [0, .5, 1],
    );

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state, P = C.primary;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final still = t == 0;
    final wall = mixc(P, 16, const Color(0xFF3B3540));
    final done = sp(q, .93, 1), err = bad != null && bad != 'offline';
    final off = bad == 'offline';
    if (off) filterLayer(cv, grayscaleM(1), .6);

    // the wall and its bricks, faded out at the edges (mask: radial white .55 → black)
    cv.saveLayer(const Rect.fromLTWH(0, 0, 300, 230), Paint());
    cv.drawRect(const Rect.fromLTWH(10, 4, 280, 206), fillP(wall));
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 9; x++) {
        rect(
          cv,
          20.0 + x * 30 + (y % 2) * 15,
          14.0 + y * 24,
          28,
          22,
          2,
          fillP(a(white, .025 + ((x * 7 + y * 3) % 5) * .008)),
        );
      }
    }
    cv.drawRect(
      const Rect.fromLTWH(0, 0, 300, 230),
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = svgRadial(
          const Rect.fromLTWH(0, 0, 300, 230),
          const Offset(.5, .55),
          .6,
          const [white, white, Color(0x00FFFFFF)],
          const [0, .55, 1],
        ),
    );
    cv.restore();

    // the porch lamp warms with the number
    final lamp = off ? 0.0 : sp(q, .02, .45);
    final flick = still ? 1.0 : .94 + .06 * math.sin(t * 7) * math.sin(t * 2.3);
    if (lamp > 0) {
      final g = Rect.fromCircle(center: const Offset(226, 94), radius: 70);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            const [Color(0xBFFFD98A), Color(0x40FFC35A), Color(0x00FFC35A)],
            const [0, .4, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, lamp * flick),
      );
    }
    cv.drawOval(
      ell(150, 218, 96, 7),
      fillP(a(black, .3))..maskFilter = blur(5),
    );
    cv.drawRect(
      const Rect.fromLTWH(104, 50, 92, 150),
      fillP(const Color(0xFFECE6DC)),
    );
    cv.drawRect(const Rect.fromLTWH(104, 50, 92, 6), fillP(a(white, .5)));
    cv.drawRect(
      const Rect.fromLTWH(190, 50, 6, 150),
      fillP(a(const Color(0xFFC9C1B4), .6)),
    );
    // the house number
    cv.save();
    cv.translate(150, 38);
    rect(cv, -15, -9, 30, 18, 4, _brass(const Rect.fromLTWH(-15, -9, 30, 18)));
    text(
      cv,
      '12',
      0,
      5,
      13,
      700,
      const Color(0xFF3B2A10),
      anchor: 'middle',
      face: _display,
    );
    cv.restore();
    // the hall behind the door
    cv.drawRect(
      const Rect.fromLTWH(114, 60, 72, 140),
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(114, 60, 72, 140),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFFFE9B8), Color(0xFFF3A94E)],
          const [0, 1],
        ),
    );
    rect(cv, 130, 84, 24, 30, 2, strokeP(a(const Color(0xFFC98A3C), .6), 2));
    cv.drawPath(
      svgPath('M114 182h72v18h-72z'),
      fillP(a(const Color(0xFFE39A45), .55)),
    );

    // the door: swings in when you are in, darkening as it turns
    final op = eo(sp(done, .2, 1));
    cv.save();
    if (jolting(f)) {
      cv.translate(
        0,
        kf(
          const [0, -1.5, 1, 0],
          sub(f.err, 300, errorMs),
          offs: const [0, .3, .6, 1],
        ),
      );
    }
    cv.translate(114, 130);
    cv.transform(
      Float64List.fromList([
        1, math.tan(rad(10 * op)), 0, 0, //
        0, 1, 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1,
      ]),
    );
    cv.scale(1 - .8 * op, 1);
    cv.translate(-114, -130);
    if (op > 0) filterLayer(cv, brightnessM(1 - .35 * op));
    cv.drawRect(
      const Rect.fromLTWH(114, 60, 72, 140),
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(114, 60, 72, 140),
          Offset.zero,
          const Offset(1, 0),
          [mixc(P, 80, black), P, mixc(P, 70, black)],
          const [0, .25, 1],
        ),
    );
    for (final (x, y, w, h) in const [
      (122.0, 70.0, 24.0, 46.0),
      (154.0, 70.0, 24.0, 46.0),
      (122.0, 126.0, 24.0, 58.0),
      (154.0, 126.0, 24.0, 58.0),
    ]) {
      rect(cv, x, y, w, h, 2, fillP(mixc(P, 82, black)));
      rect(cv, x + 2, y + 2, w - 4, h - 4, 1.5, fillP(P));
      cv.drawPath(
        svgPath('M$x ${y + h}h${w}v${-h}'),
        strokeP(a(white, .25), 1),
      );
    }
    rect(
      cv,
      138,
      118,
      24,
      5,
      1.5,
      _brass(const Rect.fromLTWH(138, 118, 24, 5)),
    );
    cv.drawCircle(
      const Offset(176, 134),
      4.5,
      _brass(Rect.fromCircle(center: const Offset(176, 134), radius: 4.5)),
    );
    cv.drawCircle(const Offset(174.6, 132.6), 1.4, fillP(a(white, .7)));
    cv.drawRect(
      const Rect.fromLTWH(116, 190, 68, 8),
      _brass(const Rect.fromLTWH(116, 190, 68, 8))
        ..color = const Color.fromRGBO(0, 0, 0, .85),
    );
    cv.drawRect(const Rect.fromLTWH(114, 60, 4, 140), fillP(a(black, .18)));
    if (op > 0) cv.restore();
    cv.restore();

    // light spills down the steps
    if (op > 0) {
      final sp0 = svgPath('M114 200h72l30 18H84z');
      cv.drawPath(
        sp0,
        Paint()
          ..shader = svgLinear(
            sp0.getBounds(),
            Offset.zero,
            const Offset(0, 1),
            const [Color(0xD9FFD27A), Color(0x00FFD27A)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, op),
      );
    }
    cv.drawPath(svgPath('M96 200h108v8H96z'), fillP(const Color(0xFFCFC7BB)));
    cv.drawPath(svgPath('M88 208h124v8H88z'), fillP(const Color(0xFFB9B1A5)));
    cv.drawRect(const Rect.fromLTWH(96, 200, 108, 1.5), fillP(a(white, .5)));
    rect(cv, 126, 196, 48, 5, 1.5, fillP(const Color(0xFF7B5C40)));

    // the lamp
    cv.save();
    cv.translate(226, 74);
    const iron = Color(0xFF2A2A30), glassOff = Color(0xFF56565E);
    cv.drawPath(svgPath('M-14 12h-6v-4h6'), fillP(iron));
    cv.drawPath(svgPath('M-7 0h14l3 6h-20z'), fillP(iron));
    final glass = lamp > .05
        ? mixc(const Color(0xFFFFD98A), (lamp * 100).roundToDouble(), glassOff)
        : glassOff;
    rect(cv, -7, 6, 14, 20, 1.5, fillP(glass));
    cv.drawPath(svgPath('M-7 6v20M7 6v20'), strokeP(iron, 2));
    cv.drawPath(svgPath('M-9 26h18l-3 5h-12z'), fillP(iron));
    cv.restore();

    // the lockbox: one light per digit of the code
    cv.save();
    if (jolting(f)) cv.translate(kf(const [0, -4, 4, -2, 0], f.err), 0);
    rect(cv, 74, 124, 24, 34, 4, fillP(const Color(0xFF2B2D33)));
    rect(cv, 74, 124, 24, 34, 4, strokeP(a(white, .12), 1));
    final n = (sp(q, .5, .85) * 6).round(), hold = sp(q, .86, .9);
    final ledO = hold > 0 && done == 0 && !still
        ? .7 + .3 * math.sin(t * 10)
        : 1.0;
    for (var i = 0; i < 6; i++) {
      final c = err
          ? C.error
          : done > 0
          ? C.ok
          : i < n
          ? P
          : const Color(0xFF4A4D55);
      cv.drawCircle(
        Offset(82.0 + (i % 2) * 8, 134.0 + (i ~/ 2) * 8),
        2.4,
        fillP(a(c, ledO)),
      );
    }
    rect(cv, 80, 152, 12, 2, 1, fillP(const Color(0xFF55585F)));
    cv.save();
    cv.translate(72, 116);
    cv.rotate(rad(-110 * eo(sp(done, 0, .5))));
    cv.translate(-72, -116);
    rect(cv, 72, 116, 28, 10, 3, fillP(const Color(0xFF3A3D44)));
    rect(cv, 72, 116, 28, 3, 1.5, fillP(a(white, .12)));
    cv.restore();
    cv.restore();

    // the plant
    cv.save();
    cv.translate(232, 178);
    svgLite(cv, _plant);
    cv.restore();

    okPill(cv, C, 'Welcome home', 150, 12, done);
    errPill(cv, f, 150, 12, errorMs);
    if (off) cv.restore();
  }
}
