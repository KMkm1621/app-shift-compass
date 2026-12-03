// Events & tickets splashes C (variants/evt-c.js) — conferences (2), theatre &
// shows (7), event planning (1).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Welcoming and a little festive: quiet for conferences, warm and theatrical
// for shows; every light changes slowly (no strobe, no blinking bulbs).

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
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

// ---- Local helpers (the evt-c.js helpers) -------------------------------------

/// evt-c.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// evt-c.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// evt-c.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// evt-c.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// A soft out for a slow light travelling.
final Curve _glide = Ease.cb(.3, .55, .25, 1);

const Color _black = Color(0xFF000000);

/// The word style for `col`'s font: '' = Fraunces (`.sp-word`), 'sans',
/// 'grotesk'.
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (380 ms), the tagline rises 6 px
/// 90 ms later (300 ms).
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `spans(c, cls)`: the name one letter per span (`[...brand]`), a space as
/// a no-break space.
List<String> _letters(SplashCtx c) => [for (final ch in c.a.brand.characters) ch == ' ' ? ' ' : ch];

/// `step(n, total, max)`: letter-to-letter delay so the chain stays within
/// [total] ms.
double _step(int n, [double total = 300, double max = 45]) => math.min(max, total / math.max(1, n - 1));

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

/// A name spelt letter by letter (`data-role="name"`) inside a padded,
/// bordered box (a bubble, a sign) with nothing else in it. engine.js
/// `fitName` climbs from the name to that box (its text is only the name)
/// and, when the box is wider than 358 px, zooms the **name** by
/// 358 / box width — the box's padding and border stay, so it measures
/// again, up to four rounds, stopping at ≥ .995 ([fitNameRounds]). [pad] is what the box adds
/// to the name's width (padding + borders); [active] is false for the
/// design's own sample name (left alone). [NameZoom] measures the name
/// alone, one round, so it would leave the box wider than 358.
class _PadZoom extends SingleChildRenderObjectWidget {
  const _PadZoom({required this.pad, required this.active, super.child});
  final double pad;
  final bool active;
  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPadZoom(pad, active);
  @override
  void updateRenderObject(BuildContext context, _RenderPadZoom r) => r
    ..pad = pad
    ..active = active;
}

class _RenderPadZoom extends RenderProxyBox {
  _RenderPadZoom(this._pad, this._active);
  double _pad;
  bool _active;
  double _k = 1;
  set pad(double v) {
    if (v == _pad) return;
    _pad = v;
    markNeedsLayout();
  }

