# DEVELOPMENT ROADMAP — THE BROKEN CALCULATOR: DADU'S LAST TEST

## Active realism overhaul — 2026-12-18

The milestone history below predates the user's new realism brief. See
[the feasibility report](docs/feasibility/REPORT.md) for current evidence and priorities.
Real rigged character and PBR chair import, actual GPU screenshots, lighting experiment,
performance measurements and regression checks are implemented in an isolated lab.
Production character identity, facial/finger rigs, foot contact, room replacement and
cinematic integration are still outstanding. Do not treat legacy production labels as
approval against the new photorealism target.

## Phase 1: Pre-Production (Current — Complete)
- [x] Tooling & skill audit
- [x] Core design, art direction, audio, puzzle, and asset documentation
- [x] `AGENTS.md` project guardrails

## Phase 2: Playable Vertical Slice (Complete)
- [x] Godot 4 project setup (`project.godot`, input map, layers, autoloads)
- [x] Pure GDScript puzzle engine (`KeyMappingManager`, `ExpressionParser`, `PuzzleGenerator`, `PuzzleValidator`, `CalculatorEngine`, `ChallengeManager`)
- [x] Greybox Living Room 3D scene (warm lighting, desk, ceiling fan, clue note, Baba placeholder)
- [x] Third-person player (`CharacterBody3D`) + smooth orbit/follow camera + desk focus camera transition
- [x] Interactive 3D Calculator with animated physical keys and LCD display
- [x] Context-sensitive Baba dialogue & Calculator personality UI
- [x] Headless test suite (`tests/test_runner.gd`) + static project validation

## Phase 3: Production Assets (Requires Blender)
- [ ] Model & rig The Heir, Baba, and Hero Calculator in Blender
- [ ] Author Living Room furniture & nostalgic Indian household props
- [ ] Import `.glb` assets into Godot, configure `AnimationTree` state machines
- [ ] Add dust mote `GPUParticles3D` and subtle camera/button juice

## Phase 4: Gameplay Expansion (Complete)
- [x] Implement all 5 stages with escalating mappings, precedence, and parentheses
- [x] Add Dadu's Study scene with workbench and cassette player clues
- [x] Implement Final Examination lighting/camera/audio mode
- [x] Score, streak, countdown timer, and progressive hint system

## Phase 5: Audio & Polish (Complete)
- [x] Offline procedural SFX, ambience, Baba reaction bark, and nostalgic chord loop
- [x] Configure `AudioServer` buses and sidechain Voice-over-Music ducking
- [x] Pause & Settings menu (Bus volume sliders, Reduce Shake accessibility toggle, Restart/Quit)
- [x] Ending sequence (`Inheritance Earned` certificate & Play Again)

## Phase 6: Testing & Release Build (Verified)
- [x] 200-puzzle fuzz/stress test across all 5 stages
- [x] Multi-resolution UI layout test (`tests/test_ui_layout.gd`)
- [x] `export_presets.cfg` configured & `.pck` pack smoke-tested
- [ ] Standalone `.exe` export (requires Godot 4.6.3 export templates installed via Editor > Manage Export Templates)
