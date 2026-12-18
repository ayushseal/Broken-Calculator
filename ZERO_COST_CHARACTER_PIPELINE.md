# ZERO_COST_CHARACTER_PIPELINE.md
## *The Broken Calculator: Dadu's Last Test* — Strict ₹0 Character Production Architecture

**Status:** Research & Specification Deliverable (zero game files modified)  
**Budget:** **Strictly ₹0** (no paid assets, no paid plugins, no paid software, no subscriptions, no purchases)  
**Target Engine:** Godot `4.6.3.stable` (Forward+, Jolt Physics, 100% offline runtime)  
**Target Hardware Baseline:** Intel Core i5-1335U, Intel Iris Xe Graphics (driver `32.0.101.7085`), `7.69 GiB` RAM, `1280×720` @ 60 FPS VSync baseline (`docs/hero_corner/REPORT.md`)

---

## 1. Executive Decision: Why MakeHuman + MPFB2 + Mixamo + Godot 4.6.3

This pipeline replaces earlier paid recommendations (ActorCore, Character Creator 4, Renderpeople) with an entirely free, locally authored, offline-capable stack:

1. **MakeHuman + MPFB2 (MakeHuman Plugin for Blender v2.x)** — Parametric realistic South Asian human generation directly inside Blender (`4.2 LTS` or newer), with built-in phenotype sliders, casual clothing/hair/accessory packs, skin shaders, and facial blendshape injection.
2. **MPFB2 `GameEngine` Rig** — Clean game-ready humanoid skeleton (approx. 53–56 deformation bones, including full **15-bone per-hand finger chains**: thumb, index, middle, ring, pinky × 3 phalanges each, plus jaw/eye hierarchy where configured) that avoids Rigify's heavy control-rig bloat.
3. **MPFB2 Facial Shape Key Packs:**
   - **`faceunits01` (CC0)** — Contributed by Mika Suominen; provides **54 ARKit-compatible facial shape keys** (`browDownLeft`, `eyeBlinkLeft`, `jawOpen`, smile/frown/cheek/nose sneer units, powering expressions and MPFB `MakeExpression`).
   - **`visemes01` (CC0)** — Contributed by Mika Suominen; provides **22 Microsoft-style viseme shape keys** (`aa_02`, `p_b_m_21`, etc.) for speech animation.
   - **`visemes02`** — Provides **15 Meta/VR-style viseme shape keys** (`viseme_aa`, `viseme_CH`, etc.) compatible with Blender lip-sync extensions and simple Godot audio-envelope/timed subtitle mouth animation.
4. **Blender `4.2 LTS`+ (GPL, ₹0 — not yet installed on this machine)** — Used for character assembly, deleting hidden body geometry under clothing, converting complex procedural skin materials to clean glTF-compatible `Principled BSDF` textures, baking modeling morphs while keeping `faceunits01`/`visemes01`/`visemes02`, and exporting binary `.glb`.
5. **Adobe Mixamo Free Animations (Royalty-free, ₹0)** — Provides motion-captured idle, locomotion, turning, gesturing, and comedic reaction clips.
6. **Godot `4.6.3` `SkeletonProfileHumanoid` + `BoneMap` Retargeting (Built-in, ₹0)** — Retargets Mixamo animation clips (`.fbx`/`.glb` extracted to `AnimationLibrary` `.res`) onto the retained MPFB2 `GameEngine` skeleton inside Godot, **preserving 100% of MPFB2 facial shape keys and finger articulation**.

> **CRITICAL ANTI-PATTERN AVOIDED:**  
> Never upload the finished MPFB2 character to Mixamo's web auto-rigger (`mixamo.com`) to replace its skeleton. Mixamo auto-rigging re-exports a Mixamo-skinned mesh that **strips or risks corrupting MPFB2 facial shape keys (`faceunits01`/`visemes`) and `GameEngine` vertex-group bindings**. Instead, keep the MPFB2 skeleton intact and retarget Mixamo animations onto it.

---

## 2. Workstation Prerequisites & Cost Audit

