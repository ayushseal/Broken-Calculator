extends SceneTree
## Starts a repeatable manual check without resetting or saving the user's campaign.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_title("Hero Corner Manual Playtest")
	root.get_node("GameState").set("intro_played", true)
	root.get_node("GameState").set("current_stage", 1)
	var world: Node3D = preload("res://scenes/world/living_room.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	(world.get_node("Player") as Node3D).position = Vector3(-0.1, 0, -2.6)
	if OS.get_cmdline_user_args().has("focus"):
		await create_timer(1.0).timeout
		world.call("_enter_calculator_mode")
