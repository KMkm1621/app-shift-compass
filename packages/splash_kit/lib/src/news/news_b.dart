// News and magazines splashes B (variants/nws-b.js) — local news and
// magazines. Local news is warm and trustworthy; magazines are editorial and
// unhurried: serif names, generous space, word staggers and hairline rules.
// Frame 0 is background only, the name lands last and holds still.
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

// ---- Local helpers (the nws-b.js helpers) -----------------------------------

/// nws-b.js `fadeUp` (default 320 ms, dy 10).
Tk _fadeUp(String part, num delay, [int dur = 320, double dy = 10]) => Moves.fadeUp(part, delay, dur, dy);

/// nws-b.js `fadeIn` (default 300 ms).
Tk _fadeIn(String part, num delay, [int dur = 300]) => Moves.fadeIn(part, delay, dur);

/// nws-b.js `draw` (default ease in-out).
Tk _draw(String part, num delay, int dur, [Curve ease = Ease.inOut]) => Moves.draw(part, delay, dur, ease);

/// nws-b.js `blurIn` (default 360 ms, dy 8, blur 6).
Tk _blurIn(String part, num delay, [int dur = 360, double dy = 8]) => Moves.blurIn(part, delay, dur, dy);

/// nws-b.js `col`: an object, the name (margin-top [gap]), the tagline
/// (margin-top 12) — `.sp-col` with gap 0, centred on screen.
Widget _col(SplashCtx c, Widget art, {String pre = 'x', double size = 48, double gap = 28}) => Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        art,
        SizedBox(height: gap),
        Part('$pre-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: size))),
        const SizedBox(height: 12),
        Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
      ]),
    );

/// nws-b.js `nameIn`: the name blurs in, the tagline rises 90 ms later.
List<Tk> _nameIn(String pre, num d) => [_blurIn('$pre-word', d, 380), _fadeUp('$pre-tag', d + 90, 300, 6)];

Widget _box(double w, double h, Color color, [BorderRadius r = BorderRadius.zero]) =>
    SizedBox(width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: color, borderRadius: r)));

Widget _dot(double d, Color color, [List<BoxShadow>? shadow]) =>
    SizedBox(width: d, height: d, child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow)));

String _city(SplashCtx c) => (c.a['city'] as String?) ?? '';

/// `String(c.a.brand).split(/\s+/).filter(Boolean)`.
List<String> _words(String s) => s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

/// `String(c.a.brand).charAt(0)`.
String _first(String s) => s.isEmpty ? '' : String.fromCharCode(s.runes.first);

// ---- Weather Corner ---------------------------------------------------------

/// The reading counted up to in five steps (`18°` → 14° … 18°); a
/// non-number just shows.
List<String> _cells(String raw) {
  final m = RegExp(r'^(-?\d+)(.*)$').firstMatch(raw);
  if (m == null) return [raw];
  final n = int.parse(m.group(1)!), rest = m.group(2)!;
  return [for (var i = 0; i < 5; i++) '${n - 4 + i}$rest'];
}

/// Eight rays, `M p(17) L p(24)` round the sun (toFixed(1), as the HTML).
final List<String> _rays = [
  for (var i = 0; i < 8; i++)
    () {
      final a = (i / 8) * math.pi * 2;
      String p(double r) => '${toFixed(26 + math.sin(a) * r)} ${toFixed(26 - math.cos(a) * r)}';
      return 'M${p(17)}L${p(24)}';
    }(),
];

// ---- Postmark ---------------------------------------------------------------

String _waveD(double y) => 'M0 ${y}c20-8 40 8 60 0s40 8 60 0 40 8 60 0 40 8 60 0';

