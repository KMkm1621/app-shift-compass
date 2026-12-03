// Medical & pharmacy splashes D (variants/med-d.js) — lab tests (5) and
// medication reminders (5).
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Medical is calm, warm and practical: one motion beat, then still; no
// shake, no flashing, overshoot ≤ 1.08, no loops.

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

// ---- Local helpers (the med-d.js helpers) -------------------------------------

/// med-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// med-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// med-d.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// med-d.js `blurIn` (default 360 ms, dy 8, blur 6 px).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out for one swing.
const Curve _calm = Cubic(.45, 0, .25, 1);

const Color _white = Color(0xFFFFFFFF);

/// `col(c, art, {pre, size, gap, after})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
Widget _col(SplashCtx c, Widget art, {required String pre, double size = 46, double gap = 28, Widget? after}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ?after,
      ]),
    );

/// `nameIn(c, pre, d)`: the name blurs in (360 ms), the tagline rises 6 px
/// 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// A colour at a stroke / fill opacity.
Color _op(Color c, double o) => c.withValues(alpha: c.a * o);

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, double radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius))));

/// Clock Sweep's twelve ticks (`toFixed(1)` ends, as the HTML writes them).
final String _ticks = List.generate(12, (i) {
  final a = (i / 12) * math.pi * 2;
  final r0 = i % 3 != 0 ? 66.0 : 62.0;
  const r1 = 70.0;
  return 'M${toFixed(88 + math.sin(a) * r0)} ${toFixed(88 - math.cos(a) * r0)}'
      'L${toFixed(88 + math.sin(a) * r1)} ${toFixed(88 - math.cos(a) * r1)}';
}).join();

