# FREE_ANIMATION_SHORTLIST.md
## ₹0 Animation Plan & Mixamo Retargeting Map (*The Heir* & *Baba*)

**Budget:** **Strictly ₹0** (Adobe Mixamo free library + Blender/Godot keyframe overlays where props/contacts require precision)  
**Golden Rule:** **NEVER upload the MPFB2 character to Mixamo's auto-rigger.** Always download Mixamo animations **on Mixamo's own default Y Bot / X Bot character** (`FBX Binary`, **`Without Skin`**, **`30 FPS`**; plus one **`With Skin`** T-Pose FBX reference if validating in Blender) and retarget them onto the retained MPFB2 `GameEngine` skeleton via Godot `4.6.3` `SkeletonProfileHumanoid`.

---

## 1. Adobe Mixamo Licensing Compliance Summary

- **Cost / Royalties:** ₹0; free with a standard Adobe ID.
- **Commercial & Competition Rights:** Permitted for commercial and free games built in Godot `4.6.3`. Attribution is not legally required.
- **Offline Runtime:** Internet is required only on `mixamo.com` to download `.fbx` clips. Once imported into Godot `.res` `AnimationLibrary` / `.pck` game builds, runtime playback is **100% offline**.
- **Strict Redistribution Rule:** Never publish or redistribute raw Mixamo `.fbx` files inside public Git repositories or standalone asset packs. Keep raw `.fbx` downloads in a local scratch/staging folder excluded from public redistribution (or bake/export compiled game binaries `.pck`), and store only the retargeted/game-integrated assets cleanly per project licensing rules.

---

## 2. Export Settings Checklist on `mixamo.com`

| Parameter | Required Setting | Reason |
|---|---|---|
| **Character Active in Viewer** | Mixamo default **Y Bot** or **X Bot** (T-Pose) | Standard `mixamorig:*` hierarchy aligns cleanly with Godot `SkeletonProfileHumanoid`. Preserves MPFB2 facial shape keys by leaving MPFB2 meshes untouched by Mixamo auto-rigging. |
| **Format** | **`FBX Binary (.fbx)`** | Clean import in Godot `4.6.3` (or Blender) without Unity-specific scale quirks. |
| **Skin** | **`Without Skin`** (for animation clips; download one base Y Bot `With Skin` if inspecting source skeleton) | Tiny file sizes; imports strictly skeleton track data. |
| **Frames per Second** | **`30`** | Matches standard game retargeting cadence without bloated keyframe density. |
| **Keyframe Reduction** | **`None`** | Avoids foot-sliding or subtle gesture jitter caused by decimated curves. |
| **In Place** (checkbox when available) | **CHECKED** for *Walk*, *Run*, *Jog* loops | Prevents horizontal root drift away from `CharacterBody3D` collision capsule (`scenes/player/player.tscn`). |

---

## 3. Animation Shortlist — Character A (*The Heir*)

| Game State (`PART 5` / `candidate_visual.gd`) | Mixamo Library Search Keywords / Clip Candidates | Loop / Mode | Mixamo *In Place* | Finger / Facial Supplement (Blender or Godot) |
|---|---|---|---|---|
| **Idle** (`set_locomotion(0.0, false)`) | *Breathing Idle*, *Standing Idle*, *Casual Idle* | Loop (`Linear`) | N/A | Random micro eye-blink track via `faceunits01` (`eyeBlinkLeft`/`Right`). |
| **Walk** (`1.6 m/s`, `!sprinting`) | *Walking*, *Standard Walk*, *Casual Walk* | Loop (`Linear`) | **ON** (`In Place`) | Ensure subtle natural relaxed finger curl (`index_01..03`, `middle_01..03`, etc.) instead of stiff flat hands. |
| **Run / Sprint** (`3.8 m/s`, `sprinting`) | *Running*, *Standard Run*, *Jog* | Loop (`Linear`) | **ON** (`In Place`) | Match stride cadence to `sprint_speed = 3.8` via Godot `AnimationNodeTimeScale`. |
| **Turning** (pivot locomotion polish) | *Turn Left In Place*, *Turn Right In Place*, *180 Degree Turn In Place* | One-shot / blend | On-spot | Optional polish; primary turning currently rotates `VisualMesh` smoothly with yaw input. |
| **Inspect Object** (`&"inspect"`) | *Look Around*, *Inspecting*, *Pointing* / *Forward Gesture* | One-shot (`hold_sec`) | N/A | Pair with `browInnerUp` + squint (`HEIR_CHARACTER_SPEC.md`). |
| **Head Scratching / Confused** (`&"confused"` / `&"scratch_head"`) | *Shrugging* or *Scratch Head* (check exact clip availability on Mixamo; layer upper-arm/head keyframe if absent) | One-shot | N/A | If using *Shrugging* + custom right-hand keyframe pose, bend `hand_r` + curl `index`/`middle` fingers near temple + asymmetric `browInnerUp`. |
| **Frustrated** (`&"frustrated"`) | *Disappointed*, *Annoyed*, *Exasperated* | One-shot | N/A | Pair with `browDownLeft`/`Right` + `mouthFrownLeft`/`Right` (`faceunits01`). |
| **Facepalm** (`&"facepalm"`) | *Facepalm*, *Head In Hands*, *Disappointed Facepalm* | One-shot | N/A | Fine-tune `hand_r` / finger curl in Godot/Blender so palm stops cleanly in front of forehead without nose/glasses clipping. |
| **Calculator Interaction** (`&"interact_calc"`) | Blend of *Standing Idle* / seated posture + **custom keyframed arm/finger reach (`index_01..03_r`)** | Loop/trigger | N/A | **Best authored via clean Godot/Blender pose keys** so `index_03_r` aligns with the 3D calculator keypad height (`PART 2`/`PART 11`). |
| **Victory Celebration** (`&"celebrate"`) | *Victory*, *Cheering*, *Fist Pump*, *Celebrating* | One-shot | N/A | Trigger broad smile (`mouthSmileLeft`/`Right`, `cheekSquintLeft`/`Right`). |
| **Defeat Reaction** (`&"defeat"`) | *Defeated*, *Sad Idle*, *Slumped* | One-shot / hold | N/A | Closed eyes + deep frown (`faceunits01`). |

