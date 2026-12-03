import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/design.js `design-swatch`: a fan deck of paint swatches riveted at the foot, the
/// brand colour in the middle. As the form fills the deck fans open; sending, it holds open while a
/// light runs across it; when you are in the brand card slides up with a check on its chip. An error
/// snaps the fan half shut and the cards grey out. Offline: grey.
class DesignSwatchHero extends AuVectorHero {
  const DesignSwatchHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _order = [0, 6, 1, 5, 2, 4, 3];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    // the brand card: the brand's most colourful role
    final brand = [
      C.primary,
      C.accent,
      C.band,
      C.hl,
    ].firstWhere((x) => AuHex.chroma(hexOf(x)) > .2, orElse: () => C.primary);
    final hues = [
      const Color(0xFFE0524F),
      const Color(0xFFEF8A3A),
      const Color(0xFFF2C14E),
      brand,
      const Color(0xFF36A39C),
      const Color(0xFF4A78D4),
      const Color(0xFF8A5CC8),
    ];
    final hurt = bad != null && bad != 'offline';
    var open = io(sp(q, .14, .86));
    if (hurt) open *= .45;
    final done = sp(q, .95, 1),
        sway = still || bad != null ? 0.0 : math.sin(t * .9) * .6;
    filtered(canvas, dimFilter(bad), () {
      final glow = ell(150, 96, 80, 90);
      canvas.drawOval(
        glow,
        Paint()
          ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
            al(brand, .35 * done),
            al(brand, 0),
          ]),
      );
      final sh = ell(150, 210, 96, 8);
      canvas.save();
      canvas.clipRect(
        const Rect.fromLTWH(54 - 192 * .3, 202 - 16 * .6, 192 * 1.6, 16 * 2.2),
      );
      canvas.drawOval(sh, fillP(al(kBlack, .2))..maskFilter = blurF(5));
      canvas.restore();
      canvas.save();
      canvas.translate(150, 196);
      if (hurt && f.err < 1) {
        canvas.rotate(
          kf(
                kEase.transform(f.err),
                const [0, -4, 2.5, 0],
                const [0, .3, .65, 1],
              ) *
              math.pi /
              180,
        );
      }
      for (final i in _order) {
        final h = hues[i];
        final closed = -6 + i * 1.6, wide = -60 + i * 20.0;
        final e = io(sp(open, 0, 1));
        final a = lerp(closed, wide, e) + sway,
            lift = i == 3 ? 26 * back(done) : 0.0;
        canvas.save();
        canvas.rotate(double.parse(a.toStringAsFixed(2)) * math.pi / 180);
        canvas.translate(0, double.parse((-lift).toStringAsFixed(2)));
        filterChain(canvas, hurt ? const [('saturate', .25)] : const [], () {
          canvas.drawRRect(
            rrect(-15, -152, 34, 168, 6),
            fillP(al(kBlack, .14)),
          );
          canvas.drawRRect(
            rrect(-17, -156, 34, 168, 6),
            fillP(const Color(0xFFFDFBF7)),
          );
          const cb = Rect.fromLTWH(-17, -156, 34, 168);
          canvas.drawRRect(
            rrect(-17, -156, 34, 168, 6),
            Paint()
              ..shader = boxLinear(
                cb,
                Offset.zero,
                const Offset(1, 0),
                [al(kWhite, 0), al(kBlack, 0), al(kBlack, .08)],
                const [0, .85, 1],
              ),
          );
          canvas.drawRRect(
            rrect(-13, -151, 26, 32, 3),
            fillP(mx(h, 68, kBlack)),
          );
          canvas.drawRRect(rrect(-13, -116, 26, 32, 3), fillP(h));
          canvas.drawRRect(
            rrect(-13, -81, 26, 32, 3),
            fillP(mx(h, 45, kWhite)),
          );
          canvas.drawRRect(
            rrect(-10, -40, 20, 2.6, 1),
            fillP(const Color(0xFFB9B3A8)),
          );
          canvas.drawRRect(
            rrect(-10, -34, 13, 2.6, 1),
            fillP(const Color(0xFFD3CEC5)),
          );
          canvas.drawCircle(Offset.zero, 5, fillP(const Color(0xFFECE7DD)));
          if (i == 3 && done > 0) {
            group(canvas, done, () {
              canvas.drawCircle(const Offset(0, -100), 9, fillP(kWhite));
              canvas.drawPath(
                svgPath('M-4.2 -100l3 3 5.6-6'),
                roundP(brand, 2.6, roundJoin: true),
              );
            });
          }
        }, opacity: i == 3 ? 1 : 1 - .25 * done);
        canvas.restore();
      }
      // the light that runs across the deck while sending (soft-light over the cards)
      final hold = sp(q, .86, .9) * (1 - sp(q, .94, .97));
      if (hold > 0) {
        final r = Rect.fromLTWH(
          -120 + 200 * (still ? .5 : (t * .8) % 1),
          -170,
          40,
          190,
        );
        canvas.drawRect(
          r,
          Paint()
            ..blendMode = BlendMode.softLight
            ..shader = boxLinear(
              r,
              Offset.zero,
              const Offset(1, 0),
              [al(kWhite, 0), al(kWhite, .7 * hold), al(kWhite, 0)],
              const [0, .5, 1],
            ),
        );
      }
      final rv = ell(0, 0, 6.5, 6.5);
      canvas.drawOval(
        rv,
        Paint()
          ..shader = boxRadial(
            rv,
            const Offset(.35, .35),
            .7,
            const [Color(0xFFF6E2B0), Color(0xFFC9A45C), Color(0xFF8A6A2E)],
            const [0, .6, 1],
          ),
      );
      canvas.drawCircle(Offset.zero, 2.2, fillP(const Color(0xFF6E5222)));
      canvas.restore();
      okTag1(canvas, f, 'Picked', 234, 30, done);
      errTag1(canvas, f, 234, 30, pop: popOf(f, errorMs));
    });
  }
}
