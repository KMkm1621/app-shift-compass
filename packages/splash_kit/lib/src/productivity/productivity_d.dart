// Productivity splashes D (variants/prd-d.js) — files, security, scanner.
// Calm and quick: 600–850 ms intros, ease-out only, no bounce. One idea each,
// the name lands last and holds still. Security splashes never show a
// password — dots only. Shadows sit on faces, never on a rotating parent.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the prd-d.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// `nameBlock(c, top, size, font, gap)`: the name over the tagline in a
/// full-width `.sp-col` whose top is [top].
Widget _nameBlock(SplashCtx c, double top, double size, SplashFace face, {double gap = 12}) {
  final style = switch (face) {
    SplashFace.display => SplashFonts.word(c.ink, size: size),
    SplashFace.sans => SplashFonts.wordSans(c.ink, size: size),
    SplashFace.grotesk => SplashFonts.wordGrotesk(c.ink, size: size),
  };
  return Positioned(
    left: 0,
    right: 0,
    top: top,
    child: Part('pd-name',
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('pd-word', child: Line(c.a.brand, style)),
          SizedBox(height: gap),
          Part('pd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ])),
  );
}

/// `nameIn(c, delay)`: the name blurs in, the tagline rises 80 ms after.
List<Tk> _nameIn(num delay) => [Moves.blurIn('pd-word', delay, 320, 8, 5), Moves.fadeUp('pd-tag', delay + 80, 260, 6)];

// Shared shapes (64 × 64 boxes unless noted).
const _cloud = 'M32 72H88a20 20 0 0 0 3.5-39.7A28 28 0 0 0 37.6 26 23 23 0 0 0 32 72Z'; // 120 × 84 box
const _shield = 'M32 6 54 14v16c0 14-9 24-22 28C19 54 10 44 10 30V14z';
const _keyhole = 'M32 8a14 14 0 0 1 7.6 25.8L43 56H21l3.4-22.2A14 14 0 0 1 32 8z';

/// `paperLines(n, w, color, gap, first)`: block bars 6 px tall, each
/// [gap] below the last's top ([first] above the first one).
Widget _paperLines(int n, double w, Color color, {double gap = 14, double first = 0}) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < n; i++)
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? gap - 6 : first),
            child: SizedBox(
              width: const [100, 86, 94, 70, 90, 60][i % 6] * w / 100,
              height: 6,
              child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
            ),
          ),
      ],
    );

/// A bar (`<i style="display:block; width; height; border-radius">`).
Widget _bar(double w, double h, Color color) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(h / 2))));

Widget _at(double left, double top, double w, double h, Widget child) => Positioned(left: left, top: top, width: w, height: h, child: child);
Widget _fill(Widget child) => Positioned.fill(child: child);

/// An SVG layer filling its box, drawn on to its part's `draw`.
Widget _drawn(String part, Rect vb, List<SvgShape> shapes) => _fill(Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: shapes)));

/// An SVG layer filling its box.
Widget _svg(Rect vb, List<SvgShape> shapes) => _fill(SvgPaint(viewBox: vb, shapes: shapes));

/// The transform origin of an SVG element (`transform-origin: x y` in
/// user units) on a box showing [vb].
Alignment _org(double x, double y, Rect vb) => svgOrigin(vb.size, vb, x, y);

/// The four scanner brackets (`[ix, iy, dx, dy]` per corner).
const _corners = [(0, 0, 1, 1), (1, 0, -1, 1), (0, 1, 1, -1), (1, 1, -1, -1)];
List<String> _brackets(double l, double t, double w, double h, double m, double arm) => [
      for (final (ix, iy, dx, dy) in _corners)
        () {
          final x = l - m + ix * (w + 2 * m), y = t - m + iy * (h + 2 * m);
          return 'M$x ${y + dy * arm}V${y}H${x + dx * arm}';
        }(),
    ];

const _stage = Rect.fromLTWH(0, 0, 390, 844);

