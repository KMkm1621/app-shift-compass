# Bitte Genau Diese Zusammensetzung Bauen File

A Flutter app for Android, iOS and the web, built with FlutterGo.

## Run

```bash
flutter pub get
flutter run            # a connected device or simulator
flutter run -d chrome  # the web
flutter test
```

## Project structure

Feature-first: each screen or flow owns its folder; shared code lives in a
few small, named places.

```text
lib/
  main.dart                 Entry point: ProviderScope, theme, router
  router/app_router.dart    Every route (go_router)
  features/<feature>/       One folder per screen or flow
    <name>_screen.dart      The screen
    widgets/                Widgets only this feature uses
    <name>_provider.dart    Its state (Riverpod), when it has any
  models/                   Data types more than one feature uses
  providers/                App-wide state (Riverpod)
  theme/                    Colours, type and ThemeData (light + dark)
  ui/                       Shared building blocks (cards, buttons, shells)
  motion/                   Motion widgets; import motion/motion.dart
  assets/app_assets.dart    Every asset path, in one place
assets/                     Images, icons and animations
test/                       Widget tests
docs/app-plan.md            Screens and design direction
```

## Conventions

- State with Riverpod; navigation with go_router (no `Navigator.push` of raw
  routes); colours and text styles from the theme, never hard-coded.
- `const` constructors, small widgets, one public widget per file.
- Motion from `lib/motion/`; every animation respects reduced motion.
- Starter files the app does not use are removed after the first build
  (kept in `.fluttergo/pruned/` in case one is needed later).

Platform configuration lives in `android/`, `ios/` and `web/`.
