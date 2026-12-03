import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/health.js `health-barbell`: a barbell on a wooden platform
/// under one spotlight. Bumper plates slide on as the form fills (.36, .6),
/// the collars clamp (.82); sending, the bar breaks from the floor and bends;
/// in, it drives overhead in a puff of chalk and a New PR tag lands. An error
/// drops it back, crooked.
class BarbellHero extends AuVectorHero {
  const BarbellHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);

  void _plate(Canvas canvas, double x, double r, double dir, Color fill) {
    canvas.save();
    canvas.translate(x, 0);
    canvas.drawRRect(rrect(-6, -r, 12, 2 * r, 6), fillP(mix(fill, .7, _k)));
    final cx = dir * 6;
    canvas.drawOval(ell(cx, 0, 9, r), fillP(fill));
    canvas.drawOval(ell(cx, 0, 7, r - 4), strokeP(_w, 1.4, a: .18));
    final p = Path()
      ..moveTo(cx - 4, -r + 6)
      ..quadraticBezierTo(cx - 8, 0, cx - 4, r - 6);
    canvas.drawPath(p, strokeP(_w, 2, cap: StrokeCap.round, a: .28));
    canvas.drawOval(ell(cx, 0, 3.4, 8), fillP(const Color(0xFFC9CED6)));
    canvas.drawOval(ell(cx, 0, 1.6, 4), fillP(const Color(0xFF6F7782)));
    canvas.restore();
  }

  /// A load (plate or collar) sliding on at data-at [at] from side [dir].
  void _load(
    Canvas canvas,
    double q,
    double at,
    double dir,
    void Function() draw,
  ) {
    final k = sp(q, at - .12, at);
    final a = math.min(1.0, k * 3);
    if (a <= 0) return;
    canvas.save();
    canvas.translate(fx(dir * 70 * (1 - back(k)), 2), 0);
    group(canvas, draw, opacity: a);
    canvas.restore();
  }

  void _collar(Canvas canvas, double x) {
    canvas.drawRRect(rrect(x, -9, 8, 18, 2), fillP(const Color(0xFF2B2E33)));
    canvas.drawRect(Rect.fromLTWH(x + 1, -9, 2, 18), fillP(_w, .25));
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, bad = f.state, t = f.t;
    final still = sceneStill(f);
    final big = P, small = mix(P, .45, const Color(0xFF1D1F24));

    // the spotlight
    final light = svgPath('M126 -10H174L250 200H50Z');
    canvas.drawPath(
      light,
      shaderP(
        lin(svgBox('M126 -10H174L250 200H50Z'), 0, 0, 0, 1, [
          (0, so(C.hl, 0)),
          (.2, so(C.hl, .16)),
          (1, so(C.hl, .02)),
        ]),
      ),
    );
    final brk = sp(q, .86, .9), up = sp(q, .93, 1);
    // the glow
    final ga = bad != null ? 0.0 : up;
    if (ga > 0) {
      final r = ell(150, 110, 150, 100);
      canvas.drawOval(
        r,
        shaderP(
          rad(r, .5, .5, .5, [(0, so(C.accent, .28)), (1, so(C.accent, 0))]),
          ga,
        ),
      );
    }
    // motes
    group(canvas, opacity: .5, () {
      for (var i = 0; i < 9; i++) {
        final cx = 110.0 + (i * 37) % 80,
            cy = 60.0 + (i * 53) % 120,
            r = .8 + (i % 3) * .4;
        final dx = still ? 0.0 : fx(math.sin(t * .4 + i) * 4, 2);
        final dy = still ? 0.0 : fx(-((t * 4 + i * 13) % 40), 2);
        canvas.drawCircle(Offset(cx + dx, cy + dy), r, fillP(_w));
      }
    });

    final off = bad == 'offline';
    group(
      canvas,
      filter: off
          ? CssFx.of([CssFx.saturate(.15), CssFx.brightness(.9)])
          : null,
      () {
        const plat = 'M44 190H256L272 202H28Z';
        canvas.drawPath(
          svgPath(plat),
          shaderP(
            lin(svgBox(plat), 0, 0, 0, 1, const [
              (0, Color(0xFFD9B07E)),
              (1, Color(0xFFB98A58)),
            ]),
          ),
        );
        canvas.drawPath(svgPath('M100 190H200L208 202H92Z'), fillP(_k, .08));
        canvas.drawPath(
          svgPath('M28 202H272V212H28Z'),
          fillP(const Color(0xFF7D5A38)),
        );
        canvas.drawPath(
          svgPath('M28 202H58V212H28ZM242 202H272V212H242Z'),
          fillP(const Color(0xFF26282C)),
        );
        canvas.drawPath(
          svgPath('M44 190H74L60 202H28ZM226 190H256L272 202H240Z'),
          fillP(const Color(0xFF33363B)),
        );
        canvas.drawPath(svgPath('M60 194H240'), strokeP(_w, 1, a: .18));
        // the shadow
        canvas.drawOval(
          ell(150, 196, 112 - 50 * up, 5),
          fillP(_k, .3 * (1 - .6 * up)),
        );
        // the chalk puff
        final pf = bad != null ? 0.0 : sp(q, .93, 1);
        final pa = math.sin(math.pi * math.min(1, pf * 1.2)) * .85;
        if (pa > 0) {
          group(canvas, opacity: pa, () {
            for (var i = 0; i < 10; i++) {
              final a = (i / 10) * math.pi, r = 20 + 60 * eo(pf);
              final cx = fx(150 + math.cos(a) * r * (i.isOdd ? 1 : -1), 2);
              final cy = fx(194 - math.sin(a) * r * .25 - 6 * pf, 2);
              canvas.drawCircle(
                Offset(cx, cy),
                4.0 + (i % 3) * 2,
                fillP(const Color(0xFFF4F1EA)),
              );
            }
          });
        }
        // the bar
        const rest = 162.0;
        final y = bad != null ? rest : rest - 8 * brk - 74 * back(up);
        final bend = bad != null
            ? 0.0
            : 5 * brk * (1 - up) +
                  9 * math.sin(math.pi * math.min(1, up * 1.4));
        final tilt = bad != null ? 4.0 : 0.0;
        canvas.save();
        if (erring(f)) {
          canvas.translate(
            0,
            kf(f.err, const [(0, -14), (.4, 2), (.7, -3), (1, 0)]),
          );
        }
        final yl = fx(y + bend - tilt, 2),
            yr = fx(y + bend + tilt, 2),
            ym = fx(y - bend, 2);
        // left
        canvas.save();
        canvas.translate(0, yl);
        _sleeve(canvas, 26);
        _load(canvas, q, .36, -1, () => _plate(canvas, 82, 34, -1, big));
        _load(canvas, q, .6, -1, () => _plate(canvas, 66, 28, -1, small));
        _load(canvas, q, .82, -1, () => _collar(canvas, 50));
        canvas.restore();
        // right
        canvas.save();
        canvas.translate(0, yr);
        _sleeve(canvas, 228);
        _load(canvas, q, .36, 1, () => _plate(canvas, 218, 34, 1, big));
        _load(canvas, q, .6, 1, () => _plate(canvas, 234, 28, 1, small));
        _load(canvas, q, .82, 1, () => _collar(canvas, 242));
        canvas.restore();
        Path quad(
          double x0,
          double y0,
          double cx,
          double cy,
          double x1,
          double y1,
        ) => Path()
          ..moveTo(x0, y0)
          ..quadraticBezierTo(cx, cy, x1, y1);
        canvas.drawPath(
          quad(36, yl, 150, ym, 264, yr),
          strokeP(const Color(0xFF9AA2AD), 5.4, cap: StrokeCap.round),
        );
        canvas.drawPath(
          quad(36, fx(yl - 1.3, 2), 150, fx(ym - 1.3, 2), 264, fx(yr - 1.3, 2)),
          strokeP(const Color(0xFFEEF1F5), 1.6, cap: StrokeCap.round),
        );
        final ky = fx(y - bend * .55, 2);
        canvas.drawPath(
          dashed(quad(104, ky, 150, ym, 196, ky), const [1, 1.6]),
          strokeP(const Color(0xFF5D6570), 5, a: .55),
        );
        canvas.restore();
        // speed lines
        final sa = bad != null ? 0.0 : .35 * math.sin(math.pi * up);
        if (sa > 0) {
          canvas.save();
          canvas.translate(0, fx(y + 18, 2));
          final p = strokeP(C.ink, 2, cap: StrokeCap.round);
          group(canvas, opacity: sa, () {
            canvas.drawPath(svgPath('M112 0v14M150 4v18M188 0v14'), p);
          });
          canvas.restore();
        }
      },
    );

    // the tags
    final ok = bad != null ? 0.0 : sp(q, .96, 1);
    if (ok > 0) {
      canvas.save();
      canvas.translate(150, fx(32 + 8 * (1 - back(ok)), 2));
      scenePill(canvas, 'New PR', fill: C.ok, check: true, alpha: ok);
      canvas.restore();
    }
    if (bad != null) {
      var a = 1.0, y = 32.0;
      if (erring(f)) {
        final e = sub(f, 260, errorMs);
        a = kf(e, const [(0, 0), (1, 1)]);
        y = kf(e, const [(0, 24), (1, 32)]);
      }
      canvas.save();
      canvas.translate(150, y);
      scenePill(
        canvas,
        sceneWord(bad),
        fill: off ? C.muted : C.error,
        alpha: a,
      );
      canvas.restore();
    }
  }

  void _sleeve(Canvas canvas, double x) {
    final r = Rect.fromLTWH(x, -5, 46, 10);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(3)),
      shaderP(
        lin(r, 0, 0, 0, 1, const [
          (0, Color(0xFFF1F3F6)),
          (.5, Color(0xFF9AA2AD)),
          (1, Color(0xFF5D6570)),
        ]),
      ),
    );
  }
}
