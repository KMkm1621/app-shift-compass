// heroes/motifs/travel.js and travel-2.js: the travel scenes as CustomPainters (PORTING.md, the
// scene recipe), one file per scene under travel/, registered below by motif id.
import '../engine/hero.dart';
import 'travel/bay.dart';
import 'travel/pack.dart';
import 'travel/platform.dart';
import 'travel/ride.dart';
import 'travel/stamps.dart';
import 'travel/window.dart';

void registerTravelScenes() {
  kAuMotifs['travel-window'] = const TravelWindowHero();
  kAuMotifs['travel-ride'] = const TravelRideHero();
  kAuMotifs['travel-pack'] = const TravelPackHero();
  kAuMotifs['travel-platform'] = const TravelPlatformHero();
  kAuMotifs['travel-bay'] = const TravelBayHero();
  kAuMotifs['travel-stamps'] = const TravelStampsHero();
}
