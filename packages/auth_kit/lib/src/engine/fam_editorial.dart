import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'blocks.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';
import 'words.dart';

/// E. Editorial (engine.js `FAMILIES.editorial`, auth.css "Family: editorial", craft.css
/// "Editorial"): a magazine page. Hairline rules, small caps, a huge serif headline that is the
/// hero (`typeHero`: its weight goes light 300 → bold 720 as the form fills, on a spring), Sign in /
/// Create account tabs with a gliding underline, a black square button, the reset-password flow.
///   Sign in ⇄ Create account (tabs) ──ok──▶ You're in
///      └─ Forgot ─▶ Sent ─▶ (link) New password ─▶ Password saved
class EditorialLayout extends AuLayout {
  const EditorialLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kEditorialScreens;

  @override
  List<AuFieldSpec>? fields(String screen) => switch (screen) {
    'signin' => const [
      AuFieldSpec('email', 'email'),
      AuFieldSpec('password', 'password'),
    ],
    'signup' => const [
      AuFieldSpec('name', 'name'),
      AuFieldSpec('email', 'email'),
      AuFieldSpec('newPassword', 'newPassword'),
    ],
    'forgot' => const [AuFieldSpec('email', 'email')],
    'reset' => const [
      AuFieldSpec('newPassword', 'newPassword', label: 'New password'),
    ],
    _ => const [],
  };
  @override
  bool? hasCode(String s) => false;
  @override
  bool? hasResend(String s) => false;
  @override
  bool? hasSubmit(String s) =>
      const ['signin', 'signup', 'forgot', 'reset'].contains(s);

  @override
  bool afterResult(AuthController c, String name, String result) {
    // editorial has no code screen, so a new account is signed in as on sign-in (engine.js
    // `submit()`: "a layout with no code screen signs the new account in")
    if (name == 'signup' && (result == 'ok' || result == 'exists')) {
      c.btnOk();
      c.heroDone = true;
      c.say('Signed in.');
      c.notify();
      c.after(
        Duration(milliseconds: c.reduced ? 300 : 1000),
        () => c.go('done'),
      );
      return true;
    }
    return false;
  }

  @override
  void look(AuLook l) {
    final s = l.s;
    l.titleSize = 52 * s;
    l.titleLh = 1;
    l.titleLs = -.035;
    l.titleOpsz = 144;
    l.headBottom = 16;
    l.labelSize = 13;
    l.labelUpper = true;
    l.labelLs = .1;
    l.labelColor = l.k.muted;
    l.labelWeight = 600;
    l.labelGap = 4;
    l.formGap = 12;
    l.btnR = 0;
    l.provR = 0;
    l.btnStart = true;
    l.btnSuffix = ' →';
    l.btnFlat = true;
    l.btnSize = 16 * s;
    l.linkSize = 16 * s;
    l.orLs = .12;
    l.orSize = 13 * s;
    l.alertSize = 16 * s;
  }

  @override
  EdgeInsets? plainPad(AuthController c, AuLook l) =>
      EdgeInsets.fromLTRB(l.gutter, 8, l.gutter, l.screenBottom);

  @override
  Widget? topbar(AuthController c, AuLook l) => VxTopbar(
    c: c,
    look: l,
    color: c.colors.ink,
    wordmark: true,
    wordSize: 20,
    rule: cmix(c.colors.ink, .14, c.colors.bg),
  );

  @override
  double? grain(AuthController c) => .14;
}

/// `typeHero`'s target: the share of fields filled right (× .86 until sent), 0 after an error,
/// 1 once you are in; .5 on a screen with no fields.
double edTypeTarget(AuthController c) {
  if (c.heroDone || c.screen == 'done') return 1;
  if (c.heroErr != null && c.heroErr != 'offline') return 0;
  final f = c.fields.values.toList();
  if (f.isEmpty) return .5;
  final ok = f
      .where((x) => x.ctl.text.isNotEmpty && c.validate(x, dry: true).isEmpty)
      .length;
  return ok / f.length * (c.busy ? 1 : .86);
}

AuBlock _kicker(AuBuild b, String n, String label) => AuBlock(
  EdKicker(
    look: b.look,
    n: n,
    label: label,
    hidden: b.screen == 'signup' && b.c.hasErrors,
  ),
);

AuBlock _head(AuBuild b, String title, [String sub = '']) {
  final cp = b.c.design.copy[b.screen];
  final h = cp != null ? b.head(title, sub) : null;
  final head = h?.w as AuHead?;
  return AuBlock(
    EdHead(c: b.c, title: head?.title ?? title, sub: head?.sub ?? sub),
  );
}