| Component | Version / Source | Cost | Status on Current Workstation | Notes |
|---|---|---:|---|---|
| Godot Engine | `4.6.3.stable.official.7d41c59c4` | ₹0 | **Installed** (`Godot_v4.6.3-stable_win64_console.exe`) | Verified working; project uses Forward+ and Jolt Physics. |
| Blender | `4.2 LTS` or `4.5 LTS` (GPLv3, `blender.org`) | ₹0 | **Not installed yet** | Required to run MPFB2 v2.x (`4.2+` minimum due to Blender Extensions platform). |
| MPFB2 Extension | `extensions.blender.org/add-ons/mpfb/` / `github.com/makehumancommunity/mpfb2` (`v2.0.15+`) | ₹0 | Pending Blender install | Install via Blender *Edit → Preferences → Get Extensions*; remove any legacy MPFB 3.x zips first. |
| MPFB2 Asset Packs | `static.makehumancommunity.org/assets/assetpacks.html` | ₹0 | Not yet downloaded | Offline `.zip` packs loaded in MPFB *Library Settings → Asset Packs*. |
| Adobe Mixamo | `mixamo.com` (requires free Adobe ID to download) | ₹0 | Web service (account needed to download clips) | Runtime game remains **100% offline** after clips are imported into Godot. |
| Retargeting Helper | Built-in Godot 4 `SkeletonProfileHumanoid` + `BoneMap` (or *Mixamo Animation Retargeter* Godot AssetLib plugin / open-source *Retarget* Blender extension) | ₹0 | Built into Godot `4.6.3` | Avoid **Auto-Rig Pro** (paid) and **Rokoko Studio Live** (requires Rokoko account login). |
| GIMP / Krita (optional texture edits) | Free open-source (₹0) | ₹0 | Not installed yet | Useful for tinting South Asian skin warmth or shirt/kurta fabrics if needed. |

---

## 3. Exact MPFB2 Asset Packs & Installation Procedure

### 3.1 Required Core & Functional Packs

Download `.zip` bundles from **`https://static.makehumancommunity.org/assets/assetpacks.html`** (direct static distribution):

1. **`makehuman_system_assets`** (core MakeHuman system meshes, baseline eyes, eyebrows, eyelashes, basic clothing, base targets) — **CC0**.
2. **`faceunits01`** (54 ARKit-compatible facial shape keys, Mika Suominen) — **CC0**.
3. **`visemes01`** (22 Microsoft-style visemes, Mika Suominen) — **CC0**.
4. **`visemes02`** (15 Meta/VR-style visemes) — verify individual pack page license at download time; optional if `visemes01` + `faceunits01` cover lip-sync needs.
5. **Skin, Hair, Clothing, Beard & Glasses Packs (License-Filtered):**
   - `skins02` (Natural male skins) — **CC0** (`static.makehumancommunity.org/assets/assetpacks/`).
   - `hair01` (Low-poly / game-friendly hair assets) — **CC0**. *(Note: `hair02` and `hair03` high-poly / alpha-7 packs are generally **CC-BY**; prefer `hair01` or core system assets to avoid alpha-sorting/overdraw penalties on Iris Xe and keep CC0 purity, or document CC-BY attribution in `ASSET_MANIFEST.md` if used).*
   - `shirts01` / `shirts02` / `shirts03`, `pants01` / `pants02` (check individual item/pack license on each pack page; many community packs mix **CC0** and **CC-BY**).
   - `bodyparts05` (Beards & moustaches) — **CC0** *(note: `bodyparts06` is **CC-BY**)*.
   - `glasses01` (Eyeglasses, for Baba or optional Dadu look) — check pack page license (`glasses02` is **CC-BY**).

### 3.2 `faceunits01` / `visemes01` / `visemes02` Installation Steps in Blender

1. Open **Blender 4.2 LTS+** → *Edit → Preferences → Get Extensions* → search **`MPFB`** → Install (`v2.0.15` or newer).
2. Download `makehuman_system_assets`, `faceunits01`, `visemes01` (and `visemes02` if desired) `.zip` files from `static.makehumancommunity.org/assets/assetpacks.html`.
3. In Blender 3D Viewport sidebar (`N`-Panel) → **MPFB** tab → **Apply Assets → Library Settings → Asset Packs**, click **Install Asset Pack from ZIP** (or place extracted folders into the configured MPFB user data asset directory) for each `.zip`. Restart Blender or refresh library if prompted.
4. Generate/load the character basemesh, dial phenotype/age/proportion sliders, attach eyes/eyebrows/hair/clothes, and apply the **`GameEngine`** rig.
5. Select the character basemesh (`Human`), open **MPFB N-Panel → Operations → Face operations** (section *Facial shape key packs*):
   - Check **`faceunits01`**
   - Check **`visemes01`** (and **`visemes02`** if installed)
   - Click **"Load face shape keys"** — this injects the shape keys onto the mesh at default weight `0.0`.
