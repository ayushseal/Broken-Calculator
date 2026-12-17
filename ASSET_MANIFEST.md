# ASSET MANIFEST — THE BROKEN CALCULATOR: DADU'S LAST TEST

All assets must have documented origin, licence, and approval status. No unlicensed third-party assets or external runtime dependencies are permitted.

## Realism feasibility revision — 2026-12-18

The earlier `production` labels below describe the old stylized milestone. The old human
models and room are **legacy placeholders**, not accepted production art under the new brief.
All new feasibility assets are excluded from the shipping export preset. The main game retains
the original art until a full character replacement passes its quality gates.

| Asset | Local path | Source / creator | Licence / provenance | Current acceptance |
|---|---|---|---|---|
| Casual adult rigged candidate | `assets/feasibility/character/man-in-t-shirt-rigged.glb` | [Grab3D](https://grab3d.com/models/characters/man-in-t-shirt/) | CC0; Meshy-generated base/textures, provider cleanup in Blender; local LICENSE.txt and source-manifest.json | Imported and rendered; 24 bones, walk/run, 300,000 source triangles, three 2048px textures. Not approved as Heir/Baba: no finger or facial rig, generic identity, close-up quality insufficient. |
| Painted Wooden Chair 02 | `assets/feasibility/painted_chair/` | [Poly Haven / Kirill Sannikov](https://polyhaven.com/a/painted_wooden_chair_02) | [CC0](https://polyhaven.com/license); source metadata in docs/feasibility/painted-chair-files.json | Household candidate, glTF + binary + diffuse / OpenGL normal / packed AO-rough-metal textures. 1K download variant. |
| Wooden Chair 01 | `assets/feasibility/chair/` | [Poly Haven / Jake Mobley](https://polyhaven.com/a/WoodenChair_01) | CC0; source metadata in docs/feasibility/chair-files.json | Rejected for household use after in-engine review: 2.3m tall Gothic chair. Retained only as an excluded import sample. |
| Lighting experiment | `scripts/feasibility/realism_lab.gd` | Original project code | Original | AgX, restrained SSAO, warm spotlight approximating window bounce; no baked or dynamic GI claimed. |
| GPU captures and measurement harness | `tests/capture_feasibility.gd`, `docs/feasibility/` | Actual Godot Forward+ framebuffer and wall-clock measurements | Original captures containing the CC0 candidate assets | Evidence only; excluded from export. |

Character SHA-256: `fd28741177f5dda9942aa444b3035d11d07d80f7b70044445ececb1586d98d5f`.
User confirmed licensed third-party and AI-assisted assets are allowed, with no event restrictions.
No files were purchased and no runtime network calls were added.

## Status Legend
- `greybox`: Godot primitive placeholder in active use.
- `concept`: Concept reference sheet (not shipped in runtime `.pck`).
- `production`: Custom production asset validated in-engine.
- `planned`: Scheduled for upcoming Phase II milestones.

---

## 1. Concept References (Excluded from Runtime Build)
| Asset ID | Path | Kind | Tool / Source | Licence | Notes |
|---|---|---|---|---|---|
| `ref_calc_hero` | `docs/concept/hero_calculator_concept.png` | `ai_concept_reference` | Antigravity `image-generator` | Project Reference | Approved hero calculator design target |
| `ref_living_room` | `docs/concept/living_room_style_board.png` | `ai_concept_reference` | Antigravity `image-generator` | Project Reference | Approved Bengali household diorama style board |

---

## 2. Hero & Environment Textures / Shaders (Shipped)
| Asset ID | Path | Status | Source / Tool | Licence | Notes |
|---|---|---|---|---|---|
| `tex_calc_wear` | `assets/textures/calc_wear_detail.png` | `production` | Python + Pillow deterministic generator | Original (CC0) | 512×512 seamless plastic grain & edge scuff map |
| `shd_worn_plastic` | `assets/shaders/worn_plastic.gdshader` | `production` | Original GDScript/Shader | Original | Subtle edge wear, micro-grain, roughness variation |
| `shd_lcd_screen` | `assets/shaders/lcd_screen.gdshader` | `production` | Original GDScript/Shader | Original | Segmented LCD pixel grid, depth shadow, glitch FX |

---

## 3. 3D Models & Characters
| Asset ID | Name | Category | Status | Source / Tool | Licence | Notes |
|---|---|---|---|---|---|---|
| `prop_calc_vintage` | Dadu's Broken Calculator (`scenes/props/calculator_3d.tscn`) | Hero Prop | `production` | Procedural Godot `ArrayMesh` (`CalculatorMeshBuilder`) + `SubViewport` LCD | Original | Wedge body, recessed LCD/tray, solar strip, 19 beveled keys, 6 pixel faces |
| `char_heir` | The Heir (`scenes/characters/heir_character.tscn`) | Character | `production` | Procedural articulated Godot rig + `AnimationPlayer`/`AnimationTree` | Original | 7 animation states (`idle`, `walk`, `run`, `inspect`, `confused`, `frustrated`, `celebrate`) |
| `char_baba` | Baba (`scenes/characters/baba_character.tscn`) | Character | `production` | Procedural articulated Godot rig + `AnimationPlayer`/`AnimationTree` | Original | 7 animation states (`arms_crossed_idle`, `foot_tap`, `check_watch`, `head_shake`, `facepalm`, `approve`, `handover`) |
| `prop_calc_casio` | Casio fx-991CW Box | Hero Prop | `production` | Stylized Godot BoxMesh on grounded walnut shelf | Original | Blue/cream box prop |
| `env_living_room` | Living Room (`scenes/world/living_room.tscn`) | Environment | `production` | Stylized Bengali household props + `CPUParticles3D` dust motes | Original | Desk, sofa, bookshelf+books+radio, fan hub+blades, TV, clock, calendar, merit chart, window+curtains |
| `env_dadu_study` | Dadu's Study (`scenes/world/dadu_study.tscn`) | Environment | `production` | Enclosed study + workbench, notebook, side table, cassette player | Original | Connected via StudyDoor |

---

## 4. Audio (Procedural Offline)
| Asset ID | Name | Bus | Status | Source | Licence |
|---|---|---|---|---|---|
| `audio_procedural` | `scripts/audio/audio_manager.gd` (`AudioStreamWAV`) | `SFX`, `Voice`, `Ambience`, `Music` | `production` | Original GDScript PCM synthesis | Original |
