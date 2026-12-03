import 'package:flutter/material.dart';

import 'args.dart';
import 'logo.dart';
import 'splash.dart';
import 'text.dart';

/// How a splash is coloured.
enum SplashLooks {
  /// In the app's colours ([AppSplash.colors]).
  app,

  /// In the colours the splash was designed in (the app's words, logo and
  /// photos still go in).
  original,
}

/// The app's colours for a splash: the [background] it plays on, the [ink]
/// the logo and name are drawn in, an [accent] for highlights and an
/// optional [muted] for the tagline (default: ink over the background, made
/// readable).
@immutable
class SplashColors {
  const SplashColors({required this.background, required this.ink, required this.accent, this.muted});

  /// From the app's colour scheme: the splash plays on its primary colour.
  /// The accent is the scheme's most vivid colour that stands out on it
  /// ([pickAccent]) — a theme's `secondary` is often a dark ink for buttons,
  /// which would turn a splash's accent shapes black.
  factory SplashColors.fromScheme(ColorScheme s) => SplashColors(
        background: s.primary,
        ink: s.onPrimary,
        accent: pickAccent(s.primary, s.onPrimary, [s.secondary, s.tertiary, s.secondaryContainer, s.tertiaryContainer, s.primaryContainer, s.inversePrimary]),
      );

  /// From the app's colour scheme, on its surface (a light / dark splash in
  /// the app's background colour, the primary colour as accent).
  factory SplashColors.onSurface(ColorScheme s) =>
      SplashColors(background: s.surface, ink: s.onSurface, accent: pickAccent(s.surface, s.onSurface, [s.primary, s.secondary, s.tertiary]));

  /// Colours a scheme has when the app never set them (Material's baseline
  /// purples): never a brand's accent.
  static final Set<int> _unset = {
    for (final s in [const ColorScheme.light(), const ColorScheme.dark()])
      for (final c in [s.secondary, s.tertiary, s.secondaryContainer, s.tertiaryContainer, s.primaryContainer, s.inversePrimary, s.primary]) c.toARGB32(),
  };

  /// The accent a designer would pick from [candidates] for a splash on
  /// [background]: a colour the app set (not Material's baseline), a real
  /// colour (not a grey or near-black) that stands out on the background
  /// (contrast ≥ 1.6), the most vivid first. When the theme has none, an
  /// analogous colour next to the background's hue (red → orange-gold).
  static Color pickAccent(Color background, Color ink, List<Color> candidates) {
    double sat(Color c) {
      final h = HSLColor.fromColor(c);
      // Saturation counts only where the colour is not near black or white.
      return h.saturation * (1 - (2 * h.lightness - 1).abs());
    }

    double contrast(Color a, Color b) {
      final x = a.computeLuminance(), y = b.computeLuminance();
      return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
    }

    // 1. A vivid colour the app set itself (a real brand accent).
    Color? best;
    var score = -1.0;
    for (final c in candidates) {
      if (_unset.contains(c.toARGB32()) || contrast(c, background) < 1.6 || sat(c) < .4) continue;
      final s = sat(c) + (contrast(c, background) > 4 ? .2 : contrast(c, background) / 20);
      if (s > score) {
        score = s;
        best = c;
      }
    }
    if (best != null) return best;
    final h = HSLColor.fromColor(background);
    final light = background.computeLuminance() < .4;
    double hueGap(double a, double b) {
      final d = (a - b).abs() % 360;
      return d > 180 ? 360 - d : d;
    }

    // 2. A seeded theme (ColorScheme.fromSeed) has only pastel or muted extra
    //    colours — a splash accent drawn from them looks washed out. Keep the
    //    theme's harmony (the hue of its most colourful extra colour, if it
    //    differs from the background's) and make it bold.
    HSLColor? hue;
    for (final c in candidates) {
      if (_unset.contains(c.toARGB32())) continue;
      final x = HSLColor.fromColor(c);
      if (x.saturation < .3 || hueGap(x.hue, h.hue) < 25) continue;
      if (hue == null || x.saturation > hue.saturation) hue = x;
    }
    // 3. Else an analogous accent: the background's hue turned 40°.
    var a = hue != null
        ? HSLColor.fromAHSL(1, hue.hue, .85, light ? .6 : .42)
        : HSLColor.fromAHSL(1, (h.hue + 40) % 360, h.saturation < .25 ? .6 : (h.saturation * .9).clamp(.55, .9), light ? .6 : .38);
    // Lightened (or darkened on a light background) until it stands out.
    for (var i = 0; i < 8 && contrast(a.toColor(), background) < 1.8; i++) {
      a = a.withLightness((a.lightness + (light ? .05 : -.05)).clamp(0.0, 1.0));
    }
    return a.toColor();
  }

  final Color background, ink, accent;
  final Color? muted;
}