6. When preparing the export mesh, use **MPFB → Create Export Copy** configured to:
   - **Bake modeling shapekeys** (flattens height/weight/South-Asian phenotype sliders cleanly into base geometry),
   - **Interpolate facial shape keys (`faceunits` / `visemes`)** onto the export copy,
   - **Bake/apply mask modifiers** (removes hidden body polygons beneath shirts/trousers),
   - **Delete helpers** (removes internal MakeHuman fitting geometry).

> **Verification Note:** Exact checkbox wording inside MPFB2's *Create Export Copy* panel varies slightly by MPFB2 minor version (`2.0.14`–`2.0.15+`); verify visually in Blender that `Key 1..N` in *Object Data Properties → Shape Keys* still list `faceunits01` and `visemes01`/`visemes02` **after** running *Create Export Copy* and **after** `.glb` export!

---

## 4. Skeleton & Retargeting Architecture

| Layer | Specification | Rationale |
|---|---|---|
| **Character Skeleton** | MPFB2 **`GameEngine`** rig (~53–56 deformation bones; lowercase names with `_l` / `_r` suffixes: `clavicle_l`, `upperarm_l`, `thumb_01_l`..`03_l`, `index_01_l`..`03_l`, `middle_01_l`..`03_l`, `ring_01_l`..`03_l`, `pinky_01_l`..`03_l`) | Minimal bone overhead vs Rigify; full 3-phalange fingers for keypad typing, watch-checking, facepalms, and calculator handover. |
| **Rest Pose Discipline** | Explicit **T-Pose** baked into rest pose before export (or Godot `Rest Fixer` normalization if A-pose offset occurs) | Prevents twisted shoulders and smashed upper arms when Mixamo T-pose clips are retargeted. |
| **Animation Source** | Adobe Mixamo free clips downloaded as **FBX (`30 fps`, `Without Skin`)** using Mixamo's standard Y Bot / X Bot skeleton | Leaves Mixamo web auto-rigger untouched; Mixamo never modifies our character topology or facial shape keys. |
| **Retargeting Method (Primary, ₹0)** | **Godot `4.6.3` `SkeletonProfileHumanoid` + `BoneMap`** on both the imported MPFB2 `.glb` skeleton and the Mixamo `.fbx` animation `AnimationLibrary` `.res` exports | Native to Godot 4 (`0` external Blender plugin fees/accounts); clean separation of character mesh from animation library; reusable across The Heir and Baba. |
| **Retargeting Method (Optional Offline Blender Alt)** | Open-source **Retarget** extension (by KBS-DEV, continuation of `pKrime/Expy-Kit`) on Blender Extensions Platform | Useful if a specific clip requires custom hand-pose cleanup (e.g., Baba checking wrist watch or gripping calculator) directly on the `.glb` tracks in Blender. |

---

## 5. Licensing & Offline Compliance Audit

| Source / Asset | Licence Type | Commercial & Competition Rights | Attribution Needed? | Offline Runtime? | Critical Restrictions |
|---|---|---|---|---|---|
| **MakeHuman Core / MPFB2 Plugin** | GPL (tool) / **CC0** (core mesh & system assets) | Yes | No (system assets CC0) | Yes (100% local) | Must record exact individual item licenses for any community packs. |
| **MPFB2 `faceunits01` & `visemes01`** | **CC0** (Public Domain) | Yes | No | Yes | Safe for commercial, competition, and source-repo inclusion. |
| **MPFB2 Community Clothing/Hair/Beard Packs** | Mixed **CC0** & **CC-BY** (`skins02`, `hair01`, `bodyparts05` = CC0; `hair02`/`hair03`, `bodyparts06`, `glasses02` = CC-BY) | Yes | Only if using **CC-BY** item (record author in `ASSET_MANIFEST.md`) | Yes | Audit every chosen cloth/hair `.mhclo`/`.mhmat` asset file's `license` tag inside the downloaded pack before committing. |
| **Adobe Mixamo Animations** | Adobe General Terms (Royalty-free Content Files) | Yes (commercial & free games, ₹0 royalties) | Not legally required | Yes once baked/imported into game | **Strict rule:** Cannot redistribute raw `.fbx` source files publicly on GitHub or in asset packs; bake/pack inside Godot `.res`/`.pck` game builds or exclude raw Mixamo `.fbx` from public redistribution. |
| **Blender** | GPLv3 (creates `.glb` output; output has your asset licenses) | Yes | No | Yes | No royalty or runtime lock-in. |
| **Meshy AI Free (Optional Experiment Only)** | **CC BY 4.0** (free tier: 100 credits/month, non-rollover) | Yes *only with attribution* | **Mandatory** ("CC BY 4.0" to Meshy) | Yes if downloaded | **SEVERE FREE-TIER RESTRICTION:** Free downloads are capped at **10/month** and strictly limited to **untextured Meshy 6 Lite meshes** (textured downloads, Meshy 6/7 flagship models, and 3D Agent assets are blocked behind paid plans). **Not viable as a zero-cost production hero character pipeline.** |

