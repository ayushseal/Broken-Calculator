# BABA_CHARACTER_SPEC.md
## Character B: *Baba* (The Father / Strict Evaluator) — ₹0 Production Specification

**Role:** Primary live comedic foil and evaluator in the living room (`$BabaNPC/Visual` in `scenes/world/living_room.tscn`)  
**Target Identity:** Indian (Bengali) male, approx. **48–52 years old** (`45–55` range), middle-class father guarding the boxed Casio `fx-991CW`  
**Production Tooling:** MakeHuman + MPFB2 (`v2.0.15+`) in Blender `4.2 LTS+` → `.glb` → Godot `4.6.3`  
**Existing Integration Contract:** Must implement `play_reaction(state_name: StringName, hold_sec: float = 1.4) -> void` cleanly inside `scenes/characters/baba_character.tscn`.

---

## 1. Visual Design & Middle-Class Bengali Father Proportions

| Attribute | Target Specification | MPFB2 Configuration Guidance |
|---|---|---|
| **Age & Build** | **48–52 years old**, average to slightly stocky middle-aged household build (subtle belly/chest softness, grounded flat-footed stance) | *Macrodetails:* Age slider `~0.62–0.70` (`48–52` yrs); Weight `~0.58–0.66` (slightly heavier around midsection via Stomach/Torso sliders); Muscle `~0.32–0.38`; Height `~1.68–1.71 m` (slightly shorter or equal to *The Heir*, sturdy silhouette). |
| **Phenotype / Facial Structure** | Mature South Asian / Bengali father features: fuller cheeks, deeper nasolabial/brow maturity lines, prominent expressive eyebrows (vital for silent "disappointed raise" comedy) | *Macrodetails → Phenotype weights:* **`Asian 0.55 / Caucasian 0.45 / African 0.00`**, plus mature nose bridge, heavier brow ridge, slightly softer jawline, and subtle cheek fullness via Face sliders. |
| **Skin Tone & Maturity** | Warm medium-brown / wheatish skin with **age-appropriate pore texture, subtle under-eye/forehead character** | Use CC0 base texture from **`skins02`**; configure MPFB2 **`Enhanced`** skin with slightly stronger `Pore strength` than The Heir and slightly warmer contrast (`Brightness` / `colorMixIn`) before baking/simplifying to `Principled BSDF`. |
| **Hair, Moustache & Glasses** | Salt-and-pepper or receding black-grey neat middle-parted/side-parted hair; classic neat **Bengali uncle moustache**; optional thin reading glasses | Hair from CC0 **`hair01`** or core system assets textured dark grey-black with subtle greying at temples; moustache from **`bodyparts05`** (verified **CC0**); optional reading glasses from **`glasses01`** (check item license inside pack; remove or model simple CC0 box-rim glasses in Blender if `glasses01` item is non-CC0). |
| **Everyday Household Attire** | Classic comfortable Indian father at home: **half-sleeve collared button-down cotton shirt** (cream, mustard-tan, or faded check per `ART_DIRECTION.md`) tucked or untucked over **pleated household trousers / slacks** + house slippers/sandals + **wrist watch on left wrist** (directly supports `check_watch` animation!) | Clothing from **`shirts01`/`shirts03`** + **`pants01`/`pants02`** (CC0 preferred; record any CC-BY attribution). Add a low-poly wristwatch cylinder/strap (`~120 tris`, parented to `lowerarm_l` / `hand_l` bone, authored CC0 in Blender) so Baba's watch-check gag reads immediately on camera! |

---

## 2. Geometry, LOD, and Material Budgets (Intel Iris Xe Target)

| Metric | Target Limit | Notes |
|---|---|---|
| **Visible Character Triangles (LOD0)** | **`15,000 – 22,000 tris`** total (including moustache, optional glasses, watch prop, and button-down collar) | Delete hidden torso/legs under clothes via **Create Export Copy** mask baking; strip all internal helpers. |
| **Material Slots** | **Max `5`** (`Body_Skin`, `Eyes_Brows_Moustache`, `Hair`, `Shirt`, `Pants_Sandals_Watch`) | Combine watch/sandals/pants textures onto one shared prop atlas if slot count needs tightening. |
| **Texture Dimensions** | **`1024×1024`** for Skin & Shirt/Pants (`512×512` for Hair/Eyes/Moustache) | `VRAM Compressed` in Godot; target **`~14–18 MiB`** VRAM total for Baba. |
| **Foot Grounding** | Soles tangent to **`y = 0.0`**; zero floating in idle or foot-tap loops | Enables crisp floor shadows under `SunLight` / `WarmFillLight`. |

---

## 3. Skeleton, Fingers, & Facial Blendshapes (`GameEngine` + `faceunits01` + `visemes01`/`02`)

Because **Baba drives most of the spoken/subtitled dialogue and reaction comedy**, his facial rig and hand articulation are highest priority:

