# PUZZLE SYSTEM SPECIFICATION

## 1. Core Concept
The calculator's physical keypad is decoupled from its internal mathematical meaning via a deterministic **bijection (1-to-1 mapping)** per puzzle:
- **Digits (`0`–`9`):** Permuted bijectively (each physical digit maps to exactly one internal digit).
- **Operators (`+`, `-`, `*`, `/`):** Permuted bijectively (each physical operator maps to exactly one internal operator).
- **Control Keys (`=`, `C`, `⌫`, `(`, `)`):** Keep their structural role (`=` evaluates, `C` clears, `⌫` backspaces) so the player can always operate the device reliably.

The LCD displays the **physical** characters pressed by the player. When `=` is pressed, the engine translates the physical expression through the hidden mapping, parses it safely, and evaluates the result.

---

## 2. Architecture & Classes
Located in `res://scripts/puzzle/`:
1. `KeyMappingManager` (`key_mapping_manager.gd`):
   - Stores `digit_map: Dictionary[String, String]` and `op_map: Dictionary[String, String]`.
   - Provides `generate_mapping(rng: RandomNumberGenerator, swap_digits: int, swap_ops: int)` guaranteeing a valid 1-to-1 bijection.
   - Provides `translate_physical_to_internal(physical_expr: String) -> String` and `translate_internal_to_physical(internal_expr: String) -> String`.
2. `ExpressionParser` (`expression_parser.gd`):
   - Pure GDScript tokenizer + recursive-descent parser (NO `Expression` class or arbitrary eval).
   - Supports `+`, `-`, `*`, `/`, integer/decimal literals, unary minus, and parentheses `(`, `)`.
   - Operator precedence: `()` > `*`, `/` > `+`, `-` (left-associative).
   - Rejects malformed syntax, empty expressions, mismatched parentheses, and division by zero (`abs(divisor) < 1e-9`) with structured error codes (`ERR_SYNTAX`, `ERR_DIV_ZERO`, `ERR_EMPTY`).
3. `PuzzleData` (`puzzle_data.gd`):
   - Holds `stage`, `target_value`, `internal_solution`, `expected_physical_input`, `clues: Array[String]`, `max_attempts`, `time_limit_sec`.
4. `PuzzleGenerator` (`puzzle_generator.gd`):
   - Generates deterministic, seeded puzzles (`RandomNumberGenerator`) by constructing a clean internal expression first, computing its exact target, and translating it into the physical solution via `KeyMappingManager`.
   - Generates non-ambiguous deductive clues (e.g., `"Dadu's note: Pressing '7' actually rings up 9. Pressing '÷' acts like ×."`).
5. `PuzzleValidator` (`puzzle_validator.gd`):
   - Validates that:
     - `digit_map` and `op_map` are strict bijections (no collisions, no missing keys).
     - `expected_physical_input` translates to `internal_solution`.
     - `ExpressionParser.evaluate(internal_solution)` succeeds and equals `target_value`.
     - No division by zero occurs.
6. `CalculatorEngine` (`calculator_engine.gd`):
   - Manages the live physical input buffer, cursor/clear/backspace, LCD display string, expression submission, and emits typed signals (`display_changed`, `evaluation_succeeded`, `evaluation_failed`, `expression_error`).
7. `ChallengeManager` (`challenge_manager.gd`):
   - Orchestrates stages, attempts, score, streak, hints, and connects puzzle outcomes to Baba's dialogue & calculator reactions.

---

## 3. Vertical Slice Puzzle (Stage 1)
- **Target:** `18` (Baba asks: *"Make the screen equal 18. Simple enough, no?"*)
- **Hidden Wiring:**
  - Physical `7` -> Internal `9`
  - Physical `/` (÷) -> Internal `*` (×)
  - Physical `1` -> Internal `2`
  - (Other digits/operators either identity or swapped deterministically)
- **Clue on Dadu's Desk Note:**
  - *"Wiring Note #1: Key [7] is actually 9. Key [1] is actually 2. Key [÷] is wired to Multiply (×)."*
- **Expected Physical Input:** `7 / 1` -> Translates to `9 * 2` -> Evaluates to `18`.
- **Any valid equivalent physical expression** (e.g., `1 / 7` -> `2 * 9 = 18`) is also accepted because evaluation is mathematical, not string-matched!
