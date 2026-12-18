# VOICE_RECORDING_PLAN.md
## ₹0 Offline Voice Recording & Audacity Processing Pipeline (*Baba* & *Dadu*)

**Budget:** **Strictly ₹0** (Audacity `3.x` free open-source desktop software + local microphone/quiet bedroom closet + built-in Audacity effects; **zero paid AI voice generators or cloud APIs**).  
**Rule Check:** Do **NOT** invent new canonical dialogue lines. Every line below is verbatim from `scripts/dialogue/dialogue_catalogue.gd`, `scripts/dialogue/comedy_director.gd`, `scripts/world/dadu_study.gd`, and `scripts/world/living_room.gd`.  
**Tooling Note:** `audacity` and `ffmpeg` are **not currently installed** on this workstation and must be downloaded free from `https://www.audacityteam.org/` before recording sessions begin.

---

## 1. Character Voice Identities & Performance Direction

### 1.1 Baba (48–52yo Bengali Father — Live Living-Room Foil)
- **Vocal Persona:** Clear baritone-midrange Bengali household father (`en-IN` slightly clipped rhythm + natural `bn` Bengali delivery). Never cartoony yelling — **controlled, dry, subtly exasperated middle-class dad authority**.
- **Microphone Distance:** `15–20 cm` slightly off-axis (`~30°`) behind a DIY sock/foam pop filter inside a wardrobe/curtain-draped corner to suppress concrete-wall room echo.
- **Recording Target:** `44100 Hz` (or `48000 Hz`), Mono, `24-bit` WAV capture during editing → export **`44100 Hz` Mono `.ogg`** (or 16-bit WAV) for Godot `Voice` bus.

### 1.2 Dadu (70s+ Elderly Bengali Grandfather — Warm Analog Cassette)
- **Vocal Persona:** Unhurried, warm, lightly raspy elderly Bengali professor/tinkerer. Slower cadence (`~15%` more deliberate pauses), dry amused smile behind philosophical phrasing.
- **Cassette Authenticity without Mud:** Recorded dry & clean FIRST using the same closet booth as Baba, **then** processed through the Audacity Cassette Coloration Chain below so every word stays 100% intelligible through laptop/desktop speakers and matches subtitles.

---

## 2. Audacity Free Offline Processing Chains

Record **`3 seconds` of silent room air** at the start of every session for noise profiling.

### Chain A — Baba & Reaction Bites (Crisp Living-Room Dialogue)
1. **High-Pass Filter** (`Effect → EQ and Filters → Filter Curve EQ` or *High-Pass Filter*): Cutoff **`85 Hz`**, roll-off `24 dB/oct` (removes AC/fan rumble & desk thumps).
2. **Noise Reduction** (`Effect → Noise Removal and Repair → Noise Reduction`): Sample the 3s room silence (*Get Noise Profile*), apply **`Noise Reduction: 8 dB`**, `Sensitivity: 6.0`, `Frequency Smoothing: 3` (keep subtle to avoid metallic chirping).
3. **Filter Curve EQ** (Dialogue Presence):
   - Slight mud trim: `-2 dB` around `250–350 Hz`
   - Gentle clarity lift: `+2 dB` wide bell around `3 kHz`
4. **Compressor** (`Effect → Volume and Compression → Compressor`): Threshold `-20 dB`, Ratio `2.5:1`, Attack `0.15 s`–`0.20 s`, Release `0.8 s`, Make-up Gain enabled.
5. **Loudness Normalization** (`Effect → Volume and Compression → Loudness Normalization` / `Normalize`): Target **LUFS `-16` to `-18` (speech clip average)** or peak `-1.0 dB` with **Remove DC Offset** checked, ensuring consistent volume across both English and Bengali takes so `Voice`-to-`Music` sidechain ducking (`threshold = -28 dB`, `ratio = 6.0` in `audio_manager.gd`) engages reliably on every spoken line!

### Chain B — Dadu Cassette Recordings (Intimate Analog Tape Coloration)
Run steps 1–4 from Chain A first (clean speech before tape dirt!), then:
1. **High-Pass & Low-Pass Bandlimit (`Filter Curve EQ`):**
   - High-Pass at **`220 Hz`** (removes modern studio sub-bass so voice sounds like a small tabletop mono speaker)
   - Low-Pass at **`4.8 kHz – 5.5 kHz`** (removes brittle digital sibilance while preserving consonants `T`, `K`, `S`, `Ch` cleanly for readability!)
2. **Midrange Tape Resonance:** Narrow `+2.5 dB` to `+3.5 dB` bump around **`1.2 kHz – 1.8 kHz`**.
3. **Gentle Tape Compression:** Ratio `3.5:1`, Threshold `-18 dB` to mimic magnetic tape saturation.
4. **Subtle Tape Hiss + Mechanical Engage Mix (Track Layer in Audacity):** Layer continuous CC0 cassette deck motor hum / oxide hiss at **`-28 dBFS` relative to Dadu's voice** (`-28` to `-32 dB` below peak speech) with a 150 ms mechanical *play-button clack* lead-in and *stop click* tail.
5. **Final Normalize:** Normalize peak amplitude to **`-1.5 dB`**.

