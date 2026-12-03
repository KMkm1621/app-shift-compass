import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'blocks.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'fonts.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';

/// G. Gate (engine.js `FAMILIES.gate`, auth.css "Family: gate", craft.css "Gate"): invite only.
/// Huge stacked words are the picture (`varHero` on `--gq`); they part like gates as you type a
/// valid code, the light in the gap, and open when you are in. No code: join the waitlist; your
/// place rolls up like an odometer.
///   By invite only ──ok──▶ You're in
///      └─ Join the waitlist ─▶ You're number 1,204
class GateLayout extends AuLayout {
  const GateLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kGateScreens;

  @override
  List<AuFieldSpec>? fields(String screen) => switch (screen) {
    'gate' => const [AuFieldSpec('invite', 'invite')],
    'waitlist' => const [AuFieldSpec('email', 'email')],
    _ => const [],
  };
  @override
  bool? hasCode(String s) => false;
  @override
  bool? hasResend(String s) => false;
  @override
  bool? hasSubmit(String s) => s == 'gate' || s == 'waitlist';

  @override
  bool input(AuthController c, AuField f) => vxFieldRules(c, f);

  @override
  bool afterResult(AuthController c, String name, String result) {
    if (name == 'gate' && result == 'ok') {
      c.heroDone = true;
      c.say('Your invite worked.');
      c.notify();
      c.after(
        Duration(milliseconds: c.reduced ? 100 : 500),
        () => c.go('done'),
      );
      return true;
    }
    if (name == 'waitlist' && result == 'ok') {
      c.go('place');
      return true;
    }
    if (name == 'gate' && result == 'wrong') {
      const m = "That code doesn't work. Check it, or join the waitlist.";
      c.btnFail();
      final f = c.fields['invite']!;
      f
        ..error = m
        ..errTick += 1;
      if (!c.still) f.focus.requestFocus();
      c.react('invite');
      c.say(m);
      c.notify();
      return true;
    }
    return false;
  }

  @override
  double? heroTarget(AuthController c) {
    final s = c.screen, v = c.vals;
    if (s == 'gate') {
      final n = ((v['invite'] as String?) ?? '').length;
      return c.busy ? .7 : .6 * math.min(1, n / 6);
    }
    if (s == 'waitlist') {
      return .15 * math.min(1, ((v['email'] as String?) ?? '').length / 10);
    }
    if (s == 'place') return .3;
    return 0;
  }

  @override
  void look(AuLook l) {
    l.btnFlat = true;
    l.inputFor = (kind) => kind == 'invite'
        ? vxMonoInput(l, 22 * l.s, ls: .18, color: l.ink)
        : null;
  }

  @override
  Widget? page(AuthController c, AuLook l) {
    final k = c.colors;
    if (c.design.stageTone != 'flood') return null;
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: k.bg),
        AuRadial(
          colors: [cmix(k.glow, .14, kTransparent), kTransparent],
          stops: const [0, .7],
          at: const Offset(.5, 1.1),
          size: const Size(1, .5),
        ),
        AuRadial(
          colors: [cmix(k.glow, .26, kTransparent), kTransparent],
          stops: const [0, .72],
          at: const Offset(.3, .22),
          size: const Size(.8, .26),
        ),
      ],
    );
  }

  @override
  Widget? topbar(AuthController c, AuLook l) =>
      VxTopbar(c: c, look: l, color: c.colors.ink, wordmark: true);
}

/// engine.js `field()`'s own input rules: an invite code is capitals and digits (≤ 8), a birthday
/// is "MM / YYYY", a username is lower case with no spaces (steps checks it as you type).
bool vxFieldRules(AuthController c, AuField f) {
  final t = f.ctl.text;
  final v = switch (f.spec.kind) {
    'invite' => () {
      final u = t.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
      return u.length > 8 ? u.substring(0, 8) : u;
    }(),
    'birthday' => () {
      var d = t.replaceAll(RegExp(r'\D'), '');
      if (d.length > 6) d = d.substring(0, 6);
      return d.length > 2 ? '${d.substring(0, 2)} / ${d.substring(2)}' : d;
    }(),
    'handle' => t.toLowerCase().replaceAll(RegExp(r'\s'), ''),
    _ => t,
  };
  if (v == t) return false;
  f.ctl.value = TextEditingValue(
    text: v,
    selection: TextSelection.collapsed(offset: v.length),
  );
  return true;
}

