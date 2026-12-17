class_name ChallengeManager
extends Node
## Coordinates the 5-stage campaign, attempts, timer, hints, score, streaks, and Baba's dialogue.

signal challenge_started(puzzle: PuzzleData)
signal challenge_solved(puzzle: PuzzleData, score: int, streak: int)
signal challenge_failed_attempt(attempts_left: int, baba_line: String)
signal challenge_out_of_attempts(baba_line: String)
signal stage_timed_out(baba_line: String)
signal time_updated(seconds_left: float)
signal hint_revealed(hint_text: String, hints_left: int)
signal campaign_completed(final_score: int)
signal baba_spoke(line: String, mood: String)
signal deduction_feedback(physical_expr: String, outcome_summary: String)

const MAX_STAGES: int = 5

var current_stage: int = 1
var current_puzzle: PuzzleData = null
var attempts_used: int = 0
var consecutive_failures: int = 0
var score: int = 0
var streak: int = 0
var hints_left: int = 2
var time_remaining: float = 0.0
var is_solved: bool = false
var is_timer_active: bool = false

var _engine: CalculatorEngine = null
var _revealed_hint_count: int = 0


func bind_calculator(engine: CalculatorEngine) -> void:
	_engine = engine
	if not _engine.evaluation_succeeded.is_connected(_on_eval_succeeded):
		_engine.evaluation_succeeded.connect(_on_eval_succeeded)
	if not _engine.evaluation_failed.is_connected(_on_eval_failed):
		_engine.evaluation_failed.connect(_on_eval_failed)


func _process(delta: float) -> void:
	if not is_timer_active or is_solved or current_puzzle == null:
		return
	if current_puzzle.time_limit_sec <= 0.0:
		return
	time_remaining = maxf(0.0, time_remaining - delta)
	time_updated.emit(time_remaining)
	if time_remaining <= 0.0:
		is_timer_active = false
		if _engine != null:
			_engine.set_locked(true)
		var line: String = "Baba: \"Time's up! Even Dadu's pocket watch stopped waiting for you.\""
		baba_spoke.emit(line, "facepalm")
		stage_timed_out.emit(line)


func start_vertical_slice() -> void:
	start_stage(1, 0)


func start_stage(stage: int, seed_val: int = 0) -> void:
	current_stage = clampi(stage, 1, MAX_STAGES)
	var effective_seed: int = seed_val if (current_stage > 1 or seed_val != 0) else 0
	var puzzle: PuzzleData = PuzzleGenerator.generate_stage_puzzle(current_stage, effective_seed)
	start_puzzle(puzzle)


func start_puzzle(puzzle: PuzzleData) -> void:
	current_puzzle = puzzle
	current_stage = puzzle.stage
	attempts_used = 0
	is_solved = false
	hints_left = puzzle.hints_allowed
	_revealed_hint_count = 0
	time_remaining = puzzle.time_limit_sec
	is_timer_active = puzzle.time_limit_sec > 0.0

	if _engine != null:
		_engine.set_locked(false)
		_engine.configure(puzzle.mapping, puzzle.target_value)
	_sync_to_game_state()
	challenge_started.emit(puzzle)
	time_updated.emit(time_remaining)
	baba_spoke.emit(puzzle.prompt_text, "strict")


func next_stage() -> void:
	if current_stage >= MAX_STAGES:
		campaign_completed.emit(score)
		return
	start_stage(current_stage + 1, current_stage * 73 + 19)


func restart_current_puzzle() -> void:
	if current_puzzle == null:
		start_vertical_slice()
		return
	start_puzzle(current_puzzle)


func request_hint() -> String:
	if current_puzzle == null or is_solved or hints_left <= 0:
		return ""
	hints_left -= 1
	var hint_text: String = ""
	if _revealed_hint_count < current_puzzle.clues.size():
		hint_text = current_puzzle.clues[_revealed_hint_count]
		_revealed_hint_count += 1
	else:
		hint_text = "Dadu's Tip: Try pressing '%s' first." % current_puzzle.expected_physical_input.substr(0, 1)
	hint_revealed.emit(hint_text, hints_left)
	baba_spoke.emit("Baba: \"Fine, take one hint. Don't make it a habit.\"", "strict")
	return hint_text


func get_attempts_left() -> int:
	if current_puzzle == null:
		return 0
	return maxi(0, current_puzzle.max_attempts - attempts_used)


func _on_eval_succeeded(result_text: String, _value: float) -> void:
	if current_puzzle == null or is_solved:
		return
	is_solved = true
	is_timer_active = false
	consecutive_failures = 0
	streak += 1
	var stage_bonus: int = 100 * current_stage * streak
	score += stage_bonus
	var phys_buf: String = _engine.get_raw_buffer() if _engine != null else ""
	if _engine != null:
		_engine.set_locked(true)
	_sync_to_game_state()
	deduction_feedback.emit(phys_buf, "Solved = %s" % result_text)

	var lang: String = _get_lang()
	if current_stage >= MAX_STAGES:
		var final_line: String = "বাবা: \"...দারুণ! দাদুর ক্যালকুলেটরকে বশ করে ফেলেছো। ক্যাসিও fx-991CW এখন তোমার।\"" if lang == "bn" else "Baba: \"...Bravo. You actually tamed Dadu's calculator. The Casio fx-991CW is yours.\""
		baba_spoke.emit(final_line, "impressed")
		challenge_solved.emit(current_puzzle, score, streak)
		campaign_completed.emit(score)
	else:
		var line: String = DialogueCatalogue.get_win_line(streak, lang)
		baba_spoke.emit(line, "impressed")
		challenge_solved.emit(current_puzzle, score, streak)


func _on_eval_failed(reason: String, physical_expr: String) -> void:
	if current_puzzle == null or is_solved:
		return
	attempts_used += 1
	consecutive_failures += 1
	streak = 0
	_sync_to_game_state()
	var left: int = get_attempts_left()
	var lang: String = _get_lang()
	var line: String = DialogueCatalogue.get_failure_line(consecutive_failures, reason, lang)
	baba_spoke.emit(line, "disappointed")
	challenge_failed_attempt.emit(left, line)

	if reason.begins_with("WRONG_VALUE:"):
		var got_val: String = reason.substr(12)
		deduction_feedback.emit(physical_expr, "Wired result: %s (Wiring worked, try another key!)" % got_val)
	else:
		deduction_feedback.emit(physical_expr, "Syntax/Math Error: %s" % reason)

	if left <= 0:
		is_timer_active = false
		if _engine != null:
			_engine.set_locked(true)
		var out_line: String = DialogueCatalogue.get_out_of_attempts_line(lang)
		baba_spoke.emit(out_line, "facepalm")
		challenge_out_of_attempts.emit(out_line)


func _get_lang() -> String:
	if not is_inside_tree():
		return "en"
	var gs: Node = get_node_or_null("/root/GameState")
	return str(gs.get("language")) if gs != null else "en"


func _sync_to_game_state() -> void:
	if not is_inside_tree():
		return
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.set("current_stage", current_stage)
		gs.set("score", score)
		gs.set("streak", streak)
		gs.set("campaign_completed", current_stage >= MAX_STAGES and is_solved)
		if is_solved:
			gs.call("save_to_disk")
