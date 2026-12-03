import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import 'scene_kit.dart';

/// Round 1 `px(rows, s, pal, ox, oy)`: pixel art, one rect per run of one colour (crisp edges).
void pixels(
  Canvas canvas,
  List<String> rows,
  double s,
  Map<String, Color> pal, [
  double ox = 0,
  double oy = 0,
]) {
  for (var y = 0; y < rows.length; y++) {
    final r = rows[y];
    var x = 0;
    while (x < r.length) {
      final ch = r[x];
      final c = pal[ch];
      if (ch == '.' || c == null) {
        x++;
        continue;
      }
      var n = 1;
      while (x + n < r.length && r[x + n] == ch) {
        n++;
      }
      canvas.drawRect(
        Rect.fromLTWH(ox + x * s, oy + y * s, n * s, s),
        crisp(c),
      );
      x += n;
    }
  }
}

/// `shape-rendering="crispEdges"`: no anti-aliasing.
Paint crisp(Color c) => Paint()
  ..color = c
  ..isAntiAlias = false;

/// heroes/motifs/games.js `games-climb`: a pixel level of floating ledges. The player (cap and shirt
/// in the brand colour) jumps one ledge higher per field (.34 .54 .74) and grabs the coin there; the
/// coins fill the HUD. Sending, it crouches under the star; when you are in it jumps, catches the star
/// and holds it high. An error costs a heart and the player blinks. Offline: the level greys.
class GamesClimbHero extends AuVectorHero {
  const GamesClimbHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 440;

  static const _stand = [
    '..CCC..',
    '.CCCCCB',
    '.SSSSS.',
    '.SESES.',
    '.SSSSS.',
    'STTTTTS',
    '.TLTTT.',
    '.PP.PP.',
    '.KK.KK.',
  ];
  static const _jump = [
    '..CCC..',
    '.CCCCCB',
    '.SSSSS.',
    '.SESES.',
    'SSSSSSS',
    '.TTTTT.',
    '.TLTTT.',
    'PP...PP',
    'K.....K',
  ];
  static const _crouch = [
    '.......',
    '..CCC..',
    '.CCCCCB',
    '.SSSSS.',
    '.SESES.',
    'STTTTTS',
    '.TLTTT.',
    'PPP.PPP',
    'KK...KK',
  ];
  static const _heart = [
    '.RR.RR.',
    'RHRRRRR',
    'RRRRRRR',
    '.RRRRR.',
    '..RRR..',
    '...R...',
  ];
  static const _coin = [
    '.YYYY.',
    'YWYYYO',
    'YWYYYO',
    'YWYYYO',
    'YYYYOO',
    '.OOOO.',
  ];
  static const _star = [
    '....Y....',
    '...YWY...',
    '..YWYYY..',
    'YYYYYYYYY',
    '.YYYYYYO.',
    '..YYYYO..',
    '..YYOYY..',
    '.YYO.OYY.',
    '.YO...OY.',
  ];
  static const _cloud = [
    '...WWW......',
    '..WWWWW.WW..',
    '.WWWWWWWWWW.',
    'WWWWWWWWWWWW',
    '.BBBBBBBBBB.',
  ];
  static const _gold = {
    'Y': Color(0xFFFFD23F),
    'W': Color(0xFFFFF4B8),
    'O': Color(0xFFD99400),
  };
  static const _cloudPal = {'W': Color(0xFFFFFFFF), 'B': Color(0xFFD6E3F3)};
  static const _ledges = [
    (18.0, 176.0, 70.0, true),
    (94.0, 146.0, 54.0, false),
    (156.0, 116.0, 54.0, false),
    (216.0, 86.0, 62.0, false),
  ];
  static final _stands = [
    for (final (x, y, w, _) in _ledges) Offset(x + w / 2, y),
  ];
  static final _coins = [
    for (final s in _stands.skip(1)) Offset(s.dx, s.dy - 30),
  ];
  static const _at = [.34, .54, .74];

