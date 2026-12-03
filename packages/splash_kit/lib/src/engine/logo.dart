import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'svg.dart';

/// The app's logo for a splash. Every splash draws "the mark" through the
/// same place ([Mark] / `c.mark`), so whatever is given here is what every
/// splash shows:
///
/// * [SplashLogo.mark] — one of the kit's drawn marks (`bag`, `leaf`, `pin`,
///   …) or `monogram` (a rounded square with the brand's initial), for an app
///   with no logo yet;
/// * [SplashLogo.svg] — the app's own SVG. Its paths are drawn on by the
///   splashes that trace the mark, and its fills appear with the drawing, so
///   frame 0 is still the background alone;
/// * [SplashLogo.path] — the app's logo as SVG path data (the `d` string a
///   FlutterGo app keeps for `AppBrandMark.fromSvgPath`): filled, its
///   outline drawn on and the fill following the drawing;
/// * [SplashLogo.image] — a PNG / JPG / icon image. Splashes that trace the
///   mark's lines cannot trace an image: it is revealed with a fade instead,
///   and the library marks those splashes "vector logo" so an agent prefers
///   an SVG for them.
@immutable
class SplashLogo {
  const SplashLogo.mark(this.kind)
      : svg = null,
        image = null,
        path = null,
        pathColor = null,
        assetPath = null,
        assetPackage = null,
        keepColors = false;

  /// [source] is the SVG file's text. [keepColors]: draw it in its own
  /// colours (default: in the splash's colours, like the kit's marks).
  const SplashLogo.svg(String source, {this.keepColors = false})
      : svg = source,
        kind = null,
        image = null,
        path = null,
        pathColor = null,
        assetPath = null,
        assetPackage = null;

  /// [d] is SVG path data (`M… L… Z`, any units): its bounds are fitted into
  /// the mark box as an SVG's viewBox is. [color] keeps it in that colour
  /// (default: the splash's colours, like the kit's marks).
  const SplashLogo.path(String d, {Color? color})
      : path = d,
        pathColor = color,
        keepColors = color != null,
        svg = null,
        kind = null,
        image = null,
        assetPath = null,
        assetPackage = null;

  /// A PNG / JPG / icon image. An `AssetImage` of an `.svg` file is read as
  /// an SVG (an image decoder cannot draw SVG: the logo was blank,
  /// Crumb & Co 2026-11-10).
  const SplashLogo.image(ImageProvider provider)
      : image = provider,
        kind = null,
        svg = null,
        path = null,
        pathColor = null,
        assetPath = null,
        assetPackage = null,
        keepColors = false;

  /// The app's logo file in its assets, by path (`assets/…/logo.svg` or
  /// `.png`): an SVG is drawn as [SplashLogo.svg] (its lines can draw on),
  /// anything else as [SplashLogo.image]. [AppSplash] reads the file first.
  const SplashLogo.asset(String path, {String? package, this.keepColors = false})
      : assetPath = path,
        assetPackage = package,
        kind = null,
        svg = null,
        image = null,
        path = null,
        pathColor = null;

  final String? kind;

  /// [SplashLogo.asset]'s file (read by [resolve]).
  final String? assetPath;
  final String? assetPackage;

  /// The SVG file this logo names, if it must be read before it can be drawn:
  /// a [SplashLogo.asset] `.svg`, or a [SplashLogo.image] of an `.svg` asset.
  ({String path, String? package})? get svgFile {
    final p = assetPath;
    if (p != null) return p.toLowerCase().endsWith('.svg') ? (path: p, package: assetPackage) : null;
    final img = image;
    if (img is AssetImage && img.assetName.toLowerCase().endsWith('.svg')) return (path: img.assetName, package: img.package);
    return null;
  }

  /// Whether [resolve] has to run before the logo can be drawn.
  bool get needsResolve => assetPath != null || svgFile != null;

  /// The drawable logo: an SVG file's text read from [bundle], an asset
  /// image as [SplashLogo.image]; any other logo as it is.
  Future<SplashLogo> resolve(AssetBundle bundle) async {
    final file = svgFile;
    if (file != null) {
      final key = file.package == null ? file.path : 'packages/${file.package}/${file.path}';
      return SplashLogo.svg(await bundle.loadString(key), keepColors: keepColors);
    }
    final p = assetPath;
    if (p != null) return SplashLogo.image(AssetImage(p, package: assetPackage));
    return this;
  }
  final String? svg;

  /// SVG path data ([SplashLogo.path]) and its own colour, if kept.
  final String? path;
  final Color? pathColor;
  final ImageProvider? image;
  final bool keepColors;

  /// The `mark` arg every splash reads: the mark's own name, or the name of
  /// this logo in the [SplashLogos] registry.
  String get markKind => kind ?? SplashLogos.register(this);

