class_name PuzzleGenerator
extends RefCounted
## Generates deterministic, validated calculator puzzles for each stage.

const STAGE_TITLES: Dictionary[int, String] = {
	1: "Stage 1: The First Impression",
	2: "Stage 2: Family Expectations",
	3: "Stage 3: The Electrical Incident",
	4: "Stage 4: Dadu's Nightmare",
	5: "Stage 5: The Inheritance",
}

static func create_vertical_slice_puzzle() -> PuzzleData:
	var mapping := KeyMappingManager.new()
	var d_map: Dictionary[String, String] = {
		"0": "0",
		"1": "2",
		"2": "1",
		"3": "3",
		"4": "4",
		"5": "5",
		"6": "6",
		"7": "9",
		"8": "8",
		"9": "7",
	}
	var o_map: Dictionary[String, String] = {
		"+": "-",
		"-": "+",
		"*": "/",
		"/": "*",
	}
	mapping.set_explicit_mapping(d_map, o_map)

	var puzzle := PuzzleData.new()
	puzzle.stage = 1
	puzzle.title = "Stage 1: The First Impression"
	puzzle.prompt_text = "Baba: \"Show me 18 on that relic. And don't embarrass me.\""
	puzzle.target_value = 18.0
	puzzle.internal_solution = "9*2"
	puzzle.expected_physical_input = mapping.translate_internal_to_physical(puzzle.internal_solution)
	puzzle.clues = [
		"Dadu's Sticky Note: Key [7] is wired to 9.",
		"Dadu's Sticky Note: Key [1] is wired to 2.",
		"Dadu's Sticky Note: Key [÷] is wired to Multiply (×).",
	]
	puzzle.max_attempts = 5
	puzzle.hints_allowed = 2
	puzzle.time_limit_sec = 0.0
	puzzle.mapping = mapping

	assert(PuzzleValidator.validate(puzzle), "Vertical slice puzzle failed validation!")
	return puzzle


static func generate_stage_puzzle(stage: int, seed_val: int) -> PuzzleData:
	if stage <= 1 and seed_val == 0:
		return create_vertical_slice_puzzle()

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val + stage * 101

	var swap_digits: int = mini(2 + stage * 2, 10)
	var swap_ops: int = mini(2 + (stage / 2), 4)

	var mapping := KeyMappingManager.new()
	mapping.generate_mapping(rng, swap_digits, swap_ops)

	var a: int = rng.randi_range(2, 9)
	var b: int = rng.randi_range(2, 9)
	var ops: Array[String] = ["+", "-", "*"]
	var op_idx: int = rng.randi_range(0, ops.size() - 1)
	var op: String = ops[op_idx]
	var internal_expr: String = "%d%s%d" % [a, op, b]

	if stage >= 3:
		var c: int = rng.randi_range(1, 5)
		if stage >= 4:
			internal_expr = "(%d%s%d)+%d" % [a, op, b, c]
		else:
			internal_expr = "%d%s%d+%d" % [a, op, b, c]

	var parser := ExpressionParser.new()
	var eval_res: ExpressionParser.ParseResult = parser.evaluate(internal_expr)
	if not eval_res.ok:
		return create_vertical_slice_puzzle()

	var puzzle := PuzzleData.new()
	puzzle.stage = stage
	puzzle.title = STAGE_TITLES.get(stage, "Stage %d" % stage)
	puzzle.target_value = eval_res.value
	if stage == 5:
		puzzle.prompt_text = "Baba: \"Final test. Give me %s. Earn the Casio.\"" % _format_number(puzzle.target_value)
	else:
		puzzle.prompt_text = "Baba: \"Give me %s. No excuses.\"" % _format_number(puzzle.target_value)
	puzzle.internal_solution = internal_expr
	puzzle.expected_physical_input = mapping.translate_internal_to_physical(internal_expr)
	puzzle.clues = _build_clues(mapping, internal_expr)
	puzzle.max_attempts = maxi(3, 6 - stage)
	puzzle.hints_allowed = 2 if stage <= 3 else 1
	match stage:
		3:
			puzzle.time_limit_sec = 120.0
		4:
			puzzle.time_limit_sec = 90.0
		5:
			puzzle.time_limit_sec = 75.0
		_:
			puzzle.time_limit_sec = 0.0
	puzzle.mapping = mapping

	if not PuzzleValidator.validate(puzzle):
		return create_vertical_slice_puzzle()
	return puzzle


static func _build_clues(mapping: KeyMappingManager, internal_expr: String) -> Array[String]:
	var clues: Array[String] = []
	var seen: Dictionary[String, bool] = {}
	for i: int in range(internal_expr.length()):
		var internal_ch: String = internal_expr.substr(i, 1)
		if internal_ch in ["(", ")"] or seen.has(internal_ch):
			continue
		seen[internal_ch] = true
		var phys_ch: String = mapping.map_internal_char(internal_ch)
		clues.append("Wiring Note: Physical [%s] sends [%s]." % [_pretty_symbol(phys_ch), _pretty_symbol(internal_ch)])
	return clues


static func _pretty_symbol(ch: String) -> String:
	match ch:
		"*":
			return "×"
		"/":
			return "÷"
		_:
			return ch


static func _format_number(val: float) -> String:
	if absf(val - roundf(val)) < 1e-5:
		return str(int(roundf(val)))
	return "%.2f" % val
