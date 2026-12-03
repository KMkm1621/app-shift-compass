// heroes/motifs/games.js and games-2.js: the games scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/games/, registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'games/buzzer.dart';
import 'games/climb.dart';
import 'games/fort.dart';
import 'games/knight.dart';
import 'games/letters.dart';
import 'games/slide.dart';

void registerGamesScenes() {
  kAuMotifs['games-knight'] = const GamesKnightHero();
  kAuMotifs['games-climb'] = const GamesClimbHero();
  kAuMotifs['games-slide'] = const GamesSlideHero();
  kAuMotifs['games-letters'] = const GamesLettersHero();
  kAuMotifs['games-fort'] = const GamesFortHero();
  kAuMotifs['games-buzzer'] = const GamesBuzzerHero();
}
