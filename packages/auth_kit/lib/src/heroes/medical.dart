// heroes/motifs/medical.js and medical-2.js: the medical scenes as CustomPainters (PORTING.md, the scene recipe).
// One hero class per scene under heroes/medical/, each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'medical/bag.dart';
import 'medical/glucose.dart';
import 'medical/organiser.dart';
import 'medical/tooth.dart';
import 'medical/vials.dart';
import 'medical/wristband.dart';

void registerMedicalScenes() {
  kAuMotifs['medical-vials'] = const MedicalVialsHero();
  kAuMotifs['medical-tooth'] = const MedicalToothHero();
  kAuMotifs['medical-bag'] = const MedicalBagHero();
  kAuMotifs['medical-organiser'] = const MedicalOrganiserHero();
  kAuMotifs['medical-glucose'] = const MedicalGlucoseHero();
  kAuMotifs['medical-wristband'] = const MedicalWristbandHero();
}
