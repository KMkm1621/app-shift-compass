import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'blocks.dart';
import 'box.dart';
import 'button.dart';
import 'controller.dart';
import 'css.dart';
import 'fonts.dart';
import 'icons.dart';
import 'look.dart';
import 'model.dart';
import 'motion.dart';
import 'screens.dart';
import 'std.dart';

// K. Keypad (engine.js `FAMILIES.keypad`, `keypad()`, `pin()`, `padWith()`; auth.css "Family:
// keypad"; craft.css's deep keypad): the number, the code and the PIN typed on the screen's own keys,
// pinned at the foot; no system keyboard.

extension AuKeypadBuild on AuBuild {
  /// The pinned foot (`padWith`): an optional main button (with its notice), then the keys.
  AuBlock padWith([String? label, bool notice = false]) => AuBlock(
    AuPadFoot(c: c, look: look, label: label, notice: notice, b: btn),
    enter: false,
    pinned: true,
  );

  /// The PIN (`pin()`): four dots over the keys' field.
  AuBlock pinDots(String label) =>
      AuBlock(AuPinView(c: c, look: look, label: label));
}

final Map<String, AuScreenBuilder> kKeypadScreens = {
  'phone': (b) => [
    b.logo(),
    b.head('Your number', AuWords.phoneSub),
    b.alert(),
    b.form(),
    b.padWith(AuWords.phoneCta, true),
  ],
  'verify': (b) {
    final p = (b.c.vals['phone'] as String?) ?? '';
    return [
      b.head(
        AuWords.verifyTitle,
        AuWords.verifySub(
          '${b.c.dial} ${auFmtPhone(p.isEmpty ? kSample['phone']! : p, b.c.dial)}',
        ),
      ),
      b.code(),
      b.resend('phone', 'Change number'),
      b.padWith(),
    ];
  },
  'pin': (b) => [
    b.head('Create a PIN', "You'll use it to open ${b.brand}."),
    b.pinDots('New 4-digit PIN'),
    b.padWith(),
  ],
  'pin2': (b) => [
    b.head('Enter it again', 'Just to make sure.'),
    b.pinDots('Repeat your 4-digit PIN'),
    b.padWith(),
  ],
  'done': kStdScreens['done']!,
};

/// `.au-padfoot`: the button (margin 0 0 10; its notice 8 under it, 14 px) and the keys.
class AuPadFoot extends StatelessWidget {
  const AuPadFoot({
    super.key,
    required this.c,
    required this.look,
    required this.b,
    this.label,
    this.notice = false,
  });
  final AuthController c;
  final AuLook look;
  final AuButtonState b;
  final String? label;
  final bool notice;
  @override
  Widget build(BuildContext context) {
    final l = look;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                AuMainButton(
                  c: c,
                  look: l,
                  label: label!,
                  b: b,
                  submit: true,
                  onTap: c.submit,
                ),
                if (notice)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: AuNotice(
                      look: l,
                      lead: 'By continuing, you agree to the ',
                      top: 8,
                    ),
                  ),
              ],
            ),
          ),
        AuKeys(c: c, look: l),
      ],
    );
  }
}

/// The screen's own keys (`.au-keys`): 1–9, 0 and delete; 50 px (small 46), 8 apart, 12 across.
/// (The 4 px more each key had came from the old `.au-key` setup-key rule, fixed in the HTML.)
class AuKeys extends StatelessWidget {
  const AuKeys({super.key, required this.c, required this.look});
  final AuthController c;
  final AuLook look;
  static const _del = [
    ('M9 6h10a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2H9l-6-6z', 2.0, 1.0, false),
    ('M12 10l4 4m0-4-4 4', 2.0, 1.0, false),
  ];
  @override
  Widget build(BuildContext context) {
    final l = look;
    final keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del'];
    return Semantics(
      label: 'Number keys',
      container: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var r = 0; r < 4; r++) ...[
            if (r > 0) const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _AuKey(c: c, look: l, k: keys[r * 3 + i], del: _del),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AuKey extends StatefulWidget {
  const _AuKey({
    required this.c,
    required this.look,
    required this.k,
    required this.del,
  });
  final AuthController c;
  final AuLook look;
  final String k;
  final List<AuIconPart> del;
  @override
  State<_AuKey> createState() => _AuKeyState();
}

class _AuKeyState extends State<_AuKey> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = l.k, key = widget.k;
    final h = l.small ? 46.0 : 50.0;
    if (key.isEmpty) return SizedBox(height: h);
    final deep = l.deep;
    final face = key == 'del'
        ? AuIcon(widget.del, color: l.ink, size: 26)
        : Text(
            key,
            style: AuFonts.display(
              l.titleType,
              size: 26 * l.s,
              weight: 500,
              color: l.ink,
              height: 1,
              features: AuFonts.tabular,
            ),
          );
    final box = AuBox(
      radius: BorderRadius.circular(16),
      color: _down
          ? (deep
                ? cmix(k.glow, .22, const Color.fromRGBO(255, 255, 255, .06))
                : k.well)
          : null,
      gradient: deep && !_down
          ? const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.fromRGBO(255, 255, 255, .09),
                Color.fromRGBO(255, 255, 255, .035),
              ],
            )
          : null,
      clipShadows: deep,
      shadows: [
        if (deep)
          cssShadow(0, 8, 18, const Color.fromRGBO(22, 8, 44, .6), spread: -12),
      ],
      insets: [
        if (deep) const AuInset(Color.fromRGBO(255, 255, 255, .12), dy: 1),
      ],
      child: SizedBox(
        height: h,
        child: Center(child: face),
      ),
    );
    return Semantics(
      button: true,
      label: key == 'del' ? 'Delete' : key,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: () => widget.c.key(key),
        child: AnimatedScale(
          scale: _down ? .94 : 1,
          duration: widget.c.calmMotion
              ? Duration.zero
              : const Duration(milliseconds: 120),
          curve: kAuEase,
          child: box,
        ),
      ),
    );
  }
}

