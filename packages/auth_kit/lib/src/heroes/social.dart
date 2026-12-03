// heroes/motifs/social.js and social-2.js: the social scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/social/, registered below as kAuMotifs['<motif id>'].
import '../engine/hero.dart';
import 'social/cards.dart';
import 'social/circle.dart';
import 'social/corkboard.dart';
import 'social/mirror.dart';
import 'social/polaroid.dart';
import 'social/record.dart';

export 'social/cards.dart';
export 'social/circle.dart';
export 'social/corkboard.dart';
export 'social/mirror.dart';
export 'social/polaroid.dart';
export 'social/record.dart';

void registerSocialScenes() {
  kAuMotifs['social-circle'] = const SocialCircleHero();
  kAuMotifs['social-polaroid'] = const SocialPolaroidHero();
  kAuMotifs['social-record'] = const SocialRecordHero();
  kAuMotifs['social-mirror'] = const SocialMirrorHero();
  kAuMotifs['social-cards'] = const SocialCardsHero();
  kAuMotifs['social-corkboard'] = const SocialCorkboardHero();
}
