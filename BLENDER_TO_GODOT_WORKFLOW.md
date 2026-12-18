# BLENDER_TO_GODOT_WORKFLOW.md
## End-to-End ₹0 Character Pipeline: MPFB2 + Blender → GLB → Mixamo + Godot `4.6.3`

**Scope:** Reproducible production runbook for *The Heir* and *Baba*.  
**Important Rule:** Complete every verification gate in [CHARACTER_VERIFICATION_CHECKLIST.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/CHARACTER_VERIFICATION_CHECKLIST.md) before replacing `scenes/characters/candidate_visual.tscn` or `scenes/characters/baba_character.tscn` in the main project.

---

## Stage 1 — Zero-Cost Environment Setup (Offline Workstation Prep)

1. **Install Blender `4.2 LTS` or `4.5 LTS`** (₹0, GPLv3, `https://www.blender.org/download/`).
   - *Reason:* MPFB2 `v2.x` transitioned to the Blender Extensions Platform, which requires **Blender `4.2+`**. (Also removes risk of legacy 3.x plugin conflicts).
2. **Install MPFB2 Official Extension:**
   - Launch Blender → *Edit → Preferences → Get Extensions* → enable online repository lookup → search **`MPFB`** → install (`v2.0.15` or newer; official page: `https://extensions.blender.org/add-ons/mpfb/`).
3. **Download Verified CC0 Asset Packs from MakeHuman Static Archive:**
   - Source index: `https://static.makehumancommunity.org/assets/assetpacks.html`
   - Required baseline packs:
     - `makehuman_system_assets` (**CC0** — core clothes, eyebrows, eyes, eyelashes)
     - `faceunits01` (**CC0** — **54 ARKit** facial shape keys)
     - `visemes01` (**CC0** — **22 Microsoft** speech visemes)
     - `visemes02` (15 Meta/VR visemes — optional, check pack page license on download)
     - `skins02` (**CC0** — male natural skin textures)
     - `hair01` (**CC0** — low-poly hair assets)
     - `bodyparts05` (**CC0** — beards & moustaches, for Baba)
     - `shirts01` / `shirts03`, `pants01` / `pants02`, `glasses01` (audit individual item license inside each `.mhclo`/pack page before locking final wardrobe; prefer **CC0**, log any **CC-BY** author in `ASSET_MANIFEST.md`).
4. **Load Packs into MPFB2:**
   - Open `N`-Panel in 3D Viewport → **MPFB** tab → **Apply Assets → Library Settings → Asset Packs** → install each downloaded `.zip`.

---

## Stage 2 — Character Authoring in Blender (MPFB2)

Follow [HEIR_CHARACTER_SPEC.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/HEIR_CHARACTER_SPEC.md) and [BABA_CHARACTER_SPEC.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/BABA_CHARACTER_SPEC.md) in separate `.blend` source files (e.g., `heir_source.blend`, `baba_source.blend`):

1. **Create Human & Phenotype Sliders:**
   - Start new character in **MPFB → New Human** (or *From scratch*):
     - Dial **Age**, **Weight**, **Muscle**, **Height** (`~1.73 m` Heir, `~1.69 m` Baba).
     - Dial **Macrodetails → Phenotype** (`Asian ~0.55–0.65`, `Caucasian ~0.35–0.45`, `African ~0.00–0.05`) + targeted nose, eye fold, brow, cheek, and lip sliders.
