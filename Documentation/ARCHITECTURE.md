# TANGLE — Architecture

Phase 0 records the boundaries. It does not fill them with gameplay.

## Principles

- Domain rules stay out of view components.
- Balance numbers live in data, not in controllers.
- No `GameManager` that owns every system.
- No circular references between assemblies.
- Singletons are not the default access pattern.
- Interfaces only where a seam is real (analytics, ads, purchases, boosters).
- No backend, accounts, or live services are required to play.
- Names in code are English. Comments in code are English.

## Runtime shape

```text
Bootstrap
  -> applies portrait, 60 FPS, no sleep
  -> loads MainMenu
MainMenu
  -> Play loads Gameplay
Gameplay (placeholder)
  -> Menu loads MainMenu
```

Build order is fixed:

0. `Assets/Scenes/Bootstrap.unity`
1. `Assets/Scenes/MainMenu.unity`
2. `Assets/Scenes/Gameplay.unity`

`Tangle.Core.RuntimeDefaults` is safe to call from any of these scenes so a developer who presses Play on Main Menu still gets the mobile defaults.

## Modules

Folders under `Assets/Scripts` match the product map. An assembly definition is added when the folder gains its first type. Empty folders do not get empty classes.

| Assembly | Now | May reference |
|---|---|---|
| `Tangle.Core` | Product constants, scene names, runtime defaults, bootstrap loader | Unity engine only |
| `Tangle.UI` | Main menu navigation and the UI input binder | `Tangle.Core`, `Unity.InputSystem` |
| `Tangle.Gameplay` | Placeholder scene controller only | `Tangle.Core` |
| `Tangle.Scoring` | Not created | `Tangle.Core` |
| `Tangle.Difficulty` | Not created | `Tangle.Core` |
| `Tangle.Economy` | Not created | `Tangle.Core` |
| `Tangle.Challenges` | Not created | `Tangle.Core`, and scoring types only through a small result DTO |
| `Tangle.Progression` | Not created | `Tangle.Core`, economy types it must grant |
| `Tangle.Persistence` | Not created | `Tangle.Core` and the data contracts it saves |
| `Tangle.Analytics` | Not created | `Tangle.Core` |
| `Tangle.Monetization` | Not created | `Tangle.Core` |
| `Tangle.Tests.EditMode` | Foundation tests | `Tangle.Core` |
| `Tangle.Tests.PlayMode` | Build-order test | `Tangle.Core` |

Rules:

- Scoring, difficulty, economy, and challenges do not reference `Tangle.UI` or each other's Unity components.
- Gameplay coordinates. It does not reimplement score math.
- UI reads state and forwards input. It does not decide if a sort was correct.
- Analytics and monetization are leaves. Gameplay talks to interfaces that will live in Core or in those assemblies, never to Firebase or an ad SDK type.
- Domain types avoid `UnityEngine` types even when their assembly is allowed to see the engine. `ProductInfo` and `SceneNames` follow that rule today. `AppBootstrap` and `RuntimeDefaults` are shell code and may use the engine.

The class list in the specification (GameManager, SpawnController, ScoreManager, and the rest) is a responsibility map. Those types are created when the phase that needs them starts. Phase 0 does not add empty shells.

## Input

- Player setting `activeInputHandler` is **Input System Package** only. The legacy `UnityEngine.Input` API is off.
- `Assets/Input/Tangle.inputactions` is the single action asset. Its importer script GUID is `8404be70184654265930450def6a9037`.
  - `UI`: Point, Click, Navigate, Submit, plus Cancel, ScrollWheel, MiddleClick, and RightClick so the UI module can bind the actions it already knows. Touch and mouse are both bound so the editor and a phone work.
  - `Gameplay`: `SelectContainer` has a touch tap and a mouse click. No gameplay script reads it. Phase 1 is what wires it to containers.
- `ProjectSettings/EditorBuildSettings.asset` stores the project-wide assignment under `com.unity.input.settings.actions`, file ID `-944628639613478452`.
- `UiInputBinder` holds a serialized reference to that asset and assigns `InputSystemUIInputModule` in code. Individual action references are created at runtime so the scene does not store importer sub-asset file IDs.

## UI and TextMeshPro

- Canvases use a scaler reference of **1080x1920**, match **0.5**, so phone aspect ratios share one layout.
- Phase 0 labels are TextMeshPro (`guid: f4688fdb7df04437aeb418b961361dc5`) using LiberationSans SDF (`guid: 8f586378b4e144a9851e7b34d9b748ee`). The font file is not vendored.
- TextMeshPro ships inside `com.unity.ugui` 2.0. Do not add the legacy `com.unity.textmeshpro` package.
- If the first open shows missing text, import **TMP Essential Resources** locally. Do not commit `Assets/TextMesh Pro`.

## Rendering and player

- **Built-in render pipeline.** `GraphicsSettings.m_CustomRenderPipeline` is unset. URP is not a dependency. The MVP is unlit colored sprites and UI. Revisit URP in Phase 4 only if the visual target needs 2D lights or shader graph.
- **Gamma** color space, which matches unlit sprites and UI without the extra linear lighting cost.
- Default orientation is **Portrait**. Upside-down and both landscapes are disallowed.
- Standalone and Android default resolution is **1080x1920**. Android max aspect is **2.4** so tall phones are not letterboxed.
- `Application.targetFrameRate` is **60** and vSync is off, set from `RuntimeDefaults`.
- Android and iOS player scripting backends are **IL2CPP**. The editor still plays with the Mono editor player.
- API compatibility stays at the Unity 6.3 project default carried by the player settings (value 6).
- Company name `Tangle`, product name `TANGLE`, version `0.1.0`.
- Application id `com.tangle.game` is a placeholder.
- Unity Connect analytics, ads, and purchasing startup flags are off. The splash screen stays on for the Personal license.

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

Anything else is invalid. Pause must freeze gameplay time without freezing the pause UI. Phase 0 does not implement this machine; the shell only loads scenes.

## Persistence (specified, not built)

Local versioned JSON. No server.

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

`ProductInfo.SaveVersion` is `1` so later code has a single constant to start from.

## Packages

Direct dependencies in `Packages/manifest.json`:

- `com.unity.inputsystem` 1.20.1 — required input stack
- `com.unity.ugui` 2.0.0 — Unity UI and TextMeshPro, core package pinned to the editor
- `com.unity.test-framework` 1.6.0 — EditMode and PlayMode tests
- Built-in `com.unity.modules.*` needed by a 2D game, including `physics2d`, `audio`, `ui`, and `imageconversion`

Not added: URP, Ads, IAP, Firebase, Visual Scripting, Timeline, Collaboration, IDE plugins. `Packages/packages-lock.json` is produced by the editor on first open and should be committed then.

## Tests

- EditMode asserts identity, portrait reference size, and scene-name constants. These do not need a scene.
- PlayMode asserts the three shell scenes occupy build indices 0, 1, and 2.

Critical gameplay tests (score, combo multipliers, lives, game over, difficulty, spawning, classification, save, rewards, state transitions) are added with the phase that introduces each rule.

## What Phase 0 refused to build

- Conveyor, spawn, movement, containers, classification
- Score, lives, combos, difficulty curves
- Pause, results, record storage
- Coins, challenges, daily rewards, cosmetics
- Ad or IAP SDKs and analytics providers
- A state machine implementation
- A save file implementation
