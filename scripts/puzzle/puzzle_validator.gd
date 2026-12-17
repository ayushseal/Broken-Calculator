class_name PuzzleValidator
extends RefCounted
## Validates that a PuzzleData instance has a strict 1-to-1 key mapping and a solvable mathematical target.

static func validate(puzzle: PuzzleData) -> bool:
	if puzzle == null or puzzle.mapping == null:
		return false
	if not puzzle.mapping.is_valid_bijection():
		return false
	if puzzle.internal_solution.is_empty() or puzzle.expected_physical_input.is_empty():
		return false

	var translated: String = puzzle.mapping.translate_physical_to_internal(puzzle.expected_physical_input)
	if translated != puzzle.internal_solution:
		return false

	var parser := ExpressionParser.new()
	var res: ExpressionParser.ParseResult = parser.evaluate(puzzle.internal_solution)
	if not res.ok:
		return false

	return absf(res.value - puzzle.target_value) < 1e-4
