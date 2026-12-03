// Shopping splashes C (variants/shopping-c.js): marketplace and live
// shopping, with play.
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

// ---- Shared motion helpers (the same as the top of shopping-c.js) ----------

Tk _rise(String p, int delay, [int dur = 320, double y = 10]) => Tk(p, [Kf(o: 0, t: Tf(y: y)), const Kf(o: 1, t: Tf())], dur: dur, ease: Ease.out, delay: delay);

/// Spring pop for a logo: scale .8 → 1 on the spring, opacity on its own
/// short ease.
List<Tk> _pop(String p, int delay, [Spring? sp]) => [
      Tk(p, const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: delay),
      Tk(p, const [Kf(t: Tf(s: .8)), Kf(t: Tf())], spring: sp ?? Spring.pop, delay: delay),
    ];

/// A ring that appears at its delay and spreads out (hidden before it).
Tk _ripple(String p, int delay, int dur, double s0, double s1, double o) => Tk(
    p,
    [
      Kf(o: 0, t: Tf(s: s0), off: 0),
      Kf(o: o, t: Tf(s: s0), off: .01, ease: Ease.out),
      Kf(o: 0, t: Tf(s: s1), off: 1),
    ],
    dur: dur,
    ease: Ease.linear,
    delay: delay);

/// Gravity: speeds up into the hit.
const Curve _accel = Cubic(.55, 0, .85, .4);
const String _heart = 'M12 21s-7.5-4.6-9.6-9.2C1 8.6 3 5 6.6 5c2.2 0 3.6 1.2 5.4 3.2C13.8 6.2 15.2 5 17.4 5 21 5 23 8.6 21.6 11.8 19.5 16.4 12 21 12 21z';
const Color _white = Color(0xFFFFFFFF);


final Spring _cardSpring = Spring(500, .55);

// ---- 1 Coupon tear ---------------------------------------------------------

/// The coupon half: accent, rounded on its outer side, with two notches of
/// r 13 (13 → 13.5 px anti-aliased in CSS) at the perforation corners.
class _CouponHalf extends CustomPainter {
  _CouponHalf(this.color, {required this.left});
  final Color color;

  /// true: the left half (round left corners, notches on the right edge).
  final bool left;

  @override
  void paint(Canvas canvas, Size s) {
    const r = Radius.circular(20);
    final rr = left
        ? RRect.fromRectAndCorners(Offset.zero & s, topLeft: r, bottomLeft: r)
        : RRect.fromRectAndCorners(Offset.zero & s, topRight: r, bottomRight: r);
    final x = left ? s.width : 0.0;
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: 13.25))
      ..addOval(Rect.fromCircle(center: Offset(x, s.height), radius: 13.25));
    final p = Path.combine(PathOperation.difference, Path()..addRRect(rr), notches);
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CouponHalf o) => o.color != color || o.left != left;
}

// ---- 2 Slot price ----------------------------------------------------------

/// The reel lengths of the sale figure's digits (9, 13, 17 …).
List<int> _slotLens(String sale) {
  final out = <int>[];
  for (final ch in sale.characters) {
    if (RegExp(r'^\d$').hasMatch(ch)) out.add(9 + out.length * 4);
  }
  return out;
}

int _slotSyms(String sale) => sale.characters.where((ch) => !RegExp(r'^\d$').hasMatch(ch)).length;

// ---- 6 Seller pins ---------------------------------------------------------

const List<(double, double)> _pins = [(64, 214), (292, 168), (350, 318), (326, 566), (196, 660), (52, 540), (36, 366)];

// ---- 7 Card flip -----------------------------------------------------------

/// The card's back: 45° stripes (repeating-linear-gradient, 9 px each) and
/// an 8 px inset ink frame, rounded 22.
class _CardBack extends CustomPainter {
  _CardBack(this.a, this.b, this.ink);
  final Color a, b, ink;

  @override
  void paint(Canvas canvas, Size s) {
    final outer = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(22));
    canvas.save();
    canvas.clipRRect(outer);
    // CSS 45deg points to the top right; the gradient line runs through the
    // centre and is |w sin a| + |h cos a| long.
    const dir = Offset(0.70710678, -0.70710678);
    final len = (s.width + s.height) * 0.70710678;
    final start = s.center(Offset.zero) - dir * (len / 2);
    final shader = ui.Gradient.linear(start, start + dir * 18, [a, a, b, b], [0, .5, .5, 1], TileMode.repeated);
    canvas.drawRect(Offset.zero & s, Paint()..shader = shader);
    canvas.restore();
    final inner = RRect.fromRectAndRadius(Rect.fromLTWH(8, 8, s.width - 16, s.height - 16), const Radius.circular(14));
    canvas.drawDRRect(outer, inner, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_CardBack o) => o.a != a || o.b != b || o.ink != ink;
}

// ---- 8 LIVE pill -----------------------------------------------------------

/// `clip-path: inset(-20% 0 -20% Lpx)`.
class _LeftClip extends CustomClipper<Rect> {
  _LeftClip(this.left);
  final double left;
  @override
  Rect getClip(Size s) => Rect.fromLTRB(left, -s.height * .2, s.width, s.height * 1.2);
  @override
  bool shouldReclip(_LeftClip o) => o.left != left;
}

