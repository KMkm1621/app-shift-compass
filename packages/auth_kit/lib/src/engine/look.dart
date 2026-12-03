import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'color.dart';
import 'controller.dart';
import 'css.dart';
import 'fonts.dart';
import 'model.dart';

/// The measured frame and every CSS number a block reads (auth.css, then the
/// family's sheet: clean.css, scenes.css, craft.css), resolved for one design,
/// its colours and the text size. A block never hard-codes a number that a
/// family changes; it reads it here. Phase-2 families add their overrides in
/// the constructor, keyed on [family].
class AuLook {
  AuLook(this.c)
    : family = c.design.family,
      ax = c.ax,
      k = c.colors,
      s = c.opts.text,
      small = c.opts.small {
    final clean = family == 'clean';
    tone = c.design.stageTone ?? '';
    deep = tone == 'deep';
    staged = c.fam.stage;
    deepStage = deep && staged;
    // inside a deep stage's sheet the success colour is the design's light (`--au-ok: var(--au-glow)`)
    ok = deepStage ? k.glow : k.ok;
    glowCore = k.glow;
    glowFall = k.glow;
    gutter = small && !clean ? 20 : 24; // clean.css sets 24 after [data-small]
    // the phone's safe areas: the app's own (AuOptions.safeTop / safeBottom), else the kit's iPhone
    status = c.opts.safeTop ?? (small ? 24 : 54);
    home = c.opts.safeBottom ?? (small ? 16 : 34);
    h = ax.h;
    r = ax.r >= 999 ? 999 : ax.r;
    // ---- type
    ink = clean ? const Color(0xFF0F1115) : k.ink;
    ink2 = clean ? const Color(0xFF5B616E) : k.muted;
    titleSize =
        (clean
            ? 28
            : staged || family == 'keypad'
            ? 32
            : 30) *
        s;
    titleLh = staged || family == 'keypad' ? 1.12 : 1.2;
    titleWeight = clean
        ? 600
        : ax.type == 'serif'
        ? 600
        : 700;
    titleLs = clean
        ? -.024
        : ax.type == 'serif'
        ? -.01
        : -.02;
    titleType = clean ? 'sans' : ax.type;
    subSize = (clean ? 15 : 16) * s;
    subLh = clean ? 1.55 : 1.375;
    // a deep stage's quieter secondary type, still well over 4.5:1 on the night page
    subColor = deepStage
        ? cmix(const Color(0xFFFFFFFF), .74, k.deep)
        : (clean ? const Color(0xFF5B616E) : k.muted);
    features = clean ? AuFonts.clean : null;
    // ---- fields
    formGap = clean ? 16 : 14;
    labelWeight = clean ? 500 : 600;
    labelGap = clean ? 6 : 7;
    labelLs = clean ? -.005 : 0;
    edge = clean ? const Color(0xFF8B919C) : k.line;
    boxBg = clean
        ? const Color(0xFFFFFFFF)
        : (ax.field == 'filled' ? k.well : k.bg);
    fieldR = clean ? 10 : (ax.field == 'pill' || r >= 999 ? h / 2 : r);
    inputPad = clean
        ? 14
        : (ax.field == 'pill'
              ? 22
              : ax.field == 'underline'
              ? 2
              : 16);
    msgSize = (clean ? 13.5 : 14) * s;
    actColor = clean ? const Color(0xFF6B7180) : k.muted;
    // ---- rows and buttons
    linkSize = (clean ? 14 : 15) * s;
    rowTop = clean ? 12 : -4;
    ctaTop = clean ? 24 : 20;
    btnH = clean ? 52 : h;
    btnR = clean
        ? (ax.btn == 'pill' ? 26 : 10)
        : (ax.btn == 'pill' || r >= 999 ? h / 2 : r);
    btnSize = (clean || family == 'keypad' ? 16 : 17) * s;
    btnLs = clean ? -.01 : -.005;
    provH = clean ? 52 : math.max(44, h);
    provR = clean
        ? (ax.btn == 'pill' ? 26 : 10)
        : (ax.btn == 'pill' || r >= 999 ? provH / 2 : r);
    orTop = clean
        ? 24
        : staged
        ? 16
        : 18;
    orBottom = clean
        ? 16
        : staged
        ? 12
        : 14;
    orSize = (clean ? 13 : 14) * s;
    hair = clean ? const Color(0xFFE7E9ED) : cmix(k.line, .55, k.bg);
    switchTop = clean ? 24 : 16;
    switchSize = (clean ? 14 : 15) * s;
    codeH = clean ? 60 : h + 8;
    codeR = clean ? 10 : math.min(r, 14);
    screenBottom = clean ? 34 : 12;
    c.fam.layout?.look(this);
  }

