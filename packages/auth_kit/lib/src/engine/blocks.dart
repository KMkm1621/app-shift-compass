import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'box.dart';
import 'controller.dart';
import 'fam_vecparts.dart' show AuNbBox;
import 'css.dart';
import 'fonts.dart';
import 'icons.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'words.dart';

/// Rich words: `**bold**` spans (engine.js `<b>` in a sub line).
List<InlineSpan> auRich(String text, TextStyle base, TextStyle bold) {
  final out = <InlineSpan>[];
  final parts = text.split('**');
  for (var i = 0; i < parts.length; i++) {
    if (parts[i].isEmpty) continue;
    out.add(TextSpan(text: parts[i], style: i.isOdd ? bold : base));
  }
  return out;
}

/// The headline and its sub line (engine.js `head`, `.au-head`). The title's
/// words are balanced as Chrome breaks them (`text-wrap: balance`, each word
/// its own inline-block); the sub wraps `pretty`. [rise]: the stage
/// families' entrance, each word rising in turn (40 % of its line, 340 ms).
class AuHead extends StatelessWidget {
  const AuHead({
    super.key,
    required this.look,
    required this.title,
    this.sub = '',
    this.rise = false,
    this.center = false,
  });
  final AuLook look;
  final String title, sub;
  final bool rise, center;

  @override
  Widget build(BuildContext context) {
    final dir = Directionality.of(context);
    final l = look;
    // on the brand band: the band's ink, the sub at .9, no margin under the head
    final band = AuOnBand.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: band ? 0 : l.headBottom),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final st = band ? l.title.copyWith(color: l.k.onBand) : l.title;
          final words = AuText.headline(title, st, w, dir, center: center);
          final lh = st.fontSize! * st.height!;
          final lines = words.isEmpty
              ? 1
              : words.map((x) => x.line).reduce(math.max) + 1;
          final e = rise ? AuEntrance.of(context) : null;
          Widget word(int i, AuWordBox b) {
            final t = Text(
              b.text,
              style: st,
              maxLines: 1,
              softWrap: false,
              textDirection: dir,
            );
            if (e == null || e.reduced) return t;
            return ValueListenableBuilder<double>(
              valueListenable: e.t,
              child: t,
              builder: (context, ms, child) {
                final p = kAuWordEase.transform(
                  auClamp((ms - 30 - math.min(i, 3) * 35) / 340, 0, 1),
                );
                return Opacity(
                  opacity: p,
                  child: Transform.translate(
                    offset: Offset(0, (1 - p) * .4 * lh),
                    child: child,
                  ),
                );
              },
            );
          }

          final subW = l.clean ? math.min(w, 34 * _ch(l.text(l.subSize))) : w;
          final subStyle = band
              ? l.sub.copyWith(color: l.k.onBand.withValues(alpha: .9))
              : l.sub;
          Widget? subW0;
          if (sub.isNotEmpty) {
            final plain = !sub.contains('**');
            final txt = plain
                ? (AuText.prettyText(sub, subStyle, subW, dir) ?? sub)
                : null;
            Widget s = plain
                ? CssText(
                    txt!,
                    subStyle,
                    align: center ? TextAlign.center : TextAlign.start,
                  )
                : CssText.rich(
                    TextSpan(
                      children: auRich(
                        sub,
                        subStyle,
                        subStyle.copyWith(
                          color: band ? subStyle.color : l.ink,
                          fontVariations: [
                            FontVariation('wght', l.clean ? 500 : 600),
                          ],
                        ),
                      ),
                    ),
                    subStyle,
                    align: center ? TextAlign.center : TextAlign.start,
                  );
            s = SizedBox(width: subW, child: s);
            if (e != null && !e.reduced) {
              s = ValueListenableBuilder<double>(
                valueListenable: e.t,
                child: s,
                builder: (context, ms, child) {
                  final p = kAuEase.transform(auClamp((ms - 110) / 340, 0, 1));
                  return Opacity(
                    opacity: p,
                    child: Transform.translate(
                      offset: Offset(0, (1 - p) * 8),
                      child: child,
                    ),
                  );
                },
              );
            }
            subW0 = Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: center
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                child: s,
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                header: true,
                label: title,
                child: ExcludeSemantics(
                  child: SizedBox(
                    height: lines * lh,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final (i, b) in words.indexed)
                          Positioned(
                            left: b.x,
                            top: b.line * lh,
                            child: word(i, b),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              ?subW0,
            ],
          );
        },
      ),
    );
  }

  static double _ch(TextStyle s) {
    final tp = TextPainter(
      text: TextSpan(text: '0', style: s),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = tp.computeLineMetrics().first.width;
    tp.dispose();
    return w;
  }
}

/// A link (`.au-link`): 44 px tall, the accent, 600.
class AuLink extends StatelessWidget {
  const AuLink(
    this.label, {
    super.key,
    required this.look,
    required this.onTap,
    this.size,
    this.pad = 4,
  });
  final String label;
  final AuLook look;
  final VoidCallback onTap;
  final double? size, pad;
  @override
  Widget build(BuildContext context) {
    final st = look.text(
      size ?? look.linkSize,
      weight: 600,
      color: look.k.accent,
      height: 1.375,
    );
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: pad ?? 4),
            child: Align(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(label, style: st),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Forgot password?" under the password (`.au-row`).
class AuForgotRow extends StatelessWidget {
  const AuForgotRow({super.key, required this.look, required this.onTap});
  final AuLook look;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // the link's 4 px padding hangs over the column's end (margin 0 −4px)
    final link = Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Transform.translate(
        offset: Offset(rtl ? -4 : 4, 0),
        child: AuLink('Forgot password?', look: look, onTap: onTap),
      ),
    );
    final t = look.rowTop;
    if (t >= 0) {
      return Padding(
        padding: EdgeInsets.only(top: t),
        child: link,
      );
    }
    // a negative top margin: the row's 44 px start t px higher and take 44 + t
    return SizedBox(
      height: 44 + t,
      child: OverflowBox(
        alignment: Alignment.bottomCenter,
        minHeight: 44,
        maxHeight: 44,
        child: link,
      ),
    );
  }
}

