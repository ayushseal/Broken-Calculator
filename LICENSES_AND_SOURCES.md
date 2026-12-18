# LICENSES_AND_SOURCES.md
## Complete Provenance & Licence Audit (*Hour 2 — ₹0 Audio & Environment Research*)

**Project Mandate:** ₹0 budget, 100% offline runtime, zero unclear licensing, zero non-commercial (`NC`) or unverified assets promoted to production.

---

## 1. Staged & Verified Local Assets (`assets/staging/environment/`)

All items below were downloaded via `https://api.polyhaven.com/files/<id>` and verified via local file parsing (`verify_staging.py` + visual contact sheet inspection):

| Asset ID | Creator(s) | Exact Source Page | Licence | Commercial Rights | Attribution Required? | Local Staging Path | Verified Integrity |
|---|---|---|---|---|---|---|---|
| `painted_wooden_sofa` (`1k`) | Kirill Sannikov | https://polyhaven.com/a/painted_wooden_sofa | **CC0 1.0** (`https://polyhaven.com/license`) | Yes | No (credited here for clarity) | `assets/staging/environment/painted_wooden_sofa/` | `.gltf` + `.bin` + 3 `1024×1024` JPGs (`5,826` tris) |
| `wooden_bookshelf_worn` (`1k`) | Ulan Cabanilla | https://polyhaven.com/a/wooden_bookshelf_worn | **CC0 1.0** | Yes | No | `assets/staging/environment/wooden_bookshelf_worn/` | `.gltf` + `.bin` + 3 `1024×1024` JPGs (`10,106` tris) |
| `wall_clock` (`1k`) | PierreB3D | https://polyhaven.com/a/wall_clock | **CC0 1.0** | Yes | No | `assets/staging/environment/wall_clock/` | `.gltf` + `.bin` + 4 `1024×1024` JPGs (`3,658` tris) |
| `hanging_picture_frame_01` (`1k`) | James Ray Cock | https://polyhaven.com/a/hanging_picture_frame_01 | **CC0 1.0** | Yes | No | `assets/staging/environment/hanging_picture_frame_01/` | `.gltf` + `.bin` + 6 `1024×1024` JPGs (`2,586` tris; artwork checked: neutral placeholder) |
| `cassette_player` (`1k`) | Oday Abuzaeed | https://polyhaven.com/a/cassette_player | **CC0 1.0** | Yes | No | `assets/staging/environment/cassette_player/` | `.gltf` + `.bin` + 6 `1024×1024` JPGs (`4,830` tris) |
| `Television_01` (`1k`) | Gabriel Radić | https://polyhaven.com/a/Television_01 | **CC0 1.0** | Yes | No | `assets/staging/environment/Television_01/` | `.gltf` + `.bin` + 3 `1024×1024` JPGs (`1,918` tris) |
| `cotton_jersey` (`1k`) | colormass, Rico Cilliers | https://polyhaven.com/a/cotton_jersey | **CC0 1.0** | Yes | No | `assets/staging/environment/cotton_jersey/` | 3 JPGs (`1024×1025` — **crop 1px before import**) |
| `fabric_pattern_07` (`1k`) | Rob Tuytel | https://polyhaven.com/a/fabric_pattern_07 | **CC0 1.0** | Yes | No | `assets/staging/environment/fabric_pattern_07/` | 3 JPGs (`1024×1024`) |
| `texture_preview_sheet.png` | Original Project QA Script | Local script output | **CC0** | Yes | No | `assets/staging/environment/texture_preview_sheet.png` | Verified visually via `read_file` |

---

## 2. Verified Online Environment Candidates (Not Downloaded Yet)

| Asset ID | Creator(s) | Exact Source URL | Licence | Notes |
|---|---|---|---|---|
| `sofa_02` (`1k`) | Kirill Sannikov | https://polyhaven.com/a/sofa_02 | **CC0 1.0** | `2,728` tris compact living-room sofa alternative |
| `ceiling_fan` (`1k`) | Ulan Cabanilla | https://polyhaven.com/a/ceiling_fan | **CC0 1.0** | `16,356` tris (heavy; inspect/decimate if replacing `BoxMesh` ceiling fan) |
| `book_encyclopedia_set_01` (`1k`) | John Malcolm | https://polyhaven.com/a/book_encyclopedia_set_01 | **CC0 1.0** | `67,306` tris (requires Blender decimation to `<4k` tris before use) |
| `side_table_01` (`1k`) | James Ray Cock | https://polyhaven.com/a/side_table_01 | **CC0 1.0** | Candidate stand under `Television_01` |
| `round_spectacles` (`1k`) | Sean Buckley | https://polyhaven.com/a/round_spectacles | **CC0 1.0** | Storytelling prop on Dadu's desk/workbench |
| `Kenney Furniture Kit` | Kenney | https://kenney.nl/assets/furniture-kit | **CC0 1.0** | Low-poly fallback (`glTF`/`FBX`) — stylized vs Poly Haven realism |
| `Quaternius Interior Packs` | Quaternius | https://quaternius.com/ | **CC0 1.0** | Backup low-poly base meshes (`.fbx`/`.obj`; needs Blender re-texturing for realism) |

