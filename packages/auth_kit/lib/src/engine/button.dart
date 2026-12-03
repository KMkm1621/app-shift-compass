import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'icons.dart';
import 'look.dart';
import 'motion.dart';

/// The main button (`.au-btn`, buttons.css, BUTTONS.md): the brand colour and
/// its label, and every answer a design picks — 8 loading styles, 8 success
/// styles, 6 failure styles. The green and red arrive on a lit layer of their
/// own that fades in over the brand colour and back out after a failure.
/// Only transform, opacity and clip animate; nothing loops but the loading.
class AuMainButton extends StatefulWidget {
  const AuMainButton({
    super.key,
    required this.c,
    required this.look,
    required this.label,
    required this.b,
    required this.onTap,
    this.submit = true,
  });
  final AuthController c;
  final AuLook look;
  final String label;

  /// The button's state object for this screen.
  final AuButtonState b;
  final VoidCallback onTap;

  /// A submit button (answers apply); `false` for plain actions ("Continue to …").
  final bool submit;

  @override
  State<AuMainButton> createState() => _AuMainButtonState();
}

class _AuMainButtonState extends State<AuMainButton>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => setState(() {}));
  final Stopwatch _sw = Stopwatch()..start();
  double _busyAt = 0, _doneAt = -9, _failAt = -9;
  bool _wasBusy = false;
  int _doneTick = 0, _failTick = 0;
  bool _pressed = false;

  AuButtonState get b => widget.b;
  bool get calm => widget.c.calmMotion;
  double get now => _sw.elapsedMilliseconds.toDouble();

  @override
  void initState() {
    super.initState();
    _doneTick = b.doneTick;
    _failTick = b.failTick;
    _wasBusy = b.busy;
    _sync();
  }

  @override
  void didUpdateWidget(AuMainButton o) {
    super.didUpdateWidget(o);
    _sync();
  }

  void _sync() {
    if (b.busy && !_wasBusy) _busyAt = now;
    _wasBusy = b.busy;
    if (b.doneTick != _doneTick) {
      _doneTick = b.doneTick;
      _doneAt = now;
    }
    if (b.failTick != _failTick) {
      _failTick = b.failTick;
      _failAt = now;
    }
    final run =
        !calm && (b.busy || now - _doneAt < 1200 || now - _failAt < 1500);
    if (run && !_ticker.isActive) _ticker.start();
    if (!run && _ticker.isActive) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_ticker.isActive) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => mounted ? _sync() : null,
      );
    }
    final c = widget.c, l = widget.look, k = l.k, ax = c.ax;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dQuick = calm ? Duration.zero : kAuQuick,
        dEnter = calm ? Duration.zero : kAuEnter;
    final busy = b.busy && widget.submit,
        done = b.done && widget.submit,
        fail = b.fail && widget.submit;
    final ld = ax.loading, sc = ax.success, fl = ax.fail;
    final circle = (ld == 'circle' && (busy || done)) || (fl == 'x' && fail);
    final tintOk =
        done && const ['fill', 'label', 'burst', 'seal'].contains(sc);
    final tintBad = fail && const ['flash', 'x', 'label'].contains(fl);
    final onTint =
        (done &&
            const ['fill', 'label', 'burst', 'seal', 'expand'].contains(sc)) ||
        tintBad;
    final textColor = onTint ? const Color(0xFFFFFFFF) : k.onPrimary;
    final h = l.btnH;
    final radius = circle ? h / 2 : l.btnR;
    final tBusy = calm ? 1e9 : now - _busyAt,
        tDone = calm ? 1e9 : now - _doneAt,
        tFail = calm ? 1e9 : now - _failAt;
    final loopT = calm ? 0.0 : now; // loops stop in stills

    // ---- the button's own colour and shadows
    final grad = l.clean && c.design.look == 'grad';
    final bg = tintOk || (done && sc == 'expand')
        ? k.okFill
        : tintBad
        ? k.errorFill
        : k.primary;
    final okShadow = cssShadow(
      0,
      10,
      24,
      cmix(k.okFill, .8, kTransparent),
      spread: -12,
    );
    final badShadow = cssShadow(
      0,
      10,
      24,
      cmix(k.errorFill, .8, kTransparent),
      spread: -12,
    );
    List<BoxShadow> shadows;
    List<AuInset> insets;
    if (onTint && done) {
      shadows = [okShadow];
      insets = const [];
    } else if (tintBad) {
      shadows = [badShadow];
      insets = const [];
    } else if (l.clean) {
      shadows = [cssShadow(0, 1, 2, const Color(0x24101828))];
      insets = const [AuInset(Color(0x24FFFFFF), dy: 1)];
    } else if (done) {
      // craft.css lights `.au-btn:not([data-done])` only: the done button has no light of its own
      shadows = const [];
      insets = const [];
    } else {
      shadows = [
        cssShadow(0, 1, 1, cmix(k.primary, .35, kTransparent)),
        cssShadow(0, 12, 26, cmix(k.primary, .75, kTransparent), spread: -12),
      ];
      insets = const [
        AuInset(Color(0x4DFFFFFF), dy: 1),
        AuInset(Color(0x1F16082C), dy: -1),
      ];
    }
    // flat-by-design layouts (steps, editorial, gate): no light; steps' hard offset shadow
    if (l.btnFlat && !onTint && !tintBad) {
      shadows = [
        if (l.btnHard != null)
          BoxShadow(color: l.btnBorderColor ?? k.ink, offset: l.btnHard!),
      ];
      insets = const [];
    }
    // a deep stage: the done button keeps a lit edge and its own glow (auth.css, deep flagship)
    // (a tinted answer keeps its own green glow, as on light: buttons.css wins there)
    if (l.deepStage && done && !onTint) {
      shadows = [
        cssShadow(0, 10, 26, cmix(k.primary, .85, kTransparent), spread: -10),
        cssShadow(0, 1, 1, const Color.fromRGBO(0, 0, 0, .25)),
      ];
      insets = const [AuInset(Color.fromRGBO(255, 255, 255, .45), dy: 1)];
    }
    if (fail && fl == 'wobble') {
      shadows = [auRing(3, cmix(k.errorFill, .5, kTransparent))];
    }
    // the glow's halo spreads once (700 ms)
    if (done && sc == 'glow' && tDone < 700) {
      final p = kAuEase.transform(tDone / 700);
      shadows = [
        ...shadows,
        auRing(14 * p, cmix(k.ok, .55 * (1 - p), kTransparent)),
      ];
    }

    // ---- layers
    // the overlays never size the button: they overflow it and are clipped (white-space: nowrap)
    Widget fade(bool on, Widget child, {bool rise = true, Duration? d}) =>
        AuTween(
          target: on ? 1 : 0,
          duration: d ?? dQuick,
          child: OverflowBox(maxWidth: double.infinity, child: child),
          builder: (context, v, child) => v <= 0
              ? const SizedBox.shrink()
              : Opacity(
                  opacity: v,
                  child: rise
                      ? Transform.translate(
                          offset: Offset(0, 8 * (1 - v)),
                          child: child,
                        )
                      : child,
                ),
        );
    final words = l.text(
      l.btnSize,
      weight: 600,
      color: textColor,
      height: 1.25,
      ls: l.btnLs,
    );
    final bold = l.text(
      l.btnSize,
      weight: 900,
      color: textColor,
      height: 1.25,
      ls: l.btnLs,
    );
    final labelHidden = busy && ld != 'sweep' || done || tintBad;
    final label = AuTween(
      target: labelHidden ? 0 : (busy && ld == 'sweep' ? .85 : 1),
      duration: dQuick,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, labelHidden ? -4 : 0),
          child: child,
        ),
      ),
      // circle: the label keeps its place and wraps in the circle's width (the button grows
      // taller with a long label, as in Chrome: `.au-btn-label` is h wide with no padding);
      // Chrome breaks only between words, so a longer word overflows (min-content width)
      child: circle
          ? _circleLabel(context, widget.label, words, h)
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text.rich(
                TextSpan(
                  text: widget.label,
                  children: [
                    // editorial's "  →" (the kit's Inter has no arrow: drawn)
                    if (l.btnSuffix.isNotEmpty) ...[
                      const TextSpan(text: ' '),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: AuIcon(
                          const [('M4 12h15M13 6l6 6-6 6', 2, 1, false)],
                          color: textColor,
                          size: l.btnSize,
                        ),
                      ),
                    ],
                  ],
                ),
                style: words,
                maxLines: 2,
                textAlign: l.btnStart ? TextAlign.start : TextAlign.center,
              ),
            ),
    );
    Widget spinner(double size) => AuIcon(
      AuIcons.spin(),
      color: textColor,
      size: size,
      rotate: (loopT % 800) / 800 * 2 * math.pi,
    );
    // check draw: 320 ms (cubic .65 0 .35 1) after 90 ms; it pops on a spring (scale .55 → 1.08 → 1, 460 ms); seal stamps (1.7 → .92 → 1, 420 ms)
    double drawP(double t) =>
        const Cubic(.65, 0, .35, 1).transform(auClamp((t - 90) / 320, 0, 1));
    double pop(double t, {bool seal = false}) {
      final d = seal ? 420.0 : 460.0;
      final x =
          (seal ? const Cubic(.3, 1.4, .5, 1) : const Cubic(.3, 1.45, .55, 1))
              .transform(auClamp(t / d, 0, 1));
      return seal
          ? (x < .6 ? 1.7 + (.92 - 1.7) * x / .6 : .92 + .08 * (x - .6) / .4)
          : (x < .55
                ? .55 + (1.08 - .55) * x / .55
                : 1.08 - .08 * (x - .55) / .45);
    }

    double popOp(double t, {bool seal = false}) =>
        auClamp(t / ((seal ? 420 : 460) * (seal ? .6 : .55)), 0, 1);
    final check = Transform.scale(
      scale: done ? pop(tDone, seal: sc == 'seal') : 1,
      child: Opacity(
        opacity: done ? popOp(tDone, seal: sc == 'seal') : 1,
        child: AuStroke(
          AuIcons.checkD,
          color: textColor,
          size: 26,
          width: 3,
          draw: done ? drawP(tDone) : 0,
        ),
      ),
    );
    final layers = <Widget>[
      // the lit green / red layer
      Positioned.fill(
        child: AuTween(
          target: tintOk || tintBad ? 1 : 0,
          duration: calm
              ? Duration.zero
              : Duration(milliseconds: tintBad ? 160 : 280),
          builder: (context, v, _) {
            if (v <= 0) return const SizedBox.shrink();
            final t = b.failed && !tintOk ? k.errorFill : k.okFill;
            return Opacity(
              opacity: v,
              child: AuBox(
                radius: BorderRadius.circular(radius),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    cmix(t, .93, const Color(0xFFFFFFFF)),
                    t,
                    cmix(t, .94, const Color(0xFF000000)),
                  ],
                  stops: const [0, .5, 1],
                ),
                insets: const [
                  AuInset(Color(0x47FFFFFF), dy: 1),
                  AuInset(Color(0x1F000000), dy: -1),
                ],
              ),
            );
          },
        ),
      ),
      // fill: a lighter band that fills from the start edge and slows near the end
      // (a still holds the bar at its start, as the HTML's paused animation does)
      if (ld == 'fill' && busy && !calm)
        Positioned.fill(
          child: Align(
            alignment: rtl ? Alignment.centerRight : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor:
                  .92 *
                  const Cubic(
                    .1,
                    .6,
                    .2,
                    1,
                  ).transform(auClamp(tBusy / 2600, 0, 1)),
              heightFactor: 1,
              child: ColoredBox(color: cmix(k.onPrimary, .24, kTransparent)),
            ),
          ),
        ),
      // ring: a light runs round the edge
      if (ld == 'ring' && busy)
        Positioned.fill(
          child: CustomPaint(
            painter: _RingPainter(radius, (loopT % 1100) / 1100, k.onPrimary),
          ),
        ),
      // shimmer: a soft shine passes across, again and again
      if (ld == 'shimmer' && busy)
        Positioned.fill(
          child: CustomPaint(
            painter: _ShinePainter(
              kAuEase.transform((loopT % 1200) / 1200),
              cmix(k.onPrimary, .3, kTransparent),
            ),
          ),
        ),
      // expand: green floods out from the centre
      if (sc == 'expand' && done)
        Positioned.fill(
          child: ClipPath(
            clipper: _CircleClip(kAuEase.transform(auClamp(tDone / 420, 0, 1))),
            child: AuBox(
              radius: BorderRadius.circular(radius),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  cmix(k.okFill, .93, const Color(0xFFFFFFFF)),
                  k.okFill,
                  cmix(k.okFill, .94, const Color(0xFF000000)),
                ],
                stops: const [0, .5, 1],
              ),
              insets: const [AuInset(Color(0x47FFFFFF), dy: 1)],
            ),
          ),
        ),
      l.btnStart && !circle
          ? Align(alignment: AlignmentDirectional.centerStart, child: label)
          : Center(child: label),
      // spinner and circle: the spinner takes the label's place, dead centre
      if (ld == 'spinner' || ld == 'circle')
        Positioned.fill(
          child: fade(busy, Center(child: spinner(24)), rise: false),
        ),
      // dots: three dots rise one after another
      if (ld == 'dots')
        Positioned.fill(
          child: fade(
            busy,
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 7),
                    Builder(
                      builder: (context) {
                        final x = ((loopT - i * 120) % 900 + 900) % 900 / 900;
                        final up = x < .3
                            ? kAuEase.transform(x / .3)
                            : x < .6
                            ? 1 - kAuEase.transform((x - .3) / .3)
                            : 0.0;
                        return Transform.translate(
                          offset: Offset(0, -5 * up),
                          child: Opacity(
                            opacity: .45 + .55 * up,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: textColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      // label · fill · ring · shimmer: the words say what is happening ("Signing in…"), with a small spinner for label
      if (const ['label', 'fill', 'ring', 'shimmer'].contains(ld))
        Positioned.fill(
          child: fade(
            busy,
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (ld == 'label') ...[spinner(18), const SizedBox(width: 8)],
                  Text(b.waitWords, style: bold, maxLines: 1),
                ],
              ),
            ),
          ),
        ),
      // done: the check draws (every success but label)
      if (sc != 'label')
        Positioned.fill(child: fade(done, Center(child: check), rise: false)),
      // label: the words say what happened beside a drawn check
      if (sc == 'label')
        Positioned.fill(
          child: fade(
            done,
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AuStroke(
                    AuIcons.checkD,
                    color: textColor,
                    size: 22,
                    width: 3,
                    draw: done
                        ? const Cubic(
                            .23,
                            1,
                            .32,
                            1,
                          ).transform(auClamp((tDone - 120) / 360, 0, 1))
                        : 0,
                  ),
                  const SizedBox(width: 8),
                  Text(b.okWords, style: bold, maxLines: 1),
                ],
              ),
            ),
          ),
        ),
      // flash and x: a cross pops in
      if (fl == 'flash' || fl == 'x')
        Positioned.fill(
          child: fade(
            fail,
            Center(
              child: Builder(
                builder: (context) {
                  final x = const Cubic(
                    .3,
                    1.45,
                    .55,
                    1,
                  ).transform(auClamp(tFail / 380, 0, 1));
                  final rot = x < .6
                      ? -60 + 66 * x / .6
                      : 6 - 6 * (x - .6) / .4;
                  final sc0 = x < .6
                      ? .5 + .58 * x / .6
                      : 1.08 - .08 * (x - .6) / .4;
                  return Transform.rotate(
                    angle: rot * math.pi / 180,
                    child: Transform.scale(
                      scale: sc0,
                      child: AuStroke(
                        AuIcons.xD,
                        color: textColor,
                        size: 22,
                        width: 3,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      if (fl == 'label')
        Positioned.fill(
          child: fade(
            fail,
            Center(child: Text('Try again', style: words, maxLines: 1)),
          ),
        ),
      // sweep: a thin light runs along the bottom edge
      if (ld == 'sweep' && busy)
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 3,
          child: Builder(
            builder: (context) {
              final x = (loopT % 1100) / 1100;
              final grow = x < .5;
              final s = grow
                  ? kAuEase.transform(x / .5)
                  : 1 - kAuEase.transform((x - .5) / .5);
              return Align(
                alignment: grow ? Alignment.centerLeft : Alignment.centerRight,
                child: FractionallySizedBox(
                  widthFactor: s,
                  child: Opacity(
                    opacity: .9,
                    child: ColoredBox(color: k.onPrimary),
                  ),
                ),
              );
            },
          ),
        ),
    ];

    // ---- the one-off motions: shake, wobble, x pop, glow lift; the press
    var dx = 0.0, rot = 0.0, scale = _pressed ? .985 : 1.0, dy = 0.0;
    if (!calm && tFail < 600) {
      if (fl == 'shake') {
        dx = _keys(tFail / 420, const [0, -8, 7, -4, 2, 0], Curves.easeOut);
      }
      if (fl == 'wobble') {
        final x = kAuEase.transform(auClamp(tFail / 460, 0, 1));
        rot = _lin(x, const [0, -2, 1.4, -.6, 0]);
        scale *= x < .25
            ? 1 - .015 * x / .25
            : x < .5
            ? .985 + .015 * (x - .25) / .25
            : 1;
      }
      if (fl == 'x') {
        final x = kAuEase.transform(auClamp(tFail / 360, 0, 1));
        scale *= x < .5 ? .9 + .32 * x : 1.06 - .12 * (x - .5);
      }
    }
    if (done && sc == 'glow') dy = -1;
    final colW = MediaQuery.maybeSizeOf(context) == null
        ? 342.0
        : double.infinity;
    final box = AuTween(
      target: circle ? 1 : 0,
      duration: dEnter,
      builder: (context, v, _) => LayoutBuilder(
        builder: (context, cons) {
          final full = cons.maxWidth.isFinite ? cons.maxWidth : colW;
          final w = full + (h - full) * v;
          final r = (circle ? h / 2 : l.btnR);
          return SizedBox(
            width: w,
            child: AuBox(
              radius: BorderRadius.circular(r),
              color: grad && !onTint ? k.primary : bg,
              gradient: grad && !onTint
                  ? cssLinear(100, Size(w, h), [
                      k.primary,
                      hexColor(c.design.palette['grad'] ?? '#000000'),
                    ])
                  // a deep stage lights the button from above (`.au-btn:not([data-done])`)
                  : l.deepStage && !done && !tintBad
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        cmix(k.primary, .78, const Color(0xFFFFFFFF)),
                        k.primary,
                        cmix(k.primary, .88, const Color(0xFF5A3300)),
                      ],
                      stops: const [0, .46, 1],
                    )
                  : null,
              shadows: shadows,
              insets: insets,
              border: l.btnBorder,
              borderColor: l.btnBorderColor ?? k.ink,
              clip: true,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: h),
                child: Stack(alignment: Alignment.center, children: layers),
              ),
            ),
          );
        },
      ),
    );
    Widget btn = Transform.translate(
      offset: Offset(dx, dy),
      child: Transform.rotate(
        angle: rot * math.pi / 180,
        child: Transform.scale(scale: scale, child: box),
      ),
    );
    btn = Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          c.pressing = true;
          setState(() => _pressed = true);
        },
        onTapCancel: () {
          c.pressing = false;
          setState(() => _pressed = false);
        },
        onTapUp: (_) {
          setState(() => _pressed = false);
          Future.microtask(() => c.pressing = false);
        },
        onTap: widget.onTap,
        child: btn,
      ),
    );
    final fx = <Widget>[
      if (done && (sc == 'burst' || sc == 'confetti') && tDone < 1100)
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _FxPainter(sc, tDone, h, k.okFill, [
                k.primary,
                k.ok,
                c.colors.accent,
                const Color(0xFFFFC94A),
              ]),
            ),
          ),
        ),
    ];
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [btn, ...fx],
    );
  }

  /// Keyframes (evenly spaced) at progress x, eased per segment as WAAPI does with one easing.
  static double _keys(double x, List<double> v, Curve e) {
    final p = e.transform(auClamp(x, 0, 1));
    return _lin(p, v);
  }

  static double _lin(double p, List<double> v) {
    final f = p * (v.length - 1);
    final i = f.floor().clamp(0, v.length - 2);
    return v[i] + (v[i + 1] - v[i]) * (f - i);
  }
}

