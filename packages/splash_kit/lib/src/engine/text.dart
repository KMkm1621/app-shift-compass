import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

/// Which of the kit's faces.
enum SplashFace { display, sans, grotesk }

/// A typeface as a style builder — a Google Fonts function fits as it is
/// (`GoogleFonts.dmSans`), or `(textStyle) => textStyle!.copyWith(fontFamily: 'MyFont')`
/// for a font the app bundles.
typedef SplashTypeface = TextStyle Function({TextStyle? textStyle});

/// The app's own typefaces for its splash: [display] for the name and big
/// words, [sans] for the tagline and small text, [grotesk] for numbers and
/// codes. Any left out uses another given one (display ↔ sans, grotesk ←
/// sans), so one typeface is enough.
@immutable
class SplashTypefaces {
  const SplashTypefaces({this.display, this.sans, this.grotesk});
  final SplashTypeface? display, sans, grotesk;
}

/// The kit's three faces (the HTML kit's `--sp-display`, `--sp-sans`,
/// `--sp-grotesk`). An app passes its own via [SplashFonts.use]; tests turn
/// off Google Fonts with `SplashFonts.google = false`.
abstract final class SplashFonts {
  /// Load Fraunces / Inter / Space Grotesk from Google Fonts (default).
  static bool google = true;

  /// The app's own families (null = the kit's defaults).
  static String? displayFamily, sansFamily, groteskFamily;

  static void use({String? display, String? sans, String? grotesk}) {
    displayFamily = display;
    sansFamily = sans;
    groteskFamily = grotesk;
  }

  /// The app's own typefaces (null: the kit's). [AppSplash] sets them.
  static SplashTypeface? displayFace, sansFace, groteskFace;

  static void useTypefaces(SplashTypefaces? t) {
    displayFace = t?.display ?? t?.sans;
    sansFace = t?.sans ?? t?.display;
    groteskFace = t?.grotesk ?? t?.sans ?? t?.display;
  }

  static TextStyle _base(double size, FontWeight weight, Color? color, double? height, double ls, [bool italic = false]) => TextStyle(
        fontSize: size,
        fontWeight: weight,
        fontStyle: italic ? FontStyle.italic : null,
        color: color,
        height: height,
        letterSpacing: ls * size,
        leadingDistribution: TextLeadingDistribution.even,
      );

  /// Fraunces (display serif). [ls] is CSS letter-spacing in em; [italic]
  /// is `font-style: italic` (Fraunces Italic). For a stroked / painted fill
  /// leave [color] null and `copyWith(foreground: …)`.
  static TextStyle display({double size = 36, FontWeight weight = FontWeight.w600, Color? color, double? height, double ls = 0, bool italic = false}) {
    final s = _base(size, weight, color, height, ls, italic);
    if (displayFace != null) return displayFace!(textStyle: s);
    if (displayFamily != null) return s.copyWith(fontFamily: displayFamily);
    return google ? GoogleFonts.fraunces(textStyle: s) : s.copyWith(fontFamily: 'Fraunces', fontFamilyFallback: const ['Georgia']);
  }

  /// Inter.
  static TextStyle sans({double size = 15, FontWeight weight = FontWeight.w400, Color? color, double? height, double ls = 0}) {
    final s = _base(size, weight, color, height, ls);
    if (sansFace != null) return sansFace!(textStyle: s);
    if (sansFamily != null) return s.copyWith(fontFamily: sansFamily);
    return google ? GoogleFonts.inter(textStyle: s) : s.copyWith(fontFamily: 'Inter');
  }

  /// Space Grotesk.
  static TextStyle grotesk({double size = 15, FontWeight weight = FontWeight.w600, Color? color, double? height, double ls = 0}) {
    final s = _base(size, weight, color, height, ls);
    if (groteskFace != null) return groteskFace!(textStyle: s);
    if (groteskFamily != null) return s.copyWith(fontFamily: groteskFamily);
    return google ? GoogleFonts.spaceGrotesk(textStyle: s) : s.copyWith(fontFamily: 'Space Grotesk');
  }