/// A tested splash from the kit, filled with the app's own values — the one
/// widget an app writes. It plays over the app's first screen ([child]) and
/// leaves when the intro has played and [ready] completed (never on a
/// timer); a tap skips the intro; reduced motion shows it at once.
///
/// ```dart
/// AppSplash(
///   splash: Splashes.foodRiderDash,
///   look: SplashLooks.app,
///   brand: 'Dashly',
///   tagline: 'Good food, delivered fast',
///   colors: SplashColors.fromScheme(Theme.of(context).colorScheme),
///   logo: const SplashLogo.svg(dashlyLogoSvg),
///   values: const {'sale': '25 min'},
///   ready: appStartup, // the app's real start-up work
///   child: const HomeScreen(),
/// )
/// ```
class AppSplash extends StatefulWidget {
  const AppSplash({
    super.key,
    required this.splash,
    this.look = SplashLooks.app,
    required this.brand,
    this.tagline,
    this.colors,
    this.logo,
    this.values = const {},
    this.categories,
    this.images = const [],
    this.avatars = const [],
    this.ready,
    required this.child,
    this.fonts,
    this.maxWait = const Duration(seconds: 5),
    this.skippable = true,
    this.onDone,
    this.handoffTo,
  });

  /// Which splash (`Splashes.<name>`).
  final SplashDef splash;
  final SplashLooks look;

  /// The app's name, as it should read.
  final String brand;

  /// One short line under the name (the splash's own when null).
  final String? tagline;

  /// The app's colours (used with [SplashLooks.app]).
  final SplashColors? colors;

  /// The app's logo (default: the splash's own drawn mark).
  final SplashLogo? logo;

  /// The short values a splash shows besides the name, by the keys it lists
  /// (e.g. `sale: '25 min'`, `currency: '€'`, `city: 'Lisbon'`).
  final Map<String, String> values;

  /// Category names, for the splashes that show some (e.g. a menu's
  /// sections).
  final List<String>? categories;

  /// The app's own photos, for the splashes that show photos.
  final List<ImageProvider> images;

  /// The app's own people photos, for the splashes that show avatars.
  final List<ImageProvider> avatars;

  /// The app's real start-up work.
  final Future<void>? ready;

  /// The app's first screen.
  final Widget child;
  /// The app's own typefaces (e.g. `SplashTypefaces(display: GoogleFonts.dmSans)`),
  /// so the name and words read in the app's type, not the kit's.
  final SplashTypefaces? fonts;
  final Duration maxWait;
  final bool skippable;
  final VoidCallback? onDone;

  /// The logo's place on the first screen (a [GlobalKey] on the logo in its
  /// app bar, say): splashes that hand the logo over (`any-handoff`) fly it
  /// there as they leave. Without it they fall back (the logo fades).
  final GlobalKey? handoffTo;

  /// The args the splash plays with: its design's own, then the app's.
  SplashArgs args() => argsWithLogo(logo);

  /// [args] with [logo] in place of the given one (a logo file, once read).
  SplashArgs argsWithLogo(SplashLogo? logo) {
    final c = colors;
    return splash.argsWith({
      'brand': brand,
      if (tagline != null) 'tagline': tagline,
      // The design's own muted is for its own background: with the app's
      // colours it comes from them (null: ink over the background, readable).
      if (look == SplashLooks.app && c != null) ...{'bg': c.background, 'ink': c.ink, 'accent': c.accent, 'muted': c.muted},
      // On the splash's background, so a two-tone logo keeps its detail.
      if (logo != null && !logo.needsResolve) 'mark': logo.markKindOn(look == SplashLooks.app && c != null ? c.background : splash.argsWith().bg),
      ...values,
      if (categories != null) 'categories': categories,
      if (images.isNotEmpty) 'images': images,
      if (avatars.isNotEmpty) 'avatars': avatars,
    });
  }

  @override
  State<AppSplash> createState() => _AppSplashState();
}

class _AppSplashState extends State<AppSplash> {
  /// The logo to draw: the given one, or its file once read (null while it
  /// is being read, when [AppSplash.logo] names a file).
  SplashLogo? _logo;
  bool _reading = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    // A file logo is read in didChangeDependencies (it needs the asset bundle);
    // until then the first build shows frame 0.
    _reading = widget.logo?.needsResolve ?? false;
    if (!_reading) _logo = widget.logo;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _read();
  }

  @override
  void didUpdateWidget(AppSplash old) {
    super.didUpdateWidget(old);
    if (old.logo != widget.logo) _read();
  }

  void _read() {
    final given = widget.logo;
    if (given == null || !given.needsResolve) {
      _logo = given;
      _reading = false;
      return;
    }
    _reading = true;
    given.resolve(DefaultAssetBundle.of(context)).then((l) => l, onError: (Object _) => const SplashLogo.mark('monogram')).then((l) {
      if (!mounted || widget.logo != given) return;
      setState(() {
        _logo = l;
        _reading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    SplashFonts.useTypefaces(w.fonts);
    final args = w.argsWithLogo(_logo);
    // Reading the logo file (a few ms): the splash's frame 0 — its
    // background alone — over the first screen, as the splash starts.
    if (_reading) return Stack(fit: StackFit.expand, children: [w.child, ColoredBox(color: args.bg)]);
    return KitSplash(
      def: w.splash,
      args: args,
      ready: w.ready,
      maxWait: w.maxWait,
      skippable: w.skippable,
      onDone: w.onDone,
      // A cold start drops its first frames: hold the intro until they are smooth.
      // (Found on a release launch: a stricter rule — 3 frames under 34 ms —
      // was never met on a 30 fps device, so it held a plain screen 0.8 s.)
      warmUp: const Duration(milliseconds: 500),
      // …and until the app's own images are loaded (an image logo, photos, avatars).
      preload: [if (_logo?.image != null) _logo!.image!, ...w.images, ...w.avatars],
      handoffTo: w.handoffTo,
      child: w.child,
    );
  }
}