class _CircleClip extends CustomClipper<Path> {
  _CircleClip(this.p);
  final double p;
  @override
  Path getClip(Size s) {
    // circle(100% at 50% 50%): 100 % of the reference radius sqrt(w² + h²) / sqrt 2
    final r =
        p * math.sqrt(s.width * s.width + s.height * s.height) / math.sqrt2;
    return Path()
      ..addOval(Rect.fromCircle(center: s.center(Offset.zero), radius: r));
  }

  @override
  bool shouldReclip(_CircleClip o) => o.p != p;
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.r, this.turn, this.c);
  final double r, turn;
  final Color c;
  @override
  void paint(Canvas canvas, Size size) {
    final rr = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r));
    final shader = SweepGradient(
      colors: [
        kTransparent,
        kTransparent,
        cmix(c, .6, kTransparent),
        c,
        kTransparent,
      ],
      stops: const [0, .5, .75, .88, 1],
      transform: GradientRotation(turn * 2 * math.pi - math.pi / 2),
    ).createShader(Offset.zero & size);
    canvas.drawDRRect(rr, rr.deflate(2.5), Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(_RingPainter o) => true;
}

class _ShinePainter extends CustomPainter {
  _ShinePainter(this.p, this.c);
  final double p;
  final Color c;
  @override
  void paint(Canvas canvas, Size size) {
    // background-size 300 %: the shine (40–60 % of a 3× wide gradient) slides from the end to the start
    final w = size.width * 3, x0 = (size.width - w) * (1 - p);
    final rect = Rect.fromLTWH(x0, 0, w, size.height);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = cssLinear(
          105,
          rect.size,
          [kTransparent, c, kTransparent],
          const [.4, .5, .6],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_ShinePainter o) => true;
}

/// Burst (a ring and eight dots) and confetti (18 bits), from the button's centre.
class _FxPainter extends CustomPainter {
  _FxPainter(this.kind, this.t, this.h, this.ok, this.cols);
  final String kind;
  final double t, h;
  final Color ok;
  final List<Color> cols;
  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    if (kind == 'burst') {
      final rp = kAuEase.transform(auClamp((t - 120) / 620, 0, 1));
      if (t > 120 && rp < 1) {
        canvas.drawCircle(
          o,
          h / 2 * (1 + 1.1 * rp),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = ok.withValues(alpha: .7 * (1 - rp)),
        );
      }
      final dp = auClamp((t - 140) / 640, 0, 1);
      if (t > 140 && dp < 1) {
        final e = kAuEase.transform(dp);
        for (var i = 0; i < 8; i++) {
          final a = i / 8 * math.pi * 2, rr = h * .95;
          final f = e < .4 ? e / .4 * .7 : .7 + .3 * (e - .4) / .6;
          final sc = e < .4 ? .4 + .6 * e / .4 : 1 - .8 * (e - .4) / .6;
          final op = e < .4 ? e / .4 : 1 - (e - .4) / .6;
          canvas.drawCircle(
            o + Offset(math.cos(a) * rr * f, math.sin(a) * rr * f),
            4 * sc,
            Paint()..color = ok.withValues(alpha: op),
          );
        }
      }
    } else {
      final e = const Cubic(.2, .7, .4, 1).transform(auClamp(t / 900, 0, 1));
      for (var i = 0; i < 18; i++) {
        final a = -math.pi / 2 + (i / 17 - .5) * 2.4, v = 60 + (i * 37 % 50);
        final x = math.cos(a) * v * 1.6, y = math.sin(a) * v;
        final Offset p;
        final double rot, op;
        if (e < .55) {
          final u = e / .55;
          p = Offset(x * .8 * u, y * u);
          rot = (200 + i * 30) * u;
          op = 1;
        } else {
          final u = (e - .55) / .45;
          p = Offset(x * .8 + (x - x * .8) * u, y + (y * .3 + 40 - y) * u);
          rot = 200 + i * 30 + (180 + i * 10) * u;
          op = 1 - u;
        }
        canvas.save();
        canvas.translate(o.dx + p.dx, o.dy + p.dy);
        canvas.rotate(rot * math.pi / 180);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-3.5, -5.5, 7, 11),
            const Radius.circular(2),
          ),
          Paint()..color = cols[i % 4].withValues(alpha: op),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_FxPainter o) => true;
}

