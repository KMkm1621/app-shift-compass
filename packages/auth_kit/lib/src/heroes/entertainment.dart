// heroes/motifs/entertainment.js and entertainment-2.js: the entertainment scenes as CustomPainters
// (PORTING.md, the scene recipe). One file per scene under heroes/entertainment/.
import '../engine/hero.dart';
import 'entertainment/camera.dart';
import 'entertainment/curtain.dart';
import 'entertainment/lanterns.dart';
import 'entertainment/panels.dart';
import 'entertainment/popcorn.dart';
import 'entertainment/tv.dart';

void registerEntertainmentScenes() {
  kAuMotifs['entertainment-curtain'] = const EntertainmentCurtainHero();
  // the burst's words are in the design's headline face (au-entertainment-panels: grotesk)
  kAuMotifs['entertainment-panels'] = const EntertainmentPanelsHero(
    type: 'grotesk',
  );
  kAuMotifs['entertainment-camera'] = const EntertainmentCameraHero();
  kAuMotifs['entertainment-tv'] = const EntertainmentTvHero();
  kAuMotifs['entertainment-popcorn'] = const EntertainmentPopcornHero();
  kAuMotifs['entertainment-lanterns'] = const EntertainmentLanternsHero();
}
