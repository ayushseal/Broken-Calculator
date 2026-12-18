# HEIR_CHARACTER_SPEC.md
## Character A: *The Heir* (Playable Protagonist) — ₹0 Production Specification

**Role:** Playable 3rd-person protagonist (no spoken lines yet; primarily drives comedic physical & facial reactions alongside calculator interaction)  
**Target Identity:** Indian (Bengali) male, approx. **21–23 years old**, college student in a nostalgic middle-class household  
**Production Tooling:** MakeHuman + MPFB2 (`v2.0.15+`) in Blender `4.2 LTS+` → `.glb` → Godot `4.6.3`  
**Existing Integration Contract:** Must implement/preserve the `scenes/characters/candidate_visual.gd` API attached under `scenes/player/player.tscn` (`CharacterBody3D`, capsule `radius = 0.35`, `height = 1.7`, rotated `180°` around Y).

---

## 1. Visual Design & Bengali Household Proportions

| Attribute | Target Specification | MPFB2 Configuration Guidance |
|---|---|---|
| **Age & Build** | **22 years old**, athletic-lean everyday college student (not bodybuilder or fashion-model proportions) | *Macrodetails:* Age slider `~0.22–0.28` (`21–23` yrs); Muscle `~0.38–0.45`; Weight `~0.42–0.48` (lean-average); Height `~1.72–1.75 m` (matches `player.tscn` `1.7 m` collision capsule cleanly). |
| **Phenotype / Facial Structure** | Believable South Asian / Bengali facial proportions (medium nose bridge, expressive eyebrows, slight jaw softness rather than hyper-chiseled Western hero jaw) | *Macrodetails → Phenotype weights:* Start around **`Asian 0.55–0.65 / Caucasian 0.35–0.45 / African 0.00–0.05`**, then refine via MPFB2 Face/Nose/Eye/Cheek sliders against real Bengali young-adult photo references. *(MakeHuman lacks a standalone "South Asian" preset; blending Caucasian + Asian + targeted nose/eye/lip sliders achieves realistic Indian features).* |
| **Skin Tone & Material** | Warm **wheatish / medium-brown Indian skin** with subtle natural variation (warm olive-amber undertone, matte afternoon household lighting) | Start from a CC0 base skin in **`skins02`** or system assets; convert MPFB2 **`Enhanced`** material (`pore` Voronoi bump kept subtle for youth) → simplified `Principled BSDF` (`Base Color` tinted warmly via `colorMixIn` or GIMP texture grade + subtle `Roughness` `~0.55–0.65` + `Normal Map`), avoiding plastic shine under `SunLight`/`WarmFillLight`. |
| **Hair & Eyebrows** | Natural thick black/dark-brown casual short-to-medium wavy or slightly messy student hair + full dark natural eyebrows | Select game-friendly low-poly hair from CC0 **`hair01`** (e.g., `cortu_short_messy_hair` or `culturalibre_hair_01`/`02`—verify silhouette in Blender) + core CC0 `eyebrow001`–`012` matching `faceunits01` deformation. |
| **Everyday Household Clothing** | Casual middle-class home attire: **collared half-sleeve polo or faded cotton crew-neck T-shirt** (faded green, mustard-ochre, or muted cream per `ART_DIRECTION.md`) + **relaxed cotton trousers/chinos or home jeans** + bare feet / simple house chappals or casual sandals | Source from MPFB2 **`shirts01` / `shirts03`** and **`pants01` / `pants02`** (audit exact per-asset license inside pack: prefer **CC0**, record **CC-BY** author in `ASSET_MANIFEST.md` only if no CC0 piece fits). Recolor diffuse map to match `ART_DIRECTION.md` warm palette. |

---

## 2. Geometry, LOD, and Material Budgets (Intel Iris Xe Target)

| Metric | Target Limit | Notes |
|---|---|---|
| **Visible Character Triangles (LOD0)** | **`14,000 – 20,000 tris`** total (body after masking + hair + eyebrows/eyes + shirt + pants + footwear) | Default MakeHuman basemesh is ~`13,380` verts before cloth masking. Use **Create Export Copy** with mask modifiers to delete hidden torso/leg geometry beneath clothes; downscale hair/shoes only if total exceeds `25k`. (Current temp mesh is `300,000` tris — this reduces vertex cost by **~15×**). |
| **Godot LODs** | Use Godot `MeshInstance3D` import LOD generation (matching `ASSET_MANIFEST.md` pipeline) | Ensures distant hallway/corner shots drop smoothly below `5,000` tris. |
| **Material Slots** | **Max `4–5`** (`Body_Skin`, `Eyes_Lashes`, `Hair`, `Shirt`, `Pants_Shoes`) | Keep single-UV `Principled BSDF` textures (`Albedo`, optional `Roughness` / `Normal`); avoid multi-layer Cycles-only skin shaders. |
| **Texture Dimensions** | **`1024×1024`** for Skin & Shirt/Pants (`512×512` for Hair/Eyes) | Compressed via Godot `VRAM Compressed` (BPTC/BC7) at import. Estimated total VRAM footprint: **`~12–16 MiB`**. |
| **Foot Grounding** | Soles tangent to **`y = 0.0`** local origin in T-Pose (`Blender Z = 0`) | Fixes the current temporary asset's imperfect foot contact inside `player.tscn`. |

