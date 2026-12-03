import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';
import 'turbulence.dart';

/// heroes/motifs/design-2.js `design-sketch`: a spiral sketchbook on the desk and a pencil. Each field
/// adds a pass of the drawing (the construction guides, the line, the hatching, the watercolour wash);
/// sending, the pencil lifts to the corner; when you are in it signs the page and the wash blooms. An
/// error snaps the pencil's point and the last line goes red. Offline: grey.
class DesignSketchHero extends AuVectorHero {
  const DesignSketchHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _ink = Color(0xFF2A2622);
  static const _body =
      'M104 150C90 150 84 136 86 122C88 106 100 94 120 92H170C190 94 202 106 204 122C206 136 200 150 186 150Z';
  static const _line =
      '${_body}M108 92Q112 78 145 76Q178 78 182 92M140 76Q140 66 145 64Q150 66 150 76M86 118Q66 112 62 96Q60 90 66 88M204 106Q228 106 228 124Q228 142 202 140';
  static const _sign =
      'M206 176C210 168 214 168 213 176C212 183 218 170 222 172C225 174 221 180 226 178C229 177 232 172 236 174';
  static final String _hatch = () {
    final r = rnd(7);
    final b = StringBuffer();
    for (var i = 0; i < 12; i++) {
      final x = 160 + i * 3.4, y0 = 100 + r() * 6, y1 = 146 - r() * 4;
      b.write(
        'M${x.toStringAsFixed(1)} ${y0.toStringAsFixed(1)}L${(x + 8).toStringAsFixed(1)} ${y1.toStringAsFixed(1)}',
      );
    }
    return b.toString();
  }();

  /// The wash through its filter (`feTurbulence fractalNoise .05 × 2 octaves, seed 3` →
  /// `feDisplacementMap scale 7` on the alpha channel, both axes): the displaced body and highlight as
  /// pixel runs in the wash's own space (the noise is fixed there, so this is computed once).
  static final (Path, Path) _washed = () {
    final noise = SvgTurbulence(3);
    final body = svgPath(_body);
    const step = .5;
    final bodyP = Path(), hiP = Path();
    // the filter region: the group's box (86..204 × 92..150) grown 20 % each side
    const l = 86 - 118 * .2,
        t = 92 - 58 * .2,
        r = 204 + 118 * .2,
        b = 150 + 58 * .2;
    for (var y = t; y < b; y += step) {
      double? bs, hs;
      for (var x = l; x <= r; x += step) {
        final a = noise.fractal(3, x + step / 2, y + step / 2, .05, 2);
        final d = 7 * (a - .5);
        final sx = x + step / 2 + d, sy = y + step / 2 + d;
        final inB = x < r && body.contains(Offset(sx, sy));
        final ex = (sx - 128) / 22, ey = (sy - 110) / 10;
        final inH = x < r && ex * ex + ey * ey <= 1;
        final inAny = inB || inH;
        if (inAny && bs == null) bs = x;
        if (!inAny && bs != null) {
          bodyP.addRect(Rect.fromLTRB(bs, y, x, y + step));
          bs = null;
        }
        if (inH && hs == null) hs = x;
        if (!inH && hs != null) {
          hiP.addRect(Rect.fromLTRB(hs, y, x, y + step));
          hs = null;
        }
      }
    }
    return (bodyP, hiP);
  }();

  static Offset _rot(Offset p) {
    const a = -3 * math.pi / 180, cx = 150.0, cy = 110.0;
    return Offset(
      cx + (p.dx - cx) * math.cos(a) - (p.dy - cy) * math.sin(a),
      cy + (p.dx - cx) * math.sin(a) + (p.dy - cy) * math.cos(a),
    );
  }

