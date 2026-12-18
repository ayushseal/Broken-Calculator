extends Node3D
@export var hero_corner_enabled: bool = true
## Main Living Room controller: exploration, calculator focus, 5-stage progression, Final Exam lighting, and Study door.

@onready var player: PlayerController = $Player
@onready var calc_focus_camera: Camera3D = $CalcFocusCamera
@onready var ceiling_fan: Node3D = $Environment/CeilingFan
@onready var clock_hand: Node3D = $Environment/WallClock/ClockHand
@onready var sun_light: DirectionalLight3D = $SunLight
@onready var fill_light: OmniLight3D = $WarmFillLight
@onready var exam_spotlight: SpotLight3D = $ExamSpotlight
@onready var baba_visual: Node3D = $BabaNPC/Visual
@onready var calculator_3d: Calculator3D = $DaduDesk/Calculator3D
@onready var calculator_engine: CalculatorEngine = $CalculatorEngine
@onready var challenge_manager: ChallengeManager = $ChallengeManager
@onready var hud: GameHUD = $GameHUD

@onready var desk_interactable: Interactable = $DaduDesk/DeskInteractable
@onready var note_interactable: Interactable = $DaduDesk/NoteInteractable
@onready var baba_interactable: Interactable = $BabaNPC/BabaInteractable
@onready var casio_interactable: Interactable = $CasioBox/CasioInteractable
@onready var study_door_interactable: Interactable = $StudyDoor/StudyDoorInteractable
@onready var photo_interactable: Interactable = $DaduPhoto/PhotoInteractable
@onready var bookshelf_interactable: Interactable = $Environment/Bookshelf/BookshelfInteractable
@onready var tv_interactable: Interactable = $Environment/VintageTV/TVInteractable
@onready var calendar_interactable: Interactable = $WallCalendar/CalendarInteractable
@onready var chart_interactable: Interactable = $FamilyChart/ChartInteractable

var _in_calculator_mode: bool = false
var _baba_base_rot_y: float = 0.0
var _comedy_director: ComedyDirector = null
var _opening_cinematic: OpeningCinematic = null
var _clock_tick_accum: float = 0.0
var _calc_rest_transform: Transform3D
var _cam_tween: Tween = null


func _ready() -> void:
	if hero_corner_enabled and not OS.get_cmdline_user_args().has("legacy_visuals"):
		var corner: Node3D = preload("res://scripts/world/hero_corner.gd").new()
		corner.name = "HeroCorner"
		add_child(corner)
	_calc_rest_transform = calc_focus_camera.global_transform
	_baba_base_rot_y = baba_visual.rotation.y
	calculator_3d.bind_engine(calculator_engine)
	challenge_manager.bind_calculator(calculator_engine)

	player.prompt_changed.connect(_on_player_prompt_changed)
	desk_interactable.interacted.connect(_on_desk_interacted)
	note_interactable.interacted.connect(_on_note_interacted)
	baba_interactable.interacted.connect(_on_baba_interacted)
	casio_interactable.interacted.connect(_on_casio_interacted)
	study_door_interactable.interacted.connect(_on_study_door_interacted)
	photo_interactable.interacted.connect(_on_photo_interacted)
	bookshelf_interactable.interacted.connect(_on_bookshelf_interacted)
	tv_interactable.interacted.connect(_on_tv_interacted)
	calendar_interactable.interacted.connect(_on_calendar_interacted)
	chart_interactable.interacted.connect(_on_chart_interacted)

	_comedy_director = ComedyDirector.new()
	_comedy_director.name = "ComedyDirector"
	add_child(_comedy_director)
	_comedy_director.comedy_line_triggered.connect(_on_comedy_line_triggered)
	calculator_engine.key_pressed_visual.connect(_on_any_calc_key)

	challenge_manager.challenge_started.connect(_on_challenge_started)
	challenge_manager.challenge_solved.connect(_on_challenge_solved)
	challenge_manager.challenge_failed_attempt.connect(_on_challenge_failed)
	challenge_manager.challenge_out_of_attempts.connect(_on_challenge_out_of_attempts)
	challenge_manager.stage_timed_out.connect(_on_stage_timed_out)
	challenge_manager.time_updated.connect(_on_time_updated)
	challenge_manager.hint_revealed.connect(_on_hint_revealed)
	challenge_manager.campaign_completed.connect(_on_campaign_completed)
	challenge_manager.baba_spoke.connect(_on_baba_spoke)
	challenge_manager.deduction_feedback.connect(_on_deduction_feedback)

	hud.restart_requested.connect(_on_restart_requested)
	hud.exit_calculator_requested.connect(_exit_calculator_mode)
	hud.hint_requested.connect(_on_hint_requested)
	hud.next_stage_requested.connect(_on_next_stage_requested)
	hud.play_again_requested.connect(_on_play_again_requested)
	hud.pause_resume_requested.connect(_toggle_pause)
	hud.title_requested.connect(_on_title_requested)
	hud.quit_requested.connect(_on_quit_requested)

	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		challenge_manager.score = int(gs.get("score"))
		challenge_manager.streak = int(gs.get("streak"))
		var stage_to_load: int = int(gs.get("current_stage"))
		if str(gs.get("return_spawn_tag")) == "from_study":
			player.global_position = Vector3(-4.2, 0.0, -3.2)
			gs.set("return_spawn_tag", "default")
		var seed_val: int = 0 if stage_to_load <= 1 else (stage_to_load - 1) * 73 + 19
		challenge_manager.start_stage(stage_to_load, seed_val)
		if stage_to_load == 1 and not bool(gs.get("intro_played")) and not DisplayServer.get_name().contains("headless"):
			gs.set("intro_played", true)
			_comedy_director.set_enabled(false)
			_opening_cinematic = OpeningCinematic.new()
			_opening_cinematic.name = "OpeningCinematic"
			add_child(_opening_cinematic)
			_opening_cinematic.cinematic_finished.connect(_on_intro_finished)
			_opening_cinematic.start(self, hud, player, baba_visual, calculator_3d, $CasioBox)
	else:
		challenge_manager.start_vertical_slice()

	print("SCENE_READY: living_room")


