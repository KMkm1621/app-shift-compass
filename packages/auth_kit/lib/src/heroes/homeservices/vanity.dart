import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'hs_util.dart';

/// heroes/motifs/homeservices-2.js `homeservices-vanity`: a lacquered vanity mirror in the brand
/// colour with a ring of bulbs, a lipstick and a brush jar. Every digit lights the next bulb round
/// the frame; while it sends a gleam crosses the glass; when you are in the glass blooms, sparkles
/// catch the corners and a "Glow time" tag pops. An error puts the bulbs out and rocks the mirror.
class HomeservicesVanityHero extends Rig2Hero {
  const HomeservicesVanityHero();

  @override
  String get word => 'Glow time';

  @override
  Offset get tagAt => const Offset(150, 101);

  @override
  int get errorMs => 420;

  static final List<(double, double)> _b = [
    for (var i = 0; i < 4; i++) (77.0, 146.0 - i * 30),
    for (var i = 0; i < 5; i++) (94.0 + i * 28, 28.0),
    for (var i = 0; i < 4; i++) (223.0, 56.0 + i * 30),
  ];
  static const _sparks = [
    (102.0, 56.0, 1.0),
    (198.0, 142.0, .8),
    (192.0, 60.0, .6),
  ];

  static Path _spark(double x, double y, double s) => svgPath(
    'M$x ${y - 9 * s}C${x + 1.2 * s} ${y - 1.2 * s} ${x + 1.2 * s} ${y - 1.2 * s} ${x + 9 * s} ${y}C${x + 1.2 * s} ${y + 1.2 * s} ${x + 1.2 * s} ${y + 1.2 * s} $x ${y + 9 * s}C${x - 1.2 * s} ${y + 1.2 * s} ${x - 1.2 * s} ${y + 1.2 * s} ${x - 9 * s} ${y}C${x - 1.2 * s} ${y - 1.2 * s} ${x - 1.2 * s} ${y - 1.2 * s} $x ${y - 9 * s}z',
  );

  static Paint _bl(Rect r) => Paint()
    ..shader = svgRadial(
      r,
      const Offset(.5, .5),
      .5,
      const [Color(0xF2FFF6D8), Color(0x80FFD98A), Color(0x00FFD98A)],
      const [0, .35, 1],
    );

