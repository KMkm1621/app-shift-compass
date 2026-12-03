import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/fonts.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../games/scene_kit.dart';

/// heroes/motifs/news-2.js `news-spread`: an issue open on the table, a photo spread on the right, a
/// column with a drop cap on the left. Each field turns a page; sending, the silk ribbon lifts out of
/// the spine; when you are in it lies down the gutter and a line of the column is marked. An error:
/// the turning page falls back and a red corner folds. Offline: grey.
class NewsSpreadHero extends AuVectorHero {
  const NewsSpreadHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const double _t = 50, _b = 180, _l = 36, _m = 150, _r = 264;
  static const _ink = Color(0xFF2B2622);

  static void _lines(
    Canvas canvas,
    double x0,
    double x1,
    double y0,
    int n, [
    double gap = 7.5,
    double w = 1.6,
  ]) {
    final p = roundP(al(_ink, .28), w);
    for (var i = 0; i < n; i++) {
      final x = double.parse(
        (x1 - (i % 4 == 3 ? (x1 - x0) * .35 : 0)).toStringAsFixed(1),
      );
      canvas.drawPath(svgPath('M$x0 ${y0 + i * gap}H$x'), p);
    }
  }

  void _photo(Canvas canvas, int k, Color P) {
    final sky = const [
      Color(0xFFF4C9A2),
      Color(0xFFB9D7E8),
      Color(0xFFE8D8F0),
    ][k];
    final land = [
      mx(P, 55, const Color(0xFF3A2A28)),
      const Color(0xFF2F6B5A),
      mx(P, 40, const Color(0xFF5A4A7A)),
    ][k];
    canvas.drawRRect(rrect(_m + 14, _t + 14, 86, 72, 2), fillP(sky));
    canvas.drawCircle(
      const Offset(_m + 74, _t + 38),
      10,
      fillP(al(const Color(0xFFFFF6DC), .9)),
    );
    canvas.drawPath(
      svgPath(
        'M${_m + 14} ${_t + 70}Q${_m + 40} ${_t + 44} ${_m + 62} ${_t + 62}T${_m + 100} ${_t + 56}V${_t + 86}H${_m + 14}Z',
      ),
      fillP(land),
    );
    canvas.drawPath(
      svgPath(
        'M${_m + 14} ${_t + 78}Q${_m + 50} ${_t + 66} ${_m + 100} ${_t + 76}V${_t + 86}H${_m + 14}Z',
      ),
      fillP(al(land, .7)),
    );
    _lines(canvas, _m + 14, _m + 100, _t + 98, 4, 7);
  }