func _process(delta: float) -> void:
	if ceiling_fan != null:
		ceiling_fan.rotate_y(1.8 * delta)
	if clock_hand != null:
		clock_hand.rotate_y(-0.4 * delta)
	_clock_tick_accum += delta
	var tick_interval: float = 0.5 if (challenge_manager.is_timer_active and challenge_manager.time_remaining <= 15.0 and challenge_manager.time_remaining > 0.0) else 1.0
	if _clock_tick_accum >= tick_interval:
		_clock_tick_accum -= tick_interval
		var am: Node = get_node_or_null("/root/AudioManager")
		if am != null and not DisplayServer.get_name().contains("headless"):
			am.call("play_clock_tick")


func _unhandled_input(event: InputEvent) -> void:
	if not _in_calculator_mode:
		if event.is_action_pressed("cancel"):
			_toggle_pause()
			get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("cancel"):
		_exit_calculator_mode()
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			_raycast_calculator_key(mb.position)
			get_viewport().set_input_as_handled()
			return

	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			var mapped_key: String = _map_keyboard_event(ke)
			if not mapped_key.is_empty():
				calculator_engine.press_key(mapped_key)
				get_viewport().set_input_as_handled()


func _raycast_calculator_key(screen_pos: Vector2) -> void:
	var from: Vector3 = calc_focus_camera.project_ray_origin(screen_pos)
	var dir: Vector3 = calc_focus_camera.project_ray_normal(screen_pos)
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * 5.0)
	query.collision_mask = 8
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider", null)
		if collider != null and collider.has_meta("key_id"):
			var key_id: String = str(collider.get_meta("key_id"))
			calculator_engine.press_key(key_id)


func _map_keyboard_event(ke: InputEventKey) -> String:
	if ke.shift_pressed and ke.keycode == KEY_9:
		return "("
	if ke.shift_pressed and ke.keycode == KEY_0:
		return ")"
	match ke.keycode:
		KEY_0, KEY_KP_0: return "0"
		KEY_1, KEY_KP_1: return "1"
		KEY_2, KEY_KP_2: return "2"
		KEY_3, KEY_KP_3: return "3"
		KEY_4, KEY_KP_4: return "4"
		KEY_5, KEY_KP_5: return "5"
		KEY_6, KEY_KP_6: return "6"
		KEY_7, KEY_KP_7: return "7"
		KEY_8, KEY_KP_8: return "8"
		KEY_9, KEY_KP_9: return "9"
		KEY_PARENLEFT: return "("
		KEY_PARENRIGHT: return ")"
		KEY_KP_ADD, KEY_PLUS: return "+"
		KEY_KP_SUBTRACT, KEY_MINUS: return "-"
		KEY_KP_MULTIPLY, KEY_ASTERISK: return "*"
		KEY_KP_DIVIDE, KEY_SLASH: return "/"
		KEY_ENTER, KEY_KP_ENTER, KEY_EQUAL: return "="
		KEY_BACKSPACE: return "BACK"
		KEY_C, KEY_DELETE: return "C"
		_: return ""


