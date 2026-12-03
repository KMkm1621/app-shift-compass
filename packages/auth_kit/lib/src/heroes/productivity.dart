// heroes/motifs/productivity.js and productivity-2.js: the productivity scenes as CustomPainters
// (PORTING.md, the scene recipe), one file per scene under productivity/.
import '../engine/hero.dart';
import 'productivity/board.dart';
import 'productivity/flipcal.dart';
import 'productivity/hourglass.dart';
import 'productivity/notes.dart';
import 'productivity/pen.dart';
import 'productivity/scan.dart';

/// Registers the productivity scenes (call once; `ensureAuthScenes` does it).
void registerProductivityScenes() {
  kAuMotifs['productivity-board'] = const ProductivityBoardHero();
  kAuMotifs['productivity-pen'] = const ProductivityPenHero();
  kAuMotifs['productivity-notes'] = const ProductivityNotesHero();
  kAuMotifs['productivity-flipcal'] = const ProductivityFlipcalHero();
  kAuMotifs['productivity-hourglass'] = const ProductivityHourglassHero();
  kAuMotifs['productivity-scan'] = const ProductivityScanHero();
}
