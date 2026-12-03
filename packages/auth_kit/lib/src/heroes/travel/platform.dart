import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../engine/color.dart';
import '../../engine/hero.dart';
import 'scene_kit.dart';

/// heroes/motifs/travel-2.js `travel-platform`: a vaulted station from the platform edge, a
/// roundel in the brand colour and a departure board that counts down. On the welcome only the
/// train's headlight glows in the tunnel; as you fill the form it runs in, carriage by carriage,
/// braking as the board reaches "Due". Sending, the door lamp lights; you're in, the doors slide
/// open and warm light spills over the yellow line ("All aboard"). An error holds the doors and
/// turns the lamp red; offline the station goes grey.
class TravelPlatformHero extends AuVectorHero {
  const TravelPlatformHero();

  @override
  Size get viewBox => const Size(300, 230);

  @override
  int get errorMs => 420;

  static const _w = Color(0xFFFFFFFF), _k = Color(0xFF000000);
  static const _arch = 'M14 196V64Q14 18 60 14H240Q286 18 286 64V196Z';

  @override
  void paint(Canvas canvas, AuHeroFrame f) {
    final C = f.colors, bad = f.state;
    final off = bad == 'offline', stop = bad != null && !off;
    group(
      canvas,
      filter: off
          ? CssFx.of([CssFx.grayscale(1), CssFx.brightness(.85)])
          : null,
      () {
        _scene(canvas, f, C, stop, off);
        tagOk2(canvas, C, 'All aboard', 150, 214, stop ? 0 : sp(f.q, .93, 1));
        tagErr2(canvas, f, 150, 214, errorMs);
      },
    );
  }

