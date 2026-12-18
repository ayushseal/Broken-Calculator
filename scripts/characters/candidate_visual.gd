extends Node3D
## Temporary imported adult. No facial/finger animation or retargeting is claimed.
var candidate: Node3D
var animation: AnimationPlayer
var skeleton: Skeleton3D
var fallback: Node3D
var current_motion: StringName = &""
var arm_rotations: Dictionary[int, Quaternion] = {}
var reaction_remaining: float = 0.0

func _ready() -> void:
	var legacy: bool = OS.get_cmdline_user_args().has("legacy_visuals")
	var room: Node = get_parent().get_parent()
	if room.get("hero_corner_enabled") == false:
		legacy = true
	if legacy:
		fallback = preload("res://scenes/characters/heir_character.tscn").instantiate()
		add_child(fallback)
		return
	candidate = preload("res://assets/feasibility/character/man-in-t-shirt-rigged.glb").instantiate()
	add_child(candidate)
	animation = candidate.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	skeleton = candidate.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for node in candidate.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).lod_bias = 0.5
	for clip: String in ["walk", "run"]:
		animation.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	animation.play("walk")
	animation.advance(0.0)
	for index in range(skeleton.get_bone_count()):
		var bone: String = skeleton.get_bone_name(index)
		if "Arm" in bone or "Hand" in bone or "Shoulder" in bone:
			arm_rotations[index] = skeleton.get_bone_pose_rotation(index)
	get_parent().set("walk_speed", 1.6)
	get_parent().set("sprint_speed", 3.8)
	set_locomotion(0.0, false)

func _process(delta: float) -> void:
	reaction_remaining = maxf(0.0, reaction_remaining - delta)

func set_locomotion(speed: float, sprinting: bool) -> void:
	if fallback != null:
		fallback.call("set_locomotion", speed, sprinting)
		return
	if animation == null:
		return
	var next: StringName = &"idle" if speed < 0.1 or reaction_remaining > 0.0 else (&"run" if sprinting else &"walk")
	if next != current_motion:
		current_motion = next
		if next == &"idle":
			animation.stop()
			skeleton.reset_bone_poses()
			for index: int in arm_rotations:
				skeleton.set_bone_pose_rotation(index, arm_rotations[index])
		else:
			animation.play(next, 0.18)
	if next != &"idle":
		animation.speed_scale = clampf(speed / (3.8 if sprinting else 1.6), 0.35, 1.8)

func play_reaction(state: StringName, duration: float = 1.0) -> void:
	if fallback != null:
		fallback.call("play_reaction", state, duration)
	else:
		# Missing authored reaction clips deliberately use a neutral hold.
		reaction_remaining = duration
		set_locomotion(0.0, false)
