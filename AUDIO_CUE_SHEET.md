# AUDIO CUE SHEET — THE BROKEN CALCULATOR: DADU'S LAST TEST

## 1. Godot Audio Bus Architecture
Configure in `default_bus_layout.tres`:
- `Master`
  - `Music` (ducked by -6 dB when `Voice` or Baba dialogue is active)
  - `SFX` (calculator keys, sparks, footsteps)
  - `Ambience` (ceiling fan, wall clock, distant household/traffic)
  - `Voice` (Dadu cassette clips, Baba throat-clear/sighs, Heir reactions)
  - `UI` (menu hover, confirm, hint chime)

---

## 2. Cue Sheet
| Cue ID | Event / Trigger | Bus | Priority | Notes |
|---|---|---|---|---|
| `amb_fan_loop` | Living room loaded | `Ambience` | Low | Soft rhythmic hum, 3D spatialized at ceiling fan |
| `amb_clock_tick` | Living room loaded | `Ambience` | Low | 1 Hz subtle tick |
| `sfx_key_press` | Any calculator key pressed | `SFX` | High | Crisp vintage plastic clack + slight pitch randomization (`0.95..1.05`) |
| `sfx_key_release` | Key returns to rest | `SFX` | Medium | Softer return click |
| `sfx_lcd_chirp` | Character appears on LCD | `SFX` | High | Short 8-bit piezo beep |
| `sfx_calc_spark` | Wrong answer / division by zero | `SFX` | High | Electrical buzz + fizzle |
| `sfx_calc_victory` | Challenge solved | `SFX` | High | Satisfying retro chime |
| `sfx_baba_ahem` | Baba reacts / interrupts | `Voice` | High | Stern throat clearing |
| `sfx_baba_sigh` | Repeated player failure | `Voice` | High | Long disappointed sigh |
| `sfx_heir_groan` | Player facepalms / frustrated | `Voice` | Medium | Comic groan |
| `mus_living_room` | Exploration state | `Music` | Medium | Warm acoustic/harmonium-inspired nostalgic loop |
| `mus_puzzle_focus` | Calculator close-up state | `Music` | Medium | Plucked, inquisitive, slightly tense |
| `mus_final_exam` | Stage 5 countdown | `Music` | High | Driving tempo as timer drops |