/// The row under a form that switches screens ("New to X? Create account").
class AuSwitchRow extends StatelessWidget {
  const AuSwitchRow({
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
  Widget build(BuildContext context) {
    final l = look;
    return Padding(
      padding: EdgeInsets.only(top: l.switchTop),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          if (q.isNotEmpty)
            CssText(q, l.text(l.switchSize, color: l.ink2, height: 1.375)),
          AuLink(a, look: l, size: l.switchSize, pad: 4, onTap: onTap),
        ],
      ),
    );
  }
}

/// The form's error banner (`.au-alert`): grows in (grid rows 0fr → 1fr, 220 ms) with the answer's words and action.
class AuAlert extends StatelessWidget {
  const AuAlert({
    super.key,
    required this.c,
    required this.look,
    required this.kind,
  });
  final AuthController c;
  final AuLook look;
  final String? kind;

  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final on = kind != null;
    final w = AuWords.alert[kind ?? 'wrong']!;
    final offline = kind == 'offline';
    final action = c.alertActionShown(kind ?? 'wrong');
    final clean = l.clean;
    final bg = clean
        ? (offline
              ? const Color(0xFFF7F8FA)
              : cmix(k.error, .05, const Color(0xFFFFFFFF)))
        : (offline ? cmix(k.ink, .06, k.bg) : cmix(k.error, .08, k.bg));
    final ring = clean
        ? (offline ? l.hair : cmix(k.error, .28, const Color(0xFFFFFFFF)))
        : null;
    final size = l.alertSize ?? (clean ? 14 : 15) * l.s;
    final lh = clean ? 1.45 : 1.4;
    final iconColor = offline ? (clean ? l.ink2 : k.ink) : k.error;
    // a deep stage: a red-tinted glass chip aligned to the column (offline: plain glass)
    final deep = l.deepStage;
    final inner = AuBox(
      radius: BorderRadius.circular(
        clean
            ? 10
            : deep
            ? 14
            : math.min(l.r, 14),
      ),
      color: deep
          ? (offline
                ? const Color.fromRGBO(255, 255, 255, .06)
                : cmix(k.error, .14, const Color.fromRGBO(255, 255, 255, .03)))
          : bg,
      insets: deep
          ? (offline
                ? const [
                    AuInset(Color.fromRGBO(255, 255, 255, .1), spread: 1),
                    AuInset(Color.fromRGBO(255, 255, 255, .12), dy: 1),
                  ]
                : [
                    AuInset(cmix(k.error, .3, kTransparent), spread: 1),
                    const AuInset(Color.fromRGBO(255, 140, 140, .22), dy: 1),
                  ])
          : [if (ring != null) AuInset(ring, spread: 1)],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // the icon sits in a span (clean.css sizes `.au-alert-ic svg` for every layout); outside
            // clean it takes the words' colour (`.au-alert-in > svg` does not reach it)
            // the span's line box is 25 px (the 20 px icon on the text's baseline): it sets the
            // row's height when the words are one line and the action is hidden
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: action ? 0 : 25),
              child: Padding(
                padding: EdgeInsets.only(top: clean ? 1 : 0),
                child: AuIcon(
                  offline ? AuIcons.wifi : AuIcons.warn,
                  color: clean ? iconColor : k.ink,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CssText(
                    w.$1,
                    l.text(
                      size,
                      weight: 600,
                      color: clean ? l.ink : k.ink,
                      height: lh,
                    ),
                  ),
                  if (w.$2.isNotEmpty)
                    CssText(
                      w.$2,
                      l.text(size, color: clean ? l.ink2 : k.ink, height: lh),
                    ),
                  // the link's line: its 44 px button with margins (clean 4 −4 −12, else −6 −4 −12) on the text's strut;
                  // hidden when it leads to a screen this layout lacks (engine.js `showAlert`)
                  if (action)
                    SizedBox(
                      height: clean ? 36.14 : 26.5,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          PositionedDirectional(
                            start: -4,
                            top: clean ? 4 : -6,
                            height: 44,
                            child: AuLink(
                              w.$3,
                              look: l,
                              size: size,
                              onTap: c.alertAction,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return AuGrow(
      open: on,
      duration: c.calmMotion ? Duration.zero : kAuEnter,
      bottom: 16,
      child: inner,
    );
  }
}

/// A block that grows open (CSS `grid-template-rows: 0fr → 1fr` with opacity),
/// with [bottom] margin that grows with it.
class AuGrow extends StatelessWidget {
  const AuGrow({
    super.key,
    required this.open,
    required this.child,
    this.duration = kAuEnter,
    this.bottom = 0,
    this.top = 0,
  });
  final bool open;
  final Widget child;
  final Duration duration;
  final double bottom, top;
  @override
  Widget build(BuildContext context) => AuTween(
    target: open ? 1 : 0,
    duration: duration,
    child: child,
    builder: (context, v, child) {
      if (v <= 0) return const SizedBox(width: double.infinity);
      return Opacity(
        opacity: v,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottom * v),
          child: ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: v,
              child: Padding(
                padding: EdgeInsets.only(top: top),
                child: child,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// A field's message (`.au-f-msg`): the warning icon and one line in the error colour, growing in.
class AuFieldMsg extends StatelessWidget {
  const AuFieldMsg({
    super.key,
    required this.look,
    required this.text,
    required this.on,
    required this.duration,
  });
  final AuLook look;
  final String text;
  final bool on;
  final Duration duration;
  @override
  Widget build(BuildContext context) {
    final l = look;
    final st = l.text(l.msgSize, weight: 500, color: l.k.error, height: 1.35);
    return AuGrow(
      open: on,
      duration: duration,
      top: 7,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: AuIcon(AuIcons.warn, color: l.k.error, size: 16),
          ),
          const SizedBox(width: 6),
          Expanded(child: CssText(text, st)),
        ],
      ),
    );
  }
}

/// One field (engine.js `field`): the label above or floating, the box with
/// its focus ring and error, the eye, the message, the hint and the strength bar.
class AuFieldView extends StatefulWidget {
  const AuFieldView({
    super.key,
    required this.c,
    required this.f,
    required this.look,
  });
  final AuthController c;
  final AuField f;
  final AuLook look;
  @override
  State<AuFieldView> createState() => _AuFieldViewState();
}

class _AuFieldViewState extends State<AuFieldView> {
  AuField get f => widget.f;
  @override
  void initState() {
    super.initState();
    f.focus.addListener(_r);
    f.focus.addListener(_reveal);
    f.ctl.addListener(_r);
  }

  void _r() {
    if (mounted) setState(() {});
  }

  bool _had = false;

  /// engine.js `keyboard(true, el)`: once the keyboard is up (230 ms), bring the focused field into
  /// view inside the scroll area only (24 px clear below it), never the page.
  void _reveal() {
    final now = f.focus.hasFocus;
    if (now && !_had) {
      Future.delayed(Duration(milliseconds: widget.c.calmMotion ? 0 : 230), () {
        if (!mounted || !f.focus.hasFocus) return;
        final ro = context.findRenderObject();
        final sc = Scrollable.maybeOf(context);
        if (ro is! RenderBox || sc == null) return;
        final pos = sc.position;
        final vp = sc.context.findRenderObject();
        if (vp is! RenderBox) return;
        final top = ro.localToGlobal(Offset.zero, ancestor: vp).dy;
        final below = top + ro.size.height + 24 - vp.size.height;
        final above = 12 - top;
        double to = pos.pixels;
        if (below > 0) {
          to += below;
        } else if (above > 0) {
          to -= above;
        }
        to = to.clamp(pos.minScrollExtent, pos.maxScrollExtent);
        if (to == pos.pixels) return;
        if (widget.c.calmMotion) {
          pos.jumpTo(to);
        } else {
          pos.animateTo(
            to,
            duration: const Duration(milliseconds: 300),
            curve: kAuEase,
          );
        }
      });
    }
    _had = now;
  }

  @override
  void dispose() {
    f.focus.removeListener(_reveal);
    f.focus.removeListener(_r);
    f.ctl.removeListener(_r);
    super.dispose();
  }

  /// Keypad (auth.css "Family: keypad"): no box, a big number on a 2 px hairline, the country
  /// chip a pill, the digits as large as fit (engine.js `fitNumber`, 36 → 22 px). No system keyboard.
  Widget _keypadField(BuildContext context) {
    final c = widget.c, l = widget.look, k = l.k;
    final err = f.error.isNotEmpty, focus = f.focused;
    final deep = l.deep;
    final edge = err
        ? k.error
        : deep
        ? cmix(k.glow, .4, const Color.fromRGBO(255, 255, 255, .3))
        : focus
        ? k.accent
        : l.edge;
    final phone = f.spec.kind == 'phone';
    final v = f.ctl.text;
    return LayoutBuilder(
      builder: (context, box) {
        final preW = phone ? _preWidth(l) + 12 : 0.0;
        final inW = box.maxWidth - preW - 8;
        var px = 22.0;
        for (final p in const <double>[36, 34, 32, 30, 28, 26, 24, 22]) {
          final tp = TextPainter(
            text: TextSpan(text: v, style: _numStyle(l, p)),
            textDirection: TextDirection.ltr,
            maxLines: 1,
          )..layout();
          final w = tp.width;
          tp.dispose();
          if (w <= inW + 1) {
            px = p;
            break;
          }
        }
        // the empty field keeps the last size the HTML set (30 px)
        if (v.isEmpty) px = 30;
        final st = _numStyle(l, px).copyWith(
          shadows: deep
              ? [
                  Shadow(
                    color: cmix(k.glow, .45, kTransparent),
                    blurRadius: cssBlurRadius(24),
                  ),
                ]
              : null,
        );
        final box0 = Container(
          constraints: const BoxConstraints(minHeight: 72),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: edge, width: 2)),
          ),
          child: SizedBox(
            height: 70,
            child: Row(
              children: [
                if (phone)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: k.well,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${c.region} ${c.dial}',
                            style: l.text(
                              16 * l.s,
                              weight: 600,
                              color: l.ink,
                              height: 1.375,
                            ),
                          ),
                          const SizedBox(width: 6),
                          AuIcon(AuIcons.chev, color: k.muted, size: 14),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(v, style: st, maxLines: 1, softWrap: false),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        final durE = c.calmMotion ? Duration.zero : kAuEnter;
        return Semantics(
          textField: true,
          label: f.spec.labelText,
          value: v,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.only(bottom: l.labelGap),
                child: CssText(
                  f.spec.labelText,
                  l.text(14 * l.s, weight: 600, color: l.ink, height: 1.3),
                ),
              ),
              box0,
              AuFieldMsg(look: l, text: f.error, on: err, duration: durE),
            ],
          ),
        );
      },
    );
  }

  /// The filled well's `border-radius: r r 4px 4px`, scaled as CSS scales radii that overflow a
  /// side (`r: 'pill'` → 999 px: every corner × h / 1003, so the top curves the whole height).
  static BorderRadius _filledRadius(AuLook l, double h) {
    final r = l.ax.r >= 999 ? 999.0 : l.fieldR;
    final f = math.min(1.0, h / (r + 4));
    final top = Radius.circular(r * f), bottom = Radius.circular(4 * f);
    return BorderRadius.only(
      topLeft: top,
      topRight: top,
      bottomLeft: bottom,
      bottomRight: bottom,
    );
  }

  static TextStyle _numStyle(AuLook l, double px) => AuFonts.display(
    l.titleType,
    size: px * l.s,
    weight: 600,
    color: l.ink,
    height: 1.1,
    ls: -.02,
    features: AuFonts.tabular,
  );

  static double _preWidth(AuLook l) {
    final tp = TextPainter(
      text: TextSpan(
        text: 'US +1',
        style: l.text(16 * l.s, weight: 600, height: 1.375),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = tp.width;
    tp.dispose();
    return 14 + w + 6 + 14 + 14;
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, l = widget.look, k = l.k, ax = c.ax;
    if (c.fam.ownKeys) return _keypadField(context);
    final dur = c.calmMotion ? Duration.zero : kAuQuick;
    final durE = c.calmMotion ? Duration.zero : kAuEnter;
    final focus = f.focused, err = f.error.isNotEmpty;
    final float = ax.label == 'float';
    final raised = f.ctl.text.isNotEmpty || focus;
    final filled = !l.clean && ax.field == 'filled';
    // underline: no box, a 1.5 px line (2 px with an error); focus draws the accent across it
    final under = !l.clean && ax.field == 'underline';
    final h = l.h;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // ---- the box
    final r = l.fieldR;
    final radius = under
        ? BorderRadius.zero
        : filled
        ? _filledRadius(l, h)
        : BorderRadius.circular(r);
    final edge = err
        ? k.error
        : focus
        ? (l.clean ? k.primary : k.accent)
        : l.edge;
    final deep = l.deepStage;
    final shadows = <BoxShadow>[
      // a deep stage's glass field: lit from above, a soft drop (focus: a ring of the light)
      if (deep && !focus)
        cssShadow(0, 10, 24, const Color.fromRGBO(2, 6, 24, .8), spread: -14),
      if (deep && focus) ...[
        cssShadow(0, 6, 20, cmix(l.k.glow, .55, kTransparent), spread: -8),
        auRing(1, cmix(l.k.glow, .7, kTransparent)),
      ],
      if (l.clean) AuLook.cleanShadow,
      if (l.clean && err) auRing(3, cmix(k.error, .14, kTransparent)),
      if (l.clean && focus && !err)
        auRing(3, cmix(k.primary, .18, kTransparent)),
      if (!l.clean &&
          !deep &&
          !filled &&
          !under &&
          ax.field != 'shadow' &&
          (focus || err))
        auRing(1, edge),
      // the soft shadow card field (focus: a 3 px ring of the accent; an error: the 1 px ring)
      if (!l.clean && !deep && ax.field == 'shadow') ...[
        if (focus)
          auRing(3, cmix(k.accent, .22, kTransparent))
        else if (err)
          auRing(1, edge)
        else ...[
          cssShadow(
            0,
            4,
            12,
            const Color.fromRGBO(16, 16, 24, .08),
            spread: -4,
          ),
          cssShadow(0, 1, 2, const Color.fromRGBO(16, 16, 24, .06)),
        ],
      ],
    ];
    final bw = cssBorderWidth(
      context,
      filled
          ? (err || focus ? 2 : 1.5)
          : under
          ? (err ? 2 : 1.5)
          : 1,
    );
    final secret = f.spec.secret;
    final inputStyle =
        l.inputFor?.call(f.spec.kind) ??
        l.text(16 * l.s, color: l.ink, height: 1.375, ls: l.clean ? -.005 : 0);
    final pad = l.inputPad;
    Widget input = EditableText(
      controller: f.ctl,
      focusNode: f.focus,
      style: inputStyle,
      cursorColor: k.accent,
      backgroundCursorColor: const Color(0xFF888888),
      obscureText: secret && !f.shown,
      obscuringCharacter: '•',
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: switch (f.spec.kind) {
        'email' || 'username' => TextInputType.emailAddress,
        'phone' => TextInputType.phone,
        'name' => TextInputType.name,
        'birthday' => TextInputType.number,
        _ => TextInputType.text,
      },
      textCapitalization: f.spec.kind == 'name'
          ? TextCapitalization.words
          : TextCapitalization.none,
      autofillHints: switch (f.spec.kind) {
        'email' => const [AutofillHints.email],
        'username' => const [AutofillHints.username],
        'password' => const [AutofillHints.password],
        'newPassword' => const [AutofillHints.newPassword],
        'name' => const [AutofillHints.name],
        'phone' => const [AutofillHints.telephoneNumberNational],
        'handle' => const [AutofillHints.newUsername],
        'birthday' => const [AutofillHints.birthday],
        _ => null,
      },
      textInputAction: TextInputAction.next,
      onSubmitted: (_) => _next(),
      textAlign: TextAlign.start,
    );
    final showPh =
        !float && f.ctl.text.isEmpty && f.spec.placeholder.isNotEmpty;
    input = Stack(
      alignment: AlignmentDirectional.centerStart,
      children: [
        if (showPh)
          IgnorePointer(
            child: Text(
              f.spec.placeholder,
              style: inputStyle.copyWith(
                color: l.clean ? const Color(0xFF6B7180) : k.muted,
              ),
              maxLines: 1,
            ),
          ),
        input,
      ],
    );
    final eye = secret && ax.reveal == 'text' && !l.clean
        // reveal: 'text' — "Show" / "Hide" in the accent (`.au-f-act[data-mode="text"]`)
        ? Semantics(
            button: true,
            label: f.shown ? 'Hide password' : 'Show password',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => c.toggleShown(f),
              child: SizedBox(
                height: 44,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      f.shown ? 'Hide' : 'Show',
                      style: l.text(
                        14 * l.s,
                        weight: 600,
                        color: k.accent,
                        height: 1.375,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        : secret
        ? Semantics(
            button: true,
            label: f.shown ? 'Hide password' : 'Show password',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => c.toggleShown(f),
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: AuTween(
                    target: f.shown ? 1 : 0,
                    duration: durE,
                    builder: (context, v, _) => AuIcon(
                      AuIcons.eye,
                      color: l.actColor,
                      size: 22,
                      extra: [(AuIcons.eyeSlash, v)],
                    ),
                  ),
                ),
              ),
            ),
          )
        : null;
    // the input is h − 2 tall inside its borders (top 1, bottom 1 · 1.5 · 2): a 2 px bottom grows the box
    final topB = under ? 0.0 : cssBorderWidth(context, 1);
    // the phone's country chip (`.au-f-pre`): "US +1" and a chevron, a hairline after it
    final phone = f.spec.kind == 'phone';
    final pre = phone ? AuPhonePre(c: c, look: l, height: h - 2) : null;
    final inner = Container(
      height: under ? h - bw : h - 2,
      margin: EdgeInsets.only(top: topB, bottom: bw),
      child: Row(
        children: [
          ?pre,
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: pre != null ? pad : pad + 1,
                end: eye == null ? pad : 0,
                top: float ? 18 : 0,
              ),
              child: input,
            ),
          ),
          if (eye != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: eye,
            ),
        ],
      ),
    );
    Widget boxW = l.nbField
        ? AuNbBox(look: l, focus: focus, err: err, ok: f.ok, child: inner)
        : AnimatedSwitcherBox(
            duration: dur,
            builder: (ctx) => AuBox(
              radius: radius,
              color: deep || under ? null : l.boxBg,
              gradient: deep
                  ? LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        cmix(
                          l.glowCore,
                          .09,
                          const Color.fromRGBO(255, 255, 255, .07),
                        ),
                        const Color.fromRGBO(255, 255, 255, .045),
                      ],
                    )
                  : null,
              shadows: shadows,
              // CSS never paints a box's shadow under it: a see-through well (aurora's glass) keeps it out
              clipShadows: deep || l.boxBg.a < 1,
              insetEdge: deep ? cssBorderWidth(context, 1) : null,
              insets: deep
                  ? [
                      focus
                          ? const AuInset(
                              Color.fromRGBO(255, 255, 255, .1),
                              dy: 1,
                            )
                          : AuInset(cmix(l.glowCore, .3, kTransparent), dy: 1),
                    ]
                  : const [],
              // an error colours every side (`border-color: … !important`), the filled well's transparent ones too
              border: under
                  ? 0
                  : filled
                  ? (err ? cssBorderWidth(context, 1) : 0)
                  : bw,
              borderColor: edge,
              bottom: filled || under ? bw : 0,
              bottomColor: under && !err ? l.edge : edge,
              child: inner,
            ),
          );
    if (under) {
      // the accent bar grows across from the middle on focus (scaleX 0 → 1, 220 ms); an error keeps it red
      boxW = Stack(
        clipBehavior: Clip.none,
        children: [
          boxW,
          Positioned(
            left: 0,
            right: 0,
            bottom: -1.5,
            height: 2,
            child: AuTween(
              target: focus || err ? 1 : 0,
              duration: durE,
              builder: (context, v, _) => Transform.scale(
                scaleX: v,
                child: ColoredBox(color: err ? k.error : k.accent),
              ),
            ),
          ),
        ],
      );
    }
    // errfx: 'nudge' — the box nudges sideways once when a message shows (0 −5 4 0, 260 ms)
    if (ax.errfx == 'nudge' && !c.calmMotion) {
      boxW = _Nudge(tick: f.errTick, child: boxW);
    }
    // the floating label inside the box
    if (float) {
      final lc = err
          ? k.error
          : focus
          ? k.accent
          : raised
          ? k.ink
          : k.muted;
      final lst = l.text(
        16 * l.s,
        weight: raised ? 600 : 500,
        color: lc,
        height: 1.3,
      );
      boxW = Stack(
        children: [
          boxW,
          PositionedDirectional(
            start: phone
                ? 98
                : ax.field == 'pill'
                ? 23
                : ax.field == 'underline'
                ? 2
                : 17,
            top: 0,
            height: h,
            child: IgnorePointer(
              child: AuTween(
                target: raised ? 1 : 0,
                duration: durE,
                builder: (context, v, child) => Transform(
                  alignment: rtl ? Alignment.topRight : Alignment.topLeft,
                  transform: Matrix4.identity()
                    ..translateByDouble(0, -11 * v, 0, 1)
                    ..scaleByDouble(1 - .25 * v, 1 - .25 * v, 1, 1),
                  child: child,
                ),
                child: Center(child: Text(f.spec.labelText, style: lst)),
              ),
            ),
          ),
        ],
      );
    }
    final kids = <Widget>[
      if (!float)
        Padding(
          padding: EdgeInsets.only(bottom: l.labelGap),
          child: CssText(
            l.labelUpper ? f.spec.labelText.toUpperCase() : f.spec.labelText,
            l.text(
              l.labelSize * l.s,
              weight: l.labelWeight,
              color: l.labelColor ?? l.ink,
              height: 1.3,
              ls: l.labelLs,
            ),
          ),
        ),
      // a tap anywhere on the box focuses its field (EditableText alone does not take taps)
      GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: f.focus.requestFocus,
        child: boxW,
      ),
      AuFieldMsg(look: l, text: f.error, on: err, duration: durE),
    ];
    final hint = f.spec.kind == 'newPassword' && ax.strength == 'rules'
        ? null
        : f.spec.hint;
    if (hint != null && !err) {
      kids.add(
        Padding(
          padding: const EdgeInsets.only(top: 7),
          child: CssText(hint, l.text(14 * l.s, color: l.ink2, height: 1.35)),
        ),
      );
    }
    if (f.spec.kind == 'newPassword' && ax.strength == 'bar') {
      final v = f.ctl.text, s = v.isEmpty ? 0 : AuWords.strength(v);
      final off = cmix(l.edge, .45, l.clean ? const Color(0xFFFFFFFF) : k.bg);
      Color bar(int i) => i >= s
          ? off
          : s == 1
          ? k.error
          : s == 2
          ? const Color(0xFFB45F06)
          : l.ok;
      kids.add(
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: AnimatedContainer(
                    duration: durE,
                    height: 4,
                    decoration: BoxDecoration(
                      color: bar(i),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
      final word = v.isEmpty ? '' : AuWords.strengthWord[s];
      kids.add(
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: word.isEmpty
              ? const SizedBox(height: 0)
              : CssText(
                  word,
                  l.text(13 * l.s, weight: 500, color: l.ink2, height: 1.375),
                ),
        ),
      );
    }
    // strength: 'rules' — two rules that tick as they are met (`.au-rules`)
    if (f.spec.kind == 'newPassword' && ax.strength == 'rules') {
      final v = f.ctl.text;
      final ok1 = v.length >= 8,
          ok2 = ok1 && !AuWords.common.contains(v.toLowerCase());
      Widget rule(String t, bool ok) {
        final col = ok ? l.ok : k.muted;
        return Row(
          children: [
            AuTween(
              target: ok ? 1 : 0,
              duration: durE,
              builder: (context, d, _) =>
                  AuStroke(AuIcons.checkD, color: col, size: 16, draw: d),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: CssText(t, l.text(14 * l.s, color: col, height: 1.375)),
            ),
          ],
        );
      }

      kids.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              rule('At least 8 characters', ok1),
              const SizedBox(height: 4),
              rule('Not an easy-to-guess password', ok2),
            ],
          ),
        ),
      );
    }
    return Semantics(
      textField: true,
      label: f.spec.labelText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: kids,
      ),
    );
  }

  void _next() {
    final list = widget.c.fields.values.toList();
    final i = list.indexOf(f);
    if (i >= 0 && i < list.length - 1) {
      list[i + 1].focus.requestFocus();
    } else {
      widget.c.submit();
    }
  }
}

