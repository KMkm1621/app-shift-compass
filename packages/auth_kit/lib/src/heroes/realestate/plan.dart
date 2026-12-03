import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/hero.dart';
import '../../engine/svg.dart';
import '../assistant/scene_kit.dart';
import 'svg_lite.dart';

/// heroes/motifs/realestate.js `realestate-plan`: a new-homes app. A floor plan on drafting paper
/// draws itself as the form fills (outer walls, rooms and doors, windows in the brand colour,
/// furniture, a soft wash in each room). While it sends a pin hovers; when you are in it drops onto
/// the living room with a "Reserved" pill. An error rings a wall in red pen and nudges the sheet.
class RealestatePlanHero extends AuVectorHero {
  const RealestatePlanHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 400;

  static const _rooms = [
    (70.0, 46.0, 76.0, 78.0, .74),
    (146.0, 46.0, 48.0, 78.0, .77),
    (194.0, 46.0, 36.0, 46.0, .8),
    (70.0, 124.0, 160.0, 52.0, .83),
  ];
  static const _win = [
    (88.0, 46.0, 40.0, 0.0),
    (154.0, 46.0, 30.0, 0.0),
    (70.0, 134.0, 0.0, 30.0),
    (230.0, 132.0, 0.0, 34.0),
    (230.0, 56.0, 0.0, 22.0),
  ];
  // the furniture groups and their fill-box centres (transform-origin: center)
  static const _fur = [
    '<rect x="78" y="56" width="42" height="54" rx="3"/><rect x="82" y="60" width="16" height="10" rx="2.5"/><rect x="100" y="60" width="16" height="10" rx="2.5"/><path d="M78 80H120" fill="none"/><rect x="124" y="56" width="11" height="11" rx="2"/>',
    '<rect x="150" y="50" width="40" height="11" rx="1.5"/><circle cx="160" cy="55.5" r="3.2"/><circle cx="176" cy="55.5" r="2.2"/><circle cx="183" cy="55.5" r="2.2"/><circle cx="170" cy="96" r="9"/><rect x="167" y="81" width="6" height="4" rx="1"/><rect x="167" y="107" width="6" height="4" rx="1"/><rect x="155" y="93" width="4" height="6" rx="1"/><rect x="181" y="93" width="4" height="6" rx="1"/>',
    '<rect x="198" y="50" width="28" height="17" rx="7"/><ellipse cx="218" cy="80" rx="5" ry="6"/>',
    '<rect x="76" y="132" width="15" height="38" rx="3"/><rect x="76" y="132" width="5" height="38" rx="2"/><rect x="100" y="142" width="22" height="18" rx="3"/><ellipse cx="150" cy="151" rx="20" ry="13" fill="none" stroke-dasharray="2 2"/><rect x="220" y="134" width="6" height="30" rx="1.5"/><circle cx="208" cy="166" r="5"/><circle cx="208" cy="166" r="2" fill="{pen}" stroke="none" opacity=".4"/>',
  ];
  static const _furC = [
    Offset(106.5, 83),
    Offset(170, 80.5),
    Offset(212, 68),
    Offset(151, 151.5),
  ];