  /// `.sp-word`: display 600 36 / 1, −0.02em.
  static TextStyle word(Color ink, {double size = 36, FontWeight weight = FontWeight.w600, double ls = -.02}) => display(size: size, weight: weight, color: ink, height: 1, ls: ls);

  /// `.sp-word.sans`: Inter 700 36 / 1, −0.03em.
  static TextStyle wordSans(Color ink, {double size = 36, FontWeight weight = FontWeight.w700, double ls = -.03}) => sans(size: size, weight: weight, color: ink, height: 1, ls: ls);

  /// `.sp-word.grotesk`: Space Grotesk 700 36 / 1, −0.02em.
  static TextStyle wordGrotesk(Color ink, {double size = 36, FontWeight weight = FontWeight.w700, double ls = -.02}) => grotesk(size: size, weight: weight, color: ink, height: 1, ls: ls);

  /// CSS `line-height: normal` (what a `font:` shorthand resets it to) as
  /// Chrome lays it out: the face's hhea ascent and descent, each rounded to
  /// whole px — as a [TextStyle.height]. Space Grotesk .984 / .292 em, Inter
  /// .96875 / .2421875 em, Fraunces .978 / .255 em.
  static double normalHeight(SplashFace face, double size) {
    final (a, d) = switch (face) {
      SplashFace.grotesk => (.984, .292),
      SplashFace.sans => (.96875, .2421875),
      SplashFace.display => (.978, .255),
    };
    return ((a * size).round() + (d * size).round()) / size;
  }

  /// The width of one line of text, for an intro (an `offsetWidth` the HTML
  /// measures). An intro may run before any build (timing checks), so this
  /// never asks Google Fonts for a style (that starts a load): it names the
  /// family the way a built style does — the app's own, Google Fonts'
  /// "Family_weight" (already loaded by the app), or the plain family (tests).
  /// [italic] measures the italic (Fraunces Italic for the display face).
  static double measure(String text, {SplashFace face = SplashFace.display, required double size, FontWeight weight = FontWeight.w600, double ls = 0, bool italic = false}) {
    // google_fonts names a loaded face "Family_<variant>": 400 → regular /
    // italic, 600 → 600 / 600italic.
    final w = weight == FontWeight.w400 ? (italic ? 'italic' : 'regular') : '${weight.value}${italic ? 'italic' : ''}';
    final family = switch (face) {
      SplashFace.display => displayFamily ?? (google ? 'Fraunces_$w' : 'Fraunces'),
      SplashFace.sans => sansFamily ?? (google ? 'Inter_$w' : 'Inter'),
      SplashFace.grotesk => groteskFamily ?? (google ? 'SpaceGrotesk_$w' : 'Space Grotesk'),
    };
    final plain = TextStyle(fontSize: size, fontWeight: weight, fontStyle: italic ? FontStyle.italic : null, letterSpacing: ls * size, height: 1);
    // The app's own typeface (it is already loaded where the app uses it).
    final own = switch (face) { SplashFace.display => displayFace, SplashFace.sans => sansFace, SplashFace.grotesk => groteskFace };
    final style = own != null ? own(textStyle: plain) : plain.copyWith(fontFamily: family);
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, maxLines: 1)..layout();
    final width = tp.width;
    tp.dispose();
    return width;
  }

  /// `.sp-tag`: Inter 400 15 / 1.3, muted.
  static TextStyle tag(Color muted, {double size = 15, FontWeight weight = FontWeight.w400, double ls = 0}) => sans(size: size, weight: weight, color: muted, height: 1.3, ls: ls);
}

/// One line that never wraps (CSS `white-space: nowrap`), centred.
class Line extends StatelessWidget {
  const Line(this.text, this.style, {super.key, this.align = TextAlign.center, this.upper = false});
  final String text;
  final TextStyle style;
  final TextAlign align;

  /// CSS `text-transform: uppercase`.
  final bool upper;

