import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/games-2.js `games-fort`: an island of seven hex tiles in a fogged sea, your keep in
/// the middle. Each field lifts the fog off the next tile (forest, fields, quarry, mill, village,
/// watchtower) and its building rises; sending, the banner climbs the keep's pole; when you are in it
/// unfurls in the brand colour and your border lights around the island. An error rolls the fog back
/// over the last tiles and the banner drops. Offline: grey.
class GamesFortHero extends AuVectorHero {
  const GamesFortHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _r = 38,
      _syk = .6,
      _cx = 150,
      _cy = 108,
      _dep = 13,
      _k = 1.25;
  static const _ax = [
    (0, 0),
    (1, -1),
    (1, 0),
    (0, 1),
    (-1, 1),
    (-1, 0),
    (0, -1),
  ];
  static const _order = [6, 1, 2, 3, 4, 5];
  static const _words = {
    'wrong': 'Not quite',
    'invalid': 'Check that',
    'code': 'Wrong code',
    'locked': 'Locked',
    'failed': 'Try again',
    'offline': 'Offline',
  };

  static Offset _ctr((int, int) a) => Offset(
    _cx + _r * 1.5 * a.$1,
    _cy + _r * math.sqrt(3) * (a.$2 + a.$1 / 2) * _syk,
  );
  static String _f2(double x) => x.toStringAsFixed(2);
  static final String _h6 = () {
    const r = _r - 1;
    final pts = [
      for (var i = 0; i < 6; i++)
        '${_f2(r * math.cos(math.pi / 3 * i))} ${_f2(r * math.sin(math.pi / 3 * i) * _syk)}',
    ];
    return 'M${pts.join('L')}Z';
  }();
  static final String _side = () {
    const r = _r - 1;
    final y = _f2(r * .866 * _syk), yd = _f2(r * .866 * _syk + _dep);
    return 'M${-r} 0L${-r / 2} ${y}L${r / 2} ${y}L$r 0V${_dep}L${r / 2} ${yd}L${-r / 2} ${yd}L${-r} ${_dep}Z';
  }();
  static final String _edge = () {
    const r = _r - 1;
    return 'M${-r} 0L${-r / 2} ${_f2(-r * .866 * _syk)}H${r / 2}';
  }();
  // the tiles back to front (a stable sort on y, as the JS's)
  static final List<(int, Offset)> _tiles = () {
    final l = [for (var i = 0; i < 7; i++) (i, _ctr(_ax[i]))];
    l.sort((m, n) {
      final d = m.$2.dy.compareTo(n.$2.dy);
      return d != 0 ? d : m.$1.compareTo(n.$1);
    });
    return l;
  }();