/// Rebuilds its box on every change (the box's own colours change with CSS
/// transitions of [duration]; stills and Reduce Motion jump).
class AnimatedSwitcherBox extends StatelessWidget {
  const AnimatedSwitcherBox({
    super.key,
    required this.duration,
    required this.builder,
  });
  final Duration duration;
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) => builder(context);
}

/// The form (`.au-form`): the fields with the family's gap.
class AuForm extends StatelessWidget {
  const AuForm({
    super.key,
    required this.c,
    required this.look,
    required this.fields,
  });
  final AuthController c;
  final AuLook look;
  final List<AuField> fields;
  @override
  Widget build(BuildContext context) => AutofillGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, f) in fields.indexed) ...[
          if (i > 0) SizedBox(height: look.formGap),
          AuFieldView(c: c, f: f, look: look),
        ],
      ],
    ),
  );
}

/// Apple and Google, in their official looks (`.au-prov`); only the radius and height follow the design.
class AuProviders extends StatelessWidget {
  const AuProviders({
    super.key,
    required this.c,
    required this.look,
    this.divider = true,
    this.gap = 12,
    this.lead,
    this.onTap,
    this.googleShadows = const [],
  });
  final AuthController c;
  final AuLook look;
  final bool divider;

  /// The stack's gap (stage2's welcome: 10).
  final double gap;

