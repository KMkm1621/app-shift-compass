import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import 'common.dart';

/// heroes/motifs/productivity-2.js `productivity-scan`: a creased receipt askew on a wooden desk
/// under the camera's viewfinder. Each step of the form locks one corner (a bracket in the brand
/// colour snaps onto it) and the edge between them draws; sending, the scan line sweeps down the
/// page; you're in when the page lifts flat and square with a PDF badge ("Scanned"). An error
/// loses the corners and turns the edge red; offline, grey.
class ProductivityScanHero extends AuVectorHero {
  const ProductivityScanHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 380;

  @override
  bool get idle => false;

  static const _a = [
    Offset(96, 46),
    Offset(204, 58),
    Offset(214, 190),
    Offset(84, 182),
  ];
  static const _b = [
    Offset(96, 36),
    Offset(204, 36),
    Offset(204, 192),
    Offset(96, 192),
  ];
  static const _at = [.12, .3, .52, .72];

  static Offset _bil(List<Offset> p, double s, double v) {
    final top = Offset(lerp(p[0].dx, p[1].dx, s), lerp(p[0].dy, p[1].dy, s));
    final bot = Offset(lerp(p[3].dx, p[2].dx, s), lerp(p[3].dy, p[2].dy, s));
    return Offset(lerp(top.dx, bot.dx, v), lerp(top.dy, bot.dy, v));
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, q = f.q, bad = f.state;
    final vh = vividHex(C), V = hexColor(vh);
    final stop = bad != null && bad != 'offline';
    final done = stop ? 0.0 : sp(q, .93, 1);
    final fl = io(sp(done, 0, .6));
    final P = [
      for (var i = 0; i < 4; i++)
        Offset(lerp(_a[i].dx, _b[i].dx, fl), lerp(_a[i].dy, _b[i].dy, fl)),
    ];

    if (bad == 'offline') {
      canvas.saveLayer(
        null,
        Paint()..colorFilter = cssFilter(gray: 1, opacity: .7),
      );
    }
    void blurB(Rect bb, double sigma, void Function(Paint Function(Color)) d) =>
        blurred(canvas, bb, sigma, d, fx: -.3, fy: -.3, fw: 1.6, fh: 1.6);
    blurB(
      ell(150, 214, 120, 8),
      5,
      (p) => canvas.drawOval(ell(150, 214, 120, 8), p(al(kBlack, .22))),
    );

    // the page: a little crumple (the midpoints bulge) that irons out as it is scanned
    final bulge = 6 * (1 - fl);
    Offset mid(int i, int j, double dx, double dy) => Offset(
      (P[i].dx + P[j].dx) / 2 + dx * bulge,
      (P[i].dy + P[j].dy) / 2 + dy * bulge,
    );
    final m = [
      mid(0, 1, .3, -1),
      mid(1, 2, 1, .2),
      mid(2, 3, -.2, 1),
      mid(3, 0, -1, -.3),
    ];
    final page = Path()..moveTo(P[0].dx, P[0].dy);
    for (var i = 0; i < 4; i++) {
      final to = P[(i + 1) % 4];
      page.quadraticBezierTo(m[i].dx, m[i].dy, to.dx, to.dy);
    }
    page.close();

    canvas.save();
    canvas.clipRRect(rr(34, 14, 232, 196, 18));
    const desk = Rect.fromLTWH(34, 14, 232, 196);
    canvas.drawRect(
      desk,
      Paint()
        ..shader = bbLinear(
          desk,
          Offset.zero,
          const Offset(1, 1),
          const [Color(0xFFC79A6A), Color(0xFF9B6D43)],
          const [0, 1],
        ),
    );
    for (final (i, y) in [30, 58, 92, 120, 150, 176].indexed) {
      canvas.drawPath(
        svgPath(
          'M30 ${y}q60 ${i % 2 == 1 ? 6 : -6} 120 0t120 ${i % 2 == 1 ? -4 : 4}',
        ),
        strokeP(al(const Color(0xFF6B4423), .18), 1.4),
      );
    }
    canvas.save();
    canvas.translate(3 + 4 * fl, 5 + 7 * fl);
    blurB(
      page.getBounds(),
      3,
      (p) => canvas.drawPath(page, p(al(kBlack, .25))),
    );
    canvas.restore();
    canvas.drawPath(
      page,
      Paint()
        ..shader = bbLinear(
          page.getBounds(),
          Offset.zero,
          const Offset(1, 1),
          const [Color(0xFFFBFAF6), Color(0xFFE6E2D8)],
          const [0, 1],
        ),
    );
    final co = 1 - fl;
    if (co > 0) {
      final c1 = _bil(P, .38, 0),
          c2 = _bil(P, .62, 1),
          c3 = _bil(P, 0, .55),
          c4 = _bil(P, 1, .45);
      canvas.drawPath(
        Path()
          ..moveTo(c1.dx, c1.dy)
          ..lineTo(c2.dx, c2.dy)
          ..moveTo(c3.dx, c3.dy)
          ..lineTo(c4.dx, c4.dy),
        strokeP(al(kBlack, .12 * co), 1.2),
      );
      final h = [
        _bil(P, .38, 0),
        _bil(P, 1, 0),
        _bil(P, 1, .45),
        _bil(P, .62, .5),
      ];
      canvas.drawPath(Path()..addPolygon(h, true), fillP(al(kWhite, .3 * co)));
    }
    for (var i = 0; i < 11; i++) {
      final v = .1 + i * .075,
          w = i == 0
              ? .5
              : i % 4 == 3
              ? .45
              : .8;
      final a = _bil(P, .12, v), b = _bil(P, .12 + w * .76, v);
      canvas.drawLine(
        a,
        b,
        strokeP(
          i == 0
              ? al(const Color(0xFF2B2C33), .8)
              : al(const Color(0xFF8A8578), .55),
          i == 0 ? 4 : 2.4,
          cap: StrokeCap.round,
        ),
      );
    }
    // sending: the scan line sweeps the page
    final sw = sp(q, .86, .93);
    if (sw > 0 && sw < 1 && !stop) {
      final r = Rect.fromLTWH(0, lerp(10, 196, sw) - 34, 300, 34);
      canvas.drawRect(
        r,
        Paint()
          ..shader = svgLinear(
            r,
            Offset.zero,
            const Offset(0, 1),
            [al(V, 0), al(V, .35), al(V, .95)],
            const [0, .85, 1],
          ),
      );
    }
    canvas.restore();
    canvas.drawRRect(rr(34, 14, 232, 196, 18), strokeP(al(kBlack, .1), 1));

    // the corners lock one by one, the edge drawing between them
    final lock = [for (final a in _at) stop ? 0.0 : out(sp(q, a, a + .07))];
    final n = lock.where((k) => k >= 1).length;
    final edgeC = stop ? C.error : V;
    Path? edge;
    if (stop || n == 4) {
      edge = Path()..addPolygon(P, true);
    } else if (n >= 2) {
      edge = Path()..addPolygon(P.sublist(0, n), false);
    }
    if (edge != null) {
      final fo = n == 4 && !stop ? .1 * (1 - fl) : 0.0;
      group(canvas, stop ? 1 : 1 - fl * .4, () {
        if (fo > 0) canvas.drawPath(edge!, fillP(al(V, fo)));
        canvas.drawPath(edge!, strokeP(edgeC, 2.4, join: StrokeJoin.round));
      });
    }
    canvas.save();
    var bo = 1.0;
    if (stop && f.err < 1) {
      // the camera loses it: the brackets jolt outwards and settle
      final v = waapi(
        f.err,
        const [0, .35, 1],
        const [
          [1, 1],
          [1.06, .5],
          [1, 1],
        ],
      );
      canvas.translate(150, 114);
      canvas.scale(v[0]);
      canvas.translate(-150, -114);
      bo = v[1];
    }
    group(canvas, bo, () {
      for (var i = 0; i < 4; i++) {
        final k = lock[i];
        final cx = 150 + (P[i].dx - 150) * (1 + .5 * (1 - k)),
            cy = 114 + (P[i].dy - 114) * (1 + .5 * (1 - k));
        canvas.save();
        canvas.translate(
          lerp(i == 0 || i == 3 ? 40 : 260, cx, k),
          lerp(i < 2 ? 20 : 206, cy, k),
        );
        canvas.rotate(i * 90 * math.pi / 180);
        canvas.drawPath(
          svgPath('M0 14V0H14'),
          strokeP(
            al(edgeC, stop ? .5 : .35 + .65 * k),
            4,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          ),
        );
        canvas.restore();
      }
    });
    canvas.restore();

    final pk = sp(done, .5, .9);
    if (pk > 0) {
      canvas.save();
      canvas.translate(204, 192);
      canvas.scale(.6 + .4 * back(pk));
      group(canvas, pk, () {
        canvas.drawRRect(rr(-21, -12, 42, 24, 6), fillP(V));
        svgText(
          canvas,
          'PDF',
          0,
          5,
          size: 12,
          weight: 800,
          color: hexColor(onHex(vh)),
          middle: true,
        );
      });
      canvas.restore();
    }
    tagOk(canvas, C, 'Scanned', 150, 14, sp(done, .4, 1));
    tagErr(canvas, C, bad, 150, 14, f.err, errorMs);
    if (bad == 'offline') canvas.restore();
  }
}