AuBlock _lede(AuBuild b, String text) => AuBlock(
  Transform.translate(
    offset: const Offset(0, -8),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: CssText.rich(
        TextSpan(
          children: auRich(
            text,
            b.look.sub,
            b.look.sub.copyWith(
              color: b.look.ink,
              fontVariations: const [FontVariation('wght', 600)],
            ),
          ),
        ),
        b.look.sub,
      ),
    ),
  ),
);

final Map<String, AuScreenBuilder> kEditorialScreens = {
  'signin': (b) => [
    _kicker(b, '01', 'Sign in'),
    _head(b, 'Welcome back.'),
    AuBlock(EdTabs(c: b.c, look: b.look)),
    b.alert(),
    b.form(),
    b.forgotRow(),
    b.cta('Sign in'),
    b.providers(),
  ],
  'signup': (b) => [
    _kicker(b, '01', 'Create account'),
    _head(b, 'Join ${b.brand}.'),
    AuBlock(EdTabs(c: b.c, look: b.look)),
    b.alert(),
    b.form(),
    if (b.c.ax.terms == 'box') b.terms(),
    b.signupCta(),
    b.providers(),
  ],
  'forgot': (b) => [
    _kicker(b, '02', 'Reset'),
    _head(b, 'Forgot your password?'),
    _lede(b, "Enter your email and we'll send you a link to reset it."),
    b.alert(),
    b.form(),
    b.cta(AuWords.forgotCta),
  ],
  'inbox': (b) => [
    _kicker(b, '03', 'Sent'),
    _head(b, AuWords.inboxTitle),
    _lede(b, 'We sent a link to **${b.c.email}**.'),
    b.cta(
      'Open email app',
      submit: false,
      onTap: () => b.c.say('Opening your email app.'),
      extra: [b.ghost('Use a different email', () => b.c.link('forgot'))],
    ),
  ],
  'reset': (b) => [
    _kicker(b, '04', 'New password'),
    _head(b, 'Choose a new password.'),
    b.alert(),
    b.form(),
    b.cta('Save password'),
  ],
  'done': (b) => [
    _kicker(b, '—', b.c.vals['reset'] == true ? 'Password saved' : 'Signed in'),
    _head(
      b,
      '${AuWords.doneTitle(b.c.vals['name'] as String?)}.',
      AuWords.doneSub(b.brand),
    ),
  ],
};

/// `.au-kicker`: a number in ink and a label in small caps (600 13 px, .12em), 16 above, 8 below.
class EdKicker extends StatelessWidget {
  const EdKicker({
    super.key,
    required this.look,
    required this.n,
    required this.label,
    this.hidden = false,
  });
  final AuLook look;
  final String n, label;
  final bool hidden;
  @override
  Widget build(BuildContext context) {
    if (hidden) return const SizedBox(width: double.infinity);
    final l = look;
    final st = l.text(
      13 * l.s,
      weight: 600,
      color: l.k.muted,
      height: 1.2,
      ls: .12,
    );
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            n,
            style: st.copyWith(
              color: l.ink,
              fontFeatures: [
                ...?st.fontFeatures,
                const FontFeature.tabularFigures(),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Flexible(child: Text(label.toUpperCase(), style: st)),
        ],
      ),
    );
  }
}