  static Offset _at(String d, double k) {
    final ms = svgPath(d).computeMetrics().toList();
    final total = ms.fold(0.0, (s, m) => s + m.length);
    var left = total * k;
    for (final m in ms) {
      if (left <= m.length) return m.getTangentForOffset(left)!.position;
      left -= m.length;
    }
    final m = ms.last;
    return m.getTangentForOffset(m.length)!.position;
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final hurt = bad != null && bad != 'offline';
    var e = steps(q);
    if (hurt) e = math.max(0, e.floor() - .02);
    final g = sp(e, 0, 1), ln = sp(e, 1, 2), ht = sp(e, 2, 3), ws = sp(e, 3, 4);
    final bloom = bad != null ? 0.0 : sp(q, .96, 1);
    final sg = bad != null ? 0.0 : io(sp(q, .93, .985));
    final glow = ell(150, 110, 140, 100);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(P, .28 * bloom),
          al(P, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline' ? cssFilter(const [('saturate', .1)]) : null,
      () {
        canvas.drawOval(ell(152, 204, 112, 9), fillP(al(kBlack, .16)));
        canvas.save();
        canvas.translate(150, 110);
        canvas.rotate(-3 * math.pi / 180);
        canvas.translate(-150, -110);
        canvas.drawRRect(
          rrect(44, 30, 212, 170, 6),
          fillP(mx(P, 60, const Color(0xFF3A2A22))),
        );
        const page = Rect.fromLTWH(48, 28, 204, 166);
        canvas.drawRRect(
          rrect(48, 28, 204, 166, 4),
          Paint()
            ..shader = boxLinear(page, Offset.zero, const Offset(0, 1), const [
              Color(0xFFFFFDF7),
              Color(0xFFF2EDE2),
            ]),
        );
        canvas.drawRRect(
          rrect(48, 28, 204, 166, 4),
          strokeP(al(kBlack, .08), 1),
        );
        canvas.drawPath(svgPath('M52 190H248'), strokeP(al(kBlack, .06), 3));
        for (var i = 0; i < 13; i++) {
          canvas.save();
          canvas.translate(62 + i * 14.6, 28);
          canvas.drawRRect(rrect(-3, -2, 6, 8, 3), fillP(al(kBlack, .18)));
          canvas.drawPath(
            svgPath('M0 4V-6Q0-10 4-10'),
            roundP(const Color(0xFF9AA0A8), 2.4),
          );
          canvas.restore();
        }
        // the construction guides
        final go = .75 * g * (1 - .5 * ws);
        if (go > 0) {
          final gp = strokeP(al(const Color(0xFF8A93A0), go), 1);
          // an <ellipse>'s outline starts at its right-most point and runs clockwise, as addOval's does
          canvas.drawPath(
            dashPath(Path()..addOval(ell(145, 121, 60, 30)), const [3, 3]),
            gp,
          );
          canvas.drawPath(
            dashPath(svgPath('M60 121H230M145 60V160'), const [3, 3]),
            gp,
          );
          canvas.drawPath(
            dashPath(Path()..addOval(ell(145, 78, 38, 6)), const [3, 3]),
            gp,
          );
        }
        // the watercolour wash
        final wo = .8 * ws + .2 * bloom;
        if (wo > 0) {
          final (bodyP, hiP) = _washed;
          canvas.save();
          canvas.translate(145, 121);
          canvas.scale(
            double.parse((.85 + .15 * ws + .04 * bloom).toStringAsFixed(3)),
          );
          canvas.translate(-145, -121);
          canvas.saveLayer(
            null,
            Paint()
              ..color = Color.fromRGBO(0, 0, 0, wo)
              ..imageFilter = ui.ImageFilter.blur(sigmaX: .6, sigmaY: .6),
          );
          canvas.drawPath(bodyP, fillP(al(P, .55))..isAntiAlias = false);
          canvas.drawPath(hiP, fillP(al(kWhite, .5))..isAntiAlias = false);
          canvas.restore();
          canvas.restore();
        }
        if (ht > 0) {
          canvas.save();
          canvas.clipPath(svgPath(_body));
          canvas.drawPath(
            dashTrim(svgPath(_hatch), double.parse(ht.toStringAsFixed(4))),
            roundP(al(_ink, .5), 1.1),
          );
          canvas.restore();
        }
        if (ln > 0) {
          canvas.drawPath(
            dashTrim(svgPath(_line), double.parse(ln.toStringAsFixed(4))),
            roundP(hurt ? C.error : _ink, 2.4, roundJoin: true),
          );
        }
        if (ht > 0) {
          canvas.drawOval(ell(145, 156, 64, 5), fillP(al(_ink, .12 * ht)));
        }
        if (sg > 0) {
          canvas.drawPath(
            svgTrim(svgPath(_sign), double.parse(sg.toStringAsFixed(4))),
            roundP(_ink, 1.6),
          );
        }
        canvas.restore();
        // the pencil: rides the stroke being drawn; lifts to the corner while sending; signs when you are in
        var p = const Offset(236, 70);
        if (e > 0 && e < 1) {
          p = Offset(
            205 - 60 * math.cos(e * math.pi * 2),
            121 - 30 * math.sin(e * math.pi * 2),
          );
        } else if (e >= 1 && e < 2) {
          p = _at(_line, ln);
        } else if (e >= 2 && e < 3) {
          p = Offset(164 + 40 * ht, 100 + 46 * ((ht * 6) % 1));
        } else if (e >= 3 && e < 4) {
          p = Offset(110 + 80 * ws, 96 + 50 * math.sin(ws * 9).abs());
        } else if (e >= 4) {
          p = const Offset(212, 150);
        }
        if (bad == null && q > .86) {
          p = sg > 0 ? _at(_sign, sg) : const Offset(206, 160);
        }
        final lift = bad == null && q > .86 && sg <= 0
            ? 10 * eo(sp(q, .86, .9))
            : 0.0;
        final pr = _rot(p);
        final bob = still || e >= 4 || e <= 0 ? 0.0 : math.sin(t * 22) * .8;
        canvas.save();
        if (hurt && f.err < 1) {
          final k = kEase.transform(f.err);
          const o = [0.0, .3, .7, 1.0];
          canvas.translate(
            kf(k, const [0, 6, -2, 0], o),
            kf(k, const [0, -10, 2, 0], o),
          );
        }
        canvas.translate(
          double.parse(pr.dx.toStringAsFixed(2)),
          double.parse((pr.dy - lift + bob).toStringAsFixed(2)),
        );
        canvas.rotate(-38 * math.pi / 180);
        canvas.drawPath(
          svgPath('M0 0L7 -16H-7Z'),
          fillP(const Color(0xFFE9C99A)),
        );
        if (!hurt) {
          canvas.drawPath(
            svgPath('M0 0L2.6-6H-2.6Z'),
            fillP(const Color(0xFF3A3A3A)),
          );
        }
        const yb = Rect.fromLTWH(-7, -86, 14, 70);
        canvas.drawRect(
          yb,
          Paint()
            ..shader = boxLinear(
              yb,
              Offset.zero,
              const Offset(0, 1),
              const [Color(0xFFFFD84D), Color(0xFFF6B81C), Color(0xFFD08F0C)],
              const [0, .5, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M-2.3-86V-16M2.3-86V-16'),
          strokeP(al(kBlack, .12), 1),
        );
        canvas.drawRect(
          const Rect.fromLTWH(-7.5, -98, 15, 12),
          fillP(mx(P, 40, const Color(0xFFB8BCC4))),
        );
        canvas.drawPath(
          svgPath('M-7.5-94H7.5M-7.5-90H7.5'),
          strokeP(al(kBlack, .2), 1),
        );
        canvas.drawRRect(
          rrect(-7, -110, 14, 12, 3),
          fillP(const Color(0xFFF2A0A8)),
        );
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Signed', bloom, 14);
    errTag2(
      canvas,
      f,
      kErr2,
      14,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
