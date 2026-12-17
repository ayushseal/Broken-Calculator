class_name GameHUD
extends CanvasLayer
## HUD for exploration prompts, Baba's dialogue, Dadu's clue notes, timer, hints, and ending summary.

signal restart_requested()
signal exit_calculator_requested()
signal hint_requested()
signal next_stage_requested()
signal play_again_requested()
signal pause_resume_requested()
signal title_requested()
signal quit_requested()

@onready var prompt_label: Label = %PromptLabel
@onready var stage_label: Label = %StageLabel
@onready var target_label: Label = %TargetLabel
@onready var attempts_label: Label = %AttemptsLabel
@onready var score_label: Label = %ScoreLabel
@onready var timer_label: Label = %TimerLabel
@onready var dialogue_label: Label = %DialogueLabel
@onready var clue_panel: PanelContainer = %CluePanel
@onready var clue_label: Label = %ClueLabel
@onready var last_try_label: Label = %LastTryLabel
@onready var calc_controls_bar: HBoxContainer = %CalcControlsBar
@onready var hint_button: Button = %HintButton
@onready var next_stage_button: Button = %NextStageButton
@onready var restart_button: Button = %RestartButton
@onready var leave_button: Button = %LeaveButton
@onready var ending_panel: PanelContainer = %EndingPanel
@onready var ending_label: Label = %EndingLabel
@onready var play_again_button: Button = %PlayAgainButton
@onready var pause_panel: PanelContainer = %PausePanel
@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SFXSlider
@onready var voice_slider: HSlider = %VoiceSlider
@onready var reduce_shake_check: CheckButton = %ReduceShakeCheck
@onready var language_button: Button = %LanguageButton
@onready var resume_button: Button = %ResumeButton
@onready var pause_restart_button: Button = %PauseRestartButton
@onready var title_button: Button = %TitleButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	_apply_bilingual_font()
	clue_panel.visible = false
	calc_controls_bar.visible = false
	next_stage_button.visible = false
	ending_panel.visible = false
	pause_panel.visible = false
	prompt_label.text = ""
	last_try_label.text = ""
	restart_button.pressed.connect(func() -> void: restart_requested.emit())
	leave_button.pressed.connect(func() -> void: exit_calculator_requested.emit())
	hint_button.pressed.connect(func() -> void: hint_requested.emit())
	next_stage_button.pressed.connect(func() -> void: next_stage_requested.emit())
	play_again_button.pressed.connect(func() -> void: play_again_requested.emit())
	resume_button.pressed.connect(func() -> void: pause_resume_requested.emit())
	pause_restart_button.pressed.connect(func() -> void:
		pause_resume_requested.emit()
		play_again_requested.emit()
	)
	title_button.pressed.connect(func() -> void: title_requested.emit())
	quit_button.pressed.connect(func() -> void: quit_requested.emit())
	master_slider.value_changed.connect(_on_bus_slider.bind(&"Master"))
	music_slider.value_changed.connect(_on_bus_slider.bind(&"Music"))
	sfx_slider.value_changed.connect(_on_bus_slider.bind(&"SFX"))
	voice_slider.value_changed.connect(_on_bus_slider.bind(&"Voice"))
	reduce_shake_check.toggled.connect(_on_reduce_shake_toggled)
	language_button.pressed.connect(_on_language_toggled)


func set_prompt(text: String) -> void:
	prompt_label.text = text


func set_calculator_mode(active: bool) -> void:
	calc_controls_bar.visible = active
	if active:
		prompt_label.text = "Click 3D keys or type on keyboard | Test 1 key (e.g. '7=') | [Esc] Leave Desk"


func set_challenge_info(title: String, target_str: String, attempts_left: int, score: int, hints_left: int = 0) -> void:
	stage_label.text = title
	target_label.text = "Target: %s" % target_str
	attempts_label.text = "Attempts: %d" % attempts_left
	score_label.text = "Score: %d" % score
	hint_button.text = "Hint (%d)" % hints_left
	hint_button.disabled = hints_left <= 0


func set_timer(seconds_left: float) -> void:
	if seconds_left <= 0.0:
		timer_label.text = "Timer: --"
		timer_label.remove_theme_color_override("font_color")
	else:
		var secs: int = int(ceilf(seconds_left))
		timer_label.text = "Timer: %ds" % secs
		if secs <= 15:
			timer_label.add_theme_color_override("font_color", Color(1.0, 0.42, 0.35, 1.0))
		else:
			timer_label.remove_theme_color_override("font_color")


func set_next_stage_available(available: bool) -> void:
	next_stage_button.visible = available
	if available and calc_controls_bar.visible:
		prompt_label.text = "Solved! Click [Next Stage ->] to continue | [Esc] Leave Desk"


func set_dialogue(text: String) -> void:
	dialogue_label.text = text


func show_clues(clues: Array[String]) -> void:
	clue_label.text = "\n".join(clues)
	clue_panel.visible = true


func set_last_try(physical_expr: String, summary: String) -> void:
	if physical_expr.is_empty() and summary.is_empty():
		last_try_label.text = ""
	else:
		last_try_label.text = "Last Try [%s]: %s" % [physical_expr.replace("*", "×").replace("/", "÷"), summary]


func hide_clues() -> void:
	clue_panel.visible = false


func show_ending(final_score: int) -> void:
	ending_label.text = "INHERITANCE EARNED!\n\nYou survived all 5 stages of Dadu's Last Test.\nBaba hands over the brand-new Casio fx-991CW...\nthen slides an electricity bill across the desk:\n\"Excellent. Now calculate this.\" (Bill: Rs. 4,280.50)\n\nFinal Score: %d" % final_score
	ending_panel.visible = true


func hide_ending() -> void:
	ending_panel.visible = false


func set_pause_visible(show_pause: bool) -> void:
	pause_panel.visible = show_pause
	if show_pause:
		resume_button.grab_focus()


func _on_bus_slider(val: float, bus_name: StringName) -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("set_bus_volume", bus_name, val)


func _on_reduce_shake_toggled(toggled_on: bool) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.set("reduce_shake", toggled_on)


func _on_language_toggled() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	var cur: String = str(gs.get("language"))
	var next_lang: String = "bn" if cur == "en" else "en"
	gs.set("language", next_lang)
	language_button.text = "Dialogue Language: বাংলা (Bengali)" if next_lang == "bn" else "Dialogue Language: English"


func _apply_bilingual_font() -> void:
	var root_ctrl: Control = get_node_or_null("RootControl") as Control
	if root_ctrl == null:
		return
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Segoe UI", "Nirmala UI", "Noto Sans Bengali", "Sans-Serif"])
	var theme := Theme.new()
	theme.default_font = sf
	root_ctrl.theme = theme
