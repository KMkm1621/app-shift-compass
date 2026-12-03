import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../heroes/shield.dart';
import 'blocks.dart';
import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'fonts.dart';
import 'look.dart';
import 'model.dart';
import 'screens.dart';

/// H. Shield (engine.js `FAMILIES.shield`, auth.css "Family: shield", craft.css "Shield"): two-step
/// verification with an authenticator app. A shield in the brand colour: its edge draws in, a light
/// sweeps while you scan, the code fills it, a check seals it. Backup codes are saved before you
/// go on; the challenge at sign-in can trust this device.
///   Protect your account ─▶ Scan this code ─▶ Enter the code ─▶ Backup codes ─▶ Protected
///   (sign-in) Two-step verification ─▶ You're in
class ShieldLayout extends AuLayout {
  const ShieldLayout();

  @override
  Map<String, AuScreenBuilder> get screens => kShieldScreens;

  @override
  List<AuFieldSpec>? fields(String screen) => const [];
  @override
  bool? hasCode(String s) => s == 'verify' || s == 'challenge';
  @override
  bool? hasResend(String s) => false;
  @override
  bool? hasSubmit(String s) => false;

  @override
  bool beforeSubmit(AuthController c) {
    final name = c.screen;
    if (name == 'intro' || name == 'scan') {
      c.go(name == 'intro' ? 'scan' : 'verify');
      return true;
    }
    if (name == 'backup') {
      if (c.vals['saved'] != true) {
        c.vals['savedErr'] = true;
        c.say('Save your backup codes first, then tick the box.');
        c.notify();
        return true;
      }
      c.heroDone = true;
      c.say('Two-step verification is on.');
      c.go('done');
      return true;
    }
    if (name == 'challenge') {
      final v = (c.vals['code'] as String?) ?? '';
      if (v.length < 6) {
        c.code!
          ..msg = 'Enter all 6 digits.'
          ..state = 'error';
        c.notify();
        return true;
      }
    }
    return false;
  }

  @override
  bool afterResult(AuthController c, String name, String result) {
    if (name != 'verify' && name != 'challenge') return false;
    if (result == 'wrong') {
      c.btnFail();
      c.react('code');
      c.codeWrong(AuWords.err['code']!);
      c.say(AuWords.err['code']!);
      c.notify();
      return true;
    }
    if (result == 'ok') {
      c.code!.state = 'ok';
      if (name == 'challenge') {
        c.heroDone = true;
        c.say('Signed in.');
      } else {
        c.say('Code accepted.');
      }
      c.notify();
      c.after(
        Duration(
          milliseconds: c.reduced
              ? 200
              : name == 'challenge'
              ? 1000
              : 900,
        ),
        () => c.go(name == 'challenge' ? 'done' : 'backup'),
      );
      return true;
    }
    return false;
  }

  @override
  bool setState(AuthController c, String state) {
    if (c.screen != 'challenge') return false;
    final b = c.code!;
    if (state == 'filled' || state == 'focus') {
      c.setCode(state == 'focus' ? '284' : '284915');
      if (state == 'focus') {
        b.focusStill = true;
        c.keyboard(true);
      }
    }
    if (state == 'fieldError' || state == 'wrong') {
      c.codeWrong(AuWords.err['code']!);
      c.react('code');
    }
    if (state == 'success') {
      c.setCode('284915');
      b.state = 'ok';
    }
    return true;
  }

  @override
  double? heroTarget(AuthController c) {
    final s = c.screen;
    if (s == 'intro') return .1;
    if (s == 'scan') return .3;
    if (s == 'verify' || s == 'challenge') {
      return c.busy
          ? .86
          : .38 + .48 * (((c.vals['code'] as String?) ?? '').length / 6);
    }
    if (s == 'backup') return c.vals['saved'] == true ? .96 : .9;
    return 0;
  }

  @override
  void look(AuLook l) {
    l.finTop = 20;
    if (l.deep && l.c.screen == 'done') l.titleSize = 34 * l.s;
  }

  @override
  List<(bool, int, double)> stageRules(AuthController c) => [
    (true, 20, 310),
    (c.screen == 'scan' || c.screen == 'backup', 30, 150),
    (c.screen == 'done', 30, 360),
    (c.kb, 30, 150),
  ];

