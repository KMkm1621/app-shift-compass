import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../heroes/stage_seq.dart';
import 'blocks.dart';
import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_vecparts.dart';
import 'look.dart';
import 'motion.dart';

// Pieces the hero layouts share (stage, stage2, stagePhone, aurora, constellation, marquee,
// session): their stage lights, the hero box, the top link, the ghost buttons.

/// `.au-stage` on a light page (auth.css): the accent's soft pool over a faint wash.
Widget h3LightStage(AuLook l) {
  final k = l.k;
  return Stack(
    fit: StackFit.expand,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [cmix(k.accent, .05, k.bg), k.bg],
          ),
        ),
      ),
      AuRadial(
        colors: [
          cmix(k.accent, .15, k.bg),
          cmix(k.accent, .06, k.bg),
          kTransparent,
        ],
        stops: const [0, .55, 1],
        at: const Offset(.52, .66),
        size: const Size(.7, .58),
      ),
    ],
  );
}

/// `.au[data-staged][data-tone="deep"] .au-stage` (flagship pass 3): the night, a pool of light
/// on the floor that ends inside the stage, and the light around the hero.
Widget h3DeepStage(AuLook l) {
  final k = l.k;
  return Stack(
    fit: StackFit.expand,
    children: [
      ColoredBox(color: k.deep),
      AuRadial(
        colors: [
          cmix(l.glowCore, .22, kTransparent),
          cmix(l.glowFall, .08, kTransparent),
          kTransparent,
        ],
        stops: const [0, .5, .74],
        at: const Offset(.48, .46),
        size: const Size(.56, .40),
      ),
      AuRadial(
        colors: [
          cmix(k.glow, .7, kTransparent),
          cmix(l.glowFall, .22, kTransparent),
          kTransparent,
        ],
        stops: const [0, .46, .74],
        at: const Offset(.47, .80),
        size: const Size(.40, .17),
      ),
    ],
  );
}

/// CSS `saturate(s) brightness(b)` as one colour matrix.
ColorFilter h3SatBright(double s, double b) {
  const lr = .2126, lg = .7152, lb = .0722;
  return ColorFilter.matrix([
    b * (lr + (1 - lr) * s), b * (lg - lg * s), b * (lb - lb * s), 0, 0, //
    b * (lr - lr * s), b * (lg + (1 - lg) * s), b * (lb - lb * s), 0, 0,
    b * (lr - lr * s), b * (lg - lg * s), b * (lb + (1 - lb) * s), 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

/// The hero's box on the stage (`.au-hero`): a focused field tips it back (perspective 900,
/// rotateX 8°, scale .98; 700 ms), offline greys it (saturate .3, opacity .75), the first screen
/// fades it in (scale .94, 10 px, 480 ms).
class H3HeroBox extends StatelessWidget {
  const H3HeroBox({
    super.key,
    required this.c,
    required this.enterMs,
    required this.first,
    required this.child,
  });
  final AuthController c;
  final ValueListenable<double> enterMs;
  final bool first;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    Widget h = child;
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

/// The stage's top link (`.au-top-link`, `topSwitch`): "Create account" / "Sign in" in a pill of
/// the page (light: the page at 70 %; deep: white .14 with white words).
class H3TopLink extends StatelessWidget {
  const H3TopLink({
    super.key,
    required this.look,
    required this.label,
    required this.onTap,
    this.deep = false,
  });
  final AuLook look;
  final String label;
  final VoidCallback onTap;
  final bool deep;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AuBox(
          radius: BorderRadius.circular(22),
          color: deep
              ? const Color.fromRGBO(255, 255, 255, .14)
              : cmix(k.bg, .7, kTransparent),
          child: SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  style: l.text(
                    15 * l.s,
                    weight: 600,
                    color: deep ? const Color(0xFFFFFFFF) : k.accent,
                    height: 1.375,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// How a ghost button (`.au-btn-ghost`) is dressed.
enum H3GhostTone {
  /// auth.css: a 1 px line.
  plain,

  /// stage2: the line at 55 % on the page.
  stage2,

  /// a deep stage: white .09 → .04 glass, a lit top edge, a white .22 line.
  deep,

  /// aurora's "Continue with email": the page behind it.
  page,
}

/// `.au-btn-ghost`: the second choice, `--au-h` tall, the button's radius, 17 px 600 words in ink.
class H3Ghost extends StatelessWidget {
  const H3Ghost({
    super.key,
    required this.look,
    required this.label,
    required this.onTap,
    this.tone = H3GhostTone.plain,
  });
  final AuLook look;
  final String label;
  final VoidCallback onTap;
  final H3GhostTone tone;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final deep = tone == H3GhostTone.deep;
    final edge = switch (tone) {
      H3GhostTone.stage2 => cmix(k.line, .55, k.bg),
      H3GhostTone.deep => const Color.fromRGBO(255, 255, 255, .22),
      _ => k.line,
    };
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AuBox(
          radius: BorderRadius.circular(l.btnR),
          color: tone == H3GhostTone.page ? k.bg : null,
          gradient: deep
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
            if (deep) const AuInset(Color.fromRGBO(255, 255, 255, .1), dy: 1),
          ],
          border: 1,
          borderColor: edge,
          child: SizedBox(
            height: l.h,
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: l.text(
                    17 * l.s,
                    weight: 600,
                    color: k.ink,
                    height: 1.375,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One of the app's own photos (`assets/photos/<id>.webp`), `object-fit: cover`; empty while it loads.
class H3Photo extends StatefulWidget {
  const H3Photo({super.key, required this.id});
  final String id;

  static final Map<String, ui.Image> _cache = {};
  static final Map<String, Future<ui.Image>> _loading = {};

  @override
  State<H3Photo> createState() => _H3PhotoState();
}

class _H3PhotoState extends State<H3Photo> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(H3Photo o) {
    super.didUpdateWidget(o);
    if (o.id != widget.id) _load();
  }

  void _load() {
    final id = widget.id;
    if (H3Photo._cache.containsKey(id)) return;
    (H3Photo._loading[id] ??= AuAssets.image('assets/photos/$id.webp')).then((
      img,
    ) {
      H3Photo._cache[id] = img;
      if (mounted) setState(() {});
    }, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) => RawImage(
    image: H3Photo._cache[widget.id],
    fit: BoxFit.cover,
    filterQuality: FilterQuality.medium,
    width: double.infinity,
    height: double.infinity,
  );
}

/// `<p class="au-switch">` as the last thing in a sheet or a glass card: its paragraph margin
/// (1em at the end) stays inside the card.
class H3SwitchEnd extends StatelessWidget {
  const H3SwitchEnd({
    super.key,
    required this.look,
    required this.q,
    required this.a,
    required this.onTap,
  });
  final AuLook look;
  final String q, a;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 15 * look.s),
    child: AuSwitchRow(look: look, q: q, a: a, onTap: onTap),
  );
}