---

## 3. Canonical Voice-Recording Sheet (Zero New Canonical Lines)

Every line below is extracted verbatim from the current codebase (`dialogue_catalogue.gd`, `comedy_director.gd`, `dadu_study.gd`, `living_room.gd`). Record **EN** and **BN** takes for bilingual parity where already authored, plus short **reaction-only vocal bites** (`<1.2 s`) so repeated puzzle play stays snappy without talking over player concentration.

### A. Baba Non-Verbal Reaction Pool (High Priority — Used Throughout Gameplay)
| Clip ID | Prompt / Acting Direction | Target Duration | Source Cue Trigger |
|---|---|---|---|
| `vo_baba_ahem_01..03` | Stern sharp throat-clear (`"Ahem!"`), polite cough, impatient hum (`"Hmph."`) | `0.4–0.8 s` | `sfx_baba_ahem` (`audio_manager.gd` replacement pool) |
| `vo_baba_sigh_01..03` | Long deflated dad exhale, nasal exasperated groan, quiet head-shake `"Tch-tch"` | `0.9–1.5 s` | `sfx_baba_sigh` (3+ consecutive failures) |
| `vo_baba_watch_01` | Quick dry impatient breath / lip smack while tapping wristwatch | `0.6–1.0 s` | `check_watch` (`comedy_director.gd`) |
| `vo_baba_chuckle_01..02` | Short surprised nose-laugh / begrudging `"Hmm, okay"` | `0.6–1.1 s` | `approve` & `eyebrow_raise` |

### B. Baba Full Canonical Lines (`dialogue_catalogue.gd`, `comedy_director.gd`, `living_room.gd`)
| File Prefix | Language | Verbatim Line Text | Tone / Delivery Note |
|---|---|---|---|
| `vo_baba_win_1` | EN | `"Acceptable. Your grandfather would have been mildly impressed."` | Deadpan approval, slight raised eyebrow |
| `vo_baba_win_1` | BN | `"মন্দ না। দাদু থাকলে হয়তো একটু খুশি হতেন।"` | Warm restrained Bengali nod |
| `vo_baba_win_2` | EN | `"Hmm. Not terrible. Maybe the Casio is not a complete waste of money."` | Reluctant dad logic |
| `vo_baba_win_2` | BN | `"হুঁ। ক্যাসিও কেনাটা তাহলে একেবারে জলে যাবে না।"` | Dry conversational |
| `vo_baba_win_3` | EN | `"Two in a row? Don't let it get to your head."` | Quick cautionary smirk |
| `vo_baba_win_3` | BN | `"পরপর দুটো? বেশি ওড়ার দরকার নেই।"` | Classic Bengali parent restraint |
| `vo_baba_fail_1` | EN | `"Dadu managed this with one hand."` | Matter-of-fact disappointment |
| `vo_baba_fail_1` | BN | `"দাদু তো এটা এক হাতেই করতেন!"` | Sharp stressed `"এক হাতেই"` |
| `vo_baba_fail_2` | EN | `"The calculator is broken, but apparently so is your mathematics."` | Crisp comedic pause before `"so is"` |
| `vo_baba_fail_2` | BN | `"ক্যালকুলেটরটা ভাঙা ঠিকই, তবে তোমার অঙ্কটাও সুবিধের নয়।"` | Deadpan punchline |
| `vo_baba_fail_3` | EN | `"Your father is reconsidering the purchase."` | Formal, ominous, slightly theatrical |
| `vo_baba_fail_3` | BN | `"আমি নতুন ক্যাসিও কেনার কথাটা আবার ভাবছি।"` | Measured tone |
| `vo_baba_rfail_1` | EN | `"Would you like me to call your mathematics teacher?"` | Polite mock concern |
| `vo_baba_rfail_1` | BN | `"তোমার অঙ্কের স্যারকে কি ফোন করবো?"` | Rising pitch question |
| `vo_baba_rfail_2` | EN | `"Your grandfather used this for forty years."` | Nostalgic guilt-trip |
| `vo_baba_rfail_2` | BN | `"দাদু চল্লিশ বছর ধরে এটা চালিয়েছেন।"` | Heavy emphasis on `"চল্লিশ বছর"` |
| `vo_baba_rfail_3` | EN | `"Even the battery is disappointed."` | Ultra-dry whisper/deadpan |
| `vo_baba_rfail_3` | BN | `"ব্যাটারিটা পর্যন্ত হতাশ হয়ে গেছে।"` | Slight sigh after line |
| `vo_baba_div0` | EN | `"Dividing by zero? Are you trying to blow up the living room?"` | Shocked widening eyes |
| `vo_baba_div0` | BN | `"শূন্য দিয়ে ভাগ? ঘরটা কি উড়িয়ে দেবে নাকি?"` | Exclaimed Bengali astonishment |
| `vo_baba_syntax` | EN | `"Check your syntax! Even broken wires can't evaluate broken operators."` | Crisp exasperated scold |
| `vo_baba_syntax` | BN | `"আগে ঠিক করে চিহ্ন বসাও! পরপর দুটো চিহ্ন দিলে অঙ্ক হয় না।"` | Stern teacher cadence |
| `vo_baba_out` | EN | `"Enough! Clear the desk and start over before I lock the Casio in the cupboard."` | Dramatic authority |
| `vo_baba_out` | BN | `"ব্যস! সব মুছে আবার শুরু করো, নইলে ক্যাসিও আলমারিতে তুলে রাখবো।"` | Firm finality |
| `vo_baba_idle_1` | EN | `"Should I bring tea, or are we finishing this today?"` | Impatient casual sarcasm |
| `vo_baba_idle_1` | BN | `"চা নিয়ে আসবো, নাকি আজকের মধ্যেই শেষ করবে?"` | Raising teacup gesture cadence |
| `vo_baba_idle_2` | EN | `"The ceiling fan is turning faster than your mental arithmetic."` | Glance up at ceiling fan |
| `vo_baba_idle_2` | BN | `"সিলিং ফ্যানটা তোমার মাথার চেয়েও দ্রুত ঘুরছে।"` | Dry sarcasm |
| `vo_baba_idle_3` | EN | `"In my time, we didn't even have a working '=' key."` | Old-school exaggeration |
| `vo_baba_idle_3` | BN | `"আমাদের সময়ে তো '=' বোতামটাই ঠিকমতো কাজ করতো না!"` | Nostalgic grumble |
| `vo_baba_tv_block` | EN | `"No cricket on TV until you finish Dadu's test!"` | Instant strict snap |
| `vo_baba_tv_block` | BN | `"দাদুর পরীক্ষা শেষ না হলে টিভিতে কোনো ক্রিকেট নয়!"` | Classic household rule |
| `vo_baba_casio_lock` | EN | `"Don't even look at the Casio box until you pass all 5 stages."` | Protective warning |
| `vo_baba_casio_unlock` | EN | `"Go on, take the Casio fx-991CW. You survived Dadu's test."` | Warm reluctant pride |
| `vo_baba_egg_007` | EN | `"Licensed to fail? Focus on the problem!"` | Deadpan annoyance |

