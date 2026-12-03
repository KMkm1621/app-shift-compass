// heroes/motifs/pets.js and pets-2.js: the pets scenes as CustomPainters (PORTING.md, the scene recipe).
// One hero class per scene under heroes/pets/, each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'pets/bath.dart';
import 'pets/bowl.dart';
import 'pets/box.dart';
import 'pets/cat.dart';
import 'pets/tracker.dart';
import 'pets/walk.dart';

void registerPetsScenes() {
  kAuMotifs['pets-cat'] = const PetsCatHero();
  kAuMotifs['pets-walk'] = const PetsWalkHero();
  kAuMotifs['pets-bath'] = const PetsBathHero();
  kAuMotifs['pets-bowl'] = const PetsBowlHero();
  kAuMotifs['pets-tracker'] = const PetsTrackerHero();
  kAuMotifs['pets-box'] = const PetsBoxHero();
}