/// A code typed into a field (`ui-monospace`; the kit ships Inter, with tabular figures).
TextStyle vxMonoInput(AuLook l, double size, {double ls = 0, Color? color}) =>
    AuFonts.text(
      size: size,
      weight: 600,
      color: color ?? l.ink,
      height: 1.375,
      ls: ls,
      features: AuFonts.tabular,
    );

final Map<String, AuScreenBuilder> kGateScreens = {
  'gate': (b) => [
    AuBlock(
      GateWords(c: b.c, look: b.look, lines: const ['By', 'invite', 'only.']),
    ),
    b.alert(),
    b.form(),
    b.cta('Enter'),
    AuBlock(
      Padding(
        padding: EdgeInsets.only(top: b.look.switchTop),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            CssText(
              'No code?',
              b.look.text(b.look.switchSize, color: b.look.ink2, height: 1.375),
            ),
            AuLink(
              'Join the waitlist',
              look: b.look,
              size: b.look.switchSize,
              onTap: () => b.c.link('waitlist'),
            ),
          ],
        ),
      ),
      enter: false,
    ),
  ],
  'waitlist': (b) => [
    AuBlock(
      GateWords(c: b.c, look: b.look, lines: const ['Get', 'in', 'line.']),
    ),
    b.alert(),
    b.form(),
    b.cta('Join the waitlist'),
  ],
  'place': (b) => [
    AuBlock(GatePlace(c: b.c, look: b.look)),
    b.head(
      "You're on the list",
      "We'll email **${b.c.email}** when it's your turn.",
    ),
    b.cta(
      'Share to move up',
      submit: false,
      onTap: () => b.c.say('Opens the share sheet with your invite link.'),
    ),
  ],
  'done': (b) => [
    AuBlock(
      GateWords(c: b.c, look: b.look, lines: const ["You're", 'in.', '']),
    ),
    b.head('Welcome to ${b.brand}', 'Your invite worked.'),
  ],
};

/// The gate's words (`.au-gate`): three huge lines; the middle one slides in by `--gq × 36` px
/// (whole pixels) and the light shows in the gap behind it (`width: --gq × 100%`). An error shuts
/// them and shakes them (0 −10 8 −5 2 0 px, 420 ms).
class GateWords extends StatefulWidget {
  const GateWords({
    super.key,
    required this.c,
    required this.look,
    required this.lines,
  });
  final AuthController c;
  final AuLook look;
  final List<String> lines;
  @override
  State<GateWords> createState() => _GateWordsState();
}