/// The headline as the hero (`typeHero`): its weight follows the form (300 → 720, spring k 70); an
/// error knocks it to a hairline and the editor's red pen underlines it (a wave, drawn on in 320 ms).
class EdHead extends StatelessWidget {
  const EdHead({
    super.key,
    required this.c,
    required this.title,
    this.sub = '',
  });
  final AuthController c;
  final String title, sub;
  @override
  Widget build(BuildContext context) {
    final pen = c.heroErr != null && c.heroErr != 'offline';
    return AuSpringQ(
      c: c,
      k: 70,
      kick: 4,
      target: () => edTypeTarget(c),
      builder: (context, q, _) {
        final l = AuLook(c)..titleWeight = (300 + 420 * q).roundToDouble();
        final head = AuHead(look: l, title: title, sub: sub);
        return LayoutBuilder(
          builder: (context, box) {
            final st = l.title;
            final words = AuText.headline(
              title,
              st,
              box.maxWidth,
              Directionality.of(context),
            );
            final lines = words.isEmpty
                ? 1
                : words.map((x) => x.line).reduce(math.max) + 1;
            final w = words.isEmpty
                ? 0.0
                : words.map((x) => x.x + x.width).reduce(math.max) -
                      words.map((x) => x.x).reduce(math.min);
            final size = st.fontSize!;
            final top = lines * size * st.height! + .12 * size - 9;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                head,
                PositionedDirectional(
                  start: 0,
                  top: top,
                  width: math.min(w, box.maxWidth),
                  height: 9,
                  child: AuTween(
                    target: pen ? 1 : 0,
                    duration: c.calmMotion
                        ? Duration.zero
                        : Duration(milliseconds: pen ? 320 : 140),
                    builder: (context, v, _) => v <= 0
                        ? const SizedBox.shrink()
                        : ClipRect(
                            clipper: _Reveal(v, Directionality.of(context)),
                            child: CustomPaint(
                              painter: _PenPainter(l.k.error),
                              size: Size.infinite,
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Reveal extends CustomClipper<Rect> {
  _Reveal(this.v, this.dir);
  final double v;
  final TextDirection dir;
  @override
  Rect getClip(Size s) => dir == TextDirection.rtl
      ? Rect.fromLTRB(s.width * (1 - v), -2, s.width, s.height + 2)
      : Rect.fromLTRB(0, -2, s.width * v, s.height + 2);
  @override
  bool shouldReclip(_Reveal o) => o.v != v;
}

class _PenPainter extends CustomPainter {
  _PenPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (var x = 0.0; x < size.width; x += 24) {
      canvas.save();
      canvas.clipRect(Rect.fromLTWH(x, 0, 24, 9));
      canvas.drawPath(
        Path()
          ..moveTo(x, 5)
          ..quadraticBezierTo(x + 6, 0, x + 12, 5)
          ..quadraticBezierTo(x + 18, 10, x + 24, 5),
        p,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PenPainter o) => o.color != color;
}

/// Sign in / Create account (`.au-tabs`): 600 16 px tabs 24 apart over a hairline; the 2 px bar
/// under the chosen one glides from the last tab (420 ms, Splash `snappy`). A tab swaps the form
/// in place (no history).
class EdTabs extends StatefulWidget {
  const EdTabs({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  static final Expando<double> _lastX = Expando(), _lastW = Expando();
  @override
  State<EdTabs> createState() => _EdTabsState();
}

class _EdTabsState extends State<EdTabs> with SingleTickerProviderStateMixin {
  static final AuSpringCurve _snappy = AuSpringCurve(700, .9);
  late final Ticker _t = createTicker((d) {
    _ms = d.inMicroseconds / 1000;
    if (_ms >= 420) _t.stop();
    setState(() {});
  });
  double _ms = 1e9;
  double? _fromX, _fromW;

  @override
  void initState() {
    super.initState();
    final c = widget.c;
    _fromX = EdTabs._lastX[c];
    _fromW = EdTabs._lastW[c];
    if (_fromX != null && !c.calmMotion) {
      _ms = 0;
      _t.start();
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  void _swap(String to) {
    final c = widget.c;
    if (c.screen == to) return;
    c.go(to, 0);
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, c = widget.c, k = l.k;
    final st = l.text(16 * l.s, weight: 600, height: 1);
    double width(String t) {
      final tp = TextPainter(
        text: TextSpan(text: t, style: st),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = tp.width;
      tp.dispose();
      return w;
    }

    final w0 = width('Sign in'), w1 = width('Create account');
    final on = c.screen == 'signup' ? 1 : 0;
    final x = on == 0 ? 0.0 : w0 + 24, w = on == 0 ? w0 : w1;
    EdTabs._lastX[c] = x;
    EdTabs._lastW[c] = w;
    var bx = x, bw = w;
    if (_ms < 420 && _fromX != null) {
      final p = _snappy.transform(auClamp(_ms / 420, 0, 1));
      bx = _fromX! + (x - _fromX!) * p;
      bw = _fromW! + (w - _fromW!) * p;
    }
    Widget tab(String label, String to, bool sel) => Semantics(
      selected: sel,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _swap(to),
        child: SizedBox(
          height: 44,
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: st.copyWith(color: sel ? l.ink : k.muted),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: cmix(k.ink, .14, k.bg), width: 1),
              ),
            ),
            // the tabs never wrap: a large text size runs past the column, as in Chrome
            child: SizedBox(
              height: 44,
              child: OverflowBox(
                alignment: AlignmentDirectional.centerStart,
                maxWidth: double.infinity,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    tab('Sign in', 'signin', on == 0),
                    const SizedBox(width: 24),
                    tab('Create account', 'signup', on == 1),
                  ],
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: bx,
            width: bw,
            bottom: 0,
            height: 2,
            child: ColoredBox(color: k.ink),
          ),
        ],
      ),
    );
  }
}