  /// This provider comes first (session's "You last signed in with Google").
  final String? lead;

  /// What a tap does (null: say that the provider's sign-in opens); gets the button's words.
  final void Function(String label)? onTap;

  /// Google's button shadow (stage2: `0 1px 2px` of the deep colour).
  final List<BoxShadow> googleShadows;
  @override
  Widget build(BuildContext context) {
    final l = look;
    final ps = c.providers();
    if (lead != null && ps.remove(lead)) ps.insert(0, lead!);
    if (ps.isEmpty) return const SizedBox.shrink();
    final dark = AuHexLum.lum(l.k.bg) < .2;
    final row = l.ax.social == 'row';
    Widget prov(String p) {
      final apple = p == 'apple';
      final label = apple ? 'Continue with Apple' : 'Continue with Google';
      final Color bg, fg;
      Color? border;
      if (apple) {
        if (l.clean) {
          bg = const Color(0xFFFFFFFF);
          fg = const Color(0xFF000000);
          border = const Color(0xFF000000);
        } else {
          bg = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000);
          fg = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
        }
      } else {
        bg = dark ? const Color(0xFF131314) : const Color(0xFFFFFFFF);
        fg = dark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F);
        border = dark ? const Color(0xFF8E918F) : const Color(0xFF747775);
      }
      final weight = l.clean || apple ? 600.0 : 500.0;
      final st = AuFonts.text(
        size: (l.clean ? 15 : 16) * l.s,
        weight: weight,
        color: fg,
        height: 1.25,
      );
      final logo = apple
          ? Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: AuProviderLogo.apple(
                color: fg,
                size: row ? const Size(20, 22) : const Size(18, 20),
              ),
            )
          : AuProviderLogo.google(
              size: row ? const Size(22, 22) : const Size(20, 20),
            );
      final hgt = row ? math.max(52.0, l.h) : l.provH;
      return Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          // the app's own provider sign-in wins over a layout's demo answer
          onTap: c.opts.provider != null || onTap == null
              ? () => c.signInWith(p)
              : () => onTap!(label),
          child: AuBox(
            radius: BorderRadius.circular(row ? hgt / 2 : l.provR),
            color: bg,
            shadows: [
              if (l.clean) AuLook.cleanShadow,
              if (!apple) ...googleShadows,
            ],
            border: border != null ? 1 : 0,
            borderColor: border,
            child: SizedBox(
              height: hgt,
              width: row ? hgt : double.infinity,
              child: row
                  ? Center(child: logo)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        logo,
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            label,
                            style: st,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      );
    }

    final provs = row
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final (i, p) in ps.indexed) ...[
                if (i > 0) const SizedBox(width: 16),
                prov(p),
              ],
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, p) in ps.indexed) ...[
                if (i > 0) SizedBox(height: gap),
                prov(p),
              ],
            ],
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (divider)
          Padding(
            padding: EdgeInsets.only(top: l.orTop, bottom: l.orBottom),
            child: Row(
              children: [
                Expanded(child: Container(height: 1, color: l.hair)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    l.orLs > 0 ? 'OR' : 'or',
                    style: l.text(
                      l.orSize,
                      color: l.ink2,
                      height: 1.375,
                      ls: l.orLs,
                    ),
                  ),
                ),
                Expanded(child: Container(height: 1, color: l.hair)),
              ],
            ),
          ),
        provs,
      ],
    );
  }
}

