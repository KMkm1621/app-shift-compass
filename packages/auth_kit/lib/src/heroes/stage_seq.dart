import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../engine/controller.dart';
import 'stage_seq.g.dart';

/// A pre-rendered 3D sequence's size: [frames] frames of [w] × [h] (img/3d/seq/index.js `AU_SEQ`).
/// Every synced sequence is listed in [kAuSeqs] (`tool/sync-seq.sh` writes it).
@immutable
class AuSeqMeta {
  const AuSeqMeta(this.frames, this.w, this.h);
  final int frames;
  final double w, h;
  double get aspect => w / h;
}

/// Loads the kit's own assets (3D frames, photos) and counts what is still loading, so a preview
/// can say it is ready only once every picture is in ([settled]).
abstract final class AuAssets {
  static int _pending = 0;
  static Completer<void>? _idle;
  static final ValueNotifier<int> loaded = ValueNotifier(0);

  /// Where the kit's assets are: the app's bundle (when it lists them) or this package's.
  static final Map<String, String> _prefix = {};

  static Future<ui.Image> image(String path) async {
    _pending++;
    try {
      ByteData? data;
      final known = _prefix[path.split('/').take(3).join('/')];
      for (final p in [?known, '', 'packages/auth_kit/']) {
        try {
          data = await rootBundle.load('$p$path');
          _prefix[path.split('/').take(3).join('/')] = p;
          break;
        } catch (_) {}
      }
      if (data == null) {
        throw FlutterError('auth_kit: $path is not in the bundle');
      }
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final f = await codec.getNextFrame();
      codec.dispose();
      return f.image;
    } finally {
      _pending--;
      loaded.value++;
      if (_pending == 0) {
        _idle?.complete();
        _idle = null;
      }
    }
  }

  /// Counts [f] as loading until it completes (a sampled mark, a decoded picture).
  static Future<T> track<T>(Future<T> f) {
    _pending++;
    return f.whenComplete(() {
      _pending--;
      loaded.value++;
      if (_pending == 0) {
        _idle?.complete();
        _idle = null;
      }
    });
  }

  /// Completes when nothing is loading (at once when nothing is).
  static Future<void> settled() {
    if (_pending == 0) return Future.value();
    return (_idle ??= Completer<void>()).future;
  }
}

/// The decoded frames of the sequences on screen, decoded as the hero reaches them (the onboarding
/// kit's `OnbSeqCache`, frame by frame: a lossless 3D frame is ~3 MB decoded); [evict] frees them
/// when the last screen that plays them goes.
abstract final class AuSeqCache {
  static final Map<String, List<ui.Image?>> _frames = {};
  static final Map<String, Set<int>> _asked = {};
  static final Map<String, int> _users = {};

  /// Asset path of frame [i] (`assets/seq/<name>/fNNN.webp`).
  static String key(String name, int i) =>
      'assets/seq/$name/f${i.toString().padLeft(3, '0')}.webp';

  static void use(String name) => _users[name] = (_users[name] ?? 0) + 1;

  /// Decodes frame [i] of [name] (no-op when it is in or on its way).
  static void want(String name, int i) {
    final meta = kAuSeqs[name];
    if (meta == null) return;
    i = i.clamp(0, meta.frames - 1);
    final list = _frames[name] ??= List<ui.Image?>.filled(meta.frames, null);
    if (!(_asked[name] ??= {}).add(i)) return;
    AuAssets.image(key(name, i)).then((img) {
      if (identical(_frames[name], list)) {
        list[i] = img;
      } else {
        img.dispose();
      }
    }, onError: (_) {});
  }

  /// Decodes every frame of [name].
  static void wantAll(String name) {
    final n = kAuSeqs[name]?.frames ?? 0;
    for (var i = 0; i < n; i++) {
      want(name, i);
    }
  }

  static void evict(String name) {
    final u = (_users[name] ?? 1) - 1;
    _users[name] = u;
    if (u > 0) return;
    _users.remove(name);
    _asked.remove(name);
    for (final f in _frames.remove(name) ?? const <ui.Image?>[]) {
      f?.dispose();
    }
  }

  /// Frame [i], or the nearest decoded one while it loads.
  static ui.Image? frame(String name, int i) {
    final l = _frames[name];
    if (l == null || l.isEmpty) return null;
    i = i.clamp(0, l.length - 1);
    for (var d = 0; d < l.length; d++) {
      if (i - d >= 0 && l[i - d] != null) return l[i - d];
      if (i + d < l.length && l[i + d] != null) return l[i + d];
    }
    return null;
  }
}

/// How the 3D hero answers an error (engine.js `rattle`): a kick to the spring's velocity.
const Map<String, double> kAuSeqKick = {
  'invalid': -1.6,
  'wrong': -5,
  'code': -4.2,
  'locked': -6,
  'failed': -3,
  'offline': 0,
};

