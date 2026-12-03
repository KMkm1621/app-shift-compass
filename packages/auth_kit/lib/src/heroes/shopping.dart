// heroes/motifs/shopping.js and shopping-2.js: the shopping scenes as CustomPainters (PORTING.md, the scene recipe).
// One file per scene under heroes/shopping/; helpers shared by the shopping, food, finance, health and
// social scenes in heroes/shopping/scene_kit.dart.
import '../engine/hero.dart';
import 'shopping/flatpack.dart';
import 'shopping/giftbox.dart';
import 'shopping/locker.dart';
import 'shopping/pendant.dart';
import 'shopping/ringlight.dart';
import 'shopping/storefront.dart';

export 'shopping/flatpack.dart' show FlatpackHero;
export 'shopping/giftbox.dart' show GiftboxHero;
export 'shopping/locker.dart' show LockerHero;
export 'shopping/pendant.dart' show PendantHero;
export 'shopping/ringlight.dart' show RinglightHero;
export 'shopping/storefront.dart' show StorefrontHero;

/// The shopping scenes by motif id, in the HTML order.
const Map<String, AuVectorHero> kShoppingScenes = {
  'shopping-storefront': StorefrontHero(),
  'shopping-giftbox': GiftboxHero(),
  'shopping-pendant': PendantHero(),
  'shopping-locker': LockerHero(),
  'shopping-ringlight': RinglightHero(),
  'shopping-flatpack': FlatpackHero(),
};

void registerShoppingScenes() {
  kAuMotifs.addAll(kShoppingScenes);
}
