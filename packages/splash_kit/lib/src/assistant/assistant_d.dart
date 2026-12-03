// AI assistant splashes D (variants/ast-d.js) — AI coding and meeting notes.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still. Abstract
// bars, dots and glyphs only — never real code, transcript text or answers.
// Every colour is the app's (bg, ink, accent or a mix).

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

// ---- Local helpers (the ast-d.js helpers) ----------------------------------

/// ast-d.js `fadeUp` (default 320 ms, dy 8).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 8]) => Moves.fadeUp(part, delay, dur, dy);

/// ast-d.js `fadeIn` (default 260 ms).
Tk _fadeIn(String part, num delay, [int dur = 260]) => Moves.fadeIn(part, delay, dur);

/// ast-d.js `blurIn` (default 360 ms, dy 8, blur 5).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy, 5);

/// `ink(p)` = `color-mix(in srgb, ink p%, bg)`.
Color _ink(SplashCtx c, double p) => cmix(c.ink, p / 100, c.bg);

/// `acc(p)` = `color-mix(in srgb, accent p%, bg)`.
Color _acc(SplashCtx c, double p) => cmix(c.accent, p / 100, c.bg);

/// `wipe(c, el, delay, dur, r = 5)`: a clip that reveals a bar left to right
/// (hidden on frame 0), `inset(0 100% 0 0 round r)` → `inset(0 round r)`.
Tk _wipe(String part, num delay, int dur, [double r = 5]) =>
    Tk(part, [Kf(clip: ClipInset.pct(0, 1, 0, 0, radius: r)), Kf(clip: ClipInset.pct(0, 0, 0, 0, radius: r))], dur: dur, ease: Ease.out, delay: delay);

/// `col(c, art, {pre, font, size, gap})`: an object, the name (margin-top
/// [gap]) and the tagline (12 px under it), centred on screen.
/// [font] '' = Fraunces (`.sp-word`), 'sans', 'grotesk'.
Widget _col(SplashCtx c, Widget art, {required String pre, String font = '', double size = 46, double gap = 28}) {
  final st = switch (font) {
    'sans' => SplashFonts.wordSans(c.ink, size: size),
    'grotesk' => SplashFonts.wordGrotesk(c.ink, size: size),
    _ => SplashFonts.word(c.ink, size: size),
  };
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      art,
      SizedBox(height: gap),
      Part('$pre-word', child: Line(c.a.brand, st)),
      const SizedBox(height: 12),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// `nameIn(c, pre, d)`: the name blurs in, the tagline follows 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 360), _fadeUp('$pre-tag', d + 90, 280, 6)];

Widget _box(double w, double h, Color color, [double r = 0]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r == 0 ? null : BorderRadius.circular(r))));

Widget _disc(double size, Color color) => SizedBox(width: size, height: size, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)));

/// The brand split as JS `[...str]` does (code points).
List<String> _letters(SplashCtx c) => [for (final r in c.a.brand.runes) String.fromCharCode(r)];

/// Glyph Decode's still code glyphs.
const _glyphs = ['#', '{', '/', '=', '}', '%', '+', ']', '<', '~'];

/// JS `parseFloat`: the leading number of [s], or NaN.
double _parseFloat(String s) {
  final m = RegExp(r'^\s*[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?').firstMatch(s);
  return m == null ? double.nan : double.parse(m.group(0)!.trim());
}

/// Clock Note: the meeting's length as a fraction of an hour (12–92 %, .5
/// when `sale` is not a number).
double _clockFrac(SplashCtx c) {
  final min = _parseFloat((c.a.sale ?? '').replaceFirst(',', '.'));
  return min.isFinite && min > 0 ? math.min(.92, math.max(.12, min / 60)) : .5;
}

