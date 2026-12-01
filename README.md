# TANGLE

A simple game. One more round.

TANGLE is a portrait casual game for iOS and Android. Colored objects travel down a conveyor. Three containers sit at the bottom: red, blue, and yellow. The player taps the container that matches the object closest to the end.

## Engine change

Phase 0 was first built as a Unity 6.3 LTS project (6000.3.28f1) and merged to `master` in pull request 1. That tree has been replaced. The project is now a Flutter application with the Flame package. Unity folders, the Unity package manifest, and Unity metadata are gone. Do not add them back.

## Phase 1 status

Done:

- Flutter app at the repository root, portrait locked
- Bootstrap, main menu, and a playable round on `/play`
- Conveyor, spawning, three color containers, score, lives, and game over
- Constant speed and spawn interval in `RoundConfig` (+10 points, 3 lives)
- Rules in pure Dart (`lib/rules`). Flame only draws and forwards taps
- Tests for the shell, classification, lives, the lead object, misses, and layout

Not done, on purpose:

- Combos, difficulty curve, personal best, and pause (Phase 2, not started)
- Coins, challenges, rewards, cosmetics, and saving (Phase 3)
- Ads, IAP, and Firebase

## Install Flutter

Use a current stable Flutter SDK. This foundation was built with **Flutter 3.50.1** (Dart 3.14.0, stable channel). The `pubspec.yaml` SDK constraint is `^3.14.0`.

1. Install Flutter for your OS from [https://docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install). Do not commit the SDK into this repository.
2. Confirm the toolchain:

```bash
flutter --version
flutter doctor
```

3. From the repository root:

```bash
flutter pub get
```

Flame resolves from pub. The lockfile pins Flame **1.38.2** for this foundation. `material_ui` is the Material library the Flutter 3.50 template uses. `package:flutter/material.dart` is deprecated in that SDK. `flutter_lints` is a dev dependency so `flutter analyze` has a rule set. There is no ads, IAP, Firebase, or database package.

## Run

Connect a phone or start an emulator, then:

```bash
flutter run
```

The app is portrait only. Android `applicationId` and the iOS bundle id are the placeholder `com.tangle.game`. The company name is Tangle. The version is `0.1.0` (`0.1.0+1` in `pubspec.yaml`). Change the store id before TestFlight or Google Play.

Desktop, web, and a checked-in Flutter SDK are out of scope. Generate those platforms later only if a decision says so.

## Test

```bash
flutter analyze
flutter test
```

Both must pass before a change is treated as done. The environment that landed this foundation ran both clean on Flutter 3.50.1, and also built `flutter build apk --debug` with Android SDK 36. The APK is not committed.

## Manual test

1. `flutter run`, then open **Play**.
2. Objects move along the belt, from the top toward the containers.
3. Tap the matching container: the score increases by 10 and that lead object leaves.
4. Tap a wrong container: a life disappears and that lead object leaves.
5. Let an object reach the end of the belt: a life disappears.
6. After three mistakes, game over shows the score.
7. **Play again** starts at 0 points and 3 lives. **Menu** returns to the main menu.

The **Menu** button under the belt also returns to the main menu during play. Rotate the device: the app stays portrait. Containers stay on screen. The round is offline and does not change speed.

Use a tall phone or a portrait emulator. The layout uses the available width and height. It is not a fixed 1080 by 1920 canvas.

## Layout

```text
lib/core     product constants and route names (no Flame, no Flutter)
lib/rules    score, lives, classification, spawn schedule (no Flame, no Flutter)
lib/shell    bootstrap, menu, HUD, game over, navigation
lib/game     Flame playfield: belt, objects, containers, tap forwarding
test         foundation, menu, round rules, layout, playfield input
android      applicationId com.tangle.game, portrait
ios          bundle id com.tangle.game, portrait
Documentation
```

Read `Documentation/ARCHITECTURE.md` before adding systems. Read `Documentation/GDD.md` for the product rules and `Documentation/ROADMAP.md` for phase scope.

## Next task

Phase 2, not started: combos and multipliers, a difficulty curve, personal best, pause, and the fuller state machine.