class _GateWordsState extends State<GateWords>
    with SingleTickerProviderStateMixin {
  late final Ticker _t = createTicker((d) {
    _ms = d.inMicroseconds / 1000;
    if (_ms > 420) _t.stop();
    setState(() {});
  });
  double _ms = 1e9;
  late int _err = widget.c.heroErrTick;

  AuthController get c => widget.c;

  @override
  void initState() {
    super.initState();
    c.addListener(_check);
  }

  void _check() {
    if (c.heroErrTick == _err) return;
    _err = c.heroErrTick;
    if (c.calmMotion || c.heroErr == null || c.heroErr == 'offline') return;
    _ms = 0;
    _t
      ..stop()
      ..start();
  }

  @override
  void dispose() {
    c.removeListener(_check);
    _t.dispose();
    super.dispose();
  }

  double _target() {
    final t = c.heroTarget();
    final shut = c.heroErr != null && c.heroErr != 'offline';
    return shut ? math.min(.04, t) : t;
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = l.k;
    final flood = c.design.stageTone == 'flood';
    final size = math.min(76 * l.s, 92.0);
    final st =
        AuFonts.display(
          l.titleType,
          size: size,
          weight: 800,
          color: k.ink,
          height: .92,
          ls: -.045,
        ).copyWith(
          shadows: flood
              ? [
                  Shadow(
                    color: cmix(k.glow, .25, kTransparent),
                    blurRadius: cssBlurRadius(40),
                  ),
                ]
              : null,
        );
    final lh = size * .92;
    final rtl = c.opts.rtl;
    var shake = 0.0;
    if (_ms < 420) {
      final p = const Cubic(0, 0, .58, 1).transform(_ms / 420);
      const v = [0.0, -10, 8, -5, 2, 0];
      final x = p * 5, i = x.floor().clamp(0, 4);
      shake = v[i] + (v[i + 1] - v[i]) * (x - i);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 28),
      child: Semantics(
        header: true,
        label: widget.lines.where((x) => x.isNotEmpty).join(' '),
        child: ExcludeSemantics(
          child: Transform.translate(
            offset: Offset(shake, 0),
            child: AuSpringQ(
              c: c,
              k: 120,
              maxStep: .05,
              kick: 6,
              target: _target,
              builder: (context, q, _) => LayoutBuilder(
                builder: (context, box) {
                  final w = box.maxWidth, h = lh * widget.lines.length;
                  return SizedBox(
                    height: h,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        PositionedDirectional(
                          start: 0,
                          top: h * .34,
                          height: h * .30,
                          width: math.max(0, q * w),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: flood
                                  ? const Color.fromRGBO(255, 244, 248, .96)
                                  : cmix(k.hl, .7, k.bg),
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: flood
                                  ? [
                                      cssShadow(
                                        0,
                                        0,
                                        36,
                                        cmix(k.glow, .7, kTransparent),
                                      ),
                                      cssShadow(
                                        0,
                                        0,
                                        90,
                                        cmix(k.glow, .4, kTransparent),
                                      ),
                                    ]
                                  : null,
                            ),
                          ),
                        ),
                        for (final (i, line) in widget.lines.indexed)
                          Positioned(
                            left: 0,
                            right: 0,
                            top: i * lh,
                            height: lh,
                            child: Transform.translate(
                              offset: Offset(
                                (i == 1 ? (q * 36).roundToDouble() : 0) *
                                    (rtl ? -1 : 1),
                                0,
                              ),
                              child: OverflowBox(
                                alignment: AlignmentDirectional.centerStart,
                                maxWidth: double.infinity,
                                child: Text(
                                  line.isEmpty ? ' ' : line,
                                  maxLines: 1,
                                  softWrap: false,
                                  // the descenders hang below the .92 line box (Chrome paints them)
                                  overflow: TextOverflow.visible,
                                  style: i == 1
                                      ? st.copyWith(color: k.accent)
                                      : st,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "You're number 1,204" (`.au-place`): the digits roll up like an odometer (1100 ms, 60 ms apart).
class GatePlace extends StatefulWidget {
  const GatePlace({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  State<GatePlace> createState() => _GatePlaceState();
}

class _GatePlaceState extends State<GatePlace>
    with SingleTickerProviderStateMixin {
  late final Ticker _t = createTicker((d) {
    _ms = d.inMicroseconds / 1000;
    if (_ms > 1400) _t.stop();
    setState(() {});
  });
  double _ms = 1e9;

  @override
  void initState() {
    super.initState();
    if (!widget.c.calmMotion) {
      _ms = 0;
      _t.start();
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = l.k;
    const n = '1,204';
    final size = math.min(76 * l.s, 84.0);
    final st = AuFonts.display(
      l.titleType,
      size: size,
      weight: 800,
      color: k.accent,
      height: 1.1,
      ls: -.04,
    );
    final lh = size * 1.1;
    // each column is as wide as its widest digit (a block of 0–9 lines)
    var colW = 0.0;
    for (var d = 0; d < 10; d++) {
      final tp = TextPainter(
        text: TextSpan(text: '$d', style: st),
        textDirection: TextDirection.ltr,
      )..layout();
      colW = math.max(colW, tp.width);
      tp.dispose();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          CssText(
            "You're number",
            l.text(16 * l.s, weight: 600, color: k.muted, height: 1.375),
          ),
          const SizedBox(height: 4),
          Semantics(
            liveRegion: true,
            label: n,
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, ch) in n.split('').indexed)
                    if (RegExp(r'\d').hasMatch(ch))
                      SizedBox(
                        height: lh,
                        width: colW,
                        child: ClipRect(
                          child: OverflowBox(
                            maxWidth: colW,
                            alignment: Alignment.topCenter,
                            maxHeight: double.infinity,
                            child: Transform.translate(
                              offset: Offset(
                                0,
                                -int.parse(ch) *
                                    lh *
                                    const Cubic(.16, 1, .3, 1).transform(
                                      auClamp((_ms - i * 60) / 1100, 0, 1),
                                    ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var d = 0; d < 10; d++)
                                    SizedBox(
                                      height: lh,
                                      child: Text('$d', style: st),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: lh,
                        child: Text(ch, style: st),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
