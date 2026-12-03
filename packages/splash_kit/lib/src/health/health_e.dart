// Health splashes E (variants/hlt-e.js) — women's health, telehealth, mental
// health, wearables. Calm and warm: no bounce, slow ease-out, low-contrast
// motion; every number shown is a decorative arg (`sale`).
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../engine/args.dart';
import '../engine/css.dart';
import '../engine/ease.dart';
import '../engine/effects.dart';
import '../engine/moves.dart';
import '../engine/paint.dart';
import '../engine/splash.dart';
import '../engine/svg.dart';
import '../engine/text.dart';
import '../engine/timeline.dart';

// ---- Local helpers (the hlt-e.js helpers) -------------------------------------

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);
const _clear = Color(0x00000000);

Widget _at(double l, double t, double w, double h, Widget child) => Positioned(left: l, top: t, width: w, height: h, child: child);

/// The 390 × 844 phone (absolute stage coordinates).
Widget _stage(List<Widget> children) => StageBox(children: children);

Widget _dot(Color color, {List<BoxShadow>? shadow}) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: shadow));

/// `nameBlock(c, cls, top, size, gap, wordCls)`: the name over the tagline,
/// centred on a full-width row whose top is [top].
Widget _nameBlock(SplashCtx c, String pre, double top, {double size = 48, double gap = 12, SplashFace face = SplashFace.display}) {
  final style = switch (face) {
    SplashFace.display => SplashFonts.word(c.ink, size: size),
    SplashFace.sans => SplashFonts.wordSans(c.ink, size: size),
    SplashFace.grotesk => SplashFonts.wordGrotesk(c.ink, size: size),
  };
  return Positioned(
    left: 0,
    right: 0,
    top: top,
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Part('$pre-word', child: Line(c.a.brand, style)),
      SizedBox(height: gap),
      Part('$pre-tag', child: Line(c.a.tagline, SplashFonts.tag(c.muted))),
    ]),
  );
}

/// `nameIn(c, cls, at)`: the name blurs in, the tagline rises 80 ms after.
List<Tk> _nameIn(String pre, [num at = 600]) => [
      Moves.blurIn('$pre-word', at, 360, 8),
      Moves.fadeUp('$pre-tag', at + 80, 280, 6),
    ];


/// Petal bloom's six translucent discs (r 50), `mix-blend-mode: multiply`
/// inside the flower (its animated transform makes it a stacking context,
/// so the petals multiply with each other, not with the background).
Widget _petals(Color color, List<Offset> pos) => BlendGroup(
      child: Stack(clipBehavior: Clip.none, children: [
        for (var i = 0; i < pos.length; i++)
          Positioned(
            left: 110 + pos[i].dx - 50,
            top: 110 + pos[i].dy - 50,
            width: 100,
            height: 100,
            child: Builder(
              builder: (ctx) => BlendLayer(
                mode: BlendMode.multiply,
                values: Part.valuesOf(ctx, 'pb2-petal$i'),
                child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              ),
            ),
          ),
      ]),
    );