/// The PIN (`.au-pin-wrap`): four 18 px dots 22 apart (filled in ink as the keys type, each popping
/// in), red and shaking when the two PINs differ; the message under them.
class AuPinView extends StatefulWidget {
  const AuPinView({
    super.key,
    required this.c,
    required this.look,
    required this.label,
  });
  final AuthController c;
  final AuLook look;
  final String label;
  @override
  State<AuPinView> createState() => _AuPinViewState();
}

class _AuPinViewState extends State<AuPinView>
    with SingleTickerProviderStateMixin {
  late final Ticker _t = createTicker((_) {
    if (_sw.elapsedMilliseconds - _last > 500) _t.stop();
    setState(() {});
  });
  final Stopwatch _sw = Stopwatch()..start();
  int _last = -9999, _wrongAt = -9999, _tick = 0;
  final List<int> _popAt = List.filled(4, -9999);
  int _len = 0;
  AuPinState? get p => widget.c.pin;

  @override
  void initState() {
    super.initState();
    _tick = p?.wrongTick ?? 0;
    _len = p?.ctl.text.length ?? 0;
    p?.ctl.addListener(_on);
  }

  void _on() {
    final n = p!.ctl.text.length;
    if (!widget.c.calmMotion) {
      for (var i = _len; i < n && i < 4; i++) {
        _popAt[i] = _sw.elapsedMilliseconds;
      }
      _kick();
    }
    _len = n;
    if (mounted) setState(() {});
  }

  void _kick() {
    _last = _sw.elapsedMilliseconds;
    if (!_t.isActive) _t.start();
  }

  @override
  void didUpdateWidget(AuPinView o) {
    super.didUpdateWidget(o);
    if (p != null && p!.wrongTick != _tick) {
      _tick = p!.wrongTick;
      if (!widget.c.calmMotion) {
        _wrongAt = _sw.elapsedMilliseconds;
        _kick();
      }
    }
  }

  @override
  void dispose() {
    p?.ctl.removeListener(_on);
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = l.k;
    final st = p?.state ?? '', v = p?.ctl.text ?? '';
    final now = _sw.elapsedMilliseconds;
    // the shake: 0 −8 7 −5 3 −1 0 over 360 ms
    var dx = 0.0;
    final tw = now - _wrongAt;
    if (tw < 360) {
      const ks = [0.0, -8, 7, -5, 3, -1, 0];
      final q = kAuEase.transform(tw / 360) * (ks.length - 1);
      final i = q.floor().clamp(0, ks.length - 2);
      dx = ks[i] + (ks[i + 1] - ks[i]) * (q - i);
    }
    Widget dot(int i) {
      final on = i < v.length;
      final tp = now - _popAt[i];
      var sc = 1.0;
      if (on && tp < 240) {
        final x = kAuEase.transform(tp / 240);
        sc = x < .5 ? .4 + (1.18 - .4) * x / .5 : 1.18 - .18 * (x - .5) / .5;
      }
      return Transform.scale(
        scale: sc,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: on ? l.ink : null,
            shape: BoxShape.circle,
            border: Border.all(
              color: st == 'error' ? k.error : (on ? l.ink : l.edge),
              width: 2,
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: widget.label,
      value: '${v.length} of 4',
      child: Column(
        crossAxisAlignment: l.center
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.translate(
            offset: Offset(dx, 0),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(2, 18, 2, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 22),
                    dot(i),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 20),
              child: Text(
                p?.msg ?? '',
                style: l.text(
                  14 * l.s,
                  weight: 500,
                  color: k.error,
                  height: 1.375,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// craft.css's deep keypad page: the brand's light pools behind the number and at the foot; on an
/// error (not offline) a red light warms the top.
class AuKeypadPage extends StatelessWidget {
  const AuKeypadPage({super.key, required this.c});
  final AuthController c;
  @override
  Widget build(BuildContext context) {
    final k = c.colors;
    final err = c.heroErr != null && c.heroErr != 'offline';
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: k.bg),
        const AuRadial(
          colors: [
            Color.fromRGBO(255, 255, 255, .05),
            Color.fromRGBO(255, 255, 255, 0),
          ],
          stops: [0, .7],
          at: Offset(.5, 0),
          size: Size(1.2, .6),
        ),
        AuRadial(
          colors: [cmix(k.glow, .10, kTransparent), kTransparent],
          stops: const [0, .7],
          at: const Offset(.5, 1),
          size: const Size(.9, .4),
        ),
        AuRadial(
          colors: [cmix(k.glow, .22, kTransparent), kTransparent],
          stops: const [0, .74],
          at: const Offset(.3, .3),
          size: const Size(.7, .22),
        ),
        AuTween(
          target: err ? 1 : 0,
          duration: c.calmMotion
              ? Duration.zero
              : const Duration(milliseconds: 260),
          builder: (context, v, child) => v == 0
              ? const SizedBox.shrink()
              : Opacity(opacity: v, child: child),
          child: AuRadial(
            colors: [cmix(k.error, .55, kTransparent), kTransparent],
            stops: const [0, .7],
            at: const Offset(.5, .18),
            size: const Size(.7, .4),
          ),
        ),
      ],
    );
  }
}
