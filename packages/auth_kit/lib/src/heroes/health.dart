// heroes/motifs/health.js and health-2.js: the health scenes as CustomPainters (PORTING.md, the scene recipe).
import '../engine/hero.dart';
import 'health/barbell.dart';
import 'health/bottle.dart';
import 'health/cairn.dart';
import 'health/laces.dart';
import 'health/mat.dart';
import 'health/mugs.dart';

export 'health/barbell.dart';
export 'health/bottle.dart';
export 'health/cairn.dart';
export 'health/laces.dart';
export 'health/mat.dart';
export 'health/mugs.dart';

void registerHealthScenes() {
  kAuMotifs['health-barbell'] = const BarbellHero();
  kAuMotifs['health-cairn'] = const CairnHero();
  kAuMotifs['health-laces'] = const LacesHero();
  kAuMotifs['health-mat'] = const MatHero();
  kAuMotifs['health-bottle'] = const BottleHero();
  kAuMotifs['health-mugs'] = const MugsHero();
}