/// Relative luminance for a [Color] (engine.js `lum` on the hex).
abstract final class AuHexLum {
  static double lum(Color c) {
    double ch(double v) =>
        v <= .03928 ? v / 12.92 : math.pow((v + .055) / 1.055, 2.4).toDouble();
    return .2126 * ch(c.r) + .7152 * ch(c.g) + .0722 * ch(c.b);
  }
}

/// The Terms box (engine.js `terms`): a checkbox that fills and draws its tick, the links, and its error line.
class AuTerms extends StatelessWidget {
  const AuTerms({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final on = c.vals['terms'] == true, err = c.termsError;
    final dur = c.calmMotion ? Duration.zero : kAuEnter;
    final boxSize = l.clean ? 20.0 : 22.0;
    final size = (l.clean ? 14 : 15) * l.s;
    final lh = l.clean ? 1.5 : 1.4;
    final base = l.text(size, color: l.clean ? l.ink2 : k.ink, height: lh);
    final link = l.clean
        ? l
              .text(size, weight: 500, color: l.ink, height: lh)
              .copyWith(
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFFB8BCC5),
              )
        : l
              .text(size, weight: 600, color: k.accent, height: lh)
              .copyWith(
                decoration: TextDecoration.underline,
                decorationColor: k.accent,
              );
    final box = AuBox(
      radius: BorderRadius.circular(6),
      color: on ? k.primary : (l.clean ? const Color(0xFFFFFFFF) : k.bg),
      shadows: [
        if (l.clean) AuLook.cleanShadow,
        if (err && !on && !l.clean) auRing(1, k.error),
      ],
      border: cssBorderWidth(context, l.clean ? 1 : 1.5),
      borderColor: on
          ? k.primary
          : err && !l.clean
          ? k.error
          : l.edge,
      child: SizedBox(
        width: boxSize,
        height: boxSize,
        child: Center(
          child: AuTween(
            target: on ? 1 : 0,
            duration: dur,
            builder: (context, v, _) => AuStroke(
              AuIcons.checkD,
              color: k.onPrimary,
              size: 14,
              width: 3,
              draw: v,
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                checked: on,
                label: 'I agree to the Terms and Privacy Policy',
                // the box sits in a 22 × 24 slot; its 44 px target hangs over it (margin −10 −10 −10 −12)
                child: SizedBox(
                  width: 22,
                  height: 24,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: -12,
                        top: -10,
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: c.toggleTerms,
                          child: Center(child: box),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: CssText.rich(
                    TextSpan(
                      style: base,
                      children: [
                        const TextSpan(text: 'I agree to the '),
                        TextSpan(text: 'Terms', style: link),
                        const TextSpan(text: ' and '),
                        TextSpan(text: 'Privacy Policy', style: link),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    base,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 14,
          ), // .au-consent's gap, kept when the message is shut
          AuFieldMsg(
            look: l,
            text: AuWords.err['terms']!,
            on: err,
            duration: dur,
          ),
        ],
      ),
    );
  }
}

/// The resend row (engine.js `resend`): the countdown, then "Resend code"; and a way back.
class AuResend extends StatelessWidget {
  const AuResend({
    super.key,
    required this.c,
    required this.look,
    required this.back,
    required this.backLabel,
  });
  final AuthController c;
  final AuLook look;
  final String back, backLabel;
  @override
  Widget build(BuildContext context) {
    final l = look;
    final left = c.resendLeft;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: l.center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (left > 0)
            SizedBox(
              height: 44,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                child: Text(
                  'Resend code in 0:${left.toString().padLeft(2, '0')}',
                  style: l.text(
                    15 * l.s,
                    color: l.k.muted,
                    height: 1.375,
                    features: [...?l.features, ...AuFonts.tabular],
                  ),
                ),
              ),
            )
          else
            Transform.translate(
              offset: Offset(
                Directionality.of(context) == TextDirection.rtl ? 4 : -4,
                0,
              ),
              child: AuLink(
                'Resend code',
                look: l,
                onTap: () {
                  c.resendLeft = 30;
                  c.say('We sent a new code.');
                },
              ),
            ),
          const SizedBox(height: 8),
          Transform.translate(
            offset: Offset(
              Directionality.of(context) == TextDirection.rtl ? 4 : -4,
              0,
            ),
            child: AuLink(backLabel, look: l, onTap: () => c.link(back)),
          ),
        ],
      ),
    );
  }
}

/// A text field's keyboard needs: the system text input formatters a field uses.
final List<TextInputFormatter> auDigits = [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(6),
];

/// The phone field's country chip (`.au-f-pre`): the region and its code, a chevron, a hairline.
class AuPhonePre extends StatelessWidget {
  const AuPhonePre({
    super.key,
    required this.c,
    required this.look,
    required this.height,
  });
  final AuthController c;
  final AuLook look;
  final double height;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final underline = l.ax.field == 'underline';
    return Semantics(
      button: true,
      label: 'Country code ${c.region} ${c.dial}',
      child: Container(
        height: height,
        padding: EdgeInsetsDirectional.only(start: underline ? 2 : 17, end: 12),
        decoration: BoxDecoration(
          border: BorderDirectional(
            end: BorderSide(color: l.edge, width: cssBorderWidth(context, 1)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${c.region} ${c.dial}',
              style: l.text(16 * l.s, weight: 600, color: l.ink, height: 1.375),
            ),
            const SizedBox(width: 6),
            AuIcon(AuIcons.chev, color: k.muted, size: 14),
          ],
        ),
      ),
    );
  }
}

