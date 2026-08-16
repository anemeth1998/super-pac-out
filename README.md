# Super PAC Out

2D fighter in **Godot 4.3 / GDScript**. This repo is Phase 1: a playable **local 1v1** on one blank stage, with a tiny training dummy. It should feel like a fight before anything else exists.

School and Night Brawl stay first. This is a nights-and-weekends project. Cursor is the home for the sim; Imagine fills art later; do not treat short-burst build tools as the source of truth.

**Out of scope until a later phase:** roster, gimmick stages, menus, block / throw / special / meter, rollback, online.

## How to run

1. Install [Godot 4.3](https://godotengine.org/download/archive/4.3-stable/). Godot 4.6.x can open this project if `config/features` stays on `4.3`.
2. Open `project.godot` and press Play. There is no menu — you boot into training.
3. Headless tests (must run from this project folder, not `~`):

```bash
cd ~/.cursor/Super-PAC-Out
godot --headless --path . --script res://tests/run_tests.gd
```

## Controls

| | P1 | P2 (keyboard) | Gamepad (device 0 / 1) |
|---|---|---|---|
| Move | WASD | Arrows | D-pad / left stick |
| LP MP HP | U I O | Numpad 7 8 9 | X Y LB |
| LK MK HK | J K L | Numpad 4 5 6 | A B RB |

Training keys:

- **F1** hitboxes (red) / hurtboxes (green) / pushboxes (blue)
- **F2** or **R** reset round
- **F3** infinite HP on/off
- **F5** P2 dummy ↔ human (this is local 1v1)
- **F6** dummy stand ↔ crouch

## Architecture

Combat is a **fixed 60Hz tick**. Rendering may run at any rate. The sim does not use `_physics_process`, `delta` inside a tick, `Area2D`, or Godot physics bodies.

```
View (scenes/match)          Sim (scripts/combat)
LocalPoller / Dummy   -->    CombatLoop.advance
FighterView / HUD     <--    MatchSim.tick(InputFrame, InputFrame) -> CombatState
```

- Positions are **integer subpixels** (`65536 = 1 pixel`) so Phase 4 can roll this same `MatchSim.tick` back. Do not add netcode here.
- `CombatState` / `FighterState` are plain data. Views read them; they never write combat numbers.
- Moves live on `CharacterDef` as `MoveDef` resources (startup / active / recovery, boxes, damage, hitstun, hitstop). A new character is data plus sprites, not a rewrite of `FighterSim`.

Read the file headers in [`scripts/combat/combat_loop.gd`](scripts/combat/combat_loop.gd), [`scripts/combat/match_sim.gd`](scripts/combat/match_sim.gd), and [`scripts/combat/character_def.gd`](scripts/combat/character_def.gd).

## How to add a character

1. Duplicate the builder in [`scripts/combat/character_library.gd`](scripts/combat/character_library.gd) (or save a `CharacterDef` `.tres` with its own `MoveDef` array).
2. Put stats, hurt/push boxes, and an `Array[MoveDef]` on that resource. Optional: reuse `MovesetBuilder.build(range_scale, startup_add)` for placeholder normals.
3. Point [`scenes/match/training.gd`](scenes/match/training.gd) at the new def (`match_sim.setup(p1, p2, stage)`).
4. Do not subclass `FighterSim` for a new character.

Folders: `data/characters/<id>/` is for that character's resources and, later, sprites.

## How placeholders get replaced

Rook and Pawn are **colored rectangles with initials**. Keep `CharacterDef`. In `FighterView`, swap the `ColorRect` for a `Sprite2D` / `AnimatedSprite2D` that uses `MoveDef.sprite_key`. Do not fork the state machine to add art.

## Director defaults (Phase 1)

| Choice | Default |
|---|---|
| Engine | Godot 4.3 GDScript, features pinned to 4.3 |
| Boot | Training scene, no menus |
| Cast | Rook (RK, red, faster/shorter) vs Pawn (PN, blue, slower/longer) |
| Buttons | 6-button; standing / crouching / jumping LP–HK (18 moves each) |
| Missing systems | No block, throw, special, meter, motions |
| Health | 10000 HP; L→M→H gatling on hit; 10%/hit damage scaling |
| Hitstop | 8 / 10 / 12 for L / M / H |
| Jump | Single jump, 2f landing recovery |
| Dummy | Stand or crouch; infinite HP on by default |
| Stage | Flat 2400×720-view, invisible walls |
| Autoload | `DebugFlags` only; the loop lives on the match scene |

## Layout

```
assets/                 art later (Imagine)
data/characters/        per-character resources
data/stages/blank.tres
scenes/match/           views only
scripts/combat/         60Hz sim
scripts/input/          InputFrame pollers
autoload/debug_flags.gd
tests/run_tests.gd
```
