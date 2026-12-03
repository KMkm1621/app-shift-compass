import 'dart:math' as math;
import 'dart:ui' show Color;

import 'presets.g.dart';

/// The colour maths of engine.js, on `#rrggbb` strings and with the same
/// rounding at every step (`toHex` rounds each channel), so every role comes
/// out as the very hex the HTML kit computes.
abstract final class AuHex {
  static List<int> rgb(String? c) {
    final m = RegExp(
      r'^#?([0-9a-f]{6})$',
      caseSensitive: false,
    ).firstMatch((c ?? '').trim());
    if (m == null) return const [0, 0, 0];
    final h = m.group(1)!;
    return [
      for (final i in [0, 2, 4]) int.parse(h.substring(i, i + 2), radix: 16),
    ];
  }

  static String toHex(List<num> a) =>
      '#${a.map((v) => _jsRound(math.max(0, math.min(255, v)).toDouble()).toRadixString(16).padLeft(2, '0')).join()}';

  static int _jsRound(double x) => (x + .5).floor();

  static double lum(String c) {
    final l = rgb(c).map((v) {
      final x = v / 255;
      return x <= .03928
          ? x / 12.92
          : math.pow((x + .055) / 1.055, 2.4).toDouble();
    }).toList();
    return .2126 * l[0] + .7152 * l[1] + .0722 * l[2];
  }

  static double contrast(String p, String q) {
    final x = lum(p), y = lum(q);
    return (math.max(x, y) + .05) / (math.min(x, y) + .05);
  }

  /// a moved towards b by t (engine.js `mix`).
  static String mix(String a, String b, double t) {
    final p = rgb(a), q = rgb(b);
    return toHex([for (var i = 0; i < 3; i++) p[i] + (q[i] - p[i]) * t]);
  }

  static double chroma(String? c) {
    final v = rgb(c);
    return (v.reduce(math.max) - v.reduce(math.min)) / 255;
  }

  /// c moved towards black or white (whichever helps) until it reaches [ratio] on [bg].
  static String ensure(String c, String bg, double ratio) {
    if (contrast(c, bg) >= ratio) return c;
    final to = lum(bg) > .4 ? '#000000' : '#ffffff';
    // the JS loop steps t by .04 in floating point (.04, .08, … 0.9999…)
    for (var t = .04; t <= 1; t += .04) {
      final x = mix(c, to, t);
      if (contrast(x, bg) >= ratio) return x;
    }
    return to;
  }

  /// White or near-black, whichever reads better on [bg].
  static String onColour(String bg) =>
      contrast('#ffffff', bg) >= contrast('#111114', bg)
      ? '#ffffff'
      : '#111114';

  static Color color(String hex) {
    final v = rgb(hex);
    return Color.fromARGB(255, v[0], v[1], v[2]);
  }
}

/// The app an auth screen belongs to (a splash kit preset, or the app's own):
/// its name, logo mark, colours and words.
class AuApp {
  AuApp(Map<String, Object?> m) : _m = Map.of(m);
  final Map<String, Object?> _m;

  /// A sample app by its splash-kit key (`Splash.PRESETS`); `retail` when unknown.
  factory AuApp.preset(String? key) =>
      AuApp(kSplashPresets[key] ?? kSplashPresets['retail']!);

  String? s(String k) => _m[k] as String?;
  void set(String k, Object? v) => _m[k] = v;
  bool has(String k) => _m[k] != null;

  String get brand => s('brand') ?? 'App';
  String get mark => s('mark') ?? 'monogram';
  String? get tagline => s('tagline');
  List<String> get categories =>
      ((_m['categories'] as List?) ?? const []).cast<String>();

  /// The app's own photos (splash kit ids: `lamp` is shop/v2, `food/salad` is splash/v1).
  List<String> get products =>
      ((_m['products'] as List?) ?? const []).cast<String>();
  AuApp copy() => AuApp(_m);
}

