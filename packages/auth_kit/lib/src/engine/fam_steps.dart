import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'box.dart';
import 'button.dart';
import 'controller.dart';
import 'css.dart';
import 'fam_gate.dart' show vxFieldRules;
import 'fam_hooks.dart';
import 'fam_vecparts.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';

/// S. Steps (engine.js `FAMILIES.steps`, auth.css "Family: steps", craft.css "Steps"): a
/// step-by-step sign-up in a neo-brutalist look (thick outlines, hard offset shadows, the brand
/// colour flat). One question per screen; each answer drops into a stack at the top; the
/// segmented progress bar fills; the username is checked as you type.
///   Name ─▶ Username ─▶ Birthday ─▶ Interests ─▶ Password ─▶ Terms ─▶ Notifications ─▶ You're in
class StepsLayout extends AuLayout {
  const StepsLayout();

  static const order = [
    'name',
    'handle',
    'birthday',
    'interests',
    'password',
    'terms',
    'notify',
    'done',
  ];

  @override
  Map<String, AuScreenBuilder> get screens => kStepsScreens;

  @override
  List<AuFieldSpec>? fields(String screen) => switch (screen) {
    'name' => const [AuFieldSpec('name', 'name', label: 'Your name')],
    'handle' => const [AuFieldSpec('handle', 'handle')],
    'birthday' => const [AuFieldSpec('birthday', 'birthday')],
    'password' => const [AuFieldSpec('newPassword', 'newPassword')],
    _ => const [],
  };
  @override
  bool? hasCode(String s) => false;
  @override
  bool? hasResend(String s) => false;
  @override
  bool? hasSubmit(String s) => s == 'terms';

  @override
  void init(AuthController c, String first) {
    if (!c.still) return;
    // a still of a later step shows the answers before it
    final at = order.indexOf(first);
    final sample = <String, Object>{
      'name': kSample['name']!,
      'handle': 'alex.morgan',
      'birthday': '03 / 1994',
      'interests': c.app.categories.take(2).toList(),
    };
    for (final (i, k) in const [
      'name',
      'handle',
      'birthday',
      'interests',
    ].indexed) {
      if (i + 1 <= at) c.vals[k] = sample[k];
    }
  }

  @override
  void onRender(AuthController c, String name) {
    // the stack is drawn when the screen is: what the step itself types never shows in it
    c.vals['_answers'] = <String, Object?>{
      for (final k in const ['name', 'handle', 'birthday', 'interests'])
        k: c.vals[k],
    };
  }

  @override
  bool input(AuthController c, AuField f) {
    if (vxFieldRules(c, f)) return true;
    if (f.spec.kind == 'handle') _checkHandle(c, f);
    return false;
  }

