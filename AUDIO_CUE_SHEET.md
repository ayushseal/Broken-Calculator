# AUDIO_CUE_SHEET.md — THE BROKEN CALCULATOR: DADU'S LAST TEST

## 1. Godot Audio Bus Architecture (Preserved)
Configured in `res://default_bus_layout.tres` and verified with `check_audio_buses.gd` (`0` unknown buses):
- `Master`
  - `Music` (`-3.0 dB`; sidechain compressor keyed by `Voice`: `threshold = -28.0 dB`, `ratio = 6.0`, `attack_us = 2000.0`, `release_ms = 380.0` in `scripts/audio/audio_manager.gd`)
  - `SFX` (`0.0 dB`; calculator keys, piezo chirps, error sparks, cassette foley, footsteps)
  - `Ambience` (`-6.0 dB`; ceiling fan 3D spatial loop, wall clock tick, room tone, exterior Kolkata morning/afternoon window bed)
  - `Voice` (`0.0 dB`; Baba dialogue/reactions, Dadu cassette clips, Heir reaction bites — triggers `Music` ducking automatically)
  - `UI` (`0.0 dB`; menu hover, confirm, hint reveal)

*Slider scaling & mute contract:* Keep `AudioManager.set_bus_volume(bus_name, slider01)` (squared taper + `AudioServer.set_bus_mute(idx, gain <= 0.0)`). Never route any player onto `Master` directly.

---

## 2. Master Integration Blueprint (Additive Cue Sheet)