### C. Dadu Cassette Canonical Lines (`comedy_director.gd` & `dadu_study.gd`)
| Clip ID | Language | Verbatim Line Text | Cassette Processing & Delivery |
|---|---|---|---|
| `vo_dadu_cassette_1` | EN | `"The labels on the keys are merely polite suggestions."` | Calm, amused; Chain B + faint click start |
| `vo_dadu_cassette_1` | BN | `"বোতামের ওপরের লেখাগুলো শুধুই ভদ্রতার খাতিরে দেওয়া।"` | Warm elderly Bengali chuckle |
| `vo_dadu_cassette_2` | EN | `"A broken wire does not destroy truth. It merely translates it."` *(also variant `"Beta, a broken wire..."` in `dadu_study.gd`)* | Philosophical pause before `"It merely translates it"` |
| `vo_dadu_cassette_2` | BN | `"তার ছিঁড়ে গেলে সত্যি হারায় না, শুধু রূপ বদলায়।"` | Calm, reassuring wisdom |
| `vo_dadu_cassette_3` | EN | `"If your father checks his watch, multiply with confidence."` | Knowing dry chuckle |
| `vo_dadu_cassette_3` | BN | `"বাবা ঘড়ি দেখলে আত্মবিশ্বাসের সাথে গুণ করে ফেলো।"` | Mischievous grandpa smile |
| `vo_dadu_study_2` *(legacy `dadu_study.gd`)* | EN | `"Never trust the paint on a plastic button. Test one key, watch the pattern."` | Cryptic hint cadence |
| `vo_dadu_study_3` *(legacy `dadu_study.gd`)* | EN | `"If your father taps his foot, multiply faster. Or blame the battery."` | Dry amused finale |

### D. Heir Reaction Bites (Short Wordless / Light Foley)
- `vo_heir_sigh_01..02` / `vo_heir_groan_01` (`0.5–0.9 s`): Comic bewildered sigh or quiet head-scratch `"Huh?"` / muffled groan on `facepalm`. Keep wordless so the protagonist stays universally relatable.

---

## 4. Naming & Storage Convention (for Phase III Import)
- Save lossless editable `.aup3` + raw WAV stems locally outside Git (`raw_voice/`), and export trimmed **`res://assets/audio/voice/<clip_id>.ogg`** (Vorbis quality `5` / `~112 kbps` mono) so dialogue adds `< 4 MB` total to `.pck` builds and loads 100% offline.
