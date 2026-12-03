// Music and audio splashes D (variants/mus-d.js) — DJ & mixing, concerts &
// gigs. Frame 0 is background only, intro ≤ 1000 ms, one idea each, the name
// lands last and holds still. Silent by design: light beams sweep or fade and
// never strobe, every move settles. Acts, songs and venues come from args.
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

// ---- Local helpers (the mus-d.js helpers) ---------------------------------------

/// mus-d.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// mus-d.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// mus-d.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// mus-d.js `blurIn` (default 360 ms, dy 8).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// `calm`: a soft in-out — a start, then a gentle stop.
final Curve _calm = Ease.cb(.45, 0, .25, 1);

const _black = Color(0xFF000000);
const _white = Color(0xFFFFFFFF);

/// The word style for `col`'s [font] ('' = Fraunces, 'sans', 'grotesk').
TextStyle _wordStyle(SplashCtx c, String font, double size) => switch (font) {
      'sans' => SplashFonts.wordSans(c.ink, size: size),
      'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
      _ => SplashFonts.word(c.ink, size: size),
    };

/// `col(c, art, {pre, font, size, gap})`: an object, the name ([gap] below
/// it), the tagline 12 px under the name — centred on screen.
Widget _col(SplashCtx c, List<Widget> art, {String pre = 'x', String font = '', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ...art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, _wordStyle(c, font, size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// `nameIn(c, pre, d)`.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

/// `rnd(seed)`: the small seeded random (Park–Miller), so drawn waveforms
/// and crowds look the same every run — the same numbers as the HTML.
double Function() _rnd(int seed) {
  var s = seed;
  return () {
    s = (s * 16807) % 2147483647;
    return (s - 1) / 2147483646;
  };
}

Widget _box(double w, double h, Color color, double r) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(r))));

/// HTML collapses runs of spaces in text (`'  ·  '` shows as `' · '`).
String _collapse(String s) => s.replaceAll(RegExp(r' {2,}'), ' ');

// ---- Beatgrid waveform (mus-d.js `wave`) -----------------------------------------

const double _bgW = 240, _bgH = 44;

List<SvgShape> _wave(int seed, Color color, Color ink) {
  final r = _rnd(seed);
  return [
    for (var i = 0; i < 40; i++)
      () {
        final beat = i % 8 == 0
            ? 1.0
            : i % 4 == 0
                ? .8
                : .25 + r() * .45;
        final h = beat * (_bgH - 4) < 4 ? 4.0 : beat * (_bgH - 4);
        return SvgShape.rect(i * 6 + 1.0, toFixed((_bgH - h) / 2), 3.4, toFixed(h), rx: 1.7, fill: color);
      }(),
    for (var k = 0; k < 5; k++) SvgShape.path('M${k * 48 + 2.7} -6V${_bgH + 6}', stroke: ink, width: 1.5, opacity: .55, cap: StrokeCap.butt),
  ];
}

// ---- Stage lights crowd ---------------------------------------------------------

/// The row of heads and shoulders, one flat shape (`rnd(11)`, as the HTML).
String _crowd() {
  final r = _rnd(11);
  final b = StringBuffer('M0 210V176');
  for (var x = 0; x < 300; x += 25) {
    final top = 160 + r() * 12;
    b.write(' Q${x + 2} ${top + 18} ${x + 6} ${top + 10} A7 7 0 1 1 ${x + 19} ${top + 10} Q${x + 23} ${top + 18} ${x + 25} 176');
  }
  b.write('V210Z');
  return b.toString();
}

final String _crowdD = _crowd();

