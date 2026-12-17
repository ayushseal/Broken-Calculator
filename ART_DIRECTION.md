# ART DIRECTION — THE BROKEN CALCULATOR: DADU'S LAST TEST

## 1. Visual Pillar
**Stylized Low-Poly Nostalgia:** Clean, readable silhouettes with slightly exaggerated cartoon proportions, tactile vintage plastics, warm Indian afternoon sunlight, and zero photorealism. Visual consistency and UI/keypad readability always take priority over polygon count.

---

## 2. Colour Palette
| Role | Colour Name | Hex | Usage |
|---|---|---|---|
| **Primary Accent** | Mustard Yellow | `#D9A441` | Curtains, cushions, sticky notes, highlight cues |
| **Primary Wood** | Walnut Brown | `#5C3A21` | Dadu's desk, bookshelf, furniture frames, doors |
| **Secondary Accent** | Faded Green | `#6E8B74` | Walls, vintage tins, chalkboard/notebook accents |
| **Highlight / Base** | Warm Cream | `#F2E8CF` | Plaster walls, paper, shirt accents, light bounce |
| **Neutral / Metal** | Muted Grey | `#8D99AE` | Calculator casing, fan blades, metal trim |
| **Dark Contrast** | Dark Vintage Plastic | `#2B2D42` | Keypad base, TV/cassette casing, dark keycaps |
| **LCD Backlight** | Sickly Olive LCD | `#9BA88D` | Calculator display background (`#1F241C` segments) |

---

## 3. Lighting & Atmosphere
- **Time of Day:** Late Indian afternoon ("Golden Hour" through shuttered windows).
- **Key Light:** Warm `DirectionalLight3D` (`#FFD89B`, soft shadows enabled) angled through the window.
- **Environment:** `WorldEnvironment` with `ProceduralSkyMaterial` + `TONE_MAPPER_AGX` to prevent blown-out cream highlights.
- **Atmosphere:** Subtle floating dust motes (`GPUParticles3D` in Phase 3) and slow-spinning ceiling fan casting gentle moving shadows.
- **Final Exam Mood Shift:** Cooler dusk ambient (`#4A5568`), warm focused `SpotLight3D` over the desk.

---

## 4. Scale, Proportions & Technical Frame
- **World Units:** 1 Godot unit = 1 meter.
- **Character Height:** ~1.75 m (Heir), ~1.78 m (Baba).
- **Desk Height:** 0.76 m; **Calculator Footprint:** ~0.26 m × 0.36 m (slightly oversized hero scale so physical keys and LCD remain crisp in 3D close-up).
- **Shading:** `StandardMaterial3D` with `roughness` 0.65–0.90 for matte wood/plaster/cloth, `0.35–0.45` for vintage plastic keycaps.
- **Greybox Rule (Phase 2):** Use native Godot primitive meshes (`BoxMesh`, `CylinderMesh`, `CapsuleMesh`) with the exact palette above so greybox scenes already test value contrast and readability.
