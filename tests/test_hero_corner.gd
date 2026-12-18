extends SceneTree
## Actual room/controller integration and imported mesh audit.
var checks: int = 0
var failures: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	root.get_node("GameState").set("intro_played", true)
	root.get_node("GameState").set("current_stage", 1)
	for legacy: bool in [false, true]:
		var room: Node3D = preload("res://scenes/world/living_room.tscn").instantiate()
		room.set("hero_corner_enabled", not legacy)
		root.add_child(room)
		current_scene = room
		var player := room.get_node("Player") as PlayerController
		var visual: Node3D = player.get_node("VisualMesh")
		await create_timer(0.2).timeout
		check((visual.get("fallback") != null) == legacy, "Fallback selection")
		check(player.is_on_floor(), "Capsule rests on original floor")
		player.position = Vector3(0, 0, 1)
		var start: Vector3 = player.position
		Input.action_press("move_forward")
		await create_timer(0.35).timeout
		check(player.position.z < start.z - 0.2, "Controller advances toward desk")
		if not legacy:
			check(visual.get("current_motion") == &"walk", "Controller drives imported walk")
		Input.action_press("sprint")
		await create_timer(0.15).timeout
		if not legacy:
			check(visual.get("current_motion") == &"run", "Controller drives imported run")
		Input.action_release("sprint")
		Input.action_release("move_forward")
		await create_timer(0.3).timeout
		if not legacy:
			check(visual.get("current_motion") == &"idle", "Stationary neutral pose")
		var button := InputEventMouseButton.new()
		button.button_index = MOUSE_BUTTON_RIGHT
		button.pressed = true
		player._unhandled_input(button)
		var motion := InputEventMouseMotion.new()
		motion.relative = Vector2(100, 20)
		player._unhandled_input(motion)
		check(absf(player.camera_pivot.rotation.y) > 0.1, "RMB orbit changes camera")
		button.pressed = false
		player._unhandled_input(button)
		player.position = Vector3(-0.1, 0, (room.get_node("DaduDesk") as Node3D).position.z + 1.4)
		await create_timer(0.3).timeout
		var key := InputEventKey.new()
		key.keycode = KEY_E
		key.physical_keycode = KEY_E
		key.pressed = true
		Input.parse_input_event(key)
		await create_timer(0.5).timeout
		check(bool(room.get("_in_calculator_mode")), "E reaches calculator at moved desk")
		check((room.get_node("CalcFocusCamera") as Camera3D).current, "Calculator camera active")
		var engine := room.get_node("CalculatorEngine") as CalculatorEngine
		for digit: String in ["7", "/", "1", "="]:
			engine.press_key(digit)
		var hud := room.get_node("GameHUD") as GameHUD
		check("Solved" in hud.prompt_label.text, "Puzzle solution is accepted")
		hud.restart_requested.emit()
		check(not "Solved" in hud.prompt_label.text, "Restart clears solved instruction")
		room.call("_exit_calculator_mode")
		await create_timer(0.4).timeout
		check(player.camera.current, "Leave restores third-person camera")
		room.call("_toggle_pause")
		check(paused, "Pause freezes scene tree")
		hud.pause_resume_requested.emit()
		check(not paused, "Resume unpauses scene tree")
		if not legacy:
			var model: Node3D = visual.get("candidate")
			for node in model.find_children("*", "MeshInstance3D", true, false):
				var mesh := (node as MeshInstance3D).mesh
				for surface in range(mesh.get_surface_count()):
					var data: Dictionary = RenderingServer.mesh_get_surface(mesh.get_rid(), surface)
					var counts: Array[int] = []
					for lod: Dictionary in data.get("lods", []):
						var bytes: PackedByteArray = lod["index_data"]
						var index_width: int = 4 if int(data.get("vertex_count", 0)) > 65536 else 2
						counts.append(bytes.size() / index_width / 3)
					print("CHARACTER_MESH_AUDIT ", JSON.stringify({"base_triangles": int(data.get("index_count", 0)) / 3, "vertices": data.get("vertex_count"), "lod_triangles": counts}))
		room.free()
		await process_frame
	print("Hero corner integration: ", checks - failures, " passed, ", failures, " failed")
	quit(1 if failures > 0 else 0)