1. **Skeleton:** MPFB2 **`GameEngine`** rig (`53–56` bones), including **all 30 finger bones** (`thumb_01..03`, `index_01..03`, `middle_01..03`, `ring_01..03`, `pinky_01..03` on `_l`/`_r`).
   - Needed specifically for: arms-crossed idle palm placement, exasperated forehead facepalm (`hand_r` fingers resting cleanly on forehead), stern point/handover of the Casio `fx-991CW` box, and palm-up *"explain this to me"* gestures.
2. **Facial Shape Keys (`faceunits01` 54 ARKit + `visemes01` 22 Microsoft visemes / `visemes02` 15 VR visemes):**
   - **Why Visemes Are Essential for Baba:** Unlike *The Heir* (currently silent), Baba delivers reactive comedic lines (`"Dadu managed this with one hand."`, `"Should I bring tea, or are we finishing this today?"`, `"Excellent. Now calculate this."`). Having `visemes01`/`visemes02` (plus `jawOpen`, `mouthFunnel`, `mouthPucker`, `mouthSmileLeft`/`Right` from `faceunits01`) allows an offline Godot lip-flap / phonetic envelope driver synced cleanly to `AudioManager` voice cues and subtitle duration — **with zero runtime AI APIs**.

### Required Baba Expression Presets (Driven via Blend Shapes in Godot)

| Baba State (`BabaCharacter` API) | Body Pose / Clip | Key `faceunits01` Morphs | Timing & Comedy Goal |
|---|---|---|---|
| **`&"arms_crossed_idle"`** | Weight shifted slightly, arms folded cleanly, micro breathing + blinking | `browDownLeft` (0.2), `mouthPressLeft`/`Right` (0.35) | *"Quietly judging"* default posture behind the desk. |
| **`&"foot_tap"`** | Arms remain crossed or on hips while right foot taps impatiently | `browDownLeft`/`Right` (0.45), `eyeLookDownLeft`/`Right` (0.2) | Visual cue when player hesitates >20s (`"Should I bring tea..."`). |
| **`&"check_watch"`** | Left forearm raises to eye level, right finger/glance checks wristwatch, then sighs | `browInnerUp` (0.4), `browDownRight` (0.45), `eyeLookLeft` (0.3), `mouthLeft` (0.25) | Sharp comedic beat after slow attempts or timer pressure. |
| **`&"head_shake"`** | Slow deliberate horizontal head shake (`head` bone / Mixamo clip) | `browDownLeft`/`Right` (0.65), `mouthFrownLeft`/`Right` (0.55), `eyeSquintLeft`/`Right` (0.35) | Triggered on arithmetic/operator errors. |
| **`&"eyebrow_raise"`** *(new PART 5 / Phase II cue)* | Slight chin-down posture, head tilts `6°`, **one eyebrow shoots up sharply** | **`browOuterUpRight` (0.95), `browInnerUp` (0.5), `browDownLeft` (0.3)**, `mouthSmileRight` (0.15) | Classic deadpan reaction when the player presses something unexpectedly smart—or bizarrely wrong. |
| **`&"facepalm"`** | Right palm/fingers slap cleanly against forehead, shoulders sag | `eyeBlinkLeft`/`Right` (1.0 closed), `browDownLeft`/`Right` (0.7), `mouthFrownLeft`/`Right` (0.6) | Reserved for repeated mistakes (`>=3` errors) or `ERR: PERSONAL SPACE`. |
| **`&"approve"`** | Reluctant nod, arms uncross, brief warm smile despite trying to look strict | `mouthSmileLeft`/`Right` (0.55), `cheekSquintLeft`/`Right` (0.35), `browInnerUp` (0.2) | Triggered on stage clear (`"Acceptable. Your grandfather would have been mildly impressed."`). |
| **`&"handover"`** | Steps/leans slightly forward extending both hands / right hand holding the new Casio `fx-991CW` box (and later the electricity bill!) | `mouthSmileLeft`/`Right` (0.75), `browOuterUpLeft`/`Right` (0.3), `jawOpen` (0.2) during line | Finale sequence anchor: handing over the Casio box, followed by deadpan smirk on `"Excellent. Now calculate this."`. |

---

## 4. Simple Offline Lip-Sync Strategy (`visemes01` / `visemes02` + `AudioManager`)

1. Keep audio + subtitles **100% offline**: when Baba speaks a line (voice clip or short Dad-sigh/throat-clear cue), a small helper maps either:
   - **Audio RMS amplitude envelope** (if voiced clip via `AudioEffectCapture` / offline baked `.tres` syllable curve) → modulates `jawOpen` (`0.0–0.45`) and alternates `viseme_aa` / `viseme_O` / `viseme_PP` (`visemes02` or `visemes01` `aa_02` / `p_b_m_21`), **OR**
   - **Deterministic text-syllable pseudo-viseme timer** synced to the subtitle character cadence during Baba's throat-clearing/vocal reaction cue so Baba's mouth never stays frozen like a statue while dialogue appears on screen.
2. Clamp mouth opening below `0.45` so teeth/inner mouth never exaggerate into uncanny horror during living-room camera distances.
