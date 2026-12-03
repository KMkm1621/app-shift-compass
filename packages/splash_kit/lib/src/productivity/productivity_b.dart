// Productivity splashes B (variants/prd-b.js) — notes, calendar, email.
// Calm category: fast, quiet intros (600–850 ms), ease-out only, no bounce.
// Dates come from args.sale ("Thu 16", "Wed · Mar 12", "14:30"). Frame 0 is
// the background only; the name lands last. Every splash is laid out with
// the HTML's absolute stage coordinates (390 × 844).
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/mark.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the prd-b.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// prd-b.js `fadeUp` (default 300 ms, dy 10), `fadeIn` (280), `blurIn` (340, dy 8, blur 5).
Tk _fadeUp(String part, num delay, [int dur = 300, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);
Tk _fadeIn(String part, num delay, [int dur = 280]) => Moves.fadeIn(part, delay, dur);
Tk _blurIn(String part, num delay, [int dur = 340, double dy = 8]) => Moves.blurIn(part, delay, dur, dy, 5);

/// A full-width line of text at stage [top] (`left:0;right:0;text-align:center`).
Widget _at(double top, Widget child) => Positioned(left: 0, right: 0, top: top, child: child);

/// `.sp-word` ([size]) as part [part].
Widget _word(SplashCtx c, String part, double size, {bool sans = false, Color? color}) =>
    Part(part, child: Line(c.a.brand, sans ? SplashFonts.wordSans(color ?? c.ink, size: size) : SplashFonts.word(color ?? c.ink, size: size)));

/// `.sp-tag` as part [part].
Widget _tag(SplashCtx c, String part) => Part(part, child: Line(c.a.tagline, SplashFonts.tag(c.muted)));

/// A list-of-hex arg ([k]), or [fallback].
List<Color> _colors(SplashCtx c, String k, List<String> fallback) =>
    [for (final s in ((c.a[k] as List?) ?? fallback).cast<String>()) SplashArgs.parseHex(s) ?? const Color(0xFF888888)];

// ---- Dates from args.sale ------------------------------------------------------

const _days = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
const _dayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _months = ['january', 'february', 'march', 'april', 'may', 'june', 'july', 'august', 'september', 'october', 'november', 'december'];

/// prd-b.js `when(text)`: { wd: 0 = Mon, day, mo: 0 = Jan, hour, min } read
/// from a short date text.
({int wd, int day, int mo, int hour, int min}) _when(String? text) {
  final s = text ?? '', low = s.toLowerCase();
  final t = RegExp(r'(\d{1,2}):(\d{2})\s*(am|pm)?', caseSensitive: false).firstMatch(s);
  int? hour;
  var min = 0;
  if (t != null) {
    hour = int.parse(t[1]!) % 24;
    min = int.parse(t[2]!);
    final ap = t[3]?.toLowerCase();
    if (ap == 'pm' && hour < 12) hour += 12;
    if (ap == 'am' && hour == 12) hour = 0;
  }
  final rest = t != null ? s.replaceFirst(t[0]!, ' ') : s;
  final dm = RegExp(r'\b(\d{1,2})\b').firstMatch(rest);
  final wd = _days.indexWhere((d) => RegExp('\\b$d').hasMatch(low));
  final mo = _months.indexWhere((m) => RegExp('\\b${m.substring(0, 3)}').hasMatch(low));
  return (wd: wd < 0 ? 3 : wd, day: dm != null ? int.parse(dm[1]!).clamp(1, 31) : 16, mo: mo < 0 ? 2 : mo, hour: hour ?? 9, min: min);
}

String _pad2(int n) => n.toString().padLeft(2, '0');

// prd-ink-stroke: the outline's `stroke-dasharray: 300 300` restarts on each
// glyph contour (Skia dashes contour by contour), so a contour of length L
// shows min(L, 300 − offset). Flutter cannot dash text, so the outline's
// alpha follows that share for a typical 60 px Fraunces contour.
const _inkContour = 140.0;

final List<SplashDef> productivityB = [
  // ===================== NOTES ================================================

  // 1 — Ink stroke ---------------------------------------------------------------
  SplashDef(
    id: 'prd-ink-stroke',
    cat: 'productivity',
    sub: 'notes',
    name: 'Ink stroke',
    line: 'A pen line traces the letters of the name like a signature, then the outline fills in as the brand font and a swash underlines it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Inkling',
      'tagline': 'Notes in your own hand',
      'mark': 'book',
      'bg': '#f6f1e7',
      'ink': '#1e1b17',
      'accent': '#2c4a8f',
      'muted': '#6b645a',
      'homeBg': '#fcfaf5',
      'homeInk': '#1e1b17',
    },
    build: (c) {
      const fs = 60.0;
      // The SVG <text> (x 195, anchor middle, baseline fs × .862 = 51.7) sits
      // where the centred .sp-word line puts its glyphs (baseline 51.68), so
      // the outline is the same Line, stroked.
      final outline = Part.builder('is-line', builder: (_, v) {
        final k = ((300 - (v.v ?? 0)) / _inkContour).clamp(0.0, 1.0);
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..color = c.accent.withValues(alpha: c.accent.a * k);
        return Line(c.a.brand, SplashFonts.display(size: fs, weight: FontWeight.w600, height: 1, ls: -.02).copyWith(foreground: paint));
      });
      return StageBox(children: [
        Positioned(left: 0, top: 382, width: 390, height: fs, child: _word(c, 'is-word', fs)),
        Positioned(left: 0, top: 382, width: 390, height: fs, child: Part('is-svg', child: outline)),
        Positioned(
          left: 0,
          top: 450,
          width: 390,
          height: 30,
          child: Part.builder('is-swash',
              builder: (_, v) => SvgPaint(
                    shapes: [SvgShape.path('M118 14C150 24 206 22 246 12S292 4 274 16', stroke: c.accent, width: 2.6)],
                    viewBox: const Rect.fromLTWH(0, 0, 390, 30),
                    width: 390,
                    height: 30,
                    draw: v.draw,
                  )),
        ),
        _at(481, _tag(c, 'is-tag')),
      ]);
    },
    intro: (c) => [
      // The pen moves left to right while each letter's outline is traced.
      Tk('is-svg', const [Kf(clip: ClipInset(Len(-20), Len(292), Len(-20), Len(0))), Kf(clip: ClipInset(Len(-20), Len(0), Len(-20), Len(0)))], dur: 540, ease: Ease.cb(.35, .1, .45, 1)),
      Tk('is-line', const [Kf(v: 300), Kf(v: 0)], dur: 620, ease: Ease.cb(.3, .15, .5, 1)),
      // The outline hands over to the set type.
      Tk('is-svg', const [Kf(o: 1), Kf(o: 0)], dur: 240, ease: Ease.out, delay: 560),
      Tk('is-word', const [Kf(o: 0), Kf(o: 1)], dur: 300, ease: Ease.out, delay: 440),
      Moves.draw('is-swash', 480, 320, Ease.out),
      _fadeUp('is-tag', 560, 260, 6),
    ],
  ),

  // 2 — Sticky stack -------------------------------------------------------------
  SplashDef(
    id: 'prd-sticky-stack',
    cat: 'productivity',
    sub: 'notes',
    name: 'Sticky stack',
    line: 'Three sticky notes land one on another, each slightly turned; the top one sits square with the name written on it.',
    uses: const ['brand', 'tagline', 'colours', 'notes[3]'],
    args: const {
      'brand': 'Jotstack',
      'tagline': 'Quick notes, always on top',
      'mark': 'book',
      'bg': '#23262e',
      'ink': '#f3f1ea',
      'accent': '#ffd84d',
      'muted': '#b9b6ad',
      'notes': ['#8fd9c0', '#ff9eb1', '#ffd84d'],
      'noteInk': '#2b2410',
      'homeBg': '#fbfaf6',
      'homeInk': '#23262e',
    },
    build: (c) {
      const w = 236.0, l = 195 - w / 2, t = 296.0;
      final notes = _colors(c, 'notes', const ['#8fd9c0', '#ff9eb1', '#ffd84d']);
      Widget face(Color col) => DecoratedBox(
            decoration: BoxDecoration(
              color: col,
              borderRadius: BorderRadius.circular(6),
              // CSS lists the top shadow first; Flutter paints its list in order.
              boxShadow: [cssShadow(0, 2, 4, const Color.fromRGBO(0, 0, 0, .18)), cssShadow(0, 14, 28, const Color.fromRGBO(0, 0, 0, .32))].reversed.toList(),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: const Stack(children: [Positioned(left: 0, right: 0, top: 0, height: 30, child: ColoredBox(color: Color.fromRGBO(0, 0, 0, .06)))]),
            ),
          );
      return StageBox(children: [
        for (var i = 0; i < notes.length; i++) Positioned(left: l, top: t, width: w, height: w, child: Part('ss-n$i', child: face(notes[i]))),
        _at(t + w / 2 - 21, _word(c, 'ss-word', 42, color: c.a.color('noteInk') ?? const Color(0xFF2B2410))),
        _at(t + w + 30, _tag(c, 'ss-tag')),
      ]);
    },
    intro: (c) {
      const rest = [Tf(x: -10, y: 10, rot: -8), Tf(x: 12, y: 4, rot: 5), Tf()];
      const from = [Tf(x: -30, y: -46, rot: -16), Tf(x: 34, y: -50, rot: 14), Tf(y: -40, rot: -7)];
      final n = _colors(c, 'notes', const ['#8fd9c0', '#ff9eb1', '#ffd84d']).length;
      return [
        for (var i = 0; i < n; i++) ...[
          Tk('ss-n$i', [Kf(t: i < 3 ? from[i] : Tf.none), Kf(t: i < 3 ? rest[i] : Tf.none)], dur: 440, ease: Ease.out, delay: i * 110),
          Tk('ss-n$i', const [Kf(o: 0), Kf(o: 1)], dur: 160, ease: Ease.out, delay: i * 110),
        ],
        // The name rides in with the top note, then sharpens.
        _fadeUp('ss-word', 500, 300, 6),
        _fadeUp('ss-tag', 580, 260, 6),
      ];
    },
  ),

  // ===================== CALENDAR =============================================

  // 3 — Grid fill ------------------------------------------------------------------
  SplashDef(
    id: 'prd-grid-fill',
    cat: 'productivity',
    sub: 'calendar',
    name: 'Grid fill',
    line: 'A month grid fades in on a diagonal, corner to corner; today\'s square lights up and the name settles below.',
    uses: const ['brand', 'tagline', 'sale (date)', 'colours'],
    args: const {
      'brand': 'Monthwise',
      'tagline': 'Every day in its place',
      'mark': 'monogram',
      'bg': '#0f1226',
      'ink': '#eef0ff',
      'accent': '#7b8cff',
      'muted': '#a3a8cc',
      'sale': 'Thu 16',
      'homeBg': '#f5f6fb',
      'homeInk': '#0f1226',
    },
    build: (c) {
      final d = _when(c.a.sale);
      const cs = 32.0, g = 8.0, w = 7 * cs + 6 * g, l = 195 - w / 2, t = 244.0;
      final offset = (d.wd - (d.day - 1)) % 7;
      final today = offset + d.day - 1;
      final base = cmix(c.ink, .07, c.bg);
      final tr = today ~/ 7, tk = today % 7;
      Widget cell(int i) {
        var n = i - offset + 1, out = false;
        if (n < 1) {
          n += 30;
          out = true;
        } else if (n > 30) {
          n -= 30;
          out = true;
        }
        final on = i == today;
        Widget box(Color bg, Color fg) => DecoratedBox(
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
              child: Center(child: Text('$n', maxLines: 1, softWrap: false, style: SplashFonts.sans(size: 12, weight: on ? FontWeight.w700 : FontWeight.w500, color: fg, height: 1))),
            );
        return on
            ? Part.builder('gf-c$i', builder: (_, v) => box(v.color ?? c.accent, v.color2 ?? c.bg))
            : Part('gf-c$i', child: box(base, cmix(c.ink, out ? .30 : .58, c.bg)));
      }

      return StageBox(children: [
        Positioned(
          left: l,
          top: t - 26,
          width: w,
          child: Part(
            'gf-wk',
            child: Row(children: [
              for (final (i, x) in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'].indexed) ...[
                if (i > 0) const SizedBox(width: g),
                SizedBox(width: cs, child: Line(x, SplashFonts.sans(size: 11, weight: FontWeight.w600, color: cmix(c.ink, .5, c.bg), height: 1, ls: .06))),
              ],
            ]),
          ),
        ),
        Positioned(
          left: l + tk * (cs + g) - 10,
          top: t + tr * (cs + g) - 10,
          width: cs + 20,
          height: cs + 20,
          child: Part('gf-glow', child: RadialGlow(colors: [c.accent.withValues(alpha: .7), c.accent.withValues(alpha: 0)])),
        ),
        for (var i = 0; i < 35; i++) Positioned(left: l + (i % 7) * (cs + g), top: t + (i ~/ 7) * (cs + g), width: cs, height: cs, child: cell(i)),
        _at(t + 5 * cs + 4 * g + 40, _word(c, 'gf-word', 46)),
        _at(t + 5 * cs + 4 * g + 100, _tag(c, 'gf-tag')),
      ]);
    },
    intro: (c) {
      final d = _when(c.a.sale);
      final today = (d.wd - (d.day - 1)) % 7 + d.day - 1;
      final base = cmix(c.ink, .07, c.bg), txt = cmix(c.ink, .58, c.bg);
      return [
        _fadeIn('gf-wk', 0, 260),
        for (var i = 0; i < 35; i++)
          i == today
              ? Tk(
                  'gf-c$i',
                  [Kf(o: 0, color: base, color2: txt), Kf(off: .45, o: 1, color: base, color2: txt), Kf(o: 1, color: c.accent, color2: c.bg)],
                  dur: 560,
                  ease: Ease.out,
                  delay: 20 + (i ~/ 7 + i % 7) * 26,
                  oklab: true,
                )
              : Tk('gf-c$i', const [Kf(o: 0, t: Tf(y: 4)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 20 + (i ~/ 7 + i % 7) * 26),
        // Today glows once, then holds a soft halo.
        Tk(
          'gf-glow',
          const [
            Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(s: 1.15), off: .5, ease: Ease.inOut),
            Kf(o: .6, t: Tf(s: 1), off: 1),
          ],
          dur: 420,
          ease: Ease.linear,
          delay: 380,
        ),
        _blurIn('gf-word', 480, 340),
        _fadeUp('gf-tag', 560, 260, 6),
      ];
    },
  ),

  // 4 — Tear-off date ----------------------------------------------------------------
  SplashDef(
    id: 'prd-tear-off',
    cat: 'productivity',
    sub: 'calendar',
    name: 'Tear-off date',
    line: 'Yesterday\'s page on a tear-off calendar flips up over the binding and today\'s date is underneath.',
    uses: const ['brand', 'tagline', 'sale (date)', 'colours'],
    args: const {
      'brand': 'Dayleaf',
      'tagline': 'One page, one day',
      'mark': 'monogram',
      'bg': '#fbf1e6',
      'ink': '#2a1712',
      'accent': '#c63f24',
      'muted': '#7a6259',
      'sale': 'Wed · Mar 12',
      'homeBg': '#fffaf4',
      'homeInk': '#2a1712',
    },
    build: (c) {
      final d = _when(c.a.sale);
      const w = 196.0, l = 195 - w / 2, t = 232.0, hb = 48.0, h = 176.0;
      final prev = (day: d.day > 1 ? d.day - 1 : 28, wd: (d.wd + 6) % 7);
      const bottom = BorderRadius.vertical(bottom: Radius.circular(14));
      const paperInk = Color(0xFF2A1712);
      Widget page(int day, int wd, {List<BoxShadow>? shadow}) => DecoratedBox(
            decoration: BoxDecoration(color: const Color(0xFFFFFDF9), borderRadius: bottom, boxShadow: shadow),
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Line('$day', SplashFonts.display(size: 92, weight: FontWeight.w600, color: paperInk, height: 1, ls: -.03)),
                const SizedBox(height: 6),
                Line(_dayNames[wd], SplashFonts.sans(size: 14, weight: FontWeight.w500, color: const Color(0xFF7A6259), height: 1, ls: .04)),
              ]),
            ),
          );
      final mon = _months[d.mo][0].toUpperCase() + _months[d.mo].substring(1);
      final front = page(prev.day, prev.wd, shadow: [cssShadow(0, 2, 0, const Color.fromRGBO(60, 30, 20, .08))]);
      // The far face (rotateX(180deg) about its centre) as it reads once the
      // leaf has turned over: flipped top to bottom.
      final back = Transform.flip(
        flipY: true,
        child: DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xFFEFE6DA), borderRadius: bottom, boxShadow: [cssShadow(0, -10, 24, const Color.fromRGBO(60, 30, 20, .18))]),
          child: const SizedBox.expand(),
        ),
      );
      final ring = DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .7, c.bg), borderRadius: BorderRadius.circular(5)));
      return StageBox(children: [
        Positioned(
          left: l,
          top: t,
          width: w,
          height: hb + h,
          child: Part(
            'to-pad',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 6,
                right: 6,
                top: hb + h + 6 - 20,
                height: 20,
                child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .12, c.bg), borderRadius: bottom)),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: hb,
                height: h,
                child: DecoratedBox(
                  decoration: BoxDecoration(borderRadius: bottom, boxShadow: [cssShadow(0, 18, 34, const Color.fromRGBO(60, 30, 20, .16))]),
                  child: page(d.day, d.wd),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: hb,
                height: h,
                child: Part(
                  'to-fade',
                  // perspective(900px) rotateX(a) translateY(ty) (origin 50% 0):
                  // the translateY follows the rotation (`Tf(y2:)`).
                  child: Part.builder(
                    'to-leaf',
                    origin: Alignment.topCenter,
                    builder: (_, v) => Backface(t: v.t, back: back, child: front),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: hb,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.vertical(top: Radius.circular(14))),
                  child: Stack(clipBehavior: Clip.none, children: [
                    Center(child: Line(mon, SplashFonts.grotesk(size: 13, weight: FontWeight.w600, color: _white, height: 1, ls: .18), upper: true)),
                    Positioned(left: 46, top: -8, width: 10, height: 20, child: ring),
                    Positioned(right: 46, top: -8, width: 10, height: 20, child: ring),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        _at(t + hb + h + 40, _word(c, 'to-word', 46)),
        _at(t + hb + h + 100, _tag(c, 'to-tag')),
      ]);
    },
    intro: (c) => [
      _fadeUp('to-pad', 0, 320, 14),
      Tk(
        'to-leaf',
        const [
          Kf(t: Tf(persp: 900, rotX: 0), off: 0, ease: Ease.inOut),
          Kf(t: Tf(persp: 900, rotX: 150), off: .8, ease: Ease.out),
          Kf(t: Tf(persp: 900, rotX: 172, y2: 10), off: 1),
        ],
        dur: 480,
        ease: Ease.linear,
        delay: 240,
      ),
      Tk('to-fade', const [Kf(o: 1), Kf(o: 0)], dur: 140, ease: Ease.out, delay: 580),
      _fadeUp('to-word', 540, 300, 10),
      _fadeUp('to-tag', 600, 250, 6),
    ],
  ),

  // 5 — Day ring -----------------------------------------------------------------------
  SplashDef(
    id: 'prd-day-ring',
    cat: 'productivity',
    sub: 'calendar',
    name: 'Day ring',
    line: 'A 24-hour dial sweeps from midnight round to the current hour, the time settles in its centre, the name below.',
    uses: const ['brand', 'tagline', 'sale (time)', 'colours'],
    args: const {
      'brand': 'Roundday',
      'tagline': 'Your day, all the way round',
      'mark': 'globe',
      'bg': '#0f2420',
      'ink': '#ecfaf4',
      'accent': '#4fd6a0',
      'muted': '#9fbfb3',
      'sale': '14:30',
      'homeBg': '#f4faf7',
      'homeInk': '#0f2420',
    },
    build: (c) {
      final d = _when(c.a.sale);
      final f = (d.hour + d.min / 60) / 24;
      const dd = 224.0, t = 232.0, r = 96.0, cx = dd / 2;
      const vb = Rect.fromLTWH(0, 0, dd, dd);
      final ticks = [
        for (var i = 0; i < 24; i++)
          () {
            final a = (i / 24) * math.pi * 2, r0 = i % 6 != 0 ? 78 : 74, r1 = 84;
            final major = i % 6 == 0;
            return SvgShape.path(
              'M${toFixed(cx + r0 * math.sin(a))} ${toFixed(cx - r0 * math.cos(a))}L${toFixed(cx + r1 * math.sin(a))} ${toFixed(cx - r1 * math.cos(a))}',
              stroke: c.ink,
              opacity: major ? .6 : .28,
              width: major ? 2.2 : 1.5,
            );
          }(),
      ];
      return StageBox(children: [
        Positioned(
          left: 195 - cx,
          top: t,
          width: dd,
          height: dd,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(child: Part('dr-track', child: SvgPaint(shapes: [SvgShape.circle(cx, cx, r, stroke: cmix(c.ink, .12, c.bg), width: 12)], viewBox: vb))),
            Positioned.fill(child: Part('dr-ticks', child: SvgPaint(shapes: ticks, viewBox: vb))),
            Positioned.fill(
              child: Part.builder(
                'dr-arc',
                // pathLength 1, dasharray "f 2", offset f → 0: f − offset of the
                // ring shows, from 12 o'clock (rotate(-90)).
                builder: (_, v) => SvgPaint(
                  shapes: [SvgShape.circle(cx, cx, r, stroke: c.accent, width: 12, start: -90, dash: [toFixed(f, 4), 2], dashOffset: v.v ?? 0, pathLength: 1)],
                  viewBox: vb,
                ),
              ),
            ),
            Positioned.fill(
              child: Part(
                'dr-hand',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: cx - 11,
                    top: cx - r - 11,
                    width: 22,
                    height: 22,
                    // box-shadow: inset 0 0 0 5px accent = a 5 px ring inside.
                    child: Part('dr-dot', child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle, border: Border.all(color: c.accent, width: 5)))),
                  ),
                ]),
              ),
            ),
            Positioned.fill(
              child: Part(
                'dr-time',
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Line('Now', SplashFonts.sans(size: 11, weight: FontWeight.w600, color: cmix(c.ink, .6, c.bg), height: 1, ls: .16), upper: true),
                    const SizedBox(height: 6),
                    Line('${_pad2(d.hour)}:${_pad2(d.min)}', SplashFonts.grotesk(size: 34, weight: FontWeight.w600, color: c.ink, height: 1, ls: -.01)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        _at(t + dd + 40, _word(c, 'dr-word', 46)),
        _at(t + dd + 100, _tag(c, 'dr-tag')),
      ]);
    },
    intro: (c) {
      final d = _when(c.a.sale);
      final f = (d.hour + d.min / 60) / 24;
      return [
        _fadeIn('dr-track', 0, 260),
        _fadeIn('dr-ticks', 40, 300),
        Tk('dr-arc', [Kf(v: f, o: 0, off: 0), Kf(v: f * .97, o: 1, off: .06), const Kf(v: 0, o: 1, off: 1)], dur: 560, ease: Ease.inOut, delay: 100),
        Tk('dr-hand', [const Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: toFixed(f * 360)))], dur: 560, ease: Ease.inOut, delay: 100),
        Moves.scaleIn('dr-dot', 100, from: .6, dur: 200),
        _fadeUp('dr-time', 440, 280, 6),
        _fadeUp('dr-word', 520, 300, 10),
        _fadeUp('dr-tag', 580, 260, 6),
      ];
    },
  ),

  // 6 — Event blocks ------------------------------------------------------------------
  SplashDef(
    id: 'prd-event-blocks',
    cat: 'productivity',
    sub: 'calendar',
    name: 'Event blocks',
    line: 'A day column draws its hour lines and three coloured events slide into their time slots; the name settles beneath.',
    uses: const ['brand', 'tagline', 'categories[3]', 'sale (day)', 'colours'],
    args: const {
      'brand': 'Slotwise',
      'tagline': 'Plan the day you want',
      'mark': 'monogram',
      'bg': '#f4f3ef',
      'ink': '#191b22',
      'accent': '#3355ff',
      'muted': '#5f616a',
      'categories': ['Deep work', 'Standup', 'Lunch with Ana', 'Review'],
      'blocks': ['#3355ff', '#e8890c', '#14996a'],
      'sale': 'Mon 8',
      'homeBg': '#fbfaf7',
      'homeInk': '#191b22',
    },
    build: (c) {
      const t = 214.0, rh = 50.0, l = 40.0, r = 350.0, hours = [9, 10, 11, 12, 13];
      final cols = _colors(c, 'blocks', const ['#3355ff', '#e8890c', '#14996a']);
      const ev = [(0, 1.5), (2, .5), (3, 1.0)];
      final names = c.a.categories;
      String tm(double h) => '${_pad2(h.floor())}:${_pad2(jsRound((h % 1) * 60))}';
      return StageBox(children: [
        for (final (i, h) in hours.indexed) ...[
          Positioned(
            left: l,
            top: t + i * rh - 7,
            width: 30,
            child: Part('eb-h$i', child: Text(_pad2(h), maxLines: 1, softWrap: false, style: SplashFonts.sans(size: 12, weight: FontWeight.w500, color: cmix(c.ink, .55, c.bg), height: 14 / 12))),
          ),
          Positioned(
            left: l + 38,
            width: r - l - 38,
            top: t + i * rh,
            height: 1,
            child: Part('eb-l$i', origin: Alignment.centerLeft, child: ColoredBox(color: cmix(c.ink, .14, c.bg))),
          ),
        ],
        for (final (i, (s, len)) in ev.indexed)
          () {
            final col = cols[i % cols.length], h = len * rh - 4, short = h < 32;
            final fg = cmix(col, .55, _black);
            final b = Text(i < names.length ? names[i] : '', maxLines: 1, softWrap: false, style: SplashFonts.sans(size: 13, weight: FontWeight.w600, color: fg, height: 1.1));
            final span = Opacity(
              opacity: .85,
              child: Text('${tm(9.0 + s)} – ${tm(9 + s + len)}', maxLines: 1, softWrap: false, style: SplashFonts.sans(size: 12, weight: FontWeight.w500, color: fg, height: 1.1)),
            );
            return Positioned(
              left: l + 46,
              width: r - l - 46,
              top: t + s * rh + 2,
              height: h,
              child: Part(
                'eb-b$i',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(fit: StackFit.expand, children: [
                    ColoredBox(color: cmix(col, .16, _white)),
                    // box-shadow: inset 4px 0 0 col (the left strip).
                    InsetShadow(color: col, x: 4, radius: 8),
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, short ? 0 : 9, 12, 0),
                      child: short
                          ? Row(children: [b, const SizedBox(width: 8), span])
                          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [b, const SizedBox(height: 3), span]),
                    ),
                  ]),
                ),
              ),
            );
          }(),
        _at(t + 4 * rh + 48, _word(c, 'eb-word', 46)),
        _at(t + 4 * rh + 108, _tag(c, 'eb-tag')),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) _fadeIn('eb-h$i', i * 30, 240),
      for (var i = 0; i < 5; i++) Tk('eb-l$i', const [Kf(t: Tf(sx: 0)), Kf(t: Tf())], dur: 360, ease: Ease.out, delay: i * 30),
      for (var i = 0; i < 3; i++) ...[
        Tk('eb-b$i', const [Kf(t: Tf(x: 48)), Kf(t: Tf())], dur: 380, ease: Ease.out, delay: 150 + i * 80),
        Tk('eb-b$i', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 150 + i * 80),
      ],
      _fadeUp('eb-word', 520, 300, 10),
      _fadeUp('eb-tag', 580, 250, 6),
    ],
  ),

  // 7 — Week snap -------------------------------------------------------------------------
  SplashDef(
    id: 'prd-week-snap',
    cat: 'productivity',
    sub: 'calendar',
    name: 'Week snap',
    line: 'A week strip glides in from the right and the selection pill snaps onto today; the name follows.',
    uses: const ['brand', 'tagline', 'sale (date)', 'colours'],
    args: const {
      'brand': 'Sevenday',
      'tagline': 'This week, in one line',
      'mark': 'monogram',
      'bg': '#1b1633',
      'ink': '#f5f2ff',
      'accent': '#c9b2ff',
      'muted': '#b0a8cc',
      'sale': 'Thu 16',
      'homeBg': '#f7f5ff',
      'homeInk': '#1b1633',
    },
    build: (c) {
      final d = _when(c.a.sale);
      const cw = 42.0, g = 6.0, w = 7 * cw + 6 * g, l = 195 - w / 2, t = 336.0;
      Widget chip(int i, Color col) => Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Opacity(
                opacity: .62,
                child: Line(_days[i][0].toUpperCase() + _days[i].substring(1, 2), SplashFonts.sans(size: 11, weight: FontWeight.w600, color: col, height: 1, ls: .08)),
              ),
              const SizedBox(height: 8),
              Line('${d.day - d.wd + i}', SplashFonts.grotesk(size: 19, weight: FontWeight.w600, color: col, height: 1)),
            ]),
          );
      return StageBox(children: [
        Positioned(
          left: l,
          top: t,
          width: w,
          height: 66,
          child: Part(
            'ws-strip',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: d.wd * (cw + g),
                top: 0,
                width: cw,
                height: 66,
                child: Part('ws-pill', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(15)))),
              ),
              for (var i = 0; i < 7; i++)
                Positioned(
                  left: i * (cw + g),
                  top: 0,
                  width: cw,
                  height: 66,
                  child: i == d.wd ? Part.builder('ws-today', builder: (_, v) => chip(i, v.color ?? c.bg)) : chip(i, c.ink),
                ),
            ]),
          ),
        ),
        _at(t + 66 + 40, _word(c, 'ws-word', 46)),
        _at(t + 66 + 100, _tag(c, 'ws-tag')),
      ]);
    },
    intro: (c) {
      final wd = _when(c.a.sale).wd;
      const step = 42.0 + 6;
      return [
        Tk('ws-strip', const [Kf(o: 0, t: Tf(x: 90)), Kf(o: 1, t: Tf())], dur: 440, ease: Ease.drawer),
        // The pill starts on Monday and snaps onto today.
        Tk(
          'ws-pill',
          [
            Kf(o: 0, t: Tf(x: -wd * step), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(x: -wd * step), off: .3, ease: Ease.drawer),
            const Kf(o: 1, t: Tf(), off: 1),
          ],
          dur: 560,
          ease: Ease.linear,
          delay: 200,
        ),
        Tk('ws-today', [Kf(color: c.ink), Kf(color: c.bg)], dur: 180, ease: Ease.out, delay: 560),
        _fadeUp('ws-word', 520, 300, 10),
        _fadeUp('ws-tag', 580, 250, 6),
      ];
    },
  ),

  // ===================== EMAIL ================================================

  // 8 — Envelope seal ---------------------------------------------------------------------
  SplashDef(
    id: 'prd-envelope-seal',
    cat: 'productivity',
    sub: 'email',
    name: 'Envelope seal',
    line: 'An envelope folds its flap shut, a seal presses onto the tip, and the envelope slips away leaving the seal as the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Lettera',
      'tagline': 'Mail that feels personal',
      'mark': 'check',
      'bg': '#e8edf6',
      'ink': '#13203b',
      'accent': '#2f5bea',
      'muted': '#4f5b75',
      'homeBg': '#f7f9fd',
      'homeInk': '#13203b',
    },
    build: (c) {
      const w = 228.0, h = 150.0, l = 195 - w / 2, t = 254.0, fh = 100.0;
      const inner = Color(0xFFD5DDEC);
      final fold = cmix(const Color(0xFF13203B), .08, _white);
      Widget face(String d, Color fill) => SvgPaint(
            shapes: [SvgShape.path(d, fill: fill, stroke: const Color.fromRGBO(19, 32, 59, .12), width: 1.5, cap: StrokeCap.butt)],
            viewBox: const Rect.fromLTWH(0, 0, w, fh),
            width: w,
            height: fh,
          );
      const down = 'M2 1H${w - 2}L${w / 2 + 8} ${fh - 6}Q${w / 2} $fh ${w / 2 - 8} ${fh - 6}Z';
      const up = 'M2 ${fh - 1}H${w - 2}L${w / 2 + 8} 6Q${w / 2} 0 ${w / 2 - 8} 6Z';
      final downFace = face(down, const Color(0xFFF6F8FC));
      // The far face (rotateX(180deg) about its centre), flipped top to bottom.
      final upFace = Transform.flip(flipY: true, child: face(up, inner));
      return StageBox(children: [
        Positioned(
          left: l,
          top: t,
          width: w,
          height: h,
          child: Part(
            'es-env',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: DecoratedBox(decoration: BoxDecoration(color: inner, borderRadius: BorderRadius.circular(12), boxShadow: [cssShadow(0, 20, 36, const Color.fromRGBO(19, 32, 59, .16))])),
              ),
              Positioned.fill(
                child: SvgPaint(
                  shapes: [
                    const SvgShape.path('M0 22V138a12 12 0 0 0 12 12H216a12 12 0 0 0 12-12V22L114 96Z', fill: _white),
                    SvgShape.path('M0 138 92 80M228 138 136 80', stroke: fold, width: 2, cap: StrokeCap.butt, join: StrokeJoin.miter),
                  ],
                  viewBox: const Rect.fromLTWH(0, 0, w, h),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                width: w,
                height: fh,
                child: Part.builder('es-flap', origin: Alignment.topCenter, builder: (_, v) => Backface(t: v.t, back: upFace, child: downFace)),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 195 - 34,
          top: t + fh - 34,
          width: 68,
          height: 68,
          child: Part(
            'es-seal',
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [cssShadow(0, 8, 18, const Color.fromRGBO(47, 91, 234, .35))]),
              child: Center(child: c.mark(size: 40, color: _white)),
            ),
          ),
        ),
        _at(t + fh + 58, _word(c, 'es-word', 48)),
        _at(t + fh + 120, _tag(c, 'es-tag')),
      ]);
    },
    intro: (c) => [
      // The envelope arrives open, folds shut, then slips away.
      Tk(
        'es-env',
        const [
          Kf(o: 0, t: Tf(y: 14), off: 0, ease: Ease.out),
          Kf(o: 1, t: Tf(), off: .3),
          Kf(o: 1, t: Tf(), off: .56, ease: Ease.exit),
          Kf(o: 0, t: Tf(y: -6, s: .96), off: 1),
        ],
        dur: 760,
        ease: Ease.linear,
      ),
      Tk('es-flap', const [Kf(t: Tf(persp: 800, rotX: 178)), Kf(t: Tf(persp: 800, rotX: 0))], dur: 340, ease: Ease.inOut, delay: 140),
      Moves.scaleIn('es-seal', 400, from: 1.18, dur: 240),
      _fadeUp('es-word', 590, 270, 10),
      _fadeUp('es-tag', 640, 220, 6),
    ],
  ),

  // 9 — Inbox sweep -----------------------------------------------------------------------
  SplashDef(
    id: 'prd-inbox-sweep',
    cat: 'productivity',
    sub: 'email',
    name: 'Inbox sweep',
    line: 'Four mail rows are swiped away to the right one after another; the empty inbox shows the logo and the name.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {
      'brand': 'Clearbox',
      'tagline': 'Inbox zero, every day',
      'mark': 'check',
      'bg': '#111317',
      'ink': '#f2f3f5',
      'accent': '#5ee0c8',
      'muted': '#a2a7b0',
      'homeBg': '#f6f7f8',
      'homeInk': '#111317',
    },
    build: (c) {
      const t = 290.0, rh = 64.0, g = 10.0, tints = [Color(0xFFFF9F7A), Color(0xFF8FB4FF), Color(0xFFFFD36B), Color(0xFFC7A4FF)];
      Widget bar(double w, double o) => Container(
            width: w,
            height: 9,
            decoration: BoxDecoration(color: cmix(c.ink, o / 100, transparent), borderRadius: BorderRadius.circular(5)),
          );
      // `.ib-mark path`: the mark's first <path> draws on (the check's
      // circle is a <circle>, so it stays).
      final first = Mark.shapes(c.a.mark, c.accent).indexWhere((s) => s.isPath);
      final n = Mark.shapes(c.a.mark, c.accent).length;
      return StageBox(children: [
        Positioned(
          left: 24,
          right: 24,
          top: t,
          height: 4 * rh + 3 * g,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(children: [
              for (var i = 0; i < 4; i++)
                Positioned(
                  left: 0,
                  right: 0,
                  top: i * (rh + g),
                  height: rh,
                  child: Stack(fit: StackFit.expand, children: [
                    Part(
                      'ib-u$i',
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: cmix(c.accent, .22, c.bg), borderRadius: BorderRadius.circular(14)),
                        child: Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(left: 20), child: c.mark(size: 24, color: c.accent, kind: 'check'))),
                      ),
                    ),
                    Part(
                      'ib-r$i',
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: cmix(c.ink, .08, c.bg), borderRadius: BorderRadius.circular(14)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(children: [
                            SizedBox.square(dimension: 36, child: DecoratedBox(decoration: BoxDecoration(color: tints[i], shape: BoxShape.circle))),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                                bar(const <double>[96, 120, 84, 108][i], 42),
                                const SizedBox(height: 9),
                                bar(const <double>[190, 160, 210, 170][i], 18),
                              ]),
                            ),
                            if (i < 2) ...[
                              const SizedBox(width: 14),
                              SizedBox.square(dimension: 9, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
                            ],
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
            ]),
          ),
        ),
        Positioned(
          left: 195 - 30,
          top: 332,
          child: Part(
            'ib-mark',
            child: Part.builder('ib-check', builder: (_, v) => c.mark(size: 60, color: c.accent, drawEach: [for (var j = 0; j < n; j++) j == first ? v.draw : 1])),
          ),
        ),
        _at(416, _word(c, 'ib-word', 48)),
        _at(478, _tag(c, 'ib-tag')),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 4; i++)
        Tk(
          'ib-r$i',
          const [
            Kf(o: 0, t: Tf(y: 8), off: 0, ease: Ease.out),
            Kf(o: 1, t: Tf(), off: .35, ease: Ease.inOut),
            Kf(o: 1, t: Tf(), off: .42, ease: Ease.inOut),
            Kf(o: 1, t: Tf(x: 360), off: 1),
          ],
          dur: 520,
          ease: Ease.linear,
          delay: i * 45,
        ),
      for (var i = 0; i < 4; i++)
        Tk(
          'ib-u$i',
          const [
            Kf(o: 0, off: 0),
            Kf(o: 0, off: .36, ease: Ease.out),
            Kf(o: 1, off: .48, ease: Ease.linear),
            Kf(o: 1, off: .8, ease: Ease.out),
            Kf(o: 0, off: 1),
          ],
          dur: 560,
          ease: Ease.linear,
          delay: i * 45,
        ),
      Moves.scaleIn('ib-mark', 540, from: .86, dur: 280),
      if (Mark.shapes(c.a.mark, c.accent).any((s) => s.isPath)) Moves.draw('ib-check', 580, 260, Ease.out),
      _fadeUp('ib-word', 600, 280, 10),
      _fadeUp('ib-tag', 650, 220, 6),
    ],
  ),

  // 10 — Unread dot -----------------------------------------------------------------------
  SplashDef(
    id: 'prd-unread-dot',
    cat: 'productivity',
    sub: 'email',
    name: 'Unread dot',
    line: 'A single unread dot pulses once, then opens into a full field of the brand colour with the name on it.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Dotmail',
      'tagline': 'Only what matters, first',
      'mark': 'chat',
      'bg': '#121214',
      'ink': '#ffffff',
      'accent': '#4b3fd9',
      'muted': '#dcdcf5',
      'homeBg': '#f8f8fb',
      'homeInk': '#121214',
    },
    build: (c) {
      const y = 404.0;
      return StageBox(children: [
        Positioned(
          left: 195 - 9,
          top: y - 9,
          width: 18,
          height: 18,
          // box-shadow: 0 0 0 2px accent — a ring outside the (empty) dot.
          child: Part('ud-ring', child: OuterShadow(shadows: [cssShadow(0, 0, 0, c.accent, spread: 2)], oval: true)),
        ),
        Positioned(left: 0, top: 0, width: 390, height: 844, child: Part('ud-field', child: ColoredBox(color: c.accent))),
        _at(y - 12, _word(c, 'ud-word', 52, sans: true)),
        _at(y + 56, _tag(c, 'ud-tag')),
      ]);
    },
    intro: (c) {
      ClipCircle cc(double r) => ClipCircle(Len(r), cx: const Len(195), cy: const Len(404));
      return [
        Tk('ud-field', const [Kf(o: 0), Kf(o: 1)], dur: 120, ease: Ease.out),
        Tk(
          'ud-field',
          [
            Kf(clip: cc(9), off: 0, ease: Ease.out),
            Kf(clip: cc(9), off: .14, ease: Ease.out),
            Kf(clip: cc(12), off: .32, ease: Ease.inOut),
            Kf(clip: cc(9), off: .5, ease: Ease.cb(.55, 0, .15, 1)),
            Kf(clip: cc(520), off: 1),
          ],
          dur: 740,
          ease: Ease.linear,
          delay: 20,
        ),
        Tk(
          'ud-ring',
          const [
            Kf(o: 0, t: Tf(s: 1), off: 0, ease: Ease.out),
            Kf(o: .7, t: Tf(s: 1.2), off: .15, ease: Ease.out),
            Kf(o: 0, t: Tf(s: 2.6), off: 1),
          ],
          dur: 460,
          ease: Ease.linear,
          delay: 120,
        ),
        _fadeUp('ud-word', 560, 280, 8),
        _fadeUp('ud-tag', 620, 230, 6),
      ];
    },
  ),
];
