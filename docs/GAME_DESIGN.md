# Colorfun — Color Switcher

Design + implementation spec. This document is the contract for all implementation
work. Agents implementing any part of this must read it first and must not invent
APIs that contradict the **Contracts** section.

---

## 1. Vision

A one-thumb, endless vertical climber. The ball only ever moves up and down; the
only input is a tap. Every death must feel like the player's fault, every run
must be under 60 seconds to restart into, and the first 10 seconds must teach the
rule without text.

**Genre reference:** Color Switch (Fortafy, 2016).
**Session target:** 30–120 seconds per run, 5–10 runs per session.
**Platforms:** Android + iOS phones and tablets, plus Windows desktop. Web stays
working for quick sharing.

### Responsive contract

The simulation always uses the same 400x800 logical play space. A larger window
may reveal richer flavor scenery, mission context, and navigation around that
arena, but it must never widen obstacle gaps or change jump timing. Layout has
three tiers: compact below 600 logical pixels, medium from 600 through 1023,
and expanded at 1024 or wider. Expanded screens favor two-column menus,
responsive grids, capped dialogs, and a centered portrait arena.

Touch remains the primary phone input. Desktop additionally supports Space,
W, and Up Arrow for jump; Escape for pause/back; and Enter for the most likely
confirmation when that action is unambiguous. Every keyboard action must keep
its visible touch control and focus/semantics behavior.

---

## 2. Core loop

1. Tap to jump. Gravity pulls down constantly. Miss a tap and you fall out of
   the bottom of the screen → death.
2. Obstacles are rotating multi-colored shapes spanning the play column. You may
   only pass through the section whose color matches your ball.
3. Between obstacles sits a **color switcher** that changes the ball to a
   different color, and a **star** (soft currency).
4. Score increments per obstacle cleared. Stars buy skins. Best score persists.
5. Death → freeze, burst, score tally, one-tap retry (or one-time revive).

**Design constraint:** the ball has no horizontal movement. Keep it that way —
adding lateral control changes the genre and doubles the difficulty tuning work.

---

## 3. Feature list

### Tier A — playable core (must exist for the game to be a game)

| Feature | Notes |
| --- | --- |
| Tap-to-jump physics | dt-clamped, frame-rate independent |
| Camera follow with dead zone | Camera rises with the player, never falls |
| Color-match collision | Pure function, per obstacle type |
| Obstacle variety (6 types) | See §6. Single-type endless is not shippable |
| Color switchers | Changes ball to a *different* random color |
| Stars | Soft currency, one per obstacle gap |
| Difficulty director | Score-driven ramp with plateaus (§7) |
| Score + best score | Persisted locally |
| Death → one-tap restart | Under 1 second, no modal dialogs |

### Tier B — shippable casual game (v1.0 scope)

| Feature | Notes |
| --- | --- |
| 7 screens | See §5 |
| Ball skins shop | Solid / gradient / trail variants bought with stars |
| Audio | BGM loop + 5 SFX, independent music/SFX toggles |
| Haptics | Light impact on tap/star, heavy on death; toggleable |
| Juice pass | Trail, particles, screen shake, score pop, altitude gradient |
| First-run tutorial | Non-blocking, teaches the color rule in-place |
| Pause | Real pause of the game loop, not a time-scale hack |
| Revive once per run | Behind an `AdService` interface; stubbed to instant-grant |
| Settings + reset progress | |
| Responsive safe areas | Portrait phones, tablet orientations, resizable desktop |

### Tier C — post-launch

Implemented: deterministic daily courses, daily/weekly missions, achievements,
five-language localization, local journey/collection progression, five play
modes, personal best ghost targets, and color-symbol accessibility.

Still deferred: platform leaderboards, real ad/IAP SDK integration, cloud save,
and cross-application account progress.

---

## 4. Look and feel

**No image assets.** Everything is drawn on `Canvas` — vector shapes, gradients,
glow via `MaskFilter.blur`. This keeps the repo tiny, scales to any density, and
removes the need for an artist. Fonts are the one bundled asset (a rounded
geometric sans; ship the `.ttf`, do not fetch at runtime).