/// The consent line under a button (`.au-notice`): Terms and Privacy Policy as underlined links.
class AuNotice extends StatelessWidget {
  const AuNotice({
    super.key,
    required this.look,
    required this.lead,
    this.top = 12,
    this.size,
  });
  final AuLook look;

  /// The words before the links ("By continuing, you agree to the ").
  final String lead;
  final double top;
  final double? size;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    final sz = size ?? 14 * l.s;
    final base = l.text(sz, color: l.k.ink, height: 1.45);
    final link = base.copyWith(
      color: k.accent,
      fontVariations: const [FontVariation('wght', 600)],
      decoration: TextDecoration.underline,
      decorationColor: k.accent,
    );
    final center = l.center;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: CssText.rich(
        TextSpan(
          style: base,
          children: [
            TextSpan(text: lead),
            TextSpan(text: 'Terms', style: link),
            const TextSpan(text: ' and '),
            TextSpan(text: 'Privacy Policy', style: link),
            const TextSpan(text: '.'),
          ],
        ),
        base,
        align: center ? TextAlign.center : TextAlign.start,
      ),
    );
  }
}

/// Marks the brand band's words (`.au-bandbox`): the logo, headline and sub read the band's ink.
class AuOnBand extends InheritedWidget {
  const AuOnBand({super.key, required this.look, required super.child});
  final AuLook look;
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuOnBand>() != null;
  @override
  bool updateShouldNotify(AuOnBand o) => false;
}

/// A one-off sideways nudge each time [tick] changes (`errfx: 'nudge'`: 0 −5 4 0 px, 260 ms, ease-out).
class _Nudge extends StatefulWidget {
  const _Nudge({required this.tick, required this.child});
  final int tick;
  final Widget child;
  @override
  State<_Nudge> createState() => _NudgeState();
}

class _NudgeState extends State<_Nudge> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
    value: 1,
  );
  @override
  void didUpdateWidget(_Nudge o) {
    super.didUpdateWidget(o);
    if (o.tick != widget.tick) _a.forward(from: 0);
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    child: widget.child,
    builder: (context, child) {
      const ks = [0.0, -5, 4, 0];
      final q = Curves.easeOut.transform(_a.value) * 3;
      final i = q.floor().clamp(0, 2);
      return Transform.translate(
        offset: Offset(ks[i] + (ks[i + 1] - ks[i]) * (q - i), 0),
        child: child,
      );
    },
  );
}
