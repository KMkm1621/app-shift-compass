// AI assistant splashes A (variants/ast-a.js) — AI chat and voice assistant.
// Same engine and rules as every set: frame 0 is background only, intro
// ≤ 1000 ms, one idea each, the name lands last and holds still.
// Calm and trustworthy, not "superintelligence": bubbles, dots, a caret, bars
// and lines drawn flat in the app's colours. No typed answers, no faces, no
// orbs or sparkles, no "thinking…" text; the voice splashes show a shape of
// sound, never a live microphone.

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

// ---- Local helpers (the ast-a.js helpers) -------------------------------------

/// ast-a.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// ast-a.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// ast-a.js `draw` (default ease inOut).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// `calm`: a soft in-out, like one breath.
final Curve _calm = Ease.cb(.45, 0, .25, 1);

/// The word style for `col`'s [font]: '' = Fraunces (`.sp-word`), 'sans',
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

/// `nameIn(c, pre, d)`: the name rises 8 px, the tagline 6 px 80 ms later.
List<Tk> _nameIn(String pre, num d) => [_fadeUp('$pre-word', d, 320, 8), _fadeUp('$pre-tag', d + 80, 300, 6)];

/// A box with a background and a border radius.
Widget _box(double w, double h, Color color, BorderRadius radius) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: radius)));

/// Reply Arc's arrow head: two short wings back from the end (56, 62), ±40°
/// round its heading, as the HTML writes them (`toFixed(1)`).
String _raHead() {
  const ex = 56.0, ey = 62.0;
  final hd = math.atan2(-10, 12) + math.pi;
  String wing(int s) {
    final a = hd + s * (40 * math.pi / 180);
    return '${(ex + math.cos(a) * 14).toStringAsFixed(1)} ${(ey + math.sin(a) * 14).toStringAsFixed(1)}';
  }

  return 'M${wing(-1)}L56 62L${wing(1)}';
}

/// Flatline Word's wave: a sine under an envelope that is quiet at both ends,
/// one point every 2 px (`toFixed(1)` as the HTML).
String _fwWave() {
  final pts = <String>[];
  for (var x = 0; x <= 220; x += 2) {
    final y = 30 + math.sin((x / 220) * math.pi * 7) * 24 * math.sin((x / 220) * math.pi);
    pts.add('$x ${y.toStringAsFixed(1)}');
  }
  return 'M${pts.join('L')}';
}

