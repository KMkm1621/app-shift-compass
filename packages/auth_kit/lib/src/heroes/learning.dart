// heroes/motifs/learning.js and learning-2.js: the learning scenes as CustomPainters (PORTING.md,
// the scene recipe), one file per scene under heroes/learning/.
import '../engine/hero.dart';
import 'learning/blocks.dart';
import 'learning/code.dart';
import 'learning/keys.dart';
import 'learning/leitner.dart';
import 'learning/page.dart';
import 'learning/sheet.dart';

void registerLearningScenes() {
  kAuMotifs['learning-code'] = const LearningCodeHero();
  kAuMotifs['learning-blocks'] = const LearningBlocksHero();
  kAuMotifs['learning-leitner'] = const LearningLeitnerHero();
  kAuMotifs['learning-sheet'] = const LearningSheetHero();
  kAuMotifs['learning-keys'] = const LearningKeysHero();
  kAuMotifs['learning-page'] = const LearningPageHero();
}