  set active(bool v) {
    if (v == _active) return;
    _active = v;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(const BoxConstraints(), parentUsesSize: true);
    final w = c.size.width;
    // The box is centred on the stage: engine.js's rounds on it.
    _k = _active
        ? fitNameRounds(1, (z) {
            final box = w * z + _pad;
            return (195 - box / 2, 195 + box / 2);
          })
        : 1;
    size = constraints.constrain(Size(w * _k, c.size.height * _k));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    if (_k == 1) return context.paintChild(c, offset);
    layer = context.pushTransform(needsCompositing, offset, Matrix4.diagonal3Values(_k, _k, 1), (ctx, o) => ctx.paintChild(c, o), oldLayer: layer is TransformLayer ? layer as TransformLayer : null);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.scaleByDouble(_k, _k, 1, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      result.addWithPaintTransform(transform: Matrix4.diagonal3Values(_k, _k, 1), position: position, hitTest: (r, p) => child?.hitTest(r, position: p) ?? false);
}

final List<SplashDef> eventsC = [
  // ===================== CONFERENCES ==========================================

  // 1 — Chat Bubble ------------------------------------------------------------
  SplashDef(
    id: 'evt-chat-bubble',
    cat: 'events',
    sub: 'conference',
    name: 'Chat Bubble',
    line: 'A rounded speech bubble grows in from 0.9 and the name types into it, letter by letter.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Talkfloor', 'tagline': 'Find your next conversation', 'mark': 'chat', 'bg': '#0d2238', 'ink': '#eaf3ff', 'accent': '#5fb0ff', 'homeBg': '#f4f8fd', 'homeInk': '#0d2238'},
    build: (c) {
      final l = _letters(c);
      final fill = cmix(c.accent, .16, c.bg), edge = cmix(c.accent, .55, c.bg);
      final word = SplashFonts.wordSans(c.ink, size: 40);
      final bubble = Builder(builder: (context) {
        final b = cssBorderWidth(context, 1.5);
        return Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: DecoratedBox(decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(26), border: Border.all(color: edge, width: b))),
          ),
          // The tail: 16 × 16 at left 30 / bottom −9 of the padding box,
          // turned 45°, its right and bottom borders the V. Positioned, so
          // it paints over the bubble's own bottom border.
          Positioned(
            left: 30 + b,
            bottom: b - 9,
            width: 16,
            height: 16,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: DecoratedBox(
                decoration: BoxDecoration(color: fill, border: Border(right: BorderSide(color: edge, width: b), bottom: BorderSide(color: edge, width: b))),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 18 + b, horizontal: 26 + b),
            // data-role="name": zoomed inside the bubble (padding 26 + border a side).
            child: _PadZoom(
              pad: 52 + 2 * b,
              active: c.a.brand != 'Talkfloor',
              child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < l.length; i++) Part('cb-l$i', child: Line(l[i], word))]),
            ),
          ),
        ]);
      });
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('cb-mark', child: c.mark(size: 52, color: c.accent)),
          const SizedBox(height: 22),
          // transform-origin 22% 100%.
          Part('cb-bubble', origin: const Alignment(.22 * 2 - 1, 1), child: bubble),
          const SizedBox(height: 12),
          Part('cb-tagline', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _letters(c).length;
      final d = _step(n, 260);
      return [
        _fadeUp('cb-mark', 0, 300, 8),
        Tk('cb-bubble', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 100),
        for (var i = 0; i < n; i++) Tk('cb-l$i', const [Kf(o: 0, t: Tf(y: 3)), Kf(o: 1, t: Tf())], dur: 140, ease: Ease.out, delay: 320 + i * d),
        _fadeUp('cb-tagline', 320 + (n - 1) * d + 60, 300, 6),
      ];
    },
  ),

  // 2 — Name Tag ---------------------------------------------------------------
  SplashDef(
    id: 'evt-name-tag',
    cat: 'events',
    sub: 'conference',
    name: 'Name Tag',
    line: 'A blank conference name tag rises in, and the logo sharpens out of a soft blur on its white panel.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hellotag', 'tagline': 'Meet the people in the room', 'mark': 'monogram', 'bg': '#13284a', 'ink': '#eef3fb', 'accent': '#ff8a5c', 'homeBg': '#f5f7fb', 'homeInk': '#13284a'},
    build: (c) {
      final r16 = BorderRadius.circular(16);
      final art = Part(
        'nt-card',
        child: DecoratedBox(
          decoration: BoxDecoration(borderRadius: r16, boxShadow: [cssShadow(0, 10, 28, const Color.fromRGBO(0, 0, 0, .28))]),
          child: ClipRRect(
            borderRadius: r16,
            child: SizedBox(
              width: 210,
              height: 146,
              child: Stack(children: [
                const Positioned.fill(child: ColoredBox(color: Color(0xFFFBFAF7))),
                Positioned(left: 0, right: 0, top: 0, height: 38, child: Part('nt-band', origin: Alignment.centerLeft, child: ColoredBox(color: c.accent))),
                Positioned(left: 93, top: 14, child: _box(24, 8, cmix(c.bg, .7, transparent), BorderRadius.circular(4))),
                // Grid-centred in the 210 px card: (210 − 66) / 2 = 72.
                Positioned(left: 72, top: 50, child: Part('nt-mark', child: c.mark(size: 66, color: c.bg))),
              ]),
            ),
          ),
        ),
      );
      return _col(c, art, pre: 'nt', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('nt-card', const [Kf(o: 0, t: Tf(y: 16, rot: -2)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
      Moves.growX('nt-band', 80, 380, Ease.inOut),
      Tk('nt-mark', const [Kf(o: 0, blur: 10, t: Tf(s: 1.04)), Kf(o: 1, blur: 0, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 260),
      ..._nameIn('nt', 470),
    ],
  ),

  // ===================== THEATRE & SHOWS ======================================

  // 3 — Curtain Part -----------------------------------------------------------
  SplashDef(
    id: 'evt-curtain-part',
    cat: 'events',
    sub: 'theatre',
    name: 'Curtain Part',
    line: 'Two folded stage curtains draw apart to the sides of a small stage and show the logo in the middle.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Velvetside', 'tagline': "Tonight's show, your seat", 'mark': 'star', 'bg': '#1e0a10', 'ink': '#fff1e4', 'accent': '#c8344a', 'homeBg': '#fdf7f2', 'homeInk': '#1e0a10'},
    build: (c) {
      // repeating-linear-gradient(90deg, A 0 9px, accent 9px 18px, B 18px 22px).
      final a = cmix(c.accent, .92, _black), b = cmix(c.accent, .8, _black);
      final folds = CssBackground([
        CssLinearLayer(90, [a, a, c.accent, c.accent, b, b], const [0, 9, 9, 18, 18, 22], period: 22),
      ]);
      Widget panel(String part, bool left) => Positioned(
            top: 0,
            bottom: 0,
            left: left ? 0 : null,
            right: left ? null : 0,
            width: 118,
            child: Part(part, origin: left ? Alignment.centerLeft : Alignment.centerRight, child: folds),
          );
      final art = Part(
        'cp-stage',
        child: ClipRRect(
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12), bottomLeft: Radius.circular(6), bottomRight: Radius.circular(6)),
          child: SizedBox(
            width: 236,
            height: 188,
            child: Stack(children: [
              Positioned.fill(child: ColoredBox(color: cmix(c.ink, .07, c.bg))),
              Positioned.fill(child: Center(child: Part('cp-mark', child: c.mark(size: 78, color: c.ink)))),
              panel('cp-l', true),
              panel('cp-r', false),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 16,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: cmix(c.accent, .7, _black), border: Border(bottom: BorderSide(color: cmix(c.ink, .55, transparent), width: 2))),
                ),
              ),
              Positioned(left: 0, right: 0, bottom: 0, height: 4, child: ColoredBox(color: cmix(c.ink, .45, transparent))),
            ]),
          ),
        ),
      );
      return _col(c, art, pre: 'cp', size: 48, gap: 30);
    },
    intro: (c) => [
      _fadeIn('cp-stage', 0, 220),
      Tk('cp-l', const [Kf(t: Tf(sx: 1)), Kf(t: Tf(sx: .2))], dur: 620, ease: Ease.inOut, delay: 180),
      Tk('cp-r', const [Kf(t: Tf(sx: 1)), Kf(t: Tf(sx: .2))], dur: 620, ease: Ease.inOut, delay: 180),
      Tk('cp-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 460, ease: Ease.out, delay: 320),
      ..._nameIn('cp', 520),
    ],
  ),

  // 4 — Proscenium -------------------------------------------------------------
  SplashDef(
    id: 'evt-proscenium',
    cat: 'events',
    sub: 'theatre',
    name: 'Proscenium',
    line: 'A stage arch outline draws itself, then its inside fills with warm light from the centre and the logo appears.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Archlight', 'tagline': 'Plays and shows near you', 'mark': 'star', 'bg': '#1f1430', 'ink': '#f8eee2', 'accent': '#e0a85a', 'homeBg': '#faf6fb', 'homeInk': '#1f1430'},
    build: (c) {
      const arch = 'M24 196V92a76 76 0 0 1 152 0v104';
      const vb = Rect.fromLTWH(0, 0, 200, 204);
      final art = SizedBox(
        width: 200,
        height: 204,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('pr-fill', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('${arch}z', fill: cmix(c.accent, .22, c.bg))]))),
          Positioned.fill(
            child: Part.builder('pr-arch', builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(arch, stroke: c.accent, width: 5)])),
          ),
          Positioned.fill(
            child: Part.builder('pr-base',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M8 198H192', stroke: c.accent.withValues(alpha: .6), width: 4)])),
          ),
          // Grid-centred in the 200 px box: (200 − 70) / 2 = 65.
          Positioned(left: 65, top: 86, child: Part('pr-mark', child: c.mark(size: 70, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'pr', size: 48, gap: 28);
    },
    intro: (c) => [
      _draw('pr-arch', 0, 480),
      _draw('pr-base', 80, 360, Ease.out),
      Tk('pr-fill', const [
        Kf(clip: ClipCircle(Len.pct(0), cx: Len.pct(.5), cy: Len.pct(.6))),
        Kf(clip: ClipCircle(Len.pct(.75), cx: Len.pct(.5), cy: Len.pct(.6))),
      ], dur: 520, ease: Ease.out, delay: 380),
      Tk('pr-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 400, ease: Ease.out, delay: 440),
      ..._nameIn('pr', 540),
    ],
  ),

  // 5 — Spot Pool --------------------------------------------------------------
  SplashDef(
    id: 'evt-spot-pool',
    cat: 'events',
    sub: 'theatre',
    name: 'Spot Pool',
    line: 'One soft round pool of stage light glides in and settles on the logo, which warms up as the light reaches it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Limelit', 'tagline': 'Stories under the lights', 'mark': 'monogram', 'bg': '#160f1c', 'ink': '#fff4e0', 'accent': '#f2c77a', 'homeBg': '#fbf8f3', 'homeInk': '#160f1c'},
    build: (c) {
      final a0 = c.accent.withValues(alpha: 0);
      final art = SizedBox(
        width: 200,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: -30,
            top: -40,
            width: 260,
            height: 250,
            child: Part('sl-pool', child: RadialGlow(colors: [c.accent.withValues(alpha: .42), c.accent.withValues(alpha: .16), a0], stops: const [0, .6, 1])),
          ),
          Positioned(
            left: 30,
            bottom: 6,
            width: 140,
            height: 22,
            child: Part('sl-floor', child: RadialGlow(colors: [c.accent.withValues(alpha: .45), a0])),
          ),
          // Grid-centred in 200 × 170: ((200 − 82) / 2, (170 − 82) / 2).
          Positioned(left: 59, top: 44, child: Part('sl-mark', child: c.mark(size: 82, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'sl', size: 50, gap: 30);
    },
    intro: (c) => [
      // A slow glide (softer than E.out, so the travel reads), no flash.
      Tk('sl-pool', const [Kf(o: 0, t: Tf(x: -110, y: -30, s: .9)), Kf(o: 1, t: Tf())], dur: 760, ease: _glide),
      Tk('sl-floor', const [Kf(o: 0, t: Tf(x: -90, sx: .8)), Kf(o: 1, t: Tf())], dur: 740, ease: _glide, delay: 40),
      // The logo waits dim in the dark, then warms up as the light lands.
      Tk('sl-mark', const [Kf(o: 0, off: 0), Kf(o: .3, off: .35), Kf(o: 1, off: 1)], dur: 640, ease: Ease.out, delay: 60),
      ..._nameIn('sl', 520),
    ],
  ),

  // 6 — Playbill ---------------------------------------------------------------
  SplashDef(
    id: 'evt-playbill',
    cat: 'events',
    sub: 'theatre',
    name: 'Playbill',
    line: 'A show poster rises tilted back in slight perspective and flattens upright, the logo printed at its top.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Playsheet', 'tagline': "What's on this season", 'mark': 'arch', 'bg': '#3a0f1a', 'ink': '#fff3e6', 'accent': '#f0b955', 'homeBg': '#fdf8f1', 'homeInk': '#3a0f1a'},
    build: (c) {
      Widget bar(double w, double o, double t) => Padding(padding: EdgeInsets.only(top: t), child: _box(w, 6, cmix(c.bg, o / 100, transparent), BorderRadius.circular(3)));
      final card = DecoratedBox(
        decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(8), boxShadow: [cssShadow(0, 14, 30, const Color.fromRGBO(0, 0, 0, .35))]),
        child: SizedBox(
          width: 150,
          height: 206,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Part(
                'pb-block',
                child: SizedBox(
                  height: 112,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(5)),
                    child: Center(child: c.mark(size: 62, color: c.bg)),
                  ),
                ),
              ),
              bar(96, 80, 16),
              bar(70, 40, 10),
              bar(84, 40, 8),
            ]),
          ),
        ),
      );
      // The wrapper's `perspective: 700px` (its centre = the card's centre);
      // the card turns about its bottom centre.
      final art = Perspective(depth: 700, child: Part('pb-card', origin: Alignment.bottomCenter, child: card));
      return _col(c, art, pre: 'pb', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('pb-card', const [Kf(o: 0, off: 0), Kf(o: 1, off: .4), Kf(o: 1, off: 1)], dur: 640, ease: Ease.out),
      Tk('pb-card', const [Kf(t: Tf(y: 46, rotX: 36)), Kf(t: Tf(y: 0, rotX: 0))], dur: 640, ease: Ease.out),
      Tk('pb-block', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 420, ease: Ease.inOut, delay: 200),
      ..._nameIn('pb', 500),
    ],
  ),

  // 7 — Mask Halves ------------------------------------------------------------
  SplashDef(
    id: 'evt-mask-halves',
    cat: 'events',
    sub: 'theatre',
    name: 'Mask Halves',
    line: 'The two halves of a masquerade mask slide in from the sides and meet; the logo rises up from behind it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Masquerie', 'tagline': 'Plays, dance and opera', 'mark': 'star', 'bg': '#241233', 'ink': '#f6eefc', 'accent': '#e6c06a', 'homeBg': '#faf7fd', 'homeInk': '#241233'},
    build: (c) {
      // Left half of an eye mask (right is its mirror), with an eye hole.
      const half = 'M100 22C84 8 52 2 26 8 10 12 4 24 6 38c3 20 22 30 42 28 22-2 36-16 52-12z';
      const eye = 'M30 30c8-8 26-8 34 2-8 10-26 10-34-2z';
      final svg = SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 100, 72), width: 100, height: 72, shapes: [
        SvgShape.path(half, fill: c.accent),
        SvgShape.path(eye, fill: c.bg),
      ]);
      Widget side(bool flip) => Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: flip ? 100 : 0,
              top: 0,
              width: 100,
              height: 72,
              // `transform: scaleX(-1)` about the svg's centre.
              child: flip ? Transform(alignment: Alignment.center, transform: Matrix4.diagonal3Values(-1, 1, 1), child: svg) : svg,
            ),
          ]);
      final art = SizedBox(
        width: 200,
        height: 164,
        child: Stack(clipBehavior: Clip.none, children: [
          // Grid-centred in 200 px: (200 − 66) / 2 = 67.
          Positioned(left: 67, top: 0, child: Part('mh-mark', child: c.mark(size: 66, color: c.ink))),
          Positioned(
            left: 0,
            top: 84,
            width: 200,
            height: 72,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: Part('mh-l', child: side(false))),
              Positioned.fill(child: Part('mh-r', child: side(true))),
            ]),
          ),
        ]),
      );
      return _col(c, art, pre: 'mh', size: 48, gap: 24);
    },
    intro: (c) => [
      Tk('mh-l', const [Kf(o: 0, t: Tf(x: -70)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Tk('mh-r', const [Kf(o: 0, t: Tf(x: 70)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out, delay: 40),
      // Rises out from behind the mask (drawn before it, so it stays behind).
      Tk('mh-mark', const [Kf(o: 0, t: Tf(y: 46)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.out, delay: 340),
      ..._nameIn('mh', 540),
    ],
  ),

  // 8 — Seat Wave --------------------------------------------------------------
  SplashDef(
    id: 'evt-seat-wave',
    cat: 'events',
    sub: 'theatre',
    name: 'Seat Wave',
    line: 'A curved row of small theatre seats pops in as a wave from left to right; the middle seat is yours, in the accent.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {'brand': 'Rowfinder', 'tagline': 'Pick the seat you like', 'mark': 'ticket', 'sale': 'Row F · 19:30', 'bg': '#2b0c18', 'ink': '#fff0ea', 'accent': '#f08a6b', 'homeBg': '#fdf7f5', 'homeInk': '#2b0c18'},
    build: (c) {
      const n = 7;
      final seats = [
        for (var i = 0; i < n; i++)
          () {
            final x = i * 40.0, y = jsRound(math.pow(i - 3, 2) * 2.4).toDouble();
            final fill = i == 3 ? c.accent : cmix(c.ink, .28, c.bg);
            return Positioned(
              left: x,
              top: y,
              width: 32,
              height: 34,
              child: Part(
                'sv-seat$i',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: 3,
                    top: 0,
                    child: _box(26, 22, fill, const BorderRadius.only(topLeft: Radius.circular(9), topRight: Radius.circular(9), bottomLeft: Radius.circular(4), bottomRight: Radius.circular(4))),
                  ),
                  Positioned(
                    left: 0,
                    top: 20,
                    child: ColorFiltered(colorFilter: CssFilter.brightnessSaturate(.88, 1), child: _box(32, 12, fill, BorderRadius.circular(5))),
                  ),
                ]),
              ),
            );
          }(),
      ];
      final art = Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: 272, height: 58, child: Stack(clipBehavior: Clip.none, children: seats)),
        const SizedBox(height: 18),
        Part('sv-sale', child: Line(c.a.sale ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.accent, height: 1, ls: .04))),
      ]);
      return _col(c, art, pre: 'sv', size: 50, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 7; i++) Tk('sv-seat$i', const [Kf(o: 0, t: Tf(y: 12, s: .9)), Kf(o: 1, t: Tf())], spring: Spring.soft, delay: i * 55),
      _fadeUp('sv-sale', 420, 300, 6),
      ..._nameIn('sv', 520),
    ],
  ),

  // 9 — Marquee ----------------------------------------------------------------
  SplashDef(
    id: 'evt-marquee',
    cat: 'events',
    sub: 'theatre',
    name: 'Marquee',
    line: 'A rounded theatre sign frame settles in and the name lights up inside it letter by letter, softly glowing.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lampwick', 'tagline': 'Shows tonight and every night', 'mark': 'star', 'bg': '#1a1424', 'ink': '#fff6e2', 'accent': '#ffc35c', 'homeBg': '#fbf9f4', 'homeInk': '#1a1424'},
    build: (c) {
      final l = _letters(c);
      final word = SplashFonts.wordGrotesk(c.ink, size: 42).copyWith(shadows: cssTextShadows([(0, 0, 14, cmix(c.accent, .45, transparent))]));
      // border 3, padding 16 30, radius 22; box-shadow: an outer glow, then
      // two inset rings inside the border (6 px of bg over 7 px of accent
      // at 40 %: a 1 px line) — the first listed on top.
      final sign = DecoratedBox(
        decoration: BoxDecoration(
          color: cmix(c.accent, .09, c.bg),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.accent, width: 3),
          boxShadow: [cssShadow(0, 0, 22, cmix(c.accent, .3, transparent))],
        ),
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Stack(children: [
            Positioned.fill(child: InsetShadow(color: cmix(c.accent, .4, transparent), spread: 7, radius: 19)),
            Positioned.fill(child: InsetShadow(color: c.bg, spread: 6, radius: 19)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
              // data-role="name": zoomed inside the sign (padding 30 + border 3 a side).
              child: _PadZoom(
                pad: 66,
                active: c.a.brand != 'Lampwick',
                child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < l.length; i++) Part('mq-l$i', child: Line(l[i], word))]),
              ),
            ),
          ]),
        ),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('mq-mark', child: c.mark(size: 46, color: c.accent)),
          const SizedBox(height: 18),
          Part('mq-sign', child: sign),
          const SizedBox(height: 10),
          Part('mq-tagline', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _letters(c).length;
      final d = _step(n, 260);
      return [
        _fadeUp('mq-mark', 0, 300, 8),
        Tk('mq-sign', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 60),
        // Each letter warms on once, slowly (no blink).
        for (var i = 0; i < n; i++) Tk('mq-l$i', const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 300 + i * d),
        _fadeUp('mq-tagline', 300 + (n - 1) * d + 60, 300, 6),
      ];
    },
  ),

  // ===================== EVENT PLANNING =======================================

  // 10 — Invite Envelope -------------------------------------------------------
  SplashDef(
    id: 'evt-invite-envelope',
    cat: 'events',
    sub: 'eventplan',
    name: 'Invite Envelope',
    line: "An envelope's flap swings open and an invitation card carrying the logo slides up out of it.",
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Dearguest', 'tagline': 'Invite, plan, gather', 'mark': 'heart', 'bg': '#f7efe6', 'ink': '#2e2420', 'accent': '#b8506f', 'homeBg': '#fffaf5', 'homeInk': '#2e2420'},
    build: (c) {
      final paper = cmix(c.accent, .78, c.bg);
      // color-mix(in srgb, accent 62%, #000 10%): the shares sum to 72 %, so
      // the mix is 62 : 10 at alpha .72.
      final back = cmix2(c.accent, .62, _black, .10);
      final r8 = BorderRadius.circular(8);
      final env = SizedBox(
        width: 220,
        height: 200,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 0, right: 0, bottom: 0, height: 136, child: DecoratedBox(decoration: BoxDecoration(color: back, borderRadius: r8))),
          Positioned(
            left: 0,
            right: 0,
            top: 64,
            height: 76,
            child: Part(
              'ie-flap',
              origin: Alignment.topCenter,
              child: ShapeClip(ClipPoly.pct(const [(0, 0), (1, 0), (.5, 1)]), child: ColoredBox(color: cmix(c.accent, .88, _black), child: const SizedBox.expand())),
            ),
          ),
          // The card's window: left/right −20, top −60, bottom 0, inset(0).
          Positioned(
            left: -20,
            right: -20,
            top: -60,
            bottom: 0,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 40,
                  top: 60 + 142,
                  width: 180,
                  height: 118,
                  child: Part(
                    'ie-card',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: const Color(0xFFFFFDF9), borderRadius: BorderRadius.circular(6), boxShadow: [cssShadow(0, 4, 14, const Color.fromRGBO(0, 0, 0, .12))]),
                      child: Center(child: c.mark(size: 58, color: c.accent)),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 136,
            child: ShapeClip(
              ClipPoly.pct(const [(0, 0), (.5, .56), (1, 0), (1, 1), (0, 1)]),
              child: DecoratedBox(decoration: BoxDecoration(color: paper, borderRadius: r8)),
            ),
          ),
        ]),
      );
      // `perspective: 700px` on the envelope (origin its centre).
      final art = Part('ie-env', child: Perspective(depth: 700, child: env));
      return _col(c, art, pre: 'ie', size: 48, gap: 26);
    },
    intro: (c) => [
      _fadeUp('ie-env', 0, 320, 12),
      Tk('ie-flap', const [Kf(t: Tf(rotX: 0)), Kf(t: Tf(rotX: 180))], dur: 420, ease: Ease.inOut, delay: 180),
      Tk('ie-card', const [Kf(t: Tf(y: 0)), Kf(t: Tf(y: -130))], dur: 480, ease: Ease.out, delay: 440),
      ..._nameIn('ie', 580),
    ],
  ),
];
