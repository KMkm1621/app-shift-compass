import 'dart:math' as math;

import 'package:flutter/painting.dart';

import '../../engine/color.dart';
import '../../engine/css.dart';
import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../auto/kit.dart';
import '../auto/util.dart';
import 'common.dart';

/// heroes/motifs/sports.js `sports-board`: a coach's whiteboard with a pitch drawn in marker. As
/// you fill the form the team's magnets are placed one by one, then the marker draws the runs. Your
/// magnet waits on the tray; sending, it lifts; you're in, it slides into the striker's spot with a
/// ring and a check and a "Selected" tag pops. An error knocks it back to the tray; offline the
/// board greys.
class SportsBoardHero extends AuVectorHero {
  const SportsBoardHero();

  @override
  Size get viewBox => const Size(300, 230);

  /// The magnet's knock (400 ms); the error pill's drop-in is 260 ms.
  @override
  int get errorMs => 400;

  /// The HTML repaints on its idle tick but draws nothing from the time.
  @override
  bool get idle => false;

  static const _spots = [
    (56.0, 111.0),
    (94.0, 74.0),
    (94.0, 148.0),
    (126.0, 111.0),
    (170.0, 62.0),
    (170.0, 160.0),
  ];
  static const double mex = 214, mey = 111, benchX = 250, benchY = 208;
  static const _xs = [(198.0, 74.0), (206.0, 150.0), (244.0, 111.0)];
  static const _runs = [
    'M137 104C162 88 186 92 200 104',
    'M178 70C192 80 198 90 204 99',
  ];
  static const _heads = ['M193 98l8 6-9 3', 'M197 96l7 4 0-8'];
  static const _star =
      'M0 -4.6l1.4 2.9 3.2.4-2.3 2.2.6 3.2L0 2.6l-2.9 1.5.6-3.2-2.3-2.2 3.2-.4z';

