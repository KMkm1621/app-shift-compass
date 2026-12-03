import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'controller.dart';
import 'look.dart';
import 'model.dart';
import 'screens.dart';

/// A layout that brings its own flow and drawing (phase 2c/2d): everything engine.js keys on
/// the family name lives in one object, so a layout's code stays in its own file. Every hook
/// returns null (or false) to leave the engine's default in place; `AuFamily.layout` points here.
abstract class AuLayout {
  const AuLayout();

  /// `FAMILIES[x][screen]`.
  Map<String, AuScreenBuilder> get screens;

  // ---- flow (controller) ------------------------------------------------------------------
  /// The fields a screen asks for.
  List<AuFieldSpec>? fields(String screen) => null;
  bool? hasCode(String s) => null;
  bool? hasResend(String s) => null;

  /// The screen's main button submits (busy, success and failure apply).
  bool? hasSubmit(String s) => null;

  /// Before the first screen renders (engine.js `run`: values a still of a later screen shows).
  void init(AuthController c, String first) {}

  /// After a screen's fields are made (engine.js's screen functions that set values).
  void onRender(AuthController c, String name) {}

  /// A field's own input rule (engine.js `field()` input listener); true = the value was rewritten
  /// (the controller's listener runs again with the new text).
  bool input(AuthController c, AuField f) => false;

  /// engine.js `submit()` up to the wait; true = handled (the generic path does not run).
  bool beforeSubmit(AuthController c) => false;

  /// engine.js `submit()` after the wait; true = handled.
  bool afterResult(AuthController c, String name, String result) => false;

  /// engine.js `heroTarget` for the layout's clock (after `heroDone` / done → 1).
  double? heroTarget(AuthController c) => null;

  /// engine.js `setState`; true = handled.
  bool setState(AuthController c, String state) => false;

  // ---- numbers (look) --------------------------------------------------------------------
  /// The family's CSS overrides on top of the engine's numbers.
  void look(AuLook l) {}

  // ---- drawing (view) --------------------------------------------------------------------
  /// The page behind everything (`.au` background, `.au-bgl`).
  Widget? page(AuthController c, AuLook l) => null;

  /// `--au-stage-h` rules `(applies, specificity × 10, px)`, after the engine's.
  List<(bool, int, double)> stageRules(AuthController c) => const [];

  /// The stage (its light, the brand, the hero).
  Widget? stage(
    AuthController c,
    AuLook l,
    double h,
    ValueListenable<double> enterMs,
    bool first,
  ) => null;

  /// The screen's padding under the stage (`.au-screen` padding); null keeps the engine's sheet.
  EdgeInsets? sheetPad(AuthController c, AuLook l) => null;

  /// The sheet's own box around the padded screen (its colour, radius, shadow); null: none.
  Widget? sheetBox(AuthController c, AuLook l, Widget inner) => null;

  /// How far the screen rides up over the stage (`margin-top: −x`).
  double? sheetOverlap(AuthController c) => null;

  /// A plain page's padding around the screen (`.au-screen` padding).
  EdgeInsets? plainPad(AuthController c, AuLook l) => null;

  /// The top bar (Back, the wordmark).
  Widget? topbar(AuthController c, AuLook l) => null;

  /// The grain's opacity (`.au::after`).
  double? grain(AuthController c) => null;
}
