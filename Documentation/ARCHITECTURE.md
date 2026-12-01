# TANGLE — Architecture

Phase 0 records the boundaries. It does not fill them with gameplay.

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
Gameplay placeholder (/play)
  -> a FlameGame draws a static portrait background and one English label
  -> the Flutter button Menu pops back to Main Menu
```

`lib/shell/shell_chrome.dart` is the portrait and frame-timing note. `ProductInfo.targetFrameRate` is 60. Flutter follows the display refresh rate, so Phase 0 does not install a custom ticker and does not add a wakelock plugin.

The reference frame is 1080 by 1920. That pair is a design constant for later art and for tests. Widgets lay out from `MediaQuery` and constraints. The Flame playfield sizes its label from the viewport it is given. Nothing assumes a fixed pixel canvas.

## Layers

| Path | Now | May depend on |
|---|---|---|
| `lib/core` | Product constants and route names. Pure Dart. | Nothing in this repo |
| `lib/shell` | Bootstrap, menu, theme, navigation, the Flutter Menu button | `lib/core`, Flutter, `material_ui` |
| `lib/game` | `GameplayPlaceholderGame` only | `lib/core`, Flame, Flutter painting |
| `test` | Identity, portrait reference, route contract, main-menu widget | the libraries above |

`lib/game` does not import `lib/shell`. The playfield copies the ink and cream colors so the menu layer can change without the game importing it.

Flutter 3.50 deprecates `package:flutter/material.dart`. The shell uses `package:material_ui/material_ui.dart`, which is what the current app template generates.

## Future modules

These are not packages and not empty classes. Create the code when the phase that needs it starts.

| Module | Responsibility | Depends on |
|---|---|---|
| Gameplay | Conveyor, objects, containers, classification. Coordinates. Does not reimplement score math. | Core, and the rule types it calls |
| Scoring | Points, combo multipliers | Core |
| Difficulty | Speed, spawn interval, reaction time, active colors | Core |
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

The class list in the original specification (GameManager, SpawnController, ScoreManager, and the rest) is a responsibility map. Phase 0 does not add empty shells.

## State machine (specified, not built)

Allowed transitions, to be enforced by a dedicated type in Phase 1–2:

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

Anything else is invalid. Pause must freeze gameplay time without freezing the pause UI. Phase 0 does not implement this machine. The shell only navigates three routes.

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
- `flame` — `GameWidget` for the future playfield. Phase 0 only draws the placeholder
- `flutter_test` (SDK) — unit and widget tests
- `flutter_lints` (dev) — the rule set `flutter analyze` includes

Not added: ads, IAP, Firebase, Hive, sqflite, shared preferences, wakelock, google fonts.

## Tests

- Product name, tagline, save version, company, and the placeholder application id.
- Reference height is greater than reference width, and the constants are 1080 and 1920. Target frame rate is 60.
- Route names are `/` (bootstrap), `/menu`, and `/play`.
- A widget test pumps the main menu and expects TANGLE, the tagline, and Play.

Critical gameplay tests (score, combo multipliers, lives, game over, difficulty, spawning, classification, save, rewards, state transitions) are added with the phase that introduces each rule.

## What Phase 0 refused to build

- Conveyor, spawn, movement, containers, classification
- Score, lives, combos, difficulty curves
- Pause, results, record storage
- Coins, challenges, daily rewards, cosmetics
- Ad or IAP SDKs and analytics providers
- A state machine implementation
- A save file implementation
- Empty manager classes for those future systems
