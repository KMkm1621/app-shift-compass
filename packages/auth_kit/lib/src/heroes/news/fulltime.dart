import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/news-2.js `news-fulltime`: a stadium clock whose face is the pitch, the minutes
/// running round it in the brand's light, and the fourth official's board beside it. Each field plays a
/// stretch of the match; sending, the board goes up with the added time; when you are in the ring
/// closes at ninety and the board flips to FT. An error: the board shows VAR and the clock stops.
class NewsFulltimeHero extends AuVectorHero {
  const NewsFulltimeHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static const double _cx = 128, _cy = 110, _r = 78;

  static String _arc(double a0, double a1, double r) {
    Offset p(double a) => Offset(_cx + r * math.sin(a), _cy - r * math.cos(a));
    final s = p(a0), e = p(a1);
    return 'M${s.dx.toStringAsFixed(2)} ${s.dy.toStringAsFixed(2)}A$r $r 0 ${a1 - a0 > math.pi ? 1 : 0} 1 ${e.dx.toStringAsFixed(2)} ${e.dy.toStringAsFixed(2)}';
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final lime = C.hl;
    final hurt = bad != null && bad != 'offline';
    // the match: 0' → 82' while the form fills, 88' while sending, 90' when you are in
    var m = 82 * sp(q, .12, .85) + 6 * eo(sp(q, .86, .9)) + 2 * sp(q, .95, 1);
    if (bad != null) m = 82 * sp(math.min(q, .85), .12, .85);
    final a = m / 90 * math.pi * 2;
    final s = bad != null ? 0.0 : sp(q, .97, 1);
    final glow = ell(_cx, _cy, 120, 110);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(lime, .45 * s),
          al(lime, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .96)])
          : null,
      () {
        canvas.save();
        if (hurt && f.err < 1) {
          final p = kEase.transform(clamp01(f.err * errorMs / 380));
          canvas.translate(
            kf(p, const [0, -5, 4, 0], const [0, .25, .55, 1]),
            0,
          );
        }
        canvas.drawOval(ell(150, 206, 110, 9), fillP(al(kBlack, .18)));
        canvas.drawRect(
          const Rect.fromLTWH(_cx - 6, _cy + _r - 6, 12, 200 - _cy - _r + 6),
          fillP(const Color(0xFF3A3E46)),
        );
        canvas.drawRect(
          const Rect.fromLTWH(_cx + 1, _cy + _r - 6, 5, 200 - _cy - _r + 6),
          fillP(const Color(0xFF24272D)),
        );
        final face = ell(_cx, _cy, _r, _r);
        canvas.drawOval(
          face,
          Paint()
            ..shader = boxLinear(face, Offset.zero, const Offset(1, 1), const [
              Color(0xFF4A4F58),
              Color(0xFF16181D),
            ]),
        );
        canvas.drawCircle(
          const Offset(_cx, _cy),
          _r - 1,
          strokeP(al(kWhite, .22), 1.4),
        );
        canvas.drawCircle(
          const Offset(_cx, _cy),
          _r - 14,
          fillP(const Color(0xFF2F8A4A)),
        );
        canvas.save();
        canvas.clipPath(Path()..addOval(ell(_cx, _cy, _r - 14, _r - 14)));
        for (var i = 0; i < 8; i++) {
          canvas.drawRect(
            Rect.fromLTWH(_cx - _r + i * 19, _cy - _r, 9.5, 2 * _r),
            fillP(const Color(0xFF3A9A55)),
          );
        }
        final ln = strokeP(al(kWhite, .8), 1.6);
        canvas.drawPath(svgPath('M$_cx ${_cy - _r}V${_cy + _r}'), ln);
        canvas.drawCircle(const Offset(_cx, _cy), 16, ln);
        canvas.drawRect(
          const Rect.fromLTWH(_cx - _r + 14, _cy - 22, 20, 44),
          ln,
        );
        canvas.drawRect(
          const Rect.fromLTWH(_cx + _r - 34, _cy - 22, 20, 44),
          ln,
        );
        canvas.drawOval(
          face,
          Paint()
            ..shader = boxRadial(face, const Offset(.5, .4), .6, [
              al(kWhite, .2),
              al(kBlack, .2),
            ]),
        );
        canvas.restore();
        canvas.drawCircle(
          const Offset(_cx, _cy),
          _r - 7,
          strokeP(al(kBlack, .35), 10),
        );
        if (m > .3) {
          final d = m >= 89.9
              ? 'M$_cx ${_cy - _r + 7}A${_r - 7} ${_r - 7} 0 1 1 ${_cx - .01} ${_cy - _r + 7}'
              : _arc(0, a, _r - 7);
          canvas.drawPath(svgPath(d), roundP(lime, 7));
        }
        if (hurt && m > .3) {
          canvas.drawPath(
            svgPath(_arc(math.max(0, a - .22), a, _r - 7)),
            roundP(const Color(0xFFE5484D), 7),
          );
        }
        for (final mm in const [0, 15, 30, 45, 60, 75]) {
          final an = mm / 90 * math.pi * 2;
          String g(double x) => x.toStringAsFixed(1);
          canvas.drawPath(
            svgPath(
              'M${g(_cx + (_r - 3) * math.sin(an))} ${g(_cy - (_r - 3) * math.cos(an))}L${g(_cx + (_r - 11) * math.sin(an))} ${g(_cy - (_r - 11) * math.cos(an))}',
            ),
            roundP(kWhite, 2.4),
          );
        }
        canvas.save();
        canvas.translate(_cx, _cy);
        canvas.rotate(
          double.parse((a * 180 / math.pi).toStringAsFixed(2)) * math.pi / 180,
        );
        canvas.drawPath(svgPath('M-2.4 8L0 -${_r - 18}L2.4 8Z'), fillP(kWhite));
        canvas.drawCircle(Offset.zero, 6, fillP(kWhite));
        canvas.drawCircle(Offset.zero, 2.6, fillP(const Color(0xFF16181D)));
        canvas.restore();
        // the board: up while sending, flips to FT when you are in; on an error it shows VAR
        final up = hurt
            ? 1.0
            : bad != null
            ? 0.0
            : eo(sp(q, .86, .9));
        final flip = bad != null ? 0.0 : sp(q, .95, .99);
        final sy = math.max(.05, math.cos(math.pi * flip).abs());
        var bo = 1.0;
        if (hurt && f.err < 1) {
          bo = kf(f.err, const [.4, 1, .5, 1, 1], const [0, .2, .4, .6, 1]);
        }
        canvas.save();
        canvas.translate(
          double.parse((246 - 4 * up).toStringAsFixed(2)),
          double.parse((176 - 56 * back(up)).toStringAsFixed(2)),
        );
        canvas.rotate(
          double.parse((14 - 14 * up).toStringAsFixed(2)) * math.pi / 180,
        );
        canvas.scale(1.18);
        group(canvas, bo, () {
          canvas.scale(1, double.parse(sy.toStringAsFixed(3)));
          canvas.drawRRect(
            rrect(-4, 22, 8, 34, 2),
            fillP(const Color(0xFF3A3E46)),
          );
          const b = Rect.fromLTWH(-36, -26, 72, 50);
          canvas.drawRRect(
            rrect(-36, -26, 72, 50, 7),
            Paint()
              ..shader = boxLinear(b, Offset.zero, const Offset(0, 1), const [
                Color(0xFF2B2F36),
                Color(0xFF111317),
              ]),
          );
          canvas.drawRRect(
            rrect(-36, -26, 72, 50, 7),
            strokeP(al(kWhite, .25), 1),
          );
          canvas.drawRRect(
            rrect(-30, -20, 60, 38, 4),
            fillP(const Color(0xFF07080A)),
          );
          final dot = fillP(al(kWhite, .06));
          for (var r = 0; r < 6; r++) {
            for (var k = 0; k < 11; k++) {
              canvas.drawCircle(Offset(-25 + k * 5.0, -15 + r * 6.0), 1.3, dot);
            }
          }
          final word = hurt
              ? 'VAR'
              : flip > .5
              ? 'FT'
              : '+3';
          final col = word == 'FT'
              ? lime
              : word == 'VAR'
              ? const Color(0xFFFFB020)
              : const Color(0xFFFF4D4D);
          final lo = .12 + .88 * math.min(1, up * 2);
          svgText(
            canvas,
            word,
            y: 9,
            anchor: 'middle',
            color: al(col, lo),
            letterSpacing: 1,
            style: AuFonts.text(
              size: word == 'VAR' ? 22 : 26,
              weight: 800,
              color: al(col, lo),
            ),
          );
        });
        canvas.restore();
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Full time', s, 16);
    errTag2(
      canvas,
      f,
      kErr2,
      16,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