2. **Attach Rig (`GameEngine`) & Enforce Clean T-Pose:**
   - Under **Rigging → Add Rig**, choose **`GameEngine`** (do NOT select `Rigify` or `Default` complex rigs).
   - Verify **30 finger bones** (`thumb_01..03`, `index_01..03`, `middle_01..03`, `ring_01..03`, `pinky_01..03` on `_l`/`_r`) plus `clavicle_l`/`r`, `upperarm_l`/`r`, `spine_01..03`, `neck_01`, `head`.
   - Put the character in a clean **T-Pose** (arms horizontal at shoulder height, palms facing down, legs straight shoulder-width apart) and verify soles sit cleanly at **`Z = 0.0`**. *(Matching Mixamo's T-Pose rest orientation prevents shoulder twisting in Godot!)*
3. **Equip Clothes, Hair, Eyes, Eyebrows, Moustache & Props:**
   - Attach eyes, eyebrows (`eyebrow001`–`012`), hair (`hair01`), shirt (`shirts01`/`03`), trousers (`pants01`/`02`), footwear, and (for Baba) moustache (`bodyparts05`) + optional low-poly CC0 wristwatch parented to `lowerarm_l`.
4. **Load Facial Shape Key Packs (`faceunits01` + `visemes01`/`visemes02`):**
   - Select the character basemesh (`Human`).
   - Open **MPFB → Operations → Face operations** (*Facial shape key packs*).
   - Check **`faceunits01`** and **`visemes01`** (and **`visemes02`** if installed) → click **"Load face shape keys"**.
   - Test 3–4 sliders manually in Blender (*Object Data Properties → Shape Keys*: e.g., `browOuterUpRight`, `eyeBlinkLeft`, `jawOpen`, `mouthSmileLeft`) to verify clean facial deformation without eyeball/eyebrow clipping.
5. **Convert Procedural Skin/Clothes Materials for glTF 2.0:**
   - MPFB2 **`Enhanced`** / `MakeSkin` node trees contain procedural Voronoi pores/SSS mixing that **glTF exporters cannot read**.
   - Switch or bake every material to a clean **`Principled BSDF`** setup with explicit image textures:
     - `Base Color` → `Albedo` (`1024×1024` sRGB PNG, warm Indian wheatish undertone tuned for afternoon light)
     - `Roughness` → `Roughness` map (`Non-Color`, or constant scalar `~0.58–0.68` on skin, `~0.8` on cotton fabric)
     - `Normal` → `Normal Map` node (`Non-Color` texture if present)
   - Remove unsupported procedural/Mix/Cycles nodes so the character looks identical in Blender Material Preview (Eevee) and Godot Forward+.
6. **Generate Clean Game Mesh via MPFB "Create Export Copy":**
   - Save your parametric `.blend` source file first!
   - Run **MPFB → Operations → Create Export Copy**:
     - Enable **Bake modeling shapekeys** (bakes height/age/phenotype morphs into static rest mesh).
     - Enable **Interpolate facial shape keys** (`faceunits` / `visemes`) so `faceunits01` and `visemes01`/`visemes02` survive onto the exported mesh (and transfer onto eyelashes/eyebrows where supported).
     - Enable **Apply / Bake Mask Modifiers** and **Delete Helpers** so hidden torso/leg geometry beneath shirt and pants is culled safely **without corrupting shape-key vertex indices manually**.
   - Inspect **Viewport Overlays → Statistics** on the export copy: confirm visible triangles stay within **`14k–22k tris`** and check *Shape Keys* panel still contains all `faceunits01` + `visemes01` keys!

---

## Stage 3 — Blender glTF 2.0 (`.glb`) Export Settings (Preserving Shape Keys!)

Select ONLY the Export Copy's armature + child meshes (`Human`, `Eyes`, `Hair`, `Eyebrows`, `Shirt`, `Pants`, `Shoes`, `Moustache`/`Watch`). Apply Object Transforms (`Ctrl + A → All Transforms` — **only if safe for rigged child meshes; verify mesh does not jump, and never apply the `Armature` modifier!**).

Go to **File → Export → glTF 2.0 (`.glb`/`.gltf`)** and set exact flags:

| Exporter Section | Setting | Required Value | Why |
|---|---|---|---|
| **Format** | Format | **`glTF Binary (.glb)`** | Self-contained mesh, skeleton, shape keys, and embedded PBR textures. |
| **Include** | Selected Objects | **Checked** | Excludes parametric hidden source rig, lights, cameras. |
| **Transform** | `+Y Up` | **Checked** | Godot standard (`Y` up, `-Z` forward). *(Keep `visual_mesh` rotation alignment explicit in `.tscn`).* |
| **Mesh** | Apply Modifiers | **UNCHECKED (CRITICAL!)** | **Blender's glTF exporter DISABLES shape keys whenever `Apply Modifiers` is checked!** All structural modifiers/masks were already baked in Stage 2 Step 6; leaving `Armature` unapplied and `Apply Modifiers` unchecked keeps skinning + all 54+ facial shape keys intact. |
| **Mesh** | UVs, Normals, Tangents | **Checked** | Required for normal maps & lighting in Godot Forward+. |
| **Mesh / Data** | **Shape Keys** | **Checked** | Exports `faceunits01` and `visemes01`/`visemes02` as Godot Blend Shapes. |
| **Shape Keys** | Shape Key Normals / Tangents | Checked (or Normal-only if `.glb` > 15 MB) | Keeps facial lighting smooth when `mouthSmile` / `browDown` triggers. |
| **Material** | Materials | **Export**; Images: **Automatic** | Packs `Principled BSDF` textures cleanly into `.glb`. |
| **Armature** | **Export Deformation Bones Only** | **Checked** | Strips non-deforming helper bones from Godot `Skeleton3D`. |
| **Animation** | Skinning | **Checked** | Required for skeletal weights. |
| **Animation** | Animations | **Unchecked** (if animating via external Mixamo `.fbx` library in Godot) or **Checked** (only if including baked custom Blender NLA clips like `handover` / `interact_calc`). | Prevents empty default actions cluttering `AnimationPlayer`. |

---

## Stage 4 — Godot `4.6.3` Import & Mixamo Animation Retargeting

Do **NOT** upload MPFB2 characters to Mixamo. Instead, retarget inside Godot `4.6.3`:

### 4.1 Configure the Target MPFB2 Character (`.glb`)
1. Copy `heir.glb` and `baba.glb` into `assets/characters/...` (during Phase III integration).
2. Double-click `heir.glb` in Godot's FileSystem dock to open **Advanced Import Settings**.
3. Select the **`Skeleton3D`** node in the left tree:
   - Set **Retarget → Bone Map** to **`New BoneMap`**.
   - Set **Bone Map → Profile** to **`New SkeletonProfileHumanoid`**.
   - Verify **every single slot** under `Body`, `LeftHand` (15 finger phalanges: `LeftThumbProximal`..`LeftLittleDistal`), and `RightHand` (15 finger phalanges) maps cleanly to MPFB2 `GameEngine` bones (`clavicle_l`, `upperarm_l`, `thumb_01_l`..`03_l`, `index_01_l`..`03_l`, `middle_01_l`..`03_l`, `ring_01_l`..`03_l`, `pinky_01_l`..`03_l`, etc.). Fill any unmatched slots manually once and **Save BoneMap as a shared `.tres` resource** (`res://resources/mpfb_gameengine_bonemap.tres`) so *Baba* reuses the exact same mapping!
   - If MPFB2 rest pose differed slightly from strict T-Pose, enable **`Rest Fixer → Apply Node Transforms`** / **`Silhouette`** adjustment and verify T-Pose alignment visually.
4. Inspect the imported **`MeshInstance3D`** (`Human` / head mesh) inside Advanced Import Settings:
   - Verify **Blend Shapes** property exists on the mesh and displays `browDownLeft`, `eyeBlinkLeft`, `jawOpen`, `visemes`, etc.
   - Verify **LOD Generation** is active (`Generate LODs` enabled) and textures use **`VRAM Compressed`**.
5. Click **Reimport**.

### 4.2 Import Mixamo Clips as Shared `AnimationLibrary`
1. Place Mixamo `.fbx` downloads (`Idle.fbx`, `Walk.fbx`, `Run.fbx`, `HeadShake.fbx`, `Facepalm.fbx`, etc. — downloaded **`Without Skin`** using Y Bot) in a local asset import folder (remember: **never redistribute raw Mixamo `.fbx` files publicly**).
2. In Godot, select each Mixamo `.fbx` → open **Import** tab → change **Import As** to **`Animation Library`** (or use the open-source Godot AssetLib **Mixamo Animation Retargeter** plugin, ₹0, to batch-process Mixamo FBX files cleanly).
3. Under its `Skeleton3D` **Retarget → Bone Map**, assign a saved **`mixamo_bonemap.tres`** (`SkeletonProfileHumanoid` targeting `mixamorig:Hips`, `mixamorig:LeftHandThumb1`, etc.).
4. On locomotion clips (`Walk`, `Run`, `Idle`):
   - Set **Loop Mode** to **`Linear`**.
   - Check root-motion / hip translation tracks (`hips/root` X/Z position) so `In Place` clips keep the character centered inside `player.tscn`'s `CollisionShape3D`.
5. Save/export animations into shared `AnimationLibrary` `.res` files (`res://assets/animations/humanoid_locomotion.res`, `humanoid_reactions.res`), or bundle custom layered clips (`baba_check_watch`, `baba_foot_tap`, `heir_interact_calc`) inside the character's `.glb` / `.tscn` `AnimationPlayer`.
6. **Optional Local Blender Pre-Edit Alternative (if a clip needs finger/prop alignment):** Use the free open-source **Retarget** Blender extension (KBS-DEV fork of `Expy-Kit`, available on Blender Extensions Platform) to retarget specific Mixamo `.fbx` clips onto the `GameEngine` rig in Blender, fine-tune `index_03_r` or wristwatch distance, stash to **NLA Tracks**, and export directly inside `.glb`.

---

## Stage 5 — Godot Scene Wiring & Facial Blend Shape Playback

1. Create inherited scene `scenes/characters/heir_visual.tscn` from `heir.glb` and `scenes/characters/baba_visual.tscn` from `baba.glb`.
2. Verify root scale = `(1, 1, 1)`, feet grounded cleanly at `y = 0.0`, and forward facing matches `-Z` / `VisualMesh` `180°` convention without breaking `player_controller.gd`.
3. Attach `AnimationTree` (`AnimationNodeStateMachine` + `BlendSpace1D` for `Idle -> Walk -> Run` locomotion + one-shot reaction trigger) backed by `AnimationPlayer`.
4. Add lightweight GDScript helper to blend `MeshInstance3D.set_blend_shape_value(idx, weight)` smoothly via `create_tween()` (`0.12s–0.2s` transitions) for facial reactions and eye-blink timers, completely independent of `KeyMappingManager`, `PuzzleGenerator`, `ExpressionParser`, and `GameState`.
5. Run required project verification commands (`check_godot_project.py` + `godot --headless --path . --script res://tests/test_runner.gd`) and verify `1280×720` (`>=60 FPS` on Intel Iris Xe) and `1920×1080` presentation framing.
