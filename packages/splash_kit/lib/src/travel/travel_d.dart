// Travel splashes D (variants/trv-d.js) — car rental, transit, maps.
// Frame 0 is background only, intro ≤ 1000 ms, the name lands last. Drawn
// flat in the args colours (no photos).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the trv-d.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _tab = [ui.FontFeature.tabularFigures()];

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

Widget _circle(Color color, {List<BoxShadow>? shadow}) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow));

/// `title(c, top, {size, cls, gap})`: the name over the tagline, an absolute
/// `.sp-col` across the stage at [top].
Widget _title(SplashCtx c, String p, double top, {double size = 46, bool sans = false, double gap = 12}) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('$p-word', child: Line(c.a.brand, sans ? SplashFonts.wordSans(c.ink, size: size) : SplashFonts.word(c.ink, size: size))),
        SizedBox(height: gap),
        Part('$p-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, delay, tagDelay = delay + 80)`.
List<Tk> _nameIn(String p, num delay, [num? tagDelay]) => [
      Moves.blurIn('$p-word', delay, 320, 10),
      Moves.fadeUp('$p-tag', tagDelay ?? delay + 80, 260, 6),
    ];

/// An inline `<svg>` mark in an absolutely placed div: the div is one line
/// strut taller than the svg (Inter 14 / 1.45, +5.3 px below it, measured
/// in food_d), which moves its transform origin; the svg sits at its top.
Widget _inlineMark(Widget svg, double size) => SizedBox(width: size, height: size + 5.3, child: Align(alignment: Alignment.topCenter, child: svg));

/// A rounded rect turned [deg] about ([cx], [cy]) — an SVG
/// `<rect … transform="rotate(deg cx cy)">`.
Path _turnedRect(double x, double y, double w, double h, double rx, double deg, double cx, double cy) =>
    SvgXf.rotate(deg, cx, cy).apply(Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(rx))));

/// CSS radii that overflow their box are scaled down together (CSS
/// Backgrounds §5.5): [tl] [tr] [br] [bl] on a [w] × [h] box.
BorderRadius _cssRadii(double w, double h, double tl, double tr, double br, double bl) => cssRadii(w, h, tl, tr, br, bl);

/// A box-shadow under a box with a transparent middle (the ticket punch's
/// ring): CSS paints a box-shadow only outside the border box.
class _OuterShadowPainter extends CustomPainter {
  _OuterShadowPainter(this.shadow);
  final BoxShadow shadow;
  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    canvas.save();
    canvas.clipPath(Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(box.inflate(200))
      ..addOval(box));
    canvas.drawOval(box.shift(shadow.offset).inflate(shadow.spreadRadius), shadow.toPaint());
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter o) => o.shadow != shadow;
}

/// The paper map of trv-map-fold (300 × 210).
const _mapVb = Rect.fromLTWH(0, 0, 300, 210);
const _mapArt = SvgPaint(viewBox: _mapVb, width: 300, height: 210, shapes: [
  SvgShape.rect(0, 0, 300, 210, fill: Color(0xFFF5EDD9)),
  SvgShape.rect(18, 20, 76, 56, rx: 10, fill: Color(0xFFBCD6A3)),
  SvgShape.rect(214, 138, 68, 52, rx: 10, fill: Color(0xFFBCD6A3)),
  SvgShape.path('M-10 158C60 126 110 196 180 164S270 120 310 136', stroke: Color(0xFF91C4E2), width: 18),
  SvgShape.path('M0 104H300', stroke: Color(0xFFDED3B8), width: 11),
  SvgShape.path('M150 0V210', stroke: Color(0xFFDED3B8), width: 11),
  SvgShape.path('M10 206 118 110 300 38', stroke: Color(0xFFDED3B8), width: 11),
  SvgShape.path('M0 104H300', stroke: _white, width: 7),
  SvgShape.path('M150 0V210', stroke: _white, width: 7),
  SvgShape.path('M10 206 118 110 300 38', stroke: _white, width: 7),
  SvgShape.rect(166, 16, 22, 16, rx: 3, fill: Color(0xFFE6DBC0)),
  SvgShape.rect(194, 16, 16, 16, rx: 3, fill: Color(0xFFE6DBC0)),
  SvgShape.rect(166, 60, 16, 22, rx: 3, fill: Color(0xFFE6DBC0)),
  SvgShape.rect(40, 124, 22, 16, rx: 3, fill: Color(0xFFE6DBC0)),
  SvgShape.rect(68, 150, 18, 18, rx: 3, fill: Color(0xFFE6DBC0)),
]);

const _stageVb = Rect.fromLTWH(0, 0, 390, 844);

/// A full-stage SVG layer (`<svg viewBox="0 0 390 844">` at the stage origin).
Widget _stageSvg(Widget child) => _at(0, 0, 390, 844, child);

