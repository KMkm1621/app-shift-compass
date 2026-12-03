// Entertainment splashes C (variants/ent-c.js) — anime, cinema & tickets,
// kids TV. Frame 0 is background only, intro ≤ 1000 ms, one idea each, the
// name lands last and holds still. Cinema is theatrical warmth (velvet,
// bulbs, tickets); kids TV is soft springs and rounded shapes. Nothing
// blinks: the bulb chase runs once and stays on. All art is drawn in the
// args colours.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the ent-c.js helpers) ---------------------------------------

/// ent-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// ent-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// ent-c.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// ent-c.js `soft`: a gentle in-out for arcs and folds.
const Curve _soft = Cubic(.45, 0, .25, 1);

/// `nameIn(c, pre, d)`: the name blurs in, the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// The name style for `col`'s font: '' = Fraunces, 'sans', 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size, [Color? color]) => switch (font) {
      'sans' => SplashFonts.wordSans(color ?? c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(color ?? c.ink, size: size),
      _ => SplashFonts.word(color ?? c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name [gap] below,
/// the tagline 12 below — centred on screen.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// A filled circle [d] across.
Widget _dot(double d, Color color, {List<BoxShadow>? shadow}) => SizedBox(
      width: d,
      height: d,
      child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow)),
    );

/// The popcorn kernel (`viewBox 0 0 18 16`): three overlapping puffs, [k] × 18 × 16.
Widget _kernel(Color ink, [double k = 1]) => SvgPaint(
      viewBox: const Rect.fromLTWH(0, 0, 18, 16),
      width: 18 * k,
      height: 16 * k,
      shapes: [SvgShape.circle(6, 9, 5.5, fill: ink), SvgShape.circle(12, 9, 5.5, fill: ink), SvgShape.circle(9, 5, 5, fill: ink)],
    );

/// The projector beam (`<polygon points="350,56 100,276 100,400 300,400">`
/// in a 400 × 400 viewBox) filled with a userSpaceOnUse gradient from
/// (350, 60) to (200, 340), accent at .75 → .12 opacity.
Widget _beam(Color accent) {
  final path = Path()
    ..moveTo(350, 56)
    ..lineTo(100, 276)
    ..lineTo(100, 400)
    ..lineTo(300, 400)
    ..close();
  final a = accent.a;
  return SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 400, 400), shapes: [
    SvgShape.fromPath(path,
        gradient: SvgGradient([accent.withValues(alpha: a * .75), accent.withValues(alpha: a * .12)], x1: 350, y1: 60, x2: 200, y2: 340, userSpace: true)),
  ]);
}

/// The soap bubble's fill, a 132 circle: `radial-gradient(circle at 34% 30%,
/// rgba(255,255,255,.95) 0 9%, transparent 10%), radial-gradient(circle at
/// 50% 50%, transparent 55%, tint)` on the 127 padding box (inside the 2.5
/// border), default size circle farthest-corner, painted out to the border
/// edge (the image there continues; the border is drawn over it).
class _BubblePainter extends CustomPainter {
  _BubblePainter(this.tint);
  final Color tint;
  @override
  void paint(Canvas canvas, Size size) {
    const pad = Size(127, 127);
    final hi = cssCircleFarthestSize(pad, const Offset(.34, .30)), ring = cssCircleFarthestSize(pad, const Offset(.5, .5));
    const white = Color.fromRGBO(255, 255, 255, .95);
    canvas.save();
    canvas.clipPath(Path()..addOval(Offset.zero & size));
    canvas.translate(2.5, 2.5);
    final box = Rect.fromLTWH(-2.5, -2.5, size.width, size.height);
    // Bottom layer first (CSS lists the top layer first).
    final ringShader = cssRadialShader(pad, [tint.withValues(alpha: 0), tint], const [.55, 1], size: ring);
    final hiShader = cssRadialShader(pad, [white, white, white.withValues(alpha: 0)], const [0, .09, .10], at: const Offset(.34, .30), size: hi);
    if (ringShader != null) canvas.drawRect(box, Paint()..shader = ringShader);
    if (hiShader != null) canvas.drawRect(box, Paint()..shader = hiShader);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BubblePainter o) => o.tint != tint;
}

