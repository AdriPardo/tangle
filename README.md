# TANGLE

A simple game. One more round.

TANGLE is a portrait mobile casual game about sorting colored objects on a conveyor into the matching container. This repository is the Unity 6.3 LTS project. Phase 0 is the foundation only: the project opens, boots into a main menu, and can enter a gameplay placeholder. The conveyor, scoring, lives, and combos are not implemented yet.

## Unity version

- **6000.3.10f1** (Unity 6.3 LTS, changeset `e35f0c77bd8e`)
- Supported as an LTS line through December 2027
- Unity 6.0 LTS support ended in October 2026. The Update release 6000.6.11f1 (26 November 2026) is not LTS, so this commercial project stays on 6.3 LTS.

Install **6000.3.10f1** from Unity Hub. A later 6000.3 LTS patch can open the project, but `ProjectSettings/ProjectVersion.txt` is pinned to 6000.3.10f1. Do not retarget the project to a non-LTS Update release without a recorded decision.

## Open the project

1. Install Unity **6000.3.10f1** with the **Android Build Support** and **iOS Build Support** modules when you are ready to make player builds. The editor alone is enough to play in the Game view. Android and iOS players are set to IL2CPP. The editor player stays on Mono.
2. In Unity Hub, add this repository folder (the folder that contains `Assets`, `Packages`, and `ProjectSettings`).
3. Open the project. The first import resolves packages and creates `Packages/packages-lock.json` and the `Library` folder. Commit the lock file after that import.
4. Confirm **Edit > Project Settings > Player > Resolution and Presentation** is **Portrait**.
5. Confirm **Active Input Handling** is **Input System Package (New)**. If Unity asks to restart the editor after enabling it, restart.
6. The shell uses TextMeshPro (`com.unity.ugui` 2.0, not the legacy `com.unity.textmeshpro` package) and references LiberationSans SDF by its stable GUID `8f586378b4e144a9851e7b34d9b748ee`. If labels are pink or missing on first open, use **Window > TextMeshPro > Import TMP Essential Resources**. Do not commit that import: it vendors Unity's font. The git ignore already excludes `Assets/TextMesh Pro`.

## Play the shell

Press Play from `Assets/Scenes/Bootstrap.unity`, or just press Play if that scene is the first build scene.

1. Bootstrap applies 60 FPS, disables sleep, locks portrait, and loads Main Menu.
2. Main Menu shows the title, the tagline, and **Play**.
3. **Play** opens the gameplay placeholder.
4. **Menu** returns to the main menu.

There is no conveyor, score, or life system yet.

Set the Game view to a portrait resolution such as **1080x1920** while testing in the editor.

## Tests

**Window > General > Test Runner**

- EditMode: `Tangle.Tests.EditMode` checks product identity, the portrait reference size, and scene name constants.
- PlayMode: `Tangle.Tests.PlayMode` checks that Bootstrap, Main Menu, and Gameplay are build scenes 0, 1, and 2.

## Project layout

```text
Assets/
  Art/  Audio/  Prefabs/  Scenes/  ScriptableObjects/
  Scripts/Core  Scripts/UI  Scripts/Gameplay  Scripts/<future modules>
  Tests/EditMode  Tests/PlayMode
  Input/Tangle.inputactions
Packages/manifest.json
ProjectSettings/
Documentation/
```

Read `Documentation/ARCHITECTURE.md` before adding systems. Read `Documentation/GDD.md` for the product rules and `Documentation/ROADMAP.md` for phase scope.

## Phase 0 status

Done in this repository:

- Folder layout from the product specification
- Three scenes in the build list
- Portrait player settings, 1080x1920 reference, 60 FPS runtime default
- Input System package and `Assets/Input/Tangle.inputactions` (`UI` map plus `Gameplay/SelectContainer`, assigned as the project-wide actions asset and not used by gameplay yet)
- uGUI 2.0, which includes TextMeshPro
- Assembly definitions for `Tangle.Core`, `Tangle.UI`, `Tangle.Gameplay`, and the test assemblies
- EditMode and PlayMode tests for the foundation
- Git ignore for Unity generated folders

Not done, on purpose:

- Gameplay (Phase 1)
- Combos, difficulty, pause, and juice (Phase 2)
- Coins, challenges, rewards, cosmetics, and saving (Phase 3)
- Ads, IAP, and Firebase

## Checks that could not be run here

The agent environment that created this foundation did not contain a Unity Editor binary or the .NET SDK, so the project was not imported, compiled, or test-run. Batchmode would also need a Unity license. The first open on a machine with Unity 6000.3.10f1 is the compile check. Fix any import errors before starting Phase 1, and commit `Packages/packages-lock.json` afterwards. The editor binary is not stored in this repository.

## Store identifiers

The placeholder application id is `com.tangle.game` for Android, iOS, and Standalone. Replace it with the real store id before any TestFlight or Google Play upload. The Unity splash screen stays enabled so a Personal license can open the project.

## Next task

Phase 1, after confirmation: conveyor, object spawn and movement, three containers, touch classification, score, lives, and game over.
