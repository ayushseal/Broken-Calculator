# CHARACTER_VERIFICATION_CHECKLIST.md
## Detailed Technical Verification Checklist (₹0 MPFB2 → Mixamo → Godot `4.6.3` Pipeline)

**Usage:** Gate every milestone before approving *The Heir* and *Baba* for main-scene integration. Every check requires direct visual or command-line observation—never mark a box based on assumption.

---

## 1. Software, License & Tooling Gate (₹0 Compliance)

- [ ] **Total Direct Asset/Software Spend == ₹0:** Zero paid plugins (*Auto-Rig Pro* excluded), zero paid character stores, zero active subscriptions.
- [ ] **Blender Version Confirmed (`>= 4.2 LTS`):** Blender runs locally; MPFB2 (`v2.0.15+`) installed cleanly via *Edit → Preferences → Get Extensions* with zero legacy 3.x zip conflicts.
- [ ] **Core Functional Packs License Audited:** `makehuman_system_assets`, `faceunits01`, `visemes01`, `skins02`, `hair01`, `bodyparts05` verified **CC0** (or any **CC-BY** garment/glasses item explicitly logged with author & attribution text in `ASSET_MANIFEST.md`).
- [ ] **Mixamo Redistribution Rule Enforced:** Only imported `.res` `AnimationLibrary` / game-packaged tracks live inside redistributable repo/build paths; raw Mixamo `.fbx` source downloads are excluded from public asset packs.
- [ ] **Meshy Free Exclusion Verified:** No Meshy Free untextured/CC-BY-4.0 mesh mistakenly treated as a hero rig.
- [ ] **100% Offline Runtime Confirmed:** Disconnecting workstation internet does not break loading, lip-sync, reactions, or animations in Godot.

---

## 2. MPFB2 `faceunits01` & Visemes Installation Verification (Blender)

