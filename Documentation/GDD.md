# TANGLE — Game Design Document

**Status:** Phases 2, 3, and 4 are in this build, plus the offline seams of phase 5. A round scores with combo multipliers, spends a life on a wrong color or a missed object, raises belt speed and tightens the spawn gap on a data schedule, pauses, and keeps a personal best. Coins, challenges, a daily reward, and cosmetics persist in a local JSON file. Analytics, ad policy, and the store catalog are interfaces and data. No ad SDK, purchase SDK, or Firebase is installed. iOS TestFlight upload is the GitHub Action in `docs/ios-release.md`. Google Play upload is still manual.
**Tagline:** A simple game. One more round.
**Platforms:** iOS and Android, portrait, one-handed touch.
**Engine:** Flutter for screens, navigation, and the platform shell. Flame for the playfield. Offline. No backend.
**Session shape:** Short rounds. Easy to learn, harder to keep a streak.

## 1. Fantasy

Colored objects travel along a conveyor. Three containers sit at the bottom of the screen, each tied to a color. The player taps the container that matches the object that must be sorted.

The toy is immediate: red object, red container. Pressure comes from speed, from the streak, and from having only three lives.

## 2. Audience

General casual players. No prior knowledge, no multiplayer, no long tutorial. The first round teaches the verb. Later rounds demand attention.

## 3. Core loop

1. An object appears on the conveyor.
2. It moves toward the decision point.
3. The player taps one container.
4. A correct tap scores and extends the combo.
5. A wrong tap, or a missed object, costs a life and clears the combo.
6. At zero lives the round ends and the result is shown.
7. The player can start another round immediately.

The game must stay playable with no network connection. A round never calls a backend.

## 4. Controls

- One tap selects one container.
- No gestures.
- Input is acknowledged on the frame it arrives.
- Accidental repeated taps must not fire the action more than once. Phase 1 classifies on pointer down and ignores a second down from that same pointer until it is released. The next press is not delayed by feedback. Menu and game-over actions are Flutter buttons. Each press runs once.

## 5. Scoring

Initial values, all data-driven later (not hard-coded in controllers):

| Action | Points |
|---|---:|
| Correct sort | +10 |
| Combo of 5 | score multiplier x2 |
| Combo of 10 | score multiplier x3 |
| Combo of 20 | score multiplier x4 |

Score math lives on `Round` and `ComboTable`. Extra milestones are added on `RoundConfig`. They do not need a new rule class. A correct sort awards `pointsPerCorrect` (10) times the multiplier for the combo after that sort, so the fifth correct in a row is already x2.

## 6. Lives and combos

- The player starts with 3 lives.
- Each mistake spends one life. A wrong color and an object that reaches the end unsorted are both mistakes. Either one resets the combo to 0.
- Consecutive correct sorts raise the combo.
- Combo steps produce visible, audible feedback and apply the multiplier.
- Feedback never delays the next input.

## 7. Difficulty

Difficulty rises during an endless round, but not by pushing every knob at once. `RoundConfig.difficultySteps` lists a time and the knobs that change at that time. A step that sets only belt speed leaves the spawn interval alone, and the reverse. The default schedule alternates those two families and never changes the color count. Opening values stay 0.25 belt lengths per second and a 1.6 second spawn gap. Available knobs:

- Conveyor speed
- Spawn interval
- Time left to react
- How many colors are active
- Rule complexity (reserved for later objects)

Difficulty steps are data, so tuning does not require a code change.

## 8. Future object rules

The object model must be able to grow into:

- Special shapes
- Objects that change color
- Objects that need two conditions
- Objects that punish a specific action
- Bonus objects

None of these are implemented. `FutureObjectHook` names them so a later object can carry the tag. `Round` does not read it. The playable round is color matching only.

## 9. Modes

### Endless

The main mode and the MVP:

- No fixed end
- Rising difficulty
- 3 lives
- Running score
- Personal best
- Game over when lives hit zero

### Challenges

A secondary mode. The structure must hold about 30 challenges defined as data, not as one class per challenge. Examples of goals:

