// Travel splashes A (variants/trv-a.js) — flights (nine) and trip planning
// (one). Travel tone: calm, short travel distances, no bounce; airport codes,
// cities and times come from args (route, categories, sale).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the trv-a.js helpers) -----------------------------------

const _white = Color(0xFFFFFFFF);
const _tnum = [ui.FontFeature.tabularFigures()];

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// `fadeUp(c, el, delay, dur = 320, dy = 10)`.
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// `fadeIn(c, el, delay, dur = 300)`.
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// `codes(a)`: airport codes from args — route, else the sale text "LIS → OSL".
List<String> _codes(SplashArgs a) {
  final r = a['route'];
  if (r is List && r.length > 1) return r.cast<String>().take(2).toList();
  return (a.sale ?? 'LIS → OSL').split(RegExp(r'\s*(?:→|->|–|—|-)\s*')).take(2).toList();
}

const _planeD = 'M14 0c0-1.4-1.2-2-2.4-2H4L-3-12h-3l3.5 10H-8l-2.5-3.2H-13l1.6 5.2-1.6 5.2h2.5L-8 2h5.5L-6 12h3L4 2h7.6C12.8 2 14 1.4 14 0z';

/// `plane(size, color)`: a flat top-view plane pointing right.
Widget _plane(double size, Color color) =>
    SvgPaint(viewBox: const Rect.fromLTWH(-16, -16, 32, 32), width: size, height: size, shapes: [SvgShape.path(_planeD, fill: color)]);

/// ease-in-out (sine) and its inverse.
double _sine(double t) => -(math.cos(math.pi * t) - 1) / 2;
double _unsine(double e) => math.acos(1 - 2 * e) / math.pi;

typedef _P = (double, double);
_P _quad(_P p0, _P p1, _P p2, double t) {
  final u = 1 - t;
  return (u * u * p0.$1 + 2 * u * t * p1.$1 + t * t * p2.$1, u * u * p0.$2 + 2 * u * t * p1.$2 + t * t * p2.$2);
}

double _quadAngle(_P p0, _P p1, _P p2, double t) =>
    math.atan2(2 * (1 - t) * (p1.$2 - p0.$2) + 2 * t * (p2.$2 - p1.$2), 2 * (1 - t) * (p1.$1 - p0.$1) + 2 * t * (p2.$1 - p1.$1)) * 180 / math.pi;

/// `CODE`: 600 15px/1 grotesk, .1em, tabular.
TextStyle _code(Color c) => SplashFonts.grotesk(size: 15, weight: FontWeight.w600, color: c, height: 1, ls: .1).copyWith(fontFeatures: _tnum);

/// The name over the tagline in a full-width `.sp-col` whose top is [top].
Widget _nameCol(SplashCtx c, String pre, double top, double size, {double gap = 12}) => Positioned(
      left: 0,
      right: 0,
      top: top,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        SizedBox(height: gap),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

Widget _circle(Color color, {List<BoxShadow>? shadow}) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow));

/// `display:flex; justify-content:space-between; align-items:center` on a
/// row of fixed height: the children at their own widths, the free space
/// shared between them. Laid out without a Flex so a wider fallback face
/// (tests) cannot overflow it.
Widget _spaceBetween(double height, List<Widget> children) => SizedBox(
      height: height,
      child: CustomMultiChildLayout(delegate: _SpaceBetween(children.length), children: [for (var i = 0; i < children.length; i++) LayoutId(id: i, child: children[i])]),
    );

class _SpaceBetween extends MultiChildLayoutDelegate {
  _SpaceBetween(this.n);
  final int n;
  @override
  void performLayout(Size size) {
    final sizes = [for (var i = 0; i < n; i++) layoutChild(i, BoxConstraints.loose(Size(double.infinity, size.height)))];
    final free = size.width - sizes.fold<double>(0, (a, s) => a + s.width);
    final gap = n > 1 ? free / (n - 1) : 0.0;
    var x = 0.0;
    for (var i = 0; i < n; i++) {
      positionChild(i, Offset(x, (size.height - sizes[i].height) / 2));
      x += sizes[i].width + gap;
    }
  }

  @override
  bool shouldRelayout(_SpaceBetween o) => o.n != n;
}

// ---- 1 Arc hop ---------------------------------------------------------------
const _P _p0 = (72, 372), _p1 = (195, 240), _p2 = (318, 372);
final Path _arcPath = Path()
  ..moveTo(_p0.$1, _p0.$2)
  ..quadraticBezierTo(_p1.$1, _p1.$2, _p2.$1, _p2.$2);

// ---- 6 Runway lights ---------------------------------------------------------
final List<({double z, double y, double dx, double r})> _rw = List.generate(7, (i) {
  final z = 1 + i * (2.2 / 6);
  return (z: z, y: 344 + 188 / z, dx: 104 / z, r: 11 / z);
});

// ---- 7 Radar sweep -----------------------------------------------------------
const _blips = [(38.0, 72.0), (104.0, 92.0), (168.0, 52.0), (232.0, 86.0), (298.0, 64.0)]; // [angle from north, radius]

/// A blip's box (`left`, `top` as the HTML writes them, toFixed(1)).
(double, double) _blipBox(int i) {
  final (a, r) = _blips[i];
  final x = 110 + r * math.sin(a * math.pi / 180), y = 110 - r * math.cos(a * math.pi / 180);
  return (toFixed(x - 5), toFixed(y - 5));
}

// ---- 8 Fare heat -------------------------------------------------------------
int _heatLevel(int r, int k) => (r * 3 + k * 2 + ((r * k) % 3)) % 4;

