// Shopping splashes B — luxury and beauty (variants/shopping-b.js).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (kept here so the shared engine stays untouched) --------

const Color _white = Color(0xFFFFFFFF);
const Color _white0 = Color(0x00FFFFFF);

/// A colour at alpha 0 (so a gradient toward "transparent" keeps its hue,
/// like CSS's premultiplied interpolation).
Color _clear(Color c) => c.withValues(alpha: 0);

/// `.sp-tag` with the uppercase 12 px .14em look used across this file.
Widget _tag(SplashCtx c) => Line(c.a.tagline, SplashFonts.tag(c.muted, size: 12, ls: .14), upper: true);

/// Reads a part's animated values without applying them (for transforms the
/// engine's [Tf] cannot express: skewY, a parent's perspective origin, …).
Widget _raw(String name, Widget Function(PartValues v) b) => Builder(builder: (ctx) => b(Part.valuesOf(ctx, name)));

Matrix4 _persp(double d) => Matrix4.identity()..setEntry(3, 2, -1 / d);

/// The monogram-stitch thread: the mark's paths as thin dashed stitches
/// (`stroke-dasharray: .016 .01`, pathLength 1, 2 px butt), revealed by a
/// mask of the same paths stroked 9 wide with round caps and drawn on to
/// [draw]. Non-path shapes (circles, rects) are drawn as they are.
class _ThreadPainter extends CustomPainter {
  _ThreadPainter(this.shapes, this.draw);
  final List<SvgShape> shapes;
  final double draw;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 64;
    canvas.save();
    canvas.scale(k);
    const bounds = Rect.fromLTWH(-10, -10, 84, 84);
    for (final sh in shapes) {
      if (sh.isPath) continue;
      final path = sh.path;
      final fill = sh.fill, stroke = sh.stroke;
      if (fill != null) canvas.drawPath(path, Paint()..color = fill.withValues(alpha: fill.a * sh.opacity));
      if (stroke != null && sh.width > 0) {
        canvas.drawPath(
            path,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = sh.width
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..color = stroke.withValues(alpha: stroke.a * sh.opacity));
      }
    }
    if (draw > 0) {
      canvas.saveLayer(bounds, Paint());
      for (final sh in shapes) {
        if (!sh.isPath) continue;
        final path = sh.path;
        final ms = path.computeMetrics().toList();
        final total = ms.fold<double>(0, (a, m) => a + m.length);
        final on = .016 * total, off = .01 * total;
        final dashed = Path();
        for (final m in ms) {
          var x = 0.0;
          while (x < m.length) {
            dashed.addPath(m.extractPath(x, math.min(x + on, m.length)), Offset.zero);
            x += on + off;
          }
        }
        final st = sh.stroke ?? sh.fill ?? _white;
        canvas.drawPath(
            dashed,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.butt
              ..strokeJoin = StrokeJoin.round
              ..color = st.withValues(alpha: st.a * sh.opacity));
      }
      canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.dstIn);
      for (final sh in shapes) {
        if (!sh.isPath) continue;
        final path = sh.path;
        final ms = path.computeMetrics().toList();
        final total = ms.fold<double>(0, (a, m) => a + m.length);
        var left = total * draw;
        final out = Path();
        for (final m in ms) {
          if (left <= 0) break;
          out.addPath(m.extractPath(0, math.min(left, m.length)), Offset.zero);
          left -= m.length;
        }
        canvas.drawPath(
            out,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 9
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..color = _white.withValues(alpha: sh.opacity));
      }
      canvas.restore();
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ThreadPainter o) => o.draw != draw;
}

/// Clips to the top [frac] of the box (`clip-path: inset(0 0 x% 0)`).
class _TopClip extends CustomClipper<Rect> {
  _TopClip(this.frac);
  final double frac;
  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width, size.height * frac.clamp(0.0, 1.0));
  @override
  bool shouldReclip(_TopClip o) => o.frac != frac;
}