final List<SplashDef> productivityD = [
  // ===================== FILES ================================================

  // 1 — Folder open.
  SplashDef(
    id: 'prd-folder-open',
    cat: 'productivity',
    sub: 'files',
    name: 'Folder open',
    line: 'A folder settles, its front flap tips open and three files peek out of it; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Filewise', 'tagline': 'Every file, right where you left it', 'mark': 'monogram', 'bg': '#f4efe6', 'ink': '#1d2433', 'accent': '#f0a531', 'muted': '#5d6472', 'homeBg': '#fbf9f5', 'homeInk': '#1d2433'},
    build: (c) {
      final back = cmix(c.accent, .76, const Color(0xFF5A3200));
      final line = cmix(c.ink, .14, _white);
      const files = [(-7.0, 26.0, _white, 16.0), (5.0, 44.0, Color(0xFFFBFAF7), 12.0), (0.0, 36.0, _white, 4.0)];
      return StageBox(children: [
        _at(
            105,
            262,
            180,
            140,
            Part('fo-folder',
                child: Stack(clipBehavior: Clip.none, children: [
                  _svg(const Rect.fromLTWH(0, 0, 180, 140), [
                    SvgShape.path('M0 18a10 10 0 0 1 10-10h50l12 12h98a10 10 0 0 1 10 10v100a10 10 0 0 1-10 10H10a10 10 0 0 1-10-10z', fill: back),
                  ]),
                  _fill(ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Stack(children: [
                      for (var i = 0; i < files.length; i++)
                        _at(
                            files[i].$2,
                            files[i].$4,
                            112,
                            96,
                            Part('fo-file$i',
                                child: Transform.rotate(
                                  angle: files[i].$1 * math.pi / 180,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
                                    decoration: BoxDecoration(color: files[i].$3, borderRadius: BorderRadius.circular(8), boxShadow: [cssShadow(0, 2, 6, const Color.fromRGBO(29, 36, 51, .14))]),
                                    alignment: Alignment.topLeft,
                                    child: _paperLines(3, 84, line, gap: 13),
                                  ),
                                ))),
                    ]),
                  )),
                  _at(
                      0,
                      46,
                      180,
                      94,
                      Part('fo-flap',
                          origin: Alignment.bottomCenter,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(10), boxShadow: [cssShadow(0, -2, 8, const Color.fromRGBO(90, 50, 0, .16))]),
                          ))),
                ]))),
        _nameBlock(c, 444, 50, SplashFace.sans),
      ]);
    },
    intro: (c) => [
      Moves.fadeUp('fo-folder', 0, 320, 14),
      Tk('fo-flap', const [Kf(t: Tf(persp: 520)), Kf(t: Tf(persp: 520, rotX: -24))], dur: 420, ease: Ease.out, delay: 180),
      for (var i = 0; i < 3; i++) Tk('fo-file$i', const [Kf(t: Tf(y: 34)), Kf(t: Tf())], dur: 420, ease: Ease.out, delay: 220 + i * 60),
      ..._nameIn(480),
    ],
  ),

  // 2 — Cloud sync.
  SplashDef(
    id: 'prd-cloud-sync',
    cat: 'productivity',
    sub: 'files',
    name: 'Cloud sync',
    line: 'A cloud outline draws itself and the sync arrows inside turn one full circle; the name settles below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Nimbo', 'tagline': 'In sync, on every device', 'mark': 'globe', 'bg': '#0f2a4f', 'ink': '#ffffff', 'accent': '#7cc4ff', 'muted': '#c4d6ec', 'homeBg': '#f4f8fd', 'homeInk': '#0f2a4f'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 84);
      return StageBox(children: [
        _at(
            85,
            252,
            220,
            154,
            Stack(clipBehavior: Clip.none, children: [
              _fill(Part('cs-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_cloud, fill: c.accent.withValues(alpha: .14))]))),
              _drawn('cs-cloud', vb, [SvgShape.path(_cloud, stroke: c.ink, width: 4)]),
              _fill(Part('cs-arrows',
                  origin: _org(62, 50, vb),
                  child: Stack(clipBehavior: Clip.none, children: [
                    // Both arrows are drawn on with the same timing: one part.
                    _drawn('cs-arrow', vb, [
                      SvgShape.path('M50 50a12 12 0 0 1 20.5-8.5M71 35v7h-7', stroke: c.accent, width: 4),
                      SvgShape.path('M74 50a12 12 0 0 1-20.5 8.5M53 65v-7h7', stroke: c.accent, width: 4),
                    ]),
                  ]))),
            ])),
        _nameBlock(c, 446, 52, SplashFace.grotesk),
      ]);
    },
    intro: (c) => [
      Moves.draw('cs-cloud', 0, 520, Ease.out),
      Moves.fadeIn('cs-fill', 220, 360),
      Moves.draw('cs-arrow', 160, 300, Ease.out),
      Tk('cs-arrows', const [Kf(t: Tf(rot: -360)), Kf(t: Tf())], dur: 680, ease: Ease.inOut, delay: 140),
      ..._nameIn(480),
    ],
  ),

  // 3 — Upload.
  SplashDef(
    id: 'prd-upload',
    cat: 'productivity',
    sub: 'files',
    name: 'Upload',
    line: 'An arrow rises up into a solid cloud and turns into a check; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Liftbox', 'tagline': 'Upload once, open anywhere', 'mark': 'check', 'bg': '#efeafd', 'ink': '#221a4a', 'accent': '#5b3df5', 'muted': '#5a5480', 'homeBg': '#fbfaff', 'homeInk': '#221a4a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 84);
      return StageBox(children: [
        _at(
            85,
            252,
            220,
            154,
            Stack(clipBehavior: Clip.none, children: [
              _fill(Part('up-cloud', origin: _org(62, 50, vb), child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_cloud, fill: c.accent)]))),
              // The clip stays put in user space while the arrow moves inside it.
              _fill(ShapeClip(
                ClipSvg(_upClip),
                child: const Part('up-arrow-out',
                    child: Part('up-arrow',
                        child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M62 66V38M51 48l11-11 11 11', stroke: _white, width: 6)]))),
              )),
              _drawn('up-check', vb, const [SvgShape.path('M49 51l9 9 17-18', stroke: _white, width: 6)]),
            ])),
        _nameBlock(c, 446, 50, SplashFace.sans),
      ]);
    },
    intro: (c) => [
      Tk('up-cloud', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
      // translateY in SVG user units: × 220 / 120 on screen.
      Tk('up-arrow', const [Kf(o: 0, t: Tf(y: 40 * _upS)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 120),
      Tk('up-arrow-out', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(y: -14 * _upS))], dur: 160, ease: Ease.exit, delay: 500),
      Moves.draw('up-check', 560, 280, Ease.out),
      ..._nameIn(500),
    ],
  ),

  // 4 — Box fold.
  SplashDef(
    id: 'prd-box-fold',
    cat: 'productivity',
    sub: 'files',
    name: 'Box fold',
    line: 'Three flat panels slide in and lock into a box; a strip of tape draws across its lid, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Cratebox', 'tagline': 'Store it, share it, find it', 'mark': 'monogram', 'bg': '#eee3d1', 'ink': '#2a2018', 'accent': '#c27a3e', 'muted': '#66584a', 'homeBg': '#faf6ef', 'homeInk': '#2a2018'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 160, 160);
      // transform-box: fill-box; origin 50% 50% — each polygon's own box centre.
      Widget face(String part, String pts, (double, double) o, Color fill) =>
          _fill(Part(part, origin: _org(o.$1, o.$2, vb), child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M${pts}Z', fill: fill, stroke: fill, width: 1)])));
      return StageBox(children: [
        _at(
            111,
            244,
            168,
            168,
            Stack(clipBehavior: Clip.none, children: [
              face('bx-left', '24,52 80,84 80,148 24,116', (52, 100), c.accent),
              face('bx-right', '80,84 136,52 136,116 80,148', (108, 100), cmix(c.accent, .74, const Color(0xFF2A1200))),
              face('bx-top', '80,20 136,52 80,84 24,52', (80, 52), cmix(c.accent, .62, _white)),
              _drawn('bx-tape', vb, [SvgShape.path('M52 36 108 68', stroke: cmix(c.accent, .30, _white), width: 9, cap: StrokeCap.butt, join: StrokeJoin.miter)]),
              _drawn('bx-tape2', vb, [SvgShape.path('M108 68V100', stroke: cmix(c.accent, .52, _white), width: 9, cap: StrokeCap.butt, join: StrokeJoin.miter)]),
            ])),
        _nameBlock(c, 446, 50, SplashFace.grotesk),
      ]);
    },
    intro: (c) {
      // Translations in SVG user units: × 168 / 160 on screen.
      final k = svgScale(const Size(168, 168), const Rect.fromLTWH(0, 0, 160, 160));
      final from = {'bx-left': Tf(x: -36 * k, y: 18 * k, rot: -6), 'bx-right': Tf(x: 36 * k, y: 18 * k, rot: 6), 'bx-top': Tf(y: -38 * k)};
      return [
        for (final (i, p) in const ['bx-left', 'bx-right', 'bx-top'].indexed) Tk(p, [Kf(o: 0, t: from[p]), const Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out, delay: i * 80),
        Moves.draw('bx-tape', 440, 200, Ease.out),
        Moves.draw('bx-tape2', 600, 130, Ease.out),
        ..._nameIn(500),
      ];
    },
  ),

  // ===================== SECURITY =============================================

  // 5 — Keyhole iris.
  SplashDef(
    id: 'prd-keyhole-iris',
    cat: 'productivity',
    sub: 'security',
    name: 'Keyhole iris',
    line: 'A brass ring draws round a keyhole; on exit the keyhole opens into a window that grows past the screen into the app.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Keyward', 'tagline': 'Your passwords, under lock', 'mark': 'shield', 'bg': '#101826', 'ink': '#f3f5f8', 'accent': '#e2b04f', 'muted': '#b9c0cc', 'homeBg': '#f6f7f9', 'homeInk': '#101826'},
    build: (c) => StageBox(children: [
      // The mask: opacity 0 until the exit.
      _fill(Part('kh-mask',
          origin: _org(_khCx, _khCy, _stage),
          hiddenUntilAnimated: true,
          child: HoleMask(color: c.bg, hole: _khHole))),
      _fill(Part('kh-ring',
          child: Part.builder('kh-ring-c',
              builder: (_, v) => SvgPaint(viewBox: _stage, draw: v.draw, shapes: [SvgShape.circle(_khCx, _khCy, 78, stroke: c.accent, width: 3, start: -90)])))),
      _at(_khBx, _khBy, 64 * _khS, 64 * _khS, Part('kh-key', child: SvgPaint(shapes: [SvgShape.path(_keyhole, fill: c.ink)]))),
      _nameBlock(c, 448, 48, SplashFace.sans),
    ]),
    intro: (c) => [
      Moves.draw('kh-ring-c', 0, 560, Ease.out),
      Tk('kh-key', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 120),
      ..._nameIn(440),
    ],
    exit: (c) => [
      Tk('__bg', const [Kf(o: 0), Kf(o: 0)], dur: 1, ease: Ease.linear),
      Tk('kh-mask', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 1, t: Tf(s: 24))], dur: 560, ease: Ease.cb(.6, 0, .2, 1)),
      Tk('kh-key', const [Kf(o: 1), Kf(o: 0)], dur: 140, ease: Ease.exit),
      Tk('kh-ring', const [Kf(o: 1), Kf(o: 0)], dur: 140, ease: Ease.exit),
      Tk('pd-name', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(y: 8))], dur: 140, ease: Ease.exit),
      Tk('__home', const [Kf(t: Tf(s: 1.08)), Kf(t: Tf(s: 1))], dur: 560, ease: Ease.out),
    ],
  ),

  // 6 — Password dots.
  SplashDef(
    id: 'prd-password-dots',
    cat: 'productivity',
    sub: 'security',
    name: 'Password dots',
    line: 'Six dots fill a password field one by one; the field gives way to a shield with a check, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Sixlock', 'tagline': 'One password to remember', 'mark': 'shield', 'bg': '#15132b', 'ink': '#f1efff', 'accent': '#9d8cff', 'muted': '#bdb8dc', 'homeBg': '#f8f7ff', 'homeInk': '#15132b'},
    build: (c) => StageBox(children: [
      _at(
          79,
          300,
          232,
          60,
          Part('pw-field',
              child: Stack(clipBehavior: Clip.none, children: [
                _fill(Part('pw-box',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: cmix(c.ink, .05, transparent),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: cmix(c.ink, .22, transparent), width: 1.5),
                      ),
                    ))),
                // Dot centres at x = 195 − 75 + 30 i on the stage.
                for (var i = 0; i < 6; i++)
                  _at(34.0 + 30 * i, 23, 14, 14, Part('pw-dot$i', child: DecoratedBox(decoration: BoxDecoration(color: c.ink, shape: BoxShape.circle)))),
              ]))),
      _at(
          131,
          266,
          128,
          128,
          Part('pw-shield',
              child: Part.builder('pw-s0',
                  builder: (_, a) => Part.builder('pw-s1', builder: (_, b) => c.mark(kind: 'shield', size: 128, color: c.accent, drawEach: [a.draw, b.draw]))))),
      _nameBlock(c, 438, 50, SplashFace.sans),
    ]),
    intro: (c) => [
      Moves.fadeIn('pw-box', 0, 240),
      for (var i = 0; i < 6; i++) Tk('pw-dot$i', const [Kf(o: 0, t: Tf(s: .5)), Kf(o: 1, t: Tf())], dur: 150, ease: Ease.out, delay: 90 + i * 55),
      Tk('pw-field', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(s: .94))], dur: 160, ease: Ease.exit, delay: 500),
      Tk('pw-shield', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 540),
      for (var i = 0; i < 2; i++) Moves.draw('pw-s$i', 540 + i * 120, 260, Ease.out),
      ..._nameIn(540),
    ],
  ),

  // 7 — Shield lock.
  SplashDef(
    id: 'prd-shield-lock',
    cat: 'productivity',
    sub: 'security',
    name: 'Shield lock',
    line: 'A shield outline draws; a small padlock settles inside and its shackle clicks shut.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Bastion', 'tagline': 'Private by default', 'mark': 'shield', 'bg': '#eef3f0', 'ink': '#13241d', 'accent': '#1d7f55', 'muted': '#4c5d55', 'homeBg': '#f8fbf9', 'homeInk': '#13241d'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 64, 64);
      return StageBox(children: [
        _at(
            127,
            262,
            136,
            136,
            Stack(clipBehavior: Clip.none, children: [
              _fill(Part('sl-fill', child: SvgPaint(shapes: [SvgShape.path(_shield, fill: c.accent.withValues(alpha: .1))]))),
              _drawn('sl-line', vb, [SvgShape.path(_shield, stroke: c.accent, width: 3.2)]),
              _fill(Part('sl-lock',
                  child: Stack(clipBehavior: Clip.none, children: [
                    _fill(Part('sl-shackle',
                        child: SvgPaint(shapes: [SvgShape.path('M26.5 31v-4.5a5.5 5.5 0 0 1 11 0V31', stroke: c.ink, width: 3, join: StrokeJoin.miter)]))),
                    _svg(vb, [
                      SvgShape.rect(22.5, 30, 19, 15, rx: 3.5, fill: c.ink),
                      SvgShape.circle(32, 36.5, 2, fill: c.bg),
                      SvgShape.rect(31.1, 37, 1.8, 4, rx: .9, fill: c.bg),
                    ]),
                  ]))),
            ])),
        _nameBlock(c, 444, 50, SplashFace.display),
      ]);
    },
    intro: (c) {
      // Translations in SVG user units: × 136 / 64 on screen.
      final k = svgScale(const Size(136, 136), const Rect.fromLTWH(0, 0, 64, 64));
      return [
        Moves.draw('sl-line', 0, 520, Ease.out),
        Moves.fadeIn('sl-fill', 260, 320),
        Tk('sl-lock', [Kf(o: 0, t: Tf(y: -10 * k)), const Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 300),
        Tk('sl-shackle', [Kf(t: Tf(y: -3.5 * k)), const Kf(t: Tf())], dur: 140, ease: Ease.out, delay: 620),
        ..._nameIn(500),
      ];
    },
  ),

  // ===================== SCANNER ==============================================

  // 8 — Doc scan.
  SplashDef(
    id: 'prd-doc-scan',
    cat: 'productivity',
    sub: 'scanner',
    name: 'Doc scan',
    line: 'A document outline draws, a light beam sweeps down it revealing the text, and four corners lock on.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Scanline', 'tagline': 'Paper in, PDF out', 'mark': 'monogram', 'bg': '#111418', 'ink': '#ffffff', 'accent': '#4fe08a', 'muted': '#b4bcc6', 'homeBg': '#f6f8f7', 'homeInk': '#111418'},
    build: (c) {
      const l = 108.0, t = 196.0, w = 174.0, h = 214.0;
      final br = _brackets(l, t, w, h, 13, 28);
      return StageBox(children: [
        _drawn('ds-doc', _stage, [
          SvgShape.path('M${l + 10} ${t}H${l + w - 34}L${l + w} ${t + 34}V${t + h - 10}a10 10 0 0 1-10 10H${l + 10}a10 10 0 0 1-10-10V${t + 10}a10 10 0 0 1 10-10z',
              stroke: c.ink, width: 2.5, cap: StrokeCap.butt),
        ]),
        _drawn('ds-fold', _stage, [SvgShape.path('M${l + w - 34} ${t}V${t + 24}a10 10 0 0 0 10 10H${l + w}', stroke: c.ink, width: 2.5, cap: StrokeCap.butt)]),
        for (var i = 0; i < 4; i++) _fill(Part('ds-br$i', child: SvgPaint(viewBox: _stage, shapes: [SvgShape.path(br[i], stroke: c.accent, width: 4)]))),
        _at(
            l + 22,
            t + 30,
            w - 44,
            h - 50,
            Part('ds-text',
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _bar(70, 9, cmix(c.ink, .70, c.bg)),
                    _paperLines(6, w - 44, cmix(c.ink, .26, c.bg), gap: 22, first: 20),
                  ]),
                ))),
        _at(
            l - 6,
            t - 44,
            w + 12,
            46,
            Part('ds-beam',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 6,
                    right: 6,
                    top: 0,
                    bottom: 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.accent.withValues(alpha: 0), cmix(c.accent, .28, transparent)]),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 2.5,
                    child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2), boxShadow: [cssShadow(0, 0, 10, c.accent)])),
                  ),
                ]))),
        _nameBlock(c, 462, 48, SplashFace.grotesk),
      ]);
    },
    intro: (c) {
      const sweep = 214.0;
      return [
        Moves.draw('ds-doc', 0, 380, Ease.out),
        Moves.draw('ds-fold', 200, 200, Ease.out),
        Tk('ds-beam', const [
          Kf(o: 0, t: Tf(), off: 0, ease: Ease.linear),
          Kf(o: 1, t: Tf(y: sweep * .12), off: .12, ease: Ease.inOut),
          Kf(o: 1, t: Tf(y: sweep * .88), off: .82, ease: Ease.out),
          Kf(o: 0, t: Tf(y: sweep), off: 1),
        ], dur: 520, ease: Ease.linear, delay: 100),
        Tk('ds-text', [
          Kf(o: 0, clip: ClipInset.pct(0, 0, 1, 0), off: 0, ease: Ease.inOut),
          Kf(o: 1, clip: ClipInset.pct(0, 0, .88, 0), off: .12, ease: Ease.inOut),
          Kf(o: 1, clip: ClipInset.pct(0, 0, 0, 0), off: 1),
        ], dur: 460, ease: Ease.linear, delay: 120),
        for (var i = 0; i < 4; i++) Tk('ds-br$i', [Kf(o: 0, t: Tf(x: i.isOdd ? 10 : -10, y: i < 2 ? -10 : 10)), const Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 480),
        ..._nameIn(520),
      ];
    },
  ),

  // 9 — Corner brackets.
  SplashDef(
    id: 'prd-corner-brackets',
    cat: 'productivity',
    sub: 'scanner',
    name: 'Corner brackets',
    line: 'Four brackets glide in from the screen corners and close onto a page as it appears; then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Framewise', 'tagline': 'Every page, perfectly squared', 'mark': 'monogram', 'bg': '#fbf1e4', 'ink': '#1e1a16', 'accent': '#e8541f', 'muted': '#5e5348', 'homeBg': '#fffaf3', 'homeInk': '#1e1a16'},
    build: (c) {
      const l = 125.0, t = 236.0, w = 140.0, h = 180.0;
      final br = _brackets(l, t, w, h, 14, 26);
      return StageBox(children: [
        _at(
            l,
            t,
            w,
            h,
            Part('cb-page',
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
                  alignment: Alignment.topLeft,
                  // CSS paints the first shadow on top: Flutter paints in list order.
                  decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(8), boxShadow: [
                    cssShadow(0, 1, 2, const Color.fromRGBO(60, 30, 10, .08)),
                    cssShadow(0, 10, 24, const Color.fromRGBO(60, 30, 10, .12)),
                  ].reversed.toList()),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _bar(56, 8, c.accent),
                    _paperLines(5, w - 40, cmix(c.ink, .13, _white), gap: 20, first: 18),
                  ]),
                ))),
        for (var i = 0; i < 4; i++) _fill(Part('cb-br$i', child: SvgPaint(viewBox: _stage, shapes: [SvgShape.path(br[i], stroke: c.accent, width: 5)]))),
        _nameBlock(c, 458, 46, SplashFace.sans),
      ]);
    },
    intro: (c) => [
      Tk('cb-page', const [Kf(o: 0, t: Tf(s: .95)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 180),
      for (var i = 0; i < 4; i++) Tk('cb-br$i', [Kf(o: 0, t: Tf(x: i.isOdd ? 64 : -64, y: i < 2 ? -84 : 84)), const Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      ..._nameIn(460),
    ],
  ),

  // 10 — Page to PDF.
  SplashDef(
    id: 'prd-page-to-pdf',
    cat: 'productivity',
    sub: 'scanner',
    name: 'Page to PDF',
    line: 'A tilted page flattens into place and a format tag stamps onto its corner; the name follows.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Flatpage', 'tagline': 'Scan anything to PDF', 'mark': 'monogram', 'bg': '#b3261e', 'ink': '#ffffff', 'accent': '#ffffff', 'muted': '#f7d6d2', 'sale': 'PDF', 'homeBg': '#fff8f7', 'homeInk': '#2a0f0c'},
    build: (c) {
      const l = 115.0, t = 230.0, w = 160.0, h = 200.0;
      final sale = c.a.sale;
      final page = Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 22),
        alignment: Alignment.topLeft,
        decoration: BoxDecoration(color: _white, borderRadius: BorderRadius.circular(8), boxShadow: [cssShadow(0, 14, 30, const Color.fromRGBO(40, 0, 0, .28))]),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          _bar(64, 9, cmix(c.bg, .80, _black)),
          _paperLines(6, w - 44, const Color(0xFFECE4E3), gap: 20, first: 18),
        ]),
      );
      return StageBox(children: [
        // transform-origin 50% 60%; perspective(700px) before the translate.
        _at(l, t, w, h, Part('pp-page', origin: const Alignment(0, .2), child: page)),
        Positioned(
          left: l + w - 58,
          top: t + h - 34,
          child: Transform.rotate(
            angle: -8 * math.pi / 180,
            child: Part('pp-stamp',
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                  decoration: BoxDecoration(color: const Color(0xFF2A0F0C), borderRadius: BorderRadius.circular(10), boxShadow: [cssShadow(0, 6, 14, const Color.fromRGBO(40, 0, 0, .3))]),
                  child: Line(sale == null || sale.isEmpty ? 'PDF' : sale, SplashFonts.grotesk(size: 18, weight: FontWeight.w700, color: _white, height: 1, ls: .06)),
                )),
          ),
        ),
        _nameBlock(c, 474, 48, SplashFace.sans),
      ]);
    },
    intro: (c) => [
      Tk('pp-page', const [Kf(o: 0, t: Tf(persp: 700, perspFirst: true, y: 26, rotX: 42, rot: -7)), Kf(o: 1, t: Tf(persp: 700, perspFirst: true))], dur: 520, ease: Ease.out),
      Tk('pp-stamp', const [Kf(o: 0, t: Tf(s: 1.3)), Kf(o: 1, t: Tf())], dur: 200, ease: Ease.out, delay: 470),
      ..._nameIn(520),
    ],
  ),
];

// ---- Upload: the clip ---------------------------------------------------------

/// The upload svg's scale (220 px for a 120-unit viewBox).
const _upS = 220 / 120;

/// `<clipPath>` with the cloud, in screen px of the 220 × 154 box.
final Path _upClip = parseSvgPath(_cloud).transform((Matrix4.identity()..scaleByDouble(_upS, _upS, 1, 1)).storage);

// ---- Keyhole iris: the mask ---------------------------------------------------

const _khS = 112 / 64, _khCx = 195.0, _khCy = 330.0;
const _khBx = _khCx - 32 * _khS, _khBy = _khCy - 32 * _khS;

/// The `kh-mask` svg's keyhole (drawn 112 px, centred on the ring) in stage px.
final Path _khHole = const SvgXf(x: _khBx, y: _khBy, s: _khS).apply(parseSvgPath(_keyhole));

