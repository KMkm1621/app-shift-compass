// heroes/motifs/sports.js and sports-2.js: the sports scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/sports/ (common.dart: small shared helpers; ../auto/kit.dart: the
// category kit), each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'sports/board.dart';
import 'sports/col.dart';
import 'sports/court.dart';
import 'sports/pack.dart';
import 'sports/putt.dart';
import 'sports/tifo.dart';

void registerSportsScenes() {
  kAuMotifs['sports-putt'] = const SportsPuttHero();
  kAuMotifs['sports-board'] = const SportsBoardHero();
  kAuMotifs['sports-court'] = const SportsCourtHero();
  kAuMotifs['sports-col'] = const SportsColHero();
  kAuMotifs['sports-tifo'] = const SportsTifoHero();
  kAuMotifs['sports-pack'] = const SportsPackHero();
}
