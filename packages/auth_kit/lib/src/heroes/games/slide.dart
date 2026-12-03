import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'scene_kit.dart';

/// heroes/motifs/games-2.js `games-slide`: a wooden tray of eight tiles that share one picture (dawn
/// over the hills, a balloon in the brand colour), shuffled. Each field slides a tile home; sending, the
/// last tile lifts and hovers by the gap; when you are in it drops in, the seams close and a glint runs
/// across the whole picture. An error slides a tile back out and the gap rims red. Offline: grey.
class GamesSlideHero extends AuVectorHero {
  const GamesSlideHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const double _x0 = 78, _y0 = 34, _s = 48, _t = 45;
  static Offset _cell(int k) => Offset(_x0 + (k % 3) * _s, _y0 + (k ~/ 3) * _s);

  static const _words = {
    'wrong': 'Not quite',
    'invalid': 'Check that',
    'code': 'Wrong code',
    'locked': 'Locked',
    'failed': 'Try again',
    'offline': 'Offline',
  };

  /// The shuffle (walk the gap from the corner, then play it back): the start and the moves.
  static final (List<int>, List<(int, int, int)>) _plan = () {
    final pos = [0, 1, 2, 3, 4, 5, 6, 7];
    var gap = 8;
    final hist = <(int, int, int)>[];
    for (final g in const [5, 4, 7, 6, 3, 0, 1, 4, 5]) {
      final t = pos.indexOf(g);
      hist.add((t, g, gap));
      pos[t] = gap;
      gap = g;
    }
    // moves: {t, from: to, to: from}
    final moves = [for (final (t, from, to) in hist.reversed) (t, to, from)];
    return (List<int>.of(pos), moves);
  }();

  /// The picture the tiles share (144 × 144), its sun at radius [sunR] and opacity [sunO].
  void _pic(Canvas canvas, Color P, double sunR, double sunO) {
    const sq = Rect.fromLTWH(0, 0, 144, 144);
    canvas.drawRect(
      sq,
      Paint()
        ..shader = boxLinear(
          sq,
          Offset.zero,
          const Offset(0, 1),
          [
            mx(P, 15, const Color(0xFF6F7FC4)),
            const Color(0xFFF4A07A),
            const Color(0xFFFFD59A),
          ],
          const [0, .45, .8],
        ),
    );
    canvas.drawCircle(
      const Offset(70, 74),
      40,
      fillP(al(const Color(0xFFFFE7A8), .3)),
    );
    final sun = ell(70, 74, sunR, sunR);
    group(canvas, sunO, () {
      canvas.drawOval(
        sun,
        Paint()
          ..shader = boxRadial(
            sun,
            const Offset(.5, .5),
            .5,
            const [Color(0xFFFFFDF2), Color(0xFFFFE9A8), Color(0xFFFFC861)],
            const [0, .7, 1],
          ),
      );
    });
    canvas.save();
    canvas.translate(116, 34);
    canvas.drawPath(
      svgPath('M0-22C-14-22-17-8-12 2Q-7 9-3 13H3Q7 9 12 2C17-8 14-22 0-22Z'),
      fillP(P),
    );
    canvas.drawPath(
      svgPath('M0-22C-6-22-7-8-5 2Q-3 9-1.5 13H1.5Q3 9 5 2C7-8 6-22 0-22Z'),
      fillP(al(kWhite, .85)),
    );
    canvas.drawPath(
      svgPath('M0-22C-14-22-17-8-12 2Q-10 5-8 7C-13-4-10-18 0-22Z'),
      fillP(al(kWhite, .28)),
    );
    canvas.drawPath(
      svgPath('M-3 13L-3 19M3 13L3 19'),
      strokeP(const Color(0xFF5B3A22), .9),
    );
    canvas.drawRRect(rrect(-4, 19, 8, 6, 1.2), fillP(const Color(0xFF8A5A32)));
    canvas.restore();
    group(canvas, .9, () {
      final w = fillP(kWhite);
      canvas.drawOval(ell(26, 30, 14, 4.5), w);
      canvas.drawOval(ell(20, 27, 7, 5), w);
      canvas.drawOval(ell(104, 70, 10, 3), w);
    });
    canvas.drawPath(
      svgPath('M0 92L22 70L38 82L58 62L84 88L104 74L124 84L144 72V144H0Z'),
      fillP(mx(P, 18, const Color(0xFF5B4A7A))),
    );
    canvas.drawPath(
      svgPath('M58 62L50 70L55 70L58 67L62 72L66 69Z'),
      fillP(al(kWhite, .7)),
    );
    canvas.drawPath(
      svgPath('M22 70L16 76L20 76L23 74Z'),
      fillP(al(kWhite, .6)),
    );
    canvas.drawPath(
      svgPath('M0 104Q36 88 72 100T144 96V144H0Z'),
      fillP(const Color(0xFF3F8A63)),
    );
    canvas.drawPath(
      svgPath('M0 104Q36 88 72 100T144 96'),
      strokeP(al(const Color(0xFFA8DCA0), .55), 1.5),
    );
    canvas.drawPath(
      svgPath('M30 144Q46 116 72 116Q98 116 112 144Z'),
      fillP(const Color(0xFF5CB3D3)),
    );
    group(canvas, .85, () {
      canvas.drawPath(
        svgPath('M48 128H96M54 134H90M60 140H84'),
        roundP(const Color(0xFFFFE7A8), 2.2),
      );
    });
    canvas.drawPath(
      svgPath('M0 122Q18 112 34 120L28 144H0Z'),
      fillP(const Color(0xFF2D6A4C)),
    );
    canvas.drawPath(
      svgPath('M144 118Q126 110 112 120L118 144H144Z'),
      fillP(const Color(0xFF2D6A4C)),
    );
    final tree = fillP(const Color(0xFF1F4D37));
    canvas.drawPath(svgPath('M10 124l6-18 6 18Z'), tree);
    canvas.drawPath(svgPath('M122 126l6-20 6 20Z'), tree);
    canvas.drawPath(svgPath('M132 130l5-14 5 14Z'), tree);
  }

