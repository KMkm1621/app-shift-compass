import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'jkit.dart';

/// heroes/motifs/jobs.js `jobs-badge`: a staff ID on a lanyard in the brand colour. As the form
/// fills: the photo, the name line by line, the role, the chip and the barcode. Sending, the
/// status light blinks amber; you're in: green light, a sheen, one swing and "Checked in". An
/// error lights it red and jolts the badge (rotate about the viewBox origin, as the CSS `rotate`
/// on an SVG element does); offline the whole drawing greys.
class JobsBadgeHero extends AuVectorHero {
  const JobsBadgeHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The badge's jolt (440 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 440;

  static const double hx = 150, hy = 66;
  static const _ink = Color(0xFF1D2027);
  static const _metal = [
    Color(0xFFF6F8FA),
    Color(0xFF9AA2AD),
    Color(0xFFE2E6EA),
  ];

  // the 22 bars: (x, width)
  static final List<(double, double)> _bars = [
    for (var i = 0; i < 22; i++)
      (140 + i * 2.5, ((i * 7919) % 13) % 3 == 0 ? 1.6 : .9),
  ];

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state, t = f.t, still = isStill(f);
    final done = sp(q, .93, 1), off = bad == 'offline';
    final p = sp(q, .24, .34);
    final l1 = 40 * io(sp(q, .38, .5)), l2 = 30 * io(sp(q, .5, .6));
    final r = sp(q, .6, .7);
    final chipO = .25 + .75 * sp(q, .7, .76);
    final nb = sp(q, .72, .84) * _bars.length;
    final sending = q > .86 && q < .94;
    final blink = still ? 1.0 : .55 + .45 * jsRound(.5 + .5 * math.sin(t * 9));
    const grey = Color(0xFFC4C9D0);
    final lc = bad != null && !off
        ? c.error
        : done > .5
        ? c.ok
        : sending
        ? const Color(0xFFF5A524)
        : grey;
    final ledO = sending && bad == null ? blink : 1.0;
    final sway = still || bad != null ? 0.0 : math.sin(t * 1.2) * 1.1;
    final swing = 7 * math.sin(done * math.pi * 2) * (1 - done);
    final lift = sending && bad == null ? -2.0 : 0.0;
    final sheenO = done > 0 && done < 1 ? .9 : 0.0;
    final sheenX = 40 + 180 * io(done);
    final haloO = bad != null ? 0.0 : .16 * done;
    final jolt = joltOf(f, errorMs, 440);
    final jr = jolt == null
        ? 0.0
        : waapi(
            jolt,
            const [0, .3, .62, 1],
            const [
              [0],
              [-5],
              [3],
              [0],
            ],
          )[0];