/// A secondary button (`.au-btn-ghost`): an outline in the family's edge.
class AuGhostButton extends StatelessWidget {
  const AuGhostButton({
    super.key,
    required this.look,
    required this.label,
    required this.onTap,
  });
  final AuLook look;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l = look;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: AuBox(
          radius: BorderRadius.circular(l.btnR),
          color: l.clean
              ? const Color(0xFFFFFFFF)
              : l.btnBorder > 0
              ? l.k.bg
              : null,
          // a deep stage: glass (white .09 → .04), a lit top edge, a white .22 edge (auth.css)
          gradient: l.deepStage
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color.fromRGBO(255, 255, 255, .09),
                    Color.fromRGBO(255, 255, 255, .04),
                  ],
                )
              : null,
          insets: [
            if (l.deepStage)
              const AuInset(Color.fromRGBO(255, 255, 255, .1), dy: 1),
          ],
          shadows: [
            if (l.clean) AuLook.cleanShadow,
            if (l.btnHard != null)
              BoxShadow(color: l.btnBorderColor ?? l.k.ink, offset: l.btnHard!),
          ],
          border: l.btnBorder > 0 ? l.btnBorder : 1,
          borderColor: l.btnBorder > 0
              ? (l.btnBorderColor ?? l.k.ink)
              : l.deepStage
              ? const Color.fromRGBO(255, 255, 255, .22)
              : l.edge,
          child: SizedBox(
            height: l.btnH,
            width: double.infinity,
            child: Center(
              child: Text(
                label,
                style: l.text(
                  (l.clean ? 16 : 17) * l.s,
                  weight: 600,
                  color: l.ink,
                  height: 1.375,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.au-cta`: the main button and anything under it, 12 apart, the family's top margin.
class AuCta extends StatelessWidget {
  const AuCta({super.key, required this.look, required this.children});
  final AuLook look;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: look.ctaTop),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, w) in children.indexed) ...[
          if (i > 0) const SizedBox(height: 12),
          w,
        ],
      ],
    ),
  );
}

/// The circle's label (`.au-btn-label` in an h-wide button): wrapped between words only, as
/// Chrome does; a word longer than [h] overflows the circle to the end (the box is the
/// min-content width) instead of breaking inside the word. Only its height shows (it is hidden
/// while the circle is up), and that height grows the button for a long label.
Widget _circleLabel(
  BuildContext context,
  String label,
  TextStyle style,
  double h,
) {
  final dir = Directionality.maybeOf(context) ?? TextDirection.ltr;
  double widthOf(String t) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: style),
      textDirection: dir,
    )..layout();
    final w = tp.width;
    tp.dispose();
    return w;
  }

  final words = label.split(' ').where((w) => w.isNotEmpty);
  final minContent = words.isEmpty
      ? 0.0
      : words.map(widthOf).reduce(math.max).ceilToDouble();
  final w = math.max(h, minContent);
  final tp = TextPainter(
    text: TextSpan(text: label, style: style),
    textDirection: dir,
    textAlign: TextAlign.center,
  )..layout(maxWidth: w);
  final textH = tp.height;
  tp.dispose();
  return SizedBox(
    width: h,
    height: textH,
    child: OverflowBox(
      alignment: AlignmentDirectional.topStart,
      minWidth: w,
      maxWidth: w,
      child: Text(label, style: style, textAlign: TextAlign.center),
    ),
  );
}
