// Finance splashes A (variants/fin-a.js) — banks and neobanks.
// Banks: trust and calm — ease-out only, no bounce, no red, never a balance,
// a name or a card number. Neobanks may use one gentle spring.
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

// ---- Local helpers (the fin-a.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);

Color _rgba(int r, int g, int b, double a) => Color.fromRGBO(r, g, b, a);
Color _wa(double a) => _rgba(255, 255, 255, a);

/// fin-a.js `fadeUp(c, el, delay, dur = 320, dy = 10)`.
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// fin-a.js `fadeIn(c, el, delay, dur = 300)`.
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// fin-a.js `blurIn(c, el, delay, dur = 360, dy = 10)`.
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 10]) => Moves.blurIn(part, delay, dur, dy);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// fin-a.js `title(c, cls, size, gap, extra)`: the name over the tagline.
/// [style] is the name's style when `extra` changes the face.
Widget _title(SplashCtx c, String cls, double size, {double gap = 12, TextStyle? style}) => Column(mainAxisSize: MainAxisSize.min, children: [
      Part('$cls-word', child: Line(c.a.brand, style ?? SplashFonts.word(c.ink, size: size))),
      SizedBox(height: gap),
      Part('$cls-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]);

/// `.sp-center > .sp-col` with [gap]: a composition over the title.
Widget _centerCol(double gap, Widget top, Widget bottom) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [top, SizedBox(height: gap), bottom]),
    );

/// A rounded box (`border-radius`).
Widget _box(Color color, double r, {List<BoxShadow>? shadow, Widget? child}) => DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r), boxShadow: shadow),
      child: child,
    );

// ---- Vault dial ---------------------------------------------------------------

const double _vdC = 115;

/// The 48 dial ticks (static).
final List<SvgShape> _vdTicks = () {
  return [
    for (var i = 0; i < 48; i++)
      () {
        final a = (i / 48) * math.pi * 2, big = i % 12 == 0, r0 = big ? 74.0 : 78.0, r1 = 84.0;
        final d = 'M${toFixed(_vdC + math.sin(a) * r0)} ${toFixed(_vdC - math.cos(a) * r0)}L${toFixed(_vdC + math.sin(a) * r1)} ${toFixed(_vdC - math.cos(a) * r1)}';
        return (d, big);
      }(),
  ].map((e) => SvgShape.path(e.$1, width: e.$2 ? 2.4 : 1.4, opacity: e.$2 ? .9 : .5, stroke: const Color(0xFF000000))).toList();
}();

// ---- Guilloche bloom ----------------------------------------------------------

