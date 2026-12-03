import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fonts.dart';
import 'hero.dart';
import 'icons.dart';
import 'look.dart';
import 'motion.dart';
import 'presets.g.dart';
import 'svg.dart';

// Pieces the phase-2c/2d layouts share (steps, editorial, letter, shield, ticket, gate,
// farewell): their stage parts, top bar, account card, checkbox and the one-number heroes.

/// steps' field box (`.au[data-family="steps"] .au-f-box`): a 2 px ink edge, a hard 4 px offset
/// shadow (red with an error), the highlight wash on focus and a ✓ when the value checks out.
class AuNbBox extends StatelessWidget {
  const AuNbBox({
    super.key,
    required this.look,
    required this.focus,
    required this.err,
    required this.ok,
    required this.child,
  });
  final AuLook look;
  final bool focus, err, ok;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final edge = err ? k.error : k.ink;
    final h = l.h;
    return AuBox(
      radius: BorderRadius.circular(14),
      color: focus ? cmix(k.hl, .35, k.bg) : k.bg,
      border: 2,
      borderColor: edge,
      shadows: [BoxShadow(color: edge, offset: const Offset(4, 4))],
      child: SizedBox(
        height: h,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Positioned.fill(child: child),
            if (ok)
              PositionedDirectional(
                end: 14,
                top: 0,
                bottom: 0,
                // '✓' (700, the ok colour): the kit's Inter has no check mark, so it is drawn
                child: Center(
                  child: AuStroke(
                    'M4.5 12.5l4.5 5L19.5 6.5',
                    color: k.ok,
                    size: 15 * l.s,
                    width: 2.6,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One CSS number on a spring (engine.js `varHero` / `typeHero`): critically damped towards
/// [target], a first step of at most [maxStep] on the next frame, an error knocks it back by
/// [kick]. The value carries over from screen to screen (the HTML keeps it on the root).
class AuSpringQ extends StatefulWidget {
  const AuSpringQ({
    super.key,
    required this.c,
    required this.k,
    required this.target,
    required this.builder,
    this.maxStep = 0,
    this.kick = 0,
    this.child,
  });
  final AuthController c;
  final double k, maxStep, kick;
  final double Function() target;
  final Widget Function(BuildContext context, double q, Widget? child) builder;
  final Widget? child;

  static final Expando<double> _q = Expando();
  static double last(AuthController c) => _q[c] ?? 0;

  @override
  State<AuSpringQ> createState() => _AuSpringQState();
}

class _AuSpringQState extends State<AuSpringQ>
    with SingleTickerProviderStateMixin {
  late final Ticker _t = createTicker(_tick);
  late double q, vq = 0, target;
  Duration? _last;
  late int _err;
  AuthController get c => widget.c;
  bool get calm => c.still || c.reduced;

  @override
  void initState() {
    super.initState();
    _err = c.heroErrTick;
    target = widget.target();
    q = calm ? target : AuSpringQ._q[c] ?? 0;
    AuSpringQ._q[c] = q;
    c.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _update();
    });
  }

  void _update() {
    target = widget.target();
    if (calm) {
      q = target;
      vq = 0;
      AuSpringQ._q[c] = q;
      if (mounted) setState(() {});
      return;
    }
    if (c.heroErrTick != _err) {
      _err = c.heroErrTick;
      if (c.heroErr != null && c.heroErr != 'offline') vq -= widget.kick;
    }
    if (widget.maxStep > 0) {
      q += ((target - q) * .4).clamp(-widget.maxStep, widget.maxStep);
    }
    if (!_t.isActive) {
      _last = null;
      _t.start();
    }
    if (mounted) setState(() {});
  }

  void _tick(Duration now) {
    final dt = math.min(
      .05,
      _last == null ? 0.0 : (now - _last!).inMicroseconds / 1e6,
    );
    _last = now;
    final k = widget.k, d = 2 * math.sqrt(k);
    vq += (-k * (q - target) - d * vq) * dt;
    q += vq * dt;
    if ((q - target).abs() < .001 && vq.abs() < .01) {
      q = target;
      vq = 0;
      _t.stop();
    }
    AuSpringQ._q[c] = q;
    setState(() {});
  }

  @override
  void dispose() {
    c.removeListener(_update);
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, q, widget.child);
}

/// The stage's brand (`.au-stage-brand`): the mark and the name; centred once Back shows.
class VxStageBrand extends StatelessWidget {
  const VxStageBrand({
    super.key,
    required this.c,
    required this.look,
    required this.color,
    this.markColor,
    this.hidden = false,
    this.caps = false,
  });
  final AuthController c;
  final AuLook look;
  final Color color;
  final Color? markColor;
  final bool hidden, caps;
  @override
  Widget build(BuildContext context) {
    final l = look, back = c.showBack;
    return Positioned(
      left: 0,
      right: 0,
      top: l.status + 10,
      height: 24,
      child: AuTween(
        target: hidden ? 0 : 1,
        duration: c.calmMotion ? Duration.zero : kAuQuick,
        builder: (context, v, child) => Opacity(opacity: v, child: child),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: back ? 0 : l.gutter),
          child: OverflowBox(
            maxHeight: double.infinity,
            child: Row(
              mainAxisAlignment: back
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                AuMark(
                  mark: c.app.mark,
                  color: markColor ?? c.colors.accent,
                  size: 24,
                  letter: c.app.brand.isEmpty
                      ? 'S'
                      : c.app.brand[0].toUpperCase(),
                  font: AuFonts.display(l.titleType, size: 30, weight: 700),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    caps ? c.app.brand.toUpperCase() : c.app.brand,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AuFonts.display(
                      c.ax.type,
                      size: (caps ? 13 : 16) * l.s,
                      weight: caps ? 700 : 650,
                      color: color,
                      height: 1,
                      ls: caps ? .2 : -.01,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The hero in its box on the stage (`.au-hero`): a focused field tips it back, offline greys it,
/// the first screen fades it in; [transform] is the layout's own turn (ticket's welcome).
class VxHero extends StatelessWidget {
  const VxHero({
    super.key,
    required this.c,
    required this.hero,
    required this.enterMs,
    required this.first,
    this.shadow,
  });
  final AuthController c;
  final AuVectorHero hero;
  final ValueListenable<double> enterMs;
  final bool first;

  /// A drop shadow under the drawing (`filter: drop-shadow(...)`), drawn by the caller.
  final Widget Function(Widget)? shadow;

  @override
  Widget build(BuildContext context) {
    Widget h = AuHeroView(c: c, hero: hero);
    if (shadow != null) h = shadow!(h);
    final focusing =
        !c.reduced && !c.still && c.fields.values.any((f) => f.focus.hasFocus);
    h = AuTween(
      target: focusing ? 1 : 0,
      duration: c.calmMotion
          ? Duration.zero
          : const Duration(milliseconds: 700),
      child: h,
      builder: (context, v, child) => v == 0
          ? child!
          : Transform(
              alignment: const Alignment(0, .4),
              transform: Matrix4.identity()
                ..setEntry(3, 2, -1 / 900)
                ..rotateX(8 * v * math.pi / 180)
                ..scaleByDouble(1 - .02 * v, 1 - .02 * v, 1, 1),
              child: child,
            ),
    );
    if (!c.calmMotion && first) {
      h = ValueListenableBuilder<double>(
        valueListenable: enterMs,
        child: h,
        builder: (context, ms, child) {
          final p = kAuEase.transform(auClamp(ms / 480, 0, 1));
          return Opacity(
            opacity: p,
            child: Transform.translate(
              offset: Offset(0, 10 * (1 - p)),
              child: Transform.scale(scale: .94 + .06 * p, child: child),
            ),
          );
        },
      );
    }
    final offline = c.heroErr == 'offline';
    return AuTween(
      target: offline ? 1 : 0,
      duration: c.calmMotion
          ? Duration.zero
          : const Duration(milliseconds: 300),
      child: h,
      builder: (context, v, child) => v == 0
          ? child!
          : Opacity(
              opacity: 1 - .25 * v,
              child: ColorFiltered(
                colorFilter: vxSaturate(1 - .7 * v),
                child: child,
              ),
            ),
    );
  }
}

ColorFilter vxSaturate(double s) {
  const lr = .2126, lg = .7152, lb = .0722;
  return ColorFilter.matrix([
    lr + (1 - lr) * s, lg - lg * s, lb - lb * s, 0, 0, //
    lr - lr * s, lg + (1 - lg) * s, lb - lb * s, 0, 0,
    lr - lr * s, lg - lg * s, lb + (1 - lb) * s, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

/// The top bar (`.au-topbar`): Back after the entry, else the wordmark ([wordmark]: editorial,
/// gate), in [color]; [rule] draws editorial's hairline under it.
class VxTopbar extends StatelessWidget {
  const VxTopbar({
    super.key,
    required this.c,
    required this.look,
    required this.color,
    this.wordmark = false,
    this.wordSize = 19,
    this.rule,
  });
  final AuthController c;
  final AuLook look;
  final Color color;
  final bool wordmark;
  final double wordSize;
  final Color? rule;
  @override
  Widget build(BuildContext context) {
    final l = look, rtl = c.opts.rtl;
    Widget? lead;
    if (c.showBack) {
      lead = Semantics(
        button: true,
        label: 'Back',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: c.back,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(rtl ? -1 : 1, 1, 1),
                child: AuIcon(AuIcons.back, color: color, size: 22),
              ),
            ),
          ),
        ),
      );
    } else if (wordmark) {
      lead = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          c.app.brand,
          maxLines: 1,
          softWrap: false,
          style: AuFonts.display(
            l.titleType,
            size: wordSize * l.s,
            weight: 600,
            color: color,
            height: 1,
            ls: -.01,
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        border: rule == null
            ? null
            : Border(bottom: BorderSide(color: rule!, width: 1)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: lead ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// A returning user's account card (`.au-account`, big: `.au-account-big`).
class VxAccount extends StatelessWidget {
  const VxAccount({
    super.key,
    required this.look,
    this.big = false,
    this.dim = 0,
  });
  final AuLook look;
  final bool big;

  /// farewell's hold: what you are about to lose fades and blurs (0 … 1).
  final double dim;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final c = look.c, name = c.userName, ini = c.userInitials;
    final av = big ? 52.0 : 44.0;
    return Padding(
      padding: EdgeInsets.only(bottom: big ? 20 : 16),
      child: AuBox(
        radius: BorderRadius.circular(18),
        color: cmix(k.ink, .04, k.bg),
        child: Padding(
          padding: big
              ? const EdgeInsets.all(16)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: av,
                height: av,
                decoration: BoxDecoration(
                  color: k.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  ini,
                  style: l.text(
                    16 * l.s,
                    weight: 600,
                    color: k.onPrimary,
                    height: 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CssText(name, l.text(16 * l.s, weight: 600, height: 1.375)),
                    const SizedBox(height: 2),
                    CssText(
                      c.userEmail,
                      l.text(14 * l.s, color: k.muted, height: 1.375),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A plain labelled checkbox (engine.js `checkbox()`, `.au-check`): 22 px, radius 6, 1.5 px edge;
/// on: the primary with a drawn tick; an error rings it red. [nb]: steps' 2 px ink edge.
class VxCheck extends StatelessWidget {
  const VxCheck({
    super.key,
    required this.c,
    required this.look,
    required this.label,
    required this.on,
    required this.onTap,
    this.error = false,
    this.nb = false,
    this.rich,
  });
  final AuthController c;
  final AuLook look;
  final String label;
  final bool on, error, nb;
  final VoidCallback onTap;
  final List<InlineSpan>? rich;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final dur = c.calmMotion ? Duration.zero : kAuEnter;
    final st = l.text(15 * l.s, color: k.ink, height: 1.4);
    final box = AuBox(
      radius: BorderRadius.circular(6),
      color: on ? k.primary : k.bg,
      border: nb ? 2 : 1.5,
      borderColor: on
          ? k.primary
          : error
          ? k.error
          : nb
          ? k.ink
          : k.line,
      shadows: [if (error && !on) auRing(1, k.error)],
      child: SizedBox(
        width: 22,
        height: 22,
        child: Center(
          child: AuTween(
            target: on ? 1 : 0,
            duration: dur,
            builder: (context, d, _) => AuStroke(
              AuIcons.checkD,
              color: k.onPrimary,
              size: 14,
              width: 3,
              draw: d,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      checked: on,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 22, height: 22, child: box),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: rich != null
                    ? CssText.rich(TextSpan(children: rich), st)
                    : CssText(label, st),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- drawing helpers for the vector heroes (letter, shield, ticket) -------------------------

/// SVG `<text x y text-anchor textLength>`: [text] in [style] with its baseline at [y]
/// ([anchor]: `start` · `middle`); [length] stretches it to that width (`spacingAndGlyphs`).
void vxText(
  Canvas canvas,
  String text,
  TextStyle style,
  double x,
  double y, {
  String anchor = 'start',
  double? length,
}) {
  if (text.isEmpty) return;
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final base = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
  final w = tp.width;
  final sx = length != null && w > 0 ? length / w : 1.0;
  final drawW = w * sx;
  final left = anchor == 'middle' ? x - drawW / 2 : x;
  canvas.save();
  canvas.translate(left, y - base);
  if (sx != 1) canvas.scale(sx, 1);
  tp.paint(canvas, Offset.zero);
  canvas.restore();
  tp.dispose();
}

/// The app's mark (Splash `mark()`, a 64-unit drawing) at [size] units, its top-left at the origin.
void vxMark(
  Canvas canvas,
  String mark,
  Color color,
  double size, {
  String letter = 'S',
  TextStyle? font,
}) {
  final shapes = kSplashMarks[mark] ?? kSplashMarks['monogram']!;
  canvas.save();
  canvas.scale(size / 64);
  for (final (kind, g, sw, op) in shapes) {
    if (op == 0) continue;
    final n = kind == 'p'
        ? const <double>[]
        : g.split(' ').map(double.parse).toList();
    final col = color.withValues(alpha: color.a * op);
    if (kind == 't') {
      vxText(
        canvas,
        letter,
        (font ?? const TextStyle()).copyWith(fontSize: n[2], color: col),
        n[0],
        n[1],
        anchor: 'middle',
      );
      continue;
    }
    final d = switch (kind) {
      'c' => svgCircle(n[0], n[1], n[2]),
      'r' => svgRect(n[0], n[1], n[2], n[3], n[4]),
      _ => g,
    };
    final p = Paint()..color = col;
    if (sw > 0) {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = sw
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }
    canvas.drawPath(svgPath(d), p);
  }
  canvas.restore();
}

/// CSS `filter: drop-shadow(dx dy blur color) …` on a drawing: [draw] paints it (in the
/// canvas's current units); the shadows are given in CSS px and turned into those units.
void vxDropShadows(
  Canvas canvas,
  void Function(Canvas) draw,
  List<(double dx, double dy, double blur, Color color)> shadows, {
  Rect? bounds,
}) {
  final rec = ui.PictureRecorder();
  draw(Canvas(rec));
  final pic = rec.endRecording();
  final m = canvas.getTransform();
  final s = math.sqrt(m[0] * m[0] + m[1] * m[1]);
  for (final (dx, dy, blur, col) in shadows.reversed) {
    final sigma = blur / 2 / s;
    canvas.saveLayer(
      null,
      Paint()
        ..colorFilter = ColorFilter.mode(col, BlendMode.srcIn)
        ..imageFilter = sigma > 0
            ? ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma)
            : null,
    );
    canvas.translate(dx / s, dy / s);
    canvas.drawPicture(pic);
    canvas.restore();
  }
  canvas.drawPicture(pic);
  pic.dispose();
}

/// The page (`.au` background) with its `.au-bgl` layer over it; offline greys the layer
/// (craft.css: `saturate(.3)`, opacity .75, 300 ms), so the page under it shows through.
class VxPage extends StatelessWidget {
  const VxPage({super.key, required this.c, required this.base, this.bgl});
  final AuthController c;
  final List<Widget> base;
  final Widget? bgl;
  @override
  Widget build(BuildContext context) {
    final off = c.heroErr == 'offline';
    return Stack(
      fit: StackFit.expand,
      children: [
        ...base,
        if (bgl != null)
          AuTween(
            target: off ? 1 : 0,
            duration: c.calmMotion
                ? Duration.zero
                : const Duration(milliseconds: 300),
            child: bgl,
            builder: (context, v, child) => v == 0
                ? child!
                : Opacity(
                    opacity: 1 - .25 * v,
                    child: ColorFiltered(
                      colorFilter: vxSaturate(1 - .7 * v),
                      child: child,
                    ),
                  ),
          ),
      ],
    );
  }
}

/// `repeating-linear-gradient(0deg, c 0 1px, transparent 1px 3px)`: a 1 px line every 3 px, from the bottom.
class VxLines extends StatelessWidget {
  const VxLines({super.key, required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _LinesPainter(color), size: Size.infinite);
}

class _LinesPainter extends CustomPainter {
  _LinesPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var y = size.height - 1; y > -1; y -= 3) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), p);
    }
  }

  @override
  bool shouldRepaint(_LinesPainter o) => o.color != color;
}

/// A deep stage's sheet light (`.au[data-staged][data-tone="deep"] .au-screen::before`), as the view draws it.
class VxDeepGlow extends CustomPainter {
  VxDeepGlow(this.core, this.fall);
  final Color core, fall;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final r = Offset.zero & size;
    canvas.saveLayer(r, Paint());
    // linear-gradient(180deg, white .04 60px, white .015 46%, white 0)
    final h = size.height;
    canvas.drawRect(
      r,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, h),
          const [
            Color.fromRGBO(255, 255, 255, .04),
            Color.fromRGBO(255, 255, 255, .04),
            Color.fromRGBO(255, 255, 255, .015),
            Color.fromRGBO(255, 255, 255, 0),
          ],
          [0, math.min(60 / h, .46), .46, 1],
        ),
    );
    // radial-gradient(95% 320px at 50% 30px, fall 7%, transparent)
    _radial(
      canvas,
      r,
      Offset(size.width * .5, 30),
      size.width * .95,
      320,
      [cmix(fall, .07, kTransparent), kTransparent],
      const [0, 1],
    );
    // radial-gradient(52% 150px at 48% 30px, core 20%, fall 6% 60%, transparent)
    _radial(
      canvas,
      r,
      Offset(size.width * .48, 30),
      size.width * .52,
      150,
      [
        cmix(core, .2, kTransparent),
        cmix(fall, .06, kTransparent),
        kTransparent,
      ],
      const [0, .6, 1],
    );
    // mask-image: linear-gradient(180deg, transparent 0, #000 64px)
    canvas.drawRect(
      r,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, 64), const [
          Color(0x00000000),
          Color(0xFF000000),
        ]),
    );
    canvas.restore();
  }

  static void _radial(
    Canvas canvas,
    Rect r,
    Offset at,
    double rx,
    double ry,
    List<Color> colors,
    List<double> stops,
  ) {
    final (cs, st) = premulStops(colors, stops);
    final m = Matrix4.identity()
      ..translateByDouble(at.dx, at.dy, 0, 1)
      ..scaleByDouble(rx, ry, 1, 1);
    canvas.drawRect(
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          cs,
          st,
          TileMode.clamp,
          m.storage,
        ),
    );
  }

  @override
  bool shouldRepaint(VxDeepGlow o) => o.core != core || o.fall != fall;
}
