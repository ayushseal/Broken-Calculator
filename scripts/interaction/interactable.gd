class_name Interactable
extends Area3D
## Reusable interaction trigger for household objects, Dadu's desk, and NPCs.

signal interacted(actor: Node)

@export var interaction_id: String = ""
@export var prompt_text: String = "Inspect"


func trigger(actor: Node) -> void:
	interacted.emit(actor)