  void _scene(Canvas canvas, AuHeroFrame f, AuColors C, bool stop, bool off) {
    final q = f.q, t = f.t;
    final V = hx(vividHex(C));
    final done = stop ? 0.0 : sp(q, .93, 1);
    final arrive = .5 * eo(sp(q, .12, .45)) + .5 * eo(sp(q, .45, .88));

    canvas.drawOval(ell(150, 204, 130, 8), blurred(fillP(_k, .22), 5));
    canvas.save();
    canvas.clipPath(svgPath(_arch));
    const all = Rect.fromLTWH(0, 0, 300, 230);
    canvas.drawRect(
      all,
      shaderP(lin(all, 0, 0, 0, 1, [(0, hx('#c9c5bc')), (1, hx('#e9e6df'))])),
    );
    final ta = fillP(hx('#efece6')), tb = fillP(hx('#f3f1ec'));
    for (var r = 0; r < 9; r++) {
      for (var k = -1; k < 15; k++) {
        canvas.drawRRect(
          rrect(k * 22.0 + (r.isOdd ? 11 : 0), 30.0 + r * 12, 21, 11, 2.5),
          r.isOdd ? ta : tb,
        );
      }
    }
    canvas.drawRect(const Rect.fromLTWH(0, 26, 300, 4), fillP(hx('#d7d3ca')));
    for (final x in const [66.0, 234.0]) {
      canvas.save();
      canvas.translate(x, 58);
      canvas.drawRRect(rrect(-34, -9, 68, 18, 3), fillP(deepOf(C)));
      canvas.drawRect(const Rect.fromLTWH(-34, 5, 68, 4), fillP(V));
      canvas.drawCircle(const Offset(-24, -1), 4, fillP(_w));
      canvas.drawRRect(rrect(-16, -3, 34, 4, 2), fillP(_w, .85));
      canvas.restore();
    }
    canvas.drawPath(
      svgPath('M40 22h50M125 18h50M210 22h50'),
      strokeP(hx('#fffbea'), 3, cap: StrokeCap.round, a: .9),
    );
    final ga = off
        ? 0.0
        : (1 - sp(arrive, .5, .9)) * (.75 + (stop ? 0 : .25 * math.sin(t * 7)));
    final gr = ell(300, 128, 80, 54);
    canvas.drawOval(
      gr,
      shaderP(
        rad(gr, .5, .5, .5, [
          (0, so(hx('#fff3c8'), .9)),
          (1, so(hx('#fff3c8'), 0)),
        ]),
        ga,
      ),
    );

    // the train (tj takes the brakes' jolt)
    canvas.save();
    if (erring(f)) {
      canvas.translate(
        kf(sub(f, 420, 420), const [(0, 0), (.35, -7), (.7, 2), (1, 0)]),
        0,
      );
    }
    canvas.translate(150 + 380 * (1 - arrive), 0);
    _carriage(canvas, 244, false, V, off);
    _carriage(canvas, 0, true, V, off);
    final open = eo(sp(done, 0, .7)), ready = stop ? 1.0 : sp(q, .87, .91);
    canvas.drawRRect(rrect(-26, 76, 52, 82, 3), fillP(hx('#ffe7ae')));
    canvas.drawRect(const Rect.fromLTWH(-26, 76, 52, 10), fillP(hx('#fff6dc')));
    canvas.drawPath(svgPath('M0 80v78'), strokeP(hx('#b99556'), 2.4));
    canvas.drawRRect(
      rrect(-26, 118, 52, 18, 3),
      fillP(cmix(V, .45, hx('#c9a66a'))),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-26, 136, 52, 22),
      fillP(hx('#e9cf96')),
    );
    final door = [(0.0, cmix(V, .85, _w)), (1.0, cmix(V, .8, _k))];
    for (final side in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(23 * open * side, 0);
      final x0 = side < 0 ? -24.0 : 0.0;
      final dr = Rect.fromLTWH(x0, 76, 24, 82);
      canvas.drawRRect(
        RRect.fromRectAndRadius(dr, const Radius.circular(2)),
        shaderP(lin(dr, 0, 0, 0, 1, door)),
      );
      canvas.drawRRect(
        rrect(side < 0 ? -20 : 4, 84, 16, 26, 3),
        fillP(hx('#1d2430')),
      );
      canvas.drawRRect(
        rrect(side < 0 ? -6 : 3, 118, 3, 16, 1.5),
        fillP(_w, .5),
      );
      canvas.restore();
    }
    final lamp = stop
        ? C.error
        : off
        ? hx('#6b7078')
        : cmix(hx('#ffb547'), (ready * 100).round() / 100, hx('#6b7078'));
    canvas.drawRRect(rrect(-8, 66, 16, 5, 2.5), fillP(lamp));
    canvas.restore();

    // the platform
    final fl = const Rect.fromLTWH(0, 150, 300, 60);
    canvas.drawRect(
      fl,
      shaderP(lin(fl, 0, 0, 0, 1, [(0, hx('#8e8f94')), (1, hx('#5e6066'))])),
    );
    if (open > 0) {
      canvas.save();
      canvas.translate(150, 0);
      canvas.scale(.6 + .4 * open, 1);
      const sd = 'M-30 150H30L64 210H-64Z';
      canvas.drawPath(
        svgPath(sd),
        shaderP(
          lin(svgBox(sd), 0, 0, 0, 1, [
            (0, so(hx('#ffe7ae'), .85)),
            (1, so(hx('#ffe7ae'), 0)),
          ]),
          open,
        ),
      );
      canvas.restore();
    }
    canvas.drawRect(const Rect.fromLTWH(0, 150, 300, 3), fillP(hx('#c8c9cd')));
    canvas.drawRect(const Rect.fromLTWH(0, 156, 300, 7), fillP(hx('#f2c230')));
    final dot = fillP(_k, .18);
    for (var i = 0; i < 28; i++) {
      canvas.drawCircle(Offset(6.0 + i * 11, 159.5), 1.3, dot);
    }
    canvas.drawRect(const Rect.fromLTWH(0, 150, 300, 1), fillP(_w, .6));
    canvas.drawPath(
      svgPath('M14 64Q14 18 60 14H240Q286 18 286 64'),
      strokeP(_w, 3, a: .4),
    );
    canvas.restore();
    canvas.drawPath(
      svgPath('M14 196V64Q14 18 60 14H240Q286 18 286 64V196'),
      strokeP(_k, 2, a: .18),
    );