---

## 4. Animation Shortlist — Character B (*Baba*)

| Game State (`BabaCharacter.play_reaction`) | Mixamo Library Search Keywords / Clip Candidates | Loop / Mode | Exact Contact / Facial Notes |
|---|---|---|---|
| **Arms-Crossed Idle** (`&"arms_crossed_idle"`) | *Standing Idle* / *Defiant Idle* / *Impatient Idle* + **upper-body arms-crossed pose** *(verify if "Arms Crossed" / "Crossed Arms" is directly available on Mixamo upon login; otherwise author clean upper-arm + hand fold override in Blender/Godot over Breathing Idle)* | Loop (`Linear`) | Crucial default posture: shoulders squared, elbows tucked, `mouthPress` stern lip set. |
| **Foot Tapping** (`&"foot_tap"`) | Base *Impatient Idle* / *Arms Crossed Idle* + **`thigh_r`/`foot_r` periodic toe-tap curve** in Godot `AnimationPlayer` (every `0.45 s`) | Loop while waiting | Simple 3-keyframe ankle pitch cycle on top of crossed-arms upper body; guarantees zero foot floor penetration. |
| **Checking Watch** (`&"check_watch"`) | *Look At Watch* / *Checking Watch* (search Mixamo first; fallback: 1.5s custom upper-body keyframe raising `lowerarm_l` + rotating `neck_01`/`head` down toward left wrist watch prop) | One-shot (`hold_sec`) | Wristwatch prop sits on `lowerarm_l`/`hand_l` boundary; pair with asymmetric `browDownRight` + sigh cue. |
| **Disappointed Head Shake** (`&"head_shake"`) | *Head Shake*, *Annoyed Head Shake*, *Shaking Head No*, *Disapproving Head Shake*, *Disagreeing* | One-shot (`hold_sec`) | Pair with `browDownLeft`/`Right` (0.65) + `mouthFrownLeft`/`Right`. |
| **Eyebrow Raising** (`&"eyebrow_raise"`) | Base *Arms Crossed Idle* + slight `6°` forward head tilt + **pure ARKit shape key reaction (`browOuterUpRight = 0.95`)** | One-shot (`hold_sec`) | Skeletal animation alone cannot move eyebrows — `faceunits01` is the star of this gag! |
| **Facepalm** (`&"facepalm"`) | *Facepalm*, *Exasperated Facepalm* | One-shot (`hold_sec`) | Clamp palm distance to avoid intersecting Baba's moustache/glasses! |
| **Approval** (`&"approve"`) | *Agreeing*, *Agreeing Yes*, *Nodding* | One-shot (`hold_sec`) | Uncross arms briefly if coming from `arms_crossed_idle` + soft reluctant smile (`0.55`). |
| **Handing Over New Calculator** (`&"handover"`) | *Giving* / *Handing Over* / *Talking* + **custom two-hand / right-hand extend pose** cradling `Casio fx-991CW` box (and later electricity bill) | One-shot / Finale beat | Pair with `Attachment3D` / `BoneAttachment3D` on `hand_r` in Godot so the Casio box / bill follows Baba's real hand cleanly. |
| **Standing / Conversation Gestures** (between reactions) | *Talking*, *Explaining*, *Casual Talking*, *Dismissing*, *Pointing*, *Agreeing* | Additive / Upper-body | Used while Baba delivers mid-puzzle commentary and sarcastic quips, paired with `visemes01`/`visemes02` lip-sync. |

---

## 5. Verification Status of Mixamo Clip Names

- **Observed / Verified search categories:** Idle (*Standing Idle, Breathing Idle, Casual Idle, Defiant Idle, Impatient Idle, Sad Idle*), Walk (*Walking, Standard Walk, Casual Walk*), Run (*Running, Standard Run, Jog*), Turn (*Turn Left In Place, Turn Right In Place, 180 Degree Turn In Place*), Talking (*Talking, Explaining*), Gestures (*Shrugging, Dismissing, Pointing, Agreeing, Agreeing Yes, Disagreeing*), Facepalm (*Facepalm, Head In Hands, Disappointed Facepalm, Exasperated Facepalm*), Head Shake (*Head Shake, Annoyed Head Shake, Shaking Head No, Disapproving Head Shake*), Celebration (*Celebrating, Victory, Cheering*).
- **Requires visual verification inside `mixamo.com` when downloading:** Exact clip variants for *Checking Watch*, *Arms Crossed*, and *Handover* — per §3 & §4 above, any gesture requiring exact physical contact with Dadu's calculator, Baba's wrist watch, Baba's glasses/moustache, or the boxed Casio `fx-991CW` should layer deterministic keyframe poses in Blender/Godot on top of Mixamo idle/breathing base tracks.