final List<SplashDef> healthE = [
  // ===================== WOMEN'S HEALTH =======================================

  // 1 — Petal bloom: six soft translucent circles open out of one point into
  // an overlapping bloom; the name settles beneath.
  SplashDef(
    id: 'hlt-petal-bloom',
    cat: 'health',
    sub: 'womens',
    name: 'Petal bloom',
    line: 'Six soft translucent circles open out of one point into an overlapping bloom; the name settles beneath.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Bloomday', 'tagline': 'Know your rhythm', 'mark': 'knot', 'bg': '#fbefea', 'ink': '#3d1a2a', 'accent': '#d9607e', 'muted': '#86606c', 'homeBg': '#fffaf8', 'homeInk': '#3d1a2a'},
    build: (c) => _stage([
      _at(
        85,
        236,
        220,
        220,
        Part('pb2-flower',
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: _petals(c.accent, _petalPos)),
              _at(94, 94, 32, 32, Part('pb2-core', child: _dot(c.bg))),
            ])),
      ),
      _nameBlock(c, 'pb2', 492, size: 50),
    ]),
    intro: (c) => [
      Tk('pb2-flower', const [Kf(t: Tf(rot: -30)), Kf(t: Tf())], dur: 900, ease: Ease.out),
      for (var i = 0; i < 6; i++) ...[
        // data-x / data-y are toFixed(1) of the petal offsets.
        Tk('pb2-petal$i', [Kf(t: Tf(x: -_petalPos[i].dx, y: -_petalPos[i].dy, s: .8)), const Kf(t: Tf())], dur: 720, ease: Ease.out, delay: 40 + i * 30),
        Tk('pb2-petal$i', const [Kf(o: 0), Kf(o: .3)], dur: 360, ease: Ease.out, delay: 40 + i * 30),
      ],
      Tk('pb2-core', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 420, ease: Ease.out, delay: 420),
      ..._nameIn('pb2', 600),
    ],
  ),

  // 2 — Orbit arc: a soft orbit draws; a dot travels round it, trailing an
  // arc, and settles at today's phase.
  SplashDef(
    id: 'hlt-orbit-arc',
    cat: 'health',
    sub: 'womens',
    name: 'Orbit arc',
    line: 'A soft orbit draws; a dot travels round it, trailing an arc, and settles at today\'s phase.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Phasewell', 'tagline': 'Your cycle, gently tracked', 'mark': 'globe', 'bg': '#2b1630', 'ink': '#fbeef4', 'accent': '#f4a3bf', 'muted': '#c9a9bb', 'sale': 'Day 14', 'homeBg': '#fff8fb', 'homeInk': '#2b1630'},
    build: (c) {
      const r = 96.0, cc = 120.0, deg = 200.0;
      final a = (deg - 90) * math.pi / 180;
      final ex = toFixed(cc + r * math.cos(a)), ey = toFixed(cc + r * math.sin(a));
      const vb = Rect.fromLTWH(0, 0, 240, 240);
      return _stage([
        _at(
          75,
          232,
          240,
          240,
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
              child: Part.builder('oa-ring',
                  builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.ellipse(cc, cc, r, r, rot: -90, stroke: c.ink.withValues(alpha: .18), width: 2)])),
            ),
            for (var i = 0; i < 4; i++)
              () {
                final b = (i * 90 - 90) * math.pi / 180;
                final x = toFixed(cc + r * math.cos(b)), y = toFixed(cc + r * math.sin(b));
                return _at(x - 4, y - 4, 8, 8, Part('oa-tick$i', child: _dot(c.ink.withValues(alpha: .35))));
              }(),
            Positioned.fill(
              child: Part.builder('oa-arc',
                  builder: (_, v) => SvgPaint(
                      viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M$cc ${cc - r}A$r $r 0 1 1 $ex $ey', stroke: c.accent, width: 6)])),
            ),
            Positioned.fill(
              child: Part('oa-spin',
                  child: Stack(clipBehavior: Clip.none, children: [
                    _at(cc - 17, cc - r - 17, 34, 34, Part('oa-halo', child: _dot(c.accent.withValues(alpha: .25)))),
                    _at(cc - 10, cc - r - 10, 20, 20, Part('oa-dot', child: _dot(c.accent, shadow: [BoxShadow(color: c.bg, spreadRadius: 4)]))),
                  ])),
            ),
            Positioned.fill(
              child: Part('oa-day',
                  child: Center(child: Line(c.a.sale ?? '', SplashFonts.display(size: 30, weight: FontWeight.w600, color: c.ink, height: 1, ls: -.01)))),
            ),
          ]),
        ),
        _nameBlock(c, 'oa', 512, size: 46),
      ]);
    },
    intro: (c) => [
      Moves.draw('oa-ring', 0, 520, Ease.out),
      for (var i = 0; i < 4; i++) Moves.fadeIn('oa-tick$i', 120 + i * 50, 260),
      Moves.fadeIn('oa-dot', 140, 160),
      Tk('oa-spin', const [Kf(t: Tf(rot: 0)), Kf(t: Tf(rot: 200))], dur: 680, ease: Ease.inOut, delay: 160),
      Moves.draw('oa-arc', 160, 680, Ease.inOut),
      // The halo's own opacity (.25) is in its colour; the track runs 0 → 1.
      Tk('oa-halo', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 640),
      Moves.fadeUp('oa-day', 420, 360, 6),
      ..._nameIn('oa', 600),
    ],
  ),

  // ===================== TELEHEALTH ===========================================

  // 3 — Plus assemble: the four arms of a rounded plus slide in from four
  // sides and meet in a soft disc; the name follows.
  SplashDef(
    id: 'hlt-plus-assemble',
    cat: 'health',
    sub: 'telehealth',
    name: 'Plus assemble',
    line: 'The four arms of a rounded plus slide in from four sides and meet in a soft disc; the name follows.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {'brand': 'Kindcare', 'tagline': 'Care that comes to you', 'mark': 'monogram', 'bg': '#e8f3f0', 'ink': '#103a36', 'accent': '#1f8f7e', 'muted': '#4d6e69', 'homeBg': '#f7fbfa', 'homeInk': '#103a36'},
    build: (c) {
      const t = 46.0, l = 140.0, m = (l - t) / 2, half = l / 2;
      const r = Radius.circular(16);
      Widget arm(String k, double x, double y, double w, double h, BorderRadius br) =>
          _at(x, y, w, h, Part(k, child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: br))));
      return _stage([
        _at(95, 250, 200, 200, Part('pa-disc', child: _dot(cmix(c.accent, .12, c.bg)))),
        _at(
          195 - half,
          350 - half,
          l,
          l,
          Stack(clipBehavior: Clip.none, children: [
            _at(m, m, t, t, Part('pa-core', child: DecoratedBox(decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(6))))),
            arm('pa-t', m, 0, t, half + 1, const BorderRadius.only(topLeft: r, topRight: r)),
            arm('pa-b', m, half - 1, t, half + 1, const BorderRadius.only(bottomLeft: r, bottomRight: r)),
            arm('pa-l', 0, m, half + 1, t, const BorderRadius.only(topLeft: r, bottomLeft: r)),
            arm('pa-r', half - 1, m, half + 1, t, const BorderRadius.only(topRight: r, bottomRight: r)),
          ]),
        ),
        _nameBlock(c, 'pa', 492, size: 48),
      ]);
    },
    intro: (c) {
      const from = {'pa-t': Tf(y: -56), 'pa-b': Tf(y: 56), 'pa-l': Tf(x: -56), 'pa-r': Tf(x: 56)};
      const order = ['pa-t', 'pa-r', 'pa-b', 'pa-l'];
      return [
        Tk('pa-disc', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 560, ease: Ease.out),
        Tk('pa-core', const [Kf(o: 0, t: Tf(s: .6)), Kf(o: 1, t: Tf())], dur: 320, ease: Ease.out, delay: 40),
        for (var i = 0; i < 4; i++) ...[
          Tk(order[i], [Kf(t: from[order[i]]), const Kf(t: Tf())], dur: 560, ease: Ease.out, delay: 60 + i * 50),
          Tk(order[i], const [Kf(o: 0), Kf(o: 1)], dur: 240, ease: Ease.out, delay: 60 + i * 50),
        ],
        ..._nameIn('pa', 600),
      ];
    },
  ),

  // 4 — Capsule join: the two halves of a capsule glide together and meet
  // with a soft click; the logo appears inside.
  SplashDef(
    id: 'hlt-capsule-join',
    cat: 'health',
    sub: 'telehealth',
    name: 'Capsule join',
    line: 'The two halves of a capsule glide together and meet with a soft click; the logo appears inside.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Medora', 'tagline': 'Refills and care, at home', 'mark': 'spark', 'bg': '#f0effa', 'ink': '#211d4a', 'accent': '#5a52d0', 'muted': '#5f5b80', 'homeBg': '#fafaff', 'homeInk': '#211d4a'},
    build: (c) {
      const w = 236.0, h = 88.0;
      final deep = cmix(c.accent, .72, _black);
      Widget shine(double l, double r, double o) => Positioned(
          left: l, right: r, top: 14, height: 10, child: DecoratedBox(decoration: BoxDecoration(color: _white.withValues(alpha: o), borderRadius: BorderRadius.circular(5))));
      return _stage([
        _at(
          105,
          410,
          180,
          16,
          Part('cj-shadow',
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4, tileMode: TileMode.decal),
                child: DecoratedBox(
                    decoration: BoxDecoration(color: cmix(c.ink, .1, _clear), borderRadius: const BorderRadius.all(Radius.elliptical(90, 8)))),
              )),
        ),
        _at(
          195 - w / 2,
          350 - h / 2,
          w,
          h,
          Part('cj-cap',
              child: Stack(clipBehavior: Clip.none, children: [
                _at(
                    0,
                    0,
                    w / 2 + 1,
                    h,
                    Part('cj-l',
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: c.accent, borderRadius: const BorderRadius.horizontal(left: Radius.circular(h / 2))),
                          child: Stack(children: [shine(24, 6, .22)]),
                        ))),
                _at(
                    w / 2,
                    0,
                    w / 2,
                    h,
                    Part('cj-r',
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: deep, borderRadius: const BorderRadius.horizontal(right: Radius.circular(h / 2))),
                          child: Stack(children: [shine(6, 24, .14)]),
                        ))),
                Positioned.fill(child: Part('cj-mark', child: Center(child: c.mark(size: 50, color: _white)))),
              ])),
        ),
        _nameBlock(c, 'cj', 478, size: 48),
      ]);
    },
    intro: (c) => [
      Tk('cj-l', const [Kf(o: 0, t: Tf(x: -64)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.out, delay: 30),
      Tk('cj-r', const [Kf(o: 0, t: Tf(x: 64)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.out, delay: 30),
      Moves.fadeIn('cj-shadow', 120, 400),
      // The click: one short, gentle squeeze — no overshoot past rest.
      Tk('cj-cap', const [
        Kf(t: Tf(), off: 0, ease: Ease.out),
        Kf(t: Tf(sx: 1.035, sy: .97), off: .35, ease: Ease.out),
        Kf(t: Tf(), off: 1),
      ], dur: 260, ease: Ease.linear, delay: 480),
      Tk('cj-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf())], dur: 360, ease: Ease.out, delay: 520),
      ..._nameIn('cj', 600),
    ],
  ),

  // 5 — Appointment tick: a date tile flips down onto the screen and a check
  // draws in a badge beneath it: booked.
  SplashDef(
    id: 'hlt-appointment-tick',
    cat: 'health',
    sub: 'telehealth',
    name: 'Appointment tick',
    line: 'A date tile flips down onto the screen and a check draws in a badge beneath it: booked.',
    uses: const ['brand', 'tagline', 'sale', 'weekday', 'day', 'colours'],
    args: const {
      'brand': 'Visitly',
      'tagline': 'Book a visit in a minute',
      'mark': 'check',
      'bg': '#fbf6ee',
      'ink': '#25261f',
      'accent': '#22775a',
      'muted': '#6c6a5f',
      'weekday': 'Thu',
      'day': '12',
      'sale': '9:30 am',
      'homeBg': '#fffdf9',
      'homeInk': '#25261f',
    },
    build: (c) {
      final weekday = (c.a['weekday'] as String?) ?? 'Thu';
      final day = (c.a['day'] as String?) ?? '12';
      return _stage([
        _at(
          115,
          236,
          160,
          176,
          // The parent's perspective (origin its centre); the tile turns
          // about its top edge.
          Perspective(
            depth: 900,
            child: Part('at-tile',
                origin: Alignment.topCenter,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: _white, borderRadius: BorderRadius.circular(22), boxShadow: [cssShadow(0, 18, 36, cmix(c.ink, .14, _clear))]),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Column(children: [
                      SizedBox(
                        height: 46,
                        width: double.infinity,
                        child: ColoredBox(
                            color: c.accent,
                            child: Center(
                                child: Line(weekday, SplashFonts.grotesk(size: 13, weight: FontWeight.w700, color: _white, height: 1, ls: .16), upper: true))),
                      ),
                      const SizedBox(height: 14),
                      Line(day, SplashFonts.display(size: 62, weight: FontWeight.w600, color: c.ink, height: 1, ls: -.02)),
                      const SizedBox(height: 6),
                      Line(c.a.sale ?? '', SplashFonts.sans(size: 14, weight: FontWeight.w500, color: c.muted, height: 1)),
                    ]),
                  ),
                )),
          ),
        ),
        _at(
          167,
          394,
          56,
          56,
          Part('at-badge',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: c.bg, spreadRadius: 5)]),
                child: Part.builder('at-check',
                    builder: (_, v) => SvgPaint(
                        viewBox: const Rect.fromLTWH(0, 0, 56, 56),
                        width: 56,
                        height: 56,
                        draw: v.draw,
                        shapes: const [SvgShape.path('M17 29l7.5 7.5L39 21', stroke: _white, width: 5)])),
              )),
        ),
        _nameBlock(c, 'at', 486, size: 48),
      ]);
    },
    intro: (c) => [
      Tk('at-tile', const [Kf(o: 0, t: Tf(rotX: -88)), Kf(o: 1, t: Tf(rotX: -40), off: .3), Kf(o: 1, t: Tf())], dur: 560, ease: Ease.out),
      Tk('at-badge', const [Kf(o: 0, t: Tf(s: .8)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 400),
      Moves.draw('at-check', 500, 340, Ease.out),
      ..._nameIn('at', 600),
    ],
  ),

  // 6 — Video tile: a rounded video-call tile with a soft portrait scales in
  // from 95 %, your own small tile joins; the name follows.
  SplashDef(
    id: 'hlt-video-tile',
    cat: 'health',
    sub: 'telehealth',
    name: 'Video tile',
    line: 'A rounded video-call tile with a soft portrait scales in from 95 %, your own small tile joins; the name follows.',
    uses: const ['brand', 'tagline', 'sale', 'avatar photos', 'colours'],
    args: const {'brand': 'Consulto', 'tagline': 'See a clinician from home', 'mark': 'chat', 'bg': '#0f2a31', 'ink': '#eefbfa', 'accent': '#5fd4c4', 'muted': '#9fbdbd', 'sale': 'Connecting…', 'homeBg': '#f6fbfb', 'homeInk': '#0f2a31'},
    build: (c) => _stage([
      _at(
        85,
        204,
        220,
        264,
        Part('vt-tile',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(clipBehavior: Clip.none, children: [
                // radial-gradient(120% 90% at 50% 35%, …)
                Positioned.fill(
                    child: RadialGlow(
                        size: const Size(1.2, .9), at: const Offset(.5, .35), colors: [cmix(c.accent, .34, c.bg), cmix(c.accent, .10, c.bg)])),
                _at(
                    54,
                    54,
                    112,
                    112,
                    Part('vt-av',
                        child: DecoratedBox(
                          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: cmix(c.accent, .26, _clear), spreadRadius: 6)]),
                          child: ClipOval(child: SizedBox.expand(child: c.avatar(0))),
                        ))),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 196,
                  child: Part('vt-status',
                      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        SizedBox(width: 8, height: 8, child: _dot(c.accent)),
                        const SizedBox(width: 8),
                        Line(c.a.sale ?? '', SplashFonts.sans(size: 13, weight: FontWeight.w500, color: c.ink, height: 1)),
                      ])),
                ),
              ]),
            )),
      ),
      _at(
        241,
        420,
        54,
        70,
        Part('vt-self',
            child: DecoratedBox(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), boxShadow: [BoxShadow(color: c.bg, spreadRadius: 3)]),
              child: ClipRRect(borderRadius: BorderRadius.circular(14), child: SizedBox.expand(child: c.avatar(1))),
            )),
      ),
      _nameBlock(c, 'vt', 526, size: 46),
    ]),
    intro: (c) => [
      Tk('vt-tile', const [Kf(o: 0, t: Tf(s: .95)), Kf(o: 1, t: Tf())], dur: 520, ease: Ease.out),
      Tk('vt-av', const [Kf(o: 0, t: Tf(s: .9)), Kf(o: 1, t: Tf())], dur: 480, ease: Ease.out, delay: 140),
      Moves.fadeUp('vt-status', 320, 300, 6),
      Moves.fadeUp('vt-self', 380, 360, 12),
      ..._nameIn('vt', 600),
    ],
  ),

  // ===================== MENTAL HEALTH ========================================

  // 7 — Speech breath: a soft chat bubble breathes in and out once, and the
  // logo appears inside it.
  SplashDef(
    id: 'hlt-speech-breath',
    cat: 'health',
    sub: 'mental',
    name: 'Speech breath',
    line: 'A soft chat bubble breathes in and out once, and the logo appears inside it.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Softly', 'tagline': 'Someone to talk to, today', 'mark': 'leaf', 'bg': '#f7ede5', 'ink': '#3b2a24', 'accent': '#c97a59', 'muted': '#7d665b', 'homeBg': '#fffaf6', 'homeInk': '#3b2a24'},
    build: (c) => _stage([
      _at(
        90,
        248,
        210,
        184,
        Part('sb-bub',
            origin: const Alignment(0, -.1), // transform-origin: 50% 45%
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(
                child: SvgPaint(viewBox: const Rect.fromLTWH(0, 0, 210, 184), shapes: [
                  SvgShape.path('M40 4h130a36 36 0 0 1 36 36v76a36 36 0 0 1-36 36H96l-34 28c-4 3-9 1-9-4v-24h-13a36 36 0 0 1-36-36V40A36 36 0 0 1 40 4z',
                      fill: cmix(c.accent, .2, c.bg)),
                ]),
              ),
              Positioned(
                  left: 0, right: 0, top: 0, height: 156, child: Part('sb-mark', child: Center(child: c.mark(size: 64, color: cmix(c.accent, .78, _black))))),
            ])),
      ),
      _nameBlock(c, 'sb', 478, size: 50),
    ]),
    intro: (c) => [
      // One slow breath: in, a little out, then rest.
      Tk('sb-bub', const [
        Kf(o: 0, t: Tf(s: .92), off: 0, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: 1.03), off: .55, ease: Ease.inOut),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 880, ease: Ease.linear),
      Tk('sb-mark', const [Kf(o: 0, blur: 4), Kf(o: 1, blur: 0)], dur: 420, ease: Ease.out, delay: 420),
      ..._nameIn('sb', 600),
    ],
  ),

  // 8 — Gentle check-in: three soft mood dots appear in a row; the outer two
  // drift in and fade as the middle one settles as the logo.
  SplashDef(
    id: 'hlt-gentle-checkin',
    cat: 'health',
    sub: 'mental',
    name: 'Gentle check-in',
    line: 'Three soft mood dots appear in a row; the outer two drift in and fade as the middle one settles as the logo.',
    uses: const ['brand', 'tagline', 'mark', 'colours'],
    args: const {'brand': 'Tendwell', 'tagline': 'How are you, really?', 'mark': 'knot', 'bg': '#eef0f7', 'ink': '#25294a', 'accent': '#7c86d6', 'muted': '#5f6384', 'homeBg': '#fafbff', 'homeInk': '#25294a'},
    build: (c) {
      const sides = [Color(0xFFE9B8A2), Color(0xFFA9CBB4)];
      return _stage([
        for (var k = 0; k < 2; k++) _at(195 + (k * 2 - 1) * 82 - 24, 326, 48, 48, Part('gc-side$k', child: _dot(sides[k]))),
        _at(
          147,
          302,
          96,
          96,
          Part('gc-mid',
              child: DecoratedBox(
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                child: Center(child: Part('gc-mark', child: c.mark(size: 54, color: _white))),
              )),
        ),
        _nameBlock(c, 'gc', 440, size: 48),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 2; i++)
        Tk('gc-side$i', [
          const Kf(o: 0, t: Tf(y: 8, s: .8), off: 0, ease: Ease.out),
          const Kf(o: 1, t: Tf(), off: .45, ease: Ease.inOut),
          const Kf(o: 1, t: Tf(), off: .6, ease: Ease.inOut),
          // data-s = −1 (left) / 1 (right): translateX(−s · 46px).
          Kf(o: 0, t: Tf(x: -(i * 2 - 1) * 46.0, s: .6), off: 1),
        ], dur: 820, ease: Ease.linear, delay: i * 140),
      Tk('gc-mid', const [
        Kf(o: 0, t: Tf(y: 8, s: .5), off: 0, ease: Ease.out),
        Kf(o: 1, t: Tf(s: .5), off: .35, ease: Ease.inOut),
        Kf(o: 1, t: Tf(s: .5), off: .45, ease: Ease.out),
        Kf(o: 1, t: Tf(), off: 1),
      ], dur: 820, ease: Ease.linear, delay: 70),
      Tk('gc-mark', const [Kf(o: 0, t: Tf(s: .85)), Kf(o: 1, t: Tf())], dur: 340, ease: Ease.out, delay: 560),
      ..._nameIn('gc', 600),
    ],
  ),

  // ===================== WEARABLES ============================================

  // 9 — Activity rings: three concentric rings in coral, honey and lilac
  // close one after another; the name settles below.
  SplashDef(
    id: 'hlt-activity-rings',
    cat: 'health',
    sub: 'wearable',
    name: 'Activity rings',
    line: 'Three concentric rings in coral, honey and lilac close one after another; the name settles below.',
    uses: const ['brand', 'tagline', 'colours'],
    args: const {
      'brand': 'Orbitfit',
      'tagline': 'Close your day, your way',
      'mark': 'globe',
      'bg': '#0d1020',
      'ink': '#f2f4ff',
      'accent': '#ffb547',
      'muted': '#a5aac4',
      'rings': ['#ff8f70', '#ffc65c', '#b39dff'],
      'homeBg': '#f8f9ff',
      'homeInk': '#0d1020',
    },
    build: (c) {
      final raw = (c.a['rings'] as List?)?.cast<String>() ?? const ['#ff8f70', '#ffc65c', '#b39dff'];
      final cols = [for (final s in raw) SplashArgs.parseHex(s) ?? c.accent];
      const rs = [86.0, 64.0, 42.0], cc = 100.0;
      const vb = Rect.fromLTWH(0, 0, 200, 200);
      return _stage([
        _at(
          95,
          250,
          200,
          200,
          Stack(clipBehavior: Clip.none, children: [
            for (var i = 0; i < 3; i++) ...[
              Positioned.fill(
                  child: Part('ar-track$i',
                      child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(cc, cc, rs[i], stroke: cols[i].withValues(alpha: .18), width: 17, cap: StrokeCap.butt)]))),
              Positioned.fill(
                  child: Part.builder('ar-ring$i',
                      builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.ellipse(cc, cc, rs[i], rs[i], rot: -90, stroke: cols[i], width: 17)]))),
            ],
          ]),
        ),
        _nameBlock(c, 'ar', 492, size: 48, face: SplashFace.grotesk),
      ]);
    },
    intro: (c) => [
      for (var i = 0; i < 3; i++) Moves.fadeIn('ar-track$i', i * 60, 300),
      for (var i = 0; i < 3; i++) Moves.draw('ar-ring$i', 80 + i * 170, 560, Ease.inOut),
      ..._nameIn('ar', 600),
    ],
  ),

  // 10 — Pulse to readiness: one heartbeat line draws across, gathers into a
  // ring, and the ring fills to a decorative readiness score.
  SplashDef(
    id: 'hlt-pulse-readiness',
    cat: 'health',
    sub: 'wearable',
    name: 'Pulse to readiness',
    line: 'One heartbeat line draws across, gathers into a ring, and the ring fills to a decorative readiness score.',
    uses: const ['brand', 'tagline', 'sale', 'colours'],
    args: const {'brand': 'Restwell', 'tagline': 'Wake up knowing', 'mark': 'wave', 'bg': '#07131b', 'ink': '#eaf6ff', 'accent': '#4fd1ff', 'muted': '#93a9b8', 'sale': 'Readiness 86', 'homeBg': '#f6fbff', 'homeInk': '#07131b'},
    build: (c) {
      final (score, label) = _readiness(c);
      const cc = 110.0, r = 92.0;
      const vb = Rect.fromLTWH(0, 0, 220, 220);
      return _stage([
        _at(
          85,
          240,
          220,
          220,
          Stack(clipBehavior: Clip.none, children: [
            Positioned.fill(
                child: Part('pr-track',
                    child: SvgPaint(viewBox: vb, shapes: [SvgShape.circle(cc, cc, r, stroke: c.ink.withValues(alpha: .12), width: 10, cap: StrokeCap.butt)]))),
            Positioned.fill(
                child: Part.builder('pr-ring',
                    builder: (_, v) => SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.ellipse(cc, cc, r, r, rot: -90, stroke: c.accent, width: 10)]))),
            Positioned.fill(
                child: Part('pr-ecg',
                    child: Part.builder('pr-line',
                        builder: (_, v) =>
                            SvgPaint(viewBox: vb, draw: v.draw, shapes: [SvgShape.path('M-10 112H58l12-26 16 56 16-62 12 32h124', stroke: c.accent, width: 5)])))),
            Positioned.fill(
              child: Part('pr-num',
                  child: Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Line(label, SplashFonts.sans(size: 13, weight: FontWeight.w500, color: c.muted, height: 1, ls: .04)),
                      const SizedBox(height: 6),
                      Line('${score.round()}', SplashFonts.grotesk(size: 48, weight: FontWeight.w700, color: c.ink, height: 1, ls: -.02)),
                    ]),
                  )),
            ),
          ]),
        ),
        _nameBlock(c, 'pr', 500, size: 46, face: SplashFace.grotesk),
      ]);
    },
    intro: (c) {
      final (score, _) = _readiness(c);
      final end = 1 - score / 100;
      return [
        Moves.draw('pr-line', 0, 420, Ease.out),
        Tk('pr-ecg', const [Kf(o: 1, t: Tf()), Kf(o: 0, t: Tf(sx: .45, sy: .2))], dur: 260, ease: Ease.exit, delay: 400),
        Moves.fadeIn('pr-track', 380, 320),
        // dash '1 1' from offset 1 (→ 1.02 in engine.js) to 1 − score.
        Tk('pr-ring', [const Kf(draw: -.02), Kf(draw: 1 - end)], dur: 520, ease: Ease.out, delay: 440),
        Moves.fadeUp('pr-num', 520, 340, 6),
        ..._nameIn('pr', 600),
      ];
    },
  ),
];

/// Petal offsets: (k·60 − 90)° at radius 40, toFixed(1) (the HTML's data-x /
/// data-y; its left/top use the unrounded values, < .05 px apart).
final List<Offset> _petalPos = [
  for (var k = 0; k < 6; k++)
    Offset(toFixed(math.cos((k * 60 - 90) * math.pi / 180) * 40), toFixed(math.sin((k * 60 - 90) * math.pi / 180) * 40)),
];

/// `sale` "Readiness 86" → (86, 'Readiness'): the first number (≤ 100) and
/// the rest of the text (or 'Score').
(double, String) _readiness(SplashCtx c) {
  final sale = c.a.sale ?? '';
  final m = RegExp(r'(\d+)').firstMatch(sale);
  final digits = m?.group(1) ?? '86';
  final score = math.min(100, int.parse(digits)).toDouble();
  final rest = m == null ? sale : sale.replaceFirst(m.group(0)!, '');
  final label = rest.trim().isEmpty ? 'Score' : rest.trim();
  return (score, label);
}
