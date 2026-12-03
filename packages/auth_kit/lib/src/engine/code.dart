import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'box.dart';
import 'controller.dart';
import 'css.dart';
import 'fonts.dart';
import 'icons.dart';
import 'look.dart';
import 'motion.dart';

/// The 6-digit code (engine.js `code()`, `.au-code`): six cells over one
/// hidden field (one-time-code autofill, paste), a single focus ring that
/// glides from cell to cell, new digits dropping in, a wrong code shaking once
/// and clearing right to left, and on success the six cells closing up into
/// one pill with a check landing on its corner.
class AuCode extends StatefulWidget {
  const AuCode({
    super.key,
    required this.c,
    required this.look,
    required this.code,
  });
  final AuthController c;
  final AuLook look;
  final AuCodeState code;
  @override
  State<AuCode> createState() => _AuCodeState();
}

class _AuCodeState extends State<AuCode> with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => setState(() {}));
  final Stopwatch _sw = Stopwatch()..start();
  double _wrongAt = -9999, _okAt = -9999;
  int _wrongTick = 0;
  String _prevState = '';
  final List<double> _digitAt = List.filled(6, -9999);
  String _prev = '';

  AuCodeState get code => widget.code;
  bool get calm => widget.c.calmMotion;
  double get now => _sw.elapsedMilliseconds.toDouble();

  @override
  void initState() {
    super.initState();
    _wrongTick = code.wrongTick;
    _prevState = code.state;
    _prev = code.ctl.text;
    code.ctl.addListener(_onText);
    code.focus.addListener(_r);
  }

  void _r() {
    if (mounted) setState(() {});
  }

  void _onText() {
    final v = code.ctl.text;
    if (!calm) {
      // new digits drop in; several at once (paste, SMS) cascade 40 ms apart
      for (var i = 0; i < math.min(6, v.length); i++) {
        if (i >= _prev.length) {
          _digitAt[i] = now + math.max(0, i - _prev.length) * 40;
        }
      }
      _run(400);
    }
    _prev = v;
    _r();
  }

  void _run(double ms) {
    if (calm) return;
    if (!_ticker.isActive) _ticker.start();
    Future.delayed(Duration(milliseconds: ms.round() + 50), () {
      if (mounted &&
          _ticker.isActive &&
          now - _wrongAt > 900 &&
          now - _okAt > 700 &&
          _digitAt.every((t) => now - t > 300)) {
        _ticker.stop();
      }
    });
  }

  @override
  void didUpdateWidget(AuCode o) {
    super.didUpdateWidget(o);
    if (code.wrongTick != _wrongTick) {
      _wrongTick = code.wrongTick;
      _wrongAt = now;
      _run(800);
    }
    if (code.state == 'ok' && _prevState != 'ok') {
      _okAt = now;
      _run(700);
    }
    _prevState = code.state;
  }

  @override
  void dispose() {
    code.ctl.removeListener(_onText);
    code.focus.removeListener(_r);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.look, k = l.k;
    final v = code.ctl.text;
    final focus = code.focused;
    final st = code.state;
    final at = math.min(v.length, 5);
    final keys = widget.c.fam.ownKeys;
    // keypad: taller cells, bigger digits, the ring always on (the keys type here)
    final h = keys ? 64.0 : l.codeH;
    final cs = l.ax.code; // box · underline · pill · filled
    final r = cs == 'pill'
        ? 999.0
        : cs == 'underline'
        ? 0.0
        : l.codeR;
    final ringOn = (focus || keys) && st == '';
    final tOk = calm ? 1e9 : now - _okAt, tWrong = calm ? 1e9 : now - _wrongAt;
    final merge = st == 'ok'
        ? kAuEase.transform(auClamp(tOk / 360, 0, 1))
        : 0.0;
    final gap = 8 * (1 - merge);
    final digit = l.clean
        ? AuFonts.text(
            size: 24 * l.s,
            weight: 600,
            color: st == 'ok' ? l.ok : l.ink,
            height: 1,
            features: AuFonts.tabular,
          )
        : AuFonts.display(
            l.ax.type,
            size: (keys ? 28 : 24) * l.s,
            weight: 600,
            color: st == 'ok' ? l.ok : l.ink,
            height: 1,
          );
    // the shake: one damped shake (320 ms)
    var dx = 0.0;
    if (tWrong < 320) {
      const ks = [0.0, -6, 5, -3.5, 2, -1, 0];
      final p = kAuEase.transform(tWrong / 320) * (ks.length - 1);
      final i = p.floor().clamp(0, ks.length - 2);
      dx = ks[i] + (ks[i + 1] - ks[i]) * (p - i);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.translate(
            offset: Offset(dx, 0),
            child: LayoutBuilder(
              builder: (context, box) {
                final w = box.maxWidth;
                final cw = (w - 5 * gap) / 6;
                Widget cell(int i) {
                  final has = i < v.length;
                  final atCell =
                      focus && !keys && i == at && v.length < 6 && st == '';
                  final edge = st == 'error'
                      ? k.error
                      : st == 'ok'
                      ? l.ok
                      : atCell && l.clean
                      ? k.primary
                      : l.edge;
                  final first = i == 0, last = i == 5;
                  final rc = math.min(r, cw / 2);
                  final rr = BorderRadius.horizontal(
                    left: Radius.circular(first ? rc : rc * (1 - merge)),
                    right: Radius.circular(last ? rc : rc * (1 - merge)),
                  );
                  // underline: a 2 px line under each cell; filled: the well with a 2 px line
                  final under = cs == 'underline' && st == '',
                      well = cs == 'filled';
                  final deepKeys = keys && l.deep;
                  // digits drop in (translateY −10 → 0, scale .7 → 1, 260 ms); a wrong code fades them right to left
                  final ta = calm ? 1e9 : now - _digitAt[i];
                  final dIn = AuSpringCurve.snappy.transform(
                    auClamp(ta / 260, 0, 1),
                  );
                  var op = has
                      ? (ta < 0 ? 0.0 : auClamp(ta / 260 * 3, 0, 1))
                      : 0.0;
                  var sc = has ? .7 + .3 * dIn : 1.0;
                  final dy = has ? -10 * (1 - dIn) : 6.0;
                  if (st == 'error' && tWrong < 900 && has) {
                    final tf = auClamp(
                      (tWrong - 360 - (5 - i) * 40) / 140,
                      0,
                      1,
                    );
                    op *= 1 - tf;
                    sc *= 1 - .3 * tf;
                  }
                  return SizedBox(
                    width: cw,
                    height: h,
                    child: AuBox(
                      radius: rr,
                      color: deepKeys
                          ? null
                          : l.clean
                          ? const Color(0xFFFFFFFF)
                          : well
                          ? k.well
                          : under
                          ? null
                          : k.bg,
                      gradient: deepKeys
                          ? const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Color.fromRGBO(255, 255, 255, .08),
                                Color.fromRGBO(255, 255, 255, .03),
                              ],
                            )
                          : null,
                      insets: [
                        if (deepKeys)
                          const AuInset(
                            Color.fromRGBO(255, 255, 255, .1),
                            dy: 1,
                          ),
                      ],
                      insetEdge: deepKeys ? 1 : null,
                      bottom: (under || (well && st == '')) ? 2 : 0,
                      bottomColor: edge,
                      shadows: [
                        if (l.clean && st != 'ok' && st != 'error')
                          AuLook.cleanShadow,
                        if (l.clean && atCell)
                          auRing(3, cmix(k.primary, .18, kTransparent)),
                      ],
                      border: under || (well && st == '')
                          ? 0
                          : cssBorderWidth(context, 1),
                      borderColor: edge,
                      child: Center(
                        child: Opacity(
                          opacity: op,
                          child: Transform.translate(
                            offset: Offset(0, dy),
                            child: Transform.scale(
                              scale: sc,
                              child: Text(has ? v[i] : '0', style: digit),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }

                // the single focus ring, gliding (300 ms, Splash SPRING.snappy)
                final ringX = at * (cw + gap);
                final ring = AuTween(
                  target: ringX,
                  duration: calm
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  curve: AuSpringCurve.snappy,
                  builder: (context, x, child) => Positioned(
                    left: x,
                    top: 0,
                    width: cw,
                    height: h,
                    child: child!,
                  ),
                  child: IgnorePointer(
                    child: AuTween(
                      target: ringOn ? 1 : 0,
                      duration: calm ? Duration.zero : kAuQuick,
                      builder: (context, o, child) =>
                          Opacity(opacity: o, child: child),
                      child: cs == 'underline'
                          ? Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(height: 3, color: k.accent),
                            )
                          : AuBox(
                              radius: BorderRadius.circular(
                                math.min(r, cw / 2),
                              ),
                              shadows: [
                                auRing(4, cmix(k.accent, .16, kTransparent)),
                              ],
                              border: 2,
                              borderColor: k.accent,
                            ),
                    ),
                  ),
                );
                final caret = focus && v.length < 6 && st == ''
                    ? Positioned(
                        left: at * (cw + gap) + cw / 2 - 1,
                        top: (h - 26) / 2,
                        child: Opacity(
                          opacity: calm || (now ~/ 500).isEven ? 1 : 0,
                          child: Container(
                            width: 2,
                            height: 26,
                            decoration: BoxDecoration(
                              color: k.accent,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        ),
                      )
                    : null;
                final okBadge = AuTween(
                  target: st == 'ok' ? 1 : 0,
                  duration: calm
                      ? Duration.zero
                      : const Duration(milliseconds: 360),
                  builder: (context, p, _) {
                    final pd = calm ? p : auClamp((tOk - 260) / 360, 0, 1);
                    final pp = st == 'ok' ? kAuEase.transform(pd) : 0.0;
                    if (pp <= 0) return const SizedBox.shrink();
                    return Opacity(
                      opacity:
                          auClamp((tOk - 260) / 200, 0, 1) * (calm ? 0 : 1) +
                          (calm ? 1 : 0),
                      child: Transform.scale(
                        scale: .6 + .4 * pp,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: l.ok,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: AuStroke(
                              AuIcons.checkD,
                              // the deep tone's success stays in the light (a dark tick on it)
                              color: l.deep
                                  ? const Color(0xFF1D1400)
                                  : const Color(0xFFFFFFFF),
                              size: 16,
                              width: 2.6,
                              draw: calm
                                  ? 1
                                  : kAuEase.transform(
                                      auClamp((tOk - 380) / 280, 0, 1),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AuBox(
                      radius: BorderRadius.circular(r),
                      shadows: [
                        if (st == 'ok')
                          auRing(6 * merge, cmix(l.ok, .12, kTransparent)),
                      ],
                      child: Row(
                        children: [
                          for (var i = 0; i < 6; i++) ...[
                            if (i > 0) SizedBox(width: gap),
                            cell(i),
                          ],
                        ],
                      ),
                    ),
                    if (merge > 0)
                      for (var i = 1; i < 6; i++)
                        Positioned(
                          left: i * (cw + gap) - .5,
                          top: 1,
                          width: 1,
                          height: h - 2,
                          child: ColoredBox(
                            color: l.clean ? const Color(0xFFFFFFFF) : k.bg,
                          ),
                        ),
                    ring,
                    if (!keys) ?caret,
                    Positioned(right: -9, top: -11, child: okBadge),
                    // the hidden field the cells show (one-time-code autofill, paste); a tap on the cells focuses it
                    Positioned.fill(
                      child: GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: keys ? null : code.focus.requestFocus,
                        child: Opacity(
                          opacity: 0,
                          child: EditableText(
                            controller: code.ctl,
                            focusNode: code.focus,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Color(0x00000000),
                            ),
                            cursorColor: const Color(0x00000000),
                            backgroundCursorColor: const Color(0x00000000),
                            keyboardType: keys
                                ? TextInputType.none
                                : TextInputType.number,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(6),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 20),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  code.msg,
                  style: l.text(
                    14 * l.s,
                    weight: 500,
                    color: k.error,
                    height: 1.375,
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