/// The nine rosette curves (viewBox −130 … 130), 720 segments each.
final List<Path> _gbPaths = () {
  Path curve(double Function(double) fn) {
    const n = 720;
    final p = Path();
    for (var i = 0; i <= n; i++) {
      final t = (i / n) * math.pi * 2, r = fn(t);
      final x = toFixed(math.sin(t) * r, 2), y = toFixed(-math.cos(t) * r, 2);
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    return p..close();
  }

  return [
    for (final k in [0, 1, 2, 3]) curve((t) => 104 + 12 * math.sin(24 * t + (k * math.pi) / 2)),
    for (final k in [0, 1, 2, 3, 4]) curve((t) => 70 + 20 * math.cos(9 * t + (k * 2 * math.pi) / 45)),
  ];
}();

/// Rosette curve [i] drawn on to [draw] (SVG default butt caps and miter
/// joins; the outer four .9 wide at .7, the inner five 1 wide at .55).
Widget _gbCurve(int i, Color color, double draw) {
  final outer = i < 4;
  return SvgPaint(
    viewBox: const Rect.fromLTWH(-130, -130, 260, 260),
    draw: draw,
    shapes: [SvgShape.fromPath(_gbPaths[i], stroke: color, width: outer ? .9 : 1, opacity: outer ? .7 : .55, cap: StrokeCap.butt, join: StrokeJoin.miter)],
  );
}

// ---- Shield seal --------------------------------------------------------------

const _ssShield = 'M60 6 110 24v40c0 36-22 60-50 70C32 124 10 100 10 64V24z';
final String _ssWave = () {
  final b = StringBuffer('M-120 0');
  for (var i = 0; i < 12; i++) {
    b.write(i > 0 ? ' t30 0' : ' q15 -6 30 0');
  }
  b.write(' V180 H-120 Z');
  return b.toString();
}();
final Path _ssClip = parseSvgPath(_ssShield);

final List<SplashDef> financeA = [
  // ===================== BANKS ================================================

  // 1 — Vault dial: a vault wheel turns three-quarters round and stops softly;
  // four bolts retract and the mark shows in its hub.
  SplashDef(
    id: 'fin-vault-dial',
    cat: 'finance',
    sub: 'bank',
    name: 'Vault dial',
    line: 'A vault wheel turns three-quarters round and stops softly; four bolts retract and the mark shows in its hub.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Keystone Trust', 'tagline': 'Your savings, safely kept', 'mark': 'shield', 'bg': '#0f2238', 'ink': '#f4efe4', 'accent': '#c9a96e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 230, 230);
      final ticks = [for (final s in _vdTicks) SvgShape.path(s.d!, stroke: c.accent, width: s.width, opacity: s.opacity)];
      // The ring starts at 12 o'clock (circle r 94 turned −90°) and runs clockwise.
      final ring = SvgShape.circle(_vdC, _vdC, 94, start: -90, stroke: c.accent, width: 3);
      final wheel = <SvgShape>[
        SvgShape.circle(_vdC, _vdC, 36, stroke: c.accent, width: 3),
        for (final a in const [0.0, 120.0, 240.0]) ...() {
          final r = a * math.pi / 180;
          Offset at(double d) => Offset(_vdC + math.sin(r) * d, _vdC - math.cos(r) * d);
          final p0 = at(38), p1 = at(62), q = at(66);
          return [
            SvgShape.path('M${p0.dx} ${p0.dy}L${p1.dx} ${p1.dy}', stroke: c.accent, width: 5),
            SvgShape.circle(q.dx, q.dy, 7, fill: c.accent),
          ];
        }(),
      ];
      return _centerCol(
        30,
        SizedBox(
          width: 230,
          height: 230,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 4; i++)
              Positioned.fill(
                child: Transform.rotate(
                  angle: (45 + i * 90) * math.pi / 180,
                  child: Stack(clipBehavior: Clip.none, children: [
                    _at(_vdC - 5, 2, 10, 20, Part('vd-bolt$i', child: _box(c.accent, 5))),
                  ]),
                ),
              ),
            Positioned.fill(child: Part.builder('vd-ring', builder: (_, v) => SvgPaint(shapes: [ring], viewBox: vb, draw: v.draw))),
            Positioned.fill(child: Part('vd-ticks', child: SvgPaint(shapes: ticks, viewBox: vb))),
            Positioned.fill(child: Part('vd-wheel', child: SvgPaint(shapes: wheel, viewBox: vb))),
            _at(_vdC - 22, _vdC - 22, 44, 44, Part('vd-mark', child: c.mark(size: 44))),
          ]),
        ),
        _title(c, 'vd', 40),
      );
    },
    intro: (c) => [
      Moves.draw('vd-ring', 0, 480, Ease.out),
      _fadeIn('vd-ticks', 80, 360),
      _fadeIn('vd-wheel', 30, 220),
      Tk('vd-wheel', const [Kf(t: Tf(rot: -270)), Kf(t: Tf())], dur: 820, ease: Ease.out, delay: 30),
      for (var i = 0; i < 4; i++)
        Tk('vd-bolt$i', const [
          Kf(o: 0, t: Tf(y: -6), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .3),
          Kf(o: 1, t: Tf(), off: .68, ease: Ease.inOut),
          Kf(o: 0, t: Tf(y: 16), off: 1),
        ], dur: 820, ease: Ease.linear, delay: 60 + i * 20),
      Tk('vd-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 640),
      _blurIn('vd-word', 600, 360),
      _fadeUp('vd-tag', 700, 280, 6),
    ],
  ),

  // 2 — Ledger rule: hairlines draw like ruled ledger paper; the name is
  // inked along the baseline from left to right.
  SplashDef(
    id: 'fin-ledger-rule',
    cat: 'finance',
    sub: 'bank',
    name: 'Ledger rule',
    line: 'Hairlines draw like ruled ledger paper; the name is inked along the baseline from left to right.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fairholm', 'tagline': 'Banking, kept in good order', 'mark': 'book', 'bg': '#f4f0e6', 'ink': '#1b2838', 'accent': '#3d6a96'},
    build: (c) {
      const w = 320.0, rows = [20.0, 72.0, 124.0, 176.0, 228.0], base = 124.0;
      return Center(
        child: SizedBox(
          width: w,
          height: 248,
          child: Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < rows.length; i++)
              _at(0, rows[i], w, 1,
                  Part('lr-rule$i', origin: Alignment.centerLeft, child: ColoredBox(color: cmix(c.accent, i == 2 ? 0 : .3, transparent)))),
            for (final (i, x) in const [28.0, 32.0, w - 33, w - 29].indexed)
              _at(x, 0, 1, 248, Part('lr-v$i', origin: Alignment.topCenter, child: ColoredBox(color: cmix(c.accent, .38, transparent)))),
            _at(46, base, w - 92, 1.5, Part('lr-base', origin: Alignment.centerLeft, child: ColoredBox(color: c.accent))),
            Positioned(
              left: 0,
              right: 0,
              top: base - 45,
              child: Part('lr-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52, weight: FontWeight.w500))),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: base + 18,
              child: Part('lr-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, ls: .02))),
            ),
          ]),
        ),
      );
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) Tk('lr-rule$i', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 520, ease: Ease.out, delay: i * 45),
      for (var i = 0; i < 4; i++) Tk('lr-v$i', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 560, ease: Ease.out, delay: 80 + (i % 2) * 40),
      Tk('lr-base', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 560, ease: Ease.cb(.45, 0, .25, 1), delay: 300),
      Tk('lr-word', [Kf(clip: ClipInset.pct(-.2, 1, -.3, 0)), Kf(clip: ClipInset.pct(-.2, 0, -.3, 0))], dur: 600, ease: Ease.cb(.45, 0, .25, 1), delay: 300),
      _fadeIn('lr-word', 300, 120),
      _fadeUp('lr-tag', 700, 280, 4),
    ],
  ),

  // 3 — Column rise: two steps lay down, three classical pillars grow from
  // them, and a pediment caps them into the logo.
  SplashDef(
    id: 'fin-column-rise',
    cat: 'finance',
    sub: 'bank',
    name: 'Column rise',
    line: 'Two steps lay down, three classical pillars grow from them, and a pediment caps them into the logo.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Calder & Rowe', 'tagline': 'Private banking, built to last', 'mark': 'monogram', 'bg': '#14352c', 'ink': '#f3ecdc', 'accent': '#d4bd8f'},
    build: (c) {
      // The SVG (viewBox 132 × 122) at 150 × 139: drawn in its own units and
      // scaled (meet), so every transform is in user units like the HTML.
      Widget rect(String part, double x, double y, double w, double h, Alignment origin) => _at(x, y, w, h, Part(part, origin: origin, child: _box(c.accent, 2)));
      return _centerCol(
        30,
        SizedBox(
          width: 150,
          height: 139,
          child: FittedBox(
            child: SizedBox(
              width: 132,
              height: 122,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: Part('cr-ped', child: SvgPaint(shapes: [SvgShape.path('M8 34 66 6l58 28z', fill: c.accent)], viewBox: const Rect.fromLTWH(0, 0, 132, 122))),
                ),
                rect('cr-arch', 12, 38, 108, 8, Alignment.center),
                for (final (i, x) in const [24.0, 58.0, 92.0].indexed) rect('cr-pil$i', x, 50, 16, 54, Alignment.bottomCenter),
                rect('cr-step0', 14, 107, 104, 6, Alignment.center),
                rect('cr-step1', 6, 116, 120, 6, Alignment.center),
              ]),
            ),
          ),
        ),
        _title(c, 'cr', 40),
      );
    },
    intro: (c) => [
      // `$$('.cr-step').reverse()`: the lower step first.
      for (final (i, s) in const ['cr-step1', 'cr-step0'].indexed) Tk(s, const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 380, ease: Ease.out, delay: i * 60),
      for (var i = 0; i < 3; i++) Tk('cr-pil$i', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 440, ease: Ease.out, delay: 140 + const [40, 0, 80][i]),
      Tk('cr-arch', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 300, ease: Ease.out, delay: 460),
      Tk('cr-ped', const [Kf(o: 0, t: Tf(y: -12)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 560),
      _blurIn('cr-word', 620, 340),
      _fadeUp('cr-tag', 720, 280, 6),
    ],
  ),

  // 4 — Shield seal: a shield outline draws, then fills from the bottom like
  // a rising liquid level; a check settles inside.
  SplashDef(
    id: 'fin-shield-seal',
    cat: 'finance',
    sub: 'bank',
    name: 'Shield seal',
    line: 'A shield outline draws, then fills from the bottom like a rising liquid level; a check settles inside.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Wardell', 'tagline': 'Banking that has your back', 'mark': 'shield', 'bg': '#eef2f7', 'ink': '#0e2340', 'accent': '#1d5bb8'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 120, 140);
      // The wave spans x −120 … 240, y −6 … 180 in the SVG's units.
      const wb = Rect.fromLTWH(-120, -10, 360, 190);
      return _centerCol(
        30,
        SizedBox(
          width: 132,
          height: 154,
          child: FittedBox(
            child: SizedBox(
              width: 120,
              height: 140,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                  child: ShapeClip(
                    ClipSvg(_ssClip),
                    child: Stack(clipBehavior: Clip.none, children: [
                      _at(wb.left, wb.top, wb.width, wb.height,
                          Part('ss-rise', child: Part('ss-wave', child: SvgPaint(shapes: [SvgShape.path(_ssWave, fill: c.accent)], viewBox: wb)))),
                    ]),
                  ),
                ),
                Positioned.fill(
                  child: Part.builder('ss-line', builder: (_, v) => SvgPaint(shapes: [SvgShape.path(_ssShield, stroke: c.accent, width: 4)], viewBox: vb, draw: v.draw)),
                ),
                Positioned.fill(
                  child: Part.builder('ss-check', builder: (_, v) => SvgPaint(shapes: const [SvgShape.path('M38 70l15 15 30-31', stroke: _white, width: 7)], viewBox: vb, draw: v.draw)),
                ),
              ]),
            ),
          ),
        ),
        _title(c, 'ss', 44),
      );
    },
    intro: (c) => [
      Moves.draw('ss-line', 0, 520, Ease.inOut),
      Tk('ss-rise', const [Kf(t: Tf(y: 148)), Kf(t: Tf(y: -8))], dur: 560, ease: Ease.cb(.33, 0, .2, 1), delay: 300),
      Tk('ss-wave', const [Kf(t: Tf()), Kf(t: Tf(x: -60))], dur: 560, ease: Ease.out, delay: 300),
      Moves.draw('ss-check', 720, 240, Ease.out),
      _blurIn('ss-word', 600, 360),
      _fadeUp('ss-tag', 700, 280, 6),
    ],
  ),

  // 5 — Guilloche bloom: banknote-style guilloche lines spin out into a
  // rosette behind a round medallion holding the mark.
  SplashDef(
    id: 'fin-guilloche',
    cat: 'finance',
    sub: 'bank',
    name: 'Guilloche bloom',
    line: 'Banknote-style guilloche lines spin out into a rosette behind a round medallion holding the mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Ashcombe', 'tagline': 'A bank for generations', 'mark': 'monogram', 'bg': '#f3f0e7', 'ink': '#1f3329', 'accent': '#3f6f58'},
    build: (c) => _centerCol(
      22,
      SizedBox(
        width: 260,
        height: 260,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('gb-rose',
                child: Stack(clipBehavior: Clip.none, children: [
                  for (var i = 0; i < _gbPaths.length; i++)
                    Positioned.fill(child: Part.builder('gb-p$i', builder: (_, v) => _gbCurve(i, c.accent, v.draw))),
                ])),
          ),
          _at(
            82,
            82,
            96,
            96,
            Part('gb-medal',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.bg,
                    shape: BoxShape.circle,
                    // CSS lists the top shadow first; Flutter paints in order.
                    boxShadow: [
                      BoxShadow(spreadRadius: 7, color: cmix(c.accent, .6, transparent)),
                      BoxShadow(spreadRadius: 6, color: c.bg),
                      BoxShadow(spreadRadius: 1.5, color: c.ink),
                    ],
                  ),
                  child: Center(child: c.mark(size: 58)),
                )),
          ),
        ]),
      ),
      _title(c, 'gb', 44),
    ),
    intro: (c) => [
      Tk('gb-rose', const [Kf(t: Tf(rot: -50, s: .86)), Kf(t: Tf())], dur: 900, ease: Ease.out),
      for (var i = 0; i < 9; i++) Moves.draw('gb-p$i', (i < 4 ? 0 : 60) + (i % 4) * 50, 620, Ease.out),
      Tk('gb-medal', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 500),
      _blurIn('gb-word', 620, 340),
      _fadeUp('gb-tag', 720, 280, 6),
    ],
  ),

  // 6 — Monogram emboss: a blind emboss — a soft light sweeps across and
  // raises the monogram from the paper, then its colour fills in.
  SplashDef(
    id: 'fin-emboss',
    cat: 'finance',
    sub: 'bank',
    name: 'Monogram emboss',
    line: 'A blind emboss: a soft light sweeps across and raises the monogram from the paper, then its colour fills in.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hartwell', 'tagline': 'Private banking, quietly done', 'mark': 'monogram', 'bg': '#e8e3da', 'ink': '#2b2621', 'accent': '#33415c'},
    build: (c) {
      final l = c.a.brand.trim().isEmpty ? '' : c.a.brand.trim()[0].toUpperCase();
      Widget letter(Color color, [List<Shadow>? shadows]) =>
          Center(child: Text(l, style: SplashFonts.display(size: 72, weight: FontWeight.w500, color: color, height: 1).copyWith(shadows: shadows)));
      final brown = _rgba(60, 45, 30, 1);
      return _centerCol(
        34,
        SizedBox(
          width: 128,
          height: 128,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part('me-relief',
                  child: _box(
                    c.bg,
                    34,
                    shadow: [cssShadow(5, 6, 12, brown.withValues(alpha: .24)), cssShadow(-4, -4, 8, _wa(.8))],
                    child: Stack(fit: StackFit.expand, children: [
                      InsetShadow(x: 1, y: 1, color: _wa(.7), radius: 34),
                      letter(c.bg, cssTextShadows([(-1.5, -1.5, 1, _wa(.9)), (1.5, 1.5, 2, brown.withValues(alpha: .35))])),
                    ]),
                  )),
            ),
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(34),
                child: Stack(clipBehavior: Clip.none, children: [
                  _at(
                    0,
                    -40,
                    56,
                    208,
                    Part('me-light', child: DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(90, const Size(56, 208), [_wa(0), _wa(.3), _wa(0)])))),
                  ),
                ]),
              ),
            ),
            Positioned.fill(
              child: Part('me-ink', child: _box(c.accent, 34, shadow: [cssShadow(0, 12, 26, _rgba(30, 35, 50, .22))], child: letter(const Color(0xFFF4EFE6)))),
            ),
          ]),
        ),
        _title(c, 'me', 42),
      );
    },
    intro: (c) => [
      Tk(
          'me-relief',
          [
            Kf(clip: ClipPoly.pct(const [(-.6, -.25), (-.25, -.25), (-.55, 1.25), (-.6, 1.25)])),
            Kf(clip: ClipPoly.pct(const [(-.6, -.25), (1.6, -.25), (1.3, 1.25), (-.6, 1.25)])),
          ],
          dur: 560,
          ease: Ease.cb(.45, 0, .25, 1),
          delay: 20),
      _fadeIn('me-relief', 20, 120),
      Tk('me-light', const [
        Kf(t: Tf(x: -150, rot: 18), o: 0, off: 0, ease: Ease.linear),
        Kf(t: Tf(x: -90, rot: 18), o: 1, off: .15, ease: Ease.linear),
        Kf(t: Tf(x: 150, rot: 18), o: 1, off: .85, ease: Ease.linear),
        Kf(t: Tf(x: 210, rot: 18), o: 0, off: 1),
      ], dur: 640, ease: Ease.linear, delay: 20),
      Tk('me-ink', const [Kf(o: 0), Kf(o: 1)], dur: 320, ease: Ease.out, delay: 580),
      _blurIn('me-word', 620, 340),
      _fadeUp('me-tag', 720, 280, 6),
    ],
  ),

  // ===================== NEOBANKS =============================================

  // 7 — Card drop: a card falls in, tilts back flat on a soft spring, and a
  // specular shine sweeps across it.
  SplashDef(
    id: 'fin-card-drop',
    cat: 'finance',
    sub: 'neobank',
    name: 'Card drop',
    line: 'A card falls in, tilts back flat on a soft spring, and a specular shine sweeps across it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Lumo', 'tagline': 'Money that moves with you', 'mark': 'spark', 'bg': '#0f0f14', 'ink': '#ffffff', 'accent': '#9b8cff'},
    build: (c) {
      const size = Size(248, 156);
      final card = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: cssLinear(135, size, [c.accent, cmix(c.accent, .45, const Color(0xFF1A1446))]),
          boxShadow: [cssShadow(0, 18, 40, _rgba(0, 0, 0, .45))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: InsetShadow(spread: 1, color: _wa(.14), radius: 20)),
            Positioned(left: 20, top: 18, child: c.mark(size: 30, color: _white)),
            _at(
              206,
              22,
              22,
              22,
              SvgPaint(
                width: 22,
                height: 22,
                viewBox: const Rect.fromLTWH(0, 0, 24, 24),
                shapes: [SvgShape.path('M8 6c3 3.5 3 8.5 0 12M12.5 3.5c4.5 5 4.5 12 0 17M4 9c1.5 1.8 1.5 4.2 0 6', stroke: _wa(.75), width: 2)],
              ),
            ),
            _at(
              20,
              68,
              40,
              30,
              DecoratedBox(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(7), gradient: cssLinear(135, const Size(40, 30), [_wa(.55), _wa(.25)])),
                child: InsetShadow(spread: 1, color: _wa(.25), radius: 7),
              ),
            ),
            _at(20, 130, 84, 6, _box(_wa(.35), 3)),
            _at(194, 130, 34, 6, _box(_wa(.35), 3)),
            _at(0, -40, 70, 240,
                Part('cd-shine', child: DecoratedBox(decoration: BoxDecoration(gradient: cssLinear(90, const Size(70, 240), [_wa(0), _wa(.28), _wa(0)]))))),
          ]),
        ),
      );
      return _centerCol(
        44,
        SizedBox(
          width: size.width,
          height: size.height,
          child: Stack(clipBehavior: Clip.none, children: [
            _at(24, 154, 200, 24, Part('cd-shadow', child: RadialGlow(colors: [cmix(c.accent, .4, transparent), c.accent.withValues(alpha: 0)]))),
            Positioned.fill(child: Part('cd-fall', child: Part('cd-tilt', origin: Alignment.bottomCenter, child: card))),
          ]),
        ),
        _title(c, 'cd', 48, style: SplashFonts.wordGrotesk(c.ink, size: 48)),
      );
    },
    intro: (c) => [
      Tk('cd-fall', [
        const Kf(o: 0, t: Tf(y: -260), off: 0, ease: Ease.linear),
        Kf(o: 1, t: const Tf(y: -170), off: .3, ease: Ease.cb(.4, 0, .9, .6)),
        const Kf(o: 1, t: Tf(), off: 1),
      ], dur: 380, ease: Ease.linear),
      Tk('cd-tilt', const [Kf(t: Tf(rotX: 32, rot: -7)), Kf(t: Tf())], spring: Spring.soft, delay: 300),
      Tk('cd-shadow', const [Kf(o: 0, t: Tf(sx: .6)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 260),
      Tk('cd-shine', const [Kf(t: Tf(x: -160, rot: 20)), Kf(t: Tf(x: 320, rot: 20))], dur: 460, ease: Ease.inOut, delay: 500),
      _blurIn('cd-word', 580, 360),
      _fadeUp('cd-tag', 680, 280, 6),
    ],
  ),

  // 8 — Card fan: three cards fan out from a stack, fold back into one, and
  // the last card squares up into the logo tile.
  SplashDef(
    id: 'fin-card-fan',
    cat: 'finance',
    sub: 'neobank',
    name: 'Card fan',
    line: 'Three cards fan out from a stack, fold back into one, and the last card squares up into the logo tile.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tandem', 'tagline': 'Shared money, sorted', 'mark': 'knot', 'bg': '#eceefe', 'ink': '#15173d', 'accent': '#4a4ee8'},
    build: (c) {
      final fills = [c.ink, cmix(c.accent, .45, _white), c.accent];
      Widget card(int i) => _at(
            75,
            27,
            150,
            96,
            Part('cf-card$i',
                child: _box(
                  fills[i],
                  14,
                  shadow: [cssShadow(0, 10, 24, _rgba(21, 23, 61, .18))],
                  child: Stack(clipBehavior: Clip.none, children: [
                    _at(14, 14, 26, 20, _box(_wa(i == 1 ? .7 : .38), 5)),
                    _at(14, 77, 60, 5, _box(_wa(i == 1 ? .8 : .35), 3)),
                  ]),
                )),
          );
      return _centerCol(
        24,
        SizedBox(
          width: 300,
          height: 150,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('cf-cards', child: Stack(clipBehavior: Clip.none, children: [for (var i = 0; i < 3; i++) card(i)]))),
            _at(
              98,
              23,
              104,
              104,
              Part('cf-tile',
                  child: _box(c.accent, 28,
                      shadow: [cssShadow(0, 14, 30, cmix(c.accent, .38, transparent))],
                      child: Center(child: Part('cf-mark', child: c.mark(size: 62, color: _white))))),
            ),
          ]),
        ),
        _title(c, 'cf', 46, style: SplashFonts.wordSans(c.ink, size: 46)),
      );
    },
    intro: (c) {
      const fan = [Tf(x: -62, y: 8, rot: -16), Tf(y: -12), Tf(x: 62, y: 8, rot: 16)];
      const k = .693;
      return [
        for (var i = 0; i < 3; i++)
          Tk('cf-card$i', [
            const Kf(o: 0, t: Tf(y: 18), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf.none, off: .18, ease: Ease.cb(.34, 1.25, .64, 1)),
            Kf(o: 1, t: fan[i], off: .52),
            Kf(o: 1, t: fan[i], off: .6, ease: Ease.inOut),
            const Kf(o: 1, t: Tf(s: k), off: 1),
          ], dur: 820, ease: Ease.linear, delay: i * 20),
        Tk('cf-cards', const [Kf(o: 1), Kf(o: 0)], dur: 60, ease: Ease.linear, delay: 850),
        Tk('cf-tile', const [Kf(o: 0), Kf(o: 1)], dur: 60, ease: Ease.linear, delay: 800),
        Tk('cf-tile', const [
          Kf(clip: ClipInset(Len(18.75), Len(0), Len(18.75), Len(0), radius: 10)),
          Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 28)),
        ], dur: 180, ease: Ease.out, delay: 820),
        _fadeIn('cf-mark', 820, 160),
        _blurIn('cf-word', 620, 360),
        _fadeUp('cf-tag', 700, 280, 6),
      ];
    },
  ),

  // 9 — Colour wipe: the brand colour wipes up the full screen; the logo tile
  // pops 1 → 1.04 → 1 and the name follows.
  SplashDef(
    id: 'fin-colour-wipe',
    cat: 'finance',
    sub: 'neobank',
    name: 'Colour wipe',
    line: 'The brand colour wipes up the full screen; the logo tile pops 1 → 1.04 → 1 and the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Brisk', 'tagline': 'Banking at the speed of now', 'mark': 'monogram', 'bg': '#f4f3ee', 'ink': '#ffffff', 'accent': '#2a3cf0', 'muted': '#ffffff'},
    build: (c) => Stack(fit: StackFit.expand, children: [
      Positioned.fill(child: ClipRect(child: Part('cw-wipe', child: ColoredBox(color: c.accent)))),
      Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('cw-logo',
              child: SizedBox(
                width: 96,
                height: 96,
                child: _box(_white, 28, shadow: [cssShadow(0, 16, 36, _rgba(8, 12, 80, .3))], child: Center(child: c.mark(size: 60, color: c.accent))),
              )),
          const SizedBox(height: 26),
          Part('cw-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(_white, size: 52))),
          const SizedBox(height: 12),
          Part('cw-tag', child: Line(c.a.tagline, SplashFonts.tag(const Color(0xFFE4E7FF)))),
        ]),
      ),
    ]),
    intro: (c) => [
      Tk('cw-wipe', const [Kf(t: Tf(yp: 1)), Kf(t: Tf())], dur: 480, ease: Ease.drawer),
      Tk('cw-logo', const [
        Kf(o: 0, t: Tf(s: .8), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1.04), off: .6, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 460, ease: Ease.linear, delay: 340),
      _fadeUp('cw-word', 560, 360, 12),
      _fadeUp('cw-tag', 660, 300, 6),
    ],
  ),

  // 10 — Pocket tiles: nine rounded pocket tiles slide into a grid; the
  // centre one glows, takes the brand colour and becomes the logo.
  SplashDef(
    id: 'fin-pocket-tiles',
    cat: 'finance',
    sub: 'neobank',
    name: 'Pocket tiles',
    line: 'Nine rounded pocket tiles slide into a grid; the centre one glows, takes the brand colour and becomes the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Jarful', 'tagline': 'A pocket for every plan', 'mark': 'check', 'bg': '#fff4ea', 'ink': '#2a1a10', 'accent': '#e0601c'},
    build: (c) {
      final tint = _ptTint(c);
      return StageBox(children: [
        for (var i = 0; i < 9; i++)
          if (i != 4)
            _at(
              _ptX0 + (i % 3) * (_ptT + _ptG),
              _ptY0 + (i ~/ 3) * (_ptT + _ptG),
              _ptT,
              _ptT,
              Part('pt-tile$i',
                  child: _box(
                    tint[(i * 2) % 3],
                    20,
                    child: Stack(clipBehavior: Clip.none, children: [
                      _at(12, 12, 24, 5, _box(cmix(c.ink, .22, transparent), 3)),
                      _at(12, 22, 14, 5, _box(cmix(c.ink, .12, transparent), 3)),
                    ]),
                  )),
            ),
        _at(
          _ptLX,
          _ptLY,
          _ptLogo,
          _ptLogo,
          Part('pt-c',
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: -52,
                  top: -52,
                  right: -52,
                  bottom: -52,
                  child: Part('pt-glow', child: RadialGlow(colors: [cmix(c.accent, .34, transparent), c.accent.withValues(alpha: 0)])),
                ),
                Positioned.fill(
                  child: Part.builder('pt-face',
                      builder: (_, v) => _box(v.color ?? tint[0], 24, child: Center(child: Part('pt-mark', child: c.mark(size: 52, color: _white))))),
                ),
              ])),
        ),
        Positioned(left: 0, right: 0, top: 428, child: _title(c, 'pt', 46, style: SplashFonts.wordSans(c.ink, size: 46))),
      ]);
    },
    intro: (c) {
      // `c.pt` in fin-a.js: dy = (Y0 + 120) − (LY + 44) = −76, k = T / LOGO.
      const dy = (_ptY0 + 120) - (_ptLY + 44), k = _ptT / _ptLogo;
      const order = [1, 2, 5, 8, 7, 6, 3, 0];
      return [
        for (var i = 0; i < 9; i++)
          if (i != 4)
            () {
              final d = 40 + order.indexOf(i) * 28, tot = 820 - d;
              return Tk('pt-tile$i', [
                const Kf(o: 0, t: Tf(y: 18), off: 0, ease: Ease.out),
                Kf(o: 1, t: Tf.none, off: 340 / tot),
                Kf(o: 1, t: Tf.none, off: (600 - d) / tot, ease: Ease.exit),
                const Kf(o: 0, t: Tf(s: .9), off: 1),
              ], dur: tot, ease: Ease.linear, delay: d);
            }(),
        Tk('pt-c', const [
          Kf(o: 0, t: Tf(y: dy + 18, s: k), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(y: dy, s: k), off: .4),
          Kf(o: 1, t: Tf(y: dy, s: k), off: .64, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: 1),
        ], dur: 880, ease: Ease.linear),
        _fadeIn('pt-glow', 380, 360),
        // The face's computed colour is a color-mix() result, so the browser
        // interpolates it to the accent in Oklab.
        Tk('pt-face', [Kf(color: _ptTint(c)[0]), Kf(color: c.accent)], dur: 300, ease: Ease.out, delay: 420, oklab: true),
        Tk('pt-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 640),
        _blurIn('pt-word', 620, 360),
        _fadeUp('pt-tag', 700, 280, 6),
      ];
    },
  ),
];

// Pocket tiles layout (fin-a.js build constants).
const double _ptT = 72, _ptG = 12, _ptX0 = 195 - 120, _ptY0 = 164, _ptLogo = 88, _ptLX = 195 - 44, _ptLY = 316;

List<Color> _ptTint(SplashCtx c) => [cmix(c.accent, .18, c.bg), cmix(c.ink, .08, c.bg), cmix(c.accent, .30, c.bg)];
