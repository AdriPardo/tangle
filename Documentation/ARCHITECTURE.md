# TANGLE — Architecture

Phase 1 fills the playfield. Domain rules stay in pure Dart. Flame draws the belt and forwards taps. The shell shows the HUD and game over.

The Unity 6.3 project that landed on `master` in pull request 1 has been replaced. The current engine is Flutter for the app shell and Flame for the playfield. There is no second engine tree in this repository.

## Principles

- Domain rules stay out of view widgets.
- Balance numbers live in data, not in controllers.
- No `GameManager` that owns every system.
- No circular imports between layers.
- Singletons are not the default access pattern.
- Interfaces only where a seam is real (analytics, ads, purchases, boosters).
- No backend, accounts, or live services are required to play.
- Names in code are English. Comments in code are English.

## Runtime shape

```text
main
  -> locks portrait and the ink system bars
  -> runs TangleApp
Bootstrap (/)
  -> applies the same chrome again
  -> replaces itself with Main Menu
Main Menu (/menu)
  -> Play pushes Gameplay
Gameplay (/play)
  -> Flutter HUD reads a RoundSnapshot (score, lives)
  -> TanglePlayfield draws the belt, objects, and three containers
  -> a container press classifies only the lead object on Round
  -> zero lives shows Game over on the same route
  -> Play again calls Round.restart (0 points, 3 lives)
  -> Menu pops back to Main Menu
```

`lib/shell/shell_chrome.dart` is the portrait and frame-timing note. `ProductInfo.targetFrameRate` is 60. Flutter follows the display refresh rate, so the app does not install a custom ticker and does not add a wakelock plugin.

The reference frame is 1080 by 1920. That pair is a design constant for later art and for tests. Widgets lay out from `MediaQuery` and constraints. The Flame playfield measures its belt and containers from the canvas it is given. Nothing assumes a fixed pixel canvas.

Belt positions in the rules are fractions of `RoundConfig.beltLength` (default 1). The playfield maps that fraction onto the visible belt. Default speed is 0.25 belt lengths per second, so an object takes 4 seconds to cross. A new object spawns every 1.6 seconds after the one that opens the round. Both numbers live on `RoundConfig`. The playfield clamps a single frame to 0.1 seconds so a hitch cannot dump the belt. That clamp is presentation safety. The rules still accept any `dt` a test passes in.

## Layers

| Path | Now | May depend on |
|---|---|---|
| `lib/core` | Product constants and route names. Pure Dart. No Flame, no Flutter. | Nothing in this repo |
| `lib/rules` | Round, config, spawn schedule, classification, lives, tap guard. Pure Dart. | Nothing in this repo |
| `lib/shell` | Bootstrap, menu, theme, navigation, HUD, game over | `lib/core`, `lib/rules` (the snapshot), `lib/game`, Flutter, `material_ui` |
| `lib/game` | `TanglePlayfield` and its layout. Draws and forwards taps. | `lib/rules`, Flame, Flutter painting |
| `test` | Identity, routes, menu, round rules, layout, one playfield press | the libraries above |

`lib/rules` does not import Flutter or Flame. Tests of score and lives do not need a game widget.

`lib/game` does not import `lib/shell`. The playfield copies the ink, cream, and coral values so the menu layer can change without the game importing it. Objects are data on `Round` and are drawn by one belt layer, so Phase 1 does not allocate a component per spawn and does not need a pool yet.

`TanglePlayfield` owns one `Round`. `pressContainer` asks `TapGuard` whether this pointer is already down, then calls `Round.classify`. The shell never decides if a color matched. It listens to `ValueNotifier<RoundSnapshot>` for the HUD and the game-over panel. The screen disposes that notifier. Play again calls `restart` on the same game instance.

The camera viewfinder is anchored at the top left, so belt coordinates match the canvas. Containers are `PositionComponent`s with `TapCallbacks`. Classification runs on pointer down. Pointer up and cancel only release the guard. A flash and a floating `+10` do not sit on the hit path and do not delay the next down.

Flutter 3.50 deprecates `package:flutter/material.dart`. The shell uses `package:material_ui/material_ui.dart`, which is what the current app template generates.

## Future modules

These are not packages and not empty classes. Create the code when the phase that needs it starts.

Phase 1 scoring is the flat award inside `Round`. Combo multipliers, when they arrive, extend that rule object. They do not add a `ScoreManager`. Difficulty stays the two constants on `RoundConfig` until a later phase replaces them with steps.