  // ---- knobs a layout sets in its `look` hook (AuLayout.look); the defaults are auth.css's
  /// `.au-head` margin-bottom.
  double headBottom = 24;

  /// The headline's fixed optical size (`font-variation-settings: 'opsz' 144`; null: the size).
  double? titleOpsz;

  /// "or" between the form and the providers in capitals, letter-spaced (editorial: .12em).
  double orLs = 0;

  /// The alert's words (`.au-alert-in` font-size; editorial 16 px).
  double? alertSize;

  /// The shared ending's top margin (`.au-fin` 20 px; in a sheet 14 px).
  double? finTop;

  /// `.au-f-label`: size (before the text scale), letter-spacing, capitals, colour.
  double labelSize = 14;
  bool labelUpper = false;
  Color? labelColor;

  /// A field's input words for its kind (null: the engine's 16 px text).
  TextStyle? Function(String kind)? inputFor;

  /// steps: the neo-brutalist field (2 px ink edge, a hard 4 px shadow, the highlight on focus).
  bool nbField = false;

  /// The main button: no lit shadows (steps, editorial, gate), an edge, a hard offset shadow,
  /// the label at the start with words after it (editorial's "  →").
  bool btnFlat = false;
  double btnBorder = 0;
  Color? btnBorderColor;
  Offset? btnHard;
  bool btnStart = false;
  String btnSuffix = '';

  final AuthController c;
  final String family;
  final AuAxes ax;
  final AuColors k;

  /// The text size setting (`--au-scale`).
  final double s;
  final bool small;

  late double gutter, status, home, h, r;

  /// `stageTone`: '' · `light` · `deep` · `flood`.
  late String tone;
  late bool deep, staged;

  /// A deep stage (`.au[data-staged][data-tone="deep"]`): the night page, glass fields, lit button.
  late bool deepStage;

  /// The success colour inside the screen (`--au-ok`; a deep stage's is its light).
  late Color ok;

  /// A deep stage's light at its core and as it falls off (`--au-glow-core`, `--au-glow-fall`).
  late Color glowCore, glowFall;

  /// The sub line's colour (`.au-sub`).
  late Color subColor;
  static const double top = 44;

  late Color ink, ink2, edge, boxBg, actColor, hair;
  late double titleSize, titleLh, titleWeight, titleLs, subSize, subLh;
  late String titleType;
  late List<FontFeature>? features;
  late double formGap,
      labelWeight,
      labelGap,
      labelLs,
      fieldR,
      inputPad,
      msgSize;
  late double linkSize,
      rowTop,
      ctaTop,
      btnH,
      btnR,
      btnSize,
      btnLs,
      provH,
      provR,
      orTop,
      orBottom,
      orSize,
      switchTop,
      switchSize,
      codeH,
      codeR,
      screenBottom;

  bool get clean => family == 'clean';

  /// `data-align`: the design's, else the family's (`start` · `center`).
  String get align => ax.align ?? c.fam.align;
  bool get center => align == 'center';

  /// The cool 1–2 px shadow of clean controls (`--c-sh`).
  static final BoxShadow cleanShadow = cssShadow(
    0,
    1,
    2,
    const Color(0x0F101828),
  );

  TextStyle text(
    double size, {
    double weight = 400,
    Color? color,
    double? height,
    double ls = 0,
    List<FontFeature>? features,
  }) => AuFonts.text(
    size: size,
    weight: weight,
    color: color ?? ink,
    height: height,
    ls: ls,
    features: features ?? this.features,
  );

  TextStyle get title {
    final t = AuFonts.display(
      titleType,
      size: titleSize,
      weight: titleWeight,
      color: ink,
      height: titleLh,
      ls: titleLs,
      features: features,
    );
    if (titleOpsz == null || t.fontVariations == null) return t;
    return t.copyWith(
      fontVariations: [
        for (final v in t.fontVariations!)
          v.axis == 'opsz' ? FontVariation('opsz', titleOpsz!) : v,
      ],
    );
  }

  TextStyle get sub => text(subSize, color: subColor, height: subLh);
  TextStyle get link =>
      text(linkSize, weight: 600, color: k.accent, height: 1.375);

  /// The page's main column width.
  double colWidth(double w) => w - 2 * gutter;
}