  /// `mag(cls, fill, rim)`: a magnet at the origin; [fill] is a radial gradient's stops.
  static void _mag(Canvas canvas, List<Color> fill, Color rim) {
    final sh = ell(1.6, 3, 10, 9);
    clipped(canvas, filterRegion(sh, .5), () {
      canvas.drawOval(sh, fillP(op(kBlack, .18))..maskFilter = blurM(1.6));
    });
    canvas.drawCircle(Offset.zero, 10, fillP(rim));
    const b = Rect.fromLTRB(-8.4, -8.4, 8.4, 8.4);
    canvas.drawCircle(
      Offset.zero,
      8.4,
      Paint()
        ..shader = svgRadial(b, const Offset(.35, .3), .8, fill, const [
          0,
          .6,
          1,
        ]),
    );
    canvas.drawPath(
      svgPath('M-6 -3a7 7 0 0 1 8-4'),
      strokeP(op(kWhite, .55), 1.8, cap: StrokeCap.round),
    );
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final c = f.colors, q = f.q, bad = f.state;
    final done = sp(q, .93, 1), off = bad == 'offline';
    final mk = cmix(c.ink, .52, kWhite);
    final team = [
      cmix(c.primary, .7, kWhite),
      c.primary,
      cmix(c.primary, .7, kBlack),
    ];
    final rim = cmix(c.primary, .6, kBlack);
    final r = sp(q, .76, .86);
    final spotO = bad != null ? 0.0 : sp(q, .8, .86) * (1 - done);
    // you: wait on the tray, lift while sending, slide in and land when you are in
    final lift = bad != null ? 0.0 : sp(q, .86, .92),
        m = bad != null ? 0.0 : io(done);
    final x = lerp(benchX, mex, m),
        y =
            lerp(benchY, mey, m) -
            40 * math.sin(math.pi * m) -
            5 * lift * (1 - m);
    final land = 1.28 + .12 * lift * (1 - m);
    final ckK = sp(done, .7, 1);
    final ckO = bad != null ? 0.0 : ckK;
    final pz = sp(done, .75, 1);
    final pulseO = bad != null ? 0.0 : (pz > 0 && pz < 1 ? .9 * (1 - pz) : 0.0);
    final jo = joltOf(f, errorMs, 400);
    final kn = jo == null
        ? const [0.0]
        : waapi(
            jo,
            const [0, .6, 1],
            const [
              [-16],
              [3],
              [0],
            ],
          );

    filtered(
      canvas,
      sat: off ? .1 : null,
      bright: off ? .95 : 1,
      opacity: off ? .8 : 1,
      () {
        final fl = ell(150, 224, 130, 6);
        clipped(canvas, filterRegion(fl, .3), () {
          canvas.drawOval(fl, fillP(op(kBlack, .14))..maskFilter = blurM(4));
        });
        canvas.drawPath(
          svgPath('M58 200l-8 22M242 200l8 22'),
          strokeP(const Color(0xFF9AA2AD), 4, cap: StrokeCap.round),
        );
        // the board
        const frame = Rect.fromLTWH(18, 20, 264, 186);
        canvas.drawRRect(
          rrect(18, 20, 264, 186, 11),
          Paint()
            ..shader = bbLinear(
              frame,
              0,
              0,
              1,
              1,
              const [Color(0xFFEEF1F4), Color(0xFFA7AFB9), Color(0xFFD6DBE1)],
              const [0, .5, 1],
            ),
        );
        canvas.drawRRect(
          rrect(18, 20, 264, 186, 11),
          strokeP(op(const Color(0xFF7B8490), .35), 1),
        );
        const face = Rect.fromLTWH(26, 28, 248, 170);
        canvas.drawRRect(
          rrect(26, 28, 248, 170, 5),
          Paint()
            ..shader = bbLinear(
              face,
              0,
              0,
              1,
              1,
              const [
                Color(0xFFFFFFFF),
                Color(0xFFF6F8FA),
                Color(0xFFFFFFFF),
                Color(0xFFEEF1F5),
              ],
              const [0, .45, .55, 1],
            ),
        );
        canvas.drawPath(
          svgPath('M30 32l70 0-40 162h-30z'),
          fillP(op(kWhite, .45)),
        );
        // the pitch in marker
        final mp = strokeP(mk, 2, cap: StrokeCap.round, join: StrokeJoin.round);
        canvas.drawPath(
          svgPath(
            'M41 43C110 41.5 190 42.5 259 42.6L259.5 180C190 181 110 180 40.5 180.4Z',
          ),
          mp,
        );
        canvas.drawPath(svgPath('M150 43.5C150.6 90 149.6 140 150.3 180'), mp);
        canvas.drawCircle(const Offset(150, 111), 20, mp);
        canvas.drawCircle(const Offset(150, 111), 1.6, fillP(mk));
        canvas.drawCircle(const Offset(150, 111), 1.6, mp);
        canvas.drawPath(svgPath('M41 84H70V138H41M259 84H230V138H259'), mp);
        canvas.drawPath(svgPath('M41 100H35V122H41M259 100H265V122H259'), mp);
        for (final (ax, ay) in _xs) {
          canvas.drawPath(
            svgPath('M${ax - 5} ${ay - 5}l10 10M${ax + 5} ${ay - 5}l-10 10'),
            strokeP(mk, 2.2, cap: StrokeCap.round),
          );
        }
        // the runs, drawn by the marker
        final rp = strokeP(
          c.primary,
          2.4,
          cap: StrokeCap.round,
          join: StrokeJoin.round,
        );
        for (final d in _runs) {
          if (r > 0) canvas.drawPath(svgTrim(svgPath(d), r), rp);
        }
        final ho = sp(r, .85, 1);
        if (ho > 0) {
          final hp = strokeP(
            op(c.primary, ho),
            2.4,
            cap: StrokeCap.round,
            join: StrokeJoin.round,
          );
          for (final d in _heads) {
            canvas.drawPath(svgPath(d), hp);
          }
        }
        if (spotO > 0) {
          canvas.drawPath(
            dashPath(circlePath(mex, mey, 12), const [3, 3]),
            strokeP(op(c.primary, spotO), 1.8),
          );
        }
        // the tray and the marker on it
        canvas.drawRRect(
          rrect(70, 200, 160, 8, 3),
          fillP(const Color(0xFFB9C0C9)),
        );
        canvas.drawRRect(rrect(70, 200, 160, 2, 1), fillP(op(kWhite, .6)));
        canvas.drawRRect(
          rrect(98, 196, 46, 6, 3),
          fillP(const Color(0xFFF4F5F7)),
        );
        canvas.drawRRect(
          rrect(98, 196, 46, 6, 3),
          strokeP(const Color(0xFFC4CAD2), .8),
        );
        canvas.drawRRect(rrect(134, 195.5, 16, 7, 3), fillP(c.primary));
        // the team
        for (var i = 0; i < _spots.length; i++) {
          final k = sp(q, .18 + i * .1, .25 + i * .1);
          final (sx, sy) = _spots[i];
          final o = math.min(1.0, k * 2.5);
          layer(canvas, o, () {
            canvas.save();
            canvas.translate(sx, tf(sy - 14 * (1 - outC(k)), 2));
            canvas.scale(tf(1.5 - .38 * back(k), 3));
            _mag(canvas, team, rim);
            canvas.restore();
          });
        }
        if (pulseO > 0) {
          canvas.drawCircle(
            const Offset(mex, mey),
            12 + 18 * pz,
            strokeP(op(c.ok, pulseO), 2.4),
          );
        }
        // you
        canvas.save();
        canvas.translate(0, kn[0]);
        canvas.translate(tf(x, 2), tf(y, 2));
        canvas.scale(tf(land, 3));
        if (bad != null && !off) canvas.rotate(-8 * math.pi / 180);
        _mag(canvas, [cmix(c.ink, .6, kWhite), c.ink, kBlack], kBlack);
        canvas.drawPath(svgPath(_star), fillP(kWhite));
        layer(canvas, ckO, () {
          canvas.save();
          canvas.translate(9, -9);
          canvas.scale(tf(.5 + .5 * back(ckK), 3));
          canvas.drawCircle(Offset.zero, 6.5, fillP(c.ok));
          canvas.drawCircle(Offset.zero, 6.5, strokeP(kWhite, 1.6));
          canvas.drawPath(
            svgPath('M-3 0l2 2 4-4'),
            strokeP(
              onOf(AuHex.color(c.hex['ok']!)),
              1.8,
              cap: StrokeCap.round,
              join: StrokeJoin.round,
            ),
          );
          canvas.restore();
        });
        canvas.restore();
        // the tags (round 1: the tag's opacity is done itself)
        final d = bad != null ? 0.0 : done;
        popPill(canvas, 150, 6, 'Selected', c.ok, d, opacity: d);
        if (bad != null) errPill(canvas, 150, 6, bad, c, e: errIn(f, errorMs));
      },
    );
  }
}