  @override
  Widget? stage(
    AuthController c,
    AuLook l,
    double h,
    ValueListenable<double> enterMs,
    bool first,
  ) {
    final k = c.colors, deep = l.deep, done = c.screen == 'done';
    final bg = deep
        ? Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: k.deep),
              if (!done)
                AuRadial(
                  colors: [cmix(k.glow, .3, kTransparent), kTransparent],
                  stops: const [0, .72],
                  at: const Offset(.5, .92),
                  size: const Size(.4, .12),
                ),
              AuRadial(
                colors: [
                  cmix(k.glow, done ? .3 : .26, kTransparent),
                  kTransparent,
                ],
                stops: const [0, .72],
                at: const Offset(.5, .56),
                size: const Size(.4, .36),
              ),
            ],
          )
        : AuRadial(
            colors: [cmix(k.accent, .09, k.bg), k.bg],
            at: const Offset(.5, .6),
            size: const Size(.55, .6),
          );
    final quiet = c.kb || c.screen == 'scan' || c.screen == 'backup';
    return ClipRect(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: bg),
          VxStageBrand(
            c: c,
            look: l,
            color: deep ? const Color(0xFFFFFFFF) : k.ink,
            markColor: deep ? const Color(0xFFFFFFFF) : null,
            caps: deep,
            hidden: quiet,
          ),
          Positioned(
            left: 0,
            right: 0,
            top: l.status + 14,
            bottom: 6,
            child: VxHero(
              c: c,
              hero: ShieldHero(c),
              enterMs: enterMs,
              first: first,
            ),
          ),
        ],
      ),
    );
  }

  @override
  EdgeInsets? sheetPad(AuthController c, AuLook l) =>
      EdgeInsets.fromLTRB(l.gutter, 0, l.gutter, 12);

  @override
  Widget? sheetBox(AuthController c, AuLook l, Widget inner) =>
      l.deep && c.screen != 'done'
      ? CustomPaint(painter: VxDeepGlow(l.glowCore, l.glowFall), child: inner)
      : null;

  @override
  double? sheetOverlap(AuthController c) => 0;

  @override
  Widget? topbar(AuthController c, AuLook l) => VxTopbar(
    c: c,
    look: l,
    color: l.deep ? const Color(0xFFFFFFFF) : c.colors.ink,
  );
}

const _codes = [
  '4kq9-2mxd',
  'p7v3-hs8a',
  'z2nf-6tqe',
  'w9cr-1jkb',
  'm5ud-8xpl',
  'b3yh-7gwn',
  'q8ze-4rvt',
  'e6ks-3dmc',
  'n1fa-9ujy',
  't4lw-5bqh',
];

AuBlock _consent(AuBuild b, String name, String label) => AuBlock(
  Padding(
    padding: const EdgeInsets.only(top: 16),
    child: VxCheck(
      c: b.c,
      look: b.look,
      label: label,
      on: b.c.vals[name] == true,
      error: name == 'saved' && b.c.vals['savedErr'] == true,
      onTap: () {
        final on = b.c.vals[name] != true;
        b.c.vals[name] = on;
        if (on) b.c.vals['${name}Err'] = false;
        b.c.notify();
      },
    ),
  ),
);

final Map<String, AuScreenBuilder> kShieldScreens = {
  'intro': (b) => [
    b.head(
      'Protect your account',
      'Add a second step: a code from an authenticator app each time you sign in.',
    ),
    b.cta(
      'Set up',
      extra: [
        b.ghost('Not now', () => b.c.say('You can turn it on in Settings.')),
      ],
    ),
  ],
  'scan': (b) => [
    b.head('Scan this code', 'Open your authenticator app and scan it.'),
    AuBlock(VxQr(look: b.look)),
    AuBlock(VxKey(c: b.c, look: b.look)),
    b.cta('Next'),
  ],
  'verify': (b) => [
    b.head(
      'Enter the code',
      'Type the 6-digit code your authenticator app shows.',
    ),
    b.code(),
  ],
  'backup': (b) => [
    b.head(
      'Save your backup codes',
      'Each one works once if you lose your phone.',
    ),
    AuBlock(VxCodes(c: b.c, look: b.look)),
    _consent(b, 'saved', "I've saved my backup codes"),
    b.cta('Turn on two-step verification'),
  ],
  'done': (b) => [
    b.head(
      'Your account is protected',
      "We'll ask for a code when you sign in on a new device.",
    ),
  ],
  'challenge': (b) => [
    b.head(
      'Two-step verification',
      'Enter the code from your authenticator app.',
    ),
    b.code(),
    _consent(b, 'trust', 'Trust this device for 30 days'),
    AuBlock(
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Center(
          child: AuLink(
            'Use a backup code',
            look: b.look,
            onTap: () => b.c.say('Enter one of your backup codes instead.'),
          ),
        ),
      ),
      enter: false,
    ),
  ],
};

