import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';

/// heroes/motifs/realestate-2.js `realestate-keys`: a landlord's app. A steel key cabinet, its door
/// in the brand colour swung open, twelve keys on their hooks. As the form fills the rent comes in:
/// tag after tag flips to the brand colour with a tick. While it sends the door eases; when you are
/// in the last tag flips, a seal lands on the door and "All paid" pops. An error flags the next tag
/// in red (rent late) and knocks the door.
class RealestateKeysHero extends Rig2Hero {
  const RealestateKeysHero();

  @override
  String get word => 'All paid';
  @override
  Offset get tagAt => const Offset(164, 14);
  @override
  int get errorMs => 340;

  static const _brass = ['#d9b560', '#c9c2b4', '#d9b560'];
  static const _tilt = [-6, 4, -2];

  static String _key(int s) {
    final b = _brass[s];
    return '<path d="M-3 0h6v3h-6z" fill="#7d838d"/><path d="M0 3v3" stroke="#7d838d" stroke-width="2"/>'
        '<circle cx="0" cy="9" r="4" fill="none" stroke="#a7adb6" stroke-width="1.6"/>'
        '<g transform="rotate(${_tilt[s]} 0 9)"><circle cx="0" cy="17" r="5" fill="$b"/><circle cx="0" cy="17" r="1.6" fill="#7d6a3a"/><rect x="-1.6" y="21" width="3.2" height="14" fill="$b"/><path d="M1.6 27h2.4v2h-2.4zM1.6 31h3v2h-3z" fill="$b"/><circle cx="-1.6" cy="15.4" r="1.4" fill="#ffffff" opacity=".5"/></g>';
  }

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final pj = solid(C), P = pj.c, onP = on(pj).c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline', send = sp(q, .86, .9);
    final fin = bad != null ? 0.0 : sp(q, .92, 1);
    final s = sp(fin, .4, 1);

    final glowO = f2(s);
    if (glowO > 0) {
      final g = ell(160, 110, 130, 100);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(C.ok, .3), a(C.ok, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, glowO),
      );
    }
    rect(cv, 100, 38, 148, 172, 8, fillP(a(black, .25))..maskFilter = blur(7));
    rect(
      cv,
      90,
      24,
      148,
      172,
      8,
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(90, 24, 148, 172),
          Offset.zero,
          const Offset(1, 1),
          const [Color(0xFFEEF0F3), Color(0xFFCDD2D9), Color(0xFFA9B0BA)],
          const [0, .6, 1],
        ),
    );
    final inner = rectPath(98, 32, 132, 156, 4);
    cv.drawPath(
      inner,
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(98, 32, 132, 156),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFC3C9D1), Color(0xFFDDE1E6)],
          const [0, 1],
        ),
    );
    // the peg-board pattern (10 × 10, a dot in each tile)
    cv.save();
    cv.clipPath(inner);
    final dot = fillP(a(const Color(0xFF8D949E), .45));
    for (var x = 95.0; x < 235; x += 10) {
      for (var y = 35.0; y < 195; y += 10) {
        cv.drawCircle(Offset(x, y), 1, dot);
      }
    }
    cv.restore();
    cv.drawRect(const Rect.fromLTWH(98, 32, 132, 6), fillP(a(black, .08)));

    // the keys; their tags flip as the rent comes in
    final n = 11 * sp(q, .08, .84) + sp(fin, 0, .3);
    final late = math.min(11, (n + .001).floor());
    for (var r = 0; r < 3; r++) {
      for (var kk = 0; kk < 4; kk++) {
        final i = r * 4 + kk, st = (r * 4 + kk) % 3;
        final x = 108.0 + kk * 30, y = 52.0 + r * 44;
        final k = sp(n, i.toDouble(), i + .7), red = err && i == late;
        cv.save();
        cv.translate(x, y);
        svgLite(cv, _key(st));
        cv.save();
        cv.translate(3, 9);
        cv.rotate(rad(10));
        cv.translate(-3, -9);
        cv.drawPath(svgPath('M3 9l6 3'), strokeP(const Color(0xFFA7ADB6), 1));
        final flip = math.sin(math.pi * k),
            sw = t != 0 ? math.sin(t * 2 + i) * 2 : 0.0;
        cv.translate(12, 10);
        cv.rotate(rad(f2(sw * (1 - fin) + (red ? -10 : 0))));
        cv.translate(-12, -10);
        cv.translate(12, 0);
        cv.scale(f2(1 - .8 * flip), 1);
        cv.translate(-12, 0);
        rect(
          cv,
          6,
          10,
          12,
          16,
          2.5,
          fillP(
            red
                ? C.error
                : k > .5
                ? P
                : const Color(0xFFECE6DA),
          ),
        );
        cv.drawCircle(const Offset(12, 13), 1.2, fillP(white));
        if (!red && k > .5) {
          cv.drawPath(
            svgPath('M9 19.5l2 2 4-4.2'),
            roundP(onP, 1.6, joinRound: true),
          );
        }
        if (red) {
          cv.drawPath(svgPath('M12 16.5v4M12 22.6v.4'), roundP(white, 1.8));
        }
        cv.restore();
        cv.restore();
      }
    }

    // the door eases while it sends; a seal lands when you are in
    cv.save();
    if (jolting(f)) {
      cv.translate(
        kf(const [0, -3, 2, 0], f.err, offs: const [0, .3, .65, 1]),
        0,
      );
    } else {
      cv.translate(90, 0);
      cv.scale(
        f2(
          1 - .1 * send * (1 - fin) - .06 * math.sin(math.pi * sp(fin, 0, .5)),
        ),
        1,
      );
      cv.translate(-90, 0);
    }
    final door = svgPath('M90 24L46 14v196l44-14z');
    cv.drawPath(
      door,
      Paint()
        ..shader = svgLinear(
          door.getBounds(),
          Offset.zero,
          const Offset(1, 0),
          [mixc(P, 62, black), P, mixc(P, 72, white)],
          const [0, .6, 1],
        ),
    );
    cv.drawPath(svgPath('M90 24L46 14'), strokeP(a(white, .45), 1.5));
    cv.drawPath(svgPath('M84 34L54 27v170l30-9z'), strokeP(a(white, .18), 1.5));
    rect(cv, 52, 100, 5, 22, 2.5, fillP(const Color(0xFFD9DDE3)));
    final sealO = f2(math.min(1, s * 2.5));
    if (sealO > 0) {
      cv.save();
      cv.translate(68, 92);
      cv.scale(f2(.4 + .6 * back(s)));
      cv.rotate(rad(f2(-24 * (1 - s))));
      groupAlpha(cv, sealO);
      cv.drawCircle(Offset.zero, 16, fillP(C.ok));
      cv.drawPath(
        dashPath(
          Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 16)),
          const [2, 2.5],
          0,
          unit: null,
        ),
        strokeP(a(white, .55), 1.5),
      );
      cv.drawPath(
        svgPath('M-6 0l4 4 8-8.4'),
        roundP(on(role(C, 'ok')).c, 3, joinRound: true),
      );
      cv.restore();
      cv.restore();
    }
    cv.restore();
  }
}
