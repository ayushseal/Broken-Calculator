# Headless test runner for The Broken Calculator: Dadu's Last Test
# Run: godot --headless --path . --script res://tests/test_runner.gd
extends SceneTree

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	var tests: Array[String] = [
		"test_key_mapping_bijection",
		"test_expression_parser",
		"test_vertical_slice_puzzle",
		"test_procedural_stages",
		"test_calculator_and_challenge_flow",
		"test_five_stage_progression_and_hints",
		"test_puzzle_fuzz_200",
		"test_audio_buses_configured",
		"test_characters_and_comedy_director",
		"test_save_load_round_trip",
		"test_living_room_scene_loads",
		"test_dadu_study_scene_loads",
	]
	for t: String in tests:
		if call(t) != true:
			failed += 1
			push_error("FAIL %s: did not finish (runtime error?)" % t)

	print("Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func assert_true(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected true" % label)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		push_error("FAIL %s: expected %s, got %s" % [label, str(expected), str(actual)])


func test_key_mapping_bijection() -> bool:
	var km := KeyMappingManager.new()
	assert_true(km.is_valid_bijection(), "identity is valid bijection")
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	km.generate_mapping(rng, 6, 4)
	assert_true(km.is_valid_bijection(), "generated mapping is valid bijection")
	var phys: String = km.translate_internal_to_physical("9*2+1")
	var back: String = km.translate_physical_to_internal(phys)
	assert_eq(back, "9*2+1", "round-trip physical/internal translation")
	return true


func test_expression_parser() -> bool:
	var parser := ExpressionParser.new()
	var r1: ExpressionParser.ParseResult = parser.evaluate("2+3*4")
	assert_true(r1.ok and absf(r1.value - 14.0) < 1e-5, "operator precedence")

	var r2: ExpressionParser.ParseResult = parser.evaluate("(2+3)*4")
	assert_true(r2.ok and absf(r2.value - 20.0) < 1e-5, "parentheses")

	var r3: ExpressionParser.ParseResult = parser.evaluate("8/0")
	assert_true(not r3.ok and r3.error_code == ExpressionParser.ErrorCode.ERR_DIV_ZERO, "division by zero blocked")

	var r4: ExpressionParser.ParseResult = parser.evaluate("9+*2")
	assert_true(not r4.ok and r4.error_code == ExpressionParser.ErrorCode.ERR_SYNTAX, "invalid syntax rejected")
	return true


func test_vertical_slice_puzzle() -> bool:
	var p: PuzzleData = PuzzleGenerator.create_vertical_slice_puzzle()
	assert_true(PuzzleValidator.validate(p), "vertical slice puzzle validates")
	assert_eq(p.expected_physical_input, "7/1", "vertical slice expected physical input")
	return true


func test_procedural_stages() -> bool:
	for stage: int in range(1, 6):
		var p: PuzzleData = PuzzleGenerator.generate_stage_puzzle(stage, 100 + stage)
		assert_true(PuzzleValidator.validate(p), "stage %d puzzle validates" % stage)
	return true


func test_calculator_and_challenge_flow() -> bool:
	var engine := CalculatorEngine.new()
	var cm := ChallengeManager.new()
	root.add_child(engine)
	root.add_child(cm)
	cm.bind_calculator(engine)
	cm.start_vertical_slice()

	# Wrong answer first
	engine.press_key("1")
	engine.press_key("+")
	engine.press_key("1")
	engine.press_key("=")
	assert_eq(cm.attempts_used, 1, "wrong attempt increments attempts_used")
	assert_true(not cm.is_solved, "wrong attempt does not solve")

	# Clear and enter correct physical keys: 7 / 1 -> 9 * 2 = 18
	engine.press_key("C")
	engine.press_key("7")
	engine.press_key("/")
	engine.press_key("1")
	engine.press_key("=")
	assert_true(cm.is_solved, "correct physical input solves puzzle")
	assert_eq(cm.score, 100, "score awarded on solve")

	# Restart challenge
	cm.restart_current_puzzle()
	assert_true(not cm.is_solved, "restart resets is_solved")
	assert_eq(cm.attempts_used, 0, "restart resets attempts_used")
	assert_eq(engine.get_display_text(), "0", "restart clears display")

	cm.queue_free()
	engine.queue_free()
	return true