/// engine.js `hero(c)` for a 3D sequence: frame round(q × (n − 1)) of [name], on a critically
/// damped spring towards [AuthController.heroTarget] (k 90); a keystroke moves it on the very next
/// frame (at most 2 frames, then the spring). The box is `.au-seq`: the hero box's height, the
/// sequence's aspect, at most [maxWidth] of the box's width (the frame fills it, as the sprite's
/// `background-size` does). [builder] wraps the frame (breathing, rattle, light).
class AuSeqHero extends StatefulWidget {
  const AuSeqHero({
    super.key,
    required this.c,
    required this.name,
    this.maxWidth = .92,
    this.shiftX = 0,
    this.decorate,
  });
  final AuthController c;
  final String name;

  /// `.au-seq { max-width }` (stage2: 86 %).
  final double maxWidth;

  /// `translateX(…%)` of the frame's own width (stage2's payoff: 9 %).
  final double shiftX;

  /// Wraps the drawn frame (its filters: the red light, offline's grey).
  final Widget Function(Widget frame)? decorate;

  @override
  State<AuSeqHero> createState() => AuSeqHeroState();
}

class AuSeqHeroState extends State<AuSeqHero>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  double q = 0, vq = 0, target = 0;
  Duration? _last;
  int _errTick = 0;

  AuthController get c => widget.c;
  bool get calm => c.still || c.reduced;
  int get frames => kAuSeqs[widget.name]?.frames ?? 1;

  @override
  void initState() {
    super.initState();
    AuSeqCache.use(widget.name);
    _errTick = c.heroErrTick;
    target = c.heroTarget();
    // a still shows its target at once (engine.js updateHero(!!opts.state)); live starts at 0
    q = calm ? target : 0;
    AuSeqCache.want(widget.name, _frameOf(q));
    AuAssets.loaded.addListener(_redraw);
    c.addListener(_update);
    _update();
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  int _frameOf(double x) => (x.clamp(0.0, 1.0) * (frames - 1)).round();

  void _update() {
    target = c.heroTarget();
    if (c.heroErrTick != _errTick) {
      _errTick = c.heroErrTick;
      // the object answers (rattle): a kick to the spring's velocity
      final v = kAuSeqKick[c.heroErr] ?? -1.2;
      if (!calm && c.heroErr != null && v != 0) {
        vq += v;
        _start();
      }
    }
    if (calm) {
      q = target;
      vq = 0;
      if (c.still) AuSeqCache.want(widget.name, _frameOf(q));
      _redraw();
      return;
    }
    final lim = 2 / math.max(1, frames - 1);
    final dq = ((target - q) * .4).clamp(-lim, lim);
    if (dq.abs() > 1e-4) {
      q += dq;
      vq = dq.sign * math.max(vq.abs(), dq.abs() * 8);
    }
    _start();
    _redraw();
  }

  void _start() {
    if (!_ticker.isActive) {
      _last = null;
      _ticker.start();
    }
  }

  void _tick(Duration now) {
    final dt = math.min(
      .05,
      _last == null ? 0.0 : (now - _last!).inMicroseconds / 1e6,
    );
    _last = now;
    const k = 90.0;
    final d = 2 * math.sqrt(k);
    vq += (-k * (q - target) - d * vq) * dt;
    q += vq * dt;
    if ((q - target).abs() < .001 && vq.abs() < .01) {
      q = target;
      vq = 0;
      _ticker.stop();
    }
    setState(() {});
  }

  @override
  void dispose() {
    c.removeListener(_update);
    AuAssets.loaded.removeListener(_redraw);
    _ticker.dispose();
    AuSeqCache.evict(widget.name);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meta = kAuSeqs[widget.name];
    if (meta == null) return const SizedBox.shrink();
    // frames are decoded as the hero needs them: where it is and every frame on its way to the
    // target (a still decodes only its own)
    final at = _frameOf(q), to = _frameOf(target);
    for (var i = math.min(at, to); i <= math.max(at, to); i++) {
      AuSeqCache.want(widget.name, i);
    }
    final img = AuSeqCache.frame(widget.name, at);
    return LayoutBuilder(
      builder: (context, box) {
        final h = box.maxHeight;
        final w = math.min(h * meta.aspect, box.maxWidth * widget.maxWidth);
        Widget frame = SizedBox(
          width: w,
          height: h,
          child: RawImage(
            image: img,
            fit: BoxFit.fill,
            filterQuality: FilterQuality.medium,
          ),
        );
        if (widget.decorate != null) frame = widget.decorate!(frame);
        if (widget.shiftX != 0) {
          frame = Transform.translate(
            offset: Offset(w * widget.shiftX, 0),
            child: frame,
          );
        }
        return Center(child: frame);
      },
    );
  }
}
