// heroes/motifs/auto.js and auto-2.js: the auto scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/auto/ (kit.dart: the shared helpers; util.dart: SVG extras),
// each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'auto/ignition.dart';
import 'auto/port.dart';
import 'auto/reveal.dart';
import 'auto/totem.dart';
import 'auto/wash.dart';
import 'auto/wheel.dart';

void registerAutoScenes() {
  kAuMotifs['auto-ignition'] = const AutoIgnitionHero();
  kAuMotifs['auto-port'] = const AutoPortHero();
  kAuMotifs['auto-reveal'] = const AutoRevealHero();
  kAuMotifs['auto-wash'] = const AutoWashHero();
  kAuMotifs['auto-totem'] = const AutoTotemHero();
  kAuMotifs['auto-wheel'] = const AutoWheelHero();
}