**Palette** (dark, neon, high-luminance separation — no red/green pair, which
helps the most common color vision deficiency):

| Role | Hex |
| --- | --- |
| Background | `#0B0B12` → `#151428` (vertical gradient, shifts with altitude) |
| Color 1 — Rose | `#FF3C7E` |
| Color 2 — Cyan | `#00E5FF` |
| Color 3 — Amber | `#FFC542` |
| Color 4 — Violet | `#A855F7` |
| UI text | `#F5F5FA` / muted `#8B8BA3` |

The four game colors are the *only* saturated colors in the app. UI chrome is
monochrome so the gameplay colors always read as meaningful.

---

## 5. Screens

All screens are **Flame overlays over a single `GameWidget`**, not Flutter
routes. Rationale: BGM stays continuous, no route transitions can tear down the
game, and the menu can render live gameplay components behind it. A single
`GamePhase` enum drives which overlays are mounted.

```
enum GamePhase { loading, menu, howTo, ready, playing, paused, dead, shop, settings }
```

| # | Screen | Contents | Exits |
| --- | --- | --- | --- |
| 1 | **Loading** | Bouncing ball logo, preloads audio + fonts + repos | → menu |
| 2 | **Menu** | Title, best score, star balance, PLAY, Shop, Settings, How to Play. Ambient rotating obstacles drift behind — see the note below; this cannot be built from world components. | → ready / shop / settings / howTo |
| 3 | **How to Play** | Three animated cards: tap to jump, match the color, grab the switcher. Auto-shown on first launch. | → menu / ready |
| 4 | **Game HUD** | Score (top center, large, low opacity), stars (top left), pause (top right). "Tap to start" prompt until first tap. | → paused / dead |
| 5 | **Pause** | Resume, Restart, Menu, quick music/SFX toggles. Game loop actually paused. | → playing / ready / menu |
| 6 | **Game Over** | Score with count-up, best (with "NEW BEST" state), stars earned this run, `REVIVE` (once/run), big `RETRY`, `MENU`. | → playing / ready / menu |
| 7 | **Shop** | Grid of skins with live-rendered previews, price in stars, owned/equipped states, star balance. | → menu |
| 8 | **Settings** | Music, SFX, haptics toggles; How to Play; Reset progress (confirm); credits. | → menu |

Menu → game transition must be under 300ms with no loading.

**Pause is a real stop.** `ColorSwitchGame.updateTree` returns without touching
any child unless `phase.simulates`, and dt is clamped once at the root so every
component downstream sees a safe step. The consequence: nothing in the world
updates outside `GamePhase.playing`, so the menu's ambient drifting obstacles
**cannot** be built by adding components to the world. They need their own
always-rendering path — `world/background.dart` is a camera backdrop and renders
every frame regardless of phase, and is the model to copy.

**Overlay registration:** every one of the eight `Overlays` keys must appear in
`GameWidget.overlayBuilderMap`. `_syncOverlays` guards against unregistered keys
rather than asserting, so a missing registration fails silently — the screen
simply never appears.

---

## 6. Obstacles

All obstacles implement one interface (§9) and are spawned by the difficulty
director. Each spans the play column and rotates or oscillates.

| Kind | Description | Unlocks at score |
| --- | --- | --- |
| `circleRing` | Classic 4-arc ring, hollow center is safe | 0 |
| `crossBar` | Rotating plus of 4 colored bars around a center | 6 |
| `doubleRing` | Two concentric rings counter-rotating | 12 |
| `squareRing` | Square frame, 4 colored edges, rotating | 20 |
| `pendulum` | Ring swinging on an arc rather than spinning | 30 |
| `oscillator` | Ring translating vertically while rotating | 40 |

Rules for every type:
- The safe region must always be reachable — no configuration may be impossible.
- Collision is angular/segment-based, never a naive bounding box.
- A type is introduced alone for at least 2 spawns before it mixes into the pool.

### The reachability rule, made concrete

The ball has no horizontal movement, so **every obstacle is crossed by the same
straight line up the centre of the column.** That single fact decides the
geometry of three of the six families, and it is the reason the first rule above
is not satisfied by "the shape has a gap somewhere":

