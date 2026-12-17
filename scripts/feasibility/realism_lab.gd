extends "res://scripts/world/living_room.gd"
## Isolated import/lighting experiment. Main game and fallback art are unchanged.
var candidate: Node3D

func _ready() -> void:
	get_node("/root/GameState").set("intro_played", true)
	super._ready()
	player.set_exploration_active(false)
	player.visual_mesh.hide()
	baba_visual.hide()
	candidate = preload("res://assets/feasibility/character/man-in-t-shirt-rigged.glb").instantiate()
	candidate.name = "CharacterCandidate"
	add_child(candidate)
	var chair: Node3D = preload("res://assets/feasibility/painted_chair/painted_wooden_chair_02.gltf").instantiate()
	chair.name = "ChairCandidate"
	add_child(chair)
	chair.position = Vector3(1.7, 0.0, 0.0)
	chair.rotation.y = -0.35
	var animations := candidate.find_children("*", "AnimationPlayer", true, false)
	if not animations.is_empty():
		var anim: AnimationPlayer = animations[0] as AnimationPlayer
		print("IMPORTED_ANIMATIONS: ", anim.get_animation_list())
		if anim.has_animation("walk"):
			anim.get_animation("walk").loop_mode = Animation.LOOP_LINEAR
			anim.play("walk")
	for node in candidate.find_children("*", "Skeleton3D", true, false):
		print("IMPORTED_BONES: ", (node as Skeleton3D).get_bone_count())
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if not args.has("imports_only"):
		configure_lighting()
	var camera := Camera3D.new()
	add_child(camera)
	camera.position = Vector3(3.8, 2.0, 3.8)
	camera.look_at(Vector3(0.5, 1.0, 0.0))
	camera.make_current()
	get_node("GameHUD").set("visible", false)

func configure_lighting() -> void:
	var environment_node: WorldEnvironment = $WorldEnvironment
	var env: Environment = environment_node.environment.duplicate() as Environment
	environment_node.environment = env
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.66, 0.73, 0.82)
	env.ambient_light_energy = 0.32
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.ssao_enabled = true
	env.ssao_radius = 0.7
	env.ssao_intensity = 1.2
	env.ssao_power = 1.3
	env.glow_enabled = false
	env.sdfgi_enabled = false
	env.ssr_enabled = false
	env.volumetric_fog_enabled = false
	sun_light.light_color = Color(1.0, 0.86, 0.69)
	sun_light.light_energy = 1.3
	sun_light.light_angular_distance = 1.5
	fill_light.light_color = Color(1.0, 0.89, 0.74)
	fill_light.light_energy = 0.55
	var window_light := SpotLight3D.new()
	window_light.name = "WindowBounceApproximation"
	add_child(window_light)
	window_light.position = Vector3(-3.8, 2.6, 1.5)
	window_light.look_at(Vector3(0, 0.8, 0))
	window_light.light_color = Color(1.0, 0.87, 0.70)
	window_light.light_energy = 3.0
	window_light.spot_range = 8.0
	window_light.spot_angle = 65.0
	window_light.spot_attenuation = 0.6
	window_light.shadow_enabled = true
