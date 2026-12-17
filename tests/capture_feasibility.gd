extends SceneTree
## Reproducible GPU captures and wall-clock frame timing; never run headless.
var samples: Array[float] = []

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Capture requires a real rendering device")
		quit(1)
		return
	root.size = Vector2i(1280, 720)
	root.get_node("GameState").set("intro_played", true)
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var variant: String = args[0] if not args.is_empty() else "baseline"
	var scene_path: String = "res://scenes/world/living_room.tscn"
	if variant != "baseline":
		scene_path = "res://scenes/feasibility/realism_lab.tscn"
	var world: Node3D = (load(scene_path) as PackedScene).instantiate() as Node3D
	root.add_child(world)
	current_scene = world
	if variant != "baseline" and not world.has_node("CharacterCandidate"):
		push_error("Feasibility scene did not initialize; refusing invalid captures")
		quit(1)
		return
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.fov = 60.0
	cam.position = Vector3(4.5, 2.7, 4.1)
	cam.look_at(Vector3(0.0, 1.1, -1.3))
	cam.make_current()
	if world.has_node("GameHUD"):
		world.get_node("GameHUD").set("visible", false)
	for frame in range(120):
		await process_frame
	await capture(variant + "_room")
	var previous: int = Time.get_ticks_usec()
	for frame in range(300):
		await process_frame
		var now: int = Time.get_ticks_usec()
		samples.append(float(now - previous) / 1000.0)
		previous = now
	samples.sort()
	var total: float = 0.0
	for ms in samples:
		total += ms
	var report: Dictionary = {
		"variant": variant, "resolution": "1280x720", "warmup_frames": 120,
		"samples": samples.size(), "mean_ms": total / samples.size(),
		"median_ms": samples[150], "p95_ms": samples[285],
		"mean_fps": 1000.0 / (total / samples.size()),
		"gpu": RenderingServer.get_video_adapter_name(),
		"renderer": RenderingServer.get_current_rendering_method(),
		"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"note": "Wall-clock presentation intervals, stationary camera, vsync default; not GPU-only time."
	}
	var out := FileAccess.open("res://docs/feasibility/" + variant + "_performance.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(report, "\t"))
	out.close()
	print(JSON.stringify(report))
	if variant == "baseline":
		cam.global_transform = (world.get_node("CalcFocusCamera") as Camera3D).global_transform
		cam.fov = 45.0
		await capture("baseline_calculator")
	else:
		cam.position = Vector3(0.0, 1.45, 2.6)
		cam.look_at(Vector3(0.0, 1.0, 0.0))
		await capture(variant + "_character_front")
		cam.position = Vector3(0.0, 1.45, -2.6)
		cam.look_at(Vector3(0.0, 1.0, 0.0))
		await capture(variant + "_character_rear")
		cam.position = Vector3(0.45, 1.72, 0.9)
		cam.look_at(Vector3(0.0, 1.58, 0.0))
		await capture(variant + "_face")
		cam.position = Vector3(2.9, 1.4, 1.6)
		cam.look_at(Vector3(1.7, 0.5, 0.0))
		await capture(variant + "_chair")
	quit()

func capture(label: String) -> void:
	for frame in range(12):
		await process_frame
	await RenderingServer.frame_post_draw
	var error: Error = root.get_texture().get_image().save_png("res://docs/feasibility/" + label + ".png")
	if error != OK:
		push_error("Capture failed: " + label)
		quit(1)
