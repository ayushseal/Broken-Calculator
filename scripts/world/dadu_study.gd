extends Node3D
## Dadu's Study: workbench, electrical diagrams, cassette recordings, and return door to Living Room.

@onready var player: PlayerController = $Player
@onready var prompt_label: Label = $StudyHUD/RootControl/BottomArea/PromptLabel
@onready var dialogue_label: Label = $StudyHUD/RootControl/BottomArea/DialoguePanel/DialogueLabel

@onready var workbench_interactable: Interactable = $Workbench/WorkbenchInteractable
@onready var cassette_interactable: Interactable = $CassettePlayer/CassetteInteractable
@onready var return_door_interactable: Interactable = $ReturnDoor/ReturnDoorInteractable

const CASSETTE_LINES: Array[String] = [
	"Dadu (Cassette): \"Beta, a broken wire does not destroy truth. It merely translates it.\"",
	"Dadu (Cassette): \"Never trust the paint on a plastic button. Test one key, watch the pattern.\"",
	"Dadu (Cassette): \"If your father taps his foot, multiply faster. Or blame the battery.\"",
]
var _cassette_idx: int = 0


func _ready() -> void:
	player.prompt_changed.connect(_on_prompt_changed)
	workbench_interactable.interacted.connect(_on_workbench_interacted)
	cassette_interactable.interacted.connect(_on_cassette_interacted)
	return_door_interactable.interacted.connect(_on_return_door_interacted)
	var gs: Node = get_node_or_null("/root/GameState")
	if gs != null:
		gs.set("study_visited", true)
	print("SCENE_READY: dadu_study")


func _on_prompt_changed(text: String) -> void:
	prompt_label.text = text


func _on_workbench_interacted(_actor: Node) -> void:
	dialogue_label.text = "Dadu's Diagram: \"Every digit and operator is swapped 1-to-1 per stage. Parentheses and '=' are never wired wrong.\""


func _on_cassette_interacted(_actor: Node) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	var lang: String = str(gs.get("language")) if gs != null else "en"
	dialogue_label.text = ComedyDirector.get_cassette_line(_cassette_idx, lang)
	_cassette_idx = (_cassette_idx + 1) % ComedyDirector.CASSETTE_LINES.size()
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_cassette_click")
		am.call("play_baba_reaction")


func _on_return_door_interacted(_actor: Node) -> void:
	get_tree().change_scene_to_file("res://scenes/world/living_room.tscn")