/// The kit's colour roles (engine.js `colorsFor`), as hex strings and colours.
class AuColors {
  AuColors._(this.hex);
  final Map<String, String> hex;

  Color _c(String k) => AuHex.color(hex[k]!);
  Color get bg => _c('bg');
  Color get ink => _c('ink');
  Color get primary => _c('primary');
  Color get onPrimary => _c('onPrimary');
  Color get accent => _c('accent');
  Color get muted => _c('muted');
  Color get line => _c('line');
  Color get well => _c('well');
  Color get error => _c('error');
  Color get ok => _c('ok');
  Color get band => _c('band');
  Color get onBand => _c('onBand');
  Color get hl => _c('hl');

  /// The night under a deep stage (`--au-deep`: the band, .62 of the way to #04060d).
  Color get deep => _c('deep');

  /// The design's light (`--au-glow`): the app's accent when it is vivid, else the primary lifted.
  Color get glow => _c('glow');

  /// The button's green and red always carry white words (`--au-ok-fill`, `--au-error-fill`).
  Color get okFill => AuHex.color(AuHex.ensure(hex['ok']!, '#ffffff', 4.6));
  Color get errorFill =>
      AuHex.color(AuHex.ensure(hex['error']!, '#ffffff', 4.6));

  /// The app's colours → the kit's roles. Light page by default; every role
  /// meets its contrast (text 4.5, borders 3) whatever the app passes.
  factory AuColors.of(AuApp app) {
    final bg = app.s('page') ?? '#ffffff';
    final ink = AuHex.ensure(
      app.s('homeInk') ?? app.s('pageInk') ?? '#16161a',
      bg,
      7,
    );
    final cands = [
      app.s('primary'),
      app.s('bg'),
      app.s('accent'),
    ].whereType<String>().where((x) => x.isNotEmpty);
    var primary = cands.firstWhere(
      (x) =>
          AuHex.contrast(x, bg) >= 3 &&
          (AuHex.chroma(x) > .25 || AuHex.lum(x) < .05),
      orElse: () => ink,
    );
    var on = AuHex.onColour(primary);
    if (AuHex.contrast(on, primary) < 4.5) {
      primary = AuHex.ensure(
        primary,
        on == '#ffffff' ? '#ffffff' : '#000000',
        4.5,
      );
      on = AuHex.onColour(primary);
    }
    final accent = AuHex.ensure(primary, AuHex.mix(bg, ink, .1), 4.5);
    final band = app.s('band') ?? app.s('bg') ?? primary;
    String hl() {
      var h = AuHex.chroma(app.s('accent') ?? '') > .35
          ? app.s('accent')!
          : AuHex.mix(primary, '#ffffff', .72);
      for (var i = 0; i < 20 && AuHex.contrast(ink, h) < 4.6; i++) {
        h = AuHex.mix(h, '#ffffff', .12);
      }
      return h;
    }

    return AuColors._({
      'bg': bg,
      'ink': ink,
      'primary': primary,
      'onPrimary': on,
      'accent': accent,
      'muted': AuHex.ensure(
        AuHex.mix(ink, bg, .36),
        AuHex.mix(bg, ink, .08),
        4.6,
      ),
      'line': AuHex.ensure(
        AuHex.mix(ink, bg, .5),
        AuHex.mix(ink, bg, .94),
        3.1,
      ),
      'well': AuHex.mix(ink, bg, .94),
      'error': AuHex.ensure('#c4231b', AuHex.mix('#c4231b', bg, .9), 4.6),
      'ok': AuHex.ensure('#17803d', bg, 4.6),
      'band': band,
      'onBand': AuHex.onColour(band),
      'hl': hl(),
      'deep': AuHex.mix(band, '#04060d', .62),
      'glow': AuHex.chroma(app.s('accent') ?? '') > .3
          ? app.s('accent')!
          : AuHex.mix(primary, '#ffffff', .25),
    });
  }
}