---

## 3. Verified & Candidate Audio Sources

| Asset / Pack | Creator(s) | Exact Source URL | Licence & Terms | Access / Download Method & Verification |
|---|---|---|---|---|
| `51 UI sound effects (buttons, switches and clicks)` | Kenney | https://opengameart.org/content/51-ui-sound-effects-buttons-switches-and-clicks | **CC0 1.0** (Public Domain, commercial permitted, zero attribution required) | **HTTP 200 verified page**; `UI_SFX_Set.zip` timed out over CLI — download manually via browser |
| `Kenney Interface Sounds` / `Digital Audio` / `Impact Sounds` | Kenney | https://kenney.nl/assets/interface-sounds, https://kenney.nl/assets/digital-audio, https://kenney.nl/assets/impact-sounds | **CC0 1.0** (commercial permitted, no attribution required) | Site blocks CLI bots (`HTTP 403`) — download manually via browser |
| `Footsteps on Tiles.wav` | `RutgerMuller` | https://freesound.org/people/RutgerMuller/sounds/50725/ | **CC0 1.0** (commercial permitted, no attribution required) | **HTTP 200 verified page** (`24.1883 s`) — requires free Freesound browser login for HQ `.wav` download |
| `Footsteps, Tile, Male Sneakers, Slow Pace.wav` | `SpliceSound` | https://freesound.org/people/SpliceSound/sounds/170506/ | **CC0 1.0** | **HTTP 200 verified page** (`22.7079 s`) — requires free Freesound browser login for HQ `.wav` download |
| `63 Digital sound effects` | Kenney (via OpenGameArt) | https://opengameart.org/content/63-digital-sound-effects-lasers-phasers-space-etc | **CC0 1.0** | Browser download (`UI_SFX_Set` sibling on OGA) |
| **Freesound Unverified Candidates** (*Ceiling Fan Indoor*, *ColorsCrimsonTears Clock*, *Artemditkovsky Room Tone*, *Stecman Cassette Pack*, *Psubhashish / Athul_PR / Vrymaa / Martin.Sadoux India Ambiences*, *MAbdurrahman calculatorClick*, *Qvantor Glitch*) | Respective Freesound uploaders | `https://freesound.org/` | Listed **CC0** in web search summaries (`Calcuttan` = **CC-BY 4.0**) | **Unverified live page / URL** (`stecman/376058` & `546520` timed out `000` over CLI). Verify individual sound badge in browser before downloading! |
| **Mixkit Sound Effects** *(Platform Policy Audited)* | Various (Mixkit) | https://mixkit.co/free-sound-effects/ | *Mixkit Sound Effects Free License* (free commercial games; no attribution required; no standalone resale/redistribution) | Fallback browser-download option if a specific foley cue is missing from CC0 sources |
| **Pixabay Sound Effects** *(Platform Policy Audited)* | Various (Pixabay) | https://pixabay.com/sound-effects/ | *Pixabay Content License* (commercial games allowed; no standalone resale; watch optional YouTube Content ID flags by saving license URLs) | Secondary fallback; prioritize **CC0** first |
| **Sonniss `#GameAudioGDC`** *(Platform Policy Audited)* | Various studio contributors | https://sonniss.com/gameaudiogdc | Royalty-free lifetime commercial game use; no attribution required; no standalone redistribution or AI/ML training | Archive bundles are huge multi-GB torrents — overkill for Hour 2 unless targeted room/household packs are extracted selectively |
| **Original Audacity Voice & DIY Foley** | Project Team | Local recording + Audacity `3.x` (GPLv3, ₹0) | **Original / CC0** | Recommended for Baba (`en`/`bn`), Dadu cassette (`en`/`bn`), Heir reactions, and tactile cassette/calculator clacks |

---

## 4. Rejected / Do-Not-Use Sources

- Dead / deleted Freesound pages detected during verification (`404` or `Deleted sound`): `OwlStorm/216091`, `Filmscore/787265`, `grcekh/548232`, `oliwoli/634458`, `kyrika84/348275`, `WolffVisuals/398322`, `ThabzMalik/758832`.
- Paid AI voice generators or copyrighted film/TV audio clips (strictly forbidden).
- Non-commercial (`CC-BY-NC`) Freesound clips (e.g., `Casio F-91W` watch clips flagged `NC`).