// ---- 11 Bid ticker ---------------------------------------------------------

const List<int> _bids = [141, 142, 143, 144]; // lot numbers, not prices

final List<SplashDef> shoppingC = [
  // 1 — Coupon tear: a coupon lands, tears apart along its perforation and
  // the brand is behind it.
  SplashDef(
    id: 'shop-coupon-tear',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Coupon tear',
    line: 'A coupon lands, tears apart along its perforation and the brand is behind it.',
    uses: const ['brand', 'mark', 'sale', 'tagline', 'colours'],
    args: const {'brand': 'Clipdeal', 'tagline': 'Deals that clip themselves', 'mark': 'tag', 'bg': '#14213d', 'ink': '#ffffff', 'accent': '#ffcf3f', 'sale': '−30%', 'homeBg': '#f6f7fb', 'homeInk': '#14213d'},
    build: (c) {
      Widget half(bool left, Widget child) => SizedBox(
            width: 150,
            height: 156,
            child: CustomPaint(painter: _CouponHalf(c.accent, left: left), child: child),
          );
      return Center(
        child: SizedBox(
          width: 300,
          height: 156,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: -45,
              right: -45,
              top: -40,
              bottom: -40,
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Part('ct-mark', child: c.mark(size: 72)),
                  const SizedBox(height: 16),
                  Part('ct-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 40))),
                ]),
              ),
            ),
            Positioned.fill(
              child: Part(
                'ct-coupon',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: Part(
                      'ct-l',
                      origin: Alignment.bottomRight,
                      child: half(
                        true,
                        Center(child: Line(c.a.sale ?? '${c.a.currency}10', SplashFonts.grotesk(size: 46, weight: FontWeight.w700, color: c.bg, height: 1, ls: -.03))),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 150,
                    top: 0,
                    child: Part(
                      'ct-r',
                      origin: Alignment.bottomLeft,
                      child: half(
                        false,
                        Stack(clipBehavior: Clip.none, children: [
                          Positioned(left: -1, top: 18, bottom: 18, width: 2, child: DashedBorder(color: cmix(c.bg, .45, transparent), width: 2, top: false, right: false, bottom: false)),
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              child: Center(
                                child: Column(mainAxisSize: MainAxisSize.min, children: [
                                  c.mark(size: 40, color: c.bg),
                                  const SizedBox(height: 8),
                                  Text(c.a.tagline.toUpperCase(),
                                      textAlign: TextAlign.center, style: SplashFonts.sans(size: 12, weight: FontWeight.w600, color: c.bg, height: 1.25, ls: .08)),
                                ]),
                              ),
                            ),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      );
    },
    intro: (c) {
      Tk tear(String p, double dir) => Tk(
          p,
          [
            const Kf(t: Tf(), o: 1, off: 0, ease: Ease.out),
            Kf(t: Tf(rot: dir * 3), o: 1, off: .22, ease: const Cubic(.3, 0, .2, 1)),
            const Kf(o: 1, off: .5),
            Kf(t: Tf(x: dir * 120, y: dir < 0 ? 70 : 40, rot: dir * 20), o: 0, off: 1),
          ],
          dur: 540,
          ease: Ease.linear,
          delay: 330);
      return [
        Tk('ct-coupon', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out),
        Tk('ct-coupon', const [Kf(t: Tf(y: 24, s: .92)), Kf(t: Tf())], spring: Spring.soft),
        tear('ct-l', -1),
        tear('ct-r', 1),
        ..._pop('ct-mark', 470),
        _rise('ct-word', 560, 340),
      ];
    },
  ),

  // 2 — Slot reel: a short number (the app's sale value) rolls like a slot
  // reel and lands; the brand settles under it.
  SplashDef(
    id: 'shop-slot-price',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Slot reel',
    line: 'A short number (the app\'s sale value) rolls like a slot reel and lands; the brand settles under it.',
    uses: const ['brand', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Pricely', 'sale': '#427'},
    build: (c) {
      final sale = c.a.sale ?? '#427';
      final st = SplashFonts.grotesk(size: 120, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.04).copyWith(fontFeatures: const [ui.FontFeature.tabularFigures()]);
      var col = 0, sym = 0;
      final glyphs = <Widget>[];
      for (final ch in sale.characters) {
        if (RegExp(r'^\d$').hasMatch(ch)) {
          final d = int.parse(ch), len = 9 + col * 4;
          final seq = [for (var k = 0; k < len; k++) (((d - len + 1 + k) % 10) + 10) % 10];
          glyphs.add(ClipRect(
            child: SizedBox(
              height: 120,
              child: Stack(clipBehavior: Clip.none, children: [
                Opacity(opacity: 0, child: Text(ch, style: st)),
                Positioned(
                  left: 0,
                  top: 0,
                  child: Part('sl-strip$col',
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        for (final n in seq) Text('$n', style: st),
                      ])),
                ),
              ]),
            ),
          ));
          col++;
        } else {
          glyphs.add(ClipRect(child: SizedBox(height: 120, child: Part('sl-sym$sym', child: Text(ch == ' ' ? ' ' : ch, style: st)))));
          sym++;
        }
      }
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // (Scaled down only if a stand-in face is wider than the stage.)
          FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: glyphs)),
          const SizedBox(height: 30),
          Row(mainAxisSize: MainAxisSize.min, children: [
            Part('sl-mark', child: c.mark(size: 48)),
            const SizedBox(width: 12),
            Part('sl-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 40))),
          ]),
        ]),
      );
    },
    intro: (c) {
      final sale = c.a.sale ?? '#427';
      final lens = _slotLens(sale);
      const em = 120.0;
      return [
        for (var i = 0; i < lens.length; i++)
          Tk('sl-strip$i', [
            const Kf(t: Tf(y: em), blur: 3, off: 0, ease: Cubic(.2, .6, .3, 1)),
            const Kf(blur: 1, off: .6),
            Kf(t: Tf(y: (-(lens[i] - 1) - 0.07) * em), blur: 0, off: .84, ease: Ease.out),
            Kf(t: Tf(y: -(lens[i] - 1) * em), blur: 0, off: 1),
          ], dur: 640 + i * 120, ease: Ease.linear, delay: i * 30),
        for (var i = 0; i < _slotSyms(sale); i++) Tk('sl-sym$i', const [Kf(t: Tf(y: em)), Kf(t: Tf())], dur: 460, ease: Ease.drawer, delay: 40 + i * 60),
        ..._pop('sl-mark', 560),
        Tk('sl-word', const [Kf(o: 0, t: Tf(x: -8)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 620),
      ];
    },
  ),

  // 3 — Box drop: a parcel drops and squashes on landing, its tape carries
  // the mark, the flaps pop open.
  SplashDef(
    id: 'shop-box-drop',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Box drop',
    line: 'A parcel drops and squashes on landing, its tape carries the mark, the flaps pop open.',
    uses: const ['brand', 'mark', 'colours'],
    args: const {'brand': 'Parcelo', 'tagline': 'Delivered tomorrow', 'mark': 'monogram', 'bg': '#1f4fd6', 'ink': '#ffffff', 'accent': '#d9a066', 'homeBg': '#f4f6fd', 'homeInk': '#0f1d4a'},
    build: (c) {
      // Flaps: planks lying on the lid, hinged 10 px in from the box's outer
      // top corners.
      final flapC = cmix(c.accent, .8, const Color(0xFF3A220C));
      Widget flap(bool left) => Positioned(
            left: left ? 0 : null,
            right: left ? null : 0,
            top: -16,
            width: 96,
            height: 20,
            child: Part(left ? 'bd-left' : 'bd-right',
                origin: Alignment(left ? 10 / 96 * 2 - 1 : 86 / 96 * 2 - 1, 0),
                child: DecoratedBox(decoration: BoxDecoration(color: flapC, borderRadius: BorderRadius.circular(5)))),
          );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 10,
                right: 10,
                bottom: -12,
                height: 20,
                child: Part('bd-shadow',
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6, tileMode: TileMode.decal),
                      child: const DecoratedBox(decoration: BoxDecoration(color: Color(0x47000000), borderRadius: BorderRadius.all(Radius.elliptical(90, 10)))),
                    )),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 150,
                child: Part(
                  'bd-drop',
                  child: Part(
                    'bd-box',
                    origin: Alignment.bottomCenter,
                    child: Stack(clipBehavior: Clip.none, children: [
                      flap(true),
                      flap(false),
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4), bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                          child: ColoredBox(
                            color: c.accent,
                            child: Stack(children: [
                              Positioned(left: 0, right: 0, top: 0, height: 10, child: Part('bd-inside', child: ColoredBox(color: cmix(c.accent, .55, const Color(0xFF2A1806))))),
                              Positioned(left: 0, right: 0, top: 52, height: 54, child: Part('bd-tape', origin: Alignment.centerLeft, child: ColoredBox(color: cmix(c.ink, .88, c.accent)))),
                              Positioned(left: 0, right: 0, top: 52, height: 54, child: Center(child: Part('bd-mark', child: c.mark(size: 42, color: c.bg)))),
                            ]),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 38),
          Part('bd-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 40))),
        ]),
      );
    },
    intro: (c) {
      const t = 720.0, hit = 300 / t;
      return [
        Tk('bd-drop', const [
          Kf(o: 0, t: Tf(y: -520), off: 0, ease: Ease.linear),
          Kf(o: 1, off: .1, ease: _accel),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 300, ease: Ease.linear),
        Tk('bd-box', const [
          Kf(t: Tf(sx: .94, sy: 1.07), off: 0),
          Kf(t: Tf(sx: .94, sy: 1.07), off: hit, ease: Ease.out),
          Kf(t: Tf(sx: 1.13, sy: .84), off: hit + .1, ease: Ease.out),
          Kf(t: Tf(sx: .97, sy: 1.04), off: hit + .3, ease: Ease.out),
          Kf(t: Tf(), off: 1),
        ], dur: 720, ease: Ease.linear),
        Tk('bd-shadow', const [
          Kf(o: 0, t: Tf(sx: .4), off: 0, ease: _accel),
          Kf(o: 1, t: Tf(sx: 1.12), off: hit + .1, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: 1), off: 1),
        ], dur: 720, ease: Ease.linear),
        Tk('bd-tape', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 260, ease: Ease.out, delay: 360),
        ..._pop('bd-mark', 470),
        Tk('bd-left', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: -146))], spring: Spring.pop, delay: 520),
        Tk('bd-right', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 146))], spring: Spring.pop, delay: 545),
        Tk('bd-inside', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: 540),
        _rise('bd-word', 640, 320),
      ];
    },
  ),

  // 4 — Stall dashes (was "Smile underline"): five short dashes open out of
  // one at the centre into a straight row; the name comes into focus above.
  SplashDef(
    id: 'shop-smile-line',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Stall dashes',
    line: 'Five short dashes open out of one at the centre into a straight row, like stalls along a street; the name comes into focus above them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Stallwick', 'tagline': 'Stalls from every street', 'bg': '#14324a', 'ink': '#f6f2e9', 'accent': '#6fd6b0', 'muted': '#b4c4d1', 'homeBg': '#f3f6f8', 'homeInk': '#14324a'},
    build: (c) {
      // Five dashes, 36 wide on a 44 px pitch; the row stays level the whole time.
      final alt = cmix(c.ink, .85, c.bg);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('sm-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 60))),
          const SizedBox(height: 14),
          Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < 5; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Part('sm-dash$i',
                  child: Container(
                    width: 36,
                    height: 8,
                    decoration: BoxDecoration(color: i.isOdd ? alt : c.accent, borderRadius: BorderRadius.circular(4)),
                  )),
            ],
          ]),
          const SizedBox(height: 14),
          Part('sm-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      // The centre dash grows first; the others slide out from behind it on a soft spring.
      for (var i = 0; i < 5; i++) ...[
        Tk('sm-dash$i', const [Kf(o: 0), Kf(o: 1)], dur: 150, ease: Ease.out, delay: (i - 2).abs() * 50),
        Tk('sm-dash$i', [Kf(t: Tf(x: (2 - i) * 44.0, sx: i == 2 ? 0 : .6)), const Kf(t: Tf())], spring: Spring.soft, delay: (i - 2).abs() * 50),
      ],
      Tk('sm-word', const [Kf(o: 0, t: Tf(s: .94), blur: 6), Kf(o: 1, t: Tf(), blur: 0)], dur: 440, ease: Ease.out, delay: 280),
      _rise('sm-tag', 600, 320, 6),
    ],
  ),

  // 5 — Confetti once: the mark pops on a spring and twelve brand-coloured
  // chips burst out once and fall away.
  SplashDef(
    id: 'shop-confetti-once',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Confetti once',
    line: 'The mark pops on a spring and twelve brand-coloured chips burst out once and fall away.',
    uses: const ['brand', 'mark', 'colours'],
    args: const {'brand': 'Kindly', 'tagline': 'Little treats, every day', 'mark': 'star', 'bg': '#ffe7ec', 'ink': '#3b1230', 'accent': '#ff4f7b', 'homeBg': '#fff7f9', 'homeInk': '#3b1230'},
    build: (c) {
      final tones = [c.accent, c.ink, cmix(c.accent, .55, c.ink)];
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 112,
            height: 112,
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < 12; i++)
                Positioned(
                  left: 56 - 4,
                  top: 56 + (i % 4 == 1 ? -4 : -7),
                  width: 8,
                  height: i % 4 == 1 ? 8 : 14,
                  child: Part('cf-chip$i',
                      child: DecoratedBox(
                          decoration: i % 4 == 1
                              ? BoxDecoration(color: tones[i % 3], shape: BoxShape.circle)
                              : BoxDecoration(color: tones[i % 3], borderRadius: BorderRadius.circular(2)))),
                ),
              Part('cf-mark', child: c.mark(size: 112)),
            ]),
          ),
          const SizedBox(height: 22),
          Part('cf-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 42))),
        ]),
      );
    },
    intro: (c) {
      final chips = <Tk>[];
      for (var i = 0; i < 12; i++) {
        final ang = (i / 12) * math.pi * 2 - math.pi / 2 + (i.isOdd ? .18 : -.12);
        final r = 104 + (i * 37 % 5) * 14;
        final dx = math.cos(ang) * r, dy = math.sin(ang) * r * .9 - 18;
        final rot = (i.isOdd ? 1 : -1) * (160 + i * 23).toDouble();
        chips.add(Tk('cf-chip$i', [
          const Kf(t: Tf(s: .6), o: 0, off: 0, ease: Cubic(.15, .75, .35, 1)),
          const Kf(o: 1, off: .08),
          Kf(t: Tf(x: toFixed(dx), y: toFixed(dy), rot: rot / 2), off: .4, ease: const Cubic(.45, 0, .8, .6)),
          const Kf(o: 1, off: .62),
          Kf(t: Tf(x: toFixed(dx * 1.12), y: toFixed(dy + 130), rot: rot, s: .9), o: 0, off: 1),
        ], dur: 760, ease: Ease.linear, delay: 90 + (i % 3) * 12));
      }
      return [
        ..._pop('cf-mark', 0),
        ...chips,
        _rise('cf-word', 500, 360),
      ];
    },
  ),

  // 6 — Seller pins: map pins drop in around the screen, lines run from each
  // one to the centre where the mark lands.
  SplashDef(
    id: 'shop-seller-pins',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Seller pins',
    line: 'Map pins drop in around the screen, lines run from each one to the centre where the mark lands.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Mercato', 'tagline': 'Every local seller, one app', 'mark': 'bag', 'bg': '#0f5c4d', 'ink': '#ffffff', 'accent': '#ffcf4a', 'homeBg': '#f3f8f6', 'homeInk': '#0b2a23'},
    build: (c) {
      const cx = 195.0, cy = 390.0;
      final lineC = cmix(c.ink, .55, transparent);
      return StageBox(children: [
        Positioned.fill(
          child: Part(
            'pn-net',
            child: Stack(clipBehavior: Clip.none, children: [
              for (var i = 0; i < _pins.length; i++)
                Positioned.fill(
                  child: Part.builder('pn-line$i', builder: (_, v) {
                    final (x, y) = _pins[i];
                    final dx = cx - x, dy = cy - y, l = math.sqrt(dx * dx + dy * dy), k = (l - 64) / l;
                    // A `pathLength="1"` line, dasharray '1 2' at the track's offset.
                    final line = Path()
                      ..moveTo(x, y)
                      ..lineTo(toFixed(x + dx * k), toFixed(y + dy * k));
                    return SvgPaint(
                        viewBox: const Rect.fromLTWH(0, 0, 390, 844),
                        shapes: [SvgShape.fromPath(line, stroke: lineC, width: 1.5, cap: StrokeCap.round, dash: Moves.lineDash, dashOffset: v.v ?? 1.02, pathLength: 1)]);
                  }),
                ),
              for (var i = 0; i < _pins.length; i++)
                Positioned(
                  left: _pins[i].$1 - 15,
                  top: _pins[i].$2 - 40,
                  width: 30,
                  height: 40,
                  child: Part('pn-pin$i',
                      origin: Alignment.bottomCenter,
                      child: SvgPaint(shapes: [
                        SvgShape.path('M15 39C15 39 2 24 2 14.5a13 13 0 0 1 26 0C28 24 15 39 15 39z', fill: i % 3 == 1 ? c.accent : c.ink),
                        SvgShape.circle(15, 14.5, 5, fill: c.bg),
                      ], viewBox: const Rect.fromLTWH(0, 0, 30, 40), width: 30, height: 40)),
                ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: cy - 48,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('pn-mark', child: c.mark(size: 96)),
            const SizedBox(height: 20),
            Part('pn-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 40))),
            const SizedBox(height: 20 - 8),
            Part('pn-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < _pins.length; i++) ...[
        Tk('pn-pin$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: i * 34),
        Tk('pn-pin$i', const [Kf(t: Tf(y: -28, s: .8)), Kf(t: Tf())], spring: Spring.pop, delay: i * 34),
      ],
      // Each line runs out from its pin, then is pulled into the mark.
      for (var i = 0; i < _pins.length; i++)
        Moves.drawErase('pn-line$i', 480, holdFrom: .5, holdTo: .55, delay: 220 + i * 20),
      ..._pop('pn-mark', 480),
      Tk('pn-net', const [Kf(o: 1, t: Tf(s: 1)), Kf(o: 0, t: Tf(s: .94))], dur: 240, ease: Ease.exit, delay: 600),
      _rise('pn-word', 680, 300),
      _rise('pn-tag', 740, 240, 6),
    ],
  ),

  // 7 — Card flip: a card is tossed up, flips on its Y axis like a playing
  // card and lands face up with the mark.
  SplashDef(
    id: 'shop-card-flip',
    cat: 'shopping',
    sub: 'marketplace',
    name: 'Card flip',
    line: 'A card is tossed up, flips on its Y axis like a playing card and lands face up with the mark.',
    uses: const ['brand', 'mark', 'colours'],
    args: const {'brand': 'Kartwheel', 'tagline': 'Deal yourself in', 'mark': 'star', 'bg': '#4b2bd1', 'ink': '#ffffff', 'accent': '#ffd23f', 'homeBg': '#f7f5ff', 'homeInk': '#1d1150'},
    build: (c) {
      final shadow = BoxShadow(offset: const Offset(0, 18), blurRadius: cssBlurRadius(40), color: const Color(0x40000000));
      final front = DecoratedBox(
        decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(22), boxShadow: [shadow]),
        child: Stack(children: [
          Positioned(left: 14, top: 14, child: c.mark(size: 22, color: c.bg)),
          Positioned(right: 14, bottom: 14, child: Transform.rotate(angle: math.pi, child: c.mark(size: 22, color: c.bg))),
          Center(child: c.mark(size: 96, color: c.bg)),
        ]),
      );
      final back = DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), boxShadow: [shadow]),
        child: CustomPaint(painter: _CardBack(c.accent, cmix(c.accent, .78, c.bg), c.ink)),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part(
            'cd-toss',
            child: Part.builder('cd-card', builder: (_, v) {
              // backface-visibility: hidden — the face turned to the viewer shows.
              return SizedBox(width: 190, height: 256, child: Backface(t: v.t, back: Transform.flip(flipX: true, child: back), child: front));
            }),
          ),
          const SizedBox(height: 34),
          Part('cd-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 40))),
        ]),
      );
    },
    intro: (c) => [
      Tk('cd-toss', const [
        Kf(o: 0, t: Tf(y: 90, s: .9), off: 0, ease: Ease.out),
        Kf(o: 1, off: .25),
        Kf(o: 1, t: Tf(y: -14, s: 1), off: .55, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 620, ease: Ease.linear),
      // The parent's `perspective: 900px` is written on the card.
      Tk('cd-card', const [Kf(t: Tf(persp: 900, rotY: -180)), Kf(t: Tf(persp: 900, rotY: 0))], spring: _cardSpring, delay: 120),
      _rise('cd-word', 560, 340),
    ],
  ),

  // 8 — LIVE pill: a live dot pulses twice, opens into the LIVE pill, and
  // the pill slides aside for the name.
  SplashDef(
    id: 'shop-live-pill',
    cat: 'shopping',
    sub: 'live',
    name: 'LIVE pill',
    line: 'A live dot pulses twice, opens into the LIVE pill, and the pill slides aside for the name.',
    uses: const ['brand', 'sale', 'tagline', 'colours'],
    build: (c) {
      final pill = Container(
        height: 36,
        padding: const EdgeInsets.fromLTRB(13, 0, 16, 0),
        decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(18)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(width: 10, height: 10, child: DecoratedBox(decoration: BoxDecoration(color: _white, shape: BoxShape.circle))),
          const SizedBox(width: 14),
          Line(c.a.sale ?? 'LIVE', SplashFonts.grotesk(size: 15, weight: FontWeight.w700, color: _white, ls: .12)),
        ]),
      );
      final word = Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 42));
      // The pill scales about its dot (transform-origin 18px 50%): the scaled
      // part is a 36 × 36 box on the dot with the whole pill overflowing it.
      final animatedPill = Part(
        'lp-pill',
        child: SizedBox(
          width: 36,
          height: 36,
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            minWidth: 0,
            maxWidth: double.infinity,
            child: Part('lp-pill-clip', child: pill),
          ),
        ),
      );
      // The rings sit on the dot before the pill slides: x 195, y = the
      // column's top + (42 − 36) / 2 + 18 — the column (42 + 16 + 19.5 =
      // 77.5) is centred, so 17.75 above the centre.
      Widget ring(int i) => Center(
            child: Transform.translate(
              offset: const Offset(0, -77.5 / 2 + 3 + 18),
              child: Part('lp-ring$i',
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2))),
                  )),
            ),
          );
      return Stack(fit: StackFit.expand, children: [
        ring(0),
        ring(1),
        Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              // The row as laid out (for its size); the live parts are drawn
              // over it.
              Opacity(
                opacity: 0,
                child: Row(mainAxisSize: MainAxisSize.min, children: [pill, const SizedBox(width: 14), word]),
              ),
              Positioned.fill(
                child: LayoutBuilder(builder: (context, box) {
                  // dx = 195 − dot x: the dot starts on the screen's centre.
                  final dx = box.maxWidth / 2 - 18;
                  return Part.builder('lp-move', builder: (_, v) {
                    final k = v.v ?? 0;
                    return Stack(clipBehavior: Clip.none, children: [
                      Align(
                        alignment: Alignment.centerRight,
                        // The name's clip edge follows the pill's right edge.
                        child: Part('lp-word', child: ClipRect(clipper: _LeftClip(math.max(0, dx - 14) * k), child: word)),
                      ),
                      Align(alignment: Alignment.centerLeft, child: Transform.translate(offset: Offset(dx * k, 0), child: animatedPill)),
                    ]);
                  });
                }),
              ),
            ]),
            const SizedBox(height: 16),
            Part('lp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      Tk('lp-pill', const [
        Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.pop),
        Kf(o: 1, t: Tf(s: 1), off: .2, ease: Ease.inOut),
        Kf(t: Tf(s: 1.16), off: .38, ease: Ease.inOut),
        Kf(t: Tf(s: 1), off: .56, ease: Ease.inOut),
        Kf(t: Tf(s: 1.16), off: .74, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 520, ease: Ease.linear),
      Tk('lp-pill-clip', const [
        Kf(clip: ClipInset(Len(0), Len(-36, 1), Len(0), Len(0), radius: 18)),
        Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 18)),
      ], dur: 300, ease: Ease.out, delay: 470),
      for (var i = 0; i < 2; i++) _ripple('lp-ring$i', 150 + i * 190, 460, .9, 2.6, .7),
      // The pill slides back to the row's start; the name is uncovered behind
      // it (v: 1 → 0 of the slide).
      Tk('lp-move', const [Kf(v: 1), Kf(v: 0)], dur: 340, ease: Ease.inOut, delay: 620),
      Tk('lp-word', const [Kf(o: 0, off: 0), Kf(o: 1, off: .15), Kf(o: 1, off: 1)], dur: 340, ease: Ease.linear, delay: 620),
      _rise('lp-tag', 720, 260, 6),
    ],
  ),

  // 9 — Gavel tap: a gavel taps once, a ring ripples out and the mark
  // appears where it struck.
  SplashDef(
    id: 'shop-gavel-tap',
    cat: 'shopping',
    sub: 'live',
    name: 'Gavel tap',
    line: 'A gavel taps once, a ring ripples out and the mark appears where it struck.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Gavelle', 'tagline': 'Live auctions, every night', 'mark': 'monogram', 'bg': '#120c22', 'ink': '#ffffff', 'accent': '#ffb547', 'homeBg': '#fbf8f2', 'homeInk': '#1a1328'},
    build: (c) {
      const cy = 380.0;
      return StageBox(children: [
        Positioned(
          left: 195 - 50,
          top: cy - 50,
          width: 100,
          height: 100,
          child: Part('gv-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: cy - 48,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('gv-mark', child: c.mark(size: 96, color: c.accent)),
            const SizedBox(height: 22),
            Part('gv-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42, weight: FontWeight.w500))),
            const SizedBox(height: 22 - 8),
            Part('gv-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
        Positioned(
          left: 195 - 32,
          top: cy - 100,
          width: 200,
          height: 120,
          child: Part('gv-gavel',
              origin: const Alignment(190 / 200 * 2 - 1, 59 / 120 * 2 - 1),
              child: SvgPaint(shapes: [
                SvgShape.rect(58, 52, 138, 14, rx: 7, fill: cmix(c.accent, .55, c.ink)),
                SvgShape.rect(10, 20, 44, 80, rx: 9, fill: c.accent),
                SvgShape.rect(10, 32, 44, 7, fill: c.bg, opacity: .28),
                SvgShape.rect(10, 81, 44, 7, fill: c.bg, opacity: .28),
              ], viewBox: const Rect.fromLTWH(0, 0, 200, 120), width: 200, height: 120)),
        ),
      ]);
    },
    intro: (c) => [
      Tk('gv-gavel', const [
        Kf(o: 0, t: Tf(rot: 14), off: 0, ease: Ease.out),
        Kf(o: 1, off: .15),
        Kf(t: Tf(rot: 32), off: .4, ease: Cubic(.6, 0, .95, .5)),
        Kf(o: 1, t: Tf(rot: 0), off: .57, ease: Ease.out),
        Kf(o: 1, t: Tf(rot: 6), off: .68, ease: Ease.inOut),
        Kf(o: 0, t: Tf(rot: 40), off: 1),
      ], dur: 540, ease: Ease.linear),
      // 'rotate(6deg)' → 'rotate(40deg) translateY(-24px)': the browser pads
      // the shorter list, so the lift happens in the rotated frame — an added
      // translate after the rotation.
      Tk('gv-gavel', const [
        Kf(t: Tf(), off: 0),
        Kf(t: Tf(), off: .68, ease: Ease.inOut),
        Kf(t: Tf(y: -24), off: 1),
      ], dur: 540, ease: Ease.linear, add: true),
      _ripple('gv-ring', 305, 560, .6, 2.8, .8),
      ..._pop('gv-mark', 320),
      _rise('gv-word', 540, 340),
      _rise('gv-tag', 640, 300, 6),
    ],
  ),

  // 10 — Hearts stream: hearts float up from the bottom like a live stream
  // and gather where the mark forms.
  SplashDef(
    id: 'shop-hearts-stream',
    cat: 'shopping',
    sub: 'live',
    name: 'Hearts stream',
    line: 'Hearts float up from the bottom like a live stream and gather where the mark forms.',
    uses: const ['brand', 'mark', 'tagline', 'colours'],
    args: const {'brand': 'Swoon', 'tagline': 'Shop with the people you follow'},
    build: (c) {
      const xs = [72.0, 300.0, 150.0, 246.0, 40.0, 336.0, 196.0, 110.0];
      const sizes = [26.0, 22.0, 30.0, 24.0, 20.0, 26.0, 22.0, 18.0];
      final tones = [c.accent, c.ink, cmix(c.accent, .6, c.ink)];
      return StageBox(children: [
        for (var i = 0; i < xs.length; i++)
          Positioned(
            left: xs[i] - sizes[i] / 2,
            top: 844 - 40 + (i % 3) * 36.0,
            width: sizes[i],
            height: sizes[i],
            child: Part('hs-h$i', child: SvgPaint(shapes: [SvgShape.path(_heart, fill: tones[i % 3])], viewBox: const Rect.fromLTWH(0, 0, 24, 24), width: sizes[i], height: sizes[i])),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: 380 - 52,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('hs-mark', child: c.mark(size: 104)),
            const SizedBox(height: 20),
            Part('hs-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 44))),
            const SizedBox(height: 20 - 8),
            Part('hs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) {
      const xs = [72.0, 300.0, 150.0, 246.0, 40.0, 336.0, 196.0, 110.0];
      return [
        for (var i = 0; i < xs.length; i++)
          () {
            final dx = 195 - xs[i], dy = 380 - (844 - 40 + (i % 3) * 36) - 12.0, sway = (i.isOdd ? 1 : -1) * 26.0;
            return Tk('hs-h$i', [
              const Kf(o: 0, t: Tf(s: .8), off: 0, ease: Ease.out),
              const Kf(o: 1, off: .14),
              Kf(t: Tf(x: toFixed(dx * .3 + sway), y: toFixed(dy * .55), s: 1, rot: sway / 3), off: .55, ease: Ease.inOut),
              const Kf(o: .9, off: .8),
              Kf(o: 0, t: Tf(x: dx, y: dy, s: .55), off: 1),
            ], dur: 560 + (i % 3) * 40, ease: Ease.linear, delay: i * 40);
          }(),
        ..._pop('hs-mark', 440),
        _rise('hs-word', 580, 340),
        _rise('hs-tag', 660, 300, 6),
      ];
    },
  ),

  // 11 — Bid ticker: the lot number ticks up three times with a small pop,
  // then SOLD stamps across it and the name settles.
  SplashDef(
    id: 'shop-bid-ticker',
    cat: 'shopping',
    sub: 'live',
    name: 'Bid ticker',
    line: 'The lot number ticks up three times with a small pop, then SOLD stamps across it and the name settles.',
    uses: const ['brand', 'mark', 'label', 'stamp', 'colours'],
    args: const {'brand': 'Outbid', 'tagline': 'Live auctions', 'mark': 'tag', 'label': '#', 'stamp': 'SOLD'},
    build: (c) {
      const tab = [ui.FontFeature.tabularFigures()];
      final num = SplashFonts.grotesk(size: 96, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.04).copyWith(fontFeatures: tab);
      // letter-spacing −.04em is computed on the row (96 px) and inherited
      // as −3.84 px by the 48 px currency.
      final cur = SplashFonts.grotesk(size: 48, weight: FontWeight.w700, color: c.muted, height: 1, ls: -.08).copyWith(fontFeatures: tab);
      final stamp = (c.a['stamp'] as String?) ?? 'SOLD';
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.only(right: 38),
            child: Stack(clipBehavior: Clip.none, children: [
              Part(
                'bt-row',
                child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Part('bt-cur', child: Padding(padding: const EdgeInsets.only(top: 10), child: Line((c.a['label'] as String?) ?? '#', cur))),
                  const SizedBox(width: 4),
                  ClipRect(
                    child: SizedBox(
                      height: 96,
                      child: Stack(children: [
                        Opacity(opacity: 0, child: Text('${_bids.last}', style: num)),
                        for (var i = 0; i < _bids.length; i++)
                          Positioned.fill(child: Part('bt-n$i', child: Text('${_bids[i]}', style: num, textAlign: TextAlign.right, maxLines: 1, softWrap: false))),
                      ]),
                    ),
                  ),
                ]),
              ),
              Positioned(
                right: -38,
                bottom: -22,
                child: Part(
                  'bt-stamp',
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: cmix(c.bg, .7, transparent),
                      border: Border.all(color: c.accent, width: 3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Line(stamp, SplashFonts.grotesk(size: 24, weight: FontWeight.w700, color: c.accent, height: 1, ls: .14)),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 52),
          Row(mainAxisSize: MainAxisSize.min, children: [
            Part('bt-mark', child: c.mark(size: 40)),
            const SizedBox(width: 12),
            Part('bt-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 36))),
          ]),
        ]),
      );
    },
    intro: (c) {
      const d = 640.0, step = 110;
      const at = [0, 170, 330, 490];
      final ns = <Tk>[];
      for (var i = 0; i < at.length; i++) {
        // (translateY in % of the box, offset, easing of the segment after it)
        final f = <(double, double, Curve?)>[(1, 0, Ease.out)];
        void push(num t, double y, Curve? e) => f.add((y, math.min(1, t / d), e));
        if (at[i] > 0) push(at[i], 1, Ease.out);
        push(at[i] + step, 0, Ease.linear);
        if (i < at.length - 1) {
          f[f.length - 1] = (f.last.$1, f.last.$2, Ease.linear);
          push(at[i + 1], 0, Ease.out);
          push(at[i + 1] + step, -1, Ease.linear);
        }
        if (f.last.$2 < 1) f.add((f.last.$1, 1, null));
        ns.add(Tk('bt-n$i', [for (final (y, off, e) in f) Kf(t: Tf(yp: y), off: off, ease: e)], dur: d.round(), ease: Ease.linear));
      }
      final bump = <Kf>[const Kf(t: Tf(s: 1), off: 0, ease: Ease.linear)];
      for (final t in at.skip(1)) {
        bump
          ..add(Kf(t: const Tf(s: 1), off: t / d, ease: Ease.out))
          ..add(Kf(t: const Tf(s: 1.07), off: (t + 70) / d, ease: Ease.out))
          ..add(Kf(t: const Tf(s: 1), off: (t + 150) / d, ease: Ease.linear));
      }
      bump.add(const Kf(t: Tf(s: 1), off: 1));
      return [
        Tk('bt-cur', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out),
        ...ns,
        Tk('bt-row', bump, dur: d.round(), ease: Ease.linear),
        Tk('bt-stamp', const [
          Kf(o: 0, t: Tf(rot: -10, s: 1.6), off: 0, ease: Cubic(.5, 0, .9, .45)),
          Kf(o: 1, t: Tf(rot: -10, s: .94), off: .55, ease: Ease.out),
          Kf(o: 1, t: Tf(rot: -10, s: 1), off: 1),
        ], dur: 300, ease: Ease.linear, delay: 600),
        ..._pop('bt-mark', 600),
        Tk('bt-word', const [Kf(o: 0, t: Tf(x: -8)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 660),
      ];
    },
  ),
];