  void _ledge(Canvas canvas, (double, double, double, bool) l) {
    final (x, y, w, ground) = l;
    final h = ground ? 210 - y : 20.0;
    canvas.drawRect(Rect.fromLTWH(x, y, w, h), crisp(const Color(0xFF9B6236)));
    canvas.drawRect(
      Rect.fromLTWH(x, y + h - 3, w, 3),
      crisp(const Color(0xFF6B3D20)),
    );
    canvas.drawRect(
      Rect.fromLTWH(x + w - 4, y + 8, 4, h - 8),
      crisp(const Color(0xFF83502B)),
    );
    for (var i = 0; i < w / 10; i++) {
      for (var j = 0; j < (h - 10) / 10; j++) {
        if ((i * 7 + j * 3) % 4 == 1) {
          canvas.drawRect(
            Rect.fromLTWH(x + 4 + i * 10 + (j % 2) * 4, y + 12 + j * 9, 3, 3),
            crisp(const Color(0xFF7A4626)),
          );
        }
      }
    }
    const g = Color(0xFF3C9546);
    canvas.drawRect(Rect.fromLTWH(x, y, w, 7), crisp(const Color(0xFF5CC45F)));
    canvas.drawRect(
      Rect.fromLTWH(x, y, w - 4, 2),
      crisp(const Color(0xFF9BE690)),
    );
    canvas.drawRect(Rect.fromLTWH(x, y + 7, w, 2), crisp(g));
    canvas.drawRect(Rect.fromLTWH(x + 6, y + 9, 3, 3), crisp(g));
    canvas.drawRect(Rect.fromLTWH(x + w - 14, y + 9, 3, 4), crisp(g));
    canvas.drawRect(Rect.fromLTWH(x + w / 2, y + 9, 3, 2), crisp(g));
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final still = t == 0;
    final P = C.primary;
    final hero = {
      'C': P,
      'B': mx(P, 62, kBlack),
      'S': const Color(0xFFF2C08C),
      'E': const Color(0xFF1D1D22),
      'T': P,
      'L': mx(P, 70, kWhite),
      'P': const Color(0xFF2E3654),
      'K': const Color(0xFF17171C),
    };
    filtered(canvas, dimFilter(bad), () {
      // the clouds drift
      for (final (i, (o, s, x, y)) in const [
        (.9, 4.0, 86.0, 58.0),
        (.75, 3.0, 20.0, 98.0),
      ].indexed) {
        canvas.save();
        canvas.translate(
          still ? 0 : (math.sin(t * .18 + i * 2) * 10).roundToDouble(),
          0,
        );
        group(canvas, o, () => pixels(canvas, _cloud, s, _cloudPal, x, y));
        canvas.restore();
      }
      canvas.save();
      canvas.clipRect(
        const Rect.fromLTRB(
          22 - 51.2,
          206 - 8.4,
          22 - 51.2 + 358.4,
          206 - 8.4 + 30.8,
        ),
      );
      canvas.drawOval(
        ell(150, 213, 128, 7),
        fillP(al(kBlack, .18))..maskFilter = blurF(4),
      );
      canvas.restore();
      for (final l in _ledges) {
        _ledge(canvas, l);
      }

      // where the player is
      var s = 0;
      var k = 0.0;
      for (var h = 0; h < 3; h++) {
        final e = sp(q, _at[h] - .1, _at[h]);
        if (e >= 1) {
          s = h + 1;
        } else {
          if (e > 0) k = e;
          break;
        }
      }
      final a = _stands[s], b = _stands[math.min(3, s + 1)];
      final x = lerp(a.dx, b.dx, k);
      var y = lerp(a.dy, b.dy, k) - 26 * math.sin(math.pi * k);
      var frame = k > 0 && k < 1 ? 1 : 0;
      final crouch = s == 3 ? sp(q, .84, .9) * (1 - sp(q, .93, .95)) : 0.0;
      final jump = s == 3 ? sp(q, .93, 1) : 0.0;
      if (crouch > .5) frame = 2;
      if (jump > 0 && jump < 1) {
        frame = 1;
        y -= 30 * math.sin(math.pi * jump);
      }
      final caught = sp(jump, .5, 1), done = sp(q, .97, 1);
      final double sy = caught > 0
          ? (y - 50).roundToDouble()
          : 30 + (still ? 0 : (math.sin(t * 2.6) * 2).roundToDouble());
      final sx = _stands[3].dx;

      // the glow under the star
      final glow = ell(sx, sy, 56, 46);
      canvas.drawOval(
        glow,
        Paint()
          ..shader = boxRadial(glow, const Offset(.5, .5), .5, [
            al(const Color(0xFFFFE680), .75 * done),
            al(const Color(0xFFFFE680), 0),
          ]),
      );
      // the coins: each spins on the spot and rises away when grabbed
      for (var i = 0; i < 3; i++) {
        final got = sp(q, _at[i], _at[i] + .05), c0 = _coins[i];
        final cy = (c0.dy - 16 * got + (still ? 0 : math.sin(t * 2 + i) * 2))
            .roundToDouble();
        final spin = still
            ? 1.0
            : math.max(
                .2,
                double.parse(math.cos(t * 2.4 + i).abs().toStringAsFixed(3)),
              );
        group(canvas, 1 - got, () {
          canvas.save();
          canvas.translate(c0.dx, cy);
          canvas.scale(spin, 1);
          pixels(canvas, _coin, 3, _gold, -9, -9);
          canvas.restore();
        });
      }
      // the star
      canvas.save();
      canvas.translate(sx, sy);
      canvas.scale(1 + .25 * done);
      pixels(
        canvas,
        _star,
        3,
        const {
          'Y': Color(0xFFFFD23F),
          'W': Color(0xFFFFFBE0),
          'O': Color(0xFFE09A00),
        },
        -13.5,
        -13.5,
      );
      canvas.restore();
      // the player (a hit blinks it: opacity .15 ↔ 1, a step back at 15 %)
      var ho = 1.0, hx = 0.0;
      if (bad != null && bad != 'offline' && f.err < 1) {
        final p = f.err;
        ho = kf(
          p,
          const [1, .15, 1, .15, 1, .15, 1],
          const [0, .15, .3, .5, .65, .82, 1],
        );
        hx = kf(p, const [0, -5, 0], const [0, .15, 1]);
      }
      canvas.save();
      canvas.translate(x.roundToDouble(), y.roundToDouble());
      group(canvas, ho, () {
        canvas.translate(hx, 0);
        pixels(canvas, [_stand, _jump, _crouch][frame], 4, hero, -14, -36);
      });
      canvas.restore();
      // the burst as the star is caught
      final bk = sp(jump, .5, 1);
      if (bk > 0 && bk < 1) {
        canvas.save();
        canvas.translate(sx, sy);
        group(canvas, 1 - bk, () {
          for (var i = 0; i < 8; i++) {
            final ang = i * 45 * math.pi / 180, d = 10 + 34 * bk;
            canvas.drawRect(
              Rect.fromLTWH(
                (math.cos(ang) * d - 2.5).roundToDouble(),
                (math.sin(ang) * d - 2.5).roundToDouble(),
                5,
                5,
              ),
              crisp(const Color(0xFFFFD23F)),
            );
          }
        });
        canvas.restore();
      }
      // the HUD: three hearts (an error empties the last) and three coins
      final hurt = bad != null && bad != 'offline';
      final empty = al(C.ink, .3);
      canvas.save();
      canvas.translate(14, 12);
      for (var i = 0; i < 3; i++) {
        canvas.save();
        canvas.translate(i * 17.0, 0);
        if (i == 2 && hurt) {
          if (f.err < 1) {
            final e = kEase.transform(clamp01(f.err * errorMs / 300));
            canvas.scale(1.5 - .5 * e);
          }
          pixels(canvas, _heart, 2, {'R': empty, 'H': empty});
        } else {
          pixels(canvas, _heart, 2, const {
            'R': Color(0xFFEF4458),
            'H': Color(0xFFFFB3BD),
          });
        }
        canvas.restore();
      }
      for (var i = 0; i < 3; i++) {
        canvas.save();
        canvas.translate(i * 17.0, 18);
        group(
          canvas,
          .28,
          () => pixels(canvas, _coin, 2, {'Y': C.ink, 'W': C.ink, 'O': C.ink}),
        );
        group(
          canvas,
          sp(q, _at[i] + .02, _at[i] + .05),
          () => pixels(canvas, _coin, 2, _gold),
        );
        canvas.restore();
      }
      canvas.restore();
      okTag1(canvas, f, 'Level up', 150, 26, done, r: 4);
      errTag1(canvas, f, 150, 26, r: 4, pop: popOf(f, errorMs));
    });
  }
}