  @override
  Widget build(BuildContext context) {
    final name = SplashName.maybeOf(context);
    if (name != null && name.fits(text)) return LayoutBuilder(builder: (context, box) => _line(name.fit(text, style, box, upper: upper)));
    return _line(style);
  }

  Widget _line(TextStyle style) {
    final t = Text(upper ? text.toUpperCase() : text, style: style, textAlign: align, maxLines: 1, softWrap: false, overflow: TextOverflow.visible);
    // Both lay out the same width (n × letter-spacing), but CSS puts all the
    // spacing after each glyph while Flutter puts half before and half after,
    // so Flutter's glyphs sit ls / 2 to the right. Shift them back (paint
    // only; the layout is unchanged).
    final ls = style.letterSpacing ?? 0;
    return ls == 0 ? t : Transform.translate(offset: Offset(-ls / 2, 0), child: t);
  }
}

/// The app's name and the design's own sample name, for the stage below.
///
/// Every design is laid out around its sample name ("VELOX", "Tarmac"). An
/// app's name can be much longer ("Northwind Bank"), so a [Line] that shows
/// the app's name never grows wider than the room it has: the width it is
/// given, at most the screen less 16px a side (358 of 390). A name in a row
/// is given no width, so there it keeps to the width the sample name took,
/// which the design is known to fit. A name that fits is left alone; a longer
/// one is set smaller (font size and letter spacing scale together).
class SplashName extends InheritedWidget {
  const SplashName({super.key, required this.app, required this.design, this.appTagline = '', this.designTagline = '', required super.child});
  final String app, design;

  /// The app's tagline and the design's sample one: a tagline line follows
  /// the same rule.
  final String appTagline, designTagline;

  /// The widest a name line may be on the 390-wide stage (16px margins).
  static const double maxWidth = 358;

  static SplashName? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<SplashName>();

  /// The sample [text] stands in for, when [text] is the app's name or
  /// tagline in a design made for other ones (else null).
  String? sampleFor(String text) {
    final t = text.toLowerCase();
    if (app != design && app.isNotEmpty && t == app.toLowerCase()) return design;
    if (appTagline != designTagline && appTagline.isNotEmpty && t == appTagline.toLowerCase()) return designTagline;
    return null;
  }

  /// Whether [text] is the app's name (or tagline), set in a design made for another one.
  bool fits(String text) => sampleFor(text) != null;

  /// [style], made smaller when the app's name would not fit in [box].
  TextStyle fit(String text, TextStyle style, BoxConstraints box, {bool upper = false}) {
    double width(String s) {
      final p = TextPainter(text: TextSpan(text: upper ? s.toUpperCase() : s, style: style), textDirection: TextDirection.ltr, maxLines: 1)..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    final own = width(text);
    final sample = width(sampleFor(text) ?? text);
    final room = box.hasBoundedWidth ? math.max(sample, math.min(box.maxWidth, maxWidth)) : sample;
    if (own <= room) return style;
    final k = room / own;
    return style.copyWith(fontSize: (style.fontSize ?? 14) * k, letterSpacing: style.letterSpacing == null ? null : style.letterSpacing! * k);
  }

  @override
  bool updateShouldNotify(SplashName old) => app != old.app || design != old.design || appTagline != old.appTagline || designTagline != old.designTagline;
}

/// One line of text exactly `fontSize × height` tall, as CSS lays out a line
/// box. Flutter rounds a line to whole px (20.3 → 20), so a column of text
/// lines drifts up a pixel or two against the HTML; this keeps the fraction.
/// Takes the full width it is given; [alignment] places the text in it.
class CssLine extends StatelessWidget {
  const CssLine(this.text, this.style, {super.key, this.alignment = Alignment.centerLeft});
  final String text;
  final TextStyle style;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: (style.fontSize ?? 14) * (style.height ?? 1.2),
        child: OverflowBox(
          minHeight: 0,
          maxHeight: double.infinity,
          alignment: alignment,
          child: Text(text, style: style, maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
        ),
      );
}