  @override
  void paint(Canvas cv, AuHeroFrame f) {
    final c0 = f.colors, q = f.q, t = f.t, bad = f.state;
    final pen = paperInk(c0).c, P = paperBrand(c0).c;
    const paper = Color(0xFFFBF8F1), white = Color(0xFFFFFFFF);
    final wash = mixc(P, 16, paper);
    final off = bad == 'offline';
    if (off) filterLayer(cv, grayscaleM(1), .65);
    final done = sp(q, .94, 1);

    // the glow (rplR: the app's own primary) and the shadow
    if (done > 0) {
      final g = ell(150, 120, 150, 110);
      cv.drawOval(
        g,
        Paint()
          ..shader = svgRadial(
            g,
            const Offset(.5, .5),
            .5,
            [a(c0.primary, .3), a(c0.primary, 0)],
            const [0, 1],
          )
          ..color = Color.fromRGBO(0, 0, 0, done),
      );
    }
    cv.drawOval(
      ell(152, 208, 112, 9),
      fillP(a(const Color(0xFF000000), .16))..maskFilter = blur(6),
    );

    // the sheet (rotate(-2 150 115)); an error nudges it (CSS translate, outside the transform)
    cv.save();
    if (jolting(f)) {
      cv.translate(
        kf(const [0, -5, 4, -2, 0], f.err, offs: const [0, .25, .55, .8, 1]),
        0,
      );
    }
    cv.translate(150, 115);
    cv.rotate(rad(-2));
    cv.translate(-150, -115);
    final sheet = rectPath(34, 22, 232, 184, 4);
    cv.drawPath(sheet, fillP(paper));
    // the grid (8 × 8 pattern of M8 0H0V8, stroke .8: half of each line falls inside its tile)
    cv.save();
    cv.clipPath(sheet);
    final grid = Path();
    for (var x = 32.0; x <= 266; x += 8) {
      grid.addRect(Rect.fromLTWH(x, 22, .4, 184));
    }
    for (var y = 16.0; y <= 206; y += 8) {
      grid.addRect(Rect.fromLTWH(34, y, 232, .4));
    }
    cv.drawPath(grid, fillP(a(P, .09)));
    cv.restore();
    cv.drawPath(sheet, strokeP(a(const Color(0xFF000000), .08), 1));
    cv.drawPath(
      svgPath('M266 186v20h-20z'),
      fillP(a(const Color(0xFF000000), .05)),
    );
    for (final (x, y, w, h, at) in _rooms) {
      final o = sp(q, at - .05, at);
      if (o > 0) cv.drawRect(Rect.fromLTWH(x, y, w, h), fillP(a(wash, o)));
    }
    final dimO = math.max(sp(q, .05, .1), sp(q, .22, .3));
    if (dimO > 0) {
      groupAlpha(cv, dimO);
      cv.drawPath(svgPath('M70 36H230M70 32v8M230 32v8'), strokeP(pen, .9));
      cv.drawRect(const Rect.fromLTWH(132, 30, 36, 12), fillP(paper));
      text(cv, '9.6 m', 150, 39.5, 9, 600, pen, anchor: 'middle');
      cv.restore();
    }
    cv.drawPath(
      dashPath(
        svgPath(
          'M110 176H70V46H230V176H132M146 46V106M70 124H96M116 124H230M194 46V70M194 88V92H230',
        ),
        const [3, 3],
        0,
        unit: null,
      ),
      strokeP(a(P, .35), 1),
    );
    final fo = sp(q, .02, .3);
    cv.drawPath(
      svgTrim(svgPath('M110 176H70V46H230V176H132'), eo(fo)),
      strokeP(
        a(pen, .25 + .75 * math.min(1, fo * 2)),
        5,
        cap: StrokeCap.square,
      ),
    );
    cv.drawPath(
      svgTrim(
        svgPath('M146 46V106M70 124H96M116 124H230M194 46V70M194 88V92H230'),
        eo(sp(q, .32, .45)),
      ),
      strokeP(pen, 3.2, cap: StrokeCap.square),
    );
    final doorO = sp(q, .42, .5);
    if (doorO > 0) {
      groupAlpha(cv, doorO);
      final dp = strokeP(pen, 1);
      for (final (l, arc) in const [
        ('M96 124V104', 'M96 104A20 20 0 0 1 116 124'),
        ('M194 88H212', 'M212 88A18 18 0 0 0 194 70'),
        ('M132 176V154', 'M132 154A22 22 0 0 0 110 176'),
      ]) {
        cv.drawPath(svgPath(l), dp);
        cv.drawPath(dashPath(svgPath(arc), const [2, 2], 0, unit: null), dp);
      }
      cv.restore();
    }
    final winO = sp(q, .5, .6);
    if (winO > 0) {
      groupAlpha(cv, winO);
      for (final (x, y, w, h) in _win) {
        cv.drawRect(
          Rect.fromLTWH(
            x - (w != 0 ? 0 : 3),
            y - (h != 0 ? 0 : 3),
            w != 0 ? w : 6,
            h != 0 ? h : 6,
          ),
          fillP(P),
        );
        cv.drawPath(
          svgPath('M$x $y${w != 0 ? 'h$w' : 'v$h'}'),
          strokeP(white, 1.4),
        );
      }
      cv.restore();
    }
    final penHex = hexOf(pen);
    for (var i = 0; i < 4; i++) {
      final k = sp(q, .55 + i * .04, .62 + i * .04);
      if (k <= 0) continue;
      final c = _furC[i], s = .85 + .15 * back(k);
      cv.save();
      cv.translate(c.dx, c.dy);
      cv.scale(s);
      cv.translate(-c.dx, -c.dy);
      groupAlpha(cv, k);
      svgLite(
        cv,
        _fur[i].replaceAll('{pen}', penHex),
        attrs:
            'fill="${hexOf(paper)}" stroke="$penHex" stroke-width="1.2" stroke-linejoin="round"',
      );
      cv.restore();
      cv.restore();
    }
    // the red pen ring (an error; draws itself over 300 ms)
    if (bad != null && !off) {
      var dOff = 0.0, ro = 1.0;
      if (jolting(f)) {
        final e = kEase.transform(sub(f.err, 300, errorMs));
        dOff = 100 * (1 - e);
        ro = e;
      }
      cv.drawPath(
        dashPath(
          Path()..addOval(
            Rect.fromCircle(center: const Offset(106, 124), radius: 15),
          ),
          const [5, 3],
          dOff,
          unit: null,
        ),
        strokeP(a(c0.error, ro), 2.4),
      );
    }
    // the pencil works the line being drawn, then rests in the corner
    final working = q > .2 && q < .86 && bad == null;
    final wob = math.sin(t * 9) * 1.4;
    cv.save();
    cv.translate(236 - (working ? 6 : 0), 176 - (working ? 6 + wob : 0));
    cv.rotate(rad(-38 + (working ? 4 : 0)));
    cv.drawRRect(
      rr(0, -4, 58, 8, 1.5),
      Paint()
        ..shader = svgLinear(
          const Rect.fromLTWH(0, -4, 58, 8),
          Offset.zero,
          const Offset(0, 1),
          const [Color(0xFFFFD76A), Color(0xFFF2B632), Color(0xFFC98A14)],
          const [0, .5, 1],
        ),
    );
    cv.drawPath(svgPath('M0-4L-12 0 0 4z'), fillP(const Color(0xFFF1D7B0)));
    cv.drawPath(svgPath('M-8.5-1.2L-12 0-8.5 1.2z'), fillP(pen));
    cv.drawRRect(rr(54, -4, 7, 8, 1.5), fillP(const Color(0xFFE78CA0)));
    cv.drawRect(
      const Rect.fromLTWH(52, -4.4, 3, 8.8),
      fillP(const Color(0xFFC0C4CC)),
    );
    cv.restore();
    cv.restore(); // the sheet

    // the pin hovers while it sends and drops when you are in
    final hover = sp(q, .86, .9), dk = back(done), fl = math.sin(t * 3) * 2;
    final pinO = math.max(.55 * hover * (1 - done), done);
    if (pinO > 0) {
      groupAlpha(cv, pinO);
      cv.drawOval(
        ell(150, 150, 6 + 4 * dk, 3.4),
        fillP(a(const Color(0xFF000000), .1 + .18 * done)),
      );
      cv.save();
      cv.translate(0, -34 * (1 - dk) - (done < 1 ? fl * hover : 0));
      final body = svgPath(
        'M150 150c-3-8-16-16-16-30a16 16 0 0 1 32 0c0 14-13 22-16 30z',
      );
      cv.drawPath(
        body,
        Paint()
          ..shader = svgLinear(
            body.getBounds(),
            Offset.zero,
            const Offset(1, 1),
            [mixc(P, 70, white), P, mixc(P, 70, const Color(0xFF000000))],
            const [0, .6, 1],
          ),
      );
      cv.drawPath(svgPath('M141 121l9-8 9 8v9h-18z'), fillP(white));
      cv.drawRect(const Rect.fromLTWH(147.5, 124, 5, 6), fillP(P));
      cv.drawPath(
        svgPath('M140 112a14 14 0 0 1 8-6'),
        strokeP(a(white, .5), 2, cap: StrokeCap.round),
      );
      cv.restore();
      cv.restore();
    }

    okPill(cv, c0, 'Reserved', 150, 10, done);
    errPill(cv, f, 150, 10, errorMs);
    if (off) cv.restore();
  }
}