- Reach 500 points
- Reach a combo of 20
- Finish a round with no mistakes
- Reach 1000 points before a timer ends
- Sort 100 objects correctly

### Later modes

New modes plug in beside Endless and Challenges. They do not rewrite the sorting rules.

## 10. Economy

**TANGLE Coins** are the only soft currency. They come from rounds, challenges, daily rewards, and special goals. They buy cosmetics.

Cosmetics:

- Object skins
- Color themes
- Container skins
- Backgrounds
- Visual effects

Cosmetics never change speed, score, or lives.

### Daily rewards

A configurable sequence. The claim uses the device's local date and handles the day changing. Skipping a claim never blocks play.

### Boosters

Two boosters, implemented behind a shared interface so more can be added:

- **Second Chance** — restore one life, once per round
- **Slow Motion** — temporarily reduce gameplay speed

## 11. Presentation

Look: colorful, playful, modern, clean. Not a toddler toy, and not a grey technical demo.

Screens:

1. Splash / Bootstrap
2. Main Menu
3. Gameplay
4. Pause
5. Game Over
6. Results
7. Challenges
8. Shop
9. Collection
10. Settings

Bootstrap, Main Menu, and Gameplay are routes. Pause and the game-over / results panel are overlays on `/play`. That one panel shows the score, the best score, the coins earned, and the actions. Challenges, Shop, Collection, and Settings are their own routes from the menu. A one-line hint ("Tap the color that matches the front object.") shows until the player dismisses it. The flag is `hintSeen` on the save.

### Gameplay HUD

Score, personal best, lives, combo, pause, the conveyor, and the containers. The containers stay the most obvious control.

### Motion

Spawn, travel, correct sort, wrong sort, lost life, combo step, game over, rewards. Animation never blocks input.

### Audio

Music, correct, wrong, combo, button, reward, game over. Music and effects have separate volume controls.

## 12. Business model

Free to play. The catalog and the placement rules are in the build. No ad or purchase SDK is linked, and normal play does not show a fake ad.

- Rewarded ads are opt-in. The local gateway completes one only when a debug or test double says so.
- Interstitials are allowed only between rounds, behind a frequency cap, never during a round, never at cold start, and never back to back.
- Remove ads is a non-consumable at 3.99 EUR. It removes interstitials and keeps rewarded ads optional.
- Coin packs are 0.99 / 2.99 / 4.99 EUR.
- Store cosmetic themes are 1.99 to 3.99 EUR. Coin-priced looks are a separate offline shop.

No subscriptions. Prices live on `storeCatalog`. `adsRemoved` in the save is a local presentation flag. The store has to restore it later. Continue once, double coins, and an extra daily reward are granted only when the gateway reports completion.

## 13. Analytics hypotheses

Events, behind `Analytics`. `lib/rules` does not import it. Debug builds log them. Release builds use a no-op until a vendor is chosen:

`session_started`, `game_started`, `game_finished`, `combo_reached`, `challenge_completed`, `reward_claimed`, `ad_impression`, `ad_reward_completed`, `purchase_completed`.

When relevant, attach score, round duration, difficulty step, mistakes, mode, and reward type.

Early targets, treated as hypotheses rather than promises:

| Metric | Hypothesis |
|---|---:|
| D1 retention | ≥ 30% |
| D7 retention | ≥ 10% |
| Rounds per session | ≥ 3 |
| Session length | 3–8 minutes |

## 14. Quality bar

- 60 FPS on supported phones
- Immediate taps
- Fast loads
- No UI stalls
- No per-frame allocations on the hot path
- Object pooling when objects spawn often enough to matter
- Safe areas and common phone aspect ratios
- Offline rounds

## 15. MVP acceptance

The MVP is accepted when a player can start from the menu, see objects move on the conveyor, sort them, gain points, lose lives, build combos, feel difficulty rise, reach game over at zero lives, see the final score, keep a personal best, and play again. The build runs offline and compiles for iOS and Android. Ads and store submission are not required for that acceptance.

## 16. Priority

1. A round people want to repeat
2. Precise controls
3. Retention
4. Look and sound
5. Progression
6. Analytics
7. Monetization
8. Future scale

Do not trade the round for an earlier ad.
