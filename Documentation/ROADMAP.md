# TANGLE — Roadmap

The week estimates in the original brief are orientation, not a schedule. A phase is done when its result is in the project, `flutter analyze` is clean, and the critical tests for that phase pass.

The engine changed after the Unity 6.3 foundation was merged. Later phases keep the same product scope. They are built on Flutter and Flame.

## Phase 0 — Foundation (done)

- Flutter and Flame project at the repository root, replacing the Unity tree
- Portrait lock on Android, iOS, and at runtime
- Reference frame 1080 by 1920, with responsive Flutter layout
- Bootstrap, Main Menu, and a Flame gameplay placeholder
- `lib/core`, `lib/shell`, and `lib/game`
- Foundation tests, including the main-menu widget test
- GDD, architecture, this roadmap

**Result:** a project that runs the shell. Gameplay is not in this phase.

Verified with Flutter 3.50.1 and Flame 1.38.2: `flutter analyze` and `flutter test`.

## Phase 1 — Core gameplay (waiting for confirmation)

- Conveyor
- Object spawn and movement
- Three containers
- Touch input that selects a container once per press
- Correct and incorrect classification
- Score
- Lives
- Game over

**Result:** the first playable round.

Do not start Phase 1 until that confirmation. Do not add ads, economy, or challenges in the same change.

## Phase 2 — Advanced gameplay

- Combos and multipliers
- Progressive difficulty from data
- Personal best
- Balance pass
- Pause that freezes play and not the pause UI
- Visual and audio feedback
- State machine enforcing the transitions in `ARCHITECTURE.md`

**Result:** the main loop feels complete.

## Phase 3 — Progression

- Coins
- Data-driven challenges
- Daily rewards on the local calendar
- Cosmetics with no gameplay advantage
- Collection
- Versioned local JSON save

**Result:** an MVP that remembers the player.

## Phase 4 — Presentation

- Remaining menus
- Animation that does not delay input
- Audio buses for music and effects
- Visual polish
- Safe area and aspect-ratio pass
- A short first-run hint, not a long tutorial
- Decide whether the Flame playfield and Flutter screens still cover the visual target, or whether extra shaders are justified

**Result:** a coherent commercial shell.

## Phase 5 — Monetization and analytics

Only after the round is validated.

- Analytics behind an interface
- Rewarded ads
- Interstitials between rounds, with the frequency rules in the GDD
- IAP for coin packs, cosmetics, and remove-ads
- Restore purchases
- Consent and privacy

**Result:** a build that can earn money without blocking play.

## Phase 6 — QA and release

- Device pass
- Performance pass (60 FPS, pooling, no hot-path garbage)
- Bug fixes
- Icon, screenshots, store listing
- TestFlight and Google Play testing
- Release candidate

**Result:** a candidate build.

## Acceptance reminder

Ads, IAP, and store assets are not required to call the core game done. The acceptance list is in `Documentation/GDD.md` section 15.