| ID | Event | Sound | Audio bus | Spatial mode | Priority | Status |
|---|---|---|---|---|---|---|
| `amb_fan_loop` | Living room loaded | Smooth slow ceiling-fan blade thrum + motor hum (`_gen_fan_hum` baseline -> `AudioStreamOggVorbis` loop) | `Ambience` | 3D spatial audio (looping ambience at `$Environment/CeilingFan`, `max_distance = 10.0`, `unit_size = 2.5`) | Low | **Procedural Active** (Freesound CC0 candidate identified; upgrade in Phase III) |
| `amb_room_tone` | Living room / Study loaded | Gentle quiet Bengali apartment afternoon room tone (`-34 dBFS`) | `Ambience` | 2D / non-positional looping ambience | Low | **Planned** (CC0 Freesound candidate; verify & slice in Audacity) |
| `amb_kolkata_window` | Living room loaded (near north window) | Faint neighborhood birds + very sparse distant Kolkata traffic behind glass (`LPF ~2.2 kHz`) | `Ambience` | 3D spatial audio (looping ambience anchored at north window `(0, 2.0, -5.0)`, `max_distance = 8.0`) | Low | **Planned** (CC0 Freesound candidates identified) |
| `amb_clock_tick` | 1 Hz timer tick in living room | Soft mechanical wall-clock tick (`_gen_tone(1600 Hz)` baseline -> sliced CC0 mechanical tick) | `Ambience` | 3D spatial audio (one-shot at `$Environment/WallClock`) | Low | **Procedural Active** (CC0 upgrade candidate verified on Freesound search) |
| `sfx_step_walk` | Player walking (`speed > 0.1`, `!sprinting`) | Subtle sneaker/sole steps on brown tiled floor (`AudioStreamRandomizer`, 6–8 slices, `±0.8 st`) | `SFX` | 2D interface/player-anchored or 3D at `$Player` feet | Medium | **Sourced Candidate** (`RutgerMuller/50725` HTTP 200 CC0; needs login download & slice) |
| `sfx_step_run` | Player sprinting (`sprinting == true`) | Brisk tiled stride cadence (`SpliceSound/170506` / shorter gate) | `SFX` | 2D / 3D at `$Player` feet | Medium | **Sourced Candidate** (`SpliceSound/170506` HTTP 200 CC0; needs login download & slice) |
| `sfx_chair_creak` | Inspecting/moving near wooden desk chair | Subtle aged wooden chair settle/creak | `SFX` | 3D spatial audio (one-shot at desk chair) | Low | **Planned** (Kenney *Impact Sounds* CC0 / local Foley) |
| `sfx_key_press` | Any 3D/keyboard calculator button pressed | Tactile vintage plastic clack (`_gen_key_click` baseline + Kenney *UI SFX Set* switch click, `0.94..1.06` pitch, `max_polyphony = 4`) | `SFX` | 3D at `$DaduDesk/Calculator3D` (or 2D in calc close-up), one-shot | High | **Procedural Active** (OGA `51 UI SFX` HTTP 200 CC0 pending browser download) |
| `sfx_key_release` | Calculator button returns up | Soft plastic spring-return tick (`-6 dB` vs press) | `SFX` | 2D / Calc focus, one-shot | Medium | **Planned** (pair from `51 UI SFX` CC0 pack) |
| `sfx_lcd_chirp` | Character appended to LCD (`CalcFocus`) | Short 50 ms dry piezo digit chirp (`_gen_tone(980 Hz)` baseline) | `SFX` | 2D / Calc focus, one-shot | High | **Procedural Active** (preserve piezo character) |
| `sfx_calc_error` | Wrong numeric answer (`ERR` / `LOL`) | Descending broken piezo buzz (`_gen_error_buzz` baseline + low plastic rattle) | `SFX` | 2D / Calc focus, one-shot | High | **Procedural Active** |
| `sfx_calc_syntax_err` | Double operator / invalid expression | Double short high-low stutter beep (`SYNTAX ERR`) | `SFX` | 2D / Calc focus, one-shot | High | **Planned** (layer short Kenney Digital tone + piezo clip) |
| `sfx_calc_div_zero` | Division by zero attempted | Dramatic electrical relay zap + sputter (`0.35 s`) | `SFX` | 2D / Calc focus, one-shot | High | **Planned** (add `play_div_zero()` in `AudioManager`) |
| `sfx_calc_glitch` | Rapid button mashing / `ERR: PERSONAL SPACE` | Short piezo stutter + mechanical casing buzz | `SFX` | 2D / Calc focus, one-shot | High | **Planned** (pair with LCD glitch shader + shake setting check) |
| `sfx_hint_reveal` | Hint activated (`Request Hint`) | Soft warm two-note notebook/pencil rustle + chime | `UI` | 2D interface audio, one-shot | High | **Planned** |
| `sfx_calc_victory` | Puzzle challenge solved | Exaggerated triumphant retro 4-note triad (`_gen_victory_chime`) | `SFX` | 2D one-shot | High | **Procedural Active** |
| `sfx_cassette_insert` | Approaching/starting cassette deck | Clunky plastic cassette door snap & tape seat | `SFX` | 3D at `$CassettePlayer` (`dadu_study.tscn`), one-shot | High | **Planned** (self-record or Freesound `stecman` browser verify) |
| `sfx_cassette_click` | Play / Stop / FF mechanical button | Heavy latching deck button clunk (`_gen_tone(190 Hz)` baseline -> real deck clunk) | `SFX` | 3D at `$CassettePlayer`, one-shot | High | **Procedural Active** |
| `sfx_cassette_rewind` | Switching/resetting cassette tape | High-speed motorized tape spool whir (`0.7 s`) | `SFX` | 3D at `$CassettePlayer`, one-shot | Medium | **Planned** |
| `amb_cassette_hiss` | While Dadu cassette recording plays | Warm analog oxide tape hiss (`-28 dBFS` under Dadu's voice) | `Ambience` | 3D at `$CassettePlayer`, looping during playback | Low | **Planned** (baked in Audacity or toggleable bed) |
| `vo_dadu_cassette` | Interacting with Cassette Player (`01..03`) | Dadu's filtered vintage cassette recordings (EN/BN) | `Voice` | 3D at `$CassettePlayer` (with wide `unit_size` so clear anywhere in study), dialogue | High | **Voice Recording Planned** (Audacity Chain B + `Music` ducking active) |
| `sfx_baba_ahem` | Baba interrupts / first fail | Original recorded stern dad throat clear (`_gen_baba_ahem` baseline) | `Voice` | 3D at `$BabaNPC` or 2D dialogue (`max_polyphony = 1`), dialogue | High | **Procedural Active** (replace via `VOICE_RECORDING_PLAN.md`) |
| `sfx_baba_sigh` | Repeated failures (`>= 3`) | Long disappointed dad exhale / sigh pool | `Voice` | Dialogue, one-shot (triggers `Music` ducking) | High | **Voice Recording Planned** |
| `sfx_baba_watch` | Idle countdown (`check_watch` comedy trigger) | Impatient breath + subtle watch crystal tap | `Voice` | Dialogue / 3D at `$BabaNPC`, one-shot | Medium | **Voice Recording Planned** |
| `vo_baba_lines` | Stage win, fail, div/0, idle, finale punchline | Recorded EN/BN father dialogue lines matching `DialogueCatalogue` & `ComedyDirector` | `Voice` | Dialogue (ducks `Music` by sidechain) | High | **Voice Recording Planned** (see `VOICE_RECORDING_PLAN.md`) |
| `sfx_heir_groan` | Player facepalm / defeated slump | Short wordless comedic exhale/groan | `Voice` | 2D / `$Player`, dialogue/one-shot | Medium | **Voice Recording Planned** |
| `sfx_tv_static` | Interacting with `$Environment/VintageTV` | Brief CRT static pop & degauss hum (`0.4 s`) before TV news gag text | `SFX` | 3D at `$Environment/VintageTV`, one-shot | Medium | **Planned** |
| `sfx_ui_hover` / `sfx_ui_confirm` | Title / Pause / Settings buttons | Clean gentle wooden/plastic UI tick (`-10 dB`, never harsh) | `UI` | 2D interface audio, one-shot | Low | **Planned** (Kenney *UI SFX Set* CC0) |
| `mus_living_room` | Exploration (`&"calm"`) | Nostalgic warm acoustic/harmonium household loop (`_gen_nostalgic_loop` baseline) | `Music` | 2D looping adaptive track | Medium | **Procedural Active** |
| `mus_puzzle_focus` | Calculator close-up | Subtly plucked inquisitive loop (crossfaded / low-passed calm stem) | `Music` | 2D looping adaptive track | Medium | **Planned** |
| `mus_final_exam` | Stage 5 countdown (`&"exam"`) | Tense rhythmic pulse (`_gen_tension_loop` baseline) | `Music` | 2D looping adaptive track | High | **Procedural Active** |
| `mus_finale_victory` | Campaign completed / Casio handover | Exaggerated triumphant fanfare cut abruptly by **record-scratch / electricity bill thud** on `"Now calculate this."` | `Music` | 2D one-shot stinger | High | **Planned** (Phase V finale) |
