class_name PuzzleData
extends RefCounted
## Immutable data container for a single calculator puzzle challenge.

var stage: int = 1
var title: String = ""
var prompt_text: String = ""
var target_value: float = 0.0
var internal_solution: String = ""
var expected_physical_input: String = ""
var clues: Array[String] = []
var max_attempts: int = 5
var hints_allowed: int = 2
var time_limit_sec: float = 0.0
var mapping: KeyMappingManager = null
