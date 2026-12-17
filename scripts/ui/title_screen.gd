extends Control
## Main Title Screen for The Broken Calculator: Dadu's Last Test.

@onready var continue_button: Button = %ContinueButton
@onready var new_game_button: Button = %NewGameButton
@onready var language_button: Button = %LanguageButton
@onready var quit_button: Button = %QuitButton
@onready var best_score_label: Label = %BestScoreLabel


func _ready() -> void:
	_apply_font()
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		var resumable: bool = bool(gs.call("has_resumable_progress"))
		continue_button.visible = resumable
		if resumable:
			continue_button.text = "Continue (Stage %d)" % int(gs.get("current_stage"))
		var best: int = int(gs.get("best_score"))
		best_score_label.text = "Best Score: %d" % best if best > 0 else "Offline Edition | Ready to Play"
		_update_lang_label(str(gs.get("language")))
	else:
		continue_button.visible = false
		best_score_label.text = "Offline Edition | Ready to Play"

	continue_button.pressed.connect(_on_continue)
	new_game_button.pressed.connect(_on_new_game)
	language_button.pressed.connect(_on_toggle_language)
	quit_button.pressed.connect(_on_quit)

	if continue_button.visible:
		continue_button.grab_focus()
	else:
		new_game_button.grab_focus()


func _on_continue() -> void:
	get_tree().change_scene_to_file("res://scenes/world/living_room.tscn")


func _on_new_game() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.call("reset_campaign")
	get_tree().change_scene_to_file("res://scenes/world/living_room.tscn")


func _on_toggle_language() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	var next_lang: String = "bn" if str(gs.get("language")) == "en" else "en"
	gs.set("language", next_lang)
	gs.call("save_to_disk")
	_update_lang_label(next_lang)


func _update_lang_label(lang: String) -> void:
	language_button.text = "Language: বাংলা (Bengali)" if lang == "bn" else "Language: English"


func _on_quit() -> void:
	get_tree().quit()


func _apply_font() -> void:
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Segoe UI", "Nirmala UI", "Noto Sans Bengali", "Sans-Serif"])
	var t := Theme.new()
	t.default_font = sf
	theme = t
