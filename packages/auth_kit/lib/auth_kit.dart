/// Auth Kit: the FlutterGo sign-in, sign-up and verification screens
/// (apps/web/prototypes/auth/v1), ported from the HTML kit one for one.
///
/// In an app, use [AppSignIn] with a design from [AuthDesigns] and the app's
/// real auth calls:
///
/// ```dart
/// AppSignIn(
///   design: AuthDesigns.foodBowl,
///   brand: 'Greenbowl',
///   onSignIn: (email, password) async => auth.signIn(email, password),
///   onSignUp: (name, email, password) async => auth.signUp(name, email, password),
///   onReset: (email) => auth.sendResetCode(email),
///   onVerify: (code) async => auth.verify(code),
///   onDone: () => goHome(),
/// )
/// ```
///
/// [AuthKit] runs a design on its own (the kit's previews and checks):
/// `AuthKit(design: authDesignById('au-clean')!, options: AuOptions(outcome: …))`.
library;

import 'package:flutter/widgets.dart';

import 'src/designs/cat_food.dart';
import 'src/designs/cat_shopping.dart';
import 'src/heroes/shopping.dart';
import 'src/designs/cat_finance.dart';
import 'src/heroes/finance.dart';
import 'src/designs/cat_health.dart';
import 'src/heroes/health.dart';
import 'src/designs/cat_social.dart';
import 'src/heroes/social.dart';
import 'src/designs/cat_travel.dart';
import 'src/heroes/travel.dart';
import 'src/designs/cat_learning.dart';
import 'src/heroes/learning.dart';
import 'src/designs/cat_productivity.dart';
import 'src/heroes/productivity.dart';
import 'src/designs/cat_entertainment.dart';
import 'src/heroes/entertainment.dart';
import 'src/designs/cat_music.dart';
import 'src/heroes/music.dart';
import 'src/designs/cat_games.dart';
import 'src/heroes/games.dart';
import 'src/designs/cat_news.dart';
import 'src/heroes/news.dart';
import 'src/designs/cat_photo.dart';
import 'src/heroes/photo.dart';
import 'src/designs/cat_design.dart';
import 'src/heroes/design.dart';
import 'src/designs/cat_weather.dart';
import 'src/heroes/weather.dart';
import 'src/designs/cat_assistant.dart';
import 'src/heroes/assistant.dart';
import 'src/designs/cat_homeservices.dart';
import 'src/heroes/homeservices.dart';
import 'src/designs/cat_realestate.dart';
import 'src/heroes/realestate.dart';
import 'src/designs/cat_medical.dart';
import 'src/heroes/medical.dart';
import 'src/designs/cat_pets.dart';
import 'src/heroes/pets.dart';
import 'src/designs/cat_auto.dart';
import 'src/heroes/auto.dart';
import 'src/designs/cat_jobs.dart';
import 'src/heroes/jobs.dart';
import 'src/designs/cat_events.dart';
import 'src/heroes/events.dart';
import 'src/designs/cat_sports.dart';
import 'src/heroes/sports.dart';
import 'src/designs/cat_dating.dart';
import 'src/heroes/dating.dart';
import 'src/designs/clean.dart';
import 'src/designs/fam_std.dart';
import 'src/designs/fam_hero3d.dart';
import 'src/designs/fam_vector.dart';
import 'src/engine/order.g.dart';
import 'src/designs/layouts.dart';
import 'src/engine/controller.dart';
import 'src/engine/model.dart';
import 'src/engine/view.dart';
import 'src/heroes/food_bowl.dart';