---

## 6. Why Meshy Free Is Rejected for Production Characters (Optional Reference Experiment Only)

Based on Meshy's current Free plan rules (`docs.meshy.ai` / `meshy.ai`):
- **No textured downloads on Free tier:** Even Meshy 6 Lite outputs cannot be downloaded once textures are applied without upgrading to a paid subscription; flagship Meshy 6 / Meshy 7 models cannot be downloaded on Free at all.
- **No guaranteed 54 ARKit + viseme facial shape keys or clean finger topology:** Reconstructing textures, retopologizing dense AI triangles (notice the current placeholder `assets/feasibility/character/man-in-t-shirt-rigged.glb` is `300,000` source triangles with 0 fingers and 0 face rig!), and rigging faces manually in Blender takes *more* work than generating a clean `~13.4k` vertex MakeHuman MPFB2 character that already ships with `GameEngine` finger bones and `faceunits01` + `visemes01` CC0 shape keys.
- **Conclusion:** If explored at all, restrict Meshy Free purely to generating untextured silhouette/prop reference studies, **not** the final Heir or Baba character rigs.

---

## 7. Performance Targets for Godot `4.6.3` (Intel Iris Xe / 1280×720)

From `docs/hero_corner/REPORT.md`:
- Existing living-room 720p VSync frame budget: `60 FPS`, `482` draw calls, `228–237 MiB` video memory.
- Current temporary character `man-in-t-shirt-rigged.glb` has `300,000` base tris (`18`× heavier than needed!) and three `2048px` textures.
- **Zero-Cost MPFB2 Target Budget (per character):**
  - Base body (`~13,380` verts before cloth masking → **`8,000–12,000` visible tris** after *Delete Hidden Faces* under shirt/pants, plus hair/eyes/clothes **`4,000–8,000` tris** → **`14,000–22,000` total tris LOD0** per character — over **13× lighter** than the temporary `300k` candidate!).
  - Material slots: **`3–5` max** (Body Skin `GameEngine` material, Eyes, Clothing Top, Clothing Bottom/Shoes, Hair/Beard).
  - Texture resolution: **`1024×1024`** for skin & primary garments (`512×512` for eyes/hair/accessories) using VRAM compression (`VRAM Compressed` in Godot Import) so two characters add under **`~25–35 MiB`** VRAM combined.
  - Skeleton: `~53–56` bones (`GameEngine` deformation bones only) — negligible GPU skinning cost alongside two active characters at `1280×720` and `1920×1080` presentation output.

---

## 8. Companion Specifications

- Protagonist production sheet: [HEIR_CHARACTER_SPEC.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/HEIR_CHARACTER_SPEC.md)
- Father production sheet: [BABA_CHARACTER_SPEC.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/BABA_CHARACTER_SPEC.md)
- Animation & Mixamo retargeting map: [FREE_ANIMATION_SHORTLIST.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/FREE_ANIMATION_SHORTLIST.md)
- End-to-end Blender → `.glb` → Godot `4.6.3` instructions: [BLENDER_TO_GODOT_WORKFLOW.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/BLENDER_TO_GODOT_WORKFLOW.md)
- Pass/fail technical gates: [CHARACTER_VERIFICATION_CHECKLIST.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/CHARACTER_VERIFICATION_CHECKLIST.md)