    final primary = c.primary;
    filtered(canvas, sat: off ? .1 : null, bright: off ? .85 : 1, () {
      // the halo
      if (haloO > 0) {
        canvas.drawOval(
          ell(150, 150, 110, 90),
          fillP(op(primary, haloO))..maskFilter = blurM(3),
        );
      }
      // the straps
      final st = [
        cmix(primary, .7, kBlack),
        primary,
        cmix(primary, .8, kWhite),
        cmix(primary, .65, kBlack),
      ];
      const stops = [0.0, .35, .7, 1.0];
      canvas.drawPath(
        svgPath('M104 -16L146 60'),
        strokeP(kBlack, 13, cap: StrokeCap.round)
          ..shader = svgLinearH(
            const Rect.fromLTRB(104, -16, 146, 60),
            st,
            stops,
          ),
      );
      canvas.drawPath(
        svgPath('M196 -16L154 60'),
        strokeP(kBlack, 13, cap: StrokeCap.round)
          ..shader = svgLinearH(
            const Rect.fromLTRB(154, -16, 196, 60),
            st,
            stops,
          ),
      );
      canvas.drawPath(
        dashPath(svgPath('M104 -16L146 60M196 -16L154 60'), const [2.5, 3]),
        strokeP(op(kWhite, .35), 1),
      );
      dp(canvas, 'M140 52h20l-3 12h-14z', fillP(cmix(primary, .6, kBlack)));

      // the badge
      canvas.save();
      canvas.rotate(jr * math.pi / 180);
      canvas.translate(0, lift);
      rotateAbout(canvas, sway + swing, hx, hy);
      _badge(canvas, f, p, l1, l2, r, chipO, nb, lc, ledO, sheenO, sheenX);
      canvas.restore();

      tagPill1(canvas, 22, 'Checked in', c.ok, bad != null ? 0 : done);
      if (bad != null) {
        final e = f.errKind != null && f.errKind != 'offline'
            ? runOf(f.err, errorMs, 260)
            : 1.0;
        errPill1(canvas, 22, bad, c, e: e, dx: -8, dy: 0);
      }
    });
  }

  void _badge(
    Canvas canvas,
    AuHeroFrame f,
    double p,
    double l1,
    double l2,
    double r,
    double chipO,
    double nb,
    Color lc,
    double ledO,
    double sheenO,
    double sheenX,
  ) {
    final c = f.colors, primary = c.primary;
    Paint metal(Rect b) =>
        Paint()..shader = svgLinearD(b, _metal, const [0, .5, 1]);
    canvas.drawRRect(
      rrect(144, 60, 12, 12, 3),
      metal(const Rect.fromLTWH(144, 60, 12, 12)),
    );
    // `M150 70v16` stroked url(#jbMt): a zero-width box, so SVG ignores the objectBoundingBox
    // gradient and the stroke is not painted.
    canvas.drawCircle(
      const Offset(150, 77),
      5.5,
      strokeP(kBlack, 2.4)
        ..shader = svgLinearD(ell(150, 77, 5.5, 5.5), _metal, const [0, .5, 1]),
    );
    // the card and its two drop shadows
    final card = rrect(92, 82, 116, 138, 12);
    canvas.save();
    canvas.clipRect(
      const Rect.fromLTWH(92 - 116 * .3, 82 - 138 * .2, 116 * 1.6, 138 * 1.6),
    );
    dropShadows(
      canvas,
      [(3, 2, op(kBlack, .25)), (16, 12, op(kBlack, .35))],
      () {
        canvas.drawRRect(
          card,
          Paint()
            ..shader = bbLinear(
              card.outerRect,
              0,
              0,
              .4,
              1,
              const [Color(0xFFFFFFFF), Color(0xFFE9EBEF)],
              const [0, 1],
            ),
        );
      },
    );
    canvas.restore();

    canvas.save();
    canvas.clipRRect(card);
    const hd = Rect.fromLTWH(92, 82, 116, 36);
    canvas.drawRect(
      hd,
      Paint()
        ..shader = bbLinear(
          hd,
          0,
          0,
          1,
          1,
          [cmix(primary, .82, kWhite), cmix(primary, .78, kBlack)],
          const [0, 1],
        ),
    );
    dp(canvas, 'M92 118h116', strokeP(op(kBlack, .12), 1));
    canvas.drawRRect(rrect(136, 89, 28, 7, 3.5), fillP(op(kBlack, .45)));
    canvas.drawCircle(
      const Offset(194, 104),
      6,
      strokeP(op(c.onPrimary, .85), 2),
    );
    canvas.drawCircle(const Offset(194, 104), 2, fillP(op(c.onPrimary, .85)));
    canvas.drawRRect(
      rrect(102, 128, 46, 54, 8),
      fillP(const Color(0xFFEEF0F3)),
    );
    if (1 - p > 0) {
      canvas.drawPath(
        dashPath(rectOutline(103, 129, 44, 52, 7), const [3, 3]),
        strokeP(op(const Color(0xFFB9C0CA), 1 - p), 1.4),
      );
    }
    // the photo
    layer(canvas, p, () {
      canvas.save();
      canvas.translate(0, (1 - io(p)) * 8);
      canvas.clipRRect(rrect(102, 128, 46, 54, 8));
      canvas.drawRect(
        const Rect.fromLTWH(102, 128, 46, 54),
        fillP(cmix(primary, .16, const Color(0xFFF2F4F7))),
      );
      dp(
        canvas,
        'M104 186c2-14 10-20 21-20s19 6 21 20z',
        fillP(cmix(primary, .55, const Color(0xFF1F2430))),
      );
      dp(
        canvas,
        'M120 162h10v7c0 3-10 3-10 0z',
        fillP(const Color(0xFFC38D6C)),
      );
      canvas.drawOval(ell(125, 150, 10, 11.5), fillP(const Color(0xFFD9A787)));
      dp(
        canvas,
        'M114.5 149c-1-9 5-14 11-14s11.5 4 10.5 13c-3-5-7-6-11-6s-8 2-10.5 7z',
        fillP(const Color(0xFF3A2A22)),
      );
      canvas.drawOval(ell(121, 146, 3, 2), fillP(op(kWhite, .22)));
      canvas.restore();
    });
    drawRect(canvas, 158, 132, l1, 7, 3.5, fillP(_ink));
    drawRect(canvas, 158, 145, l2, 5, 2.5, fillP(const Color(0xFF8A919C)));
    // the role
    layer(canvas, r, () {
      canvas.save();
      canvas.translate((1 - io(r)) * -6, 0);
      final rr = rrect(158, 158, 38, 13, 6.5);
      canvas.drawRRect(rr, fillP(cmix(primary, .18, kWhite)));
      canvas.drawRRect(rr, strokeP(cmix(primary, .45, kWhite), 1));
      canvas.drawCircle(const Offset(165, 164.5), 2.4, fillP(primary));
      canvas.drawRRect(
        rrect(171, 163, 19, 3, 1.5),
        fillP(cmix(primary, .7, kBlack)),
      );
      canvas.restore();
    });
    // the chip
    layer(canvas, chipO, () {
      const cb = Rect.fromLTWH(102, 190, 24, 18);
      canvas.drawRRect(
        rrect(102, 190, 24, 18, 4),
        Paint()
          ..shader = bbLinear(
            cb,
            0,
            0,
            1,
            1,
            const [Color(0xFFF3D78A), Color(0xFFC9973F), Color(0xFFECC56B)],
            const [0, .5, 1],
          ),
      );
      dp(
        canvas,
        'M102 199h24M114 190v18M108 194.5h12M108 203.5h12',
        strokeP(const Color(0xFF9C7426), .8),
      );
    });
    // the barcode
    for (var i = 0; i < _bars.length; i++) {
      final (x, w) = _bars[i];
      canvas.drawRect(
        Rect.fromLTWH(x, 190, w, 16),
        fillP(op(_ink, i < nb ? 1 : .1)),
      );
    }
    // the status light
    if (lc != const Color(0xFFC4C9D0)) {
      canvas.drawCircle(
        const Offset(200, 198),
        3.6,
        fillP(op(lc, ledO))..maskFilter = blurM(1.5),
      );
    }
    canvas.drawCircle(const Offset(200, 198), 3.6, fillP(op(lc, ledO)));
    // the sheen
    if (sheenO > 0) {
      canvas.save();
      rotateAbout(canvas, 18, 150, 150);
      final sh = Rect.fromLTWH(sheenX, 70, 40, 170);
      canvas.drawRect(
        sh,
        Paint()
          ..shader = svgLinearH(
            sh,
            [op(kWhite, 0), op(kWhite, .75 * sheenO), op(kWhite, 0)],
            const [0, .5, 1],
          ),
      );
      canvas.restore();
    }
    canvas.restore();
  }
}