final List<SplashDef> shoppingB = [
  // 1 — Fabric drape: a length of silk falls over the mark, then slides off
  // it like cloth, leaving the name.
  SplashDef(
    id: 'shop-fabric-drape',
    cat: 'shopping',
    sub: 'luxury',
    name: 'Fabric drape',
    line: 'A length of silk falls over the mark, then slides off it like cloth, leaving the name.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Maison Corvel', 'tagline': 'Tailoring since 1962', 'mark': 'arch'},
    build: (c) {
      final silk = CssLinearLayer(104, [
        cmix(c.accent, .70, c.bg),
        cmix(c.accent, .82, c.ink),
        c.accent,
        cmix(c.accent, .64, c.bg),
        cmix(c.accent, .86, c.ink),
        cmix(c.accent, .72, c.bg),
      ], const [0, .22, .38, .56, .74, 1]);
      final sheen = CssLinearLayer(100, [_white0, _white0, cmix(_white, .26, transparent), _white0, _white0], const [0, .35, .5, .65, 1]);
      // The silk box: inset -10px -20px of the 390 × 400 band → 430 × 420.
      const sw = 430.0, sh = 420.0;
      return Center(
        child: SizedBox(
          width: 390,
          height: 400,
          child: ClipRect(
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
              Part('fd-content',
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    c.mark(size: 76, color: c.accent),
                    const SizedBox(height: 22),
                    Line(c.a.brand, SplashFonts.word(c.ink, size: 40, weight: FontWeight.w400, ls: .01)),
                    const SizedBox(height: 22),
                    _tag(c),
                  ])),
              Positioned(
                left: -20,
                top: -10,
                width: sw,
                height: sh,
                // translate (Part) → skewY → clip-path (inset from the bottom).
                child: Part.builder('fd-silk',
                    origin: Alignment.topCenter,
                    builder: (_, v) => Transform(
                          alignment: Alignment.topCenter,
                          transform: Matrix4.identity()..setEntry(1, 0, math.tan((v.v ?? 0) * math.pi / 180)),
                          child: ClipRect(
                            clipper: _TopClip(v.draw),
                            child: Stack(clipBehavior: Clip.none, children: [
                              Positioned.fill(child: CssBackground([silk])),
                              Positioned.fill(child: InsetShadow(color: cmix(c.bg, .6, transparent), y: -24, blur: 40, spread: -20)),
                              Positioned(left: -.4 * sw, right: -.4 * sw, top: 0, bottom: 0, child: Part('fd-sheen', child: CssBackground([sheen]))),
                            ]),
                          ),
                        )),
              ),
            ]),
          ),
        ),
      );
    },
    intro: (c) {
      final drape = Ease.cb(.6, 0, .2, 1);
      return [
        Moves.show('fd-silk', 0),
        // The silk falls over the band (clip from the top: draw = visible
        // fraction) … and slides off it, its hem lagging (v = skewY deg).
        Tk('fd-silk', [
          const Kf(draw: 0, v: 0, t: Tf(), off: 0, ease: Ease.out),
          const Kf(draw: 1, v: 0, t: Tf(), off: .3),
          Kf(draw: 1, v: 0, t: const Tf(), off: .36, ease: drape),
          const Kf(draw: 1, v: -5, t: Tf(yp: 1.04), off: 1),
        ], dur: 860, ease: Ease.linear),
        Tk('fd-sheen', const [Kf(t: Tf(xp: -.3)), Kf(t: Tf(xp: .3))], dur: 860, ease: Ease.out),
        Moves.show('fd-content', 220),
        Tk('fd-content', const [Kf(t: Tf(s: 1.04)), Kf(t: Tf(s: 1))], dur: 700, ease: Ease.out, delay: 300),
      ];
    },
  ),

  // 2 — Lookbook flip: three editorial pages fan open, two fold away and the
  // last settles behind the name.
  SplashDef(
    id: 'shop-lookbook',
    cat: 'shopping',
    sub: 'luxury',
    name: 'Lookbook flip',
    line: 'Three editorial pages fan open like a lookbook, two fold away and the last settles behind the name.',
    uses: const ['brand', 'tagline', 'products[3]', 'colours'],
    args: const {
      'brand': 'Vellum',
      'tagline': 'The autumn edit',
      'products': ['chair', 'vase', 'lamp', 'clock', 'carafe', 'pendant'],
    },
    build: (c) {
      // DOM order [1, 2, 0]: page k shows photo [1, 2, 0][k].
      Widget page(int k) {
        final i = const [1, 2, 0][k];
        return Positioned.fill(
          child: Part('lb-p$k',
              origin: const Alignment(0, 1.4), // 50% 120%
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: cmix(c.ink, .10, c.bg),
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    cssShadow(0, 24, 50, const Color.fromRGBO(0, 0, 0, .45)),
                    BoxShadow(color: cmix(c.ink, .12, transparent), spreadRadius: 1),
                  ],
                ),
                child: Stack(children: [
                  // 86 % × 78 %, margin-top −18 in a centring grid → 9 px up.
                  Center(child: Transform.translate(offset: const Offset(0, -9), child: c.img(i, width: 236 * .86, height: 316 * .78))),
                  Positioned(
                    left: 18,
                    bottom: 16,
                    child: Text('No. 0${i + 1}'.toUpperCase(),
                        maxLines: 1, softWrap: false, style: SplashFonts.sans(size: 10.5, weight: FontWeight.w500, ls: .18, color: c.muted)),
                  ),
                ]),
              )),
        );
      }

      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 236, height: 316, child: Stack(clipBehavior: Clip.none, children: [for (var k = 0; k < 3; k++) page(k)])),
          const SizedBox(height: 30),
          Part('lb-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44, weight: FontWeight.w400))),
          const SizedBox(height: 12),
          Part('lb-tag', child: _tag(c)),
        ]),
      );
    },
    intro: (c) {
      const fan = [(-16.0, -34.0), (14.0, 34.0), (0.0, 0.0)]; // [deg, px] per page; the last stays
      return [
        for (var i = 0; i < 3; i++)
          Tk('lb-p$i', [
            const Kf(o: 0, t: Tf(y: 40), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: fan[i].$2, rot: fan[i].$1), off: .42),
            Kf(o: 1, t: Tf(x: fan[i].$2, rot: fan[i].$1), off: .52, ease: Ease.inOut),
            Kf(o: i == 2 ? 1 : 0, t: Tf(y: i == 2 ? 0 : 6, s: i == 2 ? 1 : .96), off: 1),
          ], dur: 760, ease: Ease.linear, delay: i * 50),
        Tk('lb-word', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 520),
        Tk('lb-tag', const [Kf(o: 0), Kf(o: 1)], dur: 320, ease: Ease.out, delay: 660),
      ];
    },
  ),

  // 3 — Tissue unwrap: two leaves of tissue fold back from the centre; the
  // mark is pressed into the paper beneath.
  SplashDef(
    id: 'shop-tissue-unwrap',
    cat: 'shopping',
    sub: 'luxury',
    name: 'Tissue unwrap',
    line: 'Two leaves of tissue paper fold back from the centre; the mark is pressed into the paper beneath.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Sablon', 'tagline': 'Leather goods, Brussels', 'mark': 'monogram', 'bg': '#ece4d6', 'ink': '#2b241e', 'accent': '#a88452'},
    build: (c) {
      Widget leaf(String side) {
        final l = side == 'l';
        final ink5 = cmix(c.ink, .05, transparent);
        final bg = [
          CssLinearLayer(l ? 62 : 118, [_clear(c.ink), _clear(c.ink), ink5, ink5, _clear(c.ink), _clear(c.ink)], const [0, 34, 34, 36, 36, 70], period: 70),
          CssLinearLayer(l ? 90 : 270, [cmix(_white, .62, c.bg), cmix(_white, .40, c.bg), cmix(c.ink, .08, c.bg)], const [0, .85, 1]),
        ];
        // The container (300 × 340) has perspective 900 about its centre;
        // each leaf turns on its outer edge.
        final left = l ? 0.0 : 150.0;
        final pc = Offset(150 - left, 170), o = Offset(l ? 0 : 150, 170);
        return Positioned(
          top: 0,
          bottom: 0,
          left: l ? 0 : null,
          right: l ? null : 0,
          width: 150,
          child: _raw('tu-$side', (v) {
            final m = Matrix4.translationValues(pc.dx, pc.dy, 0)
              ..multiply(_persp(900))
              ..translateByDouble(o.dx - pc.dx, o.dy - pc.dy, 0, 1)
              ..rotateY(v.t.rotY * math.pi / 180)
              ..translateByDouble(v.t.x, 0, 0, 1)
              ..translateByDouble(-o.dx, -o.dy, 0, 1);
            return Opacity(
              opacity: v.o,
              child: Transform(
                transform: m,
                child: DecoratedBox(
                  decoration: BoxDecoration(boxShadow: [cssShadow(0, 10, 30, cmix(c.ink, .14, transparent))]),
                  child: CssBackground(bg),
                ),
              ),
            );
          }),
        );
      }

      final face = cmix(c.ink, .12, c.bg);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 300,
            height: 340,
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
              // filter: drop-shadow(−1.5 −1.5 0 ink 22 %) drop-shadow(1.5 1.5 0 white 85 %).
              Part('tu-emboss',
                  child: SizedBox.square(
                    dimension: 156,
                    child: DropShadow(
                      x: 1.5,
                      y: 1.5,
                      color: cmix(_white, .85, transparent),
                      child: DropShadow(x: -1.5, y: -1.5, color: cmix(c.ink, .22, transparent), child: c.mark(size: 156, color: face)),
                    ),
                  )),
              Positioned.fill(child: Stack(clipBehavior: Clip.none, children: [leaf('l'), leaf('r')])),
            ]),
          ),
          const SizedBox(height: 34),
          Part('tu-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42, weight: FontWeight.w400))),
          const SizedBox(height: 12),
          Part('tu-tag', child: _tag(c)),
        ]),
      );
    },
    intro: (c) {
      Tk leaf(String p, double dir) => Tk(p, [
            const Kf(o: 0, t: Tf(), off: 0, ease: Ease.out),
            Kf(o: 1, t: const Tf(), off: .18, ease: Ease.cb(.5, 0, .2, 1)),
            Kf(o: 1, t: Tf(rotY: dir * 72, x: -dir * 10), off: .82, ease: Ease.out),
            Kf(o: 0, t: Tf(rotY: dir * 86, x: -dir * 14), off: 1),
          ], dur: 800, ease: Ease.linear);
      return [
        leaf('tu-l', 1),
        leaf('tu-r', -1),
        Moves.show('tu-emboss', 150),
        Tk('tu-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 540),
        Tk('tu-tag', const [Kf(o: 0), Kf(o: 1)], dur: 320, ease: Ease.out, delay: 660),
      ];
    },
  ),

  // 4 — Monogram stitch: a gold thread stitches the mark, the stitches fill
  // to solid, the name follows.
  SplashDef(
    id: 'shop-monogram-stitch',
    cat: 'shopping',
    sub: 'luxury',
    name: 'Monogram stitch',
    line: 'A gold thread stitches the mark, the stitches fill to solid, the name follows.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Ardenne', 'tagline': 'Hand-finished in Lyon', 'mark': 'arch'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox.square(
          dimension: 148,
          child: Stack(children: [
            Positioned.fill(
              child: Part('ms-thread',
                  child: _raw('ms-draw', (v) => CustomPaint(painter: _ThreadPainter(Mark.shapes(c.a.mark, c.accent), v.draw), size: const Size.square(148)))),
            ),
            Positioned.fill(child: Part('ms-fill', child: c.mark(size: 148, color: c.accent))),
          ]),
        ),
        const SizedBox(height: 30),
        Part('ms-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42, weight: FontWeight.w400, ls: .04))),
        const SizedBox(height: 12),
        Part('ms-tag', child: _tag(c)),
      ]),
    ),
    intro: (c) => [
      Moves.show('ms-thread', 0),
      Tk.draw('ms-draw', dur: 620, delay: 20),
      Tk('ms-fill', const [Kf(o: 0, blur: 3), Kf(o: 1, blur: 0)], dur: 380, ease: Ease.out, delay: 520),
      Tk('ms-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out, delay: 580),
      Tk('ms-tag', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 680),
    ],
  ),

  // 5 — Developing photo: an instant print slides in grey and develops into
  // colour; the name is written in its margin.
  SplashDef(
    id: 'shop-developing',
    cat: 'shopping',
    sub: 'luxury',
    name: 'Developing photo',
    line: 'An instant print slides in grey and develops into colour; the name is written in its margin.',
    uses: const ['brand', 'tagline', 'products[1]', 'colours'],
    args: const {
      'brand': 'Galerie Nord',
      'tagline': 'Collected design',
      'products': ['lamp', 'vase', 'chair', 'clock', 'carafe', 'pendant'],
    },
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('dp-print',
            child: Container(
              width: 266,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              decoration: BoxDecoration(
                color: cmix(c.ink, .94, c.bg),
                borderRadius: BorderRadius.circular(4),
                boxShadow: [cssShadow(0, 30, 60, const Color.fromRGBO(0, 0, 0, .5))],
              ),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Part.builder('dp-photo',
                    builder: (_, v) => ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: Container(
                            height: 282,
                            color: oklabLerp(cmix(c.bg, .8, const Color(0xFF3A4250)), cmix(c.ink, .8, c.accent), v.v ?? 0),
                            child: Stack(alignment: Alignment.center, children: [
                              Part.builder('dp-img',
                                  builder: (_, iv) => ColorFiltered(colorFilter: CssFilter.grayscale(iv.v ?? 0), child: c.img(0, width: 238 * .92, height: 282 * .92))),
                              const Positioned.fill(child: Part('dp-wash', child: ColoredBox(color: _white))),
                            ]),
                          ),
                        )),
                SizedBox(
                  height: 68,
                  child: Center(child: Part('dp-word', child: Line(c.a.brand, SplashFonts.word(c.bg, size: 28, weight: FontWeight.w400)))),
                ),
              ]),
            )),
        const SizedBox(height: 26),
        Part('dp-tag', child: _tag(c)),
      ]),
    ),
    intro: (c) => [
      Tk('dp-print', const [Kf(o: 0, t: Tf(y: 26, rot: -4)), Kf(o: 1, t: Tf(rot: -1.5))], dur: 520, ease: Ease.out),
      // backgroundColor between two color-mix() colours: v = progress, mixed in Oklab.
      Tk('dp-photo', const [Kf(v: 0), Kf(v: 1)], dur: 760, ease: Ease.out, delay: 80),
      Tk('dp-img', const [Kf(o: .12, v: 1, blur: 4), Kf(o: 1, v: 0, blur: 0)], dur: 780, ease: Ease.out, delay: 100),
      Tk('dp-wash', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: .26, off: .4, ease: Ease.out), Kf(o: 0, off: 1)], dur: 560, ease: Ease.linear, delay: 300),
      Tk('dp-word', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out, delay: 580),
      Tk('dp-tag', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 660),
    ],
  ),

  // 6 — Lipstick swipe: a stroke of colour swipes across, lifts away and
  // leaves its colour in the name.
  SplashDef(
    id: 'shop-lipstick-swipe',
    cat: 'shopping',
    sub: 'beauty',
    name: 'Lipstick swipe',
    line: 'A stroke of colour swipes across, lifts away and leaves its colour in the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Mirelle', 'tagline': 'Colour that stays', 'accent': '#b23a48', 'ink': '#3b2228', 'bg': '#f7e9e4'},
    build: (c) {
      final w9 = cmix(_white, .09, transparent);
      final stroke = [
        CssLinearLayer(178, [_white0, _white0, w9, w9, _white0, _white0], const [0, 5, 5, 6, 6, 11], period: 11),
        CssLinearLayer(176, [cmix(_white, .18, c.accent), c.accent, cmix(c.ink, .25, c.accent)], const [0, .4, 1]),
      ];
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 14),
              child: Part('ls-fill', child: Line(c.a.brand, SplashFonts.word(c.accent, size: 64))),
            ),
            Positioned.fill(
              child: Part('ls-swipe',
                  child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 6,
                      bottom: 6,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.skewX(-12 * math.pi / 180),
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(40), topRight: Radius.circular(14), bottomRight: Radius.circular(40), bottomLeft: Radius.circular(14)),
                          child: CssBackground(stroke),
                        ),
                      ),
                    ),
                    Line(c.a.brand, SplashFonts.word(c.bg, size: 64)),
                  ])),
            ),
          ]),
          const SizedBox(height: 18),
          Part('ls-tag', child: _tag(c)),
        ]),
      );
    },
    intro: (c) => [
      Tk('ls-swipe', const [Kf(o: 0, off: 0), Kf(o: 1, off: .02), Kf(o: 1, off: 1)], dur: 820, ease: Ease.linear, delay: 40),
      Tk('ls-swipe', [
        Kf(clip: ClipPoly.pct(const [(0, 0), (0, 0), (-.12, 1), (-.12, 1)]), off: 0, ease: Ease.cb(.3, .4, .2, 1)),
        Kf(clip: ClipPoly.pct(const [(0, 0), (1.12, 0), (1, 1), (-.12, 1)]), off: .5),
        Kf(clip: ClipPoly.pct(const [(0, 0), (1.12, 0), (1, 1), (-.12, 1)]), off: .56, ease: Ease.cb(.6, 0, .2, 1)),
        Kf(clip: ClipPoly.pct(const [(1.12, 0), (1.12, 0), (1, 1), (1, 1)]), off: 1),
      ], dur: 820, ease: Ease.linear, delay: 40),
      Moves.show('ls-fill', 440),
      Tk('ls-tag', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 660),
    ],
  ),

  // 7 — Compact open: a round compact opens on its hinge; the mirror inside
  // the lid holds the mark.
  SplashDef(
    id: 'shop-compact',
    cat: 'shopping',
    sub: 'beauty',
    name: 'Compact open',
    line: 'A round compact opens on its hinge; the mirror inside the lid holds the mark.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Poudre', 'tagline': 'Complexion, refined', 'mark': 'knot'},
    build: (c) {
      const d = 184.0;
      // radial-gradient(circle at 35% 30%, …) — farthest corner = .9552 D.
      Widget shell({Widget? child}) => Container(
            width: d,
            height: d,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-.3, -.4),
                radius: .9552,
                colors: [cmix(_white, .35, c.accent), c.accent, cmix(c.ink, .30, c.accent)],
                stops: const [0, .55, 1],
              ),
              boxShadow: [cssShadow(0, 18, 40, cmix(c.ink, .22, transparent))],
            ),
            child: child,
          );
      final front = shell(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: DecoratedBox(
            decoration: BoxDecoration(
                shape: BoxShape.circle, border: Border.all(color: cmix(_white, .30, transparent), width: 1.5, strokeAlign: BorderSide.strokeAlignOutside)),
          ),
        ),
      );
      final mirror = shell(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ClipOval(
            child: Stack(fit: StackFit.expand, children: [
              CssBackground([
                CssLinearLayer(140, [cmix(_white, .78, c.bg), cmix(_white, .40, c.bg), cmix(c.ink, .08, c.bg)], const [0, .45, 1]),
              ]),
              DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.ink, .10, transparent), width: 1))),
              Center(child: Part('cp-mark', child: c.mark(size: 124, color: c.ink))),
            ]),
          ),
        ),
      );
      // The lid turns on its hinge (3 px above it) inside the body's
      // perspective (1100 px, about the body centre — on the hinge line).
      Matrix4 lid(double a) => Matrix4.translationValues(d / 2, -3, 0)
        ..multiply(_persp(1100))
        ..rotateX(a * math.pi / 180)
        ..translateByDouble(-d / 2, 3, 0, 1);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('cp-body',
              child: SizedBox(
                width: d,
                height: d * 2 + 6,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 0,
                    top: d + 6,
                    width: d,
                    height: d,
                    child: Stack(children: [
                      shell(),
                      Positioned.fill(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                center: const Alignment(-.2, -.3),
                                radius: .8846,
                                colors: [cmix(_white, .30, cmix(c.accent, .55, c.bg)), cmix(c.accent, .70, c.bg)],
                              ),
                            ),
                            child: InsetShadow(color: cmix(c.ink, .22, transparent), y: 3, blur: 8, oval: true),
                          ),
                        ),
                      ),
                    ]),
                  ),
                  Positioned(
                    left: 0,
                    top: d + 6,
                    width: d,
                    height: d,
                    child: _raw('cp-lid', (v) {
                      final a = v.t.rotX;
                      final m = lid(a);
                      if (a < 90) return Transform(transform: m, child: front);
                      final back = m
                        ..translateByDouble(d / 2, d / 2, 0, 1)
                        ..rotateX(math.pi)
                        ..translateByDouble(-d / 2, -d / 2, 0, 1);
                      return Transform(transform: back, child: mirror);
                    }),
                  ),
                ]),
              )),
          const SizedBox(height: 30),
          Part('cp-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 40, weight: FontWeight.w400))),
          const SizedBox(height: 10),
          Part('cp-tag', child: _tag(c)),
        ]),
      );
    },
    intro: (c) => [
      Tk('cp-body', const [Kf(o: 0, t: Tf(y: 14)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
      Tk('cp-lid', const [Kf(t: Tf(rotX: 0)), Kf(t: Tf(rotX: 180))], dur: 600, ease: Ease.cb(.55, 0, .15, 1), delay: 160),
      Tk('cp-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 480),
      Tk('cp-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 580),
      Tk('cp-tag', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 680),
    ],
  ),

  // 8 — Serum drop: a single drop falls, a ripple ring spreads, and the mark
  // rests at its centre.
  SplashDef(
    id: 'shop-serum-drop',
    cat: 'shopping',
    sub: 'beauty',
    name: 'Serum drop',
    line: 'A single drop falls, a ripple ring spreads, and the mark rests at its centre.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Ondine', 'tagline': 'Skin, simply', 'mark': 'leaf', 'bg': '#eef0ec', 'ink': '#24342f', 'accent': '#7fa596'},
    build: (c) {
      Widget ring(String p) => Part(p,
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 1.5)),
          ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 240,
            height: 240,
            child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
              ring('sd-r1'),
              ring('sd-r2'),
              Part('sd-fall',
                  child: SizedBox.square(
                    dimension: 34,
                    child: Transform.rotate(
                      angle: math.pi / 4,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.only(topRight: Radius.circular(17), bottomRight: Radius.circular(17), bottomLeft: Radius.circular(17)),
                          // circle at 60% 60%, farthest corner = .8485 of the box.
                          gradient: RadialGradient(
                              center: const Alignment(.2, .2), radius: .8485, colors: [cmix(_white, .45, c.accent), c.accent], stops: const [0, .6]),
                        ),
                      ),
                    ),
                  )),
              Part('sd-mark', child: c.mark(size: 96, color: c.ink)),
            ]),
          ),
          const SizedBox(height: 34),
          Part('sd-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42, weight: FontWeight.w400))),
          const SizedBox(height: 10),
          Part('sd-tag', child: _tag(c)),
        ]),
      );
    },
    intro: (c) {
      const hit = 360;
      return [
        Tk('sd-fall', [
          const Kf(o: 0, t: Tf(y: -300, sy: 1), off: 0, ease: Ease.out),
          Kf(o: 1, t: const Tf(y: -260, sy: 1), off: .2, ease: Ease.cb(.45, 0, .9, .5)),
          const Kf(o: 1, t: Tf(sy: 1.1), off: .82, ease: Ease.out),
          const Kf(o: 0, t: Tf(y: 4, sy: .6), off: 1),
        ], dur: hit + 80, ease: Ease.linear),
        Tk('sd-r1', const [
          Kf(o: 0, t: Tf(s: .3), off: 0, ease: Ease.out),
          Kf(o: .9, t: Tf(s: .45), off: .1, ease: Ease.out),
          Kf(o: .35, t: Tf(s: 1), off: 1),
        ], dur: 620, ease: Ease.linear, delay: hit),
        Tk('sd-r2', const [
          Kf(o: 0, t: Tf(s: .3), off: 0, ease: Ease.out),
          Kf(o: .7, t: Tf(s: .6), off: .15, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1.55), off: 1),
        ], dur: 600, ease: Ease.linear, delay: hit + 40),
        Tk('sd-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 440, ease: Ease.out, delay: hit + 60),
        Tk('sd-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 580),
        Tk('sd-tag', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 680),
      ];
    },
  ),

  // 9 — Shade sweep: six foundation shades line up, close into one gradient
  // bar, and the name rises out of it.
  SplashDef(
    id: 'shop-shade-sweep',
    cat: 'shopping',
    sub: 'beauty',
    name: 'Shade sweep',
    line: 'Six foundation shades line up, close into one gradient bar, and the name rises out of it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Teinte', 'tagline': 'Forty shades of you'},
    build: (c) {
      const w = 36.0, mixes = [100, 82, 64, 46, 30, 16];
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // overflow:hidden; padding 6 10 10; margin-bottom −6.
          // The 72 px box takes 66 px of the column (its bottom 6 px overlap the bar).
          Align(
            alignment: Alignment.topCenter,
            heightFactor: 66 / 72,
            child: ClipRect(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                child: Part('ss-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 56))),
              ),
            ),
          ),
          SizedBox(
            width: w * 6,
            height: 5,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 6; i++)
                Positioned(
                  left: i * w,
                  bottom: 0,
                  width: w,
                  height: 60,
                  child: Part('ss-c$i',
                      origin: Alignment.bottomCenter,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: cmix(c.accent, mixes[i] / 100, c.ink),
                          borderRadius: i == 0
                              ? const BorderRadius.horizontal(left: Radius.circular(3))
                              : i == 5
                                  ? const BorderRadius.horizontal(right: Radius.circular(3))
                                  : BorderRadius.zero,
                        ),
                      )),
                ),
            ]),
          ),
          const SizedBox(height: 20),
          Part('ss-tag', child: _tag(c)),
        ]),
      );
    },
    intro: (c) {
      final close = Ease.cb(.6, 0, .15, 1);
      return [
        for (var i = 0; i < 6; i++)
          Tk('ss-c$i', [
            Kf(o: 0, t: Tf(x: (i - 2.5) * 12, y: -48, sy: .85), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: (i - 2.5) * 12, y: -40, sy: 1), off: .36),
            Kf(o: 1, t: Tf(x: (i - 2.5) * 12, y: -40, sy: 1), off: .44, ease: close),
            const Kf(o: 1, t: Tf(sy: .0834), off: 1),
          ], dur: 620, ease: Ease.linear, delay: i * 28),
        Tk('ss-word', const [Kf(t: Tf(yp: 1.35)), Kf(t: Tf())], dur: 400, ease: Ease.drawer, delay: 600),
        Tk('ss-tag', const [Kf(o: 0), Kf(o: 1)], dur: 280, ease: Ease.out, delay: 700),
      ];
    },
  ),

  // 10 — Glow bloom: a soft highlight passes over the mark like light across
  // skin; the name fades up.
  SplashDef(
    id: 'shop-glow-bloom',
    cat: 'shopping',
    sub: 'beauty',
    name: 'Glow bloom',
    line: 'A soft highlight passes over the mark like light across skin; the name fades up.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Solène', 'tagline': 'Glow, from within', 'mark': 'knot'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('gb-disc',
            child: ClipOval(
              child: Container(
                width: 208,
                height: 208,
                // circle at 50% 60%: farthest corner = .781 of the box.
                decoration: BoxDecoration(
                  gradient: RadialGradient(center: const Alignment(0, .2), radius: .781, colors: [cmix(c.accent, .34, c.bg), cmix(c.accent, .56, c.bg)]),
                ),
                child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                  c.mark(size: 136, color: c.ink),
                  Positioned(
                    left: -16,
                    top: -16,
                    width: 240,
                    height: 240,
                    child: Part('gb-glow',
                        child: RadialGlow(colors: [cmix(_white, .56, transparent), cmix(_white, .20, transparent), _white0], stops: const [0, .55, 1])),
                  ),
                ]),
              ),
            )),
        const SizedBox(height: 34),
        Part('gb-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 44, weight: FontWeight.w400))),
        const SizedBox(height: 10),
        Part('gb-tag', child: _tag(c)),
      ]),
    ),
    intro: (c) => [
      Tk('gb-disc', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 520, ease: Ease.out),
      Tk('gb-glow', const [
        Kf(o: 0, t: Tf(x: -150, y: -120), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: -60, y: -48), off: .3, ease: Ease.linear),
        Kf(o: 1, t: Tf(x: 50, y: 40), off: .7, ease: Ease.out),
        Kf(o: 0, t: Tf(x: 140, y: 110), off: 1),
      ], dur: 820, ease: Ease.linear, delay: 80),
      Tk('gb-word', const [Kf(o: 0, t: Tf(y: 8), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 420, ease: Ease.out, delay: 560),
      Tk('gb-tag', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 680),
    ],
  ),

  // 11 — Swatch stack: a swatch book fans open on its rivet and closes into
  // the logo tile.
  SplashDef(
    id: 'shop-swatch-stack',
    cat: 'shopping',
    sub: 'luxury',
    name: 'Swatch stack',
    line: 'A swatch book of fabric and wood fans open on its rivet and closes into the logo tile.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Atelier Brun', 'tagline': 'Interiors to order', 'mark': 'arch'},
    build: (c) {
      const t = 150.0;
      const rivet = Alignment(24 / (t / 2) - 1, (t - 24) / (t / 2) - 1); // 24px 126px
      final r = BorderRadius.circular(22);
      final fills = <CssLayer>[
        CssLinearLayer(180, [cmix(c.accent, .45, c.ink), cmix(c.accent, .45, c.ink)], const [0, 1]),
        CssLinearLayer(90, [cmix(c.accent, .62, c.bg), cmix(c.accent, .62, c.bg), cmix(c.accent, .52, c.bg), cmix(c.accent, .52, c.bg)], const [0, 7, 7, 9], period: 9),
        CssLinearLayer(180, [cmix(c.ink, .40, c.bg), cmix(c.ink, .40, c.bg)], const [0, 1]),
        CssLinearLayer(8, [cmix(c.accent, .40, c.bg), cmix(c.accent, .40, c.bg), cmix(c.accent, .30, c.bg), cmix(c.accent, .30, c.bg)], const [0, 3, 3, 11], period: 11),
        CssLinearLayer(180, [cmix(c.accent, .75, c.ink), cmix(c.accent, .75, c.ink)], const [0, 1]),
      ];
      Widget card(int i) => Positioned.fill(
            child: Part('sw-c$i',
                origin: rivet,
                child: DecoratedBox(
                  decoration: BoxDecoration(borderRadius: r, boxShadow: [cssShadow(0, 10, 30, const Color.fromRGBO(0, 0, 0, .35))]),
                  child: ClipRRect(
                    borderRadius: r,
                    child: Stack(fit: StackFit.expand, children: [
                      CssBackground([fills[i]]),
                      DecoratedBox(decoration: BoxDecoration(borderRadius: r, border: Border.all(color: cmix(_white, .08, transparent), width: 1))),
                    ]),
                  ),
                )),
          );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox.square(
            dimension: t,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 5; i++) card(i),
              Positioned.fill(
                child: Part('sw-tile',
                    origin: rivet,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.accent, borderRadius: r, boxShadow: [cssShadow(0, 14, 34, const Color.fromRGBO(0, 0, 0, .4))]),
                      child: Stack(children: [
                        Center(child: Part('sw-mark', child: c.mark(size: 76, color: c.bg))),
                        Positioned(
                          left: 18,
                          bottom: 18,
                          width: 12,
                          height: 12,
                          child: DecoratedBox(
                            decoration: BoxDecoration(shape: BoxShape.circle, color: cmix(c.ink, .70, c.accent)),
                            child: InsetShadow(color: cmix(_white, .40, transparent), y: 1, blur: 1, oval: true),
                          ),
                        ),
                      ]),
                    )),
              ),
            ]),
          ),
          const SizedBox(height: 34),
          Part('sw-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 40, weight: FontWeight.w400))),
          const SizedBox(height: 12),
          Part('sw-tag', child: _tag(c)),
        ]),
      );
    },
    intro: (c) {
      const n = 5;
      return [
        Tk('sw-tile', const [Kf(o: 0, t: Tf(y: 12)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
        for (var i = 0; i < n; i++)
          Tk('sw-c$i', [
            const Kf(o: 0, t: Tf(), off: 0, ease: Ease.out),
            const Kf(o: 1, t: Tf(), off: .12, ease: Ease.out),
            Kf(o: 1, t: Tf(rot: -(n - i) * 13.0), off: .5),
            Kf(o: 1, t: Tf(rot: -(n - i) * 13.0), off: .58, ease: Ease.inOut),
            const Kf(o: 1, t: Tf(), off: 1),
          ], dur: 800, ease: Ease.linear, delay: 20),
        Tk('sw-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 560),
        Tk('sw-word', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 600),
        Tk('sw-tag', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 690),
      ];
    },
  ),
];