// ---- 4 Departure board -------------------------------------------------------
const _flapInk = Color(0xFFF4F1E8), _flapTop = Color(0xFF272D37), _flapBot = Color(0xFF222832);
const _pool = 'BKXQZRVMHJWYDPGN';

List<String> _flapSeq(String ch, int i) => [' ', _pool[(i * 5 + 3) % _pool.length], _pool[(i * 7 + 11) % _pool.length], ch];

String _boardWord(SplashArgs a) {
  final w = a.brand.toUpperCase();
  return w.length > 7 ? w.substring(0, 7) : w;
}

/// One half of a split-flap tile (`.db-h`): 48 × 33, the letter's upper
/// (`top`) or lower half (font 700 42/66, centred), clipped round.
Widget _flapHalf(String ch, {required bool top}) => ClipRRect(
      borderRadius: top ? const BorderRadius.vertical(top: Radius.circular(7)) : const BorderRadius.vertical(bottom: Radius.circular(7)),
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: ColoredBox(color: top ? _flapTop : _flapBot)),
        Positioned(left: 0, right: 0, top: top ? 0 : -33, height: 66, child: Center(child: Text(ch, textAlign: TextAlign.center, style: _flapStyle()))),
      ]),
    );

TextStyle _flapStyle() => SplashFonts.grotesk(size: 42, weight: FontWeight.w700, color: _flapInk, height: 66 / 42).copyWith(fontFeatures: _tnum);