- [ ] **Packs Recognized in MPFB2:** `faceunits01`, `visemes01` (and optionally `visemes02`) appear under **MPFB → Operations → Face operations → Facial shape key packs**.
- [ ] **Shape Key Count Verified on Basemesh:** Clicking *"Load face shape keys"* adds **54 `faceunits01` ARKit shape keys** + **22 `visemes01` visemes** (all defaulting to value `0.0`).
- [ ] **Visual Deformation Sanity Check (Blender):**
  - [ ] `eyeBlinkLeft` / `eyeBlinkRight` = `1.0` closes upper eyelids cleanly without eyeball z-fighting.
  - [ ] `browOuterUpRight` = `1.0` lifts right eyebrow cleanly (essential for Baba's eyebrow gag); eyebrow mesh moves with forehead skin!
  - [ ] `jawOpen` = `0.6` opens lower jaw cleanly without teeth/tongue clipping through chin or Baba's moustache (`bodyparts05`).
  - [ ] `mouthSmileLeft` / `mouthFrownLeft` deform lips naturally without pinched cheek vertices.

---

## 3. Finger-Bone & Skeleton (`GameEngine`) Verification (Blender & Godot)

- [ ] **Rig Type Verified:** Character uses **`GameEngine`** rig (NOT `Default`, NOT `Rigify`), containing `~53–56` deformation bones.
- [ ] **All 30 Finger Bones Present & Weighted:**
  - [ ] Left Hand: `thumb_01_l`..`03_l`, `index_01_l`..`03_l`, `middle_01_l`..`03_l`, `ring_01_l`..`03_l`, `pinky_01_l`..`03_l` (15 bones).
  - [ ] Right Hand: `thumb_01_r`..`03_r`, `index_01_r`..`03_r`, `middle_01_r`..`03_r`, `ring_01_r`..`03_r`, `pinky_01_r`..`03_r` (15 bones).
- [ ] **Pose Test in Blender Pose Mode:** Curling `index_01..03_r` into a fist or pointing at Dadu's calculator bends fingers smoothly without torn palm weights or collapsed knuckles.
- [ ] **Clean T-Pose & Grounding:** Character rest pose is a symmetrical T-Pose with shoe/foot soles flush at local `Z = 0.0` (Blender) / `Y = 0.0` (Godot).

---

## 4. Blender Optimization & glTF (`.glb`) Export Preservation Gate

- [ ] **Hidden Geometry Culled Safely:** **Create Export Copy** baked mask modifiers / deleted torso & leg triangles occluded by clothing, **without corrupting facial shape keys**.
- [ ] **Material Conversion Verified:** All `Enhanced` / `MakeSkin` procedural nodes replaced with clean `Principled BSDF` image textures (`Albedo`, `Roughness`, optional `Normal`). Skin does not look black, grey, or wet-plastic in Blender Material Preview.
- [ ] **Polygon & Texture Budget Verified (per character):**
  - [ ] Total visible LOD0 triangles: **`14,000 – 22,000 tris`** (<= `25,000` hard cap).
  - [ ] Material slots: **`<= 5`**.
  - [ ] Texture sizes: **`<= 1024×1024`** for skin/clothes, **`<= 512×512`** for eyes/hair/props.
- [ ] **CRITICAL Exporter Flag Check:**
  - [ ] `Format`: `glTF Binary (.glb)`
  - [ ] `Apply Modifiers`: **UNCHECKED** (mandatory so shape keys are NOT stripped!)
  - [ ] `Shape Keys`: **CHECKED**
  - [ ] `Export Deformation Bones Only`: **CHECKED**
  - [ ] `+Y Up`: **CHECKED**
- [ ] **Round-Trip Verification:** Re-open the exported `.glb` in a fresh blank Blender scene (`File → Import → glTF 2.0`) and confirm **all `faceunits01` + `visemes01` shape keys, `GameEngine` bones, finger weights, and PBR textures survived export cleanly**.

---

## 5. Mixamo Animation Retargeting & Godot `4.6.3` Import Compatibility Gate

- [ ] **Godot `4.6.3` Clean Import:** Dropping `.glb` into `res://assets/characters/` imports with **0 import errors/warnings** in Output log.
- [ ] **Blend Shapes Visible in Godot Inspector:** Selecting character `MeshInstance3D` shows `Blend Shapes` list containing `browDownLeft`, `eyeBlinkLeft`, `jawOpen`, `viseme*`/`aa_02` keys; scrubbing `blend_shapes/browOuterUpRight` from `0.0` to `1.0` in the Godot 3D viewport visually raises the eyebrow!
- [ ] **`SkeletonProfileHumanoid` BoneMap Complete:**
  - [ ] Character `Skeleton3D` uses `SkeletonProfileHumanoid` `BoneMap` with **0 critical unmapped bones** across `Body`, `LeftHand`, and `RightHand` (all 30 finger slots mapped!).
  - [ ] Mixamo source `.fbx` (`Animation Library` import) uses `SkeletonProfileHumanoid` `BoneMap` with matching rest-pose silhouette (`Rest Fixer` checked if needed).
- [ ] **No Twisting / Arm Collapse / Root Drift:**
  - [ ] `Walk` and `Run` play with natural arm swing (no elbows twisted backward or crushed into ribs).
  - [ ] Character stays centered inside `player.tscn` capsule (`walk_speed = 1.6`, `sprint_speed = 3.8`) over 30 seconds of continuous running (`In Place` verified; zero sliding drift).
  - [ ] Foot soles contact living-room floor cleanly without floating or sinking ankle-deep.
- [ ] **All Required Gameplay States Verified:**
  - [ ] *The Heir*: `idle`, `walk`, `run`, `inspect`, `confused`/`scratch_head`, `frustrated`, `facepalm`, `interact_calc`, `celebrate`, `defeat`.
  - [ ] *Baba*: `arms_crossed_idle`, `foot_tap`, `check_watch`, `head_shake`, `eyebrow_raise`, `facepalm`, `approve`, `handover`, plus subtitle/audio lip-flap test.
- [ ] **Existing Gameplay & Signal Contracts Preserved:** `candidate_visual.gd` (`set_locomotion`, `play_reaction`) and `BabaCharacter.play_reaction` work without modifying `ExpressionParser`, `PuzzleGenerator`, or `KeyMappingManager`.

---

## 6. Performance Verification Gate (720p & Presentation Resolution)

Test both characters **simultaneously visible in `scenes/world/living_room.tscn`** on the target hardware profile (**Intel i5-1335U, Intel Iris Xe Graphics, `7.69 GiB RAM`**):

- [ ] **Baseline Automated Checks Pass:**
  - [ ] `python .agents/skills/godot-nodes-scenes/scripts/check_godot_project.py . --json` → **0 errors**
  - [ ] `godot --headless --path . --import` → **0 script/import/shader errors**
  - [ ] `godot --headless --path . --script res://tests/test_runner.gd` → **all existing gameplay, UI, and audio bus tests pass**
- [ ] **720p Target (`1280×720`, VSync ON / Presentation Profile):**
  - [ ] Sustained **`60 FPS`** (`<= 16.6 ms` frame time) in living-room idle, walking/sprinting, and calculator close-up transitions.
  - [ ] Total VRAM stays well within Iris Xe shared memory comfort (`<= 280 MiB` total scene + both characters, compared to `228–237 MiB` existing baseline).
  - [ ] Draw calls increase by `<= 15` over existing `482` living-room baseline.
- [ ] **Presentation Resolution (`1920×1080` fullscreen/windowed, or `720p` crisp upscale):**
  - [ ] Check frame time remains responsive (`>= 45–60 FPS` without micro-stutter during camera push-in to calculator or Baba close-up reactions).
  - [ ] Facial expressions (`eyebrow_raise`, `facepalm`, `confused`), finger presses on keypad, and cloth/hair silhouettes read clearly at both desk close-up distance (`~0.8–1.5 m`) and third-person exploration distance (`~2.5–3.5 m`).
- [ ] **Screenshot & Human Playtest Gate:** Capture and visually inspect screenshots of Living Room idle, Heir calculator interaction, Baba close-up (`eyebrow_raise` / `check_watch`), and Finale handover before shipping Phase III.