  static void _tree(Canvas canvas, double x, double y, [double s = 1]) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(s);
    canvas.drawRect(
      const Rect.fromLTWH(-1, -2, 2, 4),
      fillP(const Color(0xFF5B3A22)),
    );
    canvas.drawPath(svgPath('M0-15L6-2H-6Z'), fillP(const Color(0xFF2F6B3E)));
    canvas.drawPath(svgPath('M0-15L6-2H0Z'), fillP(const Color(0xFF245632)));
    canvas.restore();
  }

  static void _house(Canvas canvas, double x, double y, Color roof) {
    canvas.save();
    canvas.translate(x, y);
    canvas.drawPath(svgPath('M-6 0V-7H6V0Z'), fillP(const Color(0xFFEFE2C8)));
    canvas.drawPath(svgPath('M1-7H6V0H1Z'), fillP(const Color(0xFFD5C3A1)));
    canvas.drawPath(svgPath('M-7.5-6.5L-2-12.5H4L7.5-6.5Z'), fillP(roof));
    canvas.drawPath(
      svgPath('M-7.5-6.5L-2-12.5L1-6.5Z'),
      fillP(mx(roof, 75, kWhite)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-3.5, -5, 2.4, 2.6),
      fillP(const Color(0xFFFFD27A)),
    );
    canvas.restore();
  }

  static void _terrain(Canvas canvas, int i, Color roof) {
    switch (i) {
      case 1:
        _tree(canvas, -10, 2);
        _tree(canvas, 2, -4, 1.15);
        _tree(canvas, 10, 5, .9);
        _tree(canvas, -2, 8, .8);
      case 2:
        canvas.drawPath(
          svgPath('M-16 -2L4 -10M-12 4L10 -5M-6 9L15 1'),
          roundP(const Color(0xFFC99A3C), 2.2),
        );
        canvas.save();
        canvas.translate(9, -3);
        canvas.drawRRect(
          rrect(-3, -10, 6, 10, 2),
          fillP(const Color(0xFFE8C46A)),
        );
        canvas.drawPath(
          svgPath('M-3-10Q0-14 3-10Z'),
          fillP(const Color(0xFFD6AD4A)),
        );
        canvas.restore();
      case 3:
        canvas.drawPath(
          svgPath('M-14 4L-6-6L2 2L8-4L14 4Z'),
          fillP(const Color(0xFF9AA0A6)),
        );
        canvas.drawPath(
          svgPath('M-6-6L2 2L-2 4Z'),
          fillP(const Color(0xFF7D838A)),
        );
        canvas.drawRRect(rrect(2, -1, 8, 5, 1), fillP(const Color(0xFFB3B8BE)));
      case 4:
        canvas.drawPath(
          svgPath('M-20 -6Q-6 2 4 -2T20 4'),
          roundP(const Color(0xFF5AB0D8), 5),
        );
        canvas.drawPath(
          svgPath('M-18 -6Q-6 1 4 -3'),
          strokeP(al(kWhite, .5), 1.2),
        );
        canvas.save();
        canvas.translate(8, -6);
        canvas.drawRect(
          const Rect.fromLTWH(-5, -9, 10, 9),
          fillP(const Color(0xFFD9C7A4)),
        );
        canvas.drawPath(svgPath('M-6-9L0-14L6-9Z'), fillP(roof));
        canvas.drawCircle(
          const Offset(-7, -4),
          5,
          strokeP(const Color(0xFF6B4A2E), 1.6),
        );
        canvas.drawPath(
          svgPath('M-12-4H-2M-7-9V1'),
          strokeP(const Color(0xFF6B4A2E), 1.2),
        );
        canvas.restore();
      case 5:
        _house(canvas, -8, 2, roof);
        _house(canvas, 6, -3, roof);
        _house(canvas, 5, 9, roof);
      case 6:
        canvas.save();
        canvas.translate(0, 4);
        canvas.drawPath(
          svgPath('M-5 0V-22H5V0Z'),
          fillP(const Color(0xFFC9C2B6)),
        );
        canvas.drawPath(
          svgPath('M1-22H5V0H1Z'),
          fillP(const Color(0xFFA9A196)),
        );
        canvas.drawPath(
          svgPath('M-7-22V-27H-4V-25H-1V-27H1V-25H4V-27H7V-22Z'),
          fillP(const Color(0xFFD8D1C5)),
        );
        canvas.drawPath(svgPath('M-6.5-27L0-35L6.5-27Z'), fillP(roof));
        canvas.drawRRect(
          rrect(-1.5, -17, 3, 5, 1.5),
          fillP(const Color(0xFF3B3A46)),
        );
        canvas.restore();
    }
  }

  void _keep(Canvas canvas, AuHeroFrame f, double up, double unf) {
    final P = f.colors.primary, t = f.t, still = t == 0;
    canvas.save();
    canvas.scale(_k);
    canvas.drawOval(ell(0, 6, 18, 5), fillP(al(kBlack, .15)));
    canvas.drawPath(
      svgPath('M-14 4V-12H14V4Z'),
      fillP(const Color(0xFFD8D1C5)),
    );
    canvas.drawPath(svgPath('M2-12H14V4H2Z'), fillP(const Color(0xFFB9B1A5)));
    canvas.drawPath(
      svgPath(
        'M-16-12V-18H-12V-15H-8V-18H-4V-15H0V-18H4V-15H8V-18H12V-15H16V-12Z',
      ),
      fillP(const Color(0xFFE6DFD3)),
    );
    canvas.drawPath(
      svgPath('M-4 4V-4Q0-8 4-4V4Z'),
      fillP(const Color(0xFF4A3324)),
    );
    canvas.drawPath(
      svgPath('M-6-18V-30H6V-18Z'),
      fillP(const Color(0xFFCFC8BB)),
    );
    canvas.drawPath(svgPath('M1-30H6V-18H1Z'), fillP(const Color(0xFFABA395)));
    canvas.drawPath(
      svgPath('M-8-30V-34H8V-30Z'),
      fillP(const Color(0xFFE6DFD3)),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-.9, -62, 1.8, 30),
      fillP(const Color(0xFF5B4636)),
    );
    canvas.drawCircle(const Offset(0, -63), 2, fillP(const Color(0xFFF2C94C)));
    // the banner
    final y0 = -36 - 24 * up,
        w = 4 + 24 * unf,
        wv = (still ? 0 : math.sin(t * 4) * 1.6) * unf;
    String g(double x) => x.toStringAsFixed(1);
    final d =
        'M1 ${y0}C${g(1 + w * .35)} ${g(y0 - 2 + wv)} ${g(1 + w * .7)} ${g(y0 + 2 - wv)} ${g(1 + w)} ${g(y0 + 1)}'
        'L${g(1 + w - 3 * unf)} ${g(y0 + 6)}L${g(1 + w)} ${g(y0 + 11)}'
        'C${g(1 + w * .7)} ${g(y0 + 12 + wv)} ${g(1 + w * .35)} ${g(y0 + 9 - wv)} 1 ${g(y0 + 11)}Z';
    final fo = math.min(1.0, up * 4 + unf);
    if (fo > 0) {
      final path = svgPath(d);
      canvas.drawPath(
        path,
        Paint()
          ..shader = boxLinear(
            tightBounds([path]),
            Offset.zero,
            const Offset(1, 0),
            [al(mx(P, 85, kWhite), fo), al(mx(P, 80, kBlack), fo)],
          ),
      );
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final roof = mx(P, 80, const Color(0xFF7A2E14));
    var n = along(steps(q), const [0, 1, 3, 4, 6]);
    if (bad != null) n = math.max(0, math.min(6.0, n).floor() - 2).toDouble();
    final up = bad != null
        ? 0.0
        : .55 * eo(sp(q, .86, .9)) + .45 * io(sp(q, .93, .975));
    final unf = bad != null ? 0.0 : eo(sp(q, .955, 1));
    final bd = bad != null ? 0.0 : sp(q, .965, 1);

    final glow = ell(150, 118, 150, 90);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(P, .4 * bd),
          al(P, 0),
        ]),
    );
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .12), ('brightness', .92)])
          : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          final p = kEase.transform(f.err);
          const o = [0.0, .3, .65, 1.0];
          canvas.translate(150, 130);
          canvas.translate(0, kf(p, const [0, 3, -1, 0], o));
          canvas.rotate(kf(p, const [0, -1, .6, 0], o) * math.pi / 180);
          canvas.translate(-150, -130);
        }
        final sea = ell(150, 128, 146, 78);
        canvas.drawOval(
          sea,
          Paint()
            ..shader = boxRadial(sea, const Offset(.5, .45), .55, [
              mx(P, 12, const Color(0xFF2C6F86)),
              mx(P, 8, const Color(0xFF173F52)),
            ]),
        );
        canvas.drawOval(sea, strokeP(al(kWhite, .12), 1.5));
        for (final (i, d) in const [
          'M26 150q6-3 12 0t12 0',
          'M250 104q6-3 12 0t12 0',
          'M240 176q6-3 12 0',
          'M40 92q6-3 12 0',
        ].indexed) {
          canvas.save();
          canvas.translate(
            still
                ? 0
                : double.parse(
                    (math.sin(t * .8 + i * 1.7) * 3).toStringAsFixed(2),
                  ),
            0,
          );
          canvas.drawPath(svgPath(d), roundP(al(kWhite, .22), 1.3));
          canvas.restore();
        }
        canvas.drawOval(ell(150, _cy + 22, 118, 58), fillP(al(kBlack, .24)));
        if (bd > 0) {
          canvas.drawPath(
            svgTrim(
              Path()..addOval(ell(150, _cy + 20, 128, 66)),
              double.parse(bd.toStringAsFixed(4)),
            ),
            strokeP(al(P, math.min(1, bd * 3)), 3),
          );
        }
        for (final (i, c) in _tiles) {
          canvas.save();
          canvas.translate(
            double.parse(c.dx.toStringAsFixed(2)),
            double.parse(c.dy.toStringAsFixed(2)),
          );
          final side = svgPath(_side);
          canvas.drawPath(side, fillP(const Color(0xFF7A5A3A)));
          canvas.drawPath(side, fillP(al(kBlack, .12)));
          final top = svgPath(_h6);
          canvas.drawPath(
            top,
            Paint()
              ..shader = boxLinear(
                top.getBounds(),
                Offset.zero,
                const Offset(0, 1),
                const [Color(0xFF8CC768), Color(0xFF5F9E4A)],
              ),
          );
          canvas.drawPath(svgPath(_edge), strokeP(al(kWhite, .35), 1.2));
          if (i == 0) {
            _keep(canvas, f, up, unf);
          } else {
            canvas.save();
            canvas.scale(_k);
            final k = _order.indexOf(i);
            final fr = clamp01(n - k);
            final r = back(sp(fr, .3, 1));
            group(canvas, sp(fr, .25, .5), () {
              canvas.save();
              canvas.scale(
                1,
                double.parse(math.max(.01, r).toStringAsFixed(3)),
              );
              _terrain(canvas, i, roof);
              canvas.restore();
            });
            group(canvas, 1 - io(fr), () {
              canvas.save();
              canvas.translate(
                still
                    ? 0
                    : double.parse(
                        (math.sin(t * .5 + i) * 2).toStringAsFixed(2),
                      ),
                double.parse((-16 * eo(fr)).toStringAsFixed(2)),
              );
              canvas.scale(double.parse((1 + .25 * fr).toStringAsFixed(3)));
              for (final (x, y, rr) in const [
                (-14.0, -2.0, 13.0),
                (0.0, -8.0, 15.0),
                (13.0, -1.0, 12.0),
                (2.0, 5.0, 13.0),
              ]) {
                final e = ell(x, y, rr, rr * .62);
                canvas.drawOval(
                  e,
                  Paint()
                    ..shader = boxRadial(e, const Offset(.45, .35), .5, const [
                      Color(0xFFF4F7F8),
                      Color(0xFFC9D3D8),
                    ]),
                );
              }
              canvas.restore();
            });
            canvas.restore();
          }
          canvas.restore();
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Claimed', bad != null ? 0 : sp(q, .96, 1), 20);
    errTag2(
      canvas,
      f,
      _words,
      20,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
