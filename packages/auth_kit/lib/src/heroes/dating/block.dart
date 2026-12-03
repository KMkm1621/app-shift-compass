import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/dating-2.js `dating-block`: two apartment buildings across a narrow street at
/// dusk, your window dark. Windows across the street light up one by one as you fill the form,
/// someone waves in each and a paper plane crosses to you. You're in: your window lights and
/// bunting runs between them: "Say hi". An error turns the lights out; offline the street greys.
class DatingBlockHero extends AuVectorHero {
  const DatingBlockHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The street's flicker (320 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 320;

  static const _lw = [
    [46.0, 66.0],
    [76.0, 112.0],
    [46.0, 158.0],
  ];
  static const _me = [224.0, 112.0];
  static const _at = [.2, .425, .85];
  static const int _flagN = 9;
  static const _who = Color(0xFF3A2A25);

  void _frame(Canvas canvas) {
    canvas.drawRRect(
      rrect(-13, -16, 26, 32, 2),
      fillP(const Color(0xFF2B3040)),
    );
  }

  void _bars(Canvas canvas) {
    canvas.drawPath(
      svgPath('M-11 0H11M0 -14V14'),
      strokeP(const Color(0xFF1F2330), 1.6),
    );
    canvas.drawRRect(rrect(-14, 15, 28, 3, 1), fillP(const Color(0xFF8B93A3)));
  }

  /// A window someone lives in: lit [lit], its waver shown [who], the hand at [hand]°.
  void _win(
    Canvas canvas,
    double x,
    double y,
    double lit,
    double who,
    double hand,
  ) {
    canvas.save();
    canvas.translate(x, y);
    _frame(canvas);
    if (lit > 0) {
      final r = rrect(-11, -14, 22, 28, 1.4);
      canvas.drawRRect(
        r,
        shaderP(
          bbLinear(
            r.outerRect,
            0,
            0,
            0,
            1,
            const [Color(0xFFFFE7A8), Color(0xFFFFBE6A)],
            const [0, 1],
          ),
          lit,
        ),
      );
    }
    layer(canvas, who, () {
      canvas.drawCircle(const Offset(0, -2), 5, fillP(_who));
      canvas.drawPath(svgPath('M-9 14Q-9 4 0 4Q9 4 9 14Z'), fillP(_who));
      canvas.save();
      rotateAbout(canvas, hand, 6, 6);
      canvas.drawLine(
        const Offset(6, 6),
        const Offset(11, -6),
        strokeP(_who, 3, cap: StrokeCap.round),
      );
      canvas.restore();
    });
    _bars(canvas);
    canvas.restore();
  }

  void _grid(
    Canvas canvas,
    double x0,
    int cols,
    int rows,
    List<List<double>> skip,
  ) {
    for (var r = 0; r < rows; r++) {
      for (var k = 0; k < cols; k++) {
        final x = x0 + k * 30, y = 66.0 + r * 46;
        if (skip.any((s) => s[0] == x && s[1] == y)) continue;
        canvas.save();
        canvas.translate(x, y);
        _frame(canvas);
        canvas.drawRRect(
          rrect(-11, -14, 22, 28, 1.4),
          fillP(const Color(0xFF3A4153)),
        );
        _bars(canvas);
        canvas.restore();
      }
    }
  }