  @override
  void paintScene(Canvas cv, AuHeroFrame f) {
    final C = f.colors, q = f.q, t = f.t, bad = f.state;
    final P = solid(C).c;
    const white = Color(0xFFFFFFFF), black = Color(0xFF000000);
    final err = bad != null && bad != 'offline';
    final send = sp(q, .86, .9), fin = bad != null ? 0.0 : sp(q, .92, 1);
    final n = _b.length;
    final lit = err ? 0.0 : n * sp(q, .04, .85);

    // halo and shadow
    final ho = f2(.15 * sp(lit, 0, n.toDouble()) + .5 * fin);
    if (ho > 0) {
      final h = ell(150, 96, 130, 96);
      cv.drawOval(h, _bl(h)..color = Color.fromRGBO(0, 0, 0, ho));
    }
    cv.drawOval(
      ell(150, 206, 120, 7),
      fillP(a(black, .22))..maskFilter = blur(5),
    );
    // the table
    final tb = svgPath('M22 178h256l10 16H12z');
    cv.drawPath(
      tb,
      Paint()
        ..shader = svgLinear(
          tb.getBounds(),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFF3EDE6), Color(0xFFD8CFC4)],
          const [0, 1],
        ),
    );
    cv.drawPath(svgPath('M12 194h276v8H12z'), fillP(const Color(0xFFB9AD9F)));
    cv.drawPath(svgPath('M22 178h256'), strokeP(a(white, .8), 1.2));
    rect(cv, 134, 168, 32, 12, 3, fillP(mixc(P, 60, black)));

    // the mirror (an error rocks it about 150 174)
    cv.save();
    if (jolting(f)) {
      final r = kf(const [0, -2, 1.2, 0], f.err, offs: const [0, .3, .65, 1]);
      cv.translate(150, 174);
      cv.rotate(rad(r));
      cv.translate(-150, -174);
    }
    const fr = Rect.fromLTWH(66, 16, 168, 158);
    cv.drawRRect(
      rr(66, 16, 168, 158, 22),
      Paint()
        ..shader = bboxLinear(
          fr,
          0,
          0,
          1,
          1,
          [mixc(P, 62, white), P, mixc(P, 58, black)],
          const [0, .45, 1],
        ),
    );
    cv.drawRRect(rr(66, 16, 168, 158, 22), strokeP(a(white, .35), 1.4));
    rect(cv, 88, 40, 124, 122, 13, fillP(mixc(P, 55, black)));
    cv.save();
    cv.clipRRect(rr(90, 42, 120, 118, 12));
    const gl = Rect.fromLTWH(90, 42, 120, 118);
    cv.drawRect(
      gl,
      Paint()
        ..shader = bboxLinear(
          gl,
          0,
          0,
          .7,
          1,
          [
            mixc(P, 14, const Color(0xFFEEF2F6)),
            mixc(P, 22, const Color(0xFFCFD7E0)),
            mixc(P, 30, const Color(0xFFA9B4C2)),
          ],
          const [0, .6, 1],
        ),
    );
    cv.drawPath(
      svgPath('M90 128q60-26 120-4v36H90z'),
      fillP(a(mixc(P, 26, const Color(0xFF8D97A6)), .55)),
    );
    if (fin > 0) {
      cv.drawRect(
        gl,
        Paint()
          ..shader = svgRadial(
            gl,
            const Offset(.5, .45),
            .6,
            const [Color(0xE6FFF4DC), Color(0x00FFF4DC)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, f2(fin)),
      );
    }
    cv.drawPath(svgPath('M104 42l-26 118h16l26-118z'), fillP(a(white, .26)));
    cv.drawPath(svgPath('M124 42l-26 118h6l26-118z'), fillP(a(white, .2)));
    final g = send > 0 && fin == 0
        ? (t != 0 ? (t * .7) % 1 : .5)
        : sp(fin, 0, .6);
    if (send > 0 || (fin > 0 && fin < .6)) {
      cv.save();
      skewX(cv, -18);
      final r = Rect.fromLTWH(f2(60 + 220 * g), 30, 40, 150);
      cv.drawRect(
        r,
        Paint()
          ..shader = svgLinear(
            r,
            Offset.zero,
            const Offset(1, 0),
            const [Color(0x00FFFFFF), Color(0xBFFFFFFF), Color(0x00FFFFFF)],
            const [0, .5, 1],
          ),
      );
      cv.restore();
    }
    cv.restore();
    // the bulbs
    for (final (i, (x, y)) in _b.indexed) {
      final k = sp(lit, i.toDouble(), i + .6);
      final fl = t != 0 && k > 0 && k < 1
          ? .7 + .3 * math.sin(t * 40 + i)
          : 1.0;
      cv.save();
      cv.translate(x, y);
      final go = f2(k * fl * (.75 + .25 * fin));
      if (go > 0) {
        final r = ell(0, 0, 15, 15);
        cv.drawOval(r, _bl(r)..color = Color.fromRGBO(0, 0, 0, go));
      }
      cv.drawCircle(
        const Offset(.8, 1.4),
        7.2,
        fillP(a(mixc(P, 50, black), .45)),
      );
      final br = ell(0, 0, 7, 7);
      cv.drawOval(
        br,
        Paint()
          ..shader = svgRadial(
            br,
            const Offset(.35, .3),
            .7,
            k > .5
                ? const [
                    Color(0xFFFFFFFF),
                    Color(0xFFFFF3CF),
                    Color(0xFFF2CF86),
                  ]
                : const [Color(0xFFF4F1EE), Color(0xFFA9A29C)],
            k > .5 ? const [0, .5, 1] : const [0, 1],
          ),
      );
      cv.drawCircle(const Offset(-2.2, -2.4), 1.8, fillP(a(white, .8)));
      cv.restore();
    }
    // the sparkles
    for (final (i, (x, y, s)) in _sparks.indexed) {
      final k = sp(fin, .3 + i * .15, .6 + i * .15);
      final tw = t != 0 ? .7 + .3 * math.sin(t * 3 + i * 2) : 1.0;
      final o = f2(k * tw);
      if (o <= 0) continue;
      cv.save();
      cv.translate(x, y);
      cv.scale(f2(.4 + .6 * back(k)));
      cv.rotate(rad(f2(45 * k)));
      cv.translate(-x, -y);
      cv.drawPath(_spark(x, y, s), fillP(a(white, o)));
      cv.restore();
    }
    cv.restore();

    // the lipstick
    cv.save();
    cv.translate(52, 178);
    rect(cv, -6, -26, 12, 26, 2, fillP(const Color(0xFF2B2A2F)));
    cv.drawRect(const Rect.fromLTWH(-6, -26, 3.5, 26), fillP(a(white, .18)));
    cv.drawPath(svgPath('M-4.6-26v-8l9.2-6v14z'), fillP(P));
    cv.drawPath(svgPath('M-4.6-26v-8l3-2v10z'), fillP(a(white, .3)));
    rect(cv, -7, -28, 14, 4, 1, fillP(const Color(0xFFC9A86A)));
    cv.restore();
    // the brush jar
    cv.save();
    cv.translate(250, 178);
    cv.drawPath(
      svgPath('M-12 0l-2-22h28L12 0z'),
      fillP(const Color(0xFFE9E3DC)),
    );
    cv.drawPath(svgPath('M-14-22h28'), strokeP(white, 1.4));
    cv.drawPath(
      svgPath('M-6-22l-6-26M0-22l1-30M6-22l9-24'),
      roundP(const Color(0xFF6B4A36), 2.6),
    );
    void tip(double cx, double cy, double rx, double ry, double rot, Color c) {
      cv.save();
      cv.translate(cx, cy);
      cv.rotate(rad(rot));
      cv.drawOval(ell(0, 0, rx, ry), fillP(c));
      cv.restore();
    }

    tip(-12, -49, 3.6, 6, -14, mixc(P, 40, const Color(0xFFF4D6C6)));
    tip(1, -54, 3.6, 6.4, 0, const Color(0xFF2B2A2F));
    tip(15, -47, 3.2, 5.4, 22, const Color(0xFFD9B48E));
    cv.drawPath(svgPath('M-12-14h12'), strokeP(a(black, .08), 10));
    cv.restore();
  }
}