  /// [markKind] for a logo shown on [surface] (the splash background): a
  /// two-tone logo drawn in the splash's colours keeps its detail — its main
  /// colour becomes the ink and its other colours are cut out in [surface].
  String markKindOn(Color surface) => kind ?? SplashLogos.register(this, knockout: surface);
}

/// A registered app logo: what [Mark] draws for its kind.
class RegisteredLogo {
  RegisteredLogo._(this.logo, this.elements, this.knockout);
  final SplashLogo logo;

  /// The colour a two-tone logo's detail is cut out in (null: one colour).
  final Color? knockout;

  /// The SVG's shapes, fitted into the marks' 64 × 64 box (empty for an image).
  final List<LogoElement> elements;
  bool get isImage => logo.image != null;
}

/// One shape of an app's SVG logo, in the 64 × 64 mark box.
class LogoElement {
  const LogoElement(this.path, {this.fill, this.stroke, this.width = 0});
  final Path path;
  final Color? fill, stroke;
  final double width;
}

/// App logos by their `mark` kind (`logo:1`, `logo:2`, …). A splash only
/// carries strings in its args; the logo itself lives here.
abstract final class SplashLogos {
  static final Map<String, RegisteredLogo> _byKind = {};
  static final Map<(SplashLogo, Color?), String> _kinds = {};

  static String register(SplashLogo logo, {Color? knockout}) {
    final known = _kinds[(logo, knockout)];
    if (known != null) return known;
    final kind = 'logo:${_byKind.length + 1}';
    final elements = logo.svg != null
        ? parseSvgLogo(logo.svg!)
        : logo.path != null
            ? parsePathLogo(logo.path!, color: logo.pathColor)
            : const <LogoElement>[];
    _byKind[kind] = RegisteredLogo._(logo, elements, knockout);
    _kinds[(logo, knockout)] = kind;
    return kind;
  }

  static RegisteredLogo? of(String kind) => _byKind[kind];
  static bool isLogo(String kind) => _byKind.containsKey(kind);
}

/// Reads an SVG's `path`, `circle`, `ellipse`, `rect`, `line`, `polyline`
/// and `polygon` elements (with their `fill`, `stroke`, `stroke-width`, also
/// from `style`) and fits them, as its viewBox, into the 52 × 52 middle of
/// the 64 × 64 mark box (where the kit's own marks sit). Not supported:
/// `transform`, `<use>`, gradients, text — flatten those before passing.
List<LogoElement> parseSvgLogo(String source) {
  final svgTag = RegExp(r'<svg\b[^>]*>', caseSensitive: false).firstMatch(source)?.group(0) ?? '';
  final vbm = RegExp(r'viewBox\s*=\s*"([^"]+)"', caseSensitive: false).firstMatch(svgTag);
  Rect vb;
  if (vbm != null) {
    final n = vbm.group(1)!.trim().split(RegExp(r'[\s,]+')).map(double.parse).toList();
    vb = Rect.fromLTWH(n[0], n[1], n[2], n[3]);
  } else {
    double attr(String n) => double.tryParse(RegExp('$n\\s*=\\s*"([0-9.]+)').firstMatch(svgTag)?.group(1) ?? '') ?? 64;
    vb = Rect.fromLTWH(0, 0, attr('width'), attr('height'));
  }
  final k = 52 / math.max(vb.width, vb.height);
  final m = Matrix4.identity()
    ..translateByDouble(32, 32, 0, 1)
    ..scaleByDouble(k, k, 1, 1)
    ..translateByDouble(-vb.center.dx, -vb.center.dy, 0, 1);

  final out = <LogoElement>[];
  for (final e in RegExp(r'<(path|circle|ellipse|rect|line|polyline|polygon)\b([^>]*?)/?>', caseSensitive: false).allMatches(source)) {
    final tag = e.group(1)!.toLowerCase();
    final attrs = <String, String>{};
    for (final a in RegExp(r'([a-zA-Z:-]+)\s*=\s*"([^"]*)"').allMatches(e.group(2)!)) {
      attrs[a.group(1)!] = a.group(2)!;
    }
    for (final decl in (attrs['style'] ?? '').split(';')) {
      final kv = decl.split(':');
      if (kv.length == 2) attrs[kv[0].trim()] = kv[1].trim();
    }
    double n(String key, [double d = 0]) => double.tryParse(attrs[key] ?? '') ?? d;
    Path? p;
    switch (tag) {
      case 'path':
        final d = attrs['d'];
        if (d != null && d.trim().isNotEmpty) p = parseSvgPath(d);
      case 'circle':
        p = Path()..addOval(Rect.fromCircle(center: Offset(n('cx'), n('cy')), radius: n('r')));
      case 'ellipse':
        p = Path()..addOval(Rect.fromCenter(center: Offset(n('cx'), n('cy')), width: n('rx') * 2, height: n('ry') * 2));
      case 'rect':
        final r = Rect.fromLTWH(n('x'), n('y'), n('width'), n('height'));
        final rx = n('rx', n('ry'));
        p = Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(rx)));
      case 'line':
        p = Path()
          ..moveTo(n('x1'), n('y1'))
          ..lineTo(n('x2'), n('y2'));
      case 'polyline':
      case 'polygon':
        final v = (attrs['points'] ?? '').trim().split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).map(double.parse).toList();
        if (v.length >= 4) {
          p = Path()..moveTo(v[0], v[1]);
          for (var i = 2; i + 1 < v.length; i += 2) {
            p.lineTo(v[i], v[i + 1]);
          }
          if (tag == 'polygon') p.close();
        }
    }
    if (p == null) continue;
    // SVG defaults: fill black, no stroke.
    final fill = _paint(attrs['fill'] ?? (tag == 'line' || tag == 'polyline' ? 'none' : '#000'));
    final stroke = _paint(attrs['stroke'] ?? 'none');
    out.add(LogoElement(p.transform(m.storage), fill: fill, stroke: stroke, width: stroke == null ? 0 : n('stroke-width', 1) * k));
  }
  return out;
}

