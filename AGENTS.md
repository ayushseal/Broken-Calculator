# AGENTS.md — Project Instructions for *The Broken Calculator: Dadu's Last Test*

## 1. Mandatory First Step
Before writing or modifying game code, scenes, or assets, **always read the `router` skill first** (`c:\Users\Ayush\.antigravity-ide\Hojoborolo\.agents\skills\router\SKILL.md`) and load only the specific Godot/gamedev skills relevant to the current task.

## 2. Engine & Architecture Rules
- **Engine:** Godot 4.x (GDScript 2.0, strict static typing).
- **Offline First:** Never introduce external APIs, cloud services, or runtime AI dialogue generation. All puzzles, dialogue, and assets must work 100% offline.
- **No Arbitrary Eval:** Never use `Expression` or dynamic code execution for player calculator input. All math must go through `res://scripts/puzzle/expression_parser.gd`.
- **Separation of Concerns:** Keep puzzle logic (`res://scripts/puzzle/`), dialogue data (`res://scripts/dialogue/`), player/camera (`res://scripts/player/`), and UI (`res://scenes/ui/`) decoupled via typed signals.

## 3. Art & Asset Rules
- Follow `ART_DIRECTION.md` (realistic Bengali household, licensed production meshes, warm afternoon light, AgX tonemapping; supersedes the former low-poly direction).
- Record every asset in `ASSET_MANIFEST.md` with source and licence before shipping.
- Do not generate large batches of assets before validating the hero style in-engine.

## 4. Verification Rules
- After creating, moving, or editing `.tscn` or `.gd` files, run:
  `python .agents/skills/godot-nodes-scenes/scripts/check_godot_project.py . --json`
- When Godot is available, run:
  `godot --headless --path . --import`
  `godot --headless --path . --script res://tests/test_runner.gd`
- Never claim a test passed unless you actually ran it after your final edit and observed it pass.