  /// The tray's rock on an error (all.animate about 150 200): −1.6° / −3 at 30 %, 1° / 2 at 65 %.
  static (double, double) _rock(double e) {
    final p = kEase.transform(e);
    const o = [0.0, .3, .65, 1.0];
    return (kf(p, const [0, -1.6, 1, 0], o), kf(p, const [0, -3, 2, 0], o));
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final (start, moves) = _plan;
    final nm = moves.length;

    // four slides while the form fills; the fifth hovers while sending and drops in when you are in
    var done = 2 * steps(q);
    final lastF = bad != null ? 0.0 : io(sp(q, .93, .985));
    if (bad != null) {
      done = math.max(0, math.min(done, nm - 1.0).floor() - 1).toDouble();
    }
    final p = [for (final k in start) _cell(k)];
    final lift = List<double>.filled(8, 0);
    for (var i = 0; i < nm; i++) {
      final (mt, from, to) = moves[i];
      final fr = i < nm - 1
          ? clamp01(done - i)
          : (bad != null ? 0.0 : .22 * eo(sp(q, .86, .9)) + .78 * lastF);
      if (fr <= 0) continue;
      final a = _cell(from), b = _cell(to), e = i < nm - 1 ? io(fr) : fr;
      p[mt] = Offset(a.dx + (b.dx - a.dx) * e, a.dy + (b.dy - a.dy) * e);
      lift[mt] = i < nm - 1
          ? math.sin(math.pi * fr)
          : sp(q, .86, .9) * (1 - sp(q, .95, .985));
    }
    int? empty;
    for (var k = 0; k < 9; k++) {
      final g = _cell(k);
      if (!p.any((v) => (v.dx - g.dx).abs() < 24 && (v.dy - g.dy).abs() < 24)) {
        empty = k;
        break;
      }
    }
    final w = bad != null ? 0.0 : sp(q, .975, 1),
        gl = bad != null ? 0.0 : sp(q, .955, 1);
    final sunK = bad != null ? .45 : 1.0,
        tw = still ? 0.0 : math.sin(t * 1.4) * .04;
    final sunR = double.parse((24 * (1 + tw + .1 * w)).toStringAsFixed(2));

    // the glow when you are in
    final glow = ell(150, 110, 140, 105);
    canvas.drawOval(
      glow,
      Paint()
        ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
          al(C.accent, .35 * w),
          al(C.accent, 0),
        ]),
    );
    final whole = rrect(_x0 - 1, _y0 - 1, _s * 3 - 1, _s * 3 - 1, 7);
    filtered(
      canvas,
      bad == 'offline'
          ? cssFilter(const [('saturate', .15), ('brightness', .96)])
          : null,
      () {
        canvas.save();
        if (bad != null && bad != 'offline' && f.err < 1) {
          final (r, tx) = _rock(f.err);
          canvas.translate(150, 200);
          canvas.rotate(r * math.pi / 180);
          canvas.translate(tx, 0);
          canvas.translate(-150, -200);
        }
        canvas.drawOval(ell(152, 206, 96, 9), fillP(al(kBlack, .22)));
        canvas.drawPath(
          svgPath('M66 190H234L230 200Q229 203 225 203H75Q71 203 70 200Z'),
          fillP(mx(P, 30, const Color(0xFF4E321C))),
        );
        const frame = Rect.fromLTWH(66, 22, 168, 170);
        canvas.drawRRect(
          rrect(66, 22, 168, 170, 14),
          Paint()
            ..shader = boxLinear(frame, Offset.zero, const Offset(1, 1), [
              mx(P, 30, const Color(0xFFB07A4A)),
              mx(P, 30, const Color(0xFF6B4527)),
            ]),
        );
        canvas.drawRRect(
          rrect(66.8, 22.8, 166.4, 168.4, 13.4),
          strokeP(al(kWhite, .28), 1.4),
        );
        canvas.drawPath(svgPath('M80 27H220'), roundP(al(kWhite, .18), 2));
        canvas.drawPath(
          svgPath('M74 70Q120 74 150 68T228 74M74 140Q130 134 170 142T228 136'),
          strokeP(al(kBlack, .08), 1.2),
        );
        final well = rrect(_x0 - 3, _y0 - 3, _s * 3 + 3, _s * 3 + 3, 9);
        canvas.drawRRect(well, fillP(mx(P, 25, const Color(0xFF2A1A0E))));
        canvas.drawRRect(well, strokeP(al(kBlack, .35), 2));
        if (bad != null && bad != 'offline' && empty != null) {
          final g = _cell(empty);
          canvas.drawRRect(rrect(g.dx, g.dy, _t, _t, 6), strokeP(C.error, 2.4));
        }
        // the whole picture (the seams closed)
        group(canvas, w, () {
          canvas.save();
          canvas.clipRRect(whole);
          canvas.translate(_x0, _y0);
          _pic(canvas, P, sunR, sunK);
          canvas.restore();
        });
        // the tiles
        for (var k = 0; k < 8; k++) {
          final l = lift[k], s = 1 + .07 * l;
          canvas.save();
          canvas.translate(
            p[k].dx - _t * (s - 1) / 2,
            p[k].dy - 5 * l - _t * (s - 1) / 2,
          );
          canvas.scale(s);
          canvas.drawRRect(
            rrect(1, 3 + 5 * l, _t, _t, 6),
            fillP(al(kBlack, .28 + .2 * l)),
          );
          canvas.save();
          canvas.clipRRect(rrect(0, 0, _t, _t, 6));
          canvas.translate(-(k % 3) * _s, -(k ~/ 3) * _s);
          _pic(canvas, P, sunR, sunK);
          canvas.restore();
          canvas.drawRRect(
            rrect(.5, .5, _t - 1, _t - 1, 5.5),
            strokeP(al(kWhite, .55 * (1 - w)), 1),
          );
          canvas.drawPath(
            svgPath('M4 ${_t - .8}H${_t - 4}'),
            roundP(al(kBlack, .22 * (1 - w)), 1.6),
          );
          canvas.restore();
        }
        // the glint (skewed with its clip)
        final go = math.sin(math.pi * gl) * .9;
        if (go > 0) {
          canvas.save();
          canvas.skew(math.tan(-18 * math.pi / 180), 0);
          canvas.clipRRect(whole);
          final r = Rect.fromLTWH(40 + 230 * gl, _y0 - 2, 40, _s * 3);
          canvas.drawRect(
            r,
            Paint()
              ..shader = boxLinear(
                r,
                Offset.zero,
                const Offset(1, 0),
                [al(kWhite, 0), al(kWhite, .75 * go), al(kWhite, 0)],
                const [0, .5, 1],
              ),
          );
          canvas.restore();
        }
        canvas.restore();
      },
    );
    okTag2(canvas, f, 'Solved', bad != null ? 0 : sp(q, .96, 1), 14);
    errTag2(
      canvas,
      f,
      _words,
      14,
      jolt: bad == 'offline' ? 1 : clamp01(f.err * errorMs / 260),
    );
  }
}