final List<SplashDef> musicD = [
  // ===================== DJ & MIXING ==========================================

  // 1 — Tonearm Drop -------------------------------------------------------------
  SplashDef(
    id: 'mus-tonearm-drop',
    cat: 'music',
    sub: 'djmix',
    name: 'Tonearm Drop',
    line: 'A tonearm swings in onto a record, the record starts turning, slows and rests; the name follows.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Groovehall', 'tagline': 'Drop the needle, start the night', 'mark': 'note', 'bg': '#0b0b10', 'ink': '#f4f1ea', 'accent': '#ff5c39', 'homeBg': '#f6f4ef', 'homeInk': '#0b0b10'},
    build: (c) {
      const recVb = Rect.fromLTWH(0, 0, 160, 160);
      const armVb = Rect.fromLTWH(0, 0, 200, 170);
      final art = SizedBox(
        width: 220,
        height: 170,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 30,
            top: 5,
            width: 160,
            height: 160,
            child: Part('ta-rec',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                    child: SvgPaint(viewBox: recVb, shapes: [
                      SvgShape.circle(80, 80, 80, fill: cmix(c.ink, .09, c.bg)),
                      for (final r in const [74.0, 66.0, 58.0, 50.0, 42.0]) SvgShape.circle(80, 80, r, stroke: c.ink, width: 1.5, opacity: .12),
                      SvgShape.path('M80 8A72 72 0 0 1 146 52', stroke: c.ink, width: 3, opacity: .28),
                      SvgShape.circle(80, 80, 30, fill: c.accent),
                    ]),
                  ),
                  Positioned(left: 69, top: 69, child: c.mark(size: 22, color: c.bg)),
                ])),
          ),
          Positioned(
            left: 20,
            top: 0,
            width: 200,
            height: 170,
            // transform-origin: 178px 18px
            child: Part('ta-arm',
                origin: const Alignment(178 / 200 * 2 - 1, 18 / 170 * 2 - 1),
                child: SvgPaint(viewBox: armVb, shapes: [
                  SvgShape.path('M178 18L168 98 140 122', stroke: c.ink, width: 5),
                  SvgShape.rect(128, 114, 20, 13, rx: 3, fill: c.ink, xf: const SvgXf.rotate(-40, 138, 120)),
                  SvgShape.circle(178, 18, 11, fill: c.ink),
                  SvgShape.circle(178, 18, 4, fill: c.bg),
                ])),
          ),
        ]),
      );
      return _col(c, [art], pre: 'ta', size: 48, gap: 30);
    },
    intro: (c) => [
      Tk('ta-rec', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out),
      _fadeIn('ta-arm', 60, 220),
      // The arm swings in from its rest and lowers onto the record.
      Tk('ta-arm', const [Kf(t: Tf(rot: -34)), Kf(t: Tf(rot: 0))], spring: Spring.snappy, delay: 60),
      // The record starts turning, then slows to rest (one turn and a bit).
      Tk('ta-rec', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 360))], dur: 600, ease: _calm, delay: 340, add: true),
      ..._nameIn('ta', 500),
    ],
  ),

  // 2 — Channel Faders -----------------------------------------------------------
  SplashDef(
    id: 'mus-channel-faders',
    cat: 'music',
    sub: 'djmix',
    name: 'Channel Faders',
    line: 'Four mixer faders slide up their tracks to staggered heights and settle, like a mix being set.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Fadeline', 'tagline': 'Four channels, one room', 'mark': 'knot', 'bg': '#0d1117', 'ink': '#eef2f6', 'accent': '#36e2b4', 'homeBg': '#f3f6f8', 'homeInk': '#0d1117'},
    build: (c) {
      const lifts = [64.0, 98.0, 40.0, 80.0];
      final art = SizedBox(
        width: 180,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 4; i++)
            Positioned(
              left: i * 48.0,
              top: 0,
              width: 36,
              height: 150,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 15, top: 6, width: 6, height: 138, child: Part('cf-track$i', child: _box(6, 138, cmix(c.ink, .16, transparent), 3))),
                Positioned(
                    left: 15,
                    top: 126 - lifts[i],
                    width: 6,
                    height: lifts[i] + 18,
                    child: Part('cf-fill$i', origin: Alignment.bottomCenter, child: _box(6, lifts[i] + 18, c.accent, 3))),
                Positioned(
                  left: 2,
                  top: 116 - lifts[i],
                  width: 32,
                  height: 20,
                  child: Part('cf-cap$i',
                      child: Stack(children: [
                        Positioned.fill(child: _box(32, 20, c.ink, 5)),
                        // box-shadow: inset 0 -9px 0 -7px var(--sp-bg)
                        Positioned.fill(child: InsetShadow(color: c.bg, y: -9, spread: -7, radius: 5)),
                      ])),
                ),
              ]),
            ),
        ]),
      );
      return _col(c, [art], pre: 'cf', font: 'grotesk', size: 48, gap: 34);
    },
    intro: (c) {
      const lifts = [64.0, 98.0, 40.0, 80.0];
      const stagger = [0, 90, 40, 130];
      return [
        for (var i = 0; i < 4; i++) _fadeIn('cf-track$i', i * 30, 240),
        for (var i = 0; i < 4; i++) ...[
          _fadeIn('cf-cap$i', 80 + stagger[i], 140),
          Tk('cf-cap$i', [Kf(t: Tf(y: lifts[i])), const Kf(t: Tf())], spring: Spring.soft, delay: 80 + stagger[i]),
        ],
        for (var i = 0; i < 4; i++) ...[
          _fadeIn('cf-fill$i', 80 + stagger[i], 140),
          Tk('cf-fill$i', const [Kf(t: Tf(sy: .12)), Kf(t: Tf(sy: 1))], spring: Spring.soft, delay: 80 + stagger[i]),
        ],
        ..._nameIn('cf', 480),
      ];
    },
  ),

  // 3 — BPM Count ----------------------------------------------------------------
  SplashDef(
    id: 'mus-bpm-count',
    cat: 'music',
    sub: 'djmix',
    name: 'BPM Count',
    line: 'The digits of the tempo roll up like a counter to the BPM, then one beat pulse rings out once.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Tempo Club', 'tagline': 'Find the beat, hold it', 'mark': 'wave', 'sale': '124 BPM', 'bg': '#120a1f', 'ink': '#f6f0ff', 'accent': '#c86bff', 'homeBg': '#f8f5fc', 'homeInk': '#120a1f'},
    build: (c) {
      const h = 64.0; // one digit row
      final raw = c.a.sale ?? '';
      final m = RegExp(r'\d+').firstMatch(raw);
      final numStyle = SplashFonts.grotesk(size: 60, weight: FontWeight.w700, height: h / 60, ls: -.01, color: c.accent);
      const digW = 60 * .62; // width: .62em
      final Widget num;
      if (m != null) {
        final digits = m[0]!.substring(0, m[0]!.length < 4 ? m[0]!.length : 4).split('').map(int.parse).toList();
        num = Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < digits.length; i++)
            RollWindow(
              height: h,
              width: digW,
              child: Part('bc-strip$i',
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    for (var k = 0; k <= digits[i] + (i == 0 ? 0 : 10); k++) SizedBox(width: digW, height: h, child: Center(child: Line('${k % 10}', numStyle))),
                  ])),
            ),
        ]);
      } else {
        num = Part('bc-plain', child: Line(raw, numStyle));
      }
      final unit = m != null ? raw.replaceFirst(m[0]!, '').trim() : '';
      final art = Stack(clipBehavior: Clip.none, alignment: Alignment.topCenter, children: [
        // left: 50%; top: H/2; 132 × 132 (border-box); margin -66px 0 0 -66px
        Positioned(
          top: h / 2 - 66,
          width: 132,
          height: 132,
          child: Part('bc-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)))),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Part('bc-num', child: SizedBox(height: h, child: num)),
          if (unit.isNotEmpty) ...[
            const SizedBox(height: 6),
            Part('bc-unit', child: Line(unit.toUpperCase(), SplashFonts.sans(size: 13, weight: FontWeight.w600, height: 1, ls: .24, color: c.ink))),
          ],
        ]),
      ]);
      return _col(c, [art], pre: 'bc', font: 'grotesk', size: 46, gap: 30);
    },
    intro: (c) {
      const h = 64.0;
      final raw = c.a.sale ?? '';
      final m = RegExp(r'\d+').firstMatch(raw);
      final out = <Tk>[_fadeIn('bc-num', 0, 160)];
      if (m != null) {
        final digits = m[0]!.substring(0, m[0]!.length < 4 ? m[0]!.length : 4).split('').map(int.parse).toList();
        for (var i = 0; i < digits.length; i++) {
          final d = digits[i] + (i == 0 ? 0 : 10);
          out.add(Tk('bc-strip$i', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -d * h))], dur: 560 + i * 60, ease: Ease.out, delay: 20));
        }
      } else {
        out.add(_fadeUp('bc-plain', 0, 360, 12));
      }
      // One beat: the number thumps and a single ring leaves it.
      out.addAll([
        Tk('bc-num', const [
          Kf(t: Tf(s: 1), off: 0, ease: Ease.out),
          Kf(t: Tf(s: 1.07), off: .3, ease: Ease.out),
          Kf(t: Tf(s: 1), off: 1),
        ], dur: 360, ease: Ease.linear, delay: 580),
        Tk('bc-ring', const [
          Kf(o: 0, t: Tf(s: .6), off: 0, ease: Ease.out),
          Kf(o: .5, t: Tf(s: .9), off: .25, ease: Ease.out),
          Kf(o: 0, t: Tf(s: 1.45), off: 1),
        ], dur: 400, ease: Ease.linear, delay: 580),
      ]);
      final unit = m != null ? raw.replaceFirst(m[0]!, '').trim() : '';
      if (unit.isNotEmpty) out.add(_fadeIn('bc-unit', 260, 300));
      return [...out, ..._nameIn('bc', 520)];
    },
  ),

  // 4 — Beatgrid -----------------------------------------------------------------
  SplashDef(
    id: 'mus-beatgrid',
    cat: 'music',
    sub: 'djmix',
    name: 'Beatgrid',
    line: 'Two stacked waveforms slide in from opposite sides until their beat-grid lines line up into one.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Phaseway', 'tagline': 'Beats that line up', 'mark': 'wave', 'bg': '#06121a', 'ink': '#e8f6ff', 'accent': '#2ec5ff', 'homeBg': '#f2f8fb', 'homeInk': '#06121a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, _bgW, _bgH);
      Widget wave(String part, int seed, Color color) =>
          Part(part, child: SizedBox(width: _bgW, height: _bgH, child: SvgPaint(viewBox: vb, shapes: _wave(seed, color, c.ink))));
      final art = SizedBox(
        width: _bgW,
        child: Stack(clipBehavior: Clip.none, children: [
          Column(mainAxisSize: MainAxisSize.min, children: [
            wave('bg-top', 7, c.accent),
            const SizedBox(height: 14),
            wave('bg-bot', 31, cmix(c.ink, .7, c.bg)),
          ]),
          Positioned(left: 2.7 + 96 - 1, top: -10, width: 2, height: _bgH * 2 + 34, child: Part('bg-lock', child: _box(2, _bgH * 2 + 34, c.accent, 1))),
        ]),
      );
      return _col(c, [art], pre: 'bg', font: 'grotesk', size: 48, gap: 34);
    },
    intro: (c) => [
      Tk('bg-top', const [Kf(o: 0, t: Tf(x: -44)), Kf(o: 1, t: Tf())], dur: 560, ease: Ease.out),
      Tk('bg-bot', const [Kf(o: 0, t: Tf(x: 68)), Kf(o: 1, t: Tf())], dur: 640, ease: Ease.out, delay: 80),
      // Locked: the shared downbeat lights up once and stays as a thin line.
      Tk('bg-lock', const [
        Kf(o: 0, t: Tf(sy: .3), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(sy: 1), off: .5, ease: Ease.inOut),
        Kf(o: .7, t: Tf(sy: 1), off: 1),
      ], dur: 420, ease: Ease.linear, delay: 520),
      ..._nameIn('bg', 540),
    ],
  ),

  // 5 — Laser Fan ----------------------------------------------------------------
  SplashDef(
    id: 'mus-laser-fan',
    cat: 'music',
    sub: 'djmix',
    name: 'Laser Fan',
    line: 'Five thin light beams sweep open once from the bottom of the screen, then fade away and leave the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Nightbeam', 'tagline': 'Sets until sunrise', 'mark': 'spark', 'bg': '#050507', 'ink': '#ffffff', 'accent': '#4dffb8', 'homeBg': '#f4f7f5', 'homeInk': '#050507'},
    build: (c) {
      final beam = SizedBox(
        width: 2,
        height: 440,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(1),
            gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [c.accent, c.accent.withValues(alpha: 0)]),
          ),
        ),
      );
      final art = SizedBox(
        width: 96,
        height: 96,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          Positioned(
            left: -34,
            top: -34,
            right: -34,
            bottom: -34,
            child: Part('lf-glow', child: RadialGlow(colors: [cmix(c.accent, .26, transparent), c.accent.withValues(alpha: 0)], premul: true)),
          ),
          Part('lf-mark', child: c.mark(size: 76, color: c.accent)),
        ]),
      );
      return Stack(fit: StackFit.expand, children: [
        // .lf-fan: absolute over the stage; each beam left 194, bottom 34.
        StageBox(children: [
          for (var i = 0; i < 5; i++) Positioned(left: 194, bottom: 34, width: 2, height: 440, child: Part('lf-beam$i', origin: Alignment.bottomCenter, child: beam)),
        ]),
        _col(c, [art], pre: 'lf', font: 'sans', size: 48, gap: 28),
      ]);
    },
    intro: (c) {
      const angles = [-22.0, -11.0, 0.0, 11.0, 22.0];
      return [
        // One sweep open from closed, a gentle fade up, then a slow fade out.
        for (var i = 0; i < 5; i++) ...[
          Tk('lf-beam$i', [const Kf(t: Tf(rot: 0, sy: .7)), Kf(t: Tf(rot: angles[i], sy: 1))], dur: 520, ease: Ease.inOut, delay: 20 + (i - 2).abs() * 20),
          Tk('lf-beam$i', const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: .85, off: .3),
            Kf(o: .85, off: .55, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ], dur: 780, ease: Ease.linear, delay: 20),
        ],
        Tk('lf-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 420, ease: Ease.out, delay: 340),
        Tk('lf-glow', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .5, ease: Ease.inOut),
          Kf(o: .5, off: 1),
        ], dur: 560, ease: Ease.linear, delay: 360),
        ..._nameIn('lf', 520),
      ];
    },
  ),

  // ===================== CONCERTS & GIGS ======================================

  // 6 — Lineup Poster ------------------------------------------------------------
  SplashDef(
    id: 'mus-lineup-poster',
    cat: 'music',
    sub: 'concerts',
    name: 'Lineup Poster',
    line: 'The lines of a gig poster drop in one after another — date, support acts — and the brand lands as the headliner.',
    uses: const ['brand', 'tagline', 'sale', 'categories', 'colours'],
    args: const {
      'brand': 'Loudhouse',
      'tagline': 'Tonight’s lineup, near you',
      'mark': 'pin',
      'sale': 'Fri · 9 pm',
      'categories': ['Velvet Static', 'June Harbor', 'The Low Hums', 'Pale Arcade'],
      'bg': '#f2e8d5',
      'ink': '#1d1a16',
      'accent': '#c4361f',
      'homeBg': '#faf6ee',
      'homeInk': '#1d1a16',
    },
    build: (c) {
      final acts = ((c.a['categories'] as List?) ?? const []).cast<String>().take(4).toList();
      final rowA = _collapse(acts.take(2).join('  ·  ')), rowB = _collapse(acts.skip(2).take(2).join('  ·  '));
      var n = 0;
      Widget l(Widget child) => Part('lp-l${n++}', child: child);
      final lines = <Widget>[
        l(Line((c.a.sale ?? '').toUpperCase(), SplashFonts.sans(size: 13, weight: FontWeight.w700, height: 1, ls: .26, color: c.accent))),
        if (rowB.isNotEmpty) ...[
          const SizedBox(height: 20),
          l(Line(rowB.toUpperCase(), SplashFonts.sans(size: 12, weight: FontWeight.w600, height: 1.3, ls: .08, color: c.ink))),
        ],
        if (rowA.isNotEmpty) ...[
          const SizedBox(height: 10),
          l(Line(rowA.toUpperCase(), SplashFonts.grotesk(size: 15, weight: FontWeight.w700, height: 1.3, ls: .04, color: c.ink))),
        ],
        const SizedBox(height: 22),
        l(SizedBox(width: 96, height: 2, child: ColoredBox(color: c.ink))),
      ];
      // width 320 (border-box, the name's data-fit-box): 2 px border,
      // padding 34 26 32, so the name keeps to 264 px.
      return Center(
        child: Part('lp-card',
            child: SizedBox(
              width: 320,
              child: Stack(children: [
                Positioned.fill(
                    child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: c.ink, width: 2), borderRadius: BorderRadius.circular(6)))),
                // inset: 6px of the padding box (inside the 2 px border).
                Positioned(
                  left: 8,
                  top: 8,
                  right: 8,
                  bottom: 8,
                  child: Part('lp-frame',
                      child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: c.ink, width: 1), borderRadius: BorderRadius.circular(3)))),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 36, 28, 34),
                  child: SizedBox(
                    width: 264,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      ...lines,
                      const SizedBox(height: 22),
                      Part('lp-word', child: Line(c.a.brand, SplashFonts.wordGrotesk(c.ink, size: 46))),
                      const SizedBox(height: 12),
                      Part('lp-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted, size: 14))),
                    ]),
                  ),
                ),
              ]),
            )),
      );
    },
    intro: (c) {
      final acts = ((c.a['categories'] as List?) ?? const []).cast<String>().take(4).toList();
      // date, rowB and rowA when there are acts, the rule.
      final n = 2 + (acts.length > 2 ? 1 : 0) + (acts.isNotEmpty ? 1 : 0);
      return [
        Tk('lp-card', const [Kf(o: 0, t: Tf(y: 10)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out),
        // The frame's own opacity (.35) is overridden by this fade (fill: both).
        _fadeIn('lp-frame', 80, 300),
        // Each billing line drops in from above, one after another.
        for (var i = 0; i < n; i++) Tk('lp-l$i', const [Kf(o: 0, t: Tf(y: -12)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out, delay: 120 + i * 90),
        // The headliner lands last, a touch larger, and settles at 100 %.
        Tk('lp-word', const [Kf(o: 0, t: Tf(y: -16, s: 1.06)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 500),
        _fadeUp('lp-tag', 600, 300, 6),
      ];
    },
  ),

  // 7 — Stage Lights -------------------------------------------------------------
  SplashDef(
    id: 'mus-stage-lights',
    cat: 'music',
    sub: 'concerts',
    name: 'Stage Lights',
    line: 'Over a dark crowd silhouette, three soft light cones fade up one after another, then the name appears.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Frontrow', 'tagline': 'Get there before the lights', 'mark': 'star', 'bg': '#120b26', 'ink': '#ffffff', 'accent': '#ffc35a', 'homeBg': '#f7f5fb', 'homeInk': '#120b26'},
    build: (c) {
      const coneVb = Rect.fromLTWH(0, 0, 100, 190);
      Widget cone(String k, double x) => Positioned(
            left: x - 50,
            top: 0,
            width: 100,
            height: 190,
            // transform-origin: 50px 0 (its rotate(tilt) is the track's)
            child: Part('sl-$k',
                origin: Alignment.topCenter,
                child: SvgPaint(viewBox: coneVb, shapes: [
                  SvgShape.path('M44 0L56 0L100 190L0 190Z', fill: c.accent, gradient: SvgGradient([c.accent.withValues(alpha: .75), c.accent.withValues(alpha: 0)], x2: 0, y2: 1)),
                  SvgShape.circle(50, 2, 6, fill: c.accent),
                ])),
          );
      final crowd = cmix(c.bg, .55, _black);
      final art = SizedBox(
        width: 300,
        height: 210,
        child: Stack(clipBehavior: Clip.none, children: [
          cone('a', 70),
          cone('b', 150),
          cone('c', 230),
          Positioned.fill(
            child: Part('sl-crowd',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 300, 210), shapes: [
                  SvgShape.path(_crowdD, fill: crowd),
                  SvgShape.rect(0, 206, 300, 4, fill: crowd),
                ])),
          ),
        ]),
      );
      return _col(c, [art], pre: 'sl', font: 'sans', size: 48, gap: 26);
    },
    intro: (c) {
      const tilts = [14.0, 0.0, -14.0];
      const delays = [0, 360, 180];
      return [
        Tk('sl-crowd', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out),
        // Three cones fade up in turn, each with a small settle of its swing.
        for (var i = 0; i < 3; i++) ...[
          Tk('sl-${'abc'[i]}', const [Kf(o: 0), Kf(o: 1)], dur: 420, ease: Ease.out, delay: 60 + delays[i]),
          Tk(
              'sl-${'abc'[i]}',
              [
                Kf(t: Tf(rot: tilts[i] + (i == 1 ? 0 : (tilts[i] > 0 ? -6 : 6)))),
                Kf(t: Tf(rot: tilts[i])),
              ],
              dur: 520,
              ease: Ease.out,
              delay: 60 + delays[i]),
        ],
        ..._nameIn('sl', 500),
      ];
    },
  ),

  // 8 — Wristband ----------------------------------------------------------------
  SplashDef(
    id: 'mus-wristband',
    cat: 'music',
    sub: 'concerts',
    name: 'Wristband',
    line: 'A festival wristband wraps around in a loop, its clasp snaps shut and the logo prints onto the front.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Bandpass', 'tagline': 'Your festival pass, sorted', 'mark': 'star', 'bg': '#10223a', 'ink': '#ffffff', 'accent': '#ff4f8b', 'homeBg': '#f4f6fa', 'homeInk': '#10223a'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 260, 150);
      Widget path(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      // An ellipse seen at an angle: the back half darker, the front half bright.
      final art = SizedBox(
        width: 260,
        height: 150,
        child: Stack(clipBehavior: Clip.none, children: [
          path('wb-back', SvgShape.path('M30 70A100 40 0 0 1 230 70', stroke: cmix(c.accent, .55, c.bg), width: 30)),
          path('wb-front', SvgShape.path('M230 70A100 40 0 0 1 30 70', stroke: c.accent, width: 34)),
          path('wb-shine', const SvgShape.path('M200 92A100 40 0 0 1 60 92', stroke: _white, width: 3, opacity: .28)),
          Positioned(left: 18, top: 56, width: 26, height: 28, child: Part('wb-clasp', child: _box(26, 28, c.ink, 6))),
          Positioned(left: 112, top: 94, width: 36, height: 36, child: Part('wb-print', child: c.mark(size: 36, color: c.bg))),
        ]),
      );
      return _col(c, [art], pre: 'wb', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      // The band wraps: back half first, then round the front.
      _draw('wb-back', 0, 340, Ease.out),
      _draw('wb-front', 260, 380, Ease.out),
      // The clasp closes the loop.
      Tk('wb-clasp', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.snappy, delay: 580),
      _draw('wb-shine', 520, 300, Ease.out),
      // The logo prints on: a wipe, left to right.
      Tk('wb-print', [Kf(clip: ClipInset.pct(0, 1, 0, 0), o: 0), Kf(clip: ClipInset.pct(0, 0, 0, 0), o: 1)], dur: 300, ease: Ease.out, delay: 600),
      ..._nameIn('wb', 560),
    ],
  ),

  // 9 — Setlist ------------------------------------------------------------------
  SplashDef(
    id: 'mus-setlist',
    cat: 'music',
    sub: 'concerts',
    name: 'Setlist',
    line: 'A short setlist ticks off one song after another, and the last line is the app’s name.',
    uses: const ['brand', 'tagline', 'categories', 'colours'],
    args: const {
      'brand': 'Headliner',
      'tagline': 'Every set, every song',
      'mark': 'note',
      'categories': ['Neon Tide', 'Paper Moons', 'Slow Static'],
      'bg': '#151515',
      'ink': '#f3efe6',
      'accent': '#ffcf3f',
      'homeBg': '#f7f5f0',
      'homeInk': '#151515',
    },
    build: (c) {
      const tickVb = Rect.fromLTWH(0, 0, 22, 22);
      final songs = ((c.a['categories'] as List?) ?? const []).cast<String>().take(3).toList();
      // display:flex; align-items:center; gap:12px; height:30px — in the
      // 220 px list: number 18, song flex 1 (= 156), tick 22. Text is centred
      // (`.sp-col` text-align: center is inherited).
      Widget row(int i) => Part('st-row$i',
          child: SizedBox(
            width: 220,
            height: 30,
            child: Row(children: [
              SizedBox(width: 18, child: Line('${i + 1}', SplashFonts.sans(size: 13, weight: FontWeight.w600, height: 1, color: c.muted))),
              const SizedBox(width: 12),
              SizedBox(width: 156, child: Part('st-song$i', child: Line(songs[i], SplashFonts.sans(size: 17, weight: FontWeight.w500, height: 1, color: c.ink)))),
              const SizedBox(width: 12),
              SizedBox(
                width: 22,
                height: 22,
                child: Part.builder('st-tick$i',
                    builder: (_, v) => SvgPaint(viewBox: tickVb, draw: v.draw, shapes: [SvgShape.path('M4 11.5 9 16 18 6', stroke: c.accent, width: 3)])),
              ),
            ]),
          ));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: 220,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Part('st-head', child: Line('SETLIST', SplashFonts.sans(size: 12, weight: FontWeight.w700, height: 1, ls: .28, color: c.accent))),
              const SizedBox(height: 12),
              for (var i = 0; i < songs.length; i++) row(i),
              const SizedBox(height: 12),
              Part('st-rule', child: SizedBox(width: 220, height: 1.5, child: ColoredBox(color: c.ink))),
            ]),
          ),
          const SizedBox(height: 26),
          Part('st-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
          const SizedBox(height: 12),
          Part('st-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = ((c.a['categories'] as List?) ?? const []).take(3).length;
      return [
        _fadeIn('st-head', 0, 260),
        for (var i = 0; i < n; i++) ...[
          Tk('st-row$i', const [Kf(o: 0, t: Tf(x: -8)), Kf(o: 1, t: Tf())], dur: 260, ease: Ease.out, delay: 60 + i * 150),
          _draw('st-tick$i', 60 + i * 150 + 140, 200, Ease.out),
          // Played: the song steps back a little (still easy to read).
          Tk('st-song$i', const [Kf(o: 1), Kf(o: .72)], dur: 260, ease: Ease.out, delay: 60 + i * 150 + 200),
        ],
        // The rule's own opacity (.3) is where this track ends.
        Tk('st-rule', const [Kf(t: Tf(sx: 0), o: 0), Kf(t: Tf(sx: 1), o: .3)], dur: 320, ease: Ease.out, delay: 420),
        ..._nameIn('st', 560),
      ];
    },
  ),

  // 10 — Venue Pin ---------------------------------------------------------------
  SplashDef(
    id: 'mus-venue-pin',
    cat: 'music',
    sub: 'concerts',
    name: 'Venue Pin',
    line: 'On a few drawn streets a pin drops onto the venue dot, one ring ripples out, and the venue line appears.',
    uses: const ['brand', 'tagline', 'city', 'colours'],
    args: const {'brand': 'Showpin', 'tagline': 'Shows on your street', 'mark': 'pin', 'city': 'Northgate Hall · Eastport', 'bg': '#1b1035', 'ink': '#ffffff', 'accent': '#ffb547', 'homeBg': '#f7f5fb', 'homeInk': '#1b1035'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 240, 168);
      const streets = ['M8 112C70 104 150 120 232 98', 'M84 10C92 60 110 120 104 160', 'M170 18 200 150'];
      final art = SizedBox(
        width: 240,
        height: 168,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++)
            Positioned.fill(
                child: Part.builder('vp-street$i',
                    builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path(streets[i], stroke: c.ink, width: 6, opacity: .16)]))),
          // transform-origin: 120px 112px (the ring's centre)
          Positioned.fill(
              child: Part('vp-ring',
                  origin: const Alignment(0, 112 / 168 * 2 - 1), child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(120, 112, 26, stroke: c.accent, width: 2)]))),
          Positioned.fill(child: Part('vp-dot', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(120, 112, 7, fill: c.accent)]))),
          Positioned(
            left: 100,
            top: 52,
            width: 40,
            height: 56,
            child: Part('vp-pin',
                origin: Alignment.bottomCenter,
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 40, 56), shapes: [
                  SvgShape.path('M20 56S0 34 0 20a20 20 0 0 1 40 0c0 14-20 36-20 36z', fill: c.accent),
                  SvgShape.circle(20, 20, 7.5, fill: c.bg),
                ])),
          ),
        ]),
      );
      final city = Part('vp-city', child: Line((c.a['city'] as String?) ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w600, height: 1, ls: .04, color: c.accent)));
      return _col(c, [art, const SizedBox(height: 6), city], pre: 'vp', font: 'sans', size: 48, gap: 26);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) _draw('vp-street$i', i * 60, 420, Ease.out),
      Tk('vp-dot', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: 120),
      // The pin drops in and lands with a small bounce.
      _fadeIn('vp-pin', 180, 140),
      Tk('vp-pin', const [Kf(t: Tf(y: -60)), Kf(t: Tf())], spring: Spring.pop, delay: 180),
      // One ripple from the venue as it lands.
      Tk('vp-ring', const [
        Kf(o: 0, t: Tf(s: .3), off: 0, ease: Ease.out),
        Kf(o: .8, t: Tf(s: .7), off: .2, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.6), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 360),
      _fadeUp('vp-city', 420, 300, 6),
      ..._nameIn('vp', 520),
    ],
  ),
];
