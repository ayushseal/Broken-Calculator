# GAME DESIGN DOCUMENT — THE BROKEN CALCULATOR: DADU'S LAST TEST

**Tagline:** *You inherited his calculator. Now survive his mathematics.*  
**Engine:** Godot 4.x (GDScript 2.0, Forward+/Compatibility-safe materials)  
**Genre:** Realistic 3D Comedy Puzzle-Adventure (visual overhaul in feasibility)  
**Target Platform:** Offline Desktop (Windows / Linux / macOS)

---

## 1. High Concept & Core Fantasy
Set in a warm, nostalgic Indian household, the player (**The Heir**) must prove to their strict, dramatic father (**Baba**) that they can operate their late grandfather (**Dadu**)'s ancient, faultily wired calculator in order to earn a brand-new **Casio fx-991CW**.

The calculator is not a passive prop—it is a smug, sarcastic, electrically glitchy antagonist whose physical keycaps do not match its internal wiring. The player explores the room for environmental clues, experiments on the keypad, deduces the deterministic 1-to-1 key remapping, and solves Baba's escalating mathematical challenges.

---

## 2. Core Gameplay Loop
1. **Explore & Investigate:** Walk around the household in third-person, inspect objects (Dadu's notes, cassette player, family photos, the boxed Casio fx-991CW), and gather wiring clues.
2. **Approach the Desk:** Interact (`E`) with Dadu's Desk to smoothly transition the camera into a close-up, readable view of the 3D calculator.
3. **Experiment & Deduce:** Press physical keys on the 3D keypad (via click or keyboard). The LCD shows the **physical keys pressed**, while the internal engine evaluates the **remapped mathematical meaning**.
4. **Solve & React:** Press `=` to submit.
   - **Correct:** The calculator grudgingly displays the result, Baba delivers a backhanded compliment, and the player advances.
   - **Incorrect:** The calculator mocks the player (`ERR`, `LOL`, `HUMAN ERROR`), vibrates/sparks, and Baba delivers context-sensitive disappointment.
5. **Escalate:** Across 5 stages, mappings become more complex, operator precedence and parentheses are introduced, and timers/attempt limits raise the comedic stakes.

---

## 3. Characters
| Character | Role | Personality | Key Mechanics |
|---|---|---|---|
| **The Heir** | Playable Protagonist | College-age, bewildered, determined | 3rd-person movement, object inspection, calculator interaction |
| **Baba** | The Evaluator | Strict, impatient, dramatic, secretly proud | Context-sensitive dialogue reactions to streaks, failures, and wins |
| **Dadu** | The Mysterious Mentor | Calm, philosophical, dry humour | Environmental clues, handwritten notes, cassette recordings |
| **The Calculator** | Main Antagonist | Arrogant, sarcastic, mildly hostile | Physical button travel, LCD pixel expressions, casing vibration, glitch buzz |

---

## 4. World & Environments
1. **The Living Room (Vertical Slice & Main Hub):** Warm afternoon sunlight, ceiling fan, wooden study desk, sofa, bookshelf, wall clock, cassette player, family photos, and the coveted Casio fx-991CW box.
2. **Dadu's Study (Phase 4):** Repair workbench, electrical diagrams, spare keycaps, battery drawer, and deeper lore/clues.
3. **Final Examination (Phase 4):** Reuses the Living Room with dramatic late-evening lighting, focused spotlighting on the desk, tighter camera framing, and tense audio.

---

## 5. Progression Structure (5 Stages)
1. **Stage 1 — The First Impression:** Small 2-operand challenge (`+` or `×`), generous clues in Dadu's sticky note, no timer.
2. **Stage 2 — Family Expectations:** More swapped digits and operators; Baba begins tapping his foot.
3. **Stage 3 — The Electrical Incident:** Multi-step expressions with operator precedence (`+`, `-`, `×`, `÷`) and environmental clues.
4. **Stage 4 — Dadu's Nightmare:** Parentheses, 3+ operations, limited hints, countdown pressure.
5. **Stage 5 — The Inheritance:** Final examination with full keypad remapping, strict attempts, and dramatic finale handing over the Casio fx-991CW.

---

## 6. Vertical Slice Scope (Milestone 1)
- Playable third-person character in a greybox Living Room.
- Smooth follow camera + smooth transition to Calculator Close-Up camera.
- Interactable Dadu's Desk & 3D Calculator with animated physical keys and segmented LCD display.
- Deterministic `KeyMappingManager`, safe `ExpressionParser` (no `Expression` eval), `PuzzleGenerator`, `PuzzleValidator`, `CalculatorEngine`, and `ChallengeManager`.
- 1 fixed valid mapping + 1 solvable challenge with a readable clue note on the desk.
- Context-sensitive Baba dialogue & Calculator LCD expressions (`ERR`, `LOL`, `NICE?`).