| Module | Responsibility | Depends on |
|---|---|---|
| Gameplay | Already the playfield in `lib/game`. It coordinates. It does not reimplement score math. | Rules |
| Scoring | Points and, later, combo multipliers. Phase 1 points live on `Round`. | Core, or the existing rules |
| Difficulty | Speed, spawn interval, reaction time, active colors. Phase 1 speed and interval are constant. | Core, or the existing rules |
| Economy | Coins and boosters | Core |
| Challenges | Data-driven goals, about 30 entries, not one class per challenge | Core, and a small result value from scoring |
| Progression | Unlocks and grants | Core, and the economy types it must grant |
| Persistence | Versioned local save | Core and the data contracts it saves |
| Monetization | Ads and purchases behind an interface | Core |
| Analytics | Events behind an interface | Core |

Rules that stay in force when those modules appear:

- Scoring, difficulty, economy, and challenges do not import the shell.
- The shell reads state and forwards input. It does not decide if a sort was correct.
- Analytics and monetization are leaves. Gameplay talks to interfaces, never to Firebase or an ad SDK type.
- Domain types do not import Flame. The playfield may.

The class list in the original specification (GameManager, SpawnController, ScoreManager, and the rest) is a responsibility map. This phase does not add empty shells for the systems it does not ship.

## State machine

Allowed transitions, still the target for Phase 2:

```text
Loading -> MainMenu
MainMenu -> Preparing
Preparing -> Playing
Playing -> Paused
Paused -> Playing
Playing -> GameOver
GameOver -> Results
Results -> MainMenu
Results -> Preparing
```

Anything else is invalid. Pause must freeze gameplay time without freezing the pause UI.

Phase 1 does not implement that machine. `RoundStatus` is only `playing` or `gameOver`. The shell still navigates three routes. Game over is a panel on `/play`, not a new route. There is no pause.

## Persistence (specified, not built)

Local versioned JSON. No server. No `shared_preferences`, Hive, or sqflite in Phase 0.

```text
PlayerData
  saveVersion
  coins
  bestScore
  totalGames
  totalPoints
  unlockedCosmetics
  completedChallenges
  selectedTheme
  selectedObjectSkin
  adsRemoved
  lastDailyRewardDate
```

Requirements when Persistence is built: defaults on first launch, migration from older `saveVersion` values, rejection of corrupt files without deleting a backup, and no progress loss on a compatible update. `adsRemoved` is a local presentation flag. The store restore flow overwrites it.

`ProductInfo.saveVersion` is `1` so later code has a single constant to start from.

## Platform

- Portrait only. Android `android:screenOrientation="portrait"`. iOS `UISupportedInterfaceOrientations` is portrait for iPhone and iPad. Runtime lock is `DeviceOrientation.portraitUp`, so upside-down is off as well.
- Company name `Tangle`, product name `TANGLE`, version `0.1.0`.
- Android `applicationId` and iOS bundle id are `com.tangle.game`. That id is a placeholder. Change it before any store upload. The Android namespace matches the same id. The Kotlin package is `com.tangle.game`.
- Offline. The manifest does not add a network permission for the release app. The debug and profile manifests still allow the Flutter tool's observatory.
- No ads, IAP, Firebase, or analytics SDK.

## Dependencies

Direct:

- Flutter SDK — application framework
- `material_ui` — Material widgets required by the Flutter 3.50 template
- `flame` — `GameWidget` hosts `TanglePlayfield`
- `flutter_test` (SDK) — unit and widget tests
- `flutter_lints` (dev) — the rule set `flutter analyze` includes

Not added: ads, IAP, Firebase, Hive, sqflite, shared preferences, wakelock, google fonts.

## Tests

- Product name, tagline, save version, company, and the placeholder application id.
- Reference height is greater than reference width, and the constants are 1080 and 1920. Target frame rate is 60.
- Route names are `/` (bootstrap), `/menu`, and `/play`.
- Default round config is +10 points and 3 lives, with a readable crossing time.
- A widget test pumps the main menu and expects TANGLE, the tagline, and Play, then opens the round and expects Score, Lives, and Menu.
- Correct classification adds 10 and does not change lives.
- Wrong classification adds 0 and spends one life.
- A third mistake ends the round.
- Only the lead object is classified.
- An object that exits the belt unresolved spends a life.
- A second classification is ignored when there is no lead object.
- One pointer cannot classify twice before it is released.
- Containers stay inside common portrait playfield sizes.

Combo multipliers, the difficulty curve, pause, personal best, save, and rewards are still untested because those rules are not in the build.

## What Phase 1 refused to build

- Combos and multipliers
- A difficulty curve, personal best, and pause
- The full state machine above
- Coins, challenges, daily rewards, cosmetics
- Ad or IAP SDKs and analytics providers
- A save file implementation
- Empty manager classes for those future systems
