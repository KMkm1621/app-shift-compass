// heroes/motifs/design.js and design-2.js: the design scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/design/, registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'design/mesh.dart';
import 'design/pen.dart';
import 'design/prompt.dart';
import 'design/room.dart';
import 'design/sketch.dart';
import 'design/swatch.dart';

void registerDesignScenes() {
  kAuMotifs['design-swatch'] = const DesignSwatchHero();
  kAuMotifs['design-pen'] = const DesignPenHero();
  kAuMotifs['design-sketch'] = const DesignSketchHero();
  kAuMotifs['design-room'] = const DesignRoomHero();
  kAuMotifs['design-mesh'] = const DesignMeshHero();
  kAuMotifs['design-prompt'] = const DesignPromptHero();
}