final List<SplashDef> assistantA = [
  // ===================== AI CHAT ==============================================

  // 1 — Bubble Bloom -----------------------------------------------------------
  SplashDef(
    id: 'ast-bubble-bloom',
    cat: 'assistant',
    sub: 'aichat',
    name: 'Bubble Bloom',
    line: 'One speech-bubble outline draws itself round, fills softly, its tail pops out, then the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Tellwick', 'tagline': 'Ask, and talk it through', 'mark': 'chat', 'bg': '#f6f3ee', 'ink': '#23201c', 'accent': '#3f6fd8', 'homeBg': '#fbfaf7', 'homeInk': '#23201c'},
    build: (c) {
      const vb = Rect.fromLTWH(-4, -4, 168, 140);
      final art = SizedBox(
        width: 168,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(left: 4, top: 4, child: Part('bb-fill', child: _box(160, 108, cmix(c.accent, .12, c.bg), BorderRadius.circular(26)))),
          Positioned.fill(
            child: Part.builder('bb-body',
                builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [
                      SvgShape.path('M56 108H26A26 26 0 0 1 0 82V26A26 26 0 0 1 26 0H134A26 26 0 0 1 160 26V82A26 26 0 0 1 134 108H82', stroke: c.accent, width: 5),
                    ])),
          ),
          // transform-origin: 73px 112px of the 168 × 140 box.
          Positioned.fill(
            child: Part('bb-tail',
                origin: const Alignment(73 / 168 * 2 - 1, 112 / 140 * 2 - 1),
                child: SvgPaint(viewBox: vb, shapes: [SvgShape.path('M56 108L48 130L82 108', stroke: c.accent, width: 5)])),
          ),
        ]),
      );
      return _col(c, art, pre: 'bb', size: 50, gap: 22);
    },
    intro: (c) => [
      _draw('bb-body', 0, 520, Ease.inOut),
      Tk('bb-fill', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 340),
      Tk('bb-tail', const [Kf(o: 0, t: Tf(s: .3)), Kf(o: 1, t: Tf(s: 1))], spring: Spring.soft, delay: 440),
      ..._nameIn('bb', 540),
    ],
  ),

  // 2 — Dots Handoff -----------------------------------------------------------
  SplashDef(
    id: 'ast-dots-handoff',
    cat: 'assistant',
    sub: 'aichat',
    name: 'Dots Handoff',
    line: 'Three typing dots appear, bounce once in a wave and merge into one disc that carries the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Dotwell', 'tagline': 'Your calm second mind', 'mark': 'chat', 'bg': '#14161f', 'ink': '#eef0f6', 'accent': '#9a8cff', 'homeBg': '#f6f6fa', 'homeInk': '#14161f'},
    build: (c) {
      Widget dot(int i) => Positioned(
            left: 41.0 + (i - 1) * 26,
            top: 41,
            child: Part('dh-b$i', child: Part('dh-s$i', child: _box(14, 14, c.accent, BorderRadius.circular(7)))),
          );
      final art = SizedBox(
        width: 96,
        height: 96,
        child: Stack(clipBehavior: Clip.none, children: [
          dot(0),
          dot(2),
          Positioned(
            left: 6,
            top: 6,
            child: Part('dh-b1', child: Part('dh-disk', child: _box(84, 84, c.accent, BorderRadius.circular(42)))),
          ),
          Positioned(left: 22, top: 22, child: Part('dh-mark', child: c.mark(size: 52, color: c.bg))),
        ]),
      );
      return _col(c, art, pre: 'dh', font: 'sans', size: 46, gap: 30);
    },
    intro: (c) => [
      // One bounce each, staggered: the typing wave, played once.
      for (var i = 0; i < 3; i++)
        Tk('dh-b$i', const [
          Kf(t: Tf(y: 0), off: 0, ease: Ease.out),
          Kf(t: Tf(y: -10), off: .45, ease: Ease.inOut),
          Kf(t: Tf(y: 0), off: 1),
        ], dur: 300, ease: Ease.linear, delay: 100 + i * 70),
      // The side dots appear, then slide into the centre and fade (one track).
      for (final i in const [0, 2])
        () {
          final d0 = i * 50, t = 720 - d0, dx = i != 0 ? -26.0 : 26.0;
          return Tk('dh-s$i', [
            const Kf(o: 0, t: Tf(x: 0, s: .5), off: 0, ease: Ease.out),
            Kf(o: 1, t: const Tf(x: 0, s: 1), off: 200 / t),
            Kf(o: 1, t: const Tf(x: 0, s: 1), off: (520 - d0) / t, ease: Ease.inOut),
            Kf(o: 0, t: Tf(x: dx, s: .7), off: 1),
          ], dur: t, ease: Ease.linear, delay: d0);
        }(),
      // The centre dot is the disc at 1/6 size: it appears, then grows.
      Tk('dh-disk', const [
        Kf(o: 0, t: Tf(s: .0833), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .1667), off: 200 / 810),
        Kf(o: 1, t: Tf(s: .1667), off: 490 / 810, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), off: 1),
      ], dur: 810, ease: Ease.linear, delay: 50),
      Tk('dh-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out, delay: 660),
      ..._nameIn('dh', 580),
    ],
  ),

  // 3 — Ping Pong --------------------------------------------------------------
  SplashDef(
    id: 'ast-ping-pong',
    cat: 'assistant',
    sub: 'aichat',
    name: 'Ping Pong',
    line: 'A plain bubble slides in from the left, a coloured one answers from the right, and both fold into the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Replyra', 'tagline': 'Back and forth, made easy', 'mark': 'chat', 'bg': '#eef5f1', 'ink': '#133229', 'accent': '#1f8a63', 'homeBg': '#f7fbf9', 'homeInk': '#133229'},
    build: (c) {
      Widget bubble(String part, double left, double top, Color fill, BorderRadius r, Color bar, double w1, double w2) => Positioned(
            left: left,
            top: top,
            child: Part(part,
                child: SizedBox(
                  width: 136,
                  height: 46,
                  child: Stack(children: [
                    Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: fill, borderRadius: r))),
                    Positioned(left: 20, top: 13, child: _box(w1, 7, bar, BorderRadius.circular(3.5))),
                    Positioned(left: 20, top: 26, child: _box(w2, 7, bar, BorderRadius.circular(3.5))),
                  ]),
                )),
          );
      const r23 = Radius.circular(23), r6 = Radius.circular(6);
      final art = SizedBox(
        width: 240,
        height: 140,
        child: Stack(clipBehavior: Clip.none, children: [
          // border-radius 23 23 23 6 / 23 23 6 23 (tl tr br bl).
          bubble('pp-l', 16, 14, cmix(c.ink, .11, c.bg), const BorderRadius.only(topLeft: r23, topRight: r23, bottomRight: r23, bottomLeft: r6), cmix(c.ink, .30, c.bg), 92, 60),
          bubble('pp-r', 88, 80, c.accent, const BorderRadius.only(topLeft: r23, topRight: r23, bottomRight: r6, bottomLeft: r23), cmix(c.bg, .55, c.accent), 96, 70),
          Positioned(left: 84, top: 34, child: Part('pp-mark', child: c.mark(size: 72, color: c.accent))),
        ]),
      );
      return _col(c, art, pre: 'pp', size: 48, gap: 24);
    },
    intro: (c) {
      Tk bubble(String part, double from, Tf to, int d, int t) => Tk(part, [
            Kf(o: 0, t: Tf(x: from), off: 0, ease: Ease.out),
            Kf(o: 1, t: const Tf(), off: 300 / t),
            Kf(o: 1, t: const Tf(), off: (520 - d) / t, ease: Ease.inOut),
            Kf(o: 0, t: to, off: 1),
          ], dur: t, ease: Ease.linear, delay: d);
      return [
        bubble('pp-l', -36, const Tf(x: 36, y: 33, s: .2), 0, 760),
        bubble('pp-r', 36, const Tf(x: -36, y: -33, s: .2), 140, 620),
        Tk('pp-mark', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 300, ease: Ease.out, delay: 620),
        ..._nameIn('pp', 600),
      ];
    },
  ),

  // 4 — Caret Sweep ------------------------------------------------------------
  SplashDef(
    id: 'ast-caret-sweep',
    cat: 'assistant',
    sub: 'aichat',
    name: 'Caret Sweep',
    line: 'A question box fades in; a text caret blinks twice inside it, then sweeps right, the name appears behind it and the caret rests at its end.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Caretly', 'tagline': 'Start with a question', 'mark': 'chat', 'bg': '#101010', 'ink': '#f5f2ea', 'accent': '#ffb648', 'homeBg': '#faf8f3', 'homeInk': '#101010'},
    build: (c) {
      final word = Line(c.a.brand, SplashFonts.wordSans(c.ink, size: 52));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // `.cs-field`: a 2 px outline, padding 14 28, radius 26. fitName
          // keeps the whole box inside the 358 px a name may span.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kNameMax),
            child: Part('cs-field',
                child: DecoratedBox(
                  decoration: BoxDecoration(border: Border.all(color: cmix(c.ink, .22, c.bg), width: 2), borderRadius: BorderRadius.circular(26)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
                    // `.cs-row`: as wide as the name, 52 tall (line-height 1).
                    child: Stack(clipBehavior: Clip.none, children: [
                      // Holds the row's size; `.cs-clip` (padding 8 6 12, margin
                      // −8 −6 −12) paints the name.
                      Opacity(opacity: 0, child: word),
                      Positioned(
                        left: -6,
                        top: -8,
                        right: -6,
                        bottom: -12,
                        child: Part('cs-clip', child: Padding(padding: const EdgeInsets.fromLTRB(6, 8, 6, 12), child: word)),
                      ),
                      // left −8, top 50 % − 27 = −1, 4 × 54.
                      Positioned(left: -8, top: -1, child: Part('cs-caret', child: _box(4, 54, c.accent, BorderRadius.circular(2)))),
                    ]),
                  ),
                )),
          ),
          const SizedBox(height: 18),
          Part('cs-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      // The name's width when the intro starts (`.cs-word` box), at most the
      // 358 px a name is fitted to less the box's 2 × 30.
      final w = math.min(SplashFonts.measure(c.a.brand, face: SplashFace.sans, size: 52, weight: FontWeight.w700, ls: -.03), kNameMax - 60);
      const t = 940;
      Kf k(double op, double ms) => Kf(o: op, off: ms / t, ease: Ease.out);
      return [
        Tk('cs-field', const [Kf(o: 0, t: Tf(s: .96)), Kf(o: 1, t: Tf())], dur: 300, ease: Ease.out),
        // Two blinks, on through the sweep, and it stays on at the name's end.
        Tk('cs-caret', [k(0, 0), k(1, 20), k(1, 130), k(0, 150), k(0, 220), k(1, 240), k(1, 330), k(0, 350), k(0, 400), k(1, 420), const Kf(o: 1, off: 1)],
            dur: t, ease: Ease.linear),
        Tk('cs-caret', [const Kf(t: Tf(x: 0)), Kf(t: Tf(x: toFixed(w + 12)))], dur: 420, ease: Ease.inOut, delay: 420),
        Tk('cs-clip', [Kf(clip: ClipInset.pct(0, 1, 0, 0)), Kf(clip: ClipInset.pct(0, 0, 0, 0))], dur: 420, ease: Ease.inOut, delay: 420),
        _fadeUp('cs-tag', 700, 280, 6),
      ];
    },
  ),

  // 5 — Thread Stitch ----------------------------------------------------------
  SplashDef(
    id: 'ast-thread-stitch',
    cat: 'assistant',
    sub: 'aichat',
    name: 'Thread Stitch',
    line: 'Two bubble outlines draw, one high on the left and one low on the right, and a thin line zig-zags down between them.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Seamwise', 'tagline': 'Every chat, one thread', 'mark': 'chat', 'bg': '#fbf4ec', 'ink': '#3a2418', 'accent': '#c0532b', 'homeBg': '#fffaf5', 'homeInk': '#3a2418'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 220, 196);
      final ol = cmix(c.ink, .55, c.bg);
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 220,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          // The rects set no linecap / linejoin: SVG's butt / miter.
          drawn('ts-a', SvgShape.rect(2, 2, 118, 52, rx: 22, stroke: ol, width: 4, cap: StrokeCap.butt, join: StrokeJoin.miter)),
          drawn('ts-z', SvgShape.path('M60 64L100 78 76 92 124 106 100 120 160 134', stroke: c.accent, width: 3.5)),
          drawn('ts-b', SvgShape.rect(100, 142, 118, 52, rx: 22, stroke: ol, width: 4, cap: StrokeCap.butt, join: StrokeJoin.miter)),
        ]),
      );
      return _col(c, art, pre: 'ts', size: 48, gap: 26);
    },
    intro: (c) => [
      _draw('ts-a', 0, 400, Ease.out),
      _draw('ts-z', 220, 400, Ease.inOut),
      _draw('ts-b', 460, 360, Ease.out),
      ..._nameIn('ts', 600),
    ],
  ),

  // 6 — Word Settle ------------------------------------------------------------
  SplashDef(
    id: 'ast-word-settle',
    cat: 'assistant',
    sub: 'aichat',
    name: 'Word Settle',
    line: 'The logo settles out of a slight blur, then the name\'s letters drop in one after another the same way and settle on one line.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Glyphmere', 'tagline': 'Words that land softly', 'mark': 'chat', 'bg': '#1f1a2e', 'ink': '#f6efe6', 'accent': '#e9a27c', 'homeBg': '#faf7f3', 'homeInk': '#1f1a2e'},
    build: (c) {
      final letters = c.a.brand.characters.toList();
      final style = SplashFonts.word(c.ink, size: 54);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('ws-mark', child: c.mark(size: 52, color: c.accent)),
          const SizedBox(height: 24),
          // data-role="name": the spelt name is zoomed to 358 px when longer.
          NameZoom(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < letters.length; i++) Part('ws-l$i', child: Line(letters[i] == ' ' ? ' ' : letters[i], style)),
            ]),
          ),
          const SizedBox(height: 14),
          Part('ws-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = c.a.brand.characters.length;
      final step = n > 1 ? math.min(55, 420 / (n - 1)) : 0.0;
      final last = step * (n - 1);
      return [
        Tk('ws-mark', const [Kf(o: 0, t: Tf(y: -12), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 380, ease: Ease.out),
        for (var i = 0; i < n; i++) Tk('ws-l$i', const [Kf(o: 0, t: Tf(y: -16), blur: 4), Kf(o: 1, t: Tf(), blur: 0)], dur: 400, ease: Ease.out, delay: 60 + i * step),
        _fadeUp('ws-tag', math.min(700, 60 + last + 240), 280, 6),
      ];
    },
  ),

  // 7 — Reply Arc --------------------------------------------------------------
  SplashDef(
    id: 'ast-reply-arc',
    cat: 'assistant',
    sub: 'aichat',
    name: 'Reply Arc',
    line: 'A curved reply arrow draws round under the logo and up to it, and the logo nudges once as it arrives.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Backwind', 'tagline': 'Replies that come round', 'mark': 'chat', 'bg': '#f7f2fa', 'ink': '#2b1838', 'accent': '#8c3fb5', 'homeBg': '#fcfafd', 'homeInk': '#2b1838'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 200, 160);
      Widget drawn(String part, SvgShape s) => Positioned.fill(child: Part.builder(part, builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [s])));
      final art = SizedBox(
        width: 200,
        height: 160,
        child: Stack(clipBehavior: Clip.none, children: [
          drawn('ra-arc', SvgShape.path('M164 112C150 150 54 154 42 104 38 86 44 72 56 62', stroke: c.accent, width: 5)),
          drawn('ra-head', SvgShape.path(_raHead(), stroke: c.accent, width: 5)),
          Positioned(left: 64, top: 14, child: Part('ra-mark', child: c.mark(size: 72, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'ra', size: 48, gap: 22);
    },
    intro: (c) {
      const t = 820;
      return [
        _fadeIn('ra-mark', 0, 320),
        // Settles in, waits for the arrow, then one nudge up-right and back.
        Tk('ra-mark', const [
          Kf(t: Tf(s: .92), off: 0, ease: Ease.out),
          Kf(t: Tf(s: 1), off: 320 / t),
          Kf(t: Tf(s: 1), off: 600 / t, ease: Ease.out),
          Kf(t: Tf(x: 5, y: -4), off: 680 / t, ease: Ease.inOut),
          Kf(t: Tf(), off: 1),
        ], dur: t, ease: Ease.linear),
        _draw('ra-arc', 100, 480, Ease.inOut),
        _draw('ra-head', 540, 160, Ease.out),
        ..._nameIn('ra', 560),
      ];
    },
  ),

  // ===================== VOICE ================================================

  // 8 — Breath Ring ------------------------------------------------------------
  SplashDef(
    id: 'ast-breath-ring',
    cat: 'assistant',
    sub: 'voiceai',
    name: 'Breath Ring',
    line: 'A thin ring grows slowly like an inhale and the logo appears inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Inhala', 'tagline': 'Speak when you are ready', 'mark': 'monogram', 'bg': '#0e1a1c', 'ink': '#eaf6f4', 'accent': '#5fd1b8', 'homeBg': '#f4faf9', 'homeInk': '#0e1a1c'},
    build: (c) {
      final art = SizedBox(
        width: 176,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('br-ring',
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 176, 176), shapes: [
                  SvgShape.circle(88, 88, 84, stroke: c.accent, width: 3),
                  SvgShape.circle(88, 88, 70, stroke: c.accent.withValues(alpha: c.accent.a * .28), width: 2),
                ])),
          ),
          Positioned(left: 56, top: 56, child: Part('br-mark', child: c.mark(size: 64, color: c.ink))),
        ]),
      );
      return _col(c, art, pre: 'br', size: 50, gap: 26);
    },
    intro: (c) => [
      _fadeIn('br-ring', 0, 300),
      Tk('br-ring', const [Kf(t: Tf(s: .7)), Kf(t: Tf(s: 1))], dur: 760, ease: _calm),
      Tk('br-mark', const [Kf(o: 0, t: Tf(s: .94)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 380),
      ..._nameIn('br', 540),
    ],
  ),

  // 9 — Bar Choir --------------------------------------------------------------
  SplashDef(
    id: 'ast-bar-choir',
    cat: 'assistant',
    sub: 'voiceai',
    name: 'Bar Choir',
    line: 'Five rounded bars rise in a staggered wave, overshoot a little and freeze into a steady equaliser shape.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Choirly', 'tagline': 'Say it out loud', 'mark': 'wave', 'bg': '#0b1d33', 'ink': '#eef4ff', 'accent': '#7fb2ff', 'homeBg': '#f4f7fc', 'homeInk': '#0b1d33'},
    build: (c) {
      const hs = [46.0, 80.0, 104.0, 80.0, 46.0];
      final art = SizedBox(
        width: 126,
        height: 110,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < hs.length; i++)
            Positioned(
              left: i * 28.0,
              top: (110 - hs[i]) / 2,
              child: Part('bc-bar$i', child: _box(14, hs[i], i % 4 != 0 ? c.accent : cmix(c.accent, .55, c.bg), BorderRadius.circular(7))),
            ),
        ]),
      );
      return _col(c, art, pre: 'bc', font: 'grotesk', size: 48, gap: 30);
    },
    intro: (c) => [
      for (var i = 0; i < 5; i++) ...[
        Tk('bc-bar$i', const [Kf(o: 0), Kf(o: 1)], dur: 140, ease: Ease.out, delay: i * 70),
        Tk('bc-bar$i', const [
          Kf(t: Tf(sy: 0), off: 0, ease: Ease.out),
          Kf(t: Tf(sy: 1.22), off: .45, ease: Ease.inOut),
          Kf(t: Tf(sy: .9), off: .75, ease: Ease.out),
          Kf(t: Tf(sy: 1), off: 1),
        ], dur: 520, ease: Ease.linear, delay: i * 70),
      ],
      ..._nameIn('bc', 560),
    ],
  ),

  // 10 — Flatline Word ---------------------------------------------------------
  SplashDef(
    id: 'ast-flatline-word',
    cat: 'assistant',
    sub: 'voiceai',
    name: 'Flatline Word',
    line: 'A flat line wobbles up into a waveform, flattens again and shrinks into the underline of the name.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Hushwave', 'tagline': 'Talk, it listens', 'mark': 'wave', 'bg': '#f2f0ea', 'ink': '#1c1c1c', 'accent': '#d23f34', 'homeBg': '#faf9f6', 'homeInk': '#1c1c1c'},
    build: (c) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // As wide as the name, 52 tall; the wave and the line are centred
        // 12 px under it (top: calc(100% + 12px), margin-top −30 / −1.5).
        Stack(clipBehavior: Clip.none, children: [
          Part('fw-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 52))),
          Positioned(
            left: 0,
            right: 0,
            top: 52 + 12 - 30,
            height: 60,
            child: OverflowBox(
              minWidth: 220,
              maxWidth: 220,
              child: Part('fw-wave',
                  child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 220, 60), width: 220, height: 60, shapes: [SvgShape.path(_fwWave(), stroke: c.accent, width: 3)])),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 52 + 12 - 1.5,
            height: 3,
            child: OverflowBox(minWidth: 220, maxWidth: 220, child: Part('fw-line', child: _box(220, 3, c.accent, BorderRadius.circular(1.5)))),
          ),
        ]),
        const SizedBox(height: 28),
        Part('fw-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    ),
    intro: (c) {
      // The name's width when the intro starts (`.fw-word` box), at most the
      // 358 px a name is fitted to.
      final w = math.min(SplashFonts.measure(c.a.brand, size: 52, weight: FontWeight.w600, ls: -.02), kNameMax);
      final r = toFixed(math.max(.2, w / 220), 3);
      const t = 920;
      Kf o(double op, double ms, [Curve ease = Ease.out]) => Kf(o: op, off: ms / t, ease: ease);
      return [
        // The flat line: draws out from the centre, hands over to the wave,
        // comes back as it flattens, then shrinks to the name's width.
        Tk('fw-line', [
          const Kf(t: Tf(sx: 0), off: 0, ease: Ease.out),
          const Kf(t: Tf(sx: 1), off: 240 / t),
          const Kf(t: Tf(sx: 1), off: 720 / t, ease: Ease.out),
          Kf(t: Tf(sx: r), off: 1),
        ], dur: t, ease: Ease.linear),
        Tk('fw-line', [o(0, 0), o(1, 40), o(1, 260), o(0, 340), o(0, 620), o(1, 700), const Kf(o: 1, off: 1)], dur: t, ease: Ease.linear),
        Tk('fw-wave', const [
          Kf(t: Tf(sy: .06), off: 0, ease: Ease.out),
          Kf(t: Tf(sy: 1), off: .45, ease: Ease.inOut),
          Kf(t: Tf(sy: .06), off: 1),
        ], dur: 500, ease: Ease.linear, delay: 220),
        Tk('fw-wave', const [
          Kf(o: 0, off: 0, ease: Ease.out),
          Kf(o: 1, off: .2),
          Kf(o: 1, off: .78, ease: Ease.exit),
          Kf(o: 0, off: 1),
        ], dur: 500, ease: Ease.linear, delay: 220),
        _fadeUp('fw-word', 640, 300, 6),
        _fadeUp('fw-tag', 700, 280, 6),
      ];
    },
  ),
];
