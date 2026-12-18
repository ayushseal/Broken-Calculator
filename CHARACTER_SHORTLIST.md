# CHARACTER ASSET SHORTLIST & TECHNICAL EVALUATION
**Project:** *The Broken Calculator: Dadu's Last Test* (Godot 4.6.3, Vulkan Forward+)  
**Target Hardware Baseline:** Intel Core i5-1335U, Intel Iris Xe Graphics, ~7.69 GiB RAM  
**Scope:** Research and technical evaluation only. Zero purchases, downloads, or game-code changes performed.

---

## 1. Executive Summary

Our current playable protagonist (`assets/feasibility/character/man-in-t-shirt-rigged.glb`, Grab3D CC0 Meshy-derived mesh) has **300,000 base triangles**, **24 bones**, **zero finger bones**, **zero facial rig/blendshapes**, and **no authored idle or reaction animations**, while Baba remains a procedural capsule/block rig.

After evaluating the three owner-supplied leads, **Meshy AI**, and marketplace/platform alternatives across Sketchfab, CGTrader, TurboSquid, ArtStation, Fab, Reallusion ActorCore/CC4, Renderpeople, and MakeHuman/MPFB2:

1. **Supplied Leads Verdict:**
   - **Lead 1 (Tripo AI):** Exportable (`.glb`/`.fbx`), but auto-rigging lacks out-of-the-box facial blendshapes/lip-sync and free tier requires attribution with non-private IP. Insufficient on its own for dialogue-heavy acting.
   - **Lead 2 (Rajesh by Jabali AI):** Not a reusable 3D character store asset; Jabali AI is an AI game-creation studio where simulation characters live inside Jabali projects rather than standalone downloadable `.glb` rigs. **Rejected.**
   - **Lead 3 (Epic MetaHuman):** Under UE 5.6+ licensing, MetaHuman export to Godot is **legally permitted** (0% UE royalty below $1M/yr gross revenue), and visually closest to GTA/AAA. However, it requires Unreal Engine 5.6+ (~50–80 GB), Blender reassembly, baking `.dna`/`RigLogic` into 52 ARKit shape keys, and heavy hair-card/eye-shader optimization for Intel Iris Xe. **Viable only as a high-effort pipeline, not a quick drop-in.**
   - **Ready Player Me:** Officially shut down on **January 31, 2026** following acquisition by Netflix. **Eliminated.**
2. **Best Overall Direction:**
   - **Strongest Production Route (Balanced Quality, Facial Acting & Budget):** **Reallusion ActorCore / Character Creator 4 (`actorSCAN` / `CC4` + `AccuRIG`)** — native 52–60 facial blendshapes (ARKit + lip-sync), full finger bones, ~15k–55k game-ready triangles, and hundreds of idle/walk/run/talk clips, exported to Godot 4.6.3 via Blender `.glb`.
   - **Strongest Zero-Cost CC0 Fallback:** **MakeHuman / MPFB2 (`GameEngine` Rig + `Faceunits01` ARKit Pack)** in Blender — `$0`, `CC0`, custom 22yo Indian son and 50yo Bengali father likenesses with full finger bones and facial blendshapes, paired with free ActorCore/Mixamo locomotion retargeted in Godot.
   - **Best Scanned South Asian Likeness (Body-Only Warning):** **Renderpeople `Kumar Rigged` / `Rakesh Rigged` ($79 each)** — genuine Indian photogrammetry scans (~10k–50k quads, finger bones), but **lack out-of-the-box ARKit facial blendshapes for Godot lip-sync**, requiring manual Blender facial rigging.

> [!IMPORTANT]
> **Critical Tooling Blocker:** `blender` is currently **not installed** on this workstation. Almost every serious candidate (ActorCore FBX, Renderpeople FBX, ArtStation FBX/Maya, MetaHuman, MPFB2) requires Blender for `.fbx` → `.glb` conversion, material cleanup, or animation/blendshape verification before importing into Godot 4.6.3.

---

## 2. Lead-by-Lead Investigation