final List<SplashDef> medicalD = [
  // ===================== LAB TESTS ============================================

  // 1 — Range Band -------------------------------------------------------------
  SplashDef(
    id: 'med-range-band',
    cat: 'medical',
    sub: 'labtests',
    name: 'Range Band',
    line: 'A soft horizontal band draws in from the left and a dot slides along it, stopping inside its middle zone.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Rangewise', 'tagline': 'Lab results, explained simply', 'mark': 'check', 'bg': '#eef3f9', 'ink': '#13243a', 'accent': '#3a6fd8', 'homeBg': '#f7f9fc', 'homeInk': '#13243a'},
    build: (c) {
      final art = SizedBox(
        width: 240,
        height: 40,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: 11,
            child: Part(
              'rb-band',
              child: SizedBox(
                width: 240,
                height: 18,
                child: Stack(children: [
                  _box(240, 18, cmix(c.ink, .12, c.bg), 9),
                  Positioned(left: 84, top: 0, child: _box(76, 18, cmix(c.accent, .34, c.bg), 9)),
                ]),
              ),
            ),
          ),
          Positioned(
            left: 104,
            top: 2,
            child: Part(
              'rb-dot',
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.accent,
                  border: Border.all(color: _white, width: 4),
                  boxShadow: [cssShadow(0, 6, 14, const Color.fromRGBO(19, 36, 58, .55), spread: -8)],
                ),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'rb', size: 46, gap: 34);
    },
    intro: (c) => [
      Tk('rb-band', const [Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 9)), Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 9))],
          dur: 420, ease: Ease.inOut),
      Tk('rb-dot', const [Kf(o: 0, off: 0), Kf(o: 1, off: .3), Kf(o: 1, off: 1)], dur: 520, ease: Ease.out, delay: 160),
      Tk('rb-dot', const [Kf(t: Tf(x: -100)), Kf(t: Tf())], dur: 560, ease: Ease.out, delay: 160),
      ..._nameIn('rb', 460),
    ],
  ),

  // 2 — Report Reveal ----------------------------------------------------------
  SplashDef(
    id: 'med-report-reveal',
    cat: 'medical',
    sub: 'labtests',
    name: 'Report Reveal',
    line: 'A report page opens from the top and its lines appear one by one; the name settles in as its heading.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Paperlab', 'tagline': 'Your report, ready to read', 'mark': 'paper', 'bg': '#eef3f1', 'ink': '#16302a', 'accent': '#2c8a74', 'homeBg': '#f7faf9', 'homeInk': '#16302a'},
    build: (c) {
      // Inner width: 300 − 2 × 28 = 244; the bars are 100 / 84 / 62 % of it.
      Widget bar(int i, double pct) => Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Part('rr-line$i', child: _box(244 * pct, 10, cmix(c.ink, .14, _white), 5)),
          );
      // The page is the name's box (`data-fit-box`): engine.js keeps a long
      // name, and the nowrap tagline, to its inner width (300 − 2 × 28 =
      // 244). Each `Line` is laid out in exactly that room, which sets the
      // app's name smaller as fitName does.
      final page = Container(
        width: 300,
        padding: const EdgeInsets.fromLTRB(28, 30, 28, 30),
        decoration: BoxDecoration(
          color: _white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [cssShadow(0, 18, 36, const Color.fromRGBO(22, 48, 42, .5), spread: -24)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('rr-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 42))),
          const SizedBox(height: 12),
          Part('rr-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
          const SizedBox(height: 18),
          Part('rr-rule', child: _box(44, 4, c.accent, 2)),
          const SizedBox(height: 6),
          SizedBox(
            width: 244,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [bar(0, 1), bar(1, .84), bar(2, .62)]),
          ),
        ]),
      );
      return Center(child: Part('rr-page', child: page));
    },
    intro: (c) => [
      Tk('rr-page', const [
        Kf(o: 0, clip: ClipInset(Len(0), Len(0), Len.pct(1), Len(0), radius: 22)),
        Kf(o: 1, clip: ClipInset(Len(0), Len(0), Len.pct(0), Len(0), radius: 22)),
      ], dur: 440, ease: Ease.out),
      Tk('rr-page', const [Kf(t: Tf(y: 14, s: .97)), Kf(t: Tf())], dur: 420, ease: Ease.out),
      _fadeIn('rr-rule', 160, 260),
      for (var i = 0; i < 3; i++)
        Tk('rr-line$i', const [Kf(clip: ClipInset(Len(0), Len.pct(1), Len(0), Len(0), radius: 5)), Kf(clip: ClipInset(Len(0), Len(0), Len(0), Len(0), radius: 5))],
            dur: 300, ease: Ease.out, delay: 220 + i * 90),
      ..._nameIn('rr', 480),
    ],
  ),

  // 3 — Lens Focus -------------------------------------------------------------
  SplashDef(
    id: 'med-lens-focus',
    cat: 'medical',
    sub: 'labtests',
    name: 'Lens Focus',
    line: 'A round lens settles into place and the logo inside it comes from soft blur to sharp, as if brought into focus.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Clearsample', 'tagline': 'Lab tests you can see clearly', 'mark': 'check', 'bg': '#f3f0fb', 'ink': '#211a44', 'accent': '#6b52e0', 'homeBg': '#faf9fe', 'homeInk': '#211a44'},
    build: (c) {
      final art = Part(
        'lf-lens',
        child: Container(
          width: 156,
          height: 156,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: cmix(c.accent, .12, c.bg),
            border: Border.all(color: cmix(c.accent, .7, c.bg), width: 6),
          ),
          child: Part('lf-mark', child: SizedBox(width: 76, height: 76, child: c.mark(size: 76, color: c.accent))),
        ),
      );
      return _col(c, art, pre: 'lf', size: 46, gap: 28);
    },
    intro: (c) => [
      Tk('lf-lens', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
      Tk('lf-mark', const [Kf(o: 0, blur: 10, t: Tf(s: 1.06)), Kf(o: 1, blur: 0, t: Tf())], dur: 560, ease: Ease.out, delay: 120),
      ..._nameIn('lf', 460),
    ],
  ),

  // 4 — Tube Rack --------------------------------------------------------------
  SplashDef(
    id: 'med-tube-rack',
    cat: 'medical',
    sub: 'labtests',
    name: 'Tube Rack',
    line: 'Three test tubes with accent-coloured liquid slide down into a rack, one after another.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Rackwell', 'tagline': 'Lab tests, booked from home', 'mark': 'check', 'bg': '#e9f5f2', 'ink': '#10302c', 'accent': '#16a088', 'homeBg': '#f5fbf9', 'homeInk': '#10302c'},
    build: (c) {
      final dark = cmix(c.ink, .82, c.bg);
      Widget tube(int i, double x, double lvl) => Positioned(
            left: x,
            top: 0,
            child: Part(
              'tk-tube$i',
              child: SvgPaint(
                viewBox: const Rect.fromLTWH(0, 0, 34, 118),
                width: 34,
                height: 118,
                shapes: [
                  SvgShape.rect(1, 0, 32, 8, rx: 4, fill: c.ink),
                  // No linecap / linejoin in the HTML: SVG's butt / miter.
                  SvgShape.path('M5 10h24v91a12 12 0 0 1-24 0z', fill: _white, stroke: _op(c.ink, .5), width: 2.5, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  SvgShape.path('M6.5 ${toFixed(lvl)}h21v${toFixed(101 - lvl)}a10.5 10.5 0 0 1-21 0z', fill: c.accent),
                ],
              ),
            ),
          );
      final art = SizedBox(
        width: 196,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          tube(0, 30, 58),
          tube(1, 81, 48),
          tube(2, 132, 66),
          Positioned(left: 0, top: 82, child: Part('tk-rack', child: _box(196, 30, dark, 10))),
          // `.tk-feet`: left 14, right 14 (168 wide), an 8 px border each side.
          Positioned(
            left: 14,
            top: 112,
            child: Part(
              'tk-feet',
              child: SizedBox(
                width: 168,
                height: 30,
                child: Stack(children: [
                  Positioned(left: 0, top: 0, child: _box(8, 30, dark, 0)),
                  Positioned(right: 0, top: 0, child: _box(8, 30, dark, 0)),
                ]),
              ),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'tk', size: 46, gap: 26);
    },
    intro: (c) => [
      _fadeIn('tk-rack', 0, 280),
      _fadeIn('tk-feet', 0, 280),
      for (var i = 0; i < 3; i++) Tk('tk-tube$i', const [Kf(o: 0, t: Tf(y: -44)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 80 + i * 110),
      ..._nameIn('tk', 500),
    ],
  ),

  // 5 — Scan Line --------------------------------------------------------------
  SplashDef(
    id: 'med-scan-line',
    cat: 'medical',
    sub: 'labtests',
    name: 'Scan Line',
    line: 'A thin bright line sweeps down once and reveals the logo and the name behind it; the tagline follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Sweeplab', 'tagline': 'Results in, worry out', 'mark': 'spark', 'bg': '#102236', 'ink': '#eef5ff', 'accent': '#5fd0e6', 'homeBg': '#f5f9fc', 'homeInk': '#102236'},
    build: (c) {
      // fitName measures the name with everything that holds only it: the
      // reveal (20 px padding a side) and the beam (30 px past it a side),
      // so a long name keeps to 358 − 100 = 258 px.
      final reveal = Part(
        'sl-reveal',
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Part('sl-mark', child: SizedBox(width: 72, height: 72, child: c.mark(size: 72, color: c.accent))),
            const SizedBox(height: 26),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 258),
              child: Part('sl-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
            ),
          ]),
        ),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            reveal,
            Positioned(
              left: -30,
              right: -30,
              top: 0,
              height: 3,
              child: Part(
                'sl-beam',
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [cssShadow(0, 0, 14, cmix(c.accent, .55, transparent), spread: 2)],
                  ),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Part('sl-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      // `.sl-reveal`'s offsetHeight: 6 + 72 + 26 + the name's line (46, or
      // the size a long name is set to, to fit 258 px) + 8 = 158.
      var size = 46.0;
      if (c.a.brand != 'Sweeplab') {
        final w = SplashFonts.measure(c.a.brand, size: 46, weight: FontWeight.w600, ls: -.02);
        if (w > 258) size = 46 * 258 / w;
      }
      final h = 6 + 72 + 26 + size + 8;
      return [
        Tk('sl-reveal', [Kf(clip: ClipInset.pct(0, 0, 1, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 620, ease: Ease.inOut),
        // One track for the beam: fade in, sweep down, fade out at the bottom.
        Tk('sl-beam', [
          const Kf(o: 0, t: Tf(y: 0), off: 0),
          const Kf(o: 1, off: .12),
          const Kf(o: 1, off: .82),
          Kf(o: 0, t: Tf(y: h), off: 1),
        ], dur: 620, ease: Ease.inOut),
        Tk('sl-mark', const [Kf(t: Tf(s: .94)), Kf(t: Tf())], dur: 520, ease: Ease.out, delay: 40),
        _fadeUp('sl-tag', 600, 300, 6),
      ];
    },
  ),

  // ===================== MEDICATION REMINDERS =================================

  // 6 — Pillbox Days -----------------------------------------------------------
  SplashDef(
    id: 'med-pillbox-days',
    cat: 'medical',
    sub: 'medreminder',
    name: 'Pillbox Days',
    line: 'Seven pillbox compartments fade in along a row, one per weekday; today’s fills with the accent.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Weekbox', 'tagline': 'Your week of meds, in order', 'mark': 'pill', 'bg': '#f1f5ea', 'ink': '#1f2a14', 'accent': '#5a8f2c', 'homeBg': '#f9fbf5', 'homeInk': '#1f2a14'},
    build: (c) {
      const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
      final label = SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.ink, height: 1);
      Widget cell(int i) => Part(
            'pd-cell$i',
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 38,
                height: 48,
                decoration: BoxDecoration(
                  color: _white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cmix(c.ink, .18, _white), width: 2),
                ),
                // `inset: 3px` inside the 2 px border.
                child: i == 3 ? Padding(padding: const EdgeInsets.all(3), child: Part('pd-fill', child: _box(28, 38, c.accent, 9))) : null,
              ),
              const SizedBox(height: 8),
              Text(days[i], style: label, maxLines: 1, softWrap: false),
            ]),
          );
      final art = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < 7; i++) ...[if (i > 0) const SizedBox(width: 7), cell(i)],
      ]);
      return _col(c, art, pre: 'pd', size: 46, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 7; i++) _fadeUp('pd-cell$i', i * 45, 300, 8),
      Tk('pd-fill', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 340),
      ..._nameIn('pd', 460),
    ],
  ),

  // 7 — Clock Sweep ------------------------------------------------------------
  SplashDef(
    id: 'med-clock-sweep',
    cat: 'medical',
    sub: 'medreminder',
    name: 'Clock Sweep',
    line: 'A clock ring draws once all the way round, with the logo resting at its centre.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Hourdose', 'tagline': 'Reminders right on time', 'mark': 'pill', 'bg': '#1b2440', 'ink': '#f2f4fb', 'accent': '#ffb547', 'homeBg': '#f7f8fc', 'homeInk': '#1b2440'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 176, 176);
      final art = SizedBox(
        width: 176,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('cs-track',
                child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(88, 88, 82, stroke: _op(c.ink, .14), width: 6, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          Positioned.fill(
            child: Part('cs-ticks', child: SvgPaint(viewBox: vb, shapes: [SvgShape.path(_ticks, stroke: _op(c.ink, .45), width: 3)])),
          ),
          Positioned.fill(
            child: Part.builder('cs-ring',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(88, 88, 82, stroke: c.accent, width: 6, start: -90)])),
          ),
          Positioned(left: 56, top: 56, child: Part('cs-mark', child: SizedBox(width: 64, height: 64, child: c.mark(size: 64, color: c.accent)))),
        ]),
      );
      return _col(c, art, pre: 'cs', size: 46, gap: 28);
    },
    intro: (c) => [
      _fadeIn('cs-track', 0, 260),
      _fadeIn('cs-ticks', 60, 300),
      _draw('cs-ring', 80, 700, Ease.inOut),
      Tk('cs-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 200),
      ..._nameIn('cs', 480),
    ],
  ),

  // 8 — Bell Settle ------------------------------------------------------------
  SplashDef(
    id: 'med-bell-settle',
    cat: 'medical',
    sub: 'medreminder',
    name: 'Bell Settle',
    line: 'A reminder bell drops gently into place, swings once to the side and comes to rest — no ringing.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Chimewell', 'tagline': 'A gentle nudge for every dose', 'mark': 'pill', 'bg': '#f7efe6', 'ink': '#2a1c12', 'accent': '#c2622a', 'homeBg': '#fcf8f4', 'homeInk': '#2a1c12'},
    build: (c) {
      final art = Part(
        'bs-drop',
        child: SizedBox(
          width: 120,
          height: 132,
          // `transform-origin: 60px 8px` of the 120 × 132 box.
          child: Part(
            'bs-bell',
            origin: const Alignment(0, 8 / 132 * 2 - 1),
            child: SvgPaint(
              viewBox: const Rect.fromLTWH(0, 0, 120, 132),
              width: 120,
              height: 132,
              shapes: [
                SvgShape.circle(60, 10, 8, fill: c.accent),
                SvgShape.path('M60 16c-24 0-38 18-38 42v24l-12 16h100l-12-16V58c0-24-14-42-38-42z', fill: c.accent),
                SvgShape.path('M34 56c0-14 8-24 20-27', stroke: _op(_white, .45), width: 5),
                SvgShape.path('M46 106a14 14 0 0 0 28 0z', fill: cmix(c.accent, .7, c.ink)),
              ],
            ),
          ),
        ),
      );
      return _col(c, art, pre: 'bs', size: 46, gap: 26);
    },
    intro: (c) => [
      Tk('bs-drop', const [Kf(o: 0, t: Tf(y: -28)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out),
      // One swing: tilted as it lands, out to the other side, back to rest.
      Tk('bs-bell', const [
        Kf(t: Tf(rot: -9), off: 0, ease: _calm),
        Kf(t: Tf(rot: 6), off: .5, ease: Ease.out),
        Kf(t: Tf(rot: 0), off: 1),
      ], dur: 760, ease: Ease.linear, delay: 60),
      ..._nameIn('bs', 480),
    ],
  ),

  // 9 — Dose Check -------------------------------------------------------------
  SplashDef(
    id: 'med-dose-check',
    cat: 'medical',
    sub: 'medreminder',
    name: 'Dose Check',
    line: 'A round pill outline fills with the accent from the centre and a white check strokes in on it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tickdose', 'tagline': 'Taken, ticked, done', 'mark': 'check', 'bg': '#eef1fb', 'ink': '#172038', 'accent': '#4a5fd6', 'homeBg': '#f7f8fd', 'homeInk': '#172038'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 132, 132);
      final art = SizedBox(
        width: 132,
        height: 132,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part.builder('dc-ring',
                // No linecap in the HTML: SVG's butt.
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.circle(66, 66, 62, stroke: c.accent, width: 5, start: -90, cap: StrokeCap.butt, join: StrokeJoin.miter)])),
          ),
          Positioned.fill(child: Part('dc-fill', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)))),
          Positioned.fill(
            child: Part.builder('dc-check',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: const [SvgShape.path('M40 68 58 86 94 48', stroke: _white, width: 11)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'dc', size: 46, gap: 28);
    },
    intro: (c) => [
      _draw('dc-ring', 0, 380, Ease.out),
      Tk('dc-fill', const [Kf(o: 0, t: Tf(s: .4)), Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out, delay: 200),
      _draw('dc-check', 400, 300, Ease.out),
      ..._nameIn('dc', 500),
    ],
  ),

  // 10 — Morning Rise ----------------------------------------------------------
  SplashDef(
    id: 'med-morning-rise',
    cat: 'medical',
    sub: 'medreminder',
    name: 'Morning Rise',
    line: 'A half sun rises over a horizon line, the name follows it up, and the next reminder sits beneath.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {
      'brand': 'Dawndose',
      'tagline': 'Start each day on track',
      'mark': 'sun',
      'sale': 'Morning · 8:00',
      'bg': '#fdf1e4',
      'ink': '#33200e',
      'accent': '#e8792e',
      'homeBg': '#fefaf5',
      'homeInk': '#33200e',
    },
    build: (c) {
      final art = SizedBox(
        width: 220,
        height: 76,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 40,
            top: 0,
            width: 140,
            height: 72,
            child: ClipRect(
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(
                  left: 0,
                  top: 2,
                  child: Part('mr-sun', child: SizedBox(width: 140, height: 140, child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent)))),
                ),
              ]),
            ),
          ),
          Positioned(
            left: 0,
            top: 70,
            width: 220,
            height: 6,
            child: Part.builder('mr-line',
                builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 220, 6), draw: v.draw, shapes: [SvgShape.path('M3 3H217', stroke: c.ink, width: 5)])),
          ),
        ]),
      );
      final chip = Padding(
        padding: const EdgeInsets.only(top: 22),
        child: Part(
          'mr-chip',
          child: Builder(builder: (context) {
            final b = cssBorderWidth(context, 1.5);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10), // Container adds the border
              decoration: BoxDecoration(
                color: _white,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: cmix(c.accent, .32, transparent), width: b),
              ),
              child: Text(c.a.sale ?? '', maxLines: 1, softWrap: false, style: SplashFonts.sans(size: 16, weight: FontWeight.w600, color: c.ink, height: 1)),
            );
          }),
        ),
      );
      return _col(c, art, pre: 'mr', size: 46, gap: 28, after: chip);
    },
    intro: (c) => [
      _draw('mr-line', 0, 380, Ease.out),
      Tk('mr-sun', const [Kf(o: 0, t: Tf(y: 72)), Kf(o: 1, off: .2), Kf(o: 1, t: Tf())], dur: 620, ease: Ease.out, delay: 120),
      Tk('mr-word', const [Kf(o: 0, t: Tf(y: 16), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 420, ease: Ease.out, delay: 400),
      _fadeUp('mr-tag', 490, 300, 6),
      _fadeUp('mr-chip', 580, 320, 8),
    ],
  ),
];
