# TANGLE

A simple game. One more round.

TANGLE is a portrait casual game for iOS and Android. The player will sort colored objects on a conveyor into three color containers. That round is Phase 1 and is not in this repository yet.

## Engine change

Phase 0 was first built as a Unity 6.3 LTS project (6000.3.28f1) and merged to `master` in pull request 1. That tree has been replaced. The project is now a Flutter application with the Flame package. Unity folders, the Unity package manifest, and Unity metadata are gone. Do not add them back.

## Phase 0 status

Done:

- Flutter app at the repository root
- Portrait lock in the Android manifest, the iOS plist, and at runtime
- Bootstrap route, main menu, and a Flame gameplay placeholder
- Responsive layout on a 1080 by 1920 design reference
- Tests for product identity, the portrait reference, route names, the main menu, and the path from bootstrap to the placeholder and back
- Product documents rewritten for Flutter and Flame

Not done, on purpose:

- Gameplay (Phase 1, waiting for confirmation)
- Combos, difficulty, pause, and juice (Phase 2)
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

1. `flutter run` on a phone or emulator.
2. The first frame is the dark ink bootstrap, then the main menu. There is no fake loading wait.
3. The menu shows **TANGLE**, **A simple game. One more round.**, and a coral **Play** button.
4. **Play** opens a Flame playfield: the same ink background and the sentence **Gameplay arrives in Phase 1.**
5. **Menu** returns to the main menu. The system back gesture does the same.
6. Rotate the device. The app stays portrait.
7. Confirm there is no conveyor, score, lives, or object to tap.

Use a tall phone or a portrait emulator. The layout uses the available width and height. It is not a fixed 1080 by 1920 canvas.

## Layout

```text
lib/core     product constants and route names (no Flame, no Flutter)
lib/shell    bootstrap, menu, theme, navigation
lib/game     placeholder FlameGame only
test         foundation and main-menu widget tests
android      applicationId com.tangle.game, portrait
ios          bundle id com.tangle.game, portrait
Documentation
```

Read `Documentation/ARCHITECTURE.md` before adding systems. Read `Documentation/GDD.md` for the product rules and `Documentation/ROADMAP.md` for phase scope.

## Next task

Phase 1, after confirmation: conveyor, object spawn and movement, three containers, touch classification, score, lives, and game over.