final List<SplashDef> newsB = [
  // ===================== LOCAL NEWS ===========================================

  // 1 — Block Tiles ------------------------------------------------------------
  SplashDef(
    id: 'nws-block-tiles',
    cat: 'news',
    sub: 'localnews',
    name: 'Block Tiles',
    line: 'Nine neighbourhood tiles flip over one diagonal after another; the centre tile turns last and shows the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Cornerpost', 'tagline': 'News from your streets', 'mark': 'pin', 'bg': '#efeae0', 'ink': '#1f1d19', 'accent': '#b4532a', 'homeBg': '#faf7f1', 'homeInk': '#1f1d19'},
    build: (c) {
      const tone = [10, 16, 8, 14, 0, 12, 18, 9, 15];
      final art = SizedBox(
        width: 144,
        height: 144,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < tone.length; i++)
            Positioned(
              left: (i % 3) * 50.0,
              top: (i ~/ 3) * 50.0,
              width: 44,
              height: 44,
              child: Part('bk-t$i',
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: i == 4 ? c.accent : cmix(c.ink, tone[i] / 100, c.bg), borderRadius: BorderRadius.circular(9)),
                    child: i == 4 ? Part('bk-mark', child: Center(child: c.mark(size: 30, color: c.bg))) : const SizedBox.expand(),
                  )),
            ),
        ]),
      );
      return _col(c, art, pre: 'bk', size: 46, gap: 32);
    },
    intro: (c) => [
      // Each tile turns on its vertical axis, a diagonal at a time.
      for (var i = 0; i < 9; i++)
        Tk('bk-t$i', const [Kf(o: 0, t: Tf(persp: 400, rotY: -90)), Kf(o: 1, t: Tf(persp: 400, rotY: 0))],
            dur: 320, ease: Ease.out, delay: (i == 4 ? 5 : i ~/ 3 + i % 3) * 62),
      Tk('bk-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 280, ease: Ease.out, delay: 400),
      ..._nameIn('bk', 460),
    ],
  ),

  // 2 — Weather Corner ---------------------------------------------------------
  SplashDef(
    id: 'nws-weather-corner',
    cat: 'news',
    sub: 'localnews',
    name: 'Weather Corner',
    line: 'A sun turns in beside the city name while the temperature counts up to today’s reading; the name follows.',
    uses: const ['brand', 'tagline', 'colours', 'city', 'sale'],
    args: const {'brand': 'Porchlight', 'tagline': 'Your town, every morning', 'mark': 'pin', 'city': 'Wrenmoor', 'sale': '18°', 'bg': '#e9eef1', 'ink': '#18232b', 'accent': '#d98a1f', 'homeBg': '#f7f9fa', 'homeInk': '#18232b'},
    build: (c) {
      final cells = _cells(c.a.sale ?? '');
      final num = SplashFonts.grotesk(size: 40, weight: FontWeight.w700, height: 44 / 40, ls: -.02, color: c.ink).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
      const vb = Rect.fromLTWH(0, 0, 52, 52);
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: 52,
              height: 52,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned.fill(
                    child: Part('wc-rays', child: SvgPaint(viewBox: vb, width: 52, height: 52, shapes: [for (final d in _rays) SvgShape.path(d, stroke: c.accent, width: 3.5)]))),
                Positioned(left: 14, top: 14, width: 24, height: 24, child: Part('wc-core', child: _dot(24, c.accent))),
              ]),
            ),
            const SizedBox(width: 14),
            Part('wc-box',
                child: RollWindow(
                  height: 44,
                  child: Part('wc-col',
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        for (final t in cells) SizedBox(height: 44, child: Line(t, num)),
                      ])),
                )),
            const SizedBox(width: 14),
            // Its .8 opacity is replaced by its fade (fill both), as in the HTML.
            Part('wc-city', child: Line(_city(c), SplashFonts.sans(size: 15, weight: FontWeight.w600, height: 1.2, color: c.ink))),
          ]),
          const SizedBox(height: 34),
          Part('wc-word', child: Line(c.a.brand, SplashFonts.word(c.ink, size: 46))),
          const SizedBox(height: 12),
          Part('wc-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _cells(c.a.sale ?? '').length;
      return [
        Tk('wc-core', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out),
        Tk('wc-rays', const [Kf(o: 0, t: Tf(rot: -60, s: .85)), Kf(o: 1, t: Tf(rot: 0, s: 1))], dur: 560, ease: Ease.out, delay: 60),
        _fadeIn('wc-box', 80, 220),
        // The reading rolls up through the last few degrees and settles.
        Tk('wc-col', [const Kf(t: Tf(y: 0)), Kf(t: Tf(y: -(n - 1) * 44.0))], dur: 560, ease: Ease.out, delay: 100),
        _fadeUp('wc-city', 160, 320, 6),
        ..._nameIn('wc', 440),
      ];
    },
  ),

  // 3 — Postmark ---------------------------------------------------------------
  SplashDef(
    id: 'nws-postmark',
    cat: 'news',
    sub: 'localnews',
    name: 'Postmark',
    line: 'A round postmark with the town and the edition presses onto the screen and settles; wavy cancel lines draw through it.',
    uses: const ['brand', 'tagline', 'colours', 'city', 'sale'],
    args: const {'brand': 'Lettervale', 'tagline': 'Local stories, delivered', 'mark': 'paper', 'city': 'Halden Cross', 'sale': 'No. 214', 'bg': '#f2ede3', 'ink': '#23201b', 'accent': '#8a3b2e', 'homeBg': '#fbf8f2', 'homeInk': '#23201b'},
    build: (c) {
      const vb = Rect.fromLTWH(0, 0, 240, 176);
      final rule = _box(96, 1.5, c.accent);
      final art = SizedBox(
        width: 240,
        height: 176,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var i = 0; i < 3; i++)
            Positioned.fill(
                child: Part.builder('pm-wave$i',
                    builder: (_, v) => SvgPaint(viewBox: vb, width: 240, height: 176, draw: v.draw, shapes: [SvgShape.path(_waveD(70 + i * 18.0), stroke: c.accent, width: 3, opacity: .45)]))),
          Positioned(
            left: 32,
            top: 0,
            width: 176,
            height: 176,
            child: Transform.rotate(
              angle: -7 * math.pi / 180,
              child: Part('pm-press',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle, border: Border.all(color: c.accent, width: 3)))),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 128),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Line(_city(c), SplashFonts.sans(size: 12, weight: FontWeight.w700, height: 1.2, ls: .14, color: c.accent), upper: true),
                          const SizedBox(height: 8),
                          rule,
                          const SizedBox(height: 8),
                          Line(c.a.sale ?? '', SplashFonts.display(size: 24, weight: FontWeight.w600, height: 1, color: c.accent)),
                          const SizedBox(height: 8),
                          rule,
                          const SizedBox(height: 8),
                          Line('★ ★ ★', SplashFonts.sans(size: 12, weight: FontWeight.w700, height: 1, ls: .3, color: c.accent)),
                        ]),
                      ),
                    ),
                    // inset: 9px inside the 3 px border.
                    Positioned(
                        left: 12,
                        top: 12,
                        width: 152,
                        height: 152,
                        child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 1.5)))),
                  ])),
            ),
          ),
        ]),
      );
      return _col(c, art, pre: 'pm', size: 46, gap: 30);
    },
    intro: (c) => [
      // Pressed down: in a touch large, then flat on the page.
      Tk('pm-press', const [Kf(o: 0, t: Tf(s: 1.08)), Kf(o: 1, t: Tf(s: 1))], dur: 360, ease: Ease.out, delay: 20),
      for (var i = 0; i < 3; i++) _draw('pm-wave$i', 260 + i * 70, 420, Ease.out),
      ..._nameIn('pm', 440),
    ],
  ),

  // 4 — Notice Board -----------------------------------------------------------
  SplashDef(
    id: 'nws-notice-board',
    cat: 'news',
    sub: 'localnews',
    name: 'Notice Board',
    line: 'Two notices pin onto a community board one after another; the last, biggest one carries the name.',
    uses: const ['brand', 'tagline', 'colours', 'categories'],
    args: const {
      'brand': 'Townsheet',
      'tagline': 'What’s on near you',
      'mark': 'pin',
      'categories': ['Council', 'Markets', 'Schools', 'Events'],
      'bg': '#e8e2d6',
      'ink': '#22201c',
      'accent': '#2f5d50',
      'homeBg': '#f8f5ef',
      'homeInk': '#22201c'
    },
    build: (c) {
      const paper = Color(0xFFFFFDF8), dark = Color(0xFF22201C);
      final cats = c.a.categories;
      Widget pin(int i) => Part('nb-pin$i', child: _dot(12, c.accent, [cssShadow(0, 1, 2, const Color.fromRGBO(0, 0, 0, .25))]));
      Widget bar(double w) => _box(w, 3, dark.withValues(alpha: .22), BorderRadius.circular(2));
      // A small notice, 104 × 78, turned [r]° (its turn is its track's rest).
      Widget note(int i, double x, double y, String label) => Positioned(
            left: x,
            top: y,
            width: 104,
            height: 78,
            child: Part('nb-note$i',
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned.fill(
                      child: DecoratedBox(
                          decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(4), boxShadow: [cssShadow(0, 2, 6, const Color.fromRGBO(0, 0, 0, .12))]))),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      // text-align: centre (inherited from .sp-col), clipped to 80 px.
                      SizedBox(width: 80, child: ClipRect(child: Line(label, SplashFonts.sans(size: 13, weight: FontWeight.w700, height: 1.1, color: dark)))),
                      const SizedBox(height: 9),
                      bar(76),
                      const SizedBox(height: 6),
                      bar(56),
                    ]),
                  ),
                  Positioned(left: 46, top: -6, width: 12, height: 12, child: pin(i)),
                ])),
          );
      final art = SizedBox(
        width: 270,
        height: 232,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('nb-board',
                child: Stack(children: [
                  Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: cmix(c.ink, .09, c.bg), borderRadius: BorderRadius.circular(16)))),
                  Positioned.fill(child: InsetShadow(color: cmix(c.ink, .18, c.bg), spread: 1.5, radius: 16)),
                ])),
          ),
          note(0, 24, 24, cats.isNotEmpty ? cats[0] : ''),
          note(1, 142, 30, cats.length > 1 ? cats[1] : ''),
          Positioned(
            left: 0,
            right: 0,
            top: 156,
            child: Center(
              child: Part('nb-note2',
                  child: Stack(clipBehavior: Clip.none, children: [
                    Container(
                      constraints: const BoxConstraints(minWidth: 228),
                      padding: const EdgeInsets.fromLTRB(22, 25, 22, 18),
                      decoration: BoxDecoration(color: paper, borderRadius: BorderRadius.circular(5), boxShadow: [cssShadow(0, 3, 10, const Color.fromRGBO(0, 0, 0, .14))]),
                      child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                        Line(c.a.brand, SplashFonts.word(dark, size: 40)),
                      ]),
                    ),
                    Positioned(left: 0, right: 0, top: -6, height: 12, child: Center(child: SizedBox(width: 12, height: 12, child: pin(2)))),
                  ])),
            ),
          ),
        ]),
      );
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          art,
          const SizedBox(height: 18),
          Part('nb-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      const rs = [-4.0, 3.0, 0.0];
      return [
        _fadeIn('nb-board', 0, 280),
        // Each notice is put up: a little high and turned, then flat and pinned.
        for (var i = 0; i < 3; i++) ...[
          Tk('nb-note$i', [Kf(o: 0, t: Tf(y: -14, rot: rs[i] + 5, s: 1.04)), Kf(o: 1, t: Tf(rot: rs[i]))], dur: 340, ease: Ease.out, delay: 90 + i * 150),
          Tk('nb-pin$i', const [Kf(o: 0, t: Tf(s: 1.6)), Kf(o: 1, t: Tf(s: 1))], dur: 220, ease: Ease.out, delay: 90 + i * 150 + 180),
        ],
        _fadeUp('nb-tag', 620, 300, 6),
      ];
    },
  ),

  // ===================== MAGAZINES ============================================

  // 5 — Masthead Set -----------------------------------------------------------
  SplashDef(
    id: 'nws-masthead-set',
    cat: 'news',
    sub: 'magazines',
    name: 'Masthead Set',
    line: 'Two hairline rules draw out from the centre and the name’s serif words rise one by one from the baseline between them.',
    uses: const ['brand', 'tagline', 'colours', 'sale'],
    args: const {'brand': 'The Quiet Hour', 'tagline': 'Long reads, slowly made', 'mark': 'book', 'sale': 'Issue 27', 'bg': '#f4f0e8', 'ink': '#151311', 'accent': '#7a1f35', 'homeBg': '#fbf9f5', 'homeInk': '#151311'},
    build: (c) {
      final words = _words(c.a.brand);
      final st = SplashFonts.display(size: 46, weight: FontWeight.w600, height: 1, ls: -.02, color: c.ink);
      Widget rule(int i) => Part('ms-rule$i', child: _box(330, 1.5, c.ink.withValues(alpha: c.ink.a * .55)));
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Part('ms-kick', child: Line(c.a.sale ?? '', SplashFonts.sans(size: 12, weight: FontWeight.w600, height: 1, ls: .22, color: c.accent), upper: true)),
          const SizedBox(height: 16),
          rule(0),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 358),
            child: Wrap(alignment: WrapAlignment.center, spacing: 46 * .24, children: [
              // Each word in its own mask: padding .06em 0 .16em, overflow hidden.
              for (var i = 0; i < words.length; i++)
                ClipRect(child: Padding(padding: const EdgeInsets.only(top: 46 * .06, bottom: 46 * .16), child: Part('ms-w$i', child: Line(words[i], st)))),
            ]),
          ),
          const SizedBox(height: 10),
          rule(1),
          const SizedBox(height: 18),
          Part('ms-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
        ]),
      );
    },
    intro: (c) {
      final n = _words(c.a.brand).length;
      final step = math.min(110, 330 / math.max(1, n - 1));
      return [
        for (var i = 0; i < 2; i++) Tk('ms-rule$i', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 480, ease: Ease.inOut, delay: i * 60),
        _fadeIn('ms-kick', 120, 320),
        // A word stagger: each word rises out of its own baseline mask.
        for (var i = 0; i < n; i++) Tk('ms-w$i', const [Kf(o: 0, t: Tf(yp: 1.15)), Kf(o: 1, t: Tf(yp: 0))], dur: 460, ease: Ease.out, delay: 200 + i * step),
        _fadeUp('ms-tag', 540, 300, 6),
      ];
    },
  ),

  // 6 — Cover Lift -------------------------------------------------------------
  SplashDef(
    id: 'nws-cover-lift',
    cat: 'news',
    sub: 'magazines',
    name: 'Cover Lift',
    line: 'A magazine cover settles, then tilts open on its spine and lifts away, revealing the logo printed underneath.',
    uses: const ['brand', 'tagline', 'mark', 'colours', 'sale'],
    args: const {'brand': 'Folio & Fern', 'tagline': 'An editorial quarterly', 'mark': 'book', 'sale': 'Issue 09', 'bg': '#1b1a18', 'ink': '#f3efe7', 'accent': '#c9a66b', 'homeBg': '#f7f4ee', 'homeInk': '#1b1a18'},
    build: (c) {
      Color bgA(double o) => c.bg.withValues(alpha: c.bg.a * o);
      final art = SizedBox(
        width: 148,
        height: 196,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Part('cl-page',
                child: Stack(children: [
                  Positioned.fill(child: InsetShadow(color: cmix(c.ink, .3, c.bg), spread: 1.5, radius: 6)),
                  Center(child: Part('cl-mark', child: c.mark(size: 72, color: c.accent))),
                ])),
          ),
          Positioned.fill(
            child: Part('cl-cover',
                origin: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                  decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(6), boxShadow: [cssShadow(0, 10, 24, const Color.fromRGBO(0, 0, 0, .35))]),
                  // 162.5 px of content in the 160 px padding box: it runs into
                  // the bottom padding, as in the HTML (overflow visible).
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    // text-align: centre (inherited from .sp-col), clipped to 116 px.
                    SizedBox(width: 116, child: ClipRect(child: Line(c.a.sale ?? '', SplashFonts.sans(size: 12, weight: FontWeight.w700, height: 1, ls: .2, color: c.bg), upper: true))),
                    const SizedBox(height: 12),
                    _box(116, 1.5, bgA(.6)),
                    const SizedBox(height: 22),
                    _dot(84, bgA(.16)),
                    const SizedBox(height: 16),
                    _box(100, 4, bgA(.45), BorderRadius.circular(2)),
                    const SizedBox(height: 7),
                    _box(70, 4, bgA(.3), BorderRadius.circular(2)),
                  ]),
                  ),
                )),
          ),
        ]),
      );
      return _col(c, art, pre: 'cl', size: 46, gap: 30);
    },
    intro: (c) => [
      Tk('cl-page', const [Kf(o: 0), Kf(o: 1)], dur: 260, ease: Ease.out),
      // One opacity track: arrive, hold, fade as it lifts away.
      Tk('cl-cover', const [
        Kf(o: 0, off: 0, ease: Ease.out),
        Kf(o: 1, off: .26),
        Kf(o: 1, off: .62, ease: Ease.out),
        Kf(o: 0, off: 1),
      ], dur: 760, ease: Ease.linear),
      Tk('cl-cover', const [
        Kf(t: Tf(persp: 700, perspFirst: true, y: 10), off: 0, ease: Ease.out),
        Kf(t: Tf(persp: 700, perspFirst: true), off: .3, ease: Ease.inOut),
        Kf(t: Tf(persp: 700, perspFirst: true), off: .36, ease: Ease.inOut),
        Kf(t: Tf(persp: 700, perspFirst: true, x: -18, y: -26, rotY: -78), off: 1),
      ], dur: 760, ease: Ease.linear),
      Tk('cl-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 380, ease: Ease.out, delay: 380),
      ..._nameIn('cl', 460),
    ],
  ),

  // 7 — Page Turn --------------------------------------------------------------
  SplashDef(
    id: 'nws-page-turn',
    cat: 'news',
    sub: 'magazines',
    name: 'Page Turn',
    line: 'An open spread appears and its right page turns over to the left, uncovering the logo; the name sets below.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Leafward', 'tagline': 'Stories worth the turn', 'mark': 'monogram', 'bg': '#e6e1d8', 'ink': '#1a1815', 'accent': '#6b4b2e', 'homeBg': '#f8f6f2', 'homeInk': '#1a1815'},
    build: (c) {
      const w = 112.0, h = 150.0, paper = Color(0xFFFBF9F5), dark = Color(0xFF1A1815);
      const rl = BorderRadius.horizontal(left: Radius.circular(6)), rr = BorderRadius.horizontal(right: Radius.circular(6));
      final shadow = [cssShadow(0, 4, 12, const Color.fromRGBO(0, 0, 0, .1))];
      List<Widget> lines(int n, double w0) => [
            for (var i = 0; i < n; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              _box(i == n - 1 ? w0 : 80, 3, dark.withValues(alpha: .2), BorderRadius.circular(2)),
            ],
          ];
      Widget page(BoxDecoration d, Widget? inner, [EdgeInsets pad = const EdgeInsets.symmetric(vertical: 22, horizontal: 16)]) =>
          Container(width: w, height: h, padding: pad, decoration: d, child: inner);
      final front = page(
        const BoxDecoration(color: paper, borderRadius: rr),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // text-align: centre (inherited from .sp-col) in the 80 px column.
          SizedBox(width: 80, child: Line(_first(c.a.brand), SplashFonts.display(size: 22, weight: FontWeight.w600, height: 1, color: dark))),
          const SizedBox(height: 14),
          ...lines(5, 44),
        ]),
      );
      final back = page(const BoxDecoration(borderRadius: rl, gradient: LinearGradient(colors: [paper, Color(0xFFEFEBE4)])), null);
      final art = SizedBox(
        width: w * 2,
        height: h,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: 0,
              top: 0,
              child: Part('pt-left', child: page(BoxDecoration(color: paper, borderRadius: rl, boxShadow: shadow), Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines(7, 52))))),
          Positioned(
              left: w,
              top: 0,
              child: Part('pt-right',
                  child: page(BoxDecoration(color: paper, borderRadius: rr, boxShadow: shadow), Center(child: Part('pt-mark', child: c.mark(size: 60, color: c.accent))), EdgeInsets.zero))),
          // The leaf: its front turns away about the spine (backface hidden) …
          Positioned(left: w, top: 0, child: Part.builder('pt-front', origin: Alignment.centerLeft, builder: (_, v) => Backface(t: v.t, child: front))),
          // … and its back turns in from the right (backface hidden).
          Positioned(left: 0, top: 0, child: Part.builder('pt-back', origin: Alignment.centerRight, builder: (_, v) => Backface(t: v.t, child: back))),
          // Its opacity (.12) comes from its track.
          const Positioned(left: w - 1, top: 6, width: 2, height: h - 12, child: Part('pt-spine', child: ColoredBox(color: dark))),
        ]),
      );
      return _col(c, art, pre: 'pt', size: 46, gap: 34);
    },
    intro: (c) {
      const t = 520, d = 200;
      return [
        for (final s in const ['pt-left', 'pt-right']) Tk(s, const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 280, ease: Ease.out),
        Tk('pt-spine', const [Kf(o: 0), Kf(o: .12)], dur: 280, ease: Ease.out),
        Tk('pt-front', const [Kf(o: 0), Kf(o: 1)], dur: 280, ease: Ease.out),
        // The leaf: its front turns away about the spine, its back turns in.
        Tk('pt-front', const [Kf(t: Tf(persp: 900, perspFirst: true, rotY: 0)), Kf(t: Tf(persp: 900, perspFirst: true, rotY: -180))], dur: t, ease: Ease.inOut, delay: d),
        Tk('pt-back', const [Kf(t: Tf(persp: 900, rotY: 180)), Kf(t: Tf(persp: 900, rotY: 0))], dur: t, ease: Ease.inOut, delay: d),
        // Shown only once it faces the reader (its backface hides it before).
        Tk('pt-back', const [Kf(o: 0, off: 0), Kf(o: 0, off: .46), Kf(o: 1, off: .54), Kf(o: 1, off: 1)], dur: t, ease: Ease.linear, delay: d),
        Tk('pt-mark', const [Kf(o: 0, t: Tf(s: .92)), Kf(o: 1, t: Tf(s: 1))], dur: 340, ease: Ease.out, delay: 420),
        ..._nameIn('pt', 460),
      ];
    },
  ),

  // 8 — Drop Cap ---------------------------------------------------------------
  SplashDef(
    id: 'nws-drop-cap',
    cat: 'news',
    sub: 'magazines',
    name: 'Drop Cap',
    line: 'An oversized serif initial settles from 1.1 to 1 as the opening lines of a page set beside it; the full name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Amberline', 'tagline': 'Essays with room to breathe', 'mark': 'monogram', 'bg': '#f6f2ea', 'ink': '#171513', 'accent': '#9b2c2c', 'homeBg': '#fcfaf6', 'homeInk': '#171513'},
    build: (c) {
      const ws = [118.0, 104.0, 112.0, 86.0];
      final art = SizedBox(
        width: 220,
        height: 104,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: -6,
            width: 92,
            height: 110,
            // The 112 px line box is centred in the 110 px cell (1 px over each side).
            child: Part('dc-cap',
                child: OverflowBox(
                    minHeight: 0, maxHeight: double.infinity, child: Line(_first(c.a.brand), SplashFonts.display(size: 112, weight: FontWeight.w700, height: 1, color: c.accent)))),
          ),
          // Their opacity (.28) comes from their tracks.
          for (var i = 0; i < ws.length; i++)
            Positioned(left: 102, top: 8 + i * 24.0, width: ws[i], height: 4, child: Part('dc-l$i', child: _box(ws[i], 4, c.ink, BorderRadius.circular(2)))),
          Positioned(left: 0, top: 118, width: 220, height: 1.5, child: Part('dc-rule', child: _box(220, 1.5, c.ink.withValues(alpha: c.ink.a * .5)))),
        ]),
      );
      return _col(c, art, pre: 'dc', size: 48, gap: 44);
    },
    intro: (c) => [
      Tk('dc-cap', const [Kf(o: 0, t: Tf(s: 1.1)), Kf(o: 1, t: Tf(s: 1))], dur: 440, ease: Ease.out),
      for (var i = 0; i < 4; i++)
        Tk('dc-l$i', [Kf(o: 0, clip: ClipInset.pct(0, 1, 0, 0)), Kf(o: .28, clip: ClipInset.pct(0, 0, 0, 0))], dur: 340, ease: Ease.out, delay: 140 + i * 55),
      Tk('dc-rule', const [Kf(t: Tf(sx: 0)), Kf(t: Tf(sx: 1))], dur: 420, ease: Ease.inOut, delay: 220),
      ..._nameIn('dc', 440),
    ],
  ),

  // 9 — Column Rules -----------------------------------------------------------
  SplashDef(
    id: 'nws-column-rules',
    cat: 'news',
    sub: 'magazines',
    name: 'Column Rules',
    line: 'Four thin column rules draw from top to bottom like a page grid; the logo and name settle in the column between them.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Gutterline', 'tagline': 'Ideas, set in columns', 'mark': 'paper', 'bg': '#f5f3ee', 'ink': '#121212', 'accent': '#3b4a6b', 'homeBg': '#fbfaf7', 'homeInk': '#121212'},
    build: (c) {
      const rules = [(-158.0, 260.0, .3), (-132.0, 340.0, .55), (132.0, 340.0, .55), (158.0, 260.0, .3)];
      return Stack(fit: StackFit.expand, children: [
        // left: calc(50% + x), top: calc(50% − h / 2) on the 390 × 844 stage.
        StageBox(children: [
          for (var i = 0; i < rules.length; i++)
            Positioned(
              left: 195 + rules[i].$1,
              top: 422 - rules[i].$2 / 2,
              width: 1.5,
              height: rules[i].$2,
              child: Part('cr-r$i', origin: Alignment.topCenter, child: _box(1.5, rules[i].$2, c.ink.withValues(alpha: c.ink.a * rules[i].$3))),
            ),
        ]),
        _col(c, Part('cr-mark', child: c.mark(size: 64, color: c.accent)), pre: 'cr', size: 44, gap: 26),
      ]);
    },
    intro: (c) => [
      // Inner pair first, the outer pair a beat later.
      for (var i = 0; i < 4; i++) Tk('cr-r$i', const [Kf(t: Tf(sy: 0)), Kf(t: Tf(sy: 1))], dur: 560, ease: Ease.inOut, delay: (1 - const [0, 1, 1, 0][i]) * 90),
      Tk('cr-mark', const [Kf(o: 0, t: Tf(y: 8)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 260),
      ..._nameIn('cr', 420),
    ],
  ),

  // 10 — Ink Bloom -------------------------------------------------------------
  SplashDef(
    id: 'nws-ink-bloom',
    cat: 'news',
    sub: 'magazines',
    name: 'Ink Bloom',
    line: 'A single drop of ink falls, lands and spreads into a soft round blot that sharpens into the logo mark.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Driftink', 'tagline': 'Stories that spread slowly', 'mark': 'book', 'bg': '#f3f0ea', 'ink': '#141414', 'accent': '#1e2a44', 'homeBg': '#faf9f6', 'homeInk': '#141414'},
    build: (c) {
      final art = SizedBox(
        width: 128,
        height: 128,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: Part('ib-ring', child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 1.5))))),
          Positioned.fill(child: Part('ib-blot', child: _dot(128, c.accent))),
          Positioned(left: 57, top: 57, width: 14, height: 14, child: Part('ib-drop', child: _dot(14, c.accent))),
          Positioned.fill(child: Part('ib-mark', child: Center(child: c.mark(size: 60, color: c.bg)))),
        ]),
      );
      return _col(c, art, pre: 'ib', size: 46, gap: 30);
    },
    intro: (c) => [
      // The drop: falls in, then is absorbed by the blot (one track).
      Tk('ib-drop', const [
        Kf(o: 0, t: Tf(y: -70, sx: .8, sy: 1.2), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(y: 0, s: 1), off: .6, ease: Ease.out),
        Kf(o: 0, t: Tf(y: 0, s: 1.6), off: 1),
      ], dur: 340, ease: Ease.linear),
      // It spreads: a small soft blot grows and sharpens into a round.
      Tk('ib-blot', const [
        Kf(o: 0, t: Tf(s: .12), blur: 5, off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .2), blur: 5, off: .12, ease: Ease.out),
        Kf(o: 1, t: Tf(s: 1), blur: 0, off: 1),
      ], dur: 560, ease: Ease.linear, delay: 190),
      Tk('ib-ring', const [
        Kf(o: 0, t: Tf(s: .9), off: 0, ease: Ease.out),
        Kf(o: .35, t: Tf(s: 1.06), off: .4, ease: Ease.out),
        Kf(o: 0, t: Tf(s: 1.28), off: 1),
      ], dur: 560, ease: Ease.linear, delay: 380),
      Tk('ib-mark', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf(s: 1))], dur: 320, ease: Ease.out, delay: 480),
      ..._nameIn('ib', 470),
    ],
  ),
];
