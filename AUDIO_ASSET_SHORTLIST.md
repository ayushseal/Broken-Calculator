# AUDIO_ASSET_SHORTLIST.md
## ₹0 Audio Asset Research & Candidate Registry (*The Broken Calculator: Dadu's Last Test*)

**Budget:** **Strictly ₹0**  
**Existing System Preserved:** `default_bus_layout.tres` (`Master`, `Music`, `SFX`, `Ambience`, `Voice`, `UI`) and `scripts/audio/audio_manager.gd` (`AudioStreamWAV` procedural baseline + Voice-over-Music sidechain ducking).  
**Honesty & Verification Rule:** CLI downloads to `kenney.nl` (`HTTP 403`) and `opengameart.org/sites/default/files/` (connection timeout `curl 28`) and full-quality `freesound.org` `.wav` files (requires user login) could not complete automatically over unauthenticated CLI HTTP. Therefore, **zero external audio files are staged yet**; every external candidate below is categorized strictly by verification tier (`HTTP 200 Verified` vs `Unverified Search Candidate`), with **undisclosed sample rate / channels marked `UNKNOWN` until inspected in Audacity**.

---

## 1. Category-by-Category Audio Shortlist

### 1.1 Bengali Household Ambience

| Slot | Role / Feel | Recommended Source / Strategy | Creator | Licence | Commercial Use / Attribution | Direct Source URL | File Format / Dur / SR / Ch | Verification Status |
|---|---|---|---|---|---|---|---|---|
| `amb_fan_loop` | Recognizable rotating ceiling fan motor hum + gentle blade thrum (NOT horror drone) | Keep `AudioManager._gen_fan_hum()` as offline baseline **OR** test *Ceiling Fan (Indoor).wav* (unstable low-speed living-room fan) | `liferecorded_archive` (Freesound) | CC0 (reported by search; verify badge on login) | Permitted / None if CC0 verified | `https://freesound.org/` (search: `Ceiling Fan (Indoor) liferecorded_archive`) | `.wav` / `UNKNOWN` | **Unverified Candidate** (verify CC0 badge in browser) |
| `amb_clock_tick` | 1 Hz subtle analog wall clock in `living_room.tscn` | Clean mechanical wall clock tick filtered on `Ambience` bus (Layer with subtle EQ cut <150 Hz so it never fatigues players) | Freesound (`colorsCrimsonTears/sounds/546520/`) or self-record residential wall clock | CC0 (reported; `OwlStorm/216091` & `Filmscore/787265` returned `404` and were rejected) | Permitted if CC0 verified | `https://freesound.org/people/colorsCrimsonTears/sounds/546520/` | `UNKNOWN` | **Unverified Candidate** (CLI request timed out `000`; verify in browser) |
| `amb_room_tone` | Quiet afternoon indoor household room tone (anti-dead-air bed) | Sub-group Freesound CC0 *Room Tone Small Apartment* / *Room Tone* pack — keep below `-34 dBFS` | `artemditkovsky` / `aleclubin` (Freesound) | CC0 (reported; verify badge on page) | Permitted if CC0 verified | `https://freesound.org/` (search: `Room Tone Small Apartment artemditkovsky`) | `UNKNOWN` | **Unverified Candidate** (requires browser lookup) |
| `amb_kolkata_window` | Faint afternoon Kolkata neighborhood + sparse distant traffic + morning/afternoon crows & sparrows outside window (`-28 to -34 dBFS`, low-pass filtered `~2.2 kHz` to sit *outside* the glass window grille) | Mix faint *Indian Street Traffic Ambience 2* (low level) + *Soundscape of birds calling in the morning, Bengaluru* / *Crow & Morning birds* | `Athul_PR` / `psubhashish` / `Vrymaa` / `Martin.Sadoux` (Freesound) | CC0 reported (Note: `Calcuttan - Hawkers of Calcutta` is **CC-BY 4.0** — keep at very low outdoor bed level or skip if pure CC0 desired) | Permitted (`CC0` = none; `CC-BY 4.0` requires attribution in `ASSET_MANIFEST.md`) | `https://freesound.org/` (filter `Creative Commons 0`, search `India`, `Bengaluru birds`, `Crow`) | `UNKNOWN` | **Unverified Candidate** (must inspect individual badge & download in browser) |

### 1.2 Player Movement Sounds (Tiled Flooring)