final List<SplashDef> entertainmentC = [
  // ===================== ANIME ==================================================

  // 1 — Title Card ---------------------------------------------------------------
  SplashDef(
    id: 'ent-title-card',
    cat: 'entertainment',
    sub: 'anime',
    name: 'Title Card',
    line: 'A title card slides in on a diagonal behind three speed lines, a short blur on it, and settles with the name on it.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Hoshiro', 'tagline': 'Simulcasts the night they air', 'mark': 'star', 'sale': 'EP 12', 'bg': '#170b2c', 'ink': '#ffffff', 'accent': '#ff74b8', 'homeBg': '#fff5fa', 'homeInk': '#170b2c'},
    build: (c) {
      // [y, width] of each speed line; each sits at (−w/2 − 40 + i·30, y)
      // from the column's centre, the group turned −24° about that centre.
      const lines = [(-70.0, 150.0), (-40.0, 210.0), (-10.0, 120.0)];
      final speed = SizedBox(
        width: 0,
        height: 0,
        child: Transform.rotate(
          angle: -24 * math.pi / 180,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < lines.length; i++)
              Positioned(
                left: -lines[i].$2 / 2 - 40 + i * 30,
                top: lines[i].$1,
                width: lines[i].$2,
                height: 3,
                child: Part('tc-ln$i', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(2)))),
              ),
          ]),
        ),
      );
      final card = Part(
        'tc-card',
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.accent,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(offset: const Offset(8, 8), color: cmix(c.accent, .35, c.bg))],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(30, 18, 30, 20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Its own opacity .8 is replaced by the fade (fill both), as in the HTML.
              Part('tc-kick', child: Line(c.a.sale ?? '', SplashFonts.grotesk(size: 13, weight: FontWeight.w700, height: 1, ls: .18, color: c.bg))),
              const SizedBox(height: 18),
              Part('tc-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.bg, size: 46))),
            ]),
          ),
        ),
      );
      return Center(
        child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          speed,
          Column(mainAxisSize: MainAxisSize.min, children: [
            card,
            const SizedBox(height: 12),
            Part('tc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          ]),
        ]),
      );
    },
    intro: (c) => [
      // Speed lines streak along the diagonal first, then clear away.
      for (var i = 0; i < 3; i++)
        Tk('tc-ln$i', const [
          Kf(o: 0, t: Tf(x: -120, sx: .3), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(sx: 1), off: .45, ease: Ease.out),
          Kf(o: 0, t: Tf(x: 90, sx: .6), off: 1),
        ], dur: 520, ease: Ease.linear, delay: i * 50),
      // The card arrives on the same diagonal, blurred while fast, a hair past, back.
      Tk('tc-card', const [
        Kf(o: 0, t: Tf(x: -230, y: 104, skewX: -14), blur: 8, off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(x: 8, y: -4, skewX: 2), blur: 0, off: .7, ease: Ease.out),
        Kf(o: 1, t: Tf(), blur: 0, off: 1),
      ], dur: 560, ease: Ease.linear, delay: 60),
      _fadeIn('tc-kick', 380, 260),
      Tk('tc-word', const [Kf(o: 0, t: Tf(x: -14)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 440),
      _fadeUp('tc-tag', 560, 300, 6),
    ],
  ),

  // ===================== CINEMA =================================================

  // 2 — Curtain Part -------------------------------------------------------------
  SplashDef(
    id: 'ent-curtain-part',
    cat: 'entertainment',
    sub: 'cinema',
    name: 'Curtain Part',
    line: 'Two velvet curtain panels close over the screen for a moment, then pull aside to reveal the logo and the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Velvetine', 'tagline': 'Your seat is waiting', 'mark': 'play', 'bg': '#16080b', 'ink': '#f6e6c6', 'accent': '#a51d30', 'homeBg': '#fbf6ee', 'homeInk': '#16080b'},
    build: (c) {
      final dark = cmix(c.accent, .72, const Color(0xFF000000));
      // repeating-linear-gradient(90deg, accent 0 14px, dark 22px, accent 32px 40px)
      final folds = CssBackground([
        CssLinearLayer(90, [c.accent, c.accent, dark, c.accent, c.accent], const [0, 14, 22, 32, 40], period: 40),
      ]);
      Widget panel(bool left) => Stack(fit: StackFit.expand, children: [
            folds,
            InsetShadow(color: const Color.fromRGBO(0, 0, 0, .55), x: left ? -18 : 18, blur: 24, spread: -12),
          ]);
      return Stack(fit: StackFit.expand, children: [
        _col(c, Part('cp-mark', child: c.mark(size: 84, color: c.ink)), pre: 'cp', size: 50, gap: 26),
        Positioned.fill(
          child: ClipRect(
            child: LayoutBuilder(builder: (context, box) {
              final w = box.maxWidth * .51;
              return Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 0, top: 0, bottom: 0, width: w, child: Part('cp-l', origin: Alignment.centerLeft, child: panel(true))),
                Positioned(right: 0, top: 0, bottom: 0, width: w, child: Part('cp-r', origin: Alignment.centerRight, child: panel(false))),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: 34,
                  child: Part('cp-val',
                      child: DecoratedBox(decoration: BoxDecoration(color: dark, boxShadow: [cssShadow(0, 6, 14, const Color.fromRGBO(0, 0, 0, .35))]))),
                ),
              ]);
            }),
          ),
        ),
      ]);
    },
    intro: (c) => [
      _fadeIn('cp-l', 0, 140),
      _fadeIn('cp-r', 0, 140),
      _fadeIn('cp-val', 0, 140),
      // The panels gather toward the sides as they pull away (folds bunch up).
      Tk('cp-l', const [Kf(t: Tf()), Kf(t: Tf(xp: -.86, sx: .55))], dur: 640, ease: Ease.drawer, delay: 160),
      Tk('cp-r', const [Kf(t: Tf()), Kf(t: Tf(xp: .86, sx: .55))], dur: 640, ease: Ease.drawer, delay: 160),
      // The valance lifts out of view as the stage opens.
      Tk('cp-val', const [Kf(t: Tf()), Kf(t: Tf(yp: -1))], dur: 520, ease: Ease.out, delay: 340),
      Moves.scaleIn('cp-mark', 300, from: .92, dur: 460),
      ..._nameIn('cp', 460),
    ],
  ),

  // 3 — Projector Beam -----------------------------------------------------------
  SplashDef(
    id: 'ent-projector-beam',
    cat: 'entertainment',
    sub: 'cinema',
    name: 'Projector Beam',
    line: 'A cone of light widens from a top corner onto a dark screen; the screen lights up and the logo is on it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lumenhall', 'tagline': 'Tonight on the big screen', 'mark': 'play', 'bg': '#0e0d12', 'ink': '#f5efe4', 'accent': '#ffd68a', 'homeBg': '#f7f4ee', 'homeInk': '#0e0d12'},
    build: (c) {
      final r10 = BorderRadius.circular(10);
      // The beam's source sits up and to the right of the screen (box units).
      final art = Padding(
        padding: const EdgeInsets.only(top: 160),
        child: SizedBox(
          width: 200,
          height: 124,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: -100,
              top: -276,
              width: 400,
              height: 400,
              child: Part('pb-beam', child: _beam(c.accent)),
            ),
            Positioned(
              left: 241,
              top: -229,
              width: 18,
              height: 18,
              child: Part('pb-lens', child: _dot(18, c.accent, shadow: [cssShadow(0, 0, 18, cmix(c.accent, .55, transparent), spread: 6)])),
            ),
            Positioned.fill(child: Part('pb-scr', child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .09, c.bg), borderRadius: r10)))),
            Positioned.fill(
              child: Part('pb-lit',
                  child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: r10, boxShadow: [cssShadow(0, 0, 40, cmix(c.accent, .35, transparent))]))),
            ),
            Positioned(left: 66, top: 28, child: Part('pb-mark', child: c.mark(size: 68, color: c.bg))),
          ]),
        ),
      );
      return _col(c, art, pre: 'pb', size: 48, gap: 34);
    },
    intro: (c) {
      final thin = ClipPoly.pct(const [(.875, .14), (.62, .78), (.62, .82), (.64, .82)]);
      final wide = ClipPoly.pct(const [(.875, .14), (.25, .69), (.25, 1), (.75, 1)]);
      return [
        Moves.scaleIn('pb-lens', 0, from: .5, dur: 260),
        _fadeIn('pb-scr', 40, 300),
        // One track: in, open wide, then soften once the screen is lit.
        Tk('pb-beam', [
          Kf(o: 0, clip: thin, off: 0, ease: Ease.out),
          Kf(o: 1, clip: thin, off: .14, ease: Ease.inOut),
          Kf(o: 1, clip: wide, off: .72, ease: Ease.out),
          Kf(o: .55, clip: wide, off: 1),
        ], dur: 860, ease: Ease.linear, delay: 100),
        // The screen lights as the light lands.
        Tk('pb-lit', const [Kf(o: 0), Kf(o: 1)], dur: 340, ease: Ease.out, delay: 460),
        Moves.scaleIn('pb-mark', 540, from: .9, dur: 340),
        ..._nameIn('pb', 520),
      ];
    },
  ),

  // 4 — Ticket Stub --------------------------------------------------------------
  SplashDef(
    id: 'ent-ticket-stub',
    cat: 'entertainment',
    sub: 'cinema',
    name: 'Ticket Stub',
    line: 'A ticket with the showtime slides up, its stub tears along the perforation and drops away, and the logo is where the stub was.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Admitly', 'tagline': 'Tickets in three taps', 'mark': 'monogram', 'sale': 'Tonight 8:15', 'bg': '#231016', 'ink': '#fff1e0', 'accent': '#f2b843', 'homeBg': '#fdf8f1', 'homeInk': '#231016'},
    build: (c) {
      List<Widget> notches(double y) => [
            Positioned(left: -9, top: y, child: _dot(18, c.bg)),
            Positioned(right: -9, top: y, child: _dot(18, c.bg)),
          ];
      final rule = Opacity(opacity: .35, child: SizedBox(width: 46, height: 3, child: DecoratedBox(decoration: BoxDecoration(color: c.bg, borderRadius: BorderRadius.circular(2)))));
      final top = SizedBox(
        width: 220,
        height: 104,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(14), topRight: Radius.circular(14), bottomLeft: Radius.circular(4), bottomRight: Radius.circular(4)),
              ),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  rule,
                  const SizedBox(height: 10),
                  Line(c.a.sale ?? '', SplashFonts.grotesk(size: 22, weight: FontWeight.w700, height: 1, color: c.bg)),
                  const SizedBox(height: 10),
                  rule,
                ]),
              ),
            ),
          ),
          ...notches(95),
        ]),
      );
      final stub = SizedBox(
        width: 220,
        height: 88,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.accent,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4), bottomLeft: Radius.circular(14), bottomRight: Radius.circular(14)),
              ),
            ),
          ),
          // The perforation: border-top 3px dashed on a box 192 wide.
          Positioned(left: 14, right: 14, top: 0, height: 3, child: DashedBorder(color: cmix(c.bg, .45, c.accent), width: 3, right: false, bottom: false, left: false)),
          // Barcode: left 50% − 40 = 70, bars 8/4/8/4/8/4 wide, 6 apart.
          Positioned(
            left: 70,
            top: 30,
            child: Opacity(
              opacity: .3,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                for (var i = 1; i <= 6; i++) ...[if (i > 1) const SizedBox(width: 6), SizedBox(width: i.isOdd ? 8 : 4, height: 30, child: ColoredBox(color: c.bg))],
              ]),
            ),
          ),
          ...notches(-13),
        ]),
      );
      final art = SizedBox(
        width: 220,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 78, top: 122, child: Part('ts-mark', child: c.mark(size: 64, color: c.accent))),
          Positioned(
            left: 0,
            top: 0,
            width: 220,
            height: 196,
            child: Part('ts-ticket',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(left: 0, top: 0, child: top),
                  Positioned(left: 0, top: 108, child: Part('ts-stub', origin: Alignment.topLeft, child: stub)),
                ])),
          ),
        ]),
      );
      // The name and tagline paint above the falling stub (later in the column).
      return _col(c, art, pre: 'ts', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('ts-ticket', const [Kf(o: 0, t: Tf(y: 90)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
      // Tear: the stub tips down from its left corner, then falls away.
      Tk('ts-stub', const [
        Kf(t: Tf(), o: 1, off: 0, ease: Ease.out),
        Kf(t: Tf(y: 4, rot: 7), o: 1, off: .35, ease: Ease.exit),
        Kf(t: Tf(x: 18, y: 50, rot: 16), o: .3, off: .6, ease: Ease.out),
        Kf(t: Tf(x: 26, y: 90, rot: 22), o: 0, off: 1),
      ], dur: 480, ease: Ease.linear, delay: 340),
      Moves.scaleIn('ts-mark', 560, from: .88, dur: 340),
      ..._nameIn('ts', 600),
    ],
  ),

  // 5 — Seat Pick ----------------------------------------------------------------
  SplashDef(
    id: 'ent-seat-pick',
    cat: 'entertainment',
    sub: 'cinema',
    name: 'Seat Pick',
    line: 'A small grid of seats fades in row by row; one seat in the middle lights and grows into the logo tile.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Aislewise', 'tagline': 'Pick your seat, skip the line', 'mark': 'monogram', 'bg': '#101624', 'ink': '#eef1f8', 'accent': '#ff8a5b', 'homeBg': '#f6f7fb', 'homeInk': '#101624'},
    build: (c) {
      const seatR = BorderRadius.only(topLeft: Radius.circular(7), topRight: Radius.circular(7), bottomLeft: Radius.circular(4), bottomRight: Radius.circular(4));
      Widget fill(Color col) => DecoratedBox(decoration: BoxDecoration(color: col, borderRadius: seatR));
      final off = cmix(c.ink, .22, c.bg);
      final art = SizedBox(
        width: 142,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var r = 0; r < 3; r++)
            for (var k = 0; k < 5; k++)
              Positioned(
                left: k * 30.0,
                top: 13.0 + r * 26,
                width: 22,
                height: 18,
                child: r == 1 && k == 2
                    ? Part('sk-pick', child: Stack(fit: StackFit.expand, children: [fill(off), Part('sk-lit', child: fill(c.accent))]))
                    : Part('sk-s$r$k', child: fill(off)),
              ),
          Positioned(
            left: 23,
            top: 0,
            width: 96,
            height: 96,
            child: Part('sk-tile',
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(26)),
                  child: Center(child: Part('sk-mark', child: c.mark(size: 60, color: c.bg))),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'sk', font: 'sans', size: 46, gap: 32);
    },
    intro: (c) => [
      for (var r = 0; r < 3; r++)
        for (var k = 0; k < 5; k++)
          if (!(r == 1 && k == 2))
            // One opacity track: in by row, hold, then clear for the tile.
            Tk('sk-s$r$k', const [
              Kf(o: 0, t: Tf(y: 6), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(), off: .4),
              Kf(o: 1, t: Tf(), off: .7, ease: Ease.out),
              Kf(o: 0, t: Tf(s: .8), off: 1),
            ], dur: 660 - r * 60, ease: Ease.linear, delay: r * 60),
      Tk('sk-pick', const [Kf(o: 0, t: Tf(y: 6)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 60),
      Tk('sk-lit', const [Kf(o: 0), Kf(o: 1)], dur: 180, ease: Ease.out, delay: 300),
      // The lit seat grows into the tile (seat-sized at the start).
      Tk('sk-tile', const [Kf(o: 0, off: 0), Kf(o: 1, off: .2), Kf(o: 1, off: 1)], dur: 400, ease: Ease.out, delay: 420),
      Tk('sk-tile', const [Kf(t: Tf(sx: .23, sy: .19)), Kf(t: Tf())], spring: Spring.soft, delay: 420),
      Moves.scaleIn('sk-mark', 560, from: .8, dur: 300),
      ..._nameIn('sk', 560),
    ],
  ),

  // 6 — Popcorn Pop --------------------------------------------------------------
  SplashDef(
    id: 'ent-popcorn-pop',
    cat: 'entertainment',
    sub: 'cinema',
    name: 'Popcorn Pop',
    line: 'A few kernels pop up from the edge of a striped bucket; the last one arcs high and lands on top of the pile as a golden kernel, then the name lands.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Butterhall', 'tagline': 'Snacks and seats, sorted', 'mark': 'star', 'bg': '#3a0f14', 'ink': '#fff4dc', 'accent': '#ffcc4d', 'homeBg': '#fdf8ee', 'homeInk': '#3a0f14'},
    build: (c) {
      // The bucket's top: six stripes of a trapezoid, a pile of popcorn on top.
      const w = 132.0, b = 108.0, hh = 58.0, n = 6;
      double xt(int i) => toFixed(i / n * w);
      double xb(int i) => toFixed((w - b) / 2 + i / n * b);
      const pile = [(20.0, 20.0, 13.0), (40.0, 13.0, 14.0), (62.0, 9.0, 15.0), (84.0, 13.0, 14.0), (106.0, 18.0, 13.0), (52.0, 18.0, 12.0), (74.0, 19.0, 12.0)];
      final bucket = SvgPaint(
        viewBox: const Rect.fromLTWH(0, 0, w, 22 + hh),
        width: w,
        height: 22 + hh,
        shapes: [
          for (final (x, y, r) in pile) SvgShape.circle(x, y, r, fill: c.ink),
          for (var i = 0; i < n; i++) SvgShape.path('M${xt(i)} 22L${xt(i + 1)} 22L${xb(i + 1)} ${22 + hh}L${xb(i)} ${22 + hh}Z', fill: i.isOdd ? c.accent : c.ink),
          SvgShape.rect(-3, 20, w + 6, 7, rx: 3.5, fill: cmix(c.ink, .8, c.bg)),
        ],
      );
      // The last kernel ends crowning the pile, half as big again (27 × 24,
      // centred at 52.5, its foot 9 px into the pile); margin-top 22 above the art.
      final art = Padding(
        padding: const EdgeInsets.only(top: 22),
        child: SizedBox(
          width: w,
          height: 22 + hh,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 3; i++) Positioned(left: const [24.0, 58.0, 92.0][i], top: 2, child: Part('pp-k$i', child: _kernel(c.ink))),
            Positioned.fill(child: Part('pp-bucket', child: bucket)),
            Positioned(left: 52.5, top: -21, child: Part('pp-top', child: _kernel(c.accent, 1.5))),
          ]),
        ),
      );
      return _col(c, art, pre: 'pp', size: 44, gap: 30);
    },
    intro: (c) {
      const pops = [(-30.0, 64.0), (34.0, 82.0), (-6.0, 96.0)];
      return [
        Tk('pp-bucket', const [Kf(o: 0, t: Tf(y: 16)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
        // Three kernels pop up out of the pile and drop back in.
        for (var i = 0; i < 3; i++)
          Tk('pp-k$i', [
            const Kf(o: 0, t: Tf(y: 10), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: pops[i].$1 * .55, y: -pops[i].$2, rot: pops[i].$1 * 3), off: .5, ease: _soft),
            Kf(o: 0, t: Tf(x: pops[i].$1, y: 6, rot: pops[i].$1 * 5), off: 1),
          ], dur: 480, ease: Ease.linear, delay: 140 + i * 90),
        // The last one leaps from the right of the pile, turns over at the top
        // of its arc and lands on the crown with a small squash.
        Tk(
            'pp-top',
            const [
              Kf(o: 0, t: Tf(x: 30, y: 8), off: 0, ease: Ease.out),
              Kf(o: 1, t: Tf(x: 15, y: -84, rot: -200), off: .44, ease: _soft),
              Kf(o: 1, t: Tf(y: 2, rot: -360, sx: 1.15, sy: .85), off: .86, ease: Ease.out),
              Kf(o: 1, t: Tf(rot: -360), off: 1),
            ],
            dur: 520,
            ease: Ease.linear,
            delay: 340),
        ..._nameIn('pp', 540),
      ];
    },
  ),

  // 7 — Marquee Bulbs ------------------------------------------------------------
  SplashDef(
    id: 'ent-marquee-bulbs',
    cat: 'entertainment',
    sub: 'cinema',
    name: 'Marquee Bulbs',
    line: 'A marquee frame sits round the name; its bulbs light one after another in a single chase and stay on.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Bijou Lane', 'tagline': 'Now showing, all week', 'mark': 'monogram', 'bg': '#1a0f0a', 'ink': '#fff3df', 'accent': '#ffc65c', 'homeBg': '#fdf7ee', 'homeInk': '#1a0f0a'},
    build: (c) {
      // Bulbs are named by their place in the chase (clockwise from the
      // top-left): top 0–8, right 9–10, bottom 11–19 (right → left), left
      // 20–21 (bottom → top).
      final off = cmix(c.ink, .22, c.bg);
      final glow = [cssShadow(0, 0, 8, cmix(c.accent, .6, transparent), spread: 2)];
      Widget bulb(int i) => SizedBox(
            width: 10,
            height: 10,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: Part('mb-off$i', child: _dot(10, off))),
              Positioned.fill(child: Part('mb-on$i', child: _dot(10, c.accent, shadow: glow))),
            ]),
          );
      Widget row(List<int> ids) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [for (final i in ids) bulb(i)]);
      Widget side(List<int> ids) => Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [for (final i in ids) bulb(i)]);
      final frame = Part(
        'mb-frame',
        child: DecoratedBox(
          decoration: BoxDecoration(color: cmix(c.ink, .06, c.bg), borderRadius: BorderRadius.circular(20)),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: InsetShadow(color: cmix(c.accent, .4, transparent), spread: 2, radius: 20)),
            Positioned(left: 14, right: 14, top: 8, child: row([for (var i = 0; i < 9; i++) i])),
            Positioned(right: 7, top: 33, bottom: 33, child: side(const [9, 10])),
            Positioned(left: 14, right: 14, bottom: 8, child: row([for (var i = 19; i >= 11; i--) i])),
            Positioned(left: 7, top: 33, bottom: 33, child: side(const [21, 20])),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 42),
              child: Part('mb-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42))),
            ),
          ]),
        ),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          frame,
          const SizedBox(height: 14),
          Part('mb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) => [
      Moves.scaleIn('mb-frame', 0, from: .96, dur: 360),
      for (var i = 0; i < 22; i++) _fadeIn('mb-off$i', 40, 200),
      // One chase, then every bulb stays lit (no blinking).
      for (var i = 0; i < 22; i++) Moves.scaleIn('mb-on$i', 160 + i * 26, from: .6, dur: 160),
      ..._nameIn('mb', 500),
    ],
  ),

  // 8 — Showtime Flip ------------------------------------------------------------
  SplashDef(
    id: 'ent-showtime-flip',
    cat: 'entertainment',
    sub: 'cinema',
    name: 'Showtime Flip',
    line: 'Split-flap tiles flip down one by one to spell the showtime; the logo lands beside the board.',
    uses: const ['brand', 'tagline', 'mark', 'sale', 'colours'],
    args: const {'brand': 'Reeltime', 'tagline': 'Showtimes at a glance', 'mark': 'play', 'sale': 'Fri 20:45', 'bg': '#0f1115', 'ink': '#f4f1ea', 'accent': '#e8b04b', 'homeBg': '#f6f5f2', 'homeInk': '#0f1115'},
    build: (c) {
      final chars = (c.a.sale ?? '').characters.toList();
      final fit = math.min(1.0, 11 / math.max(1, chars.length)); // a long value shrinks as one board
      final faceColor = cmix(c.ink, .11, c.bg);
      final glyph = SplashFonts.grotesk(size: 26, weight: FontWeight.w700, height: 1, color: c.ink);
      // clip-path: inset(0 0 calc(50% + .5px) 0) / inset(calc(50% + .5px) 0 0 0)
      const topClip = ClipInset(Len(0), Len(0), Len(.5, .5), Len(0));
      const botClip = ClipInset(Len(.5, .5), Len(0), Len(0), Len(0));
      Widget face(String ch, ClipShape clip) => ShapeClip(
            clip,
            child: DecoratedBox(
              decoration: BoxDecoration(color: faceColor, borderRadius: BorderRadius.circular(5)),
              child: Center(child: Line(ch, glyph)),
            ),
          );
      final tiles = <Widget>[];
      var t = 0, boardW = 0.0;
      for (var i = 0; i < chars.length; i++) {
        if (i > 0) boardW += 3;
        if (chars[i] == ' ') {
          tiles.add(const SizedBox(width: 8, height: 38));
          boardW += 8;
          continue;
        }
        tiles.add(SizedBox(
          width: 24,
          height: 38,
          child: Stack(fit: StackFit.expand, children: [
            Part('sf-top$t', child: face(chars[i], topClip)),
            Part('sf-bot$t', child: face(chars[i], botClip)),
          ]),
        ));
        boardW += 24;
        t++;
      }
      final board = Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < tiles.length; i++) ...[if (i > 0) const SizedBox(width: 3), tiles[i]],
      ]);
      // CSS zoom: the board laid out at its size, then scaled as one piece.
      final zoomed = CssZoom(k: fit, width: boardW, height: 38, child: board);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            Part('sf-mark', child: c.mark(size: 46, color: c.accent)),
            const SizedBox(width: 14),
            zoomed,
          ]),
          const SizedBox(height: 30),
          Part('sf-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 48))),
          const SizedBox(height: 12),
          Part('sf-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = (c.a.sale ?? '').characters.where((ch) => ch != ' ').length;
      return [
        // Each tile: its top half shows, then the bottom flap falls from the hinge.
        for (var i = 0; i < n; i++) ...[
          Tk('sf-top$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: i * 45),
          Tk('sf-bot$i', const [
            Kf(o: 0, t: Tf(persp: 160, rotX: 88), off: 0),
            Kf(o: 1, t: Tf(persp: 160, rotX: 88), off: .01, ease: Ease.out),
            Kf(o: 1, t: Tf(persp: 160), off: 1),
          ], dur: 300, ease: Ease.linear, delay: 60 + i * 45),
        ],
        Tk('sf-mark', [const Kf(o: 0, t: Tf(x: -18, s: .8)), const Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 380),
        ..._nameIn('sf', 520),
      ];
    },
  ),

  // ===================== KIDS TV ================================================

  // 9 — Bouncy Blocks ------------------------------------------------------------
  SplashDef(
    id: 'ent-bouncy-blocks',
    cat: 'entertainment',
    sub: 'kidstv',
    name: 'Bouncy Blocks',
    line: 'Rounded letter blocks drop in one by one and squash softly as they land, spelling the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Bopsy', 'tagline': 'Gentle shows for little ones', 'mark': 'spark', 'bg': '#fff1c9', 'ink': '#2b3a67', 'accent': '#e0482a', 'homeBg': '#fffaf0', 'homeInk': '#2b3a67'},
    build: (c) {
      final chars = c.a.brand.characters.toList();
      final style = SplashFonts.wordSans(c.bg, size: 34);
      final kids = <Widget>[];
      var b = 0;
      for (var i = 0; i < chars.length; i++) {
        if (i > 0) kids.add(const SizedBox(width: 6));
        if (chars[i] == ' ') {
          kids.add(const SizedBox(width: 12, height: 56));
          continue;
        }
        kids.add(Part('bb-b$b',
            origin: Alignment.bottomCenter,
            child: SizedBox(
              width: 52,
              height: 56,
              child: DecoratedBox(
                decoration: BoxDecoration(color: i.isOdd ? c.ink : c.accent, borderRadius: BorderRadius.circular(16)),
                child: Center(child: Line(chars[i], style)),
              ),
            )));
        b++;
      }
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // data-role="name": a long name is zoomed down as one piece.
          NameZoom(child: Row(mainAxisSize: MainAxisSize.min, children: kids)),
          const SizedBox(height: 20),
          Part('bb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = c.a.brand.characters.where((ch) => ch != ' ').length, last = n - 1;
      final step = math.min(80.0, 360 / math.max(1, last));
      return [
        for (var i = 0; i < n; i++)
          Tk('bb-b$i', const [
            Kf(o: 0, t: Tf(y: -110), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(y: -70), off: .15, ease: _soft),
            Kf(o: 1, t: Tf(sx: 1.1, sy: .84), off: .58, ease: Ease.out),
            Kf(o: 1, t: Tf(y: -6, sx: .97, sy: 1.04), off: .8, ease: Ease.out),
            Kf(o: 1, t: Tf(), off: 1),
          ], dur: 520, ease: Ease.linear, delay: i * step),
        _fadeUp('bb-tag', last * step + 300, 300, 6),
      ];
    },
  ),

  // 10 — Bubble Pop --------------------------------------------------------------
  SplashDef(
    id: 'ent-bubble-pop',
    cat: 'entertainment',
    sub: 'kidstv',
    name: 'Bubble Pop',
    line: 'One big soap bubble floats up, wobbles, and pops softly into the logo with a few dots drifting out.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Fizzle', 'tagline': 'Cartoons, calm and kind', 'mark': 'star', 'bg': '#e8f3ff', 'ink': '#1f2f5c', 'accent': '#3d74d9', 'homeBg': '#f7fbff', 'homeInk': '#1f2f5c'},
    build: (c) {
      // The two gradients sit on the padding box (132 − 2 × 2.5 = 127), the
      // default circle farthest-corner: hypot(.66, .70) × 127 from 34 % 30 %,
      // hypot(.5, .5) × 127 from the centre.
      // They also paint under the border (background-clip: border-box).
      final bubble = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cmix(c.accent, .55, transparent), width: 2.5)),
        child: CustomPaint(painter: _BubblePainter(cmix(c.accent, .22, transparent)), size: const Size(132, 132)),
      );
      const dots = [(-58.0, -30.0, 10.0), (52.0, -44.0, 8.0), (64.0, 24.0, 11.0), (-46.0, 46.0, 8.0), (6.0, -66.0, 7.0), (-70.0, 10.0, 6.0)];
      final art = SizedBox(
        width: 132,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('bp-bub', child: bubble)),
          for (var i = 0; i < dots.length; i++)
            Positioned(left: 66 - dots[i].$3 / 2, top: 66 - dots[i].$3 / 2, child: Part('bp-dot$i', child: _dot(dots[i].$3, c.accent))),
          Positioned(left: 26, top: 26, child: Part('bp-mark', child: c.mark(size: 80, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'bp', font: 'sans', size: 48, gap: 30);
    },
    intro: (c) {
      const dots = [(-58.0, -30.0), (52.0, -44.0), (64.0, 24.0), (-46.0, 46.0), (6.0, -66.0), (-70.0, 10.0)];
      return [
        // Floats up and wobbles (soft squash, not a bounce).
        Tk('bp-bub', const [
          Kf(o: 0, t: Tf(y: 40, s: .9), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .4, ease: _soft),
          Kf(o: 1, t: Tf(sx: 1.06, sy: .95), off: .58, ease: _soft),
          Kf(o: 1, t: Tf(sx: .96, sy: 1.05), off: .76, ease: _soft),
          Kf(o: 1, t: Tf(sx: 1.04, sy: .98), off: .88, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1.16), off: 1),
        ], dur: 620, ease: Ease.linear),
        // A few dots drift out from the pop and fade.
        for (var i = 0; i < dots.length; i++)
          Tk('bp-dot$i', [
            const Kf(o: 0, t: Tf(s: .4), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: dots[i].$1 * .7, y: dots[i].$2 * .7), off: .4, ease: Ease.out),
            Kf(o: 0, t: Tf(x: dots[i].$1, y: dots[i].$2, s: .7), off: 1),
          ], dur: 400, ease: Ease.linear, delay: 520 + (i % 3) * 20),
        Tk('bp-mark', [const Kf(o: 0, t: Tf(s: .6, rot: -12)), const Kf(o: 1, t: Tf())], spring: Spring.soft, delay: 500),
        ..._nameIn('bp', 560),
      ];
    },
  ),
];
