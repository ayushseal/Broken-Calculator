# Headless multi-resolution UI layout test for title_screen.tscn and game_hud.tscn
# Run: godot --headless --path . --script res://tests/test_ui_layout.gd
extends SceneTree

const SIZES: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1920, 1080),
	Vector2i(1536, 648),
	Vector2i(1152, 864),
]


func _initialize() -> void:
	var failed: int = 0
	var passed: int = 0

	# 1. Test TitleScreen at all sizes
	var title_packed: PackedScene = load("res://scenes/ui/title_screen.tscn") as PackedScene
	if title_packed == null:
		push_error("FAIL: could not load title_screen.tscn")
		quit(1)
		return

	for sz: Vector2i in SIZES:
		var vp := SubViewport.new()
		vp.size = sz
		root.add_child(vp)
		var ts: Control = title_packed.instantiate() as Control
		vp.add_child(ts)
		await process_frame
		await process_frame
		var screen := Rect2(Vector2.ZERO, Vector2(sz))
		for node: Node in ts.find_children("*", "Control", true, false):
			var c := node as Control
			if c.is_visible_in_tree():
				if screen.encloses(c.get_global_rect()):
					passed += 1
				else:
					failed += 1
					push_error("TITLE OFF-SCREEN at %s: %s rect=%s" % [sz, ts.get_path_to(c), c.get_global_rect()])
		if vp.gui_get_focus_owner() != null:
			passed += 1
		else:
			failed += 1
			push_error("NO FOCUS OWNER on TitleScreen at %s" % sz)
		vp.free()

	# 2. Test GameHUD at all sizes
	var packed: PackedScene = load("res://scenes/ui/game_hud.tscn") as PackedScene
	if packed == null:
		push_error("FAIL: could not load game_hud.tscn")
		quit(1)
		return

	for sz: Vector2i in SIZES:
		var vp := SubViewport.new()
		vp.size = sz
		root.add_child(vp)
		var hud: CanvasLayer = packed.instantiate() as CanvasLayer
		vp.add_child(hud)
		await process_frame
		hud.call("set_calculator_mode", true)
		hud.call("set_pause_visible", true)
		await process_frame
		await process_frame

		var screen := Rect2(Vector2.ZERO, Vector2(sz))
		var root_ctrl: Control = hud.get_node("RootControl") as Control
		for node: Node in root_ctrl.find_children("*", "Control", true, false):
			var c := node as Control
			if c.is_visible_in_tree():
				if screen.encloses(c.get_global_rect()):
					passed += 1
				else:
					failed += 1
					push_error("HUD OFF-SCREEN at %s: %s rect=%s" % [sz, root_ctrl.get_path_to(c), c.get_global_rect()])

		if vp.gui_get_focus_owner() != null:
			passed += 1
		else:
			failed += 1
			push_error("NO FOCUS OWNER in PausePanel at %s" % sz)

		vp.free()

	print("UI Layout Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
