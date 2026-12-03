import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'util.dart';

/// heroes/motifs/finance-2.js `finance-invoice`: an invoice on the desk beside a
/// pen, a rubber stamp in the brand colour waiting above it. Its lines write in,
/// then the total; sending, the stamp hovers; when you are in it comes down,
/// lifts and leaves PAID in inked brand colour ("Settled"). An error rings the
/// total in red and the stamp stays up.
class FinanceInvoiceHero extends AuVectorHero {
  const FinanceInvoiceHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  static const _rowW = <double>[62, 48, 56], _amtW = <double>[24, 30, 20];

  /// The mark's filter region (objectBoundingBox −10 % / 120 % of the mark's box,
  /// −38…38 × −15…15) in the mark's own units.
  static const _region = Rect.fromLTRB(-45.6, -18, 45.6, 18);

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    sceneRig(
      canvas,
      f,
      ok: 'Settled',
      y: 22,
      errorMs: errorMs,
      scene: (q, t, bad) => _scene(canvas, f, q, t, bad),
    );
  }

  void _scene(Canvas canvas, AuHeroFrame f, double q, double t, String? bad) {
    final C = f.colors, P = C.primary;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final ink = mix(P, .85, black);
    const dark = Color(0xFF2A2D33), grey = Color(0xFFB9BDC4);
    final n = 3 * math.min(q, .6) / .6;
    final tk = eo(sp(q, .7, .85));
    final hov = sp(q, .86, .92), s = sp(q, .95, 1);
    final down = s < .5 ? io(s * 2) : 1 - io((s - .5) * 2);

    canvas.save();
    rotateAbout(canvas, -4, 142, 120);
    canvas.drawRRect(rrect(78, 45, 140, 164, 3), fillP(black, .16));
    canvas.drawRRect(rrect(74, 40, 140, 164, 3), fillP(hx('#fdfcf9')));
    canvas.drawLine(
      const Offset(74, 41),
      const Offset(214, 41),
      strokeP(white, 1),
    );
    canvas.drawRRect(rrect(88, 54, 22, 22, 5), fillP(P));
    canvas.drawPath(
      svgPath('M94 65h10M99 60v10'),
      strokeP(white, 2, cap: StrokeCap.round, a: .9),
    );
    canvas.drawRRect(rrect(116, 56, 44, 6, 3), fillP(dark));
    canvas.drawRRect(rrect(116, 67, 30, 4, 2), fillP(grey));
    canvas.drawRRect(rrect(170, 56, 30, 4, 2), fillP(grey));
    canvas.drawRRect(rrect(178, 64, 22, 4, 2), fillP(grey));
    canvas.drawLine(
      const Offset(88, 88),
      const Offset(200, 88),
      strokeP(hx('#e3e5e9'), 1),
    );
    for (var i = 0; i < 3; i++) {
      final k = eo(sp(n, i.toDouble(), i + 1.0));
      if (k <= 0) continue;
      canvas.save();
      scaleAbout(canvas, k, 1, 88, 0);
      canvas.drawRRect(
        rrect(88, 98 + i * 18.0, _rowW[i], 5, 2.5),
        fillP(hx('#8f949c')),
      );
      canvas.drawRRect(
        rrect(200 - _amtW[i], 98 + i * 18.0, _amtW[i], 5, 2.5),
        fillP(dark),
      );
      canvas.restore();
    }
    canvas.drawLine(
      const Offset(88, 152),
      const Offset(200, 152),
      strokeP(hx('#e3e5e9'), 1),
    );
    if (tk > 0) {
      canvas.save();
      canvas.translate(0, 6 * (1 - tk));
      group(canvas, opacity: tk, () {
        canvas.drawRRect(rrect(88, 162, 34, 7, 3.5), fillP(dark));
        canvas.drawRRect(rrect(160, 160, 40, 10, 3), fillP(ink));
        canvas.drawPath(svgPath('M160 175H200M160 178H200'), strokeP(ink, 1));
      });
      canvas.restore();
    }
    if (bad != null) {
      canvas.drawOval(ell(180, 166, 27, 12), strokeP(C.error, 2));
    }
    // PAID: the inked mark (feTurbulence fractalNoise .9, alpha 1.25 − .9 A, composited in)
    final m = bad != null ? 0.0 : sp(s, .45, .55);
    if (m > 0) {
      canvas.save();
      canvas.translate(140, 130);
      canvas.rotate(-14 * math.pi / 180);
      canvas.scale(1.4 - .15 * m);
      canvas.saveLayer(_region, Paint()..color = Color.fromRGBO(0, 0, 0, m));
      canvas.clipRect(_region);
      canvas.drawRRect(rrect(-38, -15, 76, 30, 5), strokeP(ink, 3.4));
      svgText(
        canvas,
        'PAID',
        0,
        8,
        size: 21,
        weight: 800,
        ls: 3 / 21,
        color: ink,
        anchor: 'middle',
        family: 'serif',
      );
      canvas.drawVertices(
        turbulenceMask(area: _region),
        BlendMode.dst,
        Paint()..blendMode = BlendMode.dstIn,
      );
      canvas.restore();
      canvas.restore();
    }
    canvas.restore();

    // the pen
    canvas.save();
    canvas.translate(240, 150);
    canvas.rotate(-62 * math.pi / 180);
    canvas.drawRRect(rrect(-4, -46, 8, 78, 4), fillP(hx('#24262b')));
    canvas.drawPath(svgPath('M-4 32L0 44L4 32Z'), fillP(hx('#c9a24a')));
    canvas.drawRect(const Rect.fromLTWH(-4, -30, 8, 3), fillP(hx('#c9a24a')));
    canvas.drawLine(
      const Offset(-2, -40),
      const Offset(-2, 20),
      strokeP(white, 1, a: .3),
    );
    canvas.restore();
    final sa = .18 * hov * (1 - sp(s, .5, 1));
    if (sa > 0) canvas.drawOval(ell(148, 134, 30, 8), fillP(black, sa));

    // the stamp
    var x = lerp(236, 150, hov);
    var y = lerp(70, 92, hov) + 40 * down - 30 * sp(s, .5, 1);
    if (s >= .5) x = lerp(150, 234, io((s - .5) * 2));
    if (bad != null) {
      x = 236;
      y = 64;
    }
    y += t != 0 && s == 0 && bad == null ? math.sin(t * 2.4) * 2 : 0;
    var rot =
        lerp(12, 0, math.max(hov, s > 0 ? 1 : 0)) *
            (s >= .5 ? 1 - io((s - .5) * 2) : 1) +
        (s >= .5 ? 14 * io((s - .5) * 2) : 0);
    x = (x * 100).round() / 100;
    y = (y * 100).round() / 100;
    rot = (rot * 100).round() / 100;
    if (erring(f)) {
      x = kf(f.err, const [(0, 236), (.4, 230), (1, 236)]);
      y = kf(f.err, const [(0, 64), (.4, 58), (1, 64)]);
      rot = kf(f.err, const [(0, 12), (.4, -4), (1, 12)]);
    }
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rot * math.pi / 180);
    List<(double, Color)> wood() => [
      (0, hx('#b98a5a')),
      (.5, hx('#8c5f36')),
      (1, hx('#5e3d22')),
    ];
    final knob = ell(0, -58, 13, 11);
    canvas.drawOval(knob, shaderP(lin(knob, 0, 0, 1, 0, wood())));
    canvas.drawPath(
      svgPath('M-6 -62Q-2 -67 4 -66'),
      strokeP(white, 2, cap: StrokeCap.round, a: .4),
    );
    const hd = 'M-5 -48H5L7 -22H-7Z';
    canvas.drawPath(svgPath(hd), shaderP(lin(svgBox(hd), 0, 0, 1, 0, wood())));
    const br = Rect.fromLTWH(-34, -22, 68, 14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(br, const Radius.circular(3)),
      shaderP(
        lin(br, 0, 0, 1, 0, [(0, mix(P, .7, white)), (1, mix(P, .75, black))]),
      ),
    );
    canvas.drawLine(
      const Offset(-32, -21),
      const Offset(32, -21),
      strokeP(white, 1, a: .45),
    );
    canvas.drawRRect(rrect(-36, -8, 72, 6, 1.5), fillP(hx('#2b2b2b')));
    canvas.restore();
  }
}