---

## 3. Skeleton & Articulation Requirements (`GameEngine` Rig)

- **Rig Preset:** MPFB2 **`GameEngine`** (~`53–56` deformation bones, zero control-rig clutter).
- **Required Bone Groups Verified:**
  - **Root / Pelvis / Torso:** `pelvis` / `hips`, `spine_01`, `spine_02`, `spine_03`, `neck_01`, `head`.
  - **Arms:** `clavicle_l`/`r`, `upperarm_l`/`r`, `lowerarm_l`/`r`, `hand_l`/`r`.
  - **Full Articulated Fingers (15 bones per hand = 30 finger bones):**
    - `thumb_01..03_l` & `thumb_01..03_r`
    - `index_01..03_l` & `index_01..03_r`
    - `middle_01..03_l` & `middle_01..03_r`
    - `ring_01..03_l` & `ring_01..03_r`
    - `pinky_01..03_l` (or `little_01..03_l`) & `_r`
  - **Legs & Feet:** `thigh_l`/`r`, `calf_l`/`r`, `foot_l`/`r`, `ball_l`/`r`.
- **Why Fingers Matter for *The Heir*:** Allows authentic keypad pressing/pointing during desk close-ups, head-scratching near temples, and genuine facepalm contact without mitten-hand clipping.

---

## 4. Facial Shape Keys & Expression Presets

Load **`faceunits01`** (54 ARKit face units, **CC0**) + **`visemes01`** (22 visemes, **CC0**) onto the basemesh before running **Create Export Copy** (ensuring interpolation across facial accessories/eyebrows where applicable):

| Gameplay / Comedy State | Primary ARKit Shape Keys (`faceunits01`) | Visual Goal |
|---|---|---|
| **Neutral / Idle** | Subtle micro-blink (`eyeBlinkLeft`/`Right` 0.0 -> 1.0 periodic timer in GDScript) | Breaks mannequin stare; makes close-ups feel alive. |
| **Inspecting Clue / Calculator** | `browInnerUp` (0.35), `eyeSquintLeft`/`Right` (0.25), `mouthPressLeft`/`Right` (0.2) | Focused squint while reading Dadu's sticky notes. |
| **Confused (`&"confused"`)** | `browInnerUp` (0.7), `browDownRight` (0.35 asymmetric), `mouthFrownLeft`/`Right` (0.3), `mouthShrugLower` (0.4), `jawOpen` (0.12) | Genuine disbelief at `7 ÷ 1 = 18` weirdness. |
| **Frustrated / Defeat (`&"frustrated"`)** | `browDownLeft`/`Right` (0.8), `noseSneerLeft`/`Right` (0.4), `mouthFrownLeft`/`Right` (0.75), `eyeSquintLeft`/`Right` (0.55) | Exasperated groan when Baba roasts him or ERR pops up. |
| **Victory / Relief (`&"celebrate"`)** | `mouthSmileLeft`/`Right` (0.85), `cheekSquintLeft`/`Right` (0.5), `browOuterUpLeft`/`Right` (0.4), `jawOpen` (0.25) | Genuine relief when target hits cleanly. |

---

## 5. Script & Scene Integration Contract (`candidate_visual.gd`)

The new `.glb` / `.tscn` wrapper for *The Heir* MUST keep the exact public interface already called by `scripts/player/player_controller.gd` and `scripts/world/living_room.gd`:

1. **Preserve movement constants/orientation:** Works inside `VisualMesh` (`rotation_degrees.y = 180` or native `+Z`/`-Z` corrected cleanly in `.tscn`) with `walk_speed = 1.6`, `sprint_speed = 3.8`.
2. **`set_locomotion(speed: float, sprinting: bool) -> void`:** Cross-fades cleanly via `AnimationTree` (`BlendSpace1D` or state machine) between:
   - `idle` (`speed <= 0.1`)
   - `walk` (`0.1 < speed`, `!sprinting`)
   - `run` (`sprinting`)
3. **`play_reaction(state: StringName, duration: float = 1.0) -> void`:** Drives BOTH body animation (`AnimationPlayer`/`AnimationTree` one-shot or upper-body blend) AND facial Blend Shapes on `MeshInstance3D`:
   - `&"inspect"` (inspecting desk / study notebook / TV)
   - `&"scratch_head"` / `&"confused"` (head scratch + asymmetric confused brow)
   - `&"frustrated"` / `&"facepalm"` (slumped shoulders / facepalm + frown)
   - `&"interact_calc"` (seated/leaning keypad tap pose using index finger)
   - `&"celebrate"` (victory fist pump + broad smile)
   - `&"defeat"` (head drop + sigh pose)