    // the board
    canvas.save();
    canvas.translate(150, 28);
    canvas.drawPath(svgPath('M-30 -16v8M30 -16v8'), strokeP(hx('#5b5e66'), 2));
    canvas.drawRRect(rrect(-44, -8, 88, 24, 5), fillP(hx('#16181d')));
    canvas.drawRRect(rrect(-41, -5, 82, 18, 3), fillP(hx('#0b0c0f')));
    final word = stop
        ? 'Held'
        : q >= .86
        ? 'Due'
        : q >= .55
        ? '1 min'
        : q >= .3
        ? '2 min'
        : '3 min';
    final ink = stop
        ? (C.hex['error'] == '#c4231b' ? hx('#ff6b5e') : C.error)
        : off
        ? hx('#777777')
        : hx('#ffb547');
    svgText(canvas, word, 0, 8.5, size: 12, color: ink, anchor: 'middle');
    canvas.restore();
  }

  void _carriage(Canvas canvas, double x0, bool lead, Color V, bool off) {
    canvas.save();
    canvas.translate(x0, 0);
    final body = lead
        ? 'M-96 66H112Q118 66 118 72V160H-150V118Q-148 80 -112 68Q-104 66 -96 66Z'
        : 'M-118 66H112Q118 66 118 72V160H-118V72Q-118 66 -112 66Z';
    canvas.drawPath(
      svgPath(body),
      shaderP(
        lin(svgBox(body), 0, 0, 0, 1, [
          (0, hx('#fbfbfc')),
          (.6, hx('#e3e6ea')),
          (1, hx('#b9bfc8')),
        ]),
      ),
    );
    final roof = lead
        ? 'M-100 66H114Q118 66 118 72V76H-124Q-116 68 -100 66Z'
        : 'M-116 66H114Q118 66 118 72V76H-118Q-118 68 -116 66Z';
    canvas.drawPath(svgPath(roof), fillP(hx('#9aa1ab'), .55));
    if (lead) {
      canvas.drawPath(
        svgPath('M-146 116Q-144 88 -120 76L-112 76V112Q-130 112 -146 116Z'),
        fillP(hx('#1d2430')),
      );
      canvas.drawPath(
        svgPath('M-136 100Q-132 88 -122 82'),
        strokeP(_w, 2, cap: StrokeCap.round, a: .35),
      );
      canvas.drawCircle(
        const Offset(-142, 138),
        4.5,
        fillP(hx(off ? '#9aa0a8' : '#fff6d8')),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-150, 150, 30, 10),
        fillP(hx('#2a2f38')),
      );
    }
    final bx = lead ? -146.0 : -118.0, bw = lead ? 264.0 : 236.0;
    canvas.drawRect(Rect.fromLTWH(bx, 124, bw, 11), fillP(V));
    canvas.drawRect(Rect.fromLTWH(bx, 135, bw, 2), fillP(_k, .16));
    for (final x in const [-74.0, -44.0, 46.0, 84.0]) {
      final w = rrect(x - 13, 84, 26, 30, 6);
      canvas.drawRRect(w, fillP(hx('#1d2430')));
      canvas.drawRRect(w, strokeP(_k, 1, a: .25));
      canvas.drawPath(svgPath('M${x - 9} 88h9l-8 22h-5z'), fillP(_w, .13));
    }
    canvas.drawPath(
      svgPath('M${lead ? -112 : -118} 78H118'),
      strokeP(_w, 1.5, a: .6),
    );
    canvas.drawRect(const Rect.fromLTWH(114, 74, 8, 84), fillP(hx('#3a3f48')));
    canvas.restore();
  }
}