final List<SplashDef> travelA = [
  // 1 — Arc hop ---------------------------------------------------------------
  SplashDef(
    id: 'trv-arc-hop',
    cat: 'travel',
    sub: 'flights',
    name: 'Arc hop',
    line: 'A dotted great-circle arc draws from one airport code to the other, a small plane rides it, and the logo settles at the destination.',
    uses: const ['brand', 'tagline', 'mark', 'route', 'colours'],
    args: const {
      'brand': 'Arcwise', 'tagline': 'Smarter routes, fewer stops', 'mark': 'globe', 'bg': '#0c2a5b', 'ink': '#ffffff', 'accent': '#ffcf5a', 'route': ['LIS', 'OSL'], 'sale': 'LIS → OSL', //
      'categories': ['Lisbon', 'Oslo', 'Kyoto', 'Lima'], 'homeBg': '#f4f7fc', 'homeInk': '#0c2a5b',
    },
    build: (c) {
      final ab = _codes(c.a);
      return StageBox(children: [
        _at(0, 280, 390, 110,
            Part('ah-arc',
                child: SvgPaint(
                    viewBox: const Rect.fromLTWH(0, 280, 390, 110),
                    width: 390,
                    height: 110,
                    shapes: [SvgShape.fromPath(_arcPath, stroke: c.ink, opacity: .7, width: 2.4, dash: const [0, 8])]))),
        _at(_p0.$1 - 6, _p0.$2 - 6, 12, 12, Part('ah-dot', child: _circle(c.ink))),
        Positioned(left: _p0.$1 - 40, width: 80, top: _p0.$2 + 32, child: Part('ah-a', child: Line(ab[0], _code(c.ink)))),
        _at(_p2.$1 - 22, _p2.$2 - 22, 44, 44, Part('ah-logo', child: c.mark(size: 44, color: c.accent))),
        Positioned(left: _p2.$1 - 40, width: 80, top: _p2.$2 + 32, child: Part('ah-b', child: Line(ab.length > 1 ? ab[1] : '', _code(c.ink)))),
        _at(0, 0, 26, 26, Part('ah-plane', child: _plane(26, c.accent))),
        _nameCol(c, 'ah', 452, 48),
      ]);
    },
    intro: (c) {
      const n = 28;
      final pf = <Kf>[], cf = <Kf>[];
      for (var i = 0; i <= n; i++) {
        final f = i / n, t = _sine(f), ang = _quadAngle(_p0, _p1, _p2, t);
        final (x, y) = _quad(_p0, _p1, _p2, t);
        final o = f < .08 ? f / .08 : f > .84 ? math.max(0, (1 - f) / .16) : 1;
        pf.add(Kf(off: f, ease: Ease.linear, o: toFixed(o.toDouble(), 3), t: Tf(x: toFixed(x - 13), y: toFixed(y - 13), rot: toFixed(ang))));
        // The arc is revealed up to just behind the plane.
        cf.add(Kf(off: f, ease: Ease.linear, clip: i == n ? ClipInset.full : ClipInset(const Len(0), Len(toFixed(390 - x + 8)), const Len(0), const Len(0))));
      }
      return [
        _fadeIn('ah-dot', 0, 260),
        _fadeUp('ah-a', 40, 300, 6),
        Tk('ah-plane', pf, dur: 700, ease: Ease.linear, delay: 100),
        Tk('ah-arc', cf, dur: 700, ease: Ease.linear, delay: 100),
        Tk('ah-logo', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 660),
        _fadeUp('ah-b', 700, 280, 6),
        _fadeUp('ah-word', 520, 380, 10),
        _fadeUp('ah-tag', 640, 320, 6),
      ];
    },
  ),

  // 2 — Contrail --------------------------------------------------------------
  SplashDef(
    id: 'trv-contrail',
    cat: 'travel',
    sub: 'flights',
    name: 'Contrail',
    line: 'A small plane crosses under the name; its soft double contrail condenses into the wordmark’s underline.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Altura', 'tagline': 'Find the lighter fare', 'mark': 'globe', 'bg': '#1f5fc4', 'ink': '#ffffff', 'accent': '#ffe08a', 'route': ['MAD', 'CPH'], 'sale': 'MAD → CPH', //
      'categories': ['Madrid', 'Copenhagen', 'Porto', 'Seoul'], 'homeBg': '#f3f7fd', 'homeInk': '#11346f',
    },
    build: (c) {
      // The CSS `translate` property (`Kf(tr:)`) composes outside the
      // scaleX transform (origin 0 50 %); blur and colour are the element's
      // own (inside the transform).
      Widget strand(String n, double top) => _at(
          105,
          top,
          180,
          2,
          Part.builder(n,
              origin: Alignment.centerLeft,
              builder: (_, v) => DecoratedBox(decoration: BoxDecoration(color: v.color ?? c.ink, borderRadius: BorderRadius.circular(2)))));
      return StageBox(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 362,
          height: 58,
          child: ClipRect(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Part('ct-word', child: Padding(padding: const EdgeInsets.only(bottom: 2), child: Line(c.a.brand, SplashFonts.word(c.ink, size: 54)))),
            ),
          ),
        ),
        strand('ct-s1', 429),
        strand('ct-s2', 435),
        _at(72, 417, 30, 30, Part('ct-plane', child: _plane(30, c.ink))),
        Positioned(left: 0, right: 0, top: 454, child: Part('ct-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
      ]);
    },
    intro: (c) {
      // Plane travel 0 → 240 px (eased); the trail starts at its tail (x 105)
      // and follows it, full width (180 px) before the plane fades.
      const n = 30, dur = 780, delay = 40;
      final pf = <Kf>[], tf = <Kf>[];
      for (var i = 0; i <= n; i++) {
        final f = i / n, d = 240 * _sine(f), o = f < .1 ? f / .1 : f > .8 ? math.max(0.0, (1 - f) / .2) : 1.0;
        pf.add(Kf(off: f, ease: Ease.linear, o: toFixed(o, 3), t: Tf(x: toFixed(d))));
        tf.add(Kf(off: f, ease: Ease.linear, t: Tf(sx: toFixed(math.max(0.0, math.min(1.0, (d - 30.2) / 180)), 4))));
      }
      List<Tk> soft(String el, double dy) => [
            Tk(el, tf, dur: dur, ease: Ease.linear, delay: delay),
            // Soft vapour first, then the two strands condense into one crisp line.
            Tk(
                el,
                [
                  Kf(o: 0, blur: 1.5, color: c.ink, tr: const Tf(), off: 0, ease: Ease.out),
                  Kf(o: .55, blur: 1.5, color: c.ink, tr: const Tf(), off: .1),
                  Kf(o: .55, blur: 1.5, color: c.ink, tr: const Tf(), off: .5, ease: Ease.out),
                  Kf(o: 1, blur: 0, color: c.accent, tr: Tf(y: dy), off: 1),
                ],
                dur: 940,
                ease: Ease.linear,
                delay: 40),
          ];
      return [
        Tk('ct-plane', pf, dur: dur, ease: Ease.linear, delay: delay),
        ...soft('ct-s1', 3),
        ...soft('ct-s2', -3),
        Tk('ct-word', const [Kf(t: Tf(yp: 1.05)), Kf(t: Tf())], dur: 440, ease: Ease.drawer, delay: 480),
        _fadeUp('ct-tag', 660, 300, 6),
      ];
    },
  ),

  // 3 — Boarding pass ---------------------------------------------------------
  SplashDef(
    id: 'trv-boarding-pass',
    cat: 'travel',
    sub: 'flights',
    name: 'Boarding pass',
    line: 'A boarding pass slides up, its stub tears cleanly at the perforation, and the name appears on the stub beside the logo.',
    uses: const ['brand', 'tagline', 'mark', 'route', 'categories[2]', 'colours'],
    args: const {
      'brand': 'Boardly', 'tagline': 'Every trip, one tap away', 'mark': 'pin', 'bg': '#1a2747', 'ink': '#ffffff', 'accent': '#e4572e', 'route': ['LIS', 'OSL'], 'sale': 'LIS → OSL', //
      'categories': ['Lisbon', 'Oslo', 'Rome', 'Seoul'], 'homeBg': '#f5f6fa', 'homeInk': '#1a2747', 'card': '#fbf8f2', 'cardInk': '#1a2747',
    },
    build: (c) {
      final ab = _codes(c.a), card = c.a.color('card')!, ci = c.a.color('cardInk')!;
      Widget notch(double? l, double? r, double? t, double? b) => Positioned(left: l, right: r, top: t, bottom: b, width: 22, height: 22, child: _circle(c.bg));
      final lab = SplashFonts.sans(size: 12, weight: FontWeight.w500, color: cmix(ci, .62, card), height: 1, ls: .12);
      final city = SplashFonts.sans(size: 13, weight: FontWeight.w500, color: cmix(ci, .7, card), height: 1.2);
      final big = SplashFonts.grotesk(size: 40, weight: FontWeight.w700, color: ci, height: 1, ls: .02).copyWith(fontFeatures: _tnum);
      final dots = cmix(ci, .35, card);
      final main = SizedBox(
        height: 186,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20), bottom: Radius.circular(6)),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: ColoredBox(color: card)),
            Positioned(
              left: 22,
              right: 22,
              top: 22,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                _spaceBetween(12, [Line('From', lab, upper: true), Line('To', lab, upper: true)]),
                const SizedBox(height: 12),
                _spaceBetween(40, [
                  Line(ab[0], big),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(width: 16, height: 2, child: DottedBorder(color: dots, width: 2, right: false, bottom: false, left: false)),
                    const SizedBox(width: 6),
                    _plane(22, c.accent),
                    const SizedBox(width: 6),
                    SizedBox(width: 16, height: 2, child: DottedBorder(color: dots, width: 2, right: false, bottom: false, left: false)),
                  ]),
                  Line(ab.length > 1 ? ab[1] : '', big),
                ]),
                const SizedBox(height: 10),
                _spaceBetween(15.6, [Line(c.a.categories[0], city), Line(c.a.categories[1], city)]),
              ]),
            ),
            notch(-11, null, null, -11),
            notch(null, -11, null, -11),
          ]),
        ),
      );
      final stub = SizedBox(
        height: 104,
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(20)),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: ColoredBox(color: card)),
            Positioned(left: 18, right: 18, top: 0, height: 2, child: DashedBorder(color: cmix(ci, .28, card), width: 2, right: false, bottom: false, left: false)),
            notch(-11, null, -11, null),
            notch(null, -11, -11, null),
            Positioned.fill(
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                c.mark(size: 36, color: c.accent),
                const SizedBox(width: 12),
                Part('bp-word', child: Line(c.a.brand, SplashFonts.word(ci, size: 38))),
              ]),
            ),
          ]),
        ),
      );
      return StageBox(children: [
        _at(63, 232, 264, 290, Part('bp', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [main, Part('bp-stub', origin: Alignment.topRight, child: stub)]))),
        Positioned(left: 0, right: 0, top: 560, child: Part('bp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted)))),
      ]);
    },
    intro: (c) => [
      Tk('bp', const [Kf(o: 0, t: Tf(y: 56)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.out),
      // The stub tears from the left edge and hangs 16 px below, level.
      Tk(
          'bp-stub',
          const [
            Kf(t: Tf(), off: 0, ease: Ease.out),
            Kf(t: Tf(x: 2, y: 7, rot: -2.4), off: .4, ease: Ease.inOut),
            Kf(t: Tf(y: 16), off: 1),
          ],
          dur: 440,
          ease: Ease.linear,
          delay: 460),
      Tk('bp-word', const [Kf(o: 0, t: Tf(x: -6)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 620),
      _fadeUp('bp-tag', 700, 280, 6),
    ],
  ),

  // 4 — Departure board -------------------------------------------------------
  SplashDef(
    id: 'trv-departure-board',
    cat: 'travel',
    sub: 'flights',
    name: 'Departure board',
    line: 'An airport departure board: under its header row the split-flap tiles flip, top half then bottom half, through two letters each to the name.',
    uses: const ['brand', 'tagline', 'sale (time)', 'colours'],
    args: const {
      'brand': 'Tarmac', 'tagline': 'Every departure, one search', 'mark': 'globe', 'bg': '#0d1015', 'ink': '#f4f1e8', 'accent': '#ffc23d', 'route': ['AMS', 'LIS'], 'sale': '06:40', //
      'categories': ['Amsterdam', 'Lisbon', 'Athens', 'Tunis'], 'homeBg': '#f6f6f3', 'homeInk': '#0d1015',
    },
    build: (c) {
      final word = _boardWord(c.a);
      Widget tile(int i) {
        final ch = word[i], seq = _flapSeq(ch, i);
        return SizedBox(
          width: 48,
          height: 66,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: _flapBot, borderRadius: BorderRadius.circular(7)))),
            Positioned.fill(child: Center(child: Text(ch, textAlign: TextAlign.center, style: _flapStyle().copyWith(fontFeatures: const []))) ),
            // DOM order: tops k = 2, 1, 0 (0 on top), the blank bottom, flaps 1, 2, 3 (3 on top).
            for (final k in const [2, 1, 0]) _at(0, 0, 48, 33, Part('db-t$i-$k', origin: Alignment.bottomCenter, child: _flapHalf(seq[k], top: true))),
            _at(0, 33, 48, 33, _flapHalf(' ', top: false)),
            for (final k in const [1, 2, 3]) _at(0, 33, 48, 33, Part('db-f$i-$k', origin: Alignment.topCenter, child: _flapHalf(seq[k], top: false))),
            _at(0, 32.5, 48, 1, const ColoredBox(color: Color.fromRGBO(0, 0, 0, .55))),
          ]),
        );
      }

      final head = SplashFonts.grotesk(size: 12, weight: FontWeight.w600, color: c.accent, height: 1, ls: .18);
      final time = SplashFonts.grotesk(size: 12, weight: FontWeight.w600, color: const Color(0xFFC9C6BD), height: 1, ls: .06).copyWith(fontFeatures: _tnum);
      final rowW = word.length * 48.0 + math.max(0, word.length - 1) * 4;
      return StageBox(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 300,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // A seven-letter name is wider than the screen: the board scales down to fit (16px margins).
            Transform.scale(
              scale: math.min(1.0, 358 / (rowW + 32)),
              alignment: Alignment.topCenter,
              child: OverflowBox(
              maxWidth: double.infinity,
              fit: OverflowBoxFit.deferToChild,
              child: Part(
              'db-board',
              child: Stack(children: [
                Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: const Color(0xFF161A21), borderRadius: BorderRadius.circular(18)))),
                const Positioned.fill(child: InsetShadow(color: Color.fromRGBO(255, 255, 255, .05), spread: 1, radius: 18)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Part(
                      'db-head',
                      child: SizedBox(
                        width: rowW,
                        child: _spaceBetween(12, [Line('DEPARTURES', head), Line(c.a.sale ?? '', time)]),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      for (var i = 0; i < word.length; i++) ...[if (i > 0) const SizedBox(width: 4), tile(i)],
                    ]),
                  ]),
                ),
              ]),
            ))),
            const SizedBox(height: 14),
            Part('db-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) {
      final out = <Tk>[
        Tk('db-board', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out),
        _fadeIn('db-head', 80, 260),
      ];
      final word = _boardWord(c.a);
      for (var i = 0; i < word.length; i++) {
        // Each flap's first keyframe (edge-on) holds until its turn.
        for (var k = 0; k < 3; k++) {
          final t = 140 + i * 55 + k * 130;
          out.add(Tk('db-t$i-$k', const [Kf(t: Tf(persp: 260)), Kf(t: Tf(persp: 260, rotX: -90))], dur: 80, ease: Ease.cb(.5, 0, .75, .4), delay: t));
          out.add(Tk('db-f$i-${k + 1}', const [Kf(t: Tf(persp: 260, rotX: 90)), Kf(t: Tf(persp: 260))], dur: 110, ease: Ease.out, delay: t + 80));
        }
      }
      out.add(_fadeUp('db-tag', 740, 240, 6));
      return out;
    },
  ),

  // 5 — Window shade ----------------------------------------------------------
  SplashDef(
    id: 'trv-window-shade',
    cat: 'travel',
    sub: 'flights',
    name: 'Window shade',
    line: 'An oval cabin window: its shade lifts to a soft dawn sky with the logo floating in it; the name sits below on the cabin wall.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Porthole', 'tagline': 'Every trip starts at the window', 'mark': 'globe', 'bg': '#e8e3d9', 'ink': '#1e2533', 'accent': '#3a7bd5', 'route': ['DUB', 'ATH'], 'sale': 'DUB → ATH', //
      'categories': ['Dublin', 'Athens', 'Kyoto', 'Quito'], 'homeBg': '#f6f4ef', 'homeInk': '#1e2533',
    },
    build: (c) {
      Widget cloud(int i, double l, double t, double w, double h, double r, double a) => _at(
          l,
          t,
          w,
          h,
          Part('ws-cloud$i',
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3, tileMode: TileMode.decal),
                child: DecoratedBox(decoration: BoxDecoration(color: Color.fromRGBO(255, 255, 255, a), borderRadius: BorderRadius.circular(r))),
              )));
      final sky = ClipRRect(
        borderRadius: BorderRadius.circular(66),
        child: Stack(clipBehavior: Clip.none, children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF2C66C4), Color(0xFF5F9BE3), Color(0xFFA9C9EE), Color(0xFFF2CDA6)],
                  stops: [0, .48, .74, 1],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: InsetShadow(color: Color.fromRGBO(30, 37, 51, .12), spread: 5, radius: 66)),
          cloud(0, 18, 142, 84, 16, 12, .55),
          cloud(1, 66, 168, 70, 12, 10, .45),
          _at(47, 78, 60, 60, Part('ws-logo', child: c.mark(size: 60, color: _white))),
          Positioned.fill(
            child: Part(
              'ws-shade',
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                child: Stack(children: [
                  const Positioned.fill(child: CssBackground([CssLinearLayer(180, [Color(0xFFF7F5F0), Color(0xFFF7F5F0), Color(0xFFECE8E0), Color(0xFFECE8E0)], [0, 13, 13, 14], period: 14)])),
                  _at(57, 222 - 10 - 7, 40, 7, DecoratedBox(decoration: BoxDecoration(color: const Color(0xFFCFC8BB), borderRadius: BorderRadius.circular(4)))),
                ]),
              ),
            ),
          ),
        ]),
      );
      final win = SizedBox(
        width: 196,
        height: 266,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F1EA),
                borderRadius: BorderRadius.circular(84),
                boxShadow: [cssShadow(0, 1, 0, const Color.fromRGBO(255, 255, 255, .6))],
              ),
            ),
          ),
          const Positioned.fill(child: InsetShadow(color: Color.fromRGBO(30, 37, 51, .08), spread: 1, radius: 84)),
          _at(21, 22, 154, 222, sky),
        ]),
      );
      return StageBox(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 206,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('ws-win', child: win),
            const SizedBox(height: 34),
            Part('ws-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
            const SizedBox(height: 14),
            Part('ws-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      Tk('ws-win', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
      // The shade lifts, leaving a lip at the top like a real cabin shade.
      Tk('ws-shade', const [Kf(t: Tf()), Kf(t: Tf(yp: -.88))], dur: 640, ease: Ease.inOut, delay: 260),
      for (var i = 0; i < 2; i++) Tk('ws-cloud$i', [Kf(o: 0, t: Tf(x: 8.0 + i * 4)), const Kf(o: 1, t: Tf())], dur: 600, ease: Ease.out, delay: 400),
      Tk('ws-logo', const [Kf(o: 0, t: Tf(s: 1.05)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 460),
      _fadeUp('ws-word', 560, 360, 10),
      _fadeUp('ws-tag', 680, 300, 6),
    ],
  ),

  // 6 — Runway lights ---------------------------------------------------------
  SplashDef(
    id: 'trv-runway-lights',
    cat: 'travel',
    sub: 'flights',
    name: 'Runway lights',
    line: 'Two rows of runway edge lights come on pair by pair, near to far, leading the eye to the logo at the end of the runway.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Redeye', 'tagline': 'Late flights, easy fares', 'mark': 'globe', 'bg': '#0b1326', 'ink': '#ffffff', 'accent': '#ffcf6e', 'route': ['BER', 'LIS'], 'sale': 'BER → LIS', //
      'categories': ['Berlin', 'Lisbon', 'Hanoi', 'Cusco'], 'homeBg': '#f4f6fb', 'homeInk': '#0b1326',
    },
    build: (c) {
      final glow = c.accent.withValues(alpha: c.accent.a * .7);
      final dash = c.ink.withValues(alpha: c.ink.a * .45);
      return StageBox(children: [
        _at(163, 316, 64, 64, Part('rl-logo', child: c.mark(size: 64))),
        for (var i = 0; i < _rw.length - 1; i++)
          () {
            final p = _rw[i], q = _rw[i + 1];
            final y0 = p.y - (p.y - q.y) * .25, y1 = p.y - (p.y - q.y) * .7, w = 3.2 / p.z;
            return _at(toFixed(195 - w / 2), toFixed(y1), toFixed(w), toFixed(y0 - y1),
                Part('rl-d$i', child: DecoratedBox(decoration: BoxDecoration(color: dash, borderRadius: BorderRadius.circular(2)))));
          }(),
        for (var i = 0; i < _rw.length; i++)
          for (final s in const [-1, 1])
            _at(toFixed(195 + s * _rw[i].dx - _rw[i].r / 2), toFixed(_rw[i].y - _rw[i].r / 2), toFixed(_rw[i].r), toFixed(_rw[i].r),
                Part('rl-l$i$s', child: _circle(c.accent, shadow: [cssShadow(0, 0, toFixed(_rw[i].r * 1.6), glow)]))),
        _nameCol(c, 'rl', 568, 48),
      ]);
    },
    intro: (c) {
      double step(int i) => 60.0 + i * 80;
      return [
        for (var i = 0; i < _rw.length; i++)
          for (final s in const [-1, 1]) Tk('rl-l$i$s', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: step(i)),
        for (var i = 0; i < _rw.length - 1; i++) _fadeIn('rl-d$i', step(i) + 40, 220),
        Tk('rl-logo', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 600),
        _fadeUp('rl-word', 620, 340, 10),
        _fadeUp('rl-tag', 700, 280, 6),
      ];
    },
  ),

  // 7 — Radar sweep -----------------------------------------------------------
  SplashDef(
    id: 'trv-radar-sweep',
    cat: 'travel',
    sub: 'flights',
    name: 'Radar sweep',
    line: 'A radar arm sweeps once around its rings; each blip lights as the arm passes, then the blips drift in and resolve into the pin mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Radial', 'tagline': 'Track fares on every route', 'mark': 'pin', 'bg': '#05211c', 'ink': '#e8fff5', 'accent': '#38e3a6', 'route': ['OPO', 'NCE'], 'sale': 'OPO → NCE', //
      'categories': ['Porto', 'Nice', 'Riga', 'Cairo'], 'homeBg': '#f2faf7', 'homeInk': '#05211c',
    },
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 220);
      const rings = [108.0, 74.0, 40.0];
      final ringC = c.ink.withValues(alpha: c.ink.a * .24), crossC = c.ink.withValues(alpha: c.ink.a * .14);
      final box = SizedBox(
        width: 220,
        height: 220,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++)
            Positioned.fill(
              child: Part.builder('rs-ring$i',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(110, 110, rings[i], stroke: ringC, width: 1.5, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
            ),
          Positioned.fill(
            child: Part('rs-cross',
                child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M110 6V214M6 110H214', stroke: crossC, width: 1, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          _at(
            2,
            2,
            216,
            216,
            Part(
              'rs-arm',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(
                        colors: [c.accent.withValues(alpha: 0), c.accent.withValues(alpha: 0), c.accent.withValues(alpha: c.accent.a * .38)],
                        stops: const [0, 290 / 360, 1],
                        transform: const GradientRotation(-math.pi / 2),
                      ),
                    ),
                  ),
                ),
                _at(107, 0, 2, 108, DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(1)))),
              ]),
            ),
          ),
          for (var i = 0; i < _blips.length; i++)
            () {
              final (l, t) = _blipBox(i);
              return _at(l, t, 10, 10, Part('rs-bo$i', child: Part('rs-b$i', child: _circle(c.accent, shadow: [cssShadow(0, 0, 12, c.accent)]))));
            }(),
          _at(78, 76, 64, 64, Part.builder('rs-mark', builder: (_, v) => c.mark(size: 64, color: c.accent, draw: v.draw))),
        ]),
      );
      return StageBox(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 220,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            box,
            const SizedBox(height: 36),
            Part('rs-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
            const SizedBox(height: 14),
            Part('rs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) {
      const sweep = 640, d0 = 70, n = 24;
      final arm = [for (var i = 0; i <= n; i++) Kf(off: i / n, ease: Ease.linear, t: Tf(rot: toFixed(360 * _sine(i / n), 2)))];
      final out = <Tk>[
        for (var i = 0; i < 3; i++) Moves.draw('rs-ring$i', i * 60, 520, Ease.out),
        _fadeIn('rs-cross', 60, 400),
        Tk('rs-arm', arm, dur: sweep, ease: Ease.linear, delay: d0),
        Tk('rs-arm', const [Kf(o: 0, off: 0), Kf(o: 1, off: .1), Kf(o: 1, off: .8), Kf(o: 0, off: 1)], dur: sweep + 200, ease: Ease.linear, delay: d0),
      ];
      for (var i = 0; i < _blips.length; i++) {
        final a = _blips[i].$1, t = d0 + sweep * _unsine(a / 360);
        final (l, tp) = _blipBox(i);
        final x = l + 5 - 110, y = tp + 5 - 110;
        out.add(Tk('rs-b$i', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 160, ease: Ease.out, delay: jsRound(t)));
        out.add(Tk('rs-bo$i', [const Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: toFixed(-x * .8), y: toFixed(-y * .8), s: .6))], dur: 300, ease: Ease.inOut, delay: 660));
      }
      // `.rs-mark path, .rs-mark circle`: every stroke on the same timing.
      out.add(Moves.draw('rs-mark', 700, 280, Ease.out));
      out.addAll([_fadeUp('rs-word', 620, 340, 10), _fadeUp('rs-tag', 700, 280, 6)]);
      return out;
    },
  ),

  // 8 — Fare heat -------------------------------------------------------------
  SplashDef(
    id: 'trv-fare-heat',
    cat: 'travel',
    sub: 'flights',
    name: 'Fare heat',
    line: 'A small month grid fills, diagonal by diagonal, with heat-coloured dots (no numbers), then gathers into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'heat', 'colours'],
    args: const {
      'brand': 'Datewise', 'tagline': 'Find the calmest day to fly', 'mark': 'spark', 'bg': '#fff5ea', 'ink': '#2b170b', 'accent': '#e2552a', 'heat': ['#ffe1bd', '#ffbd7f', '#f58a4a', '#d9452b'], //
      'route': ['VIE', 'FAO'], 'sale': 'VIE → FAO', 'categories': ['Vienna', 'Faro', 'Oaxaca', 'Hobart'], 'homeBg': '#fffaf4', 'homeInk': '#2b170b',
    },
    build: (c) {
      final raw = c.a['heat'];
      final heat = (raw is List && raw.length >= 4 ? raw.cast<String>() : const ['#ffe1bd', '#ffbd7f', '#f58a4a', '#d9452b']).map((h) => SplashArgs.parseHex(h)!).toList();
      final day = SplashFonts.grotesk(size: 12, weight: FontWeight.w600, color: c.muted, height: 1);
      return StageBox(children: [
        Positioned(
          left: 74,
          top: 250,
          width: 242,
          child: Part(
            'fh-days',
            child: Row(children: [
              for (var k = 0; k < 7; k++) ...[if (k > 0) const SizedBox(width: 10), SizedBox(width: 26, child: Line('MTWTFSS'[k], day))],
            ]),
          ),
        ),
        for (var r = 0; r < 5; r++)
          for (var k = 0; k < 7; k++) _at(74.0 + k * 36, 276.0 + r * 36, 26, 26, Part('fh-c$r-$k', child: Part('fh-d$r-$k', child: _circle(heat[_heatLevel(r, k)])))),
        _at(157, 320, 76, 76, Part('fh-logo', child: c.mark(size: 76, color: c.accent))),
        _nameCol(c, 'fh', 420, 46),
      ]);
    },
    intro: (c) {
      // Days header: in, then out with the grid (one animation, two steps).
      final out = <Tk>[
        Tk('fh-days', const [Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .32), Kf(o: 1, off: .7, ease: Ease.exit), Kf(o: 0, off: 1)], dur: 680, ease: Ease.linear),
      ];
      for (var r = 0; r < 5; r++) {
        for (var k = 0; k < 7; k++) {
          final dx = (195 - (74 + k * 36 + 13)) * .7, dy = (358 - (276 + r * 36 + 13)) * .7;
          out.add(Tk('fh-d$r-$k', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 220, ease: Ease.out, delay: 30 + (r + k) * 34));
          out.add(Tk('fh-c$r-$k', [const Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(x: toFixed(dx), y: toFixed(dy), s: .5))],
              dur: 300, ease: Ease.inOut, delay: 500 - jsRound(math.sqrt(dx * dx + dy * dy) / 3)));
        }
      }
      out.addAll([
        Tk('fh-logo', const [Kf(o: 0, t: Tf(s: .86)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 600),
        _fadeUp('fh-word', 680, 300, 10),
        _fadeUp('fh-tag', 740, 240, 6),
      ]);
      return out;
    },
  ),

  // 9 — Bag tag ---------------------------------------------------------------
  SplashDef(
    id: 'trv-bag-tag',
    cat: 'travel',
    sub: 'flights',
    name: 'Bag tag',
    line: 'A luggage tag printed with the destination code hangs from its loop, swings gently and settles; the name sits below.',
    uses: const ['brand', 'tagline', 'mark', 'route[1]', 'categories[1]', 'colours'],
    args: const {
      'brand': 'Luggo', 'tagline': 'Pack light, fly easy', 'mark': 'globe', 'bg': '#17402f', 'ink': '#ffffff', 'accent': '#ffb547', 'route': ['LIS', 'OSL'], 'sale': 'LIS → OSL', //
      'categories': ['Lisbon', 'Oslo', 'Split', 'Hoi An'], 'homeBg': '#f3f8f5', 'homeInk': '#17402f', 'tagInk': '#2a1b06',
    },
    build: (c) {
      final ab = _codes(c.a), ti = c.a.color('tagInk')!, loop = cmix(c.ink, .7, c.bg);
      const bars = [3, 1, 2, 1, 3, 2, 1, 1, 3, 1, 2, 3, 1, 2, 1, 3, 1, 2];
      const gaps = [2, 3, 2];
      final tag = SizedBox(
        width: 150,
        height: 226,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 150, 226), shapes: [
              SvgShape.path('M30 0H120L150 30V210a16 16 0 0 1-16 16H16A16 16 0 0 1 0 210V30Z', fill: c.accent),
              SvgShape.circle(75, 18, 7, fill: c.bg),
              SvgShape.circle(75, 18, 7, stroke: ti.withValues(alpha: ti.a * .25), width: 3, cap: StrokeCap.butt, join: StrokeJoin.miter),
            ]),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 44,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              c.mark(size: 28, color: ti),
              const SizedBox(height: 8 + 6),
              Line(ab.length > 1 ? ab[1] : '', SplashFonts.grotesk(size: 56, weight: FontWeight.w700, color: ti, height: 1, ls: .02).copyWith(fontFeatures: _tnum)),
              const SizedBox(height: 8),
              Line(c.a.categories[1], SplashFonts.sans(size: 13, weight: FontWeight.w500, color: ti, height: 1, ls: .06)),
              const SizedBox(height: 8 + 14),
              Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 0; i < bars.length; i++)
                  Padding(padding: EdgeInsets.only(right: gaps[i % 3].toDouble()), child: SizedBox(width: bars[i].toDouble(), height: 30, child: ColoredBox(color: ti))),
              ]),
            ]),
          ),
        ]),
      );
      return StageBox(children: [
        _at(186, 186, 18, 18, Part('bt-hook', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: loop, width: 3))))),
        _at(
          115,
          195,
          160,
          290,
          // The CSS `translate` property (`Kf(tr:)`) composes outside the
          // swing's rotate (transform-origin 80px 0).
          Part(
            'bt-swing',
            origin: Alignment.topCenter,
            child: Stack(clipBehavior: Clip.none, children: [
              _at(0, 0, 160, 60,
                  SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 160, 60), shapes: [SvgShape.path('M80 0C68 18 70 46 80 66M80 0c12 18 10 46 0 66', stroke: loop, width: 2.5)])),
              _at(5, 56, 150, 226, tag),
            ]),
          ),
        ),
        _nameCol(c, 'bt', 508, 48),
      ]);
    },
    intro: (c) {
      // Damped pendulum: θ(t) = A·e^(−ζt)·cos(ωt), 9° → 0 over 780 ms.
      const n = 26;
      final th = Moves.pendulum(9, .78, k: 4.6, w: 11, n: n);
      return [
        _fadeIn('bt-hook', 0, 220),
        Tk('bt-swing', const [Kf(o: 0, tr: Tf(y: -10)), Kf(o: 1, tr: Tf())], dur: 300, ease: Ease.out, delay: 40),
        Tk('bt-swing', [for (var i = 0; i <= n; i++) Kf(off: i / n, ease: Ease.linear, t: Tf(rot: th[i]))], dur: 780, ease: Ease.linear, delay: 40),
        _fadeUp('bt-word', 560, 360, 10),
        _fadeUp('bt-tag', 680, 300, 6),
      ];
    },
  ),

  // 10 — Passport stamp (trip planning) --------------------------------------
  SplashDef(
    id: 'trv-passport-stamp',
    cat: 'travel',
    sub: 'tripplan',
    name: 'Passport stamp',
    line: 'On a faint passport page an ink stamp lands with a small squash; its ink spreads once, carrying the name and the trip date.',
    uses: const ['brand', 'tagline', 'mark', 'sale (date)', 'colours'],
    args: const {
      'brand': 'Inkway', 'tagline': 'Plan the whole trip', 'mark': 'pin', 'bg': '#f3ebda', 'ink': '#23314a', 'accent': '#b5392a', 'sale': '14 MAY 2027', //
      'categories': ['Day 1', 'Day 2', 'Day 3', 'Day 4'], 'route': ['OSL', 'KIX'], 'homeBg': '#fbf8f1', 'homeInk': '#23314a',
    },
    build: (c) {
      final ink = c.accent, wave = c.ink.withValues(alpha: c.ink.a * .07);
      Widget ring(double r, double w) => DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(r), border: Border.all(color: ink, width: w)));
      final stamp = Stack(children: [
        Positioned.fill(child: ring(20, 3)),
        // `inset: 6px` inside the 3 px border (the padding box).
        Positioned.fill(left: 9, top: 9, right: 9, bottom: 9, child: ring(14, 1.5)),
        Positioned.fill(
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                c.mark(size: 20, color: ink),
                const SizedBox(width: 8),
                Line(c.a.sale ?? '', SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: ink, height: 1, ls: .16).copyWith(fontFeatures: _tnum)),
              ]),
              const SizedBox(height: 10),
              Line(c.a.brand, SplashFonts.word(ink, size: 46, weight: FontWeight.w700)),
            ]),
          ),
        ),
      ]);
      return StageBox(children: [
        _at(
            0,
            0,
            390,
            844,
            Part('ps-page',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 390, 844), shapes: [
                  for (var i = 0; i < 9; i++)
                    SvgShape.path('M-20 ${150 + i * 64}c60-22 120 22 180 0s120-22 180 0 120 22 180 0', stroke: wave, width: 1.2, cap: StrokeCap.butt, join: StrokeJoin.miter),
                ]))),
        Positioned(
          left: 0,
          right: 0,
          top: 300,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Transform.rotate(
              angle: -4 * math.pi / 180,
              child: SizedBox(
                width: 272,
                height: 156,
                child: Stack(children: [
                  Positioned.fill(child: Part('ps-spread', child: ring(20, 3))),
                  Positioned.fill(child: Part('ps-stamp', child: stamp)),
                ]),
              ),
            ),
            const SizedBox(height: 24),
            Part('ps-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ),
      ]);
    },
    intro: (c) => [
      _fadeIn('ps-page', 0, 320),
      // Comes down from 5 % larger, squashes a touch on contact, settles.
      Tk(
          'ps-stamp',
          const [
            Kf(o: 0, t: Tf(y: -8, s: 1.05), blur: 2, off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(sx: 1.025, sy: .965), blur: 0, off: .45, ease: Ease.out),
            Kf(o: 1, t: Tf(), blur: 0, off: 1),
          ],
          dur: 440,
          ease: Ease.linear,
          delay: 120),
      // Ink spread: one soft halo at the moment of contact.
      Tk(
          'ps-spread',
          const [
            Kf(o: 0, t: Tf(), blur: 0, off: 0),
            Kf(o: 0, t: Tf(), blur: 0, off: .429),
            Kf(o: .45, t: Tf(), blur: 0, off: .43, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 1.04), blur: 4, off: 1),
          ],
          dur: 740,
          ease: Ease.linear),
      _fadeUp('ps-tag', 620, 320, 6),
    ],
  ),
];