  /// engine.js `c.checkHandle`: 380 ms after typing, a free name gets a ✓; a taken one, three ideas.
  static void _checkHandle(AuthController c, AuField f) {
    f.ok = false;
    c.vals['sugs'] = const <String>[];
    c.after(Duration(milliseconds: c.still ? 0 : 380), () {
      final v = f.ctl.text;
      if (v.isEmpty) return;
      c.vals['handle'] = v;
      final msg = c.validate(f);
      if (msg.isEmpty) {
        f.ok = true;
        c.say('@$v is available.');
      } else if (kAuTaken.contains(v)) {
        final base = ((c.vals['name'] as String?) ?? kSample['name']!)
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z]+'), '');
        c.vals['sugs'] = [
          '$base.${v.length % 7 + 2}',
          '${v}_${v.length + 21}',
          base.substring(0, base.length < 4 ? base.length : 4) +
              v.substring(0, v.length < 3 ? v.length : 3),
        ];
      }
      c.notify();
    });
  }

  @override
  bool beforeSubmit(AuthController c) {
    final name = c.screen;
    if (const [
      'name',
      'handle',
      'birthday',
      'interests',
      'password',
      'notify',
    ].contains(name)) {
      final bad = c.fields.values
          .map((x) => c.validate(x))
          .where((m) => m.isNotEmpty)
          .firstOrNull;
      if (bad != null) {
        final f = c.fields.values.firstWhere((x) => x.error.isNotEmpty);
        if (!c.still) f.focus.requestFocus();
        c.say(bad);
        c.notify();
        return true;
      }
      if (name == 'interests' &&
          ((c.vals['interests'] as List?) ?? const []).isEmpty) {
        c.say('Pick at least one.');
        c.vals['chipsShake'] = ((c.vals['chipsShake'] as int?) ?? 0) + 1;
        c.notify();
        return true;
      }
      if (name == 'notify') {
        c.vals['notify'] = true;
        c.say('Notifications on.');
        c.go('done');
        return true;
      }
      c.go(order[order.indexOf(name) + 1]);
      return true;
    }
    if (name == 'terms' && c.ax.terms == 'box' && c.vals['terms'] != true) {
      c.termsError = true;
      c.react('invalid');
      c.say(AuWords.err['terms']!);
      c.notify();
      return true;
    }
    return false;
  }

  @override
  bool afterResult(AuthController c, String name, String result) {
    if (name == 'terms' && result == 'ok') {
      c.go('notify');
      return true;
    }
    return false;
  }

  @override
  void look(AuLook l) {
    l.titleSize = 44 * l.s;
    l.titleLh = 1;
    l.titleWeight = 700;
    l.titleLs = -.035;
    l.nbField = true;
    l.btnFlat = true;
    l.btnBorder = 2;
    l.btnBorderColor = l.k.ink;
    l.btnHard = const Offset(4, 4);
    l.btnR = 14;
  }

  @override
  Widget? page(AuthController c, AuLook l) => VxPage(
    c: c,
    base: [ColoredBox(color: c.colors.bg)],
    bgl: ColoredBox(color: cmix(c.colors.hl, .14, const Color(0xFFFFFDF7))),
  );

  @override
  EdgeInsets? plainPad(AuthController c, AuLook l) =>
      EdgeInsets.fromLTRB(l.gutter, 8, l.gutter, l.screenBottom);

  @override
  Widget? topbar(AuthController c, AuLook l) =>
      VxTopbar(c: c, look: l, color: c.colors.ink);
}

/// engine.js `step()`: the progress bar, the answers so far, one question, its button.
List<AuBlock?> _step(
  AuBuild b,
  int n,
  String title,
  String sub, {
  String? label = 'Continue',
  List<Widget> extra = const [],
  List<AuBlock?> before = const [],
  List<AuBlock?> after = const [],
}) => [
  AuBlock(StepsProgress(c: b.c, look: b.look, n: n), enter: false),
  AuBlock(StepsStack(c: b.c, look: b.look), enter: false),
  b.head(title, sub),
  b.alert(),
  b.form(),
  ...after,
  ...before,
  if (label != null) b.cta(label, extra: extra),
];

final Map<String, AuScreenBuilder> kStepsScreens = {
  'name': (b) =>
      _step(b, 1, "What's your name?", 'This is how people will see you.'),
  'handle': (b) => _step(
    b,
    2,
    'Pick a username',
    'You can change it later.',
    after: [AuBlock(StepsSugs(c: b.c, look: b.look), enter: false)],
  ),
  'birthday': (b) =>
      _step(b, 3, "When's your birthday?", "It isn't shown on your profile."),
  'interests': (b) => _step(
    b,
    4,
    'What are you into?',
    'Pick at least one. It shapes what you see first.',
    before: [AuBlock(StepsChips(c: b.c, look: b.look))],
  ),
  'password': (b) => _step(b, 5, 'Create a password', ''),
  'terms': (b) => _step(
    b,
    6,
    'One last thing',
    'Read and agree to continue.',
    label: 'Create account',
    before: [if (b.c.ax.terms == 'box') b.terms()],
  ),
  'notify': (b) => _step(
    b,
    7,
    'Stay in the loop?',
    'Get a note when something you follow on ${b.brand} changes.',
    label: 'Turn on notifications',
    extra: [
      StepsGhost(
        look: b.look,
        label: 'Not now',
        onTap: () {
          b.c.say('No notifications for now.');
          b.c.go('done');
        },
      ),
    ],
  ),
  'done': (b) => _step(
    b,
    8,
    b.c.greet("You're in", '.'),
    'Welcome to ${b.brand}.',
    label: null,
  ),
};

