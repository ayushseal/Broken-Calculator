extends Node
## Persistent campaign state with crash-safe atomic JSON save/load (user://savegame.json).

const SAVE_VERSION: int = 1
const SAVE_PATH: String = "user://savegame.json"

var current_stage: int = 1
var score: int = 0
var best_score: int = 0
var streak: int = 0
var campaign_completed: bool = false
var study_visited: bool = false
var return_spawn_tag: String = "default"
var reduce_shake: bool = false
var intro_played: bool = false
var language: String = "en"


func _ready() -> void:
	load_from_disk()


func reset_campaign() -> void:
	current_stage = 1
	score = 0
	streak = 0
	campaign_completed = false
	return_spawn_tag = "default"
	intro_played = false
	save_to_disk()


func has_resumable_progress() -> bool:
	return current_stage > 1 or score > 0 or campaign_completed


func capture_state() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"current_stage": current_stage,
		"score": score,
		"best_score": maxi(best_score, score),
		"streak": streak,
		"campaign_completed": campaign_completed,
		"study_visited": study_visited,
		"reduce_shake": reduce_shake,
		"intro_played": intro_played,
		"language": language,
	}


func apply_state(data: Dictionary) -> bool:
	if not data.has("version"):
		return false
	var ver: int = int(data["version"])
	if ver > SAVE_VERSION:
		return false
	current_stage = clampi(int(data.get("current_stage", 1)), 1, 5)
	score = maxi(0, int(data.get("score", 0)))
	best_score = maxi(0, int(data.get("best_score", score)))
	streak = maxi(0, int(data.get("streak", 0)))
	campaign_completed = bool(data.get("campaign_completed", false))
	study_visited = bool(data.get("study_visited", false))
	reduce_shake = bool(data.get("reduce_shake", false))
	intro_played = bool(data.get("intro_played", false))
	var loaded_lang: String = str(data.get("language", "en"))
	language = loaded_lang if loaded_lang in ["en", "bn"] else "en"
	return true


func save_to_disk(path: String = SAVE_PATH) -> Error:
	best_score = maxi(best_score, score)
	var data: Dictionary = capture_state()
	var tmp: String = path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	if not f.store_string(JSON.stringify(data, "\t")):
		return ERR_FILE_CANT_WRITE
	f.close()
	var abs_path: String = ProjectSettings.globalize_path(path)
	var abs_tmp: String = ProjectSettings.globalize_path(tmp)
	var abs_bak: String = abs_path + ".bak"
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(abs_path, abs_bak)
	return DirAccess.rename_absolute(abs_tmp, abs_path)


func load_from_disk(path: String = SAVE_PATH) -> bool:
	for candidate: String in [path, path + ".bak"]:
		if FileAccess.file_exists(candidate):
			var raw: String = FileAccess.get_file_as_string(candidate)
			var parsed: Variant = JSON.parse_string(raw)
			if parsed is Dictionary and apply_state(parsed as Dictionary):
				return true
	return false