func _enter_calculator_mode() -> void:
	_in_calculator_mode = true
	player.set_exploration_active(false)
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	if is_inside_tree() and player.camera != null:
		calc_focus_camera.global_transform = player.camera.global_transform
		calc_focus_camera.make_current()
		_cam_tween = create_tween()
		_cam_tween.tween_property(calc_focus_camera, "global_transform", _calc_rest_transform, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		calc_focus_camera.global_transform = _calc_rest_transform
		calc_focus_camera.make_current()
	hud.set_calculator_mode(true)
	if challenge_manager.current_puzzle != null:
		hud.show_clues(challenge_manager.current_puzzle.clues)


func _exit_calculator_mode() -> void:
	_in_calculator_mode = false
	hud.set_calculator_mode(false)
	hud.set_prompt("")
	hud.hide_clues()
	if _cam_tween != null and _cam_tween.is_valid():
		_cam_tween.kill()
	if is_inside_tree() and player.camera != null:
		_cam_tween = create_tween()
		_cam_tween.tween_property(calc_focus_camera, "global_transform", player.camera.global_transform, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_cam_tween.finished.connect(func() -> void:
			if not _in_calculator_mode:
				player.set_exploration_active(true)
		, CONNECT_ONE_SHOT)
	else:
		player.set_exploration_active(true)


func _apply_stage_atmosphere(stage: int) -> void:
	var is_final: bool = stage >= ChallengeManager.MAX_STAGES
	exam_spotlight.visible = is_final
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("set_music_mood", &"exam" if is_final else &"calm")
	if is_final:
		sun_light.light_energy = 0.35
		sun_light.light_color = Color(0.55, 0.62, 0.85, 1.0)
		fill_light.light_energy = 0.25
	else:
		sun_light.light_energy = 1.4
		sun_light.light_color = Color(1.0, 0.847, 0.608, 1.0)
		fill_light.light_energy = 0.9


func _on_player_prompt_changed(text: String) -> void:
	if not _in_calculator_mode:
		hud.set_prompt(text)


func _on_desk_interacted(_actor: Node) -> void:
	_enter_calculator_mode()


func _on_note_interacted(_actor: Node) -> void:
	if challenge_manager.current_puzzle != null:
		hud.show_clues(challenge_manager.current_puzzle.clues)
		hud.set_dialogue("Heir: \"Dadu's handwriting... let's read these wiring notes carefully.\"")


func _on_baba_interacted(_actor: Node) -> void:
	if challenge_manager.current_puzzle != null:
		hud.set_dialogue(challenge_manager.current_puzzle.prompt_text)


func _on_casio_interacted(_actor: Node) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	var done: bool = gs != null and bool(gs.get("campaign_completed"))
	if done:
		hud.set_dialogue("Baba: \"Go on, take the Casio fx-991CW. You survived Dadu's test.\"")
	else:
		hud.set_dialogue("Baba: \"Don't even look at the Casio box until you pass all 5 stages.\"")


func _on_study_door_interacted(_actor: Node) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.set("return_spawn_tag", "from_study")
	get_tree().change_scene_to_file("res://scenes/world/dadu_study.tscn")


func _on_photo_interacted(_actor: Node) -> void:
	hud.set_dialogue("Heir: \"Dadu's portrait. He looks like he's laughing at my math already.\"")


func _on_bookshelf_interacted(_actor: Node) -> void:
	hud.set_dialogue("Heir: \"RD Sharma, Irodov, and three repair manuals for a 1984 calculator.\"")


func _on_tv_interacted(_actor: Node) -> void:
	_comedy_director.reset_idle_timer()
	hud.set_dialogue(_comedy_director.get_next_tv_line())


func _on_calendar_interacted(_actor: Node) -> void:
	_comedy_director.reset_idle_timer()
	hud.set_dialogue("Heir: \"December 17th is circled in red: 'CALCULATOR INHERITANCE EXAM'.\"")


func _on_chart_interacted(_actor: Node) -> void:
	_comedy_director.reset_idle_timer()
	hud.set_dialogue("Heir: \"Sharma Ji's son got 99.8%. Meanwhile I am negotiating with a broken keypad.\"")


func _on_comedy_line_triggered(line: String, baba_anim: StringName) -> void:
	if _in_calculator_mode or get_tree().paused:
		hud.set_dialogue(line)
	else:
		hud.set_dialogue(line)
	if baba_visual.has_method("play_reaction"):
		baba_visual.call("play_reaction", baba_anim, 1.5)


func _on_any_calc_key(_key_id: String) -> void:
	_comedy_director.reset_idle_timer()
	var egg: String = _comedy_director.check_easter_egg_input(calculator_engine.get_raw_buffer())
	if not egg.is_empty():
		hud.set_dialogue(egg)


func _on_intro_finished() -> void:
	_comedy_director.set_enabled(true)
	_comedy_director.reset_idle_timer()
	if challenge_manager.current_puzzle != null:
		hud.set_dialogue(challenge_manager.current_puzzle.prompt_text)


func _on_challenge_started(puzzle: PuzzleData) -> void:
	hud.set_next_stage_available(false)
	hud.hide_ending()
	hud.set_last_try("", "")
	_apply_stage_atmosphere(puzzle.stage)
	_refresh_hud_stats(puzzle)
	if _in_calculator_mode:
		hud.set_calculator_mode(true)
		hud.show_clues(puzzle.clues)


func _on_challenge_solved(puzzle: PuzzleData, _score: int, _streak: int) -> void:
	_refresh_hud_stats(puzzle)
	_animate_baba_reaction(true)
	if puzzle.stage < ChallengeManager.MAX_STAGES:
		hud.set_next_stage_available(true)


func _on_challenge_failed(_attempts_left: int, _line: String) -> void:
	_refresh_hud_stats(challenge_manager.current_puzzle)
	_animate_baba_reaction(false)


func _on_challenge_out_of_attempts(_line: String) -> void:
	_refresh_hud_stats(challenge_manager.current_puzzle)
	_animate_baba_reaction(false)


func _on_stage_timed_out(_line: String) -> void:
	_refresh_hud_stats(challenge_manager.current_puzzle)
	_animate_baba_reaction(false)


func _on_time_updated(seconds_left: float) -> void:
	hud.set_timer(seconds_left)


func _on_hint_requested() -> void:
	challenge_manager.request_hint()


func _on_hint_revealed(hint_text: String, _hints_left: int) -> void:
	_refresh_hud_stats(challenge_manager.current_puzzle)
	if not hint_text.is_empty():
		hud.show_clues([hint_text])


func _on_next_stage_requested() -> void:
	challenge_manager.next_stage()


func _on_campaign_completed(final_score: int) -> void:
	hud.set_next_stage_available(false)
	if baba_visual.has_method("play_reaction"):
		baba_visual.call("play_reaction", &"handover", 3.0)
	if calculator_3d.lcd_display != null:
		calculator_3d.lcd_display.set_display("BILL?", "BATTERY LOW")
	hud.show_ending(final_score)


func _on_play_again_requested() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.call("reset_campaign")
	challenge_manager.score = 0
	challenge_manager.streak = 0
	hud.hide_ending()
	challenge_manager.start_vertical_slice()


func _on_baba_spoke(line: String, _mood: String) -> void:
	hud.set_dialogue(line)
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_baba_reaction")


func _on_deduction_feedback(physical_expr: String, summary: String) -> void:
	hud.set_last_try(physical_expr, summary)


func _on_restart_requested() -> void:
	challenge_manager.restart_current_puzzle()


func _toggle_pause() -> void:
	var next_paused: bool = not get_tree().paused
	get_tree().paused = next_paused
	hud.set_pause_visible(next_paused)
	if next_paused and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_title_requested() -> void:
	get_tree().paused = false
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.call("save_to_disk")
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("set_music_mood", &"calm")
	get_tree().change_scene_to_file("res://scenes/ui/title_screen.tscn")


func _on_quit_requested() -> void:
	get_tree().paused = false
	get_tree().quit()


func _refresh_hud_stats(puzzle: PuzzleData) -> void:
	if puzzle == null:
		return
	var target_str: String = str(int(roundf(puzzle.target_value))) if absf(puzzle.target_value - roundf(puzzle.target_value)) < 1e-5 else "%.2f" % puzzle.target_value
	hud.set_challenge_info(puzzle.title, target_str, challenge_manager.get_attempts_left(), challenge_manager.score, challenge_manager.hints_left)


func _animate_baba_reaction(happy: bool) -> void:
	if baba_visual == null:
		return
	if baba_visual.has_method("play_reaction"):
		if happy:
			baba_visual.call("play_reaction", &"approve", 1.2)
		elif challenge_manager.consecutive_failures >= 2:
			baba_visual.call("play_reaction", &"facepalm", 1.4)
		else:
			baba_visual.call("play_reaction", &"head_shake", 1.2)
	if player != null and player.visual_mesh != null and player.visual_mesh.has_method("play_reaction"):
		if happy:
			player.visual_mesh.call("play_reaction", &"celebrate", 1.2)
		elif challenge_manager.consecutive_failures >= 2:
			player.visual_mesh.call("play_reaction", &"frustrated", 1.1)
		else:
			player.visual_mesh.call("play_reaction", &"confused", 1.1)