/// The QR (engine.js `qr()`, `.au-qr`): 25 × 25 modules of 6 on white, finder squares and seeded
/// modules, in a 196 px white tile.
class VxQr extends StatelessWidget {
  const VxQr({super.key, required this.look});
  final AuLook look;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Center(
      child: AuBox(
        radius: BorderRadius.circular(20),
        color: const Color(0xFFFFFFFF),
        shadows: [
          cssShadow(0, 1, 2, const Color.fromRGBO(16, 16, 24, .08)),
          cssShadow(
            0,
            12,
            30,
            const Color.fromRGBO(16, 16, 24, .3),
            spread: -14,
          ),
        ],
        child: const SizedBox(
          width: 196,
          height: 196,
          child: Padding(
            padding: EdgeInsets.all(6),
            child: CustomPaint(painter: _QrPainter()),
          ),
        ),
      ),
    ),
  );
}

class _QrPainter extends CustomPainter {
  const _QrPainter();
  static final List<(int, int)> _on = () {
    const n = 25;
    var seed = 3;
    double r() => (seed = (seed * 16807) % 2147483647) / 2147483647;
    bool finder(int x, int y) =>
        (x >= 0 && x < 7 && y >= 0 && y < 7) &&
        (x == 0 ||
            x == 6 ||
            y == 0 ||
            y == 6 ||
            (x >= 2 && x <= 4 && y >= 2 && y <= 4));
    bool inF(int x, int y) =>
        (x < 8 && y < 8) || (x > n - 9 && y < 8) || (x < 8 && y > n - 9);
    final out = <(int, int)>[];
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        final on = inF(x, y)
            ? finder(x < 8 ? x : x - (n - 7), y < 8 ? y : y - (n - 7))
            : r() > .52;
        if (on) out.add((x, y));
      }
    }
    return out;
  }();

  @override
  void paint(Canvas canvas, Size size) {
    // viewBox −12 −12 174 174
    final s = size.width / 174;
    canvas.scale(s);
    canvas.translate(12, 12);
    final p = Paint()..color = const Color(0xFF111111);
    final path = Path();
    for (final (x, y) in _on) {
      path.addRect(Rect.fromLTWH(x * 6.0, y * 6.0, 6, 6));
    }
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_QrPainter o) => false;
}

/// The words a code is set in (`ui-monospace`): the kit ships no mono face, so Inter with tabular figures.
TextStyle vxMono(AuLook l, double size, {Color? color}) => AuFonts.text(
  size: size,
  weight: 600,
  color: color ?? l.k.ink,
  height: 1.2,
  ls: .04,
  features: AuFonts.tabular,
);

/// `.au-copy`: a 44 px pill on the well.
class VxCopy extends StatelessWidget {
  const VxCopy({
    super.key,
    required this.look,
    required this.label,
    required this.onTap,
  });
  final AuLook look;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: look.k.well,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          label,
          style: look.text(15 * look.s, weight: 600, height: 1.375),
        ),
      ),
    ),
  );
}

/// "Can't scan? Enter this key:" with the key and Copy (`.au-secret`: centred, 4 px below).
class VxKey extends StatelessWidget {
  const VxKey({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final l = look;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          // `.au-key-l`: 14 px muted at the page's line height (1.375), 8 px below
          CssText(
            "Can't scan? Enter this key:",
            l.text(14 * l.s, color: l.k.muted, height: 1.375),
            align: TextAlign.center,
          ),
          const SizedBox(height: 8),
          // `.au-key-row`: the key and Copy, centred, 12 px apart (the 44 px pill sets the height)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text('JBSW Y3DP EHPK 3PXP', style: vxMono(l, 16 * l.s)),
              ),
              const SizedBox(width: 12),
              VxCopy(look: l, label: 'Copy', onTap: () => c.say('Copied.')),
            ],
          ),
        ],
      ),
    );
  }
}

/// The ten backup codes in two columns, numbered, with Copy all and Download (`.au-codes`).
class VxCodes extends StatelessWidget {
  const VxCodes({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final l = look, k = l.k;
    Widget li(int i) => Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        SizedBox(
          width: 16,
          child: Text(
            '${i + 1}',
            textAlign: TextAlign.end,
            style: l.text(13 * l.s, color: k.muted, height: 1.375),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(child: Text(_codes[i], style: vxMono(l, 16 * l.s))),
      ],
    );
    return AuBox(
      radius: BorderRadius.circular(18),
      border: 1,
      borderColor: cmix(k.line, .5, k.bg),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var r = 0; r < 5; r++) ...[
              if (r > 0) const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: li(r * 2)),
                  const SizedBox(width: 16),
                  Expanded(child: li(r * 2 + 1)),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                VxCopy(
                  look: l,
                  label: 'Copy all',
                  onTap: () => c.say('Copied.'),
                ),
                VxCopy(
                  look: l,
                  label: 'Download',
                  onTap: () => c.say('Saves a text file with your codes.'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