| Slot | Concrete Asset & Creator | Source Page URL | Licence | Commercial / Attribution | Verified Metadata | Variation / Anti-Repetition Strategy | Status |
|---|---|---|---|---|---|---|---|
| `sfx_step_walk` | **Footsteps on Tiles.wav** by `RutgerMuller` | `https://freesound.org/people/RutgerMuller/sounds/50725/` | **Creative Commons 0 (CC0)** | Permitted / None | Format `.wav`, duration **`24.1883 s`** (multiple isolated steps in one recording), SR/Ch: `UNKNOWN` (slice into 6–8 single steps in Audacity) | Slice into 6–8 separate `.ogg` footstep hits, load into Godot `AudioStreamRandomizer` (`random_pitch_semitones = 0.8`, `random_volume_offset_db = 1.5`, non-repeating mode). | **HTTP 200 Verified Page** (requires Freesound login to download full `.wav`) |
| `sfx_step_run` / alternate shoe scuff | **Footsteps, Tile, Male Sneakers, Slow Pace.wav** by `SpliceSound` | `https://freesound.org/people/SpliceSound/sounds/170506/` | **Creative Commons 0 (CC0)** | Permitted / None | Format `.wav`, duration **`22.7079 s`**, SR/Ch: `UNKNOWN` (slice & speed-match to `sprint_speed = 3.8`) | Slice 6 clean sneaker-on-tile strides; pair with slightly faster playback interval when `sprinting == true`. | **HTTP 200 Verified Page** (requires Freesound login to download full `.wav`) |
| `sfx_chair_creak` / `sfx_interact_move` | **Creaking Wood 12.wav** (`Greg_Surr`) / *Impact Sounds* wooden thuds (`Kenney`) | `https://kenney.nl/assets/impact-sounds` *(also check `Greg_Surr` on Freesound CC0)* | **CC0 1.0** | Permitted / None | Format `.ogg`/`.wav` inside Kenney zip; Dur/SR/Ch: `UNKNOWN` until downloaded *(Note: previously cited `ThabzMalik/758832` and `WolffVisuals/398322` were Deleted/404 and rejected)* | Pitch randomization `0.94..1.06` triggered only when interacting with desk chair / shifting seated pose. | **Kenney Page Browser-Download Required** (`HTTP 403` to CLI `curl`) |

### 1.3 Calculator Sound Design (Hero Sound Identity)

Differentiate strictly between **(a) Tactile Mechanical Button Travel**, **(b) Vintage Piezo/LCD Digital Beep**, and **(c) Comedic Malfunction / Personality**:

| Sound Group | Suggested Source / Asset | Creator | Source URL | Licence | Format / Specs | Notes for Comedy & Feel | Status |
|---|---|---|---|---|---|---|---|
| **Mechanical Key Press & Release** | **51 UI sound effects (buttons, switches and clicks)** / **Kenney Interface Sounds** | Kenney | `https://opengameart.org/content/51-ui-sound-effects-buttons-switches-and-clicks` / `https://kenney.nl/assets/interface-sounds` | **CC0 1.0** | `.ogg` / `.wav` inside `UI_SFX_Set.zip` (exact per-file dur/SR `UNKNOWN` until browser download) | Pick crisp mechanical plastic switch (`switch*` / `click*`) for down-stroke (`0.94..1.06` pitch randomize), softer release clack on key release. Keep `AudioManager._gen_key_click()` as tested fallback. | **OGA HTTP 200 Verified Page** (`UI_SFX_Set.zip` timed out over CLI; download via browser) |
| **Calculator Confirmation / LCD Chirp** | `calculatorClick.wav` / **Kenney Digital Audio** | `MAbdurrahman` (Freesound) / Kenney | `https://kenney.nl/assets/digital-audio` | **CC0 1.0** | `.ogg`/`.wav` (`UNKNOWN` until opened) | Short 50 ms vintage piezo chirp (`~980 Hz`, dry, no sci-fi reverb) synced with LCD character draw. | **Candidate** (download via browser) |
| **Error / Invalid Expression / Div-by-Zero / Glitch** | **Qvantor Glitch Pack** / self-layered piezo buzz (`_gen_error_buzz()`) | `Qvantor` (Freesound) / Original `audio_manager.gd` | `https://freesound.org/` (search: `Qvantor Glitch Sound Effects Pack CC0`) | **CC0** (verify in browser) | `UNKNOWN` | Avoid sci-fi lasers; layer low-voltage relay chatter + descending flat piezo blat for `ERR` / `DIV/0` / `PERSONAL SPACE`, synchronized with LCD glitch & vibration shader (respecting *Reduce Calculator Shake*). | **Existing Procedural Active + Unverified Freesound Candidate** |
| **Hint Reveal & Stage Clear** | **Kenney Digital Audio / Interface Sounds** + `_gen_victory_chime()` | Kenney / Original `audio_manager.gd` | `https://kenney.nl/assets/interface-sounds` | **CC0 1.0** | `.ogg`/`.wav` | Warm two-note chime for hint; dry smug 4-note triad for stage solve. | **Browser Download / Existing Procedural Active** |