final List<SplashDef> assistantD = [
  // ===================== AI CODING ============================================

  // 1 — Diff Flip --------------------------------------------------------------
  SplashDef(
    id: 'ast-diff-flip',
    cat: 'assistant',
    sub: 'aicode',
    name: 'Diff Flip',
    line: 'Two diff rows: the "−" row\'s bar collapses to a stub, then the "+" row\'s bar grows out in the accent.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Patchwise', 'tagline': 'Small changes, well made', 'mark': 'monogram', 'bg': '#0f1a14', 'ink': '#e8f1ea', 'accent': '#5fd38a', 'homeBg': '#f3f7f4', 'homeInk': '#0f1a14'},
    build: (c) {
      Widget row(String cls, double top, Color band, Widget sign, Color bar) => Positioned(
            left: 0,
            top: top,
            width: 208,
            height: 42,
            child: Part(cls,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: band, borderRadius: BorderRadius.circular(12)),
                  child: Stack(clipBehavior: Clip.none, children: [
                    sign,
                    Positioned(left: 40, top: 14, width: 150, height: 14, child: Part('$cls-bar', origin: Alignment.centerLeft, child: _box(150, 14, bar, 7))),
                  ]),
                )),
          );
      final minus = Positioned(left: 14, top: 19, width: 14, height: 4, child: _box(14, 4, _ink(c, 60), 2));
      final plus = Positioned(
        left: 14,
        top: 14,
        width: 14,
        height: 14,
        child: Part('df-plus',
            child: Stack(children: [
              Positioned(left: 0, top: 5, width: 14, height: 4, child: _box(14, 4, c.accent, 2)),
              Positioned(left: 5, top: 0, width: 4, height: 14, child: _box(4, 14, c.accent, 2)),
            ])),
      );
      final art = SizedBox(
        width: 208,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          row('df-m', 0, _ink(c, 8), minus, _ink(c, 32)),
          row('df-p', 54, _acc(c, 16), plus, c.accent),
        ]),
      );
      return _col(c, art, pre: 'df', font: 'grotesk', size: 46, gap: 32);
    },
    intro: (c) => [
      _fadeUp('df-m', 0, 280, 6),
      // The old line folds away toward its start.
      Tk('df-m-bar', const [Kf(t: Tf(sx: 1)), Kf(t: Tf(sx: .14))], dur: 300, ease: Ease.inOut, delay: 200),
      _fadeUp('df-p', 300, 280, 6),
      Tk('df-plus', const [Kf(t: Tf(rot: -90, s: .6)), Kf(t: Tf())], dur: 340, ease: Ease.out, delay: 320),
      // The new line grows out in the accent.
      Moves.growX('df-p-bar', 380, 380),
      ..._nameIn('df', 460),
    ],
  ),

  // 2 — Glyph Decode -----------------------------------------------------------
  SplashDef(
    id: 'ast-glyph-decode',
    cat: 'assistant',
    sub: 'aicode',
    name: 'Glyph Decode',
    line: 'The name first shows as a row of still code glyphs; one by one each glyph turns into its letter.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glyphsmith', 'tagline': 'Your code, read clearly', 'mark': 'monogram', 'bg': '#15121f', 'ink': '#efeaff', 'accent': '#b59cff', 'homeBg': '#f7f5fc', 'homeInk': '#15121f'},
    build: (c) {
      final l = _letters(c);
      final st = SplashFonts.wordGrotesk(c.ink, size: 46);
      final gst = st.copyWith(color: c.accent);
      double w(String s) => SplashFonts.measure(s, face: SplashFace.grotesk, size: 46, weight: FontWeight.w700, ls: -.02);
      Widget letter(int i) {
        final ch = l[i] == ' ' ? ' ' : l[i];
        final g = l[i] == ' ' ? '' : _glyphs[(i * 3) % _glyphs.length];
        // .gd-g: absolute, left 0 / right 0 (the letter's width), the glyph
        // centred in it (measured: both widths include the letter-spacing).
        // A glyph wider than its letter is start-aligned, as Chrome does with
        // a line that overflows (it spills to the right, not both ways).
        final dx = g.isEmpty ? 0.0 : math.max(0.0, (w(ch) - w(g)) / 2);
        return Stack(clipBehavior: Clip.none, children: [
          Part('gd-t$i', child: Line(ch, st)),
          if (g.isNotEmpty) Positioned(left: dx, top: 0, child: Part('gd-g$i', child: Line(g, gst))),
        ]);
      }

      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('gd-mark', child: c.mark(size: 58, color: c.accent)),
          const SizedBox(height: 28),
          // data-role="name": the letters zoomed down as one piece when long.
          NameZoom(child: Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < l.length; i++) letter(i)])),
          const SizedBox(height: 12),
          Part('gd-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final l = _letters(c), n = l.length;
      final st = math.min(32.0, 280 / math.max(1, n - 1));
      final sh = math.min(16.0, 120 / math.max(1, n - 1));
      return [
        Tk('gd-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out),
        for (var i = 0; i < n; i++) ...() {
          final show = 40 + i * sh, swap = 260 + i * st;
          // The HTML's duration is fractional; Tk takes whole ms (≤ .5 ms off).
          final dur = (swap + 140 - show).round();
          return [
            // One opacity track per glyph: in, hold, out as its letter arrives.
            if (l[i] != ' ')
              Tk('gd-g$i', [
                const Kf(o: 0, off: 0, ease: Ease.out),
                Kf(o: 1, off: 140 / dur),
                Kf(o: 1, off: (swap - show) / dur, ease: Ease.exit),
                const Kf(o: 0, off: 1),
              ], dur: dur, ease: Ease.linear, delay: show),
            Tk('gd-t$i', const [Kf(o: 0, t: Tf(y: 5)), Kf(o: 1, t: Tf())], dur: 240, ease: Ease.out, delay: swap + 40),
          ];
        }(),
        _fadeUp('gd-tag', 260 + (n - 1) * st + 90, 260, 6),
      ];
    },
  ),

  // 3 — Prompt Chevron ---------------------------------------------------------
  SplashDef(
    id: 'ast-prompt-chevron',
    cat: 'assistant',
    sub: 'aicode',
    name: 'Prompt Chevron',
    line: 'A ">" prompt and its cursor blink twice where the name will be; the cursor stretches into the name\'s underline and the ">" rises above.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Caretline', 'tagline': 'Ask in plain words', 'mark': 'monogram', 'bg': '#f2efe6', 'ink': '#1d1b16', 'accent': '#c9502a', 'homeBg': '#faf8f3', 'homeInk': '#1d1b16'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Part('pc-chev',
            child: SvgPaint(
                viewBox: const Rect.fromLTWH(0, 0, 40, 40), width: 40, height: 40, shapes: [SvgShape.path('M10 6 28 20 10 34', stroke: c.accent, width: 6)])),
        const SizedBox(height: 22),
        Stack(clipBehavior: Clip.none, children: [
          Part('pc-word', child: Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 46))),
          Positioned(left: 0, right: 0, bottom: -10, height: 5, child: Part('pc-base', child: _box(double.infinity, 5, c.accent, 3))),
        ]),
        const SizedBox(height: 24),
        Part('pc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) {
      // Blink twice: on, off, on, off, on — short eased steps, then a hold.
      const blink = [
        Kf(o: 0, off: 0, ease: Ease.out), Kf(o: 1, off: .08),
        Kf(o: 1, off: .3, ease: Ease.out), Kf(o: 0, off: .38),
        Kf(o: 0, off: .48, ease: Ease.out), Kf(o: 1, off: .56),
        Kf(o: 1, off: .76, ease: Ease.out), Kf(o: 0, off: .84),
        Kf(o: 0, off: .92, ease: Ease.out), Kf(o: 1, off: 1),
      ];
      return [
        Tk('pc-chev', blink, dur: 520, ease: Ease.linear, delay: 20),
        Tk('pc-base', blink, dur: 520, ease: Ease.linear, delay: 20),
        // The prompt sits on the name row, then the ">" rises to its place.
        Tk('pc-chev', const [
          Kf(t: Tf(x: -14, y: 62), off: 0),
          Kf(t: Tf(x: -14, y: 62), off: .62, ease: Ease.out),
          Kf(t: Tf(), off: 1),
        ], dur: 840, ease: Ease.linear),
        // The cursor stretches out both ways into the underline.
        Tk('pc-base', const [
          Kf(t: Tf(x: 16, sx: .1), off: 0),
          Kf(t: Tf(x: 16, sx: .1), off: .62, ease: Ease.inOut),
          Kf(t: Tf(), off: 1),
        ], dur: 860, ease: Ease.linear),
        ..._nameIn('pc', 560),
      ];
    },
  ),

  // 4 — Indent Steps -----------------------------------------------------------
  SplashDef(
    id: 'ast-indent-steps',
    cat: 'assistant',
    sub: 'aicode',
    name: 'Indent Steps',
    line: 'Four short bars step in from the left margin one after another, each stopping at its own indent like lines of code.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tabwell', 'tagline': 'Neat code, step by step', 'mark': 'monogram', 'bg': '#0b1630', 'ink': '#e6ecf7', 'accent': '#ffb454', 'homeBg': '#f4f6fb', 'homeInk': '#0b1630'},
    build: (c) {
      const rows = [(0.0, 112.0, 26.0), (22.0, 120.0, 26.0), (44.0, 104.0, 0.0), (22.0, 148.0, 26.0)];
      final art = SizedBox(
        width: 170,
        height: 104,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final (i, (x, w, p)) in rows.indexed)
            Positioned(left: x, top: i * 30.0, width: w, height: 14, child: Part('is-bar$i', child: _box(w, 14, p != 0 ? _ink(c, p) : c.accent, 7))),
        ]),
      );
      return _col(c, art, pre: 'is', font: 'grotesk', size: 48, gap: 34);
    },
    intro: (c) => [
      for (final (i, x) in const [0.0, 22.0, 44.0, 22.0].indexed)
        Tk('is-bar$i', [Kf(o: 0, t: Tf(x: -(x + 18))), const Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: i * 80),
      ..._nameIn('is', 440),
    ],
  ),

  // 5 — Build Tick -------------------------------------------------------------
  SplashDef(
    id: 'ast-build-tick',
    cat: 'assistant',
    sub: 'aicode',
    name: 'Build Tick',
    line: 'A progress bar fills left to right, folds in to its middle and a check mark draws where it was.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Shipcheck', 'tagline': 'Builds you can trust', 'mark': 'check', 'bg': '#eef3f6', 'ink': '#13212e', 'accent': '#14805a', 'homeBg': '#f8fafb', 'homeInk': '#13212e'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 180, 112);
      // The disc and the bar turn about (90, 56): the SVG's centre.
      final art = SizedBox(
        width: 180,
        height: 112,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('bk-disc', child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(90, 56, 52, fill: _acc(c, 14))]))),
          Positioned.fill(
            child: Part('bk-bar',
                child: Stack(children: [
                  Positioned.fill(child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M18 56H162', stroke: _ink(c, 14), width: 10)])),
                  Positioned.fill(
                      child: Part.builder('bk-fill',
                          builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M18 56H162', stroke: c.accent, width: 10)]))),
                ])),
          ),
          Positioned.fill(
              child: Part.builder('bk-check',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M66 58 84 76 116 40', stroke: c.accent, width: 10)]))),
        ]),
      );
      return _col(c, art, pre: 'bk', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      // One opacity track for the bar: in, hold, out as it folds.
      Tk('bk-bar', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .18),
        Kf(o: 1, off: .8, ease: Ease.exit),
        Kf(o: 0, off: 1),
      ], dur: 640, ease: Ease.linear),
      Moves.draw('bk-fill', 40, 380, Ease.cb(.3, .6, .3, 1)),
      Tk('bk-bar', const [Kf(t: Tf(sx: 1)), Kf(t: Tf(sx: .08))], dur: 200, ease: Ease.inOut, delay: 440),
      Tk('bk-disc', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 500),
      Moves.draw('bk-check', 540, 280, Ease.out),
      ..._nameIn('bk', 520),
    ],
  ),

  // ===================== MEETING NOTES ========================================

  // 6 — Transcript Ribbon ------------------------------------------------------
  SplashDef(
    id: 'ast-transcript-ribbon',
    cat: 'assistant',
    sub: 'meetingai',
    name: 'Transcript Ribbon',
    line: 'Three rows of grey word bars slide up into a window, then one word lights up under a highlighter band.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Ribbonly', 'tagline': 'The moments worth keeping', 'mark': 'chat', 'bg': '#fbf7f1', 'ink': '#22201c', 'accent': '#e2a72e', 'homeBg': '#fffdf9', 'homeInk': '#22201c'},
    build: (c) {
      const W = 220.0;
      const rows = [
        [54.0, 80.0, 46.0],
        [64.0, 92.0, 40.0],
        [48.0, 72.0, 58.0],
      ];
      Widget row(int r) {
        final ws = rows[r];
        final total = ws.reduce((a, b) => a + b) + (ws.length - 1) * 10;
        var x = (W - total) / 2;
        final kids = <Widget>[];
        for (final (k, w) in ws.indexed) {
          final hot = r == 1 && k == 1;
          if (hot) {
            kids.add(Positioned(left: x - 6, top: -5, width: w + 12, height: 26, child: Part('tx-band', origin: Alignment.centerLeft, child: _box(w + 12, 26, c.accent, 8))));
          }
          kids.add(Positioned(left: x, top: 0, width: w, height: 16, child: _box(w, 16, _ink(c, 20), 8)));
          if (hot) kids.add(Positioned(left: x, top: 0, width: w, height: 16, child: Part('tx-lit', child: _box(w, 16, c.ink, 8))));
          x += w + 10;
        }
        return Positioned(left: 0, top: 12 + r * 36.0, width: W, height: 16, child: Part('tx-row$r', child: Stack(clipBehavior: Clip.none, children: kids)));
      }

      final art = ClipRect(child: SizedBox(width: W, height: 112, child: Stack(clipBehavior: Clip.none, children: [for (var r = 0; r < 3; r++) row(r)])));
      return _col(c, art, pre: 'tx', size: 48, gap: 28);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Tk('tx-row$i', const [Kf(o: 0, t: Tf(y: 30)), Kf(o: 1, t: Tf())], dur: 400, ease: Ease.out, delay: i * 90),
      // The highlighter sweeps across one word; the word turns full ink.
      Tk('tx-band', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 300, ease: Ease.inOut, delay: 400),
      _fadeIn('tx-lit', 480, 220),
      ..._nameIn('tx', 480),
    ],
  ),

  // 7 — Clock Note -------------------------------------------------------------
  SplashDef(
    id: 'ast-clock-note',
    cat: 'assistant',
    sub: 'meetingai',
    name: 'Clock Note',
    line: 'A clock arc sweeps the length of the meeting, then the clock folds away and a note card with that length flips down.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Halfhour', 'tagline': 'Every call, in one note', 'mark': 'chat', 'sale': '30 min', 'bg': '#1d1a2b', 'ink': '#f4f1ea', 'accent': '#ff8a5c', 'homeBg': '#f8f6f2', 'homeInk': '#1d1a2b'},
    build: (c) {
      final sale = c.a.sale ?? '';
      // The card: min-width 156, width max-content, padding 16 18. Its
      // max-content is the label row (dot 10 + gap 8 + the text); the bars
      // have no content, so they take 100 / 78 / 52 % of what that leaves.
      final tw = SplashFonts.measure(sale, face: SplashFace.sans, size: 14, weight: FontWeight.w600);
      final inner = math.max(156.0 - 36, 18 + tw);
      Widget bar(double w) => _box(w, 8, _ink(c, 26), 4);
      final card = SizedBox(
        width: inner + 36,
        child: Stack(children: [
          Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: _ink(c, 10), borderRadius: BorderRadius.circular(18)))),
          Positioned.fill(child: InsetShadow(spread: 1.5, color: _ink(c, 16), radius: 18)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                height: 14,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  _disc(10, c.accent),
                  const SizedBox(width: 8),
                  Line(sale, SplashFonts.sans(size: 14, weight: FontWeight.w600, color: c.ink, height: 1)),
                ]),
              ),
              const SizedBox(height: 10),
              bar(inner),
              const SizedBox(height: 10),
              bar(inner * .78),
              const SizedBox(height: 10),
              bar(inner * .52),
            ]),
          ),
        ]),
      );
      final frac = _clockFrac(c);
      final clock = Part('cn-clock',
          child: Part.builder('cn-arc',
              builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 132, 132), width: 132, height: 132, shapes: [
                    SvgShape.circle(66, 66, 58, stroke: _ink(c, 16), width: 8),
                    SvgShape.circle(66, 66, 58, stroke: c.accent, width: 8, start: -90, dash: Moves.lineDash, dashOffset: v.v ?? 1 - frac, pathLength: 1),
                    SvgShape.circle(66, 66, 6, fill: c.ink),
                  ])));
      // display: grid; place-items: center; perspective: 600px (origin the
      // box's centre); the card flips down from its top edge.
      final art = SizedBox(
        width: 180,
        height: 150,
        child: Perspective(
          depth: 600,
          child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
            clock,
            Part('cn-card', origin: Alignment.topCenter, child: card),
          ]),
        ),
      );
      return _col(c, art, pre: 'cn', size: 46, gap: 28);
    },
    intro: (c) {
      final frac = _clockFrac(c);
      return [
        // One opacity track for the clock: in, hold, out as it folds away.
        Tk('cn-clock', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .3),
          Kf(o: 1, off: .72, ease: Ease.exit),
          Kf(o: 0, off: 1),
        ], dur: 580, ease: Ease.linear),
        Tk('cn-clock', const [Kf(t: Tf(s: 1)), Kf(t: Tf(s: .82))], dur: 200, ease: Ease.inOut, delay: 400),
        Moves.dashMove('cn-arc', 1.02, 1 - frac, 40, 380, Ease.inOut),
        Tk('cn-card', const [Kf(o: 0, t: Tf(rotX: -80)), Kf(o: 1, t: Tf())], dur: 380, ease: Ease.out, delay: 460),
        ..._nameIn('cn', 540),
      ];
    },
  ),

  // 8 — Speaker Dots -----------------------------------------------------------
  SplashDef(
    id: 'ast-speaker-dots',
    cat: 'assistant',
    sub: 'meetingai',
    name: 'Speaker Dots',
    line: 'Three coloured dots sit in a triangle and pulse in turn like people talking, then line up as bullets with a note line each.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Turnwise', 'tagline': 'Who said what, in order', 'mark': 'chat', 'bg': '#eef1ec', 'ink': '#1f2a24', 'accent': '#4361e8', 'homeBg': '#f8faf7', 'homeInk': '#1f2a24'},
    build: (c) {
      final cols = [c.accent, c.ink, cmix(c.accent, .5, c.ink)];
      const ws = [118.0, 94.0, 106.0];
      final art = SizedBox(
        width: 176,
        height: 108,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++) Positioned(left: 44, top: 9 + i * 40.0, width: ws[i], height: 10, child: Part('sd-bar$i', child: _box(ws[i], 10, _ink(c, 24), 5))),
          for (var i = 0; i < 3; i++) Positioned(left: 13, top: 5 + i * 40.0, width: 18, height: 18, child: Part('sd-dot$i', child: _disc(18, cols[i]))),
        ]),
      );
      return _col(c, art, pre: 'sd', font: 'sans', size: 46, gap: 32);
    },
    intro: (c) {
      const tri = [(54.0, 22.0), (126.0, 22.0), (90.0, 84.0)];
      return [
        for (var i = 0; i < 3; i++) ...() {
          final dx = tri[i].$1 - 22, dy = tri[i].$2 - (14 + i * 40);
          final p = .2 + i * .14; // each speaker's turn
          return [
            Tk('sd-dot$i', const [Kf(o: 0), Kf(o: 1)], dur: 200, ease: Ease.out, delay: i * 50),
            Tk('sd-dot$i', [
              Kf(t: Tf(x: dx, y: dy, s: .6), off: 0, ease: Ease.out),
              Kf(t: Tf(x: dx, y: dy, s: 1), off: p - .08),
              Kf(t: Tf(x: dx, y: dy, s: 1), off: p, ease: Ease.out),
              Kf(t: Tf(x: dx, y: dy, s: 1.35), off: p + .07, ease: Ease.inOut),
              Kf(t: Tf(x: dx, y: dy, s: 1), off: p + .16),
              Kf(t: Tf(x: dx, y: dy, s: 1), off: .7, ease: Ease.inOut),
              const Kf(t: Tf(), off: 1),
            ], dur: 720, ease: Ease.linear),
          ];
        }(),
        for (var i = 0; i < 3; i++) _wipe('sd-bar$i', 560 + i * 50, 260),
        ..._nameIn('sd', 540),
      ];
    },
  ),

  // 9 — Bullet Drop ------------------------------------------------------------
  SplashDef(
    id: 'ast-bullet-drop',
    cat: 'assistant',
    sub: 'meetingai',
    name: 'Bullet Drop',
    line: 'A margin rule draws down a note, then three square bullets with their lines drop into place one after another.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Pointnote', 'tagline': 'Three points, not thirty', 'mark': 'chat', 'bg': '#26303b', 'ink': '#f3f5f7', 'accent': '#6fd6e6', 'homeBg': '#f5f7f9', 'homeInk': '#26303b'},
    build: (c) {
      const ws = [124.0, 100.0, 114.0];
      final art = SizedBox(
        width: 180,
        height: 120,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
              child: Part.builder('bd-rule',
                  builder: (_, v) => SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 180, 120), draw: v.draw, shapes: [SvgShape.path('M8 4V116', stroke: _acc(c, 60), width: 3)]))),
          for (var i = 0; i < 3; i++)
            Positioned(
              left: 24,
              top: 16 + i * 38.0,
              width: ws[i] + 30,
              height: 14,
              child: Part('bd-row$i',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned(left: 0, top: 1, width: 12, height: 12, child: _box(12, 12, c.accent, 3)),
                    Positioned(left: 26, top: 2, width: ws[i], height: 10, child: _box(ws[i], 10, _ink(c, 28), 5)),
                  ])),
            ),
        ]),
      );
      return _col(c, art, pre: 'bd', size: 48, gap: 30);
    },
    intro: (c) => [
      Moves.draw('bd-rule', 0, 340, Ease.out),
      for (var i = 0; i < 3; i++) ...[
        Tk('bd-row$i', const [Kf(o: 0), Kf(o: 1)], dur: 180, ease: Ease.out, delay: 100 + i * 100),
        Tk('bd-row$i', const [Kf(t: Tf(y: -24)), Kf(t: Tf())], spring: Spring.soft, delay: 100 + i * 100),
      ],
      ..._nameIn('bd', 480),
    ],
  ),

  // 10 — Talk to Text ----------------------------------------------------------
  SplashDef(
    id: 'ast-talk-to-text',
    cat: 'assistant',
    sub: 'meetingai',
    name: 'Talk to Text',
    line: 'A row of waveform bars rises once and flattens to a line, and three note lines write out where it was.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Spokenote', 'tagline': 'Talk freely, read later', 'mark': 'wave', 'bg': '#f7eef0', 'ink': '#2a1820', 'accent': '#b8355d', 'homeBg': '#fdf8f9', 'homeInk': '#2a1820'},
    build: (c) {
      const hs = [12.0, 22.0, 36.0, 50.0, 30.0, 62.0, 44.0, 72.0, 40.0, 58.0, 28.0, 46.0, 24.0, 16.0, 10.0];
      final x0 = (220 - (hs.length * 6 + (hs.length - 1) * 8)) / 2;
      const lines = [(200.0, 21.0), (168.0, 41.0), (118.0, 61.0)];
      final art = SizedBox(
        width: 220,
        height: 90,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final (i, (w, y)) in lines.indexed) Positioned(left: 10, top: y, width: w, height: 8, child: Part('tt-line$i', child: _box(w, 8, _ink(c, 26), 4))),
          for (final (i, h) in hs.indexed) Positioned(left: x0 + i * 14, top: 45 - h / 2, width: 6, height: h, child: Part('tt-bar$i', child: _box(6, h, c.accent, 3))),
        ]),
      );
      return _col(c, art, pre: 'tt', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) {
      const n = 15, mid = (n - 1) / 2;
      return [
        for (var i = 0; i < n; i++) ...[
          // One track each: in, hold, out as the wave flattens.
          Tk('tt-bar$i', const [
            Kf(o: 0, off: 0, ease: Ease.out),
            Kf(o: 1, off: .2),
            Kf(o: 1, off: .74, ease: Ease.exit),
            Kf(o: 0, off: 1),
          ], dur: 620, ease: Ease.linear, delay: (i - mid).abs() * 14),
          Tk('tt-bar$i', const [
            Kf(t: Tf(sy: .15), off: 0, ease: Ease.out),
            Kf(t: Tf(sy: 1), off: .38),
            Kf(t: Tf(sy: 1), off: .5, ease: Ease.inOut),
            Kf(t: Tf(sy: .08), off: 1),
          ], dur: 560, ease: Ease.linear, delay: (i - mid).abs() * 14),
        ],
        for (var i = 0; i < 3; i++) _wipe('tt-line$i', 440 + i * 70, 300, 4),
        ..._nameIn('tt', 520),
      ];
    },
  ),
];