export 'src/app_sign_in.dart';
export 'src/auth_designs.g.dart';
export 'src/designs/cat_food.dart';
export 'src/designs/cat_shopping.dart';
export 'src/heroes/shopping.dart';
export 'src/designs/cat_finance.dart';
export 'src/heroes/finance.dart';
export 'src/designs/cat_health.dart';
export 'src/heroes/health.dart';
export 'src/designs/cat_social.dart';
export 'src/heroes/social.dart';
export 'src/designs/cat_travel.dart';
export 'src/heroes/travel.dart';
export 'src/designs/cat_learning.dart';
export 'src/heroes/learning.dart';
export 'src/designs/cat_productivity.dart';
export 'src/heroes/productivity.dart';
export 'src/designs/cat_entertainment.dart';
export 'src/heroes/entertainment.dart';
export 'src/designs/cat_music.dart';
export 'src/heroes/music.dart';
export 'src/designs/cat_games.dart';
export 'src/heroes/games.dart';
export 'src/designs/cat_news.dart';
export 'src/heroes/news.dart';
export 'src/designs/cat_photo.dart';
export 'src/heroes/photo.dart';
export 'src/designs/cat_design.dart';
export 'src/heroes/design.dart';
export 'src/designs/cat_weather.dart';
export 'src/heroes/weather.dart';
export 'src/designs/cat_assistant.dart';
export 'src/heroes/assistant.dart';
export 'src/designs/cat_homeservices.dart';
export 'src/heroes/homeservices.dart';
export 'src/designs/cat_realestate.dart';
export 'src/heroes/realestate.dart';
export 'src/designs/cat_medical.dart';
export 'src/heroes/medical.dart';
export 'src/designs/cat_pets.dart';
export 'src/heroes/pets.dart';
export 'src/designs/cat_auto.dart';
export 'src/heroes/auto.dart';
export 'src/designs/cat_jobs.dart';
export 'src/heroes/jobs.dart';
export 'src/designs/cat_events.dart';
export 'src/heroes/events.dart';
export 'src/designs/cat_sports.dart';
export 'src/heroes/sports.dart';
export 'src/designs/cat_dating.dart';
export 'src/heroes/dating.dart';
export 'src/designs/clean.dart';
export 'src/designs/fam_std.dart';
export 'src/designs/fam_hero3d.dart';
export 'src/designs/fam_vector.dart';
export 'src/designs/layouts.dart';
export 'src/engine/buttons.dart' show assignButtons, kButtonSets;
export 'src/engine/color.dart';
export 'src/engine/controller.dart';
export 'src/engine/family.dart';
export 'src/engine/fonts.dart';
export 'src/engine/hero.dart';
export 'src/engine/model.dart';
export 'src/engine/screens.dart'
    show kAuScreens, AuBlock, AuBuild, AuScreenBuilder;
export 'src/engine/view.dart';
export 'src/heroes/stage_seq.dart' show AuAssets, AuSeqCache, kAuSeqKick;
export 'src/heroes/food_bowl.dart';

/// Every ported design, in the HTML kit's order (kHtmlDesignOrder): the files only group them.
final List<AuthDesign> allAuthDesigns = _inHtmlOrder([
  ...cleanDesigns,
  ...stdFamilyDesigns,
  ...hero3dFamilyDesigns,
  ...vectorFamilyDesigns,
  ...layoutDesigns,
  ...shoppingDesigns,
  ...foodDesigns,
  ...financeDesigns,
  ...healthDesigns,
  ...socialDesigns,
  ...travelDesigns,
  ...learningDesigns,
  ...productivityDesigns,
  ...entertainmentDesigns,
  ...musicDesigns,
  ...gamesDesigns,
  ...newsDesigns,
  ...photoDesigns,
  ...designDesigns,
  ...weatherDesigns,
  ...assistantDesigns,
  ...homeservicesDesigns,
  ...realestateDesigns,
  ...medicalDesigns,
  ...petsDesigns,
  ...autoDesigns,
  ...jobsDesigns,
  ...eventsDesigns,
  ...sportsDesigns,
  ...datingDesigns,
]);

List<AuthDesign> _inHtmlOrder(List<AuthDesign> list) {
  final at = {for (final (i, e) in kHtmlDesignOrder.indexed) e.$1: i};
  return [...list]
    ..sort((a, b) => (at[a.id] ?? 1 << 20).compareTo(at[b.id] ?? 1 << 20));
}

AuthDesign? authDesignById(String id) {
  for (final d in allAuthDesigns) {
    if (d.id == id) return d;
  }
  return null;
}

bool _scenes = false;

/// Registers the ported scenes (idempotent).
void ensureAuthScenes() {
  if (_scenes) return;
  _scenes = true;
  registerShoppingScenes();
  registerFoodScenes();
  registerFinanceScenes();
  registerHealthScenes();
  registerSocialScenes();
  registerTravelScenes();
  registerLearningScenes();
  registerProductivityScenes();
  registerEntertainmentScenes();
  registerMusicScenes();
  registerGamesScenes();
  registerNewsScenes();
  registerPhotoScenes();
  registerDesignScenes();
  registerWeatherScenes();
  registerAssistantScenes();
  registerHomeservicesScenes();
  registerRealestateScenes();
  registerMedicalScenes();
  registerPetsScenes();
  registerAutoScenes();
  registerJobsScenes();
  registerEventsScenes();
  registerSportsScenes();
  registerDatingScenes();
}

/// One design's flow, ready to drop into an app: owns its [AuthController].
class AuthKit extends StatefulWidget {
  const AuthKit({
    super.key,
    required this.design,
    this.options = const AuOptions(),
    this.onController,
  });
  final AuthDesign design;
  final AuOptions options;

  /// The controller once made (drive it: `go`, `submit`, read `vals`).
  final void Function(AuthController c)? onController;

  @override
  State<AuthKit> createState() => _AuthKitState();
}

class _AuthKitState extends State<AuthKit> {
  late AuthController c;

  @override
  void initState() {
    super.initState();
    ensureAuthScenes();
    c = AuthController(widget.design, opts: widget.options);
    widget.onController?.call(c);
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthView(controller: c);
}