### 1.4 Cassette Player & Dadu Tape Foley

| Cue Role | Candidate Source | Creator | Source URL | Licence | Status & Notes |
|---|---|---|---|---|---|
| Cassette Insert / Play / Stop / Rewind / Hiss | *Automatic tapedeck rewind, fastforward, play* & *Cassette tape sounds Pack* | `stecman` (Freesound) | `https://freesound.org/people/stecman/sounds/376058/` / `https://freesound.org/people/stecman/packs/21577/` | **CC0** (verify in browser) | **Unverified over CLI** (Freesound returned `000` timeout on that slug); alternatively **record a real old tape deck / plastic battery hatch + FF/REW clicks using a smartphone/mic + Audacity** for guaranteed ₹0 100% original CC0 audio! |
| **DIY ₹0 Backup (Recommended if Freesound link is down)** | Original Foley recording in Audacity | Project Team | Local mic recording | **CC0 / Original** | Clicking a real plastic calculator casing, cassette case latch, and wooden door lock on phone/mic and cleaning in Audacity takes ~15 minutes and eliminates external URL rot completely. |

### 1.5 Baba Reaction Stings & Music Identity

| Category | Current Status | Recommended Zero-Cost Production Path |
|---|---|---|
| **Baba Foley (`ahem`, `sigh`, `chuckle`, watch-tap)** | Currently synthesized low-frequency buzz (`_gen_baba_ahem`) | Record **original Bengali dad vocal takes** (throat clear, long defeated sigh, chuckle, stern click) in Audacity per [VOICE_RECORDING_PLAN.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/VOICE_RECORDING_PLAN.md). Optionally test `Reitanna` (`heavy sigh.wav` / `defeated sigh.wav`, CC0 search candidate) only if a non-acted generic exhale is needed. |
| **Music (`mus_living_room`, `mus_puzzle_focus`, `mus_final_exam`)** | Currently 2-second synthesized chord loops (`_gen_nostalgic_loop`, `_gen_tension_loop`) | Investigate **Kevin MacLeod / Incompetech** (`CC-BY 4.0`), **FreePD** (`CC0` public domain acoustic tracks), or **Mixkit Stock Music Free License** (check commercial game rules carefully — Mixkit *SFX* permits games cleanly, whereas Mixkit *Music* vs FreePD CC0 differs; **FreePD / OpenGameArt CC0 acoustic guitar/harmonium/marimba loops** or original simple MIDI+Audacity/LMMS tracks guarantee 100% clear offline game rights). Search candidate list kept out of game until vetted per-track. |

---

## 2. Rejected Candidates Log (Verified Dead / Non-Compliant)

The following search-result URLs were audited and **explicitly rejected**:
- `https://freesound.org/people/OwlStorm/sounds/216091/` → **HTTP 404 Not Found**
- `https://freesound.org/people/Filmscore/sounds/787265/` → **HTTP 404 Not Found**
- `https://freesound.org/people/grcekh/sounds/548232/` → **HTTP 404 Not Found**
- `https://freesound.org/people/oliwoli/sounds/634458/` → **HTTP 404 Not Found**
- `https://freesound.org/people/kyrika84/sounds/348275/` → **HTTP 404 Not Found**
- `https://freesound.org/people/WolffVisuals/sounds/398322/` → **HTTP 404 Not Found**
- `https://freesound.org/people/ThabzMalik/sounds/758832/` → **Deleted sound**
- Any Freesound `Casio F-91W` / `CA-53W` recordings marked **CC-BY-NC** (non-commercial restriction violates project commercial/competition readiness).

---

## 3. Recommended Randomized Playback Configuration (Godot `4.6.3`)

- **Footsteps (`SFX`):** `AudioStreamRandomizer` holding 6–8 mono `.ogg` slices (`RutgerMuller` / `SpliceSound`), `random_pitch_semitones = 0.8`, `random_volume_offset_db = 1.5`, `max_polyphony = 3`.
- **Calculator Mechanical Keys (`SFX`):** `AudioStreamRandomizer` with 3–4 physical plastic switch variations + `random_pitch_semitones = 0.9` (`max_polyphony = 4` already configured in `AudioManager`).
- **Room Ambience (`Ambience`):** Dual `AudioStreamOggVorbis` (`loop = true`) streams — 3D spatial `CeilingFan` node + gentle indoor room tone; add an occasional timer-triggered 3D `AudioStreamPlayer3D` outside the North Window (`Birds`) every `12–28 s` with random clip offset so the backyard feels organic without looping audibly.