### Lead 1 — Tripo AI ("Indian Male Game Character 3D")
- **Source:** [Tripo AI Studio](https://www.tripo3d.ai/) (the supplied `images.openai.com` link is a temporary CDN render, not a verified downloadable listing).
- **Downloadability & Formats:** Exports `.glb`, `.fbx`, `.obj`, `.usdz`.
- **Rigging & Facial Capability:** Auto-rigger supports Mixamo/UE5/VRM skeletal presets and can generate finger bones depending on hand separation/preset, **but focuses on body skeletons and does not produce production ARKit facial blendshapes or visemes**.
- **Pricing & Licensing:** Free tier (~200 credits/mo) restricts certain exports, makes models public, and requires attribution (Tripo retains IP). Paid tiers (~$5/mo Starter, ~$13–$90/mo Pro/Max) grant private commercial ownership.
- **Verdict:** **Category C (Unsuitable as final hero characters)** without a secondary Blender facial-rigging pass.

### Lead 2 — Rajesh by Jabali AI ("Rajesh - Character Life Simulation")
- **Source:** [Jabali AI](https://www.jabali.ai/) (community simulation showcase; no standalone character product page exists).
- **Downloadability:** **Not downloadable as a standalone reusable 3D character asset.** Jabali AI is an AI-native simulation/game builder (*Jabali Studio*); characters exist inside generated studio projects, not as standalone licensed `.glb`/`.fbx` marketplace downloads for our existing Godot codebase.
- **Verdict:** **Category C — Rejected (Non-reusable demonstration).**

### Lead 3 — Epic MetaHuman
- **Source:** [MetaHuman Documentation](https://dev.epicgames.com/documentation/en-us/metahuman) & [MetaHuman Portal](https://www.metahuman.com/).
- **Pricing & Licensing (UE 5.6+):** Free under $1M USD/year gross revenue. Under UE 5.6+ terms, exporting MetaHumans to Godot is **legally allowed** ("non-engine product", 0% Epic royalty). AI/ML training and raw asset redistribution remain strictly prohibited.
- **Technical Reality for Godot 4.6.3:**
  - Requires installing **Unreal Engine 5.6+** and **Blender** to author and export per-character meshes.
  - Godot cannot read `.dna` / `RigLogic` files natively; you must bake 52 ARKit shape keys in Blender/community pipelines (e.g., *GoDNA* / sequencer bakes), merge head/body/eyes/teeth armatures, decimate high-density LOD0 meshes down to ~30k–60k tris, thin hair groom cards to avoid Intel Iris Xe alpha-overdraw spikes, and author custom Godot eye/skin shaders.
- **Verdict:** **Category B (High-Ceiling Production Pipeline, Blocked by UE 5.6+ & Blender workstation requirements).**

---

## 3. Meshy AI Character Generation Evaluation

- **Official Sources:** [Meshy AI](https://www.meshy.ai/) | [Meshy Docs](https://docs.meshy.ai/)
- **Workflows:** Text-to-3D and Image-to-3D. Supports explicit **A-pose / T-pose** generation options (required for clean shoulder/limb separation before skinning).
- **Remeshing & Polycount:** Meshy auto-rigging rejects meshes over **300,000 faces** and prompts use of its built-in **Remesh** tool (quad/triangle reduction). Note that our existing in-repo Meshy-derived Grab3D character (`man-in-t-shirt-rigged.glb`) sits at **300,000 base triangles** with heavy geometry for an Iris Xe laptop.
- **Auto-Rigging & Finger Bones:** Mixamo-compatible humanoid skeleton in ~30 seconds. Finger bones are supported via standard humanoid/API `include_fingers` presets when hands are cleanly separated, though raw AI-generated fingers often fuse on casual poses.
- **Facial Rig & Blendshapes (Critical Limitation):** Meshy's automated rigging pipeline targets **body and hand bone hierarchies**. It does **not** automatically author 52 ARKit facial blendshapes, eye look bones, or lip-sync visemes. Expressive face acting for Baba and The Heir would still require manual Blender sculpting/rigging.
- **Animations & GLB Export:** 600+ preset clips (idle, walk, run, gestures) export directly to **`.glb`** and **`.fbx`**, which import cleanly into Godot 4.6.3 `Skeleton3D` + `AnimationPlayer`. **Dedicated conversational / lip-sync clips are not generated.**
- **Pricing & Licensing:**
  - **Free Plan:** 100 credits/month, **CC BY 4.0** (attribution required, public).
  - **Paid Plans:** Pro starts around **~$20/month** (~1,000 credits/mo), granting private assets and **full commercial ownership without attribution**.
- **Recommendation:** Do **not** buy a subscription or generate both final characters blindly. Because Meshy lacks automated facial blendshapes (the #1 requirement for Baba's comedy and The Heir's reactions), run at most **one controlled Free-tier test** (or compare directly against MPFB2/ActorCore) before committing.

---

## 4. Candidate Evaluations — Character A: The Heir (~21–23yo Indian Male)

### Candidate A1 — Reallusion ActorCore (`actorSCAN` / `actorBUILD` Casual Male)
- **Category:** **A — Fully Suitable**
- **Source:** [ActorCore 3D Character Store](https://actorcore.reallusion.com/3d-character/)
- **Visual Quality:** Photogrammetry-scanned (`actorSCAN`) or CC4-authored (`actorBUILD`) proportions, believable everyday casual clothing (t-shirts, button-downs, jeans), realistic skin/eye shaders. Choosing the closest South Asian casual young male from the catalog gives authentic age and build.
- **Geometry & Textures:** ~15,000–50,000 triangles (exact per-SKU count `UNKNOWN` until specific actor SKU is chosen); multi-LOD options; PBR textures (2K–4K). Well within Intel Iris Xe budget.
- **Skeleton & Facial Rig:** Full humanoid skeleton with **articulated finger bones** (`AccuRIG`) + **60 standard facial blendshapes / 52 ARKit-compatible morphs** (eyes, jaw, brows, lip-sync visemes).
- **Animations:** Hundreds of compatible Idle, Walk, Run, Talk, and Gesture clips in the ActorCore motion library (sold separately or via free starter packs).
- **Godot 4.6.3 Compatibility:** Downloads as `.fbx` (or `.glb` via CC/Blender). Recommended route: `.fbx` → Blender `.glb` export (preserving Shape Keys + Deform Bones) → Godot `SkeletonProfileHumanoid`.
- **Price & Licence:** **~$30.00 USD** per single actor (periodic free promotional packs available). Commercial game use permitted under ActorCore license (verify standard vs extended game distribution terms per SKU; no AI training).

| Criterion | Weight | Score | Notes |
|---|---:|---:|---|
| Visual realism & suitability | 25 | 22 | Photogrammetry/CC4 realism; pick South Asian casual SKU |
| Facial rig & expressions | 20 | 19 | 52–60 ARKit/lip-sync blendshapes built in |
| Humanoid skeleton & fingers | 15 | 15 | Full AccuRIG body + finger chains |
| Animation availability & quality | 15 | 13 | Huge mocap library (extra cost for premium packs) |
| Godot compatibility | 15 | 12 | FBX needs Blender `.glb` pass for cleanest import |
| Optimization & real-time fit | 5 | 5 | 15k–50k tris ideal for Iris Xe |
| Licensing & availability | 5 | 4 | Commercial terms clear; verify specific SKU |
| **TOTAL** | **100** | **90** | **Strongest overall candidate** |

---

### Candidate A2 — MakeHuman / MPFB2 (`GameEngine` Rig + `Faceunits01`)
- **Category:** **B — Promising (Requires Blender Setup & Motion Retargeting)**
- **Source:** [MakeHuman Community / MPFB2](https://static.makehumancommunity.org/) | [MPFB2 GitHub](https://github.com/makehumancommunity/mpfb2)
- **Visual Quality:** Custom South Asian phenotype sliders (22yo Indian facial structure, wheatish skin, everyday shirt/trousers) with `GameEngine` PBR normal/roughness maps. Realistic indie quality (lower than GTA/MetaHuman, far superior to generic AI meshes).
- **Geometry & Textures:** ~15,000–30,000 triangles (exact depends on chosen clothing/hair); 2–4 material slots; 1K–2K PBR maps.
- **Skeleton & Facial Rig:** `GameEngine` / `Default` rig with **full finger bones** + `Faceunits01` pack adding **ARKit-compatible facial shape keys and visemes**.
- **Animations:** **None bundled** — must retarget free ActorCore/Mixamo locomotion and author simple reaction clips in Blender/Godot.
- **Godot 4.6.3 Compatibility:** Native Blender `.glb` export with Shape Keys + Deform Bones loads cleanly into Godot 4.6.3. Requires Blender installation.
- **Price & Licence:** **$0 (Free)** — Core meshes/system assets are **CC0 (Public Domain)**; commercial use and modification unrestricted (stick strictly to CC0 community outfits).

| Criterion | Weight | Score | Notes |
|---|---:|---:|---|
| Visual realism & suitability | 25 | 17 | Authentic custom Indian proportions; mid-tier skin shader |
| Facial rig & expressions | 20 | 17 | `Faceunits01` ARKit shape keys + visemes |
| Humanoid skeleton & fingers | 15 | 15 | Full game skeleton + finger bones |
| Animation availability & quality | 15 | 6 | No bundled animations; needs Mixamo/ActorCore retargeting |
| Godot compatibility | 15 | 14 | Direct Blender `.glb` export; needs Blender installed |
| Optimization & real-time fit | 5 | 5 | Clean ~15k–30k topology |
| Licensing & availability | 5 | 5 | 100% CC0 Public Domain |
| **TOTAL** | **100** | **79** | **Strongest $0/CC0 alternative** |

---

### Candidate A3 — CGTrader: *Rigged Indian Male Character with Flat Cap* (+ Sketchfab Lead Check)
- **Category:** **C — Attractive/Cheap, Technically Unverified/Unsuitable for Realistic Target**
- **Source:** [CGTrader: Rigged Indian Male Character with Flat Cap](https://www.cgtrader.com/3d-models/character/man/rigged-indian-male-character-with-flat-cap)  
  *(Also checked Sketchfab: [Indian_man_ROHIT](https://sketchfab.com/3d-models/indian_man_rohit-a7237c27636e4cdbb403e481b471acb8) — Free CC-BY, ~13k tris, rigging/fingers/face `UNKNOWN`; [Ultra realistic 3D model of an Indian boy](https://sketchfab.com/3d-models/ultra-realistic-3d-model-of-an-indian-boy-fe8a12aa5dfa4d0cb53fceb9e76722d3) — Meshy AI output, rig/face `UNKNOWN`.)*
- **Visual Quality:** Stylized low-poly PBR with a flat cap (not realistic GTA-level college student; cap clashes with indoor household setting).
- **Geometry & Textures:** Low-poly PBR; exact triangle count, LODs, and texture resolution `UNKNOWN`.
- **Skeleton & Facial Rig:** Rigged body; **finger bones and facial blendshapes are `UNKNOWN` / undisclosed** in listing metadata.
- **Animations:** 5 animations included (exact clip list `UNKNOWN`).
- **Godot 4.6.3 Compatibility:** Includes `.glb`/`.gltf` and `.fbx`/`.blend` directly.
- **Price & Licence:** **~$8.39 USD** (CGTrader Royalty-Free License).

| Criterion | Weight | Score | Notes |
|---|---:|---:|---|
| Visual realism & suitability | 25 | 10 | Stylized low-poly + flat cap; not realistic young adult |
| Facial rig & expressions | 20 | 2 | Facial rig/blendshapes undisclosed (`UNKNOWN`) |
| Humanoid skeleton & fingers | 15 | 6 | Body rig present; finger articulation `UNKNOWN` |
| Animation availability & quality | 15 | 8 | 5 clips included, exact quality/coverage `UNKNOWN` |
| Godot compatibility | 15 | 13 | Native `.glb`/`.gltf` provided |
| Optimization & real-time fit | 5 | 4 | Low-poly PBR |
| Licensing & availability | 5 | 4 | CGTrader Royalty-Free |
| **TOTAL** | **100** | **47** | **Not recommended for realistic target** |

---

## 5. Candidate Evaluations — Character B: Baba (45–55yo Middle-Aged Bengali Father)

### Candidate B1 — Reallusion Character Creator 4 + ActorCore Mature Male (`actorSCAN` / `Headshot 2`)
- **Category:** **A — Fully Suitable (Best Expressive Father Candidate)**
- **Source:** [ActorCore 3D Characters](https://actorcore.reallusion.com/3d-character/) | [Character Creator](https://www.reallusion.com/character-creator/)
- **Visual Quality:** Realistic middle-aged skin textures, mature facial structure, moustache/glasses/everyday shirt-and-trousers customization (via CC4 / Headshot or mature `actorSCAN` catalog actor). Conveys strictness, amusement, and warmth cleanly.
- **Geometry & Textures:** ~20,000–55,000 triangles (exact SKU `UNKNOWN` until selected); multi-LOD; PBR 2K–4K maps.
- **Skeleton & Facial Rig:** Full `AccuRIG` humanoid skeleton with **finger bones** + **52 ARKit / 60+ facial blendshapes** (raised eyebrows, smirk, jaw, eye blink, lip-sync visemes).
- **Animations:** Standing, idle, walking, conversational gestures, and talking clips available via ActorCore.
- **Godot 4.6.3 Compatibility:** FBX → Blender `.glb` export → Godot 4.6.3 `Skeleton3D` + Blend Shapes (`AnimationPlayer`).
- **Price & Licence:** **~$30 USD** for a matching ActorCore mature male (or **~$35–$50/mo** / perpetual CC4 suite if custom-sculpting Baba via Headshot 2; check Extended License for commercial game redistribution of CC Store clothing packs).

| Criterion | Weight | Score | Notes |
|---|---:|---:|---|
| Visual realism & suitability | 25 | 22 | Realistic mature proportions & everyday attire |
| Facial rig & expressions | 20 | 20 | Full ARKit + eyebrow/lip-sync blendshapes |
| Humanoid skeleton & fingers | 15 | 15 | Full AccuRIG finger articulation |
| Animation availability & quality | 15 | 13 | Conversational, idle, walk motions available |
| Godot compatibility | 15 | 12 | FBX → Blender `.glb` recommended |
| Optimization & real-time fit | 5 | 5 | Real-time LODs suitable for Iris Xe |
| Licensing & availability | 5 | 4 | Verify Extended License if using CC Store clothes |
| **TOTAL** | **100** | **91** | **Strongest Baba candidate** |

---

### Candidate B2 — Renderpeople: *Rakesh Rigged* / *Amit Rigged* Series
- **Category:** **B — Promising Photogrammetry Scan (Missing Native Godot Lip-Sync Blendshapes)**
- **Source:** [Renderpeople](https://renderpeople.com/) (models: *Rakesh Rigged 001/002/006*, *Amit Rigged 007/008/010*)
- **Visual Quality:** Real-world 3D photogrammetry scans of South Asian adult men in realistic casual/smart-casual shirts and trousers, with authentic skin tone and 8K textures (downscalable to 2K for Godot). Visually closest to real Indian household authenticity.
- **Geometry & Textures:** ~10,000–50,000 retopologized quads/tris; UV-unwrapped Diffuse, Normal, Gloss/Roughness maps. Very friendly to Intel Iris Xe.
- **Skeleton & Facial Rig:** Bound humanoid skeleton with **finger bones**. **Major Caveat:** Standard Renderpeople rigged assets use software-specific facial rigs (3ds Max Biped/CAT or Maya HumanIK) or static scanned faces — they **do not ship with universal 52 ARKit blendshapes** ready for Godot lip-sync out of the box.
- **Animations:** **No gameplay animation library bundled** (pose/rig only; requires external motion retargeting).
- **Godot 4.6.3 Compatibility:** Ships as `.fbx` (plus Max/Maya/Unity/UE packages), not `.glb`; requires Blender conversion + `SkeletonProfileHumanoid` retargeting + manual facial shape keys if talking animation is required.
- **Price & Licence:** **$79.00 USD / €79.00** per rigged model; Standard License allows commercial games if raw files are non-extractable (no ML/CV training).

| Criterion | Weight | Score | Notes |
|---|---:|---:|---|
| Visual realism & suitability | 25 | 24 | Genuine scanned Indian adult male & attire |
| Facial rig & expressions | 20 | 7 | No native Godot/ARKit blendshapes (DCC-only or static) |
| Humanoid skeleton & fingers | 15 | 14 | Full body + finger bones |
| Animation availability & quality | 15 | 4 | No included game animations |
| Godot compatibility | 15 | 9 | FBX + DCC rig cleanup required in Blender |
| Optimization & real-time fit | 5 | 5 | ~10k–50k quads ideal for Iris Xe |
| Licensing & availability | 5 | 5 | Clear commercial game embedding license |
| **TOTAL** | **100** | **68** | **Best visual likeness, blocked on facial blendshapes** |

---

### Candidate B3 — ArtStation Marketplace: *AAA 3D Realistic Character - India Businessman / Mafia / NPC* (`w2yXX`)
- **Category:** **B/C — Promising Mid-Tier Option with Unverified Details**  
  *(Also evaluated TurboSquid ID `2320347` `Indian Man Rigged` at **$249 USD**, 63,168 polys, no animations, overpriced; and TurboSquid ID `2556946` `3D Indian Historical Old Man` at **$111 USD**, ~1.25M vertices, historical attire unsuitable for Baba.)*
- **Source:** [ArtStation Marketplace — w2yXX](https://www.artstation.com/marketplace/p/w2yXX/aaa-3d-realistic-character-india-businessman-mafia-npc-bodyguard) (creator: Siti Aminah)
- **Visual Quality:** Realistic South Asian adult male in business/formal suit (more formal than typical at-home Bengali kurta/half-shirt, though plausible as Baba returning from work).
- **Geometry & Textures:** Game-ready PBR; creator's similar assets sit near ~70k triangles, **exact triangle count & texture dimensions for `w2yXX` are `UNKNOWN`** from public preview summary.
- **Skeleton & Facial Rig:** Advertised as rigged with facial blendshapes/morph targets; **exact bone count and finger-bone detail `UNKNOWN`**.
- **Animations:** **None confirmed (`UNKNOWN`)**.
- **Godot 4.6.3 Compatibility:** Targets UE/Unity/Maya/Blender (`.fbx`/project files); requires Blender → `.glb` conversion.
- **Price & Licence:** **~$29.00 USD** (ArtStation Standard License; verify commercial redistribution terms at checkout).

| Criterion | Weight | Score | Notes |
|---|---:|---:|---|
| Visual realism & suitability | 25 | 17 | Realistic Indian male, though formal suit/mafia styling |
| Facial rig & expressions | 20 | 12 | Blendshapes claimed; exact ARKit/count `UNKNOWN` |
| Humanoid skeleton & fingers | 15 | 9 | Rigged; finger count `UNKNOWN` |
| Animation availability & quality | 15 | 3 | No gameplay animations confirmed (`UNKNOWN`) |
| Godot compatibility | 15 | 10 | Needs Blender `.glb` export |
| Optimization & real-time fit | 5 | 3 | ~70k est. (`UNKNOWN` exact) |
| Licensing & availability | 5 | 4 | ~$29 Standard ArtStation license |
| **TOTAL** | **100** | **58** | **Too many undisclosed specs vs ActorCore** |

---

## 6. Final Comparison Tables

### Character A — The Heir (Protagonist)

| Candidate | Source | Price | Triangles | Facial rig | Finger bones | Animations | Godot suitability | Score |
|---|---|---:|---|---|---|---|---|---:|
| **ActorCore Casual Male** *(Recommended)* | [actorcore.reallusion.com](https://actorcore.reallusion.com/3d-character/) | ~$30 USD | ~15k–50k *(SKU exact `UNKNOWN`)* | Yes (52–60 ARKit blendshapes) | Yes (`AccuRIG`) | Yes (library clips) | High (FBX → Blender `.glb`) | **90** |
| **MakeHuman / MPFB2** *(Best Free Alt)* | [makehumancommunity.org](https://static.makehumancommunity.org/) | $0 (CC0) | ~15k–30k | Yes (`Faceunits01` ARKit) | Yes (`GameEngine`) | No (retarget Mixamo/ActorCore) | High (Blender `.glb`) | **79** |
| **Rigged Indian Male w/ Flat Cap** | [cgtrader.com](https://www.cgtrader.com/3d-models/character/man/rigged-indian-male-character-with-flat-cap) | ~$8.39 USD | `UNKNOWN` (low-poly) | `UNKNOWN` | `UNKNOWN` | 5 clips | Moderate (`.glb` included) | **47** |

### Character B — Baba (Father)

| Candidate | Source | Price | Triangles | Facial rig | Finger bones | Animations | Godot suitability | Score |
|---|---|---:|---|---|---|---|---|---:|
| **ActorCore / CC4 Mature Male** *(Recommended)* | [actorcore.reallusion.com](https://actorcore.reallusion.com/3d-character/) | ~$30 USD *(or CC4)* | ~20k–55k *(SKU exact `UNKNOWN`)* | Yes (52+ ARKit + lip-sync) | Yes (`AccuRIG`) | Yes (library clips) | High (FBX → Blender `.glb`) | **91** |
| **Renderpeople Rakesh / Amit Rigged** *(Best Likeness Alt)* | [renderpeople.com](https://renderpeople.com/) | $79 USD | ~10k–50k quads | DCC-only / No ARKit morphs | Yes | No | Moderate (FBX → Blender `.glb` + manual face) | **68** |
| **ArtStation India Businessman (`w2yXX`)** | [artstation.com](https://www.artstation.com/marketplace/p/w2yXX/aaa-3d-realistic-character-india-businessman-mafia-npc-bodyguard) | ~$29 USD | `UNKNOWN` (~70k est.) | Claimed (`UNKNOWN` count) | `UNKNOWN` | `UNKNOWN` | Moderate (Blender `.glb` needed) | **58** |

---

## 7. Final Recommendation & Justification

- **Recommended for The Heir:** **Reallusion ActorCore Casual Male** (Score: **90/100**), with **MakeHuman / MPFB2 (`GameEngine` + `Faceunits01`)** (Score: **79/100**) as the zero-cost CC0 fallback.
  - **Why:** Unlike AI-generated meshes (Meshy/Tripo) or unverified CGTrader/Sketchfab uploads, ActorCore delivers **both** full finger articulation and **52–60 ARKit facial blendshapes** alongside motion-captured idle/walk/run/reaction clips at a game-safe ~15k–50k triangle budget for Intel Iris Xe.
- **Recommended for Baba:** **Reallusion ActorCore / CC4 Mature Male** (Score: **91/100**), with **Renderpeople `Rakesh`/`Amit Rigged`** (Score: **68/100**) only if you are willing to sculpt facial blendshapes manually in Blender.
  - **Why:** Baba carries the game's comedy through eyebrow raises, impatient sighs, amusement, and dialogue. Renderpeople has superior scanned Indian likeness at $79, but lacking Godot-ready ARKit blendshapes and bundled animations makes it far costlier in rigging time than ActorCore/CC4.

---

## 8. Missing Information, Risks & Next-Phase Integration Requirements

### Risks & Unknowns
1. **Blender Missing on Workstation:** Installing **Blender 4.x** is mandatory before converting any `.fbx` candidate to `.glb` or using MPFB2.
2. **ActorCore Exact South Asian SKU Verification:** Before paying ~$30/character, inspect the live ActorCore catalog (and free starter packs) in-browser to confirm an exact South Asian face/attire match, exact triangle count, and check whether selected CC4 clothing carries a Standard vs Extended game distribution license.
3. **Foot Contact & Idle Sliding:** As documented in `docs/hero_corner/REPORT.md`, replacing the temporary Grab3D mesh still requires matching root-bone height (`y = 0` soles on floor) and matching `player_controller.gd` walk/sprint speeds (`1.6 / 3.8 m/s`) to the new clip stride lengths.

### Exact Integration Plan (Next Phase)
1. Install **Blender 4.x** (free) on the workstation.
2. Acquire **one** test character first (e.g., an ActorCore free promotional `actorSCAN` or MPFB2 CC0 test export) and validate the `.fbx` → Blender `.glb` pipeline:
   - Verify `SkeletonProfileHumanoid` mapping in Godot 4.6.3 `Import` dock.
   - Verify finger bones (`LeftHand*` / `RightHand*`) and `Blend Shapes` sliders (`eyeBlinkLeft`, `jawOpen`, `browInnerUp`, `mouthSmileLeft`) inside Godot `MeshInstance3D`.
3. Only after that single-character test passes in `living_room.tscn` at 60 FPS on Intel Iris Xe, purchase/finalize **The Heir** and **Baba** and wire facial expressions + idle/walk/run/reaction states into `candidate_visual.gd` and `BabaNPC`.