func test_characters_and_comedy_director() -> bool:
	var heir_scene: PackedScene = load("res://scenes/characters/heir_character.tscn") as PackedScene
	var baba_scene: PackedScene = load("res://scenes/characters/baba_character.tscn") as PackedScene
	assert_true(heir_scene != null and baba_scene != null, "character scenes load")
	var heir: Node = heir_scene.instantiate()
	var baba: Node = baba_scene.instantiate()
	root.add_child(heir)
	root.add_child(baba)
	var heir_tree: AnimationTree = heir.get_node("AnimationTree") as AnimationTree
	var baba_tree: AnimationTree = baba.get_node("AnimationTree") as AnimationTree
	assert_true(heir_tree.active, "Heir AnimationTree is active")
	assert_true(baba_tree.active, "Baba AnimationTree is active")
	heir.call("set_locomotion", 3.0, false)
	baba.call("play_reaction", &"facepalm", 1.0)
	heir.queue_free()
	baba.queue_free()

	var cd := ComedyDirector.new()
	assert_true(not cd.get_next_tv_line().is_empty(), "ComedyDirector TV line non-empty")
	assert_true(not cd.check_easter_egg_input("404").is_empty(), "ComedyDirector easter egg fires")
	assert_true(cd.check_easter_egg_input("404").is_empty(), "ComedyDirector cooldown prevents repeat")
	assert_true(not DialogueCatalogue.get_win_line(1, "bn").is_empty(), "Bengali win dialogue available")
	assert_true(not DialogueCatalogue.get_failure_line(1, "ERR_SYNTAX", "bn").is_empty(), "Bengali syntax tip available")
	cd.free()
	return true


func test_save_load_round_trip() -> bool:
	var gs_script: Script = load("res://scripts/autoload/game_state.gd") as Script
	var gs: Node = gs_script.new()
	gs.set("current_stage", 4)
	gs.set("score", 750)
	gs.set("language", "bn")
	gs.set("reduce_shake", true)
	var test_path: String = "user://test_save_roundtrip.json"
	var err: Error = gs.call("save_to_disk", test_path)
	assert_eq(err, OK, "atomic save succeeds")
	gs.set("current_stage", 1)
	gs.set("score", 0)
	gs.set("language", "en")
	var loaded: bool = bool(gs.call("load_from_disk", test_path))
	assert_true(loaded, "save file loads back")
	assert_eq(int(gs.get("current_stage")), 4, "restored stage")
	assert_eq(int(gs.get("score")), 750, "restored score")
	assert_eq(str(gs.get("language")), "bn", "restored language")
	assert_true(bool(gs.get("reduce_shake")), "restored reduce_shake")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
	var bak_abs: String = ProjectSettings.globalize_path(test_path + ".bak")
	if FileAccess.file_exists(test_path + ".bak"):
		DirAccess.remove_absolute(bak_abs)
	gs.free()
	return true


func test_living_room_scene_loads() -> bool:
	var packed: PackedScene = load("res://scenes/world/living_room.tscn") as PackedScene
	assert_true(packed != null, "living_room.tscn loads")
	if packed != null:
		var inst: Node = packed.instantiate()
		assert_true(inst != null, "living_room.tscn instantiates")
		inst.free()
	return true


func test_five_stage_progression_and_hints() -> bool:
	var engine := CalculatorEngine.new()
	var cm := ChallengeManager.new()
	root.add_child(engine)
	root.add_child(cm)
	cm.bind_calculator(engine)
	cm.start_stage(1, 0)

	var hint_text: String = cm.request_hint()
	assert_true(not hint_text.is_empty(), "hint returns non-empty clue")
	assert_eq(cm.hints_left, 1, "hint decrements hints_left")

	for stage: int in range(1, 6):
		assert_eq(cm.current_stage, stage, "on stage %d" % stage)
		var sol: String = cm.current_puzzle.expected_physical_input
		for i: int in range(sol.length()):
			engine.press_key(sol.substr(i, 1))
		engine.press_key("=")
		assert_true(cm.is_solved, "stage %d solved via expected physical input" % stage)
		if stage < 5:
			cm.next_stage()

	cm.queue_free()
	engine.queue_free()
	return true


func test_puzzle_fuzz_200() -> bool:
	var parser := ExpressionParser.new()
	for stage: int in range(1, 6):
		for seed_offset: int in range(40):
			var p: PuzzleData = PuzzleGenerator.generate_stage_puzzle(stage, 1000 + stage * 50 + seed_offset)
			assert_true(PuzzleValidator.validate(p), "fuzz stage=%d seed=%d valid" % [stage, seed_offset])
			var translated: String = p.mapping.translate_physical_to_internal(p.expected_physical_input)
			var eval_res: ExpressionParser.ParseResult = parser.evaluate(translated)
			assert_true(eval_res.ok and absf(eval_res.value - p.target_value) < 1e-4, "fuzz stage=%d seed=%d evaluates" % [stage, seed_offset])
	return true


func test_audio_buses_configured() -> bool:
	for bus_name: String in ["Master", "Music", "SFX", "Ambience", "Voice", "UI"]:
		assert_true(AudioServer.get_bus_index(StringName(bus_name)) != -1, "audio bus %s exists" % bus_name)
	return true


func test_dadu_study_scene_loads() -> bool:
	var packed: PackedScene = load("res://scenes/world/dadu_study.tscn") as PackedScene
	assert_true(packed != null, "dadu_study.tscn loads")
	if packed != null:
		var inst: Node = packed.instantiate()
		assert_true(inst != null, "dadu_study.tscn instantiates")
		inst.free()
	return true
