# TANGLE — Roadmap

The week estimates in the original brief are orientation, not a schedule. A phase is done when its result is in the project, the editor compiles, and the critical tests for that phase pass.

## Phase 0 — Foundation (done in source)

- Unity 6.3 LTS project (6000.3.10f1, changeset e35f0c77bd8e)
- Folder layout, git ignore, force-text settings
- Bootstrap, Main Menu, and Gameplay placeholder scenes
- Portrait 1080x1920, Input System, uGUI / TextMeshPro package
- `Tangle.Core`, `Tangle.UI`, and `Tangle.Gameplay` assemblies, EditMode and PlayMode foundation tests
- GDD, architecture, this roadmap

**Result:** a project that opens and walks the shell. Gameplay is not in this phase.

**Still manual:** first open on Unity 6000.3.10f1, package resolution, commit `Packages/packages-lock.json`, import TMP Essential Resources if the font is missing, run Test Runner. The authoring environment had no Unity Editor binary and no .NET SDK, so compile and tests were not executed here.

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
- Decide whether the built-in pipeline is still enough, or whether URP 2D is justified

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