  /// A page lifting at the spine and swinging over (its free edge's x, a curl that peaks midway).
  static String _page(double f) {
    final xe = _m + (_r - _m) * math.cos(math.pi * f),
        lift = 16 * math.sin(math.pi * f);
    final bow = 22 * math.sin(math.pi * f) * (f < .5 ? 1 : -1);
    String g(double x) => x.toStringAsFixed(2);
    final cx = g(_m + (xe - _m) * .55 + bow * .3);
    return 'M$_m ${_t}Q$cx ${g(_t - lift * 1.2)} ${g(xe)} ${g(_t - lift)}L${g(xe)} ${g(_b - lift * .6)}Q$cx ${g(_b - lift * .4)} $_m ${_b}Z';
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, bad = f.state;
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .1), ('brightness', .97)])
          : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          final p = kEase.transform(f.err);
          const o = [0.0, .3, .65, 1.0];
          canvas.translate(150, 190);
          canvas.rotate(kf(p, const [0, -1, .6, 0], o) * math.pi / 180);
          canvas.translate(0, kf(p, const [0, 2, 0, 0], o));
          canvas.translate(-150, -190);
        }
        canvas.drawOval(ell(150, _b + 18, 134, 10), fillP(al(kBlack, .16)));
        canvas.drawPath(
          svgPath(
            'M${_l - 4} ${_b + 2}L${_l - 2} ${_t + 6}H${_m}V${_b + 8}Q${_m - 50} ${_b + 2} ${_l - 4} ${_b + 6}Z',
          ),
          fillP(const Color(0xFFE7DFCF)),
        );
        canvas.drawPath(
          svgPath(
            'M${_r + 4} ${_b + 2}L${_r + 2} ${_t + 6}H${_m}V${_b + 8}Q${_m + 50} ${_b + 2} ${_r + 4} ${_b + 6}Z',
          ),
          fillP(const Color(0xFFE2D9C8)),
        );
        canvas.drawPath(
          svgPath(
            'M${_l - 4} ${_b + 2}Q${_m - 50} ${_b - 2} $_m ${_b + 4}Q${_m + 50} ${_b - 2} ${_r + 4} ${_b + 2}',
          ),
          strokeP(const Color(0xFFCBBFA8), 1),
        );
        const lp = Rect.fromLTWH(_l, _t, _m - _l, _b - _t),
            rp = Rect.fromLTWH(_m, _t, _r - _m, _b - _t);
        canvas.drawRect(lp, fillP(const Color(0xFFFBF8F1)));
        canvas.drawRect(
          lp,
          Paint()
            ..shader = boxLinear(
              lp,
              Offset.zero,
              const Offset(1, 0),
              [al(kBlack, 0), al(kBlack, .05), al(kBlack, .16)],
              const [0, .8, 1],
            ),
        );
        canvas.drawRect(rp, fillP(const Color(0xFFFBF8F1)));
        // two turns while the form fills, their photos changing underneath
        final n = along(steps(q), const [0, 1, 1, 2, 2]);
        var k = math.min(1, n.floor());
        var fr = n - k;
        if (n >= 2) {
          k = 2;
          fr = 0;
        }
        if (bad != null) {
          k = math.min(2, n.floor());
          fr = 0;
        }
        canvas.save();
        canvas.clipRect(rp);
        _photo(canvas, math.min(2, k + (fr > .5 ? 1 : 0)), P);
        canvas.restore();
        canvas.drawRect(
          rp,
          Paint()
            ..shader = boxLinear(
              rp,
              Offset.zero,
              const Offset(1, 0),
              [al(kBlack, .16), al(kBlack, .05), al(kBlack, 0)],
              const [0, .2, 1],
            ),
        );
        svgText(
          canvas,
          'A',
          x: _l + 12,
          y: _t + 30,
          color: mx(P, 85, _ink),
          style: AuFonts.display(
            'serif',
            size: 30,
            weight: 700,
            color: mx(P, 85, _ink),
          ),
        );
        _lines(canvas, _l + 36, _m - 12, _t + 14, 3);
        _lines(canvas, _l + 12, _m - 12, _t + 38, 12);
        final mw = bad != null
            ? 0.0
            : double.parse(
                ((_m - 22 - _l) * eo(sp(q, .965, 1))).toStringAsFixed(1),
              );
        if (mw > 0) {
          canvas.drawRRect(
            rrect(_l + 10, _t + 79, mw, 7, 2),
            fillP(al(mx(C.accent, 35, const Color(0xFFFFE27A)), .85)),
          );
        }
        if (bad != null && bad != 'offline') {
          canvas.drawPath(
            svgPath('M$_r ${_b - 22}L${_r - 22} ${_b}H${_r}Z'),
            fillP(C.error),
          );
        }
        if (fr > .002) {
          final d = svgPath(_page(io(fr)));
          canvas.drawPath(
            d,
            fillP(fr > .5 ? const Color(0xFFF3EEE3) : const Color(0xFFFFFDF8)),
          );
          canvas.save();
          canvas.translate(4, 6);
          canvas.drawPath(d, fillP(al(kBlack, .12 * math.sin(math.pi * fr))));
          canvas.restore();
          canvas.drawPath(d, strokeP(const Color(0xFFD6CBB4), 1));
        }
        // the ribbon: lifts out of the spine while sending, lies down the gutter when you are in
        final up = bad != null ? 0.0 : eo(sp(q, .86, .9)),
            lay = bad != null ? 0.0 : io(sp(q, .93, .985));
        const topY = _t - 4;
        final endY = topY - 30 * up * (1 - lay) + (_b + 14 - topY) * lay,
            swing = (1 - lay) * 26 * up;
        if (up > .01) {
          String g(double x) => x.toStringAsFixed(1);
          canvas.drawPath(
            svgPath(
              'M$_m ${topY}Q${g(_m + swing)} ${g(topY - 20 * up * (1 - lay) + (endY - topY) * .4)} ${g(_m + swing * .6 + 6 * lay)} ${g(endY)}',
            ),
            strokeP(P, 5),
          );
          final ex = _m + swing * .6 + 6 * lay;
          canvas.drawPath(
            svgPath(
              'M${g(ex - 2.5)} ${g(endY)}L${g(ex + 2.5)} ${g(endY)}L${g(ex + 2.5)} ${g(endY + 7)}L${g(ex)} ${g(endY + 4)}L${g(ex - 2.5)} ${g(endY + 7)}Z',
            ),
            fillP(P),
          );
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Saved', bad != null ? 0 : sp(q, .97, 1), 22);
    errTag2(
      canvas,
      f,
      kErr2,
      22,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
