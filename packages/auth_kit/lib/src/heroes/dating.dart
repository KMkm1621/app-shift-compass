// heroes/motifs/dating.js and dating-2.js: the dating scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/dating/, each registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'dating/block.dart';
import 'dating/call.dart';
import 'dating/cups.dart';
import 'dating/stack.dart';
import 'dating/thread.dart';
import 'dating/tune.dart';

void registerDatingScenes() {
  kAuMotifs['dating-tune'] = const DatingTuneHero();
  kAuMotifs['dating-cups'] = const DatingCupsHero();
  kAuMotifs['dating-thread'] = const DatingThreadHero();
  kAuMotifs['dating-call'] = const DatingCallHero();
  kAuMotifs['dating-block'] = const DatingBlockHero();
  kAuMotifs['dating-stack'] = const DatingStackHero();
}