/// SVG path data as one filled logo shape: the path's own bounds fitted
/// into the 52 × 52 middle of the 64 × 64 mark box, centred (as
/// [parseSvgLogo] fits a viewBox). Filled in [color] (black = replaced by
/// the splash's colour unless the logo keeps its colours); [Mark] draws its
/// outline on and the fill follows.
List<LogoElement> parsePathLogo(String d, {Color? color}) {
  final p = parseSvgPath(d);
  final b = p.getBounds();
  final side = math.max(b.width, b.height);
  if (side <= 0 || !side.isFinite) return const [];
  final k = 52 / side;
  final m = Matrix4.identity()
    ..translateByDouble(32, 32, 0, 1)
    ..scaleByDouble(k, k, 1, 1)
    ..translateByDouble(-b.center.dx, -b.center.dy, 0, 1);
  return [LogoElement(p.transform(m.storage), fill: color ?? const Color(0xFF000000))];
}

/// An SVG paint value as a colour (null for `none`). `currentColor` is
/// black here; in the splash's colours it is replaced anyway.
Color? _paint(String v) {
  final s = v.trim().toLowerCase();
  if (s.isEmpty || s == 'none' || s == 'transparent') return null;
  if (s == 'currentcolor' || s == 'black') return const Color(0xFF000000);
  if (s == 'white') return const Color(0xFFFFFFFF);
  final hex = RegExp(r'^#([0-9a-f]{3}|[0-9a-f]{6})$').firstMatch(s)?.group(1);
  if (hex != null) {
    final h = hex.length == 3 ? hex.split('').map((c) => '$c$c').join() : hex;
    return Color(0xFF000000 | int.parse(h, radix: 16));
  }
  final rgb = RegExp(r'^rgba?\(([^)]+)\)$').firstMatch(s)?.group(1);
  if (rgb != null) {
    final c = rgb.split(',').map((x) => double.tryParse(x.trim().replaceAll('%', '')) ?? 0).toList();
    return Color.fromRGBO(c[0].round(), c[1].round(), c[2].round(), c.length > 3 ? c[3] : 1);
  }
  return const Color(0xFF000000);
}

/// The [SvgShape]s [Mark] draws for a registered SVG logo, in [c] (or the
/// logo's own colours when it keeps them). A filled shape gets a thin
/// outline that is drawn on, and its fill follows the drawing.
List<SvgShape> logoShapes(RegisteredLogo logo, Color c) {
  final keep = logo.logo.keepColors;
  // In the splash's colours, the logo's main colour (its largest shape's) is
  // the ink; any other colour is detail on it (white chevrons on a red bag)
  // and is cut out in the colour the logo sits on, so it stays visible.
  Color? own(LogoElement e) => e.fill ?? e.stroke;
  LogoElement? main;
  var area = -1.0;
  for (final e in logo.elements) {
    final b = e.path.getBounds(), a = b.width * b.height;
    if (own(e) != null && a > area) {
      area = a;
      main = e;
    }
  }
  final mainColor = main == null ? null : own(main);
  Color ink(LogoElement e) => logo.knockout != null && mainColor != null && own(e) != null && own(e)!.toARGB32() != mainColor.toARGB32() ? logo.knockout! : c;
  return [
    for (final e in logo.elements)
      SvgShape.fromPath(
        e.path,
        fill: e.fill == null ? null : (keep ? e.fill : ink(e)),
        stroke: e.stroke != null ? (keep ? e.stroke : ink(e)) : (e.fill != null ? (keep ? e.fill : ink(e)) : null),
        width: e.stroke != null ? e.width : (e.fill != null ? 1.2 : 0),
        fillFollowsDraw: true,
        asPath: true,
      ),
  ];
}