  static List<double> _fly(double k) => [
    lerp(70, _me[0] - 8, k),
    lerp(96, _me[1] - 4, k) - 30 * math.sin(math.pi * k),
    -10 + 20 * k,
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = f.t == 0;
    final pp = brandPaint(c);
    final done = sp(q, .93, 1),
        fail = bad != null && bad != 'offline',
        off = bad == 'offline';
    final jolting = f.errKind != null && f.errKind != 'offline' && f.err < 1;
    final flick = jolting
        ? waapi(
            runOf(f.err, errorMs, 320),
            const [0, .3, 1],
            const [
              [1],
              [.6],
              [1],
            ],
          )[0]
        : 1.0;

    filtered(
      canvas,
      sat: off ? .12 : null,
      bright: off ? .92 : 1,
      opacity: off ? .82 : flick,
      () {
        final sh = ell(150, 212, 146, 10);
        canvas.drawOval(sh, softEll(sh, kBlack, .45));
        // the building across the street
        const bl = Rect.fromLTRB(12, 40, 122, 208);
        canvas.drawRect(
          bl,
          Paint()
            ..shader = svgLinear(
              bl,
              Offset.zero,
              const Offset(1, 0),
              const [Color(0xFFC98D72), Color(0xFFA86C55)],
              const [0, 1],
            ),
        );
        canvas.drawRect(
          const Rect.fromLTRB(8, 34, 126, 42),
          fillP(const Color(0xFF8F5A46)),
        );
        final brick = strokeP(op(kBlack, .06), 1);
        for (var i = 0; i < 20; i++) {
          canvas.drawLine(
            Offset(12, 50.0 + i * 8),
            Offset(122, 50.0 + i * 8),
            brick,
          );
        }
        _grid(canvas, 46, 3, 4, _lw);
        // yours
        const br = Rect.fromLTRB(178, 30, 290, 208);
        canvas.drawRect(
          br,
          Paint()
            ..shader = svgLinear(
              br,
              Offset.zero,
              const Offset(1, 0),
              [
                cmix(pp, .3, const Color(0xFF8C96A8)),
                cmix(pp, .3, const Color(0xFFB7C0CF)),
              ],
              const [0, 1],
            ),
        );
        canvas.drawRect(
          const Rect.fromLTRB(174, 24, 294, 32),
          fillP(cmix(pp, .4, const Color(0xFF5C6577))),
        );
        _grid(canvas, 194, 3, 4, const [_me]);
        canvas.drawRRect(
          rrect(200, 132, 48, 5, 2),
          fillP(const Color(0xFF6D7586)),
        );
        canvas.drawPath(
          svgPath('M202 137V146M246 137V146'),
          strokeP(const Color(0xFF6D7586), 2),
        );
        for (final x in const [204.0, 244.0]) {
          canvas.save();
          canvas.translate(x, 128);
          canvas.drawPath(
            svgPath('M-4 0Q-6 -8 0 -10Q6 -8 4 0Z'),
            fillP(const Color(0xFF4F8A4C)),
          );
          canvas.drawRRect(
            rrect(-4, 0, 8, 5, 1),
            fillP(const Color(0xFFB86B4B)),
          );
          canvas.restore();
        }
        final me = fail ? 0.0 : done;
        if (me > 0) {
          final g = ell(_me[0], _me[1], 50, 44);
          canvas.drawOval(g, softEll(g, const Color(0xFFFFD98A), .6, me));
        }
        for (var i = 0; i < 3; i++) {
          final on = fail ? 0.0 : sp(q, _at[i] - .12, _at[i] - .04);
          _win(
            canvas,
            _lw[i][0],
            _lw[i][1],
            on,
            on,
            fx(still ? 0 : math.sin(t * 5 + i) * 14 * on, 1),
          );
        }
        _win(
          canvas,
          _me[0],
          _me[1],
          me,
          sp(me, .4, 1),
          fx(still ? 0 : math.sin(t * 5) * 14 * me, 1),
        );
        // the bunting runs out from the first window to yours
        final pts = [
          [_lw[0][0] + 12, _lw[0][1] - 14],
          [_lw[1][0] + 12, _lw[1][1] - 14],
          [_me[0] - 12, _me[1] - 14],
        ];
        final bk = fail ? 0.0 : io(sp(done, .2, 1));
        List<double> sag(List<double> a, List<double> b, double k) => [
          lerp(a[0], b[0], k),
          lerp(a[1], b[1], k) + 14 * math.sin(math.pi * k),
        ];
        final line = <List<double>>[];
        for (var j = 0; j <= 20; j++) {
          final g = j / 20 * bk * 2;
          final seg = math.min(1, g.floor()), kk = g - seg;
          if (g > 2) break;
          line.add(
            seg == 0
                ? sag(pts[0], pts[1], math.min(1.0, g))
                : sag(pts[1], pts[2], math.min(1.0, kk)),
          );
        }
        if (line.length > 1) {
          final path = Path()..moveTo(fx(line[0][0], 1), fx(line[0][1], 1));
          for (final p in line.skip(1)) {
            path.lineTo(fx(p[0], 1), fx(p[1], 1));
          }
          canvas.drawPath(path, strokeP(const Color(0xFF5B4A46), 1.4));
        }
        final fl = [
          const Color(0xFFFF8FB1),
          const Color(0xFFFFD45E),
          const Color(0xFF7FD3FF),
          pp,
          const Color(0xFF9BE27A),
        ];
        for (var i = 0; i < _flagN; i++) {
          final g = (i + .5) / _flagN * 2;
          if (!(g <= bk * 2)) continue;
          final seg = math.min(1, g.floor()), kk = g - seg;
          final xy = seg == 0
              ? sag(pts[0], pts[1], kk)
              : sag(pts[1], pts[2], kk);
          canvas.save();
          canvas.translate(fx(xy[0], 1), fx(xy[1], 1));
          canvas.rotate(
            fx(still ? 0 : math.sin(t * 3 + i) * 6, 1) * math.pi / 180,
          );
          canvas.drawPath(svgPath('M-6 0H6L0 10Z'), fillP(fl[i % fl.length]));
          canvas.restore();
        }
        // a plane crosses after each window lights; the last is in the air while it sends
        for (var i = 0; i < 4; i++) {
          final k = i < 3
              ? sp(q, _at[i] - .04, _at[i] + .02) * (i == 2 ? .7 : 1) +
                    (i == 2 ? .3 * sp(q, .9, .96) : 0)
              : 0.0;
          final vis = !fail && k > 0 && k < 1 ? 1.0 : 0.0;
          if (vis == 0) continue;
          final fly = _fly(math.min(1.0, k));
          canvas.save();
          canvas.translate(
            fx(fly[0] + (still ? 0 : math.sin(t * 2) * 1.5 * vis), 1),
            fx(fly[1], 1),
          );
          canvas.rotate(fx(fly[2], 1) * math.pi / 180);
          canvas.scale(1.4);
          canvas.drawPath(svgPath('M-8 0L8 -3L-2 3Z'), fillP(kWhite));
          canvas.drawPath(
            svgPath('M-8 0L8 -3L-1 0Z'),
            fillP(const Color(0xFFDFE6EF)),
          );
          canvas.drawLine(
            const Offset(-2, 3),
            const Offset(-1, 0),
            strokeP(const Color(0xFFB9C3D0), .8),
          );
          canvas.restore();
        }
        canvas.drawLine(
          const Offset(0, 208),
          const Offset(300, 208),
          strokeP(op(kBlack, .15), 2),
        );
      },
    );
    popPill(canvas, 150, 10, 'Say hi', c.ok, bad != null ? 0 : done);
    if (bad != null) {
      errPill(
        canvas,
        150,
        10,
        bad,
        c,
        e: jolting ? runOf(f.err, errorMs, 260) : 1,
      );
    }
  }
}
