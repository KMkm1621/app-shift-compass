// heroes/motifs/homeservices.js and homeservices-2.js: the home-services scenes as CustomPainters (PORTING.md, the scene recipe).
// One hero class per scene under heroes/homeservices/, each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'homeservices/lawn.dart';
import 'homeservices/line.dart';
import 'homeservices/tap.dart';
import 'homeservices/van.dart';
import 'homeservices/vanity.dart';
import 'homeservices/window.dart';

void registerHomeservicesScenes() {
  kAuMotifs['homeservices-window'] = const HomeservicesWindowHero();
  kAuMotifs['homeservices-tap'] = const HomeservicesTapHero();
  kAuMotifs['homeservices-vanity'] = const HomeservicesVanityHero();
  kAuMotifs['homeservices-van'] = const HomeservicesVanHero();
  kAuMotifs['homeservices-lawn'] = const HomeservicesLawnHero();
  kAuMotifs['homeservices-line'] = const HomeservicesLineHero();
}
