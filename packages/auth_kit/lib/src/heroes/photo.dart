// heroes/motifs/photo.js and photo-2.js: the photo scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/photo/, registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'photo/collage.dart';
import 'photo/darkroom.dart';
import 'photo/focus.dart';
import 'photo/prints.dart';
import 'photo/straighten.dart';
import 'photo/timeline.dart';

void registerPhotoScenes() {
  kAuMotifs['photo-darkroom'] = const PhotoDarkroomHero();
  kAuMotifs['photo-focus'] = const PhotoFocusHero();
  kAuMotifs['photo-timeline'] = const PhotoTimelineHero();
  kAuMotifs['photo-collage'] = const PhotoCollageHero();
  kAuMotifs['photo-prints'] = const PhotoPrintsHero();
  kAuMotifs['photo-straighten'] = const PhotoStraightenHero();
}