/// `.au-steps`: seven 10 px segments 6 apart (2 px ink edge, radius 5); done ones filled with the
/// primary, the current one a third.
class StepsProgress extends StatelessWidget {
  const StepsProgress({
    super.key,
    required this.c,
    required this.look,
    required this.n,
  });
  final AuthController c;
  final AuLook look;
  final int n;
  @override
  Widget build(BuildContext context) {
    final k = look.k;
    final rtl = c.opts.rtl;
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: AuBox(
                radius: BorderRadius.circular(5),
                color: k.bg,
                border: 2,
                borderColor: k.ink,
                clip: true,
                child: SizedBox(
                  height: 10,
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: AuTween(
                      target: i < n - 1
                          ? 1
                          : i == n - 1 && n <= 7
                          ? .35
                          : 0,
                      duration: c.calmMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 520),
                      curve: const Cubic(.34, 1.3, .64, 1),
                      builder: (context, v, _) => FractionallySizedBox(
                        alignment: rtl
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        widthFactor: v.clamp(0, 1.2),
                        child: ColoredBox(color: k.primary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// `.au-stack`: the answers so far as chips (2 px ink edge, a 2 px hard shadow; every other one the
/// highlight); the newest drops in (from −14 px, turned −3°, 420 ms).
class StepsStack extends StatefulWidget {
  const StepsStack({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  State<StepsStack> createState() => _StepsStackState();
}

class _StepsStackState extends State<StepsStack>
    with SingleTickerProviderStateMixin {
  late final Ticker _t = createTicker((d) {
    _ms = d.inMicroseconds / 1000;
    if (_ms > 420) _t.stop();
    setState(() {});
  });
  double _ms = 1e9;
  static final AuSpringCurve _snappy = AuSpringCurve(700, .9);

  @override
  void initState() {
    super.initState();
    if (!widget.c.calmMotion && widget.c.history.isNotEmpty) {
      _ms = 0;
      _t.start();
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, l = widget.look, k = l.k;
    final a = (c.vals['_answers'] as Map<String, Object?>?) ?? c.vals;
    final interests = (a['interests'] as List?) ?? const [];
    final name = (a['name'] as String?) ?? '';
    final handle = (a['handle'] as String?) ?? '';
    final bday = (a['birthday'] as String?) ?? '';
    final chips = [
      if (name.isNotEmpty) name,
      if (handle.isNotEmpty) '@$handle',
      if (bday.isNotEmpty)
        'Born ${bday.length > 4 ? bday.substring(bday.length - 4) : bday}',
      if (interests.isNotEmpty)
        '${interests.length} interest${interests.length > 1 ? 's' : ''}',
    ];
    if (chips.isEmpty) return const SizedBox(width: double.infinity);
    final st = l.text(14 * l.s, weight: 600, color: k.ink, height: 1.2);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, x) in chips.indexed)
            Builder(
              builder: (context) {
                Widget chip = AuBox(
                  radius: BorderRadius.circular(999),
                  color: i.isOdd ? k.hl : k.bg,
                  border: 2,
                  borderColor: k.ink,
                  shadows: [
                    BoxShadow(color: k.ink, offset: const Offset(2, 2)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Text(x, style: st),
                  ),
                );
                if (i == chips.length - 1 && _ms < 420) {
                  final p = _snappy.transform(auClamp(_ms / 420, 0, 1));
                  chip = Opacity(
                    opacity: p.clamp(0, 1),
                    child: Transform.translate(
                      offset: Offset(0, -14 * (1 - p)),
                      child: Transform.rotate(
                        angle: -3 * (1 - p) * 3.14159265 / 180,
                        child: chip,
                      ),
                    ),
                  );
                }
                return chip;
              },
            ),
        ],
      ),
    );
  }
}

/// `.au-sugs`: three free names under a taken one (2 px ink edge, radius 12); a tap fills it in.
class StepsSugs extends StatelessWidget {
  const StepsSugs({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  Widget build(BuildContext context) {
    final sugs = (c.vals['sugs'] as List?)?.cast<String>() ?? const [];
    // `.au-sugs` is there when empty too: its 12 px margin stays
    if (sugs.isEmpty) {
      return const SizedBox(width: double.infinity, height: 12);
    }
    final l = look, k = l.k;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final x in sugs)
            GestureDetector(
              onTap: () => c.fields['handle']?.ctl.text = x,
              child: AuBox(
                radius: BorderRadius.circular(12),
                color: k.bg,
                border: 2,
                borderColor: k.ink,
                child: SizedBox(
                  height: 44,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        '@$x',
                        style: l.text(15 * l.s, weight: 600, height: 1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// `.au-chips`: the app's categories (and two of the kit's) as pressable chips (3 px hard shadow);
/// on: the primary. Nothing picked shakes the row (0 −6 5 −3 0 px, 320 ms).
class StepsChips extends StatefulWidget {
  const StepsChips({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  @override
  State<StepsChips> createState() => _StepsChipsState();
}

class _StepsChipsState extends State<StepsChips>
    with SingleTickerProviderStateMixin {
  late final Ticker _t = createTicker((d) {
    _ms = d.inMicroseconds / 1000;
    if (_ms > 320) _t.stop();
    setState(() {});
  });
  double _ms = 1e9;
  late int _shake = (widget.c.vals['chipsShake'] as int?) ?? 0;

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, l = widget.look, k = l.k;
    final now = (c.vals['chipsShake'] as int?) ?? 0;
    if (now != _shake) {
      _shake = now;
      if (!c.reduced) {
        _ms = 0;
        _t
          ..stop()
          ..start();
      }
    }
    final cats = [
      ...(c.app.categories.isEmpty
          ? const ['News', 'Ideas', 'Guides', 'Deals']
          : c.app.categories),
      'Weekly picks',
      'Behind the scenes',
    ];
    final on = ((c.vals['interests'] as List?) ?? const []).cast<String>();
    var dx = 0.0;
    if (_ms < 320) {
      const v = [0.0, -6, 5, -3, 0];
      final x = _ms / 320 * 4, i = x.floor().clamp(0, 3);
      dx = v[i] + (v[i + 1] - v[i]) * (x - i);
    }
    return Transform.translate(
      offset: Offset(dx, 0),
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final x in cats)
              Semantics(
                button: true,
                toggled: on.contains(x),
                child: GestureDetector(
                  onTap: () {
                    final l2 = {...on};
                    on.contains(x) ? l2.remove(x) : l2.add(x);
                    c.vals['interests'] = l2.toList();
                    c.notify();
                  },
                  child: AuBox(
                    radius: BorderRadius.circular(999),
                    color: on.contains(x) ? k.primary : k.bg,
                    border: 2,
                    borderColor: k.ink,
                    shadows: [
                      BoxShadow(color: k.ink, offset: const Offset(3, 3)),
                    ],
                    child: SizedBox(
                      height: 44,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Center(
                          widthFactor: 1,
                          child: Text(
                            x,
                            style: l.text(
                              15 * l.s,
                              weight: 600,
                              color: on.contains(x) ? k.onPrimary : k.ink,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// steps' ghost button: the page's colour, 2 px ink edge, a 4 px hard shadow.
class StepsGhost extends StatelessWidget {
  const StepsGhost({
    super.key,
    required this.look,
    required this.label,
    required this.onTap,
  });
  final AuLook look;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) =>
      AuGhostButton(look: look, label: label, onTap: onTap);
}
