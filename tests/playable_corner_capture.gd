extends SceneTree
## Repeatable real-GPU gameplay route, including normal controller movement and focus.
var world: Node3D
var player: PlayerController
var frame_times: Array[float] = []
var measuring: bool = false
var last_usec: int = 0
var variant: String
var minimized_during_measurement: bool = false

func _initialize() -> void:
	call_deferred("run")

func _process(_delta: float) -> bool:
	var now: int = Time.get_ticks_usec()
	if measuring and last_usec > 0:
		frame_times.append(float(now - last_usec) / 1000.0)
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED:
			minimized_during_measurement = true
	last_usec = now
	return false

func run() -> void:
	var args := OS.get_cmdline_user_args()
	variant = "legacy" if args.has("legacy_visuals") else "hero"
	if args.has("run2"):
		variant += "2"
	if args.has("run3"):
		variant += "3"
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_ALWAYS_ON_TOP, true)
	root.get_node("GameState").set("intro_played", true)
	root.get_node("GameState").set("current_stage", 1)
	world = preload("res://scenes/world/living_room.tscn").instantiate()
	root.add_child(world)
	current_scene = world
	player = world.get_node("Player") as PlayerController
	player.walk_speed = 1.6
	player.sprint_speed = 3.8
	var desk_z: float = (world.get_node("DaduDesk") as Node3D).position.z
	player.position = Vector3(-0.1, 0, desk_z + 4.5)
	await wait_seconds(3.0)
	await capture("third_person")
	measuring = true
	var start: int = Time.get_ticks_usec()
	for lap in range(3):
		player.position = Vector3(-0.1, 0, desk_z + 4.5)
		player.velocity = Vector3.ZERO
		Input.action_press("move_forward")
		await wait_seconds(1.0)
		if lap == 0:
			await capture("walking")
		await wait_seconds(1.0)
		Input.action_release("move_forward")
		await wait_seconds(0.4)
		if lap == 0:
			await capture("near_calculator")
		key(KEY_E)
		await wait_seconds(0.6)
		if not bool(world.get("_in_calculator_mode")):
			push_error("Route failed to enter calculator through E interaction")
			quit(1)
			return
		if lap == 0:
			await capture("calculator")
		key(KEY_0)
		key(KEY_ENTER)
		await wait_seconds(2.5)
		key(KEY_ESCAPE)
		await wait_seconds(0.6)
		Input.action_press("move_backward")
		await wait_seconds(2.0)
		Input.action_release("move_backward")
		Input.action_press("sprint")
		Input.action_press("move_right")
		await wait_seconds(0.4)
		Input.action_release("move_right")
		Input.action_press("move_left")
		await wait_seconds(0.4)
		Input.action_release("move_left")
		Input.action_release("sprint")
		await wait_seconds(0.4)
	measuring = false
	if minimized_during_measurement:
		push_error("Benchmark invalid: viewport was minimized during measurement")
		quit(1)
		return
	var elapsed: float = float(Time.get_ticks_usec() - start) / 1000000.0
	frame_times.sort()
	var sum: float = 0.0
	for ms in frame_times:
		sum += ms
	var report: Dictionary = {"variant": variant, "duration_seconds": elapsed, "frames": frame_times.size(), "mean_ms": sum / frame_times.size(), "mean_fps": 1000.0 * frame_times.size() / sum, "p95_ms": frame_times[int(frame_times.size() * 0.95)], "p99_ms": frame_times[int(frame_times.size() * 0.99)], "renderer": RenderingServer.get_current_rendering_method(), "gpu": RenderingServer.get_video_adapter_name(), "resolution": "1280x720", "draw_calls_final": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED), "vsync": DisplayServer.window_get_vsync_mode(), "note": "Debug runtime, three approach/focus/wrong-attempt/exit/walk/sprint loops; screenshot readbacks excluded; normalized 1.6/3.8m/s for both variants."}
	var file := FileAccess.open("res://docs/hero_corner/" + variant + "_performance.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	print(JSON.stringify(report))
	var cam := Camera3D.new()
	world.add_child(cam)
	cam.position = Vector3(2.8, 2.0, desk_z + 2.7)
	cam.look_at(Vector3(0, 1.4, desk_z - 0.2))
	cam.fov = 55
	cam.make_current()
	await capture("corner")
	quit()

func wait_seconds(seconds: float) -> void:
	await create_timer(seconds).timeout

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	Input.parse_input_event(event)
	var release := event.duplicate() as InputEventKey
	release.pressed = false
	Input.parse_input_event(release)

func capture(label: String) -> void:
	if variant.ends_with("2") or variant.ends_with("3"):
		return
	var was_measuring: bool = measuring
	measuring = false
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://docs/hero_corner/" + variant + "_" + label + ".png")
	await process_frame
	last_usec = Time.get_ticks_usec()
	measuring = was_measuring
