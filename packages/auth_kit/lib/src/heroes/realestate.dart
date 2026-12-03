// heroes/motifs/realestate.js and realestate-2.js: the realestate scenes as CustomPainters (PORTING.md, the scene recipe).
// One hero class per scene under heroes/realestate/, each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'realestate/board.dart';
import 'realestate/buzzer.dart';
import 'realestate/dollhouse.dart';
import 'realestate/door.dart';
import 'realestate/keys.dart';
import 'realestate/plan.dart';

void registerRealestateScenes() {
  kAuMotifs['realestate-plan'] = const RealestatePlanHero();
  kAuMotifs['realestate-door'] = const RealestateDoorHero();
  kAuMotifs['realestate-board'] = const RealestateBoardHero();
  kAuMotifs['realestate-keys'] = const RealestateKeysHero();
  kAuMotifs['realestate-buzzer'] = const RealestateBuzzerHero();
  kAuMotifs['realestate-dollhouse'] = const RealestateDollhouseHero();
}
