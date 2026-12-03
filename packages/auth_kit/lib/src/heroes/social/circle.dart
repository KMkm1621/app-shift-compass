import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../shopping/scene_kit.dart';
import 'common.dart';

/// heroes/motifs/social.js `social-circle`: six friends in a ring around an
/// empty seat. Two are there on the welcome, the others arrive two at a time
/// (at .5, .8) and link up with their neighbours; the seat pulses while it
/// sends; when you are in you take the seat, spokes reach every friend and a
/// ring of light goes out ("Joined"). An error leaves the seat empty (red
/// dashes, a shake) and the circle quiet; offline greys it.
class SocialCircleHero extends AuVectorHero {
  const SocialCircleHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const cx = 150.0, cy = 124.0, R = 74.0;
  static final List<Offset> pos = List.generate(6, (k) {
    final a = (k * 60) * math.pi / 180;
    return Offset(cx + math.cos(a) * R, cy + math.sin(a) * R * .9);
  });
  static const skin = [
    '#f2c9a5',
    '#a86b46',
    '#e0ad84',
    '#7a4a2f',
    '#f6d3b8',
    '#c68e63',
  ];
  static const hair = [
    '#2b1d16',
    '#1a1a1a',
    '#c98d45',
    '#3a2418',
    '#8a3b22',
    '#5a3a26',
  ];
  static const at = [.1, .5, .8, .1, .5, .8];
  static const _white = Color(0xFFFFFFFF), _eye = Color(0xFF2A1F1A);

  List<Color> _shirt(Color P) => [
    _white,
    P,
    hx('#2f3a4a'),
    hx('#f0d36a'),
    mix(P, .6, const Color(0xFF000000)),
    hx('#e4e7ec'),
  ];