- `crossBar` bars start at a **hollow hub** (`crossBarKills`' `armInnerRadius`),
  not at the centre. Four arms mean two are always within 45° of vertical, and
  where they meet no colour can be dodged — a solid-hub cross is a wall. The hub
  is wider than the player plus a bar half-width, so at the diagonal the whole
  column is open.
- `doubleRing` has a **hard floor on its outer radius** (`DoubleRing.minOuterRadius`,
  ≈76). The radial budget on that one line is: outer band + player, a corridor to
  hold station in, inner band + player, and a hollow centre to wait in. That does
  not fit inside 58. Without the corridor the player must match both rings on the
  same frame — a coincidence they cannot steer. **The radius lever therefore does
  not apply to double rings**; it is the one family that cannot shrink.
- `pendulum` derives its **arm length from its amplitude**, so that at full swing
  the ring leaves the column entirely. A fixed arm leaves the widest-radius,
  narrowest-amplitude combination permanently overlapping the climb line.

`test/game/obstacles_test.dart` proves this rather than asserting it: it solves
forward reachability over `(time, height)` for a player who may climb at the
design's 195px/s or hold station, and requires every kind to open for every
colour at both default and worst-case settings. A straight sweep at constant
speed is *not* the right check and rejects even a plain ring — the player is
meant to cross the bottom band, wait in the hollow while the ring turns, and
leave through the top.

### Section-ordering conventions (renderers MUST match collision)

The two conventions differ, and getting this wrong produces a game where the
picture and the hit test disagree — the single most player-hostile bug this
codebase can have.

| Shape | Convention |
| --- | --- |
| Ring / cross bar | Section 0 **starts** at local angle 0 and runs counter-clockwise. Cross-bar arm `i` points along `rotation + i·2π/n`. |
| Square frame | Edge 0 is the edge whose **outward normal points along local +x** — i.e. section 0 is **centred** on angle 0, not starting at it. Paint edge `k` centred on `k·π/2`. A player exactly on a corner diagonal resolves to the **higher** index. |

`pendulum` and `oscillator` are rings that move; they reuse `ringKills` with the
component supplying the current centre offset. They need no new collision maths.

---

## 7. Difficulty

The director maps `score → SpawnConfig`. Ramp in **plateaus**: 5–8 obstacles at
a stable setting, then a step. Continuous linear ramps read as "the game is
cheating."

Levers, in the order they should be applied:

1. **Rotation speed** — `0.45 → 1.10 rad/s` across scores 0–50.
2. **Obstacle type mix** — introduce per the unlock table above.
3. **Segment count** — 4 → 6 on types that support it.
4. **Gap distance** — `300 → 240 px` (tightens reaction time).
5. **Radius** — `70 → 58`, hard floor at 58.

Never combine two step-ups in the same spawn. The director must be a **pure
function of `(score, Random)`** so it is unit-testable and replayable from a seed.

### Implemented schedule

The "never two levers on one spawn" rule and the §6 unlock scores are in direct
conflict: gap "after 30" and radius "after 40" land on the pendulum and
oscillator unlocks. The unlocks win, and the gap/radius levers step just after
them. The shipped, test-asserted step scores are:

```
kind      6  8 12 14 20 22 30 32 40 42
rotation  5 11 17 24 29 35 43 49
segments 26 34
gap      33 39 46
radius   44 51 57
```

The sets are disjoint, and the "5–8 stable, then a step" plateau rule is applied
**per lever**, not globally — a global reading is arithmetically impossible given
five fixed unlock scores plus a rotation ramp that must complete by score 50.

### Invariants the world and obstacle components must honour

- `next(score, rng)` consumes **exactly three `Random` draws** on every call
  regardless of branch. Never call it speculatively or skip a call, or seeded
  replays desync.
- `config.amplitude` means different things per kind: **radians** of swing to
  either side for `pendulum`, **pixels of peak travel from the spawn position**
  (not peak-to-peak) for `oscillator`. Oscillator amplitude is capped at 18–30px
  precisely so two adjacent oscillators still leave a passable gap at the 240px
  spacing. Interpreting it as peak-to-peak breaks that clearance guarantee.
- `secondaryRotationSpeed` is `-rotationSpeed * 0.75` for `doubleRing` and null
  everywhere else. `amplitude` is null for everything but pendulum/oscillator.
- `squareRing` always receives `segments == 4`.
- The inner ring radius of a `doubleRing` is a presentation decision, not a
  balance one: the component derives it as `0.6 * radius`. It is deliberately
  absent from `SpawnConfig`. **`0.6` is nominal, not literal** — it applies where
  the geometry has room and is clamped down where it does not, for the corridor
  reason in §6. Do not "fix" the clamp back to a bare multiply.
- Climbing is **-y**. Order of encounter going up is: previous obstacle → star →
  switcher → next obstacle. The star sits below the switcher on purpose, so the
  110px colour-reading window is never interrupted by a pickup.

**Fairness rule:** the color switcher must sit at least 110px before the next
obstacle so the player can read their new color and still have a full jump arc
to react. The current 90px is too tight.

---

## 8. Tuning baseline

Starting numbers, to be validated in playtest. Play space is a fixed virtual
resolution of **400 × 800**; the camera scales it to any device.

| Constant | Value | Derivation |
| --- | --- | --- |
| `gravity` | 648 px/s² | |
| `jumpImpulse` | −390 px/s | sets velocity, does not add |
| Apex height | ≈117 px | `v²/2g` |
| Time to apex | ≈0.60 s | |
| Max climb rate | ≈195 px/s | perfect tapping at apex |
| Obstacle gap | 300 px | ≈1.55 s of perfect tapping |
| Player radius | 10 px | |
| Ring radius | 70 px | |
| Ring stroke | 15 px | |

Death also occurs when the player falls more than one screen height below the
camera.

---

## 9. Architecture

```
lib/
  main.dart                  # runApp, orientation lock, GameWidget + overlay registry
  app/
    palette.dart             # colors
    typography.dart          # text styles
    theme.dart
    haptics.dart             # interface + platform impl + null impl
  game/
    color_switch_game.dart   # FlameGame: camera, world, GamePhase state machine
    world/
      game_world.dart        # spawn + cull + score, drives DifficultyDirector
      obstacle_factory.dart  # ObstacleKind -> component
      background.dart        # altitude-reactive gradient
    components/
      player.dart
      trail.dart
      pickups/
        pickup.dart          # abstract PickupComponent + PickupKind
        color_switcher.dart
        star.dart
      obstacles/
        obstacle.dart        # abstract ObstacleComponent + shared painting
        circle_ring.dart  cross_bar.dart  double_ring.dart
        square_ring.dart  pendulum_ring.dart  oscillating_ring.dart
    effects/
      juice.dart             # shake, bursts
  logic/                     # PURE DART — no flame, no flutter imports
    constants.dart
    collision.dart           # segment-hit maths for every obstacle kind
    difficulty.dart          # DifficultyDirector, SpawnConfig
    spawn_planner.dart
  audio/
    audio_controller.dart    # interface + FlameAudio implementation + null impl
  data/
    settings_repository.dart
    progress_repository.dart
    skins.dart               # skin catalog + prices
    ad_service.dart          # interface, stub impl granting revive instantly
  ui/
    overlays/                # one file per screen from §5, plus overlays.dart
                             # (the overlayBuilderMap — every Overlays key)
    widgets/                 # buttons, toggles, animated_counter, skin_preview
test/
  logic/                     # exhaustive; this is where correctness lives
  game/                      # obstacle reachability, pickups, shake
  data/
  widget/                    # widget kit + all eight screens
  app_test.dart              # the composition root, with fakes
  game_shell_test.dart       # phase machine, pause, camera, death
```

**Two things the compiler cannot catch, so tests do.** `_syncOverlays` guards
against unregistered overlay keys rather than asserting, so an overlay missing
from `buildOverlayMap` fails silently — the phase simply renders nothing.
`test/widget/overlays_test.dart` walks every `GamePhase` and asserts something is
on screen. And `pumpAndSettle` can never return with a `GameWidget` mounted (it
schedules a frame every tick), so widget tests advance animations by hand.

**The single most important rule:** everything in `lib/logic/` is pure Dart with
no Flame or Flutter imports. All game rules — collision, difficulty, spawn
planning — live there and are unit tested without a rendering surface. Components
are thin adapters that call into it.

### Contracts

These signatures are fixed. Implementation agents code against them and must not
change them without the change being propagated to this document first.

```dart
// logic/difficulty.dart
enum ObstacleKind { circleRing, crossBar, doubleRing, squareRing, pendulum, oscillator }

class SpawnConfig {
  final ObstacleKind kind;
  final double gapAbovePrevious;  // px
  final double rotationSpeed;     // rad/s, sign = direction
  final int segments;
  final double radius;
  const SpawnConfig({...});
}

abstract class DifficultyDirector {
  SpawnConfig next(int score, Random rng);
}

// game/components/obstacles/obstacle.dart
abstract class ObstacleComponent extends PositionComponent {
  ObstacleKind get kind;
  bool get cleared;
  /// True iff the player at [playerCenter] with [playerRadius] is touching a
  /// section of this obstacle whose color differs from [playerColorIndex].
  bool kills(Vector2 playerCenter, double playerRadius, int playerColorIndex);
}

// audio/audio_controller.dart
abstract class AudioController {
  Future<void> preload();
  void jump();  void switchColor();  void star();  void clear();  void death();
  Future<void> startBgm();  Future<void> stopBgm();
  void pauseBgm();  void resumeBgm();
}

// data/progress_repository.dart
// load() warms an in-memory cache on the loading screen; getters are then
// synchronous and never throw. submitScore returns true only on a new best;
// spendStars returns false and mutates nothing on an insufficient balance.
abstract class ProgressRepository {
  Future<void> load();
  int get bestScore;      Future<bool> submitScore(int score);
  int get stars;          Future<void> addStars(int amount);
  Future<bool> spendStars(int amount);
  Set<String> get ownedSkins;   Future<void> unlockSkin(String id);
  String get equippedSkin;      Future<void> equipSkin(String id);
  Future<void> resetAll();      // clears progress, NOT settings
}

// data/settings_repository.dart
abstract class SettingsRepository {
  Future<void> load();
  bool get music;    Future<void> setMusic(bool v);
  bool get sfx;      Future<void> setSfx(bool v);
  bool get haptics;  Future<void> setHaptics(bool v);
  bool get hasSeenTutorial;  Future<void> markTutorialSeen();
}
```

---

## 10. Audio

`flame_audio` for both BGM and SFX. Everything preloaded during the loading
screen — a cold-start stutter on the first jump is unacceptable.

| Cue | Character |
| --- | --- |
| `jump` | Short blip; pitch steps up on consecutive jumps, resets on landing/death |
| `switch` | Bright two-note chime |
| `star` | Tiny high pluck |
| `clear` | Soft whoosh on passing an obstacle |
| `death` | Low thud + BGM ducks out over ~200ms |
| `bgm` | Loopable ambient synth, mixed low |

Requirements: music and SFX toggles are independent and persisted; BGM pauses on
app background and resumes on foreground; on web the first playback must follow a
user gesture (the tap-to-start already provides this). `AudioController` must
no-op safely when an asset is missing so a missing file never crashes a build.

**External dependency:** audio files are the only asset that cannot be generated
in code. Source CC0 (Kenney game audio packs, freesound CC0). Until they exist,
the null implementation keeps everything running.

---

## 11. Dependencies

```yaml
flame: ^1.x
flame_audio: ^2.x
shared_preferences: ^2.x
```

Nothing else without justification. No state-management package — the game owns
its state and overlays read it directly.

---

## 12. Definition of done for v1.0

- `flutter analyze` clean, zero warnings.
- All of `lib/logic/` unit tested, including one seeded end-to-end simulation of
  a 100-obstacle run asserting no impossible configurations are produced.
- Every screen in §5 reachable and back-navigable.
- Cold start to menu under 2s on a mid-range Android device.
- No frame drops with 6 obstacles on screen.
- Audio and haptics respect their toggles across app restarts.
- Progress survives app restart; reset progress actually resets.
```