final List<SplashDef> travelD = [
  // ===================== CAR RENTAL ===========================================

  // 1 — Key fob
  SplashDef(
    id: 'trv-key-fob',
    cat: 'travel',
    sub: 'carrental',
    name: 'Key fob',
    line: 'A key fob rises, its button is pressed, two headlights blink softly twice and the logo is left lit on the button.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Roamer', 'tagline': 'Tap, unlock, drive', 'mark': 'monogram', 'bg': '#15171c', 'ink': '#f3efe6', 'accent': '#ffb547', 'homeBg': '#f6f5f2', 'homeInk': '#15171c'},
    build: (c) {
      final glow = [cssShadow(0, 0, 26, cmix(c.accent, .55, transparent), spread: 6)];
      final letter = c.a.brand.trim().isEmpty ? '' : c.a.brand.trim()[0].toUpperCase();
      Widget light(int i, BorderRadius r) => _at(
            i == 0 ? 46 : 282,
            320,
            62,
            20,
            Part('kf-light$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: r, boxShadow: glow))),
          );
      final soft = cmix(c.ink, .30, c.bg);
      return StageBox(children: [
        light(0, _cssRadii(62, 20, 6, 20, 12, 18)),
        light(1, _cssRadii(62, 20, 20, 6, 18, 12)),
        _at(
          147,
          244,
          96,
          152,
          Part(
            'kf-fob',
            child: Stack(clipBehavior: Clip.none, children: [
              _at(32, -28, 32, 32, DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.ink, .40, c.bg), width: 4)))),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: cmix(c.ink, .13, c.bg),
                    borderRadius: BorderRadius.circular(42),
                    boxShadow: [cssShadow(0, 18, 30, const Color.fromRGBO(0, 0, 0, .35))],
                  ),
                ),
              ),
              Positioned.fill(child: InsetShadow(color: cmix(c.ink, .22, transparent), spread: 1.5, radius: 42)),
              _at(26, 24, 16, 7, DecoratedBox(decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(4)))),
              _at(54, 24, 16, 7, DecoratedBox(decoration: BoxDecoration(color: soft, borderRadius: BorderRadius.circular(4)))),
              _at(
                20,
                58,
                56,
                56,
                Part(
                  'kf-btn',
                  child: Stack(children: [
                    Positioned.fill(child: _circle(cmix(c.ink, .26, c.bg))),
                    Positioned.fill(child: Part('kf-lit', child: _circle(c.accent))),
                    Center(child: Part('kf-letter', child: Line(letter, SplashFonts.display(size: 28, weight: FontWeight.w700, color: c.bg, height: 1)))),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        _title(c, 'kf', 428, size: 48),
      ]);
    },
    intro: (c) {
      // Two soft blinks, then the lights go out again (≤ 2 blinks).
      Tk blink(String part, num d) => Tk(
          part,
          const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: .95, off: .2, ease: Ease.inOut),
            Kf(o: .1, off: .45, ease: Ease.out),
            Kf(o: .95, off: .65, ease: Ease.inOut),
            Kf(o: 0, off: 1),
          ],
          dur: 560,
          ease: Ease.linear,
          delay: d);
      return [
        Moves.fadeUp('kf-fob', 0, 380, 18),
        Tk('kf-btn', const [
          Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(t: Tf(s: .86), off: .4, ease: Ease.out),
          Kf(t: Tf(s: 1), off: 1),
        ], dur: 300, ease: Ease.linear, delay: 300),
        Moves.fadeIn('kf-lit', 400, 220),
        Tk('kf-letter', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 420),
        blink('kf-light0', 400),
        blink('kf-light1', 400),
        ..._nameIn('kf', 600, 680),
      ];
    },
  ),

  // 2 — Odometer
  SplashDef(
    id: 'trv-odometer',
    cat: 'travel',
    sub: 'carrental',
    name: 'Odometer',
    line: 'An odometer fades in and its six drums roll and land on the mileage, left to right; the name follows.',
    uses: const ['brand', 'tagline', 'odo', 'colours'],
    args: const {'brand': 'Milepost', 'tagline': 'Cars by the mile', 'mark': 'monogram', 'odo': '048216', 'bg': '#efe7d8', 'ink': '#221c15', 'accent': '#b5481c', 'homeBg': '#fbf8f2', 'homeInk': '#221c15'},
    build: (c) {
      final raw = '${c.a['odo'] ?? '048216'}'.replaceAll(RegExp(r'\D'), '').padLeft(6, '0');
      final digits = raw.substring(raw.length - 6).split('').map(int.parse).toList();
      const steps = [2, 3, 4, 6, 8, 11];
      Widget cell(int t, int i) {
        final k = steps[i], last = i == 5;
        final st = SplashFonts.grotesk(size: 40, weight: FontWeight.w600, color: last ? _white : c.bg, height: 62 / 40).copyWith(fontFeatures: _tab);
        return SizedBox(
          width: 40,
          height: 62,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: ColoredBox(color: last ? c.accent : cmix(c.bg, .12, c.ink))),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                child: Part(
                  'od-strip$i',
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    for (var j = 0; j <= k; j++) SizedBox(height: 62, child: Center(child: Line('${(t - k + j + 100) % 10}', st))),
                  ]),
                ),
              ),
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color.fromRGBO(0, 0, 0, .34), transparent, transparent, Color.fromRGBO(0, 0, 0, .34)],
                      stops: [0, .3, .7, 1],
                    ),
                  ),
                ),
              ),
            ]),
          ),
        );
      }

      return StageBox(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 318,
          child: Center(
            child: Part(
              'od-box',
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(18), boxShadow: [cssShadow(0, 14, 30, const Color.fromRGBO(34, 28, 21, .18))]),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < 6; i++) ...[if (i > 0) const SizedBox(width: 4), cell(digits[i], i)],
                ]),
              ),
            ),
          ),
        ),
        _title(c, 'od', 436, size: 48),
      ]);
    },
    intro: (c) {
      const steps = [2, 3, 4, 6, 8, 11];
      return [
        Tk('od-box', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
        for (var i = 0; i < 6; i++) Tk('od-strip$i', [const Kf(t: Tf()), Kf(t: Tf(y: -62.0 * steps[i]))], dur: 400 + i * 56, ease: Ease.out, delay: 80 + i * 20),
        ..._nameIn('od', 620, 700),
      ];
    },
  ),

  // 3 — Garage door
  SplashDef(
    id: 'trv-garage-door',
    cat: 'travel',
    sub: 'carrental',
    name: 'Garage door',
    line: 'A garage draws itself, its ribbed door rolls up into the header and the logo is waiting inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bayline', 'tagline': 'Your car, ready in the bay', 'mark': 'star', 'bg': '#1e3446', 'ink': '#f6f1e6', 'accent': '#f2b134', 'homeBg': '#f5f6f8', 'homeInk': '#1e3446'},
    build: (c) {
      final door = cmix(c.ink, .86, c.bg), rib = cmix(c.ink, .62, c.bg);
      const paths = [('M72 262 195 190 318 262', 6.0), ('M104 252V432M286 252V432', 6.0), ('M64 438H326', 4.0)];
      return StageBox(children: [
        for (var i = 0; i < 3; i++)
          _stageSvg(Part.builder('gd-draw$i',
              builder: (_, v) => SvgPaint(viewBox: _stageVb, draw: v.draw, shapes: [SvgShape.path(paths[i].$1, stroke: c.ink, width: paths[i].$2)]))),
        _at(100, 244, 190, 16, Part('gd-head', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(5))))),
        _at(
          112,
          260,
          166,
          172,
          ClipRect(
            child: Stack(children: [
              Positioned.fill(child: Part('gd-mark', child: Center(child: c.mark(size: 84, color: c.accent)))),
              Positioned.fill(
                child: Part(
                  'gd-door',
                  child: Stack(children: [
                    Positioned.fill(child: CssBackground([CssLinearLayer(180, [door, door, rib, rib], const [0, 19, 19, 22], period: 22)])),
                    _at(63, 172 - 14 - 6, 40, 6, DecoratedBox(decoration: BoxDecoration(color: rib, borderRadius: BorderRadius.circular(3)))),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        _title(c, 'gd', 468, size: 48),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Moves.draw('gd-draw$i', i * 60, 380),
      Moves.fadeIn('gd-head', 60, 240),
      Moves.fadeIn('gd-door', 40, 240),
      Moves.fadeIn('gd-mark', 320, 100),
      Tk('gd-door', const [Kf(t: Tf()), Kf(t: Tf(yp: -1))], dur: 520, ease: Ease.inOut, delay: 320),
      ..._nameIn('gd', 640, 720),
    ],
  ),

  // ===================== TRANSIT ==============================================

  // 4 — Line diagram
  SplashDef(
    id: 'trv-line-diagram',
    cat: 'travel',
    sub: 'transit',
    name: 'Line diagram',
    line: 'Four coloured metro lines draw in towards the centre, an interchange circle closes where they meet and the logo sits in it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Crosstown', 'tagline': 'Every line, one map', 'mark': 'wave', 'bg': '#f5f3ee', 'ink': '#15171d', 'accent': '#e2403b', 'homeBg': '#fafaf8', 'homeInk': '#15171d'},
    build: (c) {
      const cy = 350.0;
      const lines = [
        (Color(0xFFE2403B), 'M36 ${cy}H149'),
        (Color(0xFF2F6FE0), 'M354 ${cy}H241'),
        (Color(0xFF1F9D55), 'M36 ${cy - 132.5}H62.5L162.5 ${cy - 32.5}'),
        (Color(0xFF8A5CF0), 'M354 ${cy - 132.5}H327.5L227.5 ${cy - 32.5}'),
      ];
      const stations = [(92.0, cy), (298.0, cy), (112.5, cy - 82.5), (277.5, cy - 82.5)];
      return StageBox(children: [
        for (var i = 0; i < 4; i++)
          _stageSvg(Part.builder('ld-line$i',
              builder: (_, v) => SvgPaint(viewBox: _stageVb, draw: v.draw, shapes: [SvgShape.path(lines[i].$2, stroke: lines[i].$1, width: 10)]))),
        for (var i = 0; i < 4; i++)
          _stageSvg(Part('ld-st$i',
              child: SvgPaint(viewBox: _stageVb, shapes: [SvgShape.circle(stations[i].$1, stations[i].$2, 6, fill: _white, stroke: c.ink, width: 3)]))),
        _stageSvg(const Part('ld-fill', child: SvgPaint(viewBox: _stageVb, shapes: [SvgShape.circle(195, cy, 46, fill: _white)]))),
        _stageSvg(Part.builder('ld-ring',
            builder: (_, v) => SvgPaint(viewBox: _stageVb, draw: v.draw, shapes: [SvgShape.circle(195, cy, 46, stroke: c.ink, width: 8, start: -90)]))),
        _at(170, cy - 25, 50, 55.3, Part('ld-mark', child: _inlineMark(c.mark(size: 50), 50))),
        _title(c, 'ld', 432, size: 46, sans: true),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++) Moves.draw('ld-line$i', i * 50, 440, Ease.out),
      for (var i = 0; i < 4; i++) Tk('ld-st$i', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 220 + i * 50),
      Moves.draw('ld-ring', 380, 360, Ease.inOut),
      Moves.fadeIn('ld-fill', 380, 260),
      Tk('ld-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 600),
      ..._nameIn('ld', 640, 720),
    ],
  ),

  // 5 — Train pass
  SplashDef(
    id: 'trv-train-pass',
    cat: 'travel',
    sub: 'transit',
    name: 'Train pass',
    line: 'A track draws, a small train glides along it left to right and, where it has passed, the logo is left on the line.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Northbound', 'tagline': 'Trains, on time', 'mark': 'wave', 'bg': '#0d1b2a', 'ink': '#ffffff', 'accent': '#ff6b5d', 'homeBg': '#f5f7fa', 'homeInk': '#0d1b2a'},
    build: (c) {
      // mask-image: linear-gradient(to right, transparent, #000 44px,
      // #000 calc(100% - 44px), transparent) on the 326 px window.
      const mask = LinearGradient(colors: [transparent, Color(0xFF000000), Color(0xFF000000), transparent], stops: [0, 44 / 326, 282 / 326, 1]);
      return StageBox(children: [
        _at(
          32,
          312,
          326,
          100,
          GradientMask(
            gradient: mask,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                _at(0, 48, 326, 3, Part('tp-track', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .5, transparent), borderRadius: BorderRadius.circular(2))))),
                _at(
                  127,
                  14,
                  72,
                  72,
                  Part(
                    'tp-logo',
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle),
                      child: Center(
                        child: SizedBox.square(
                          dimension: 60,
                          child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle), child: Center(child: c.mark(size: 38, color: c.bg))),
                        ),
                      ),
                    ),
                  ),
                ),
                _at(
                  0,
                  23,
                  92,
                  24,
                  Part(
                    'tp-train',
                    child: Stack(children: [
                      Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.ink, borderRadius: _cssRadii(92, 24, 6, 18, 6, 6)))),
                      _at(0, 15, 86, 3, ColoredBox(color: c.accent)),
                      for (final x in const [10.0, 28.0, 46.0, 64.0]) _at(x, 5, 12, 7, DecoratedBox(decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(2)))),
                    ]),
                  ),
                ),
              ]),
            ),
          ),
        ),
        _title(c, 'tp', 436, size: 46, sans: true),
      ]);
    },
    intro: (c) {
      // Constant speed through a soft-edged window: the train enters and
      // leaves inside the composition. The logo is uncovered right behind
      // its tail.
      const w = 326.0, tw = 92.0, dur = 760, d0 = 60.0;
      double at(double tx) => d0 + dur * (tx + tw) / (w + tw);
      return [
        Tk('tp-track', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 380, ease: Ease.out),
        Tk('tp-train', const [Kf(t: Tf(x: -tw)), Kf(t: Tf(x: w))], dur: dur, ease: Ease.linear, delay: d0),
        // at(199) − at(127) = 130.9 ms (rounded to whole ms; the delay stays fractional).
        Tk('tp-logo', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: (at(199) - at(127)).round(), ease: Ease.linear, delay: at(127)),
        ..._nameIn('tp', 620, 700),
      ];
    },
  ),

  // 6 — Ticket punch
  SplashDef(
    id: 'trv-ticket-punch',
    cat: 'travel',
    sub: 'transit',
    name: 'Ticket punch',
    line: 'A ticket slides in, a punch bites its stub, and the punched-out dot flies down to become the dot after the name.',
    uses: const ['brand', 'tagline', 'route', 'colours'],
    args: const {'brand': 'Hopon', 'tagline': 'Tap a ticket, take a seat', 'mark': 'monogram', 'route': ['CEN', 'HBR'], 'time': '09:41', 'bg': '#0f3b45', 'ink': '#fdf6ea', 'accent': '#ffb03b', 'homeBg': '#f6f9f9', 'homeInk': '#0f3b45'},
    build: (c) {
      final route = ((c.a['route'] as List?) ?? const ['CEN', 'HBR']).cast<String>();
      final from = route.isNotEmpty ? route[0] : 'CEN', to = route.length > 1 ? route[1] : 'HBR';
      const paper = Color(0xFFFDF6EA), dark = Color(0xFF0F3B45), soft = Color(0xFF53727A);
      final b = SplashFonts.grotesk(size: 26, weight: FontWeight.w700, color: dark, height: 1).copyWith(fontFeatures: _tab);
      return StageBox(children: [
        _at(
          70,
          250,
          250,
          116,
          Part(
            'tk-ticket',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(14), boxShadow: [cssShadow(0, 16, 30, const Color.fromRGBO(0, 0, 0, .25))]),
                ),
              ),
              _at(168, -10, 20, 20, _circle(c.bg)),
              _at(168, 106, 20, 20, _circle(c.bg)),
              _at(177, 16, 2, 84, DashedBorder(color: cmix(dark, .25, transparent), width: 2, top: false, right: false, bottom: false)),
              Positioned(
                left: 20,
                top: 18,
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Line('SINGLE · ZONE 1–2', SplashFonts.grotesk(size: 11, weight: FontWeight.w600, color: soft, height: SplashFonts.normalHeight(SplashFace.grotesk, 11), ls: .12),
                      align: TextAlign.left),
                  const SizedBox(height: 6),
                  Text.rich(
                    TextSpan(style: b, children: [
                      TextSpan(text: '$from '),
                      TextSpan(text: '→', style: b.copyWith(color: soft, fontWeight: FontWeight.w500)),
                      TextSpan(text: ' $to'),
                    ]),
                    maxLines: 1,
                    softWrap: false,
                  ),
                  const SizedBox(height: 6),
                  Line('${c.a['time'] ?? '09:41'}',
                      SplashFonts.grotesk(size: 13, weight: FontWeight.w500, color: soft, height: SplashFonts.normalHeight(SplashFace.grotesk, 13)).copyWith(fontFeatures: _tab),
                      align: TextAlign.left),
                ]),
              ),
              _at(
                204,
                49,
                18,
                18,
                Part(
                  'tk-hole',
                  child: Stack(children: [
                    Positioned.fill(child: _circle(c.bg)),
                    const Positioned.fill(child: InsetShadow(color: Color.fromRGBO(0, 0, 0, .35), y: 2, blur: 3, oval: true)),
                  ]),
                ),
              ),
              _at(
                197,
                42,
                32,
                32,
                Part(
                  'tk-die',
                  child: CustomPaint(
                    painter: _OuterShadowPainter(cssShadow(0, 8, 14, const Color.fromRGBO(0, 0, 0, .25))),
                    child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: dark, width: 4))),
                  ),
                ),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 428,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // display:flex; align-items: baseline — the 12 px dot (no baseline
            // of its own) sits with its bottom on the text's baseline: 45 px
            // down the 52 px line (Fraunces ascent 51, descent 13 rounded,
            // half-leading −6).
            Part(
              'tk-word',
              child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Line(c.a.brand, SplashFonts.word(c.ink, size: 52)),
                const SizedBox(width: 4),
                Padding(padding: const EdgeInsets.only(top: 33), child: SizedBox.square(dimension: 12, child: Part('tk-dot', child: _circle(c.accent)))),
              ]),
            ),
            const SizedBox(height: 12),
            Part('tk-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) {
      // Where the dot starts: the hole's centre, in the dot's own frame
      // (the HTML measures both rects). Hole centre: ticket (70, 250) +
      // (204, 49) + 9 = (283, 308). Dot centre: the flex row (text + 4 +
      // 12) centred on 195, the dot after the text; 428 + 33 + 6 = 467.
      final tw = SplashFonts.measure(c.a.brand, size: 52, ls: -.02);
      final dotX = 195 - (tw + 16) / 2 + tw + 4 + 6;
      final dx = 283 - dotX, dy = 308.0 - 467;
      return [
        Tk('tk-ticket', const [Kf(o: 0, t: Tf(x: -24)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
        // The punch comes down, bites, lifts away.
        Tk('tk-die', const [
          Kf(o: 0, t: Tf(s: 1.5), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(s: 1), off: .45, ease: Ease.out),
          Kf(o: 1, t: Tf(s: .88), off: .6, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1.3), off: 1),
        ], dur: 440, ease: Ease.linear, delay: 200),
        Tk('tk-hole', const [Kf(o: 0), Kf(o: 1)], dur: 60, ease: Ease.out, delay: 460),
        Tk('tk-dot', const [Kf(o: 0), Kf(o: 1)], dur: 60, ease: Ease.out, delay: 460),
        Tk('tk-dot', [
          Kf(t: Tf(x: dx, y: dy, s: 1.5), off: 0, ease: Ease.out),
          Kf(t: Tf(x: dx * .55, y: dy * .55 - 26, s: 1.2), off: .45, ease: Ease.inOut),
          const Kf(t: Tf(s: 1), off: 1),
        ], dur: 440, ease: Ease.linear, delay: 480),
        ..._nameIn('tk', 560, 660),
      ];
    },
  ),

  // 7 — Platform clock
  SplashDef(
    id: 'trv-platform-clock',
    cat: 'travel',
    sub: 'transit',
    name: 'Platform clock',
    line: 'A station clock appears, its hands sweep round to the departure time, then the face turns amber and becomes the logo.',
    uses: const ['brand', 'tagline', 'time', 'colours'],
    args: const {'brand': 'Minute', 'tagline': 'Departures, to the minute', 'mark': 'monogram', 'time': '9:42', 'bg': '#10231d', 'ink': '#f3efe4', 'accent': '#e9b949', 'homeBg': '#f5f7f4', 'homeInk': '#10231d'},
    build: (c) {
      const dark = Color(0xFF16201C), face = Color(0xFFF6F1E4);
      Path ticks(bool hours, double len, double w) {
        final p = Path();
        for (var i = 0; i < 60; i++) {
          if ((i % 5 == 0) != hours) continue;
          p.addPath(_turnedRect(105 - w / 2, 12, w, len, w / 2, i * 6.0, 105, 105), Offset.zero);
        }
        return p;
      }

      Widget hand(String name, double w, double len, double tail) => _at(
            105 - w / 2,
            105 - len,
            w,
            len + tail,
            Part(name, origin: Alignment(0, len / (len + tail) * 2 - 1), child: DecoratedBox(decoration: BoxDecoration(color: dark, borderRadius: BorderRadius.circular(w / 2)))),
          );
      const red = Color(0xFFC8402F);
      return StageBox(children: [
        _at(
          90,
          212,
          210,
          210,
          Part(
            'pc-clock',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: Part.builder(
                  'pc-face',
                  builder: (_, v) => DecoratedBox(
                    decoration: BoxDecoration(
                      color: v.color ?? face,
                      shape: BoxShape.circle,
                      // CSS paints the first shadow on top: the ring over the drop.
                      boxShadow: [cssShadow(0, 18, 34, const Color.fromRGBO(0, 0, 0, .35)), cssShadow(0, 0, 0, cmix(c.ink, .18, c.bg), spread: 6)],
                    ),
                  ),
                ),
              ),
              Positioned.fill(child: Part('pc-min', child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 210, 210), shapes: [SvgShape.fromPath(ticks(false, 7, 2), fill: dark)]))),
              Positioned.fill(child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 210, 210), shapes: [SvgShape.fromPath(ticks(true, 18, 5), fill: dark)])),
              hand('pc-h', 8, 56, 12),
              hand('pc-m', 6, 84, 14),
              _at(
                104,
                22,
                2,
                100,
                Part(
                  'pc-s',
                  origin: const Alignment(0, 83 / 100 * 2 - 1),
                  child: Stack(clipBehavior: Clip.none, children: [
                    const Positioned.fill(child: ColoredBox(color: red)),
                    _at(-6, 10, 14, 14, _circle(red)),
                  ]),
                ),
              ),
              _at(97, 97, 16, 16, _circle(dark)),
            ]),
          ),
        ),
        _title(c, 'pc', 470, size: 48),
      ]);
    },
    intro: (c) {
      final hm = '${c.a['time'] ?? '9:42'}'.split(':').map((s) => int.tryParse(s) ?? 0).toList();
      final hh = hm.isNotEmpty ? hm[0] : 9, mm = hm.length > 1 ? hm[1] : 0;
      final h = (hh % 12) * 30 + mm * .5, m = mm * 6.0 + 360;
      return [
        Tk('pc-clock', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out),
        Tk('pc-h', [const Kf(t: Tf()), Kf(t: Tf(rot: h))], dur: 600, ease: Ease.inOut, delay: 160),
        Tk('pc-m', [const Kf(t: Tf()), Kf(t: Tf(rot: m))], dur: 600, ease: Ease.inOut, delay: 160),
        Tk('pc-s', const [
          Kf(o: 1, t: Tf(), off: 0, ease: Ease.inOut),
          Kf(o: 1, t: Tf(rot: 360), off: .7, ease: Ease.out),
          Kf(o: 0, t: Tf(rot: 360), off: 1),
        ], dur: 760, ease: Ease.linear, delay: 120),
        // The face becomes the logo: minute ticks go, the dial turns amber.
        Tk('pc-min', const [Kf(o: 1), Kf(o: 0)], dur: 260, ease: Ease.out, delay: 640),
        Tk('pc-face', [const Kf(color: Color(0xFFF6F1E4)), Kf(color: c.accent)], dur: 300, ease: Ease.out, delay: 660),
        ..._nameIn('pc', 640, 720),
      ];
    },
  ),

  // 8 — Track switch
  SplashDef(
    id: 'trv-track-switch',
    cat: 'travel',
    sub: 'transit',
    name: 'Track switch',
    line: 'Three tracks fan out from one; the switch blade flips from the left track to the middle and the route lights up to the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Switchback', 'tagline': 'The fastest route, found', 'mark': 'wave', 'bg': '#121417', 'ink': '#f2f2ee', 'accent': '#3ddc97', 'homeBg': '#f6f7f6', 'homeInk': '#121417'},
    build: (c) {
      final base = cmix(c.ink, .24, c.bg);
      const signal = Color(0xFFE2564B);
      return StageBox(children: [
        _stageSvg(Part(
          'ts-base',
          child: SvgPaint(viewBox: _stageVb, shapes: [
            SvgShape.path('M195 520V300', stroke: base, width: 8),
            SvgShape.path('M195 440 140 370V334', stroke: base, width: 8),
            SvgShape.path('M195 440 250 370V334', stroke: base, width: 8),
            SvgShape.path('M126 330H154M236 330H264', stroke: base, width: 6),
          ]),
        )),
        _stageSvg(Part.builder('ts-route', builder: (_, v) => SvgPaint(viewBox: _stageVb, draw: v.draw, shapes: [SvgShape.path('M195 520V300', stroke: c.accent, width: 8)]))),
        _stageSvg(Part('ts-ring', child: SvgPaint(viewBox: _stageVb, shapes: [SvgShape.circle(195, 262, 36, fill: c.bg, stroke: c.accent, width: 4)]))),
        _at(
          191,
          398,
          8,
          46,
          Part.builder(
            'ts-blade',
            origin: const Alignment(0, 42 / 46 * 2 - 1),
            builder: (_, v) => DecoratedBox(decoration: BoxDecoration(color: v.color ?? c.ink, borderRadius: BorderRadius.circular(4))),
          ),
        ),
        _at(186, 511, 18, 18, Part.builder('ts-signal', builder: (_, v) => _circle(v.color ?? signal, shadow: [cssShadow(0, 0, 0, c.bg, spread: 4)]))),
        _at(175, 242, 40, 45.3, Part('ts-mark', child: _inlineMark(c.mark(size: 40), 40))),
        _title(c, 'ts', 552, size: 46, sans: true),
      ]);
    },
    intro: (c) => [
      Moves.fadeIn('ts-base', 0, 280),
      Tk('ts-blade', const [
        Kf(o: 0, t: Tf(rot: -38), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(rot: -38), off: .35, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 440, ease: Ease.linear, delay: 40),
      Tk('ts-signal', [
        const Kf(o: 0, color: Color(0xFFE2564B), off: 0),
        const Kf(o: 1, color: Color(0xFFE2564B), off: .5),
        Kf(o: 1, color: c.accent, off: 1),
      ], dur: 480, ease: Ease.linear, delay: 40),
      Moves.draw('ts-route', 420, 340, Ease.inOut),
      Tk('ts-blade', [Kf(color: c.ink), Kf(color: c.accent)], dur: 160, ease: Ease.out, delay: 560),
      Tk('ts-ring', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 640),
      Tk('ts-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out, delay: 660),
      ..._nameIn('ts', 660, 720),
    ],
  ),

  // ===================== MAPS =================================================

  // 9 — Map fold
  SplashDef(
    id: 'trv-map-fold',
    cat: 'travel',
    sub: 'maps',
    name: 'Map fold',
    line: 'A tri-fold paper map opens panel by panel and a pin drops onto the centre crease; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Wayfold', 'tagline': 'Maps that go where you go', 'mark': 'pin', 'bg': '#183a34', 'ink': '#f5efe2', 'accent': '#e4572e', 'homeBg': '#f6f8f5', 'homeInk': '#183a34'},
    build: (c) {
      const k8 = Color.fromRGBO(0, 0, 0, .08), k5 = Color.fromRGBO(0, 0, 0, .05);
      const grads = [
        LinearGradient(colors: [transparent, transparent, k8], stops: [0, .7, 1]),
        LinearGradient(colors: [k5, transparent, transparent, k5], stops: [0, .2, .8, 1]),
        LinearGradient(colors: [k8, transparent, transparent], stops: [0, .3, 1]),
      ];
      Widget panel(int i) => _at(
            i * 100.0,
            0,
            100,
            210,
            Part(
              'mf-p$i',
              origin: i == 0
                  ? Alignment.centerRight
                  : i == 2
                      ? Alignment.centerLeft
                      : Alignment.center,
              child: ClipRect(
                child: Stack(clipBehavior: Clip.none, children: [
                  _at(-i * 100.0, 0, 300, 210, _mapArt),
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(gradient: grads[i]))),
                  Positioned.fill(child: Part('mf-shade$i', child: const ColoredBox(color: Color(0xFF0B1F1B)))),
                ]),
              ),
            ),
          );
      return StageBox(children: [
        _at(
          45,
          246,
          300,
          210,
          Perspective(
            depth: 900,
            child: Stack(clipBehavior: Clip.none, children: [
              _at(
                10,
                206,
                280,
                18,
                Part(
                  'mf-shadow',
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8, tileMode: TileMode.decal),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(color: Color.fromRGBO(0, 0, 0, .35), borderRadius: BorderRadius.all(Radius.elliptical(140, 9))),
                    ),
                  ),
                ),
              ),
              for (final i in const [1, 0, 2]) panel(i),
            ]),
          ),
        ),
        _at(185, 346, 20, 8, const Part('mf-pshadow', child: DecoratedBox(decoration: BoxDecoration(color: Color.fromRGBO(0, 0, 0, .28), borderRadius: BorderRadius.all(Radius.elliptical(10, 4)))))),
        _at(169, 304, 52, 57.3, Part('mf-pin', child: _inlineMark(c.mark(size: 52, color: c.accent), 52))),
        _title(c, 'mf', 496, size: 48),
      ]);
    },
    intro: (c) => [
      Tk('mf-p1', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out),
      Tk('mf-shadow', const [Kf(o: 0), Kf(o: 1)], dur: 600, ease: Ease.out, delay: 100),
      Tk('mf-p0', const [
        Kf(o: 0, t: Tf(rotY: 150), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(rotY: 130), off: .15, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 100),
      Tk('mf-p2', const [
        Kf(o: 0, t: Tf(rotY: -150), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(rotY: -130), off: .15, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 520, ease: Ease.linear, delay: 220),
      // shades in DOM order p1, p0, p2: .25 / .45 / .45 from 0 / 100 / 220 ms.
      Tk('mf-shade1', const [Kf(o: .25), Kf(o: 0)], dur: 520, ease: Ease.inOut),
      Tk('mf-shade0', const [Kf(o: .45), Kf(o: 0)], dur: 520, ease: Ease.inOut, delay: 100),
      Tk('mf-shade2', const [Kf(o: .45), Kf(o: 0)], dur: 520, ease: Ease.inOut, delay: 220),
      Tk('mf-pin', const [Kf(o: 0, t: Tf(y: -26)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 600),
      Tk('mf-pshadow', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 600),
      ..._nameIn('mf', 640, 720),
    ],
  ),

  // 10 — Compass
  SplashDef(
    id: 'trv-compass',
    cat: 'travel',
    sub: 'maps',
    name: 'Compass',
    line: 'A compass needle swings, wobbles and settles on north; the N hands over to the logo and the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Truenorth', 'tagline': 'Find your way', 'mark': 'pin', 'bg': '#f2ece0', 'ink': '#1b2a3a', 'accent': '#c8402f', 'homeBg': '#faf8f3', 'homeInk': '#1b2a3a'},
    build: (c) {
      const r = 108.0, cx = 108.0;
      // The 72 ticks, grouped by their opacity (they never overlap).
      final big = Path(), mid = Path(), small = Path();
      for (var i = 0; i < 72; i++) {
        final b = i % 18 == 0, m = i % 6 == 0;
        final l = b ? 14.0 : (m ? 9.0 : 5.0);
        (b ? big : (m ? mid : small)).addPath(_turnedRect(cx - (b ? 1.5 : 1), 12, b ? 3 : 2, l, 1, i * 5.0, cx, cx), Offset.zero);
      }
      final labStyle = SplashFonts.grotesk(size: 14, weight: FontWeight.w600, color: cmix(c.ink, .62, c.bg), height: 20 / 14);
      Widget lab(String t, double x, double y) => _at(x - 12, y - 10, 24, 20, Center(child: Line(t, labStyle)));
      return StageBox(children: [
        _at(
          87,
          212,
          216,
          216,
          Part(
            'cp-dial',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: _circle(cmix(c.ink, .04, c.bg), shadow: [cssShadow(0, 16, 30, const Color.fromRGBO(27, 42, 58, .12))])),
              Positioned.fill(child: InsetShadow(color: c.ink, spread: 3, oval: true)),
              Positioned.fill(
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 216, 216), shapes: [
                  SvgShape.fromPath(big, fill: c.ink, opacity: .9),
                  SvgShape.fromPath(mid, fill: c.ink, opacity: .55),
                  SvgShape.fromPath(small, fill: c.ink, opacity: .3),
                ]),
              ),
              lab('E', 176, r),
              lab('S', r, 176),
              lab('W', 40, r),
            ]),
          ),
        ),
        _at(183, 250, 24, 24, Part('cp-n', child: Center(child: Line('N', SplashFonts.grotesk(size: 18, weight: FontWeight.w700, color: c.accent, height: 24 / 18))))),
        _at(180, 246, 30, 35.3, Part('cp-logo', child: _inlineMark(c.mark(size: 30, color: c.accent), 30))),
        _at(
          183,
          256,
          24,
          152,
          Part(
            'cp-needle',
            origin: const Alignment(0, 64 / 152 * 2 - 1),
            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 24, 152), shapes: [
              SvgShape.path('M12 22 21 64H3Z', fill: c.accent),
              SvgShape.path('M3 64H21L12 106Z', fill: cmix(c.ink, .32, c.bg)),
            ]),
          ),
        ),
        _at(188, 313, 14, 14, Part('cp-hub', child: _circle(c.ink, shadow: [cssShadow(0, 0, 0, c.bg, spread: 3)]))),
        _title(c, 'cp', 476, size: 48),
      ]);
    },
    intro: (c) {
      // Damped swing: θ(t) = A·e^(−ζt)·cos(ωt), −70° → 0 over 780 ms.
      final frames = [
        for (var i = 0; i <= 30; i++) Kf(t: Tf(rot: i == 30 ? 0 : toFixed(-70 * math.exp(-5 * (i / 30 * .78)) * math.cos(12 * (i / 30 * .78)), 2))),
      ];
      return [
        Tk('cp-dial', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out),
        Tk('cp-hub', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 80),
        Tk('cp-needle', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 80),
        Tk('cp-needle', frames, dur: 780, ease: Ease.linear, delay: 80, add: true),
        // N hands over to the logo.
        Tk('cp-n', const [
          Kf(o: 0, blur: 0, t: Tf(), off: 0, ease: Ease.out),
          Kf(o: 1, blur: 0, t: Tf(), off: .3),
          Kf(o: 1, blur: 0, t: Tf(), off: .78, ease: Ease.out),
          Kf(o: 0, blur: 4, t: Tf(y: -4), off: 1),
        ], dur: 840, ease: Ease.linear, delay: 60),
        Tk('cp-logo', const [Kf(o: 0, t: Tf(y: 4, s: .85), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 260, ease: Ease.out, delay: 720),
        ..._nameIn('cp', 640, 720),
      ];
    },
  ),
];