  /// `face(k, r, bg)`: a round avatar (shirt, neck, head, hair style k, eyes, smile) with a white rim.
  void _face(
    Canvas canvas,
    int k,
    double r,
    Color bg,
    List<Color> shirt, {
    Color? shirtOver,
  }) {
    canvas.save();
    canvas.scale(r / 20);
    canvas.drawCircle(Offset.zero, 20, fillP(bg));
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 19)),
    );
    canvas.drawPath(
      svgPath('M-17 24C-17 9 17 9 17 24Z'),
      fillP(shirtOver ?? shirt[k]),
    );
    canvas.drawRect(const Rect.fromLTWH(-3, 2, 6, 7), fillP(hx(skin[k])));
    canvas.drawCircle(const Offset(0, -3), 8.5, fillP(hx(skin[k])));
    final h = fillP(hx(hair[k]));
    switch (k) {
      case 0:
        canvas.drawPath(
          svgPath('M-9-5C-9-16 9-16 9-5C9-9 4-12 0-12S-9-9-9-5Z'),
          h,
        );
      case 1:
        canvas.drawPath(
          svgPath(
            'M-11 8C-12-12-4-15 0-15S12-12 11 8L7 8C8-4 5-9 0-9S-8-4-7 8Z',
          ),
          h,
        );
      case 2:
        canvas.drawCircle(const Offset(0, -15), 4.5, h);
        canvas.drawPath(
          svgPath('M-9-4C-9-14 9-14 9-4C7-9 3-11 0-11S-7-9-9-4Z'),
          h,
        );
      case 3:
        for (final (x, y, rr) in const [
          (-7.0, -9.0, 4.0),
          (-2.0, -12.0, 4.4),
          (4.0, -11.5, 4.2),
          (8.0, -7.0, 3.6),
        ]) {
          canvas.drawCircle(Offset(x, y), rr, h);
        }
      case 4:
        final cap = fillP(shirt[(k + 2) % 6]);
        canvas.drawPath(svgPath('M-10-5C-10-15 10-15 10-5Z'), cap);
        canvas.drawPath(svgPath('M4-6H15V-4H4Z'), cap);
      default:
        canvas.drawPath(svgPath('M-9-3C-10-14 8-15 9-6L2-10C-2-6-6-5-9-3Z'), h);
    }
    canvas.drawCircle(const Offset(-3, -2.5), .9, fillP(_eye));
    canvas.drawCircle(const Offset(3, -2.5), .9, fillP(_eye));
    canvas.drawPath(
      svgPath('M-2.4 1.6Q0 3.4 2.4 1.6'),
      strokeP(_eye, .9, cap: StrokeCap.round),
    );
    canvas.restore();
    canvas.drawCircle(Offset.zero, 20, strokeP(_white, 2.6));
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, P = C.primary, q = f.q, t = f.t, bad = f.state;
    final still = sceneStill(f);
    final shirt = _shirt(P);
    final bgs = [
      for (final (k, a) in const [40, 18, 62, 28, 52, 12].indexed)
        mix(P, a / 100, hx(k % 2 == 1 ? '#ffe7c7' : '#dfe9ff')),
    ];

    final k = [for (var i = 0; i < 6; i++) sp(q, at[i] - .1, at[i])];
    final sending = sp(q, .86, .9), done = bad != null ? 0.0 : sp(q, .93, 1);

    // the glow (outside .sc-all)
    if (done > 0) {
      final r = ell(cx, cy, 140, 110);
      canvas.drawOval(
        r,
        shaderP(
          rad(r, .5, .5, .5, [(0, so(C.accent, .24)), (1, so(C.accent, 0))]),
          done,
        ),
      );
    }

    final off = bad == 'offline';
    group(
      canvas,
      filter: off
          ? CssFx.of([CssFx.saturate(.15), CssFx.brightness(.97)])
          : null,
      () {
        // the dotted orbit
        canvas.drawPath(
          dashed(svgEllipsePath(cx, cy, R, R * .9), 2, 5),
          strokeP(C.line, 1.2, a: .5),
        );
        // the ring of links (a group at .75)
        group(canvas, opacity: .75, () {
          for (var i = 0; i < 6; i++) {
            final a = pos[i], b = pos[(i + 1) % 6];
            final v = math.min(k[i], k[(i + 1) % 6]);
            canvas.drawPath(
              lineTo01(a.dx, a.dy, b.dx, b.dy, v),
              strokeP(P, 2, cap: StrokeCap.round, a: bad != null ? .25 : 1),
            );
          }
        });
        // the spokes when you are in
        for (var i = 0; i < 6; i++) {
          final v = sp(done, .25 + i * .06, .6 + i * .06);
          canvas.drawPath(
            lineTo01(cx, cy, pos[i].dx, pos[i].dy, v),
            strokeP(C.accent, 2.4, cap: StrokeCap.round),
          );
        }
        // the burst
        final bk = sp(done, .2, 1);
        final bo = .7 * math.sin(math.pi * bk);
        if (bo > 0) {
          canvas.drawCircle(
            const Offset(cx, cy),
            fx(30 + 90 * eo(bk), 1),
            strokeP(C.accent, 2, a: bo),
          );
        }
        // the empty seat (shakes on an error)
        group(canvas, opacity: 1 - done, () {
          canvas.save();
          var jx = 0.0;
          if (erring(f)) {
            jx = kf(sub(f, 400, 400), const [
              (0, 0),
              (.25, -7),
              (.5, 6),
              (.75, -3),
              (1, 0),
            ]);
          }
          canvas.translate(cx + jx, cy);
          final sc = fx(
            1 +
                .08 *
                    sending *
                    (1 - done) *
                    (still ? 1 : .6 + .4 * math.sin(t * 4)),
            3,
          );
          canvas.save();
          canvas.scale(sc);
          final seat = svgEllipsePath(0, 0, 26, 26);
          canvas.drawPath(seat, fillP(mix(P, .08, const Color(0x00000000))));
          canvas.drawPath(
            dashed(seat, 4, 4),
            strokeP(bad != null && bad != 'offline' ? C.error : P, 2),
          );
          canvas.restore();
          canvas.drawPath(
            svgPath('M-6 0h12M0-6v12'),
            strokeP(P, 2.4, cap: StrokeCap.round),
          );
          canvas.restore();
        });
        // you, in the seat
        group(canvas, opacity: math.min(1, done * 3), () {
          canvas.save();
          canvas.translate(cx, cy);
          canvas.scale(fx(.4 + .6 * back(done), 3));
          canvas.drawCircle(Offset.zero, 31, fillP(P));
          _face(canvas, 4, 26, mix(P, .3, _white), shirt, shirtOver: P);
          canvas.restore();
        });
        // the friends
        for (var i = 0; i < 6; i++) {
          final o =
              math.min(1.0, k[i] * 3) *
              (bad != null && bad != 'offline' ? .55 : 1);
          group(canvas, opacity: o, () {
            final s = fx(1.15 * (.3 + .7 * back(k[i])), 3);
            final bob = still ? 0.0 : fx(math.sin(t * 1.5 + i * 1.1) * 1.4, 2);
            canvas.save();
            canvas.translate(pos[i].dx, pos[i].dy + bob);
            canvas.scale(s);
            canvas.drawOval(
              ell(0, 22, 15, 3.4),
              fillP(const Color(0xFF000000), .12),
            );
            _face(canvas, i, 20, bgs[i], shirt);
            canvas.restore();
          });
        }
      },
    );

    // the tags
    final okk = bad != null ? 0.0 : sp(q, .96, 1);
    if (okk > 0) {
      canvas.save();
      canvas.translate(150, fx(16 + 8 * (1 - back(okk)), 2));
      scenePill(canvas, 'Joined', fill: C.ok, check: true, alpha: okk);
      canvas.restore();
    }
    if (bad != null) {
      var a = 1.0, y = 16.0;
      if (erring(f)) {
        final e = sub(f, 260, 400);
        a = kf(e, const [(0, 0), (1, 1)]);
        y = kf(e, const [(0, 8), (1, 16)]);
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
}
