class_name HeirCharacter
extends Node3D
## Stylized articulated low-poly 3D model and AnimationTree controller for The Heir.

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var anim_tree: AnimationTree = $AnimationTree

var _playback: AnimationNodeStateMachinePlayback = null
var _action_lock_timer: float = 0.0


func _ready() -> void:
	_build_visual_rig()
	_build_animations()
	CharacterRigHelper.build_state_machine(
		anim_player,
		anim_tree,
		["idle", "walk", "run", "inspect", "confused", "frustrated", "celebrate"],
		"idle"
	)
	_playback = anim_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if _playback != null:
		_playback.start(&"idle")


func _process(delta: float) -> void:
	if _action_lock_timer > 0.0:
		_action_lock_timer = maxf(0.0, _action_lock_timer - delta)


func set_locomotion(speed: float, is_sprinting: bool) -> void:
	if _playback == null or _action_lock_timer > 0.0:
		return
	if speed < 0.25:
		_playback.travel(&"idle")
	elif is_sprinting and speed > 4.6:
		_playback.travel(&"run")
	else:
		_playback.travel(&"walk")


func play_reaction(state_name: StringName, hold_sec: float = 1.0) -> void:
	if _playback == null:
		return
	_action_lock_timer = hold_sec
	_playback.travel(state_name)


func _build_visual_rig() -> void:
	var skin := CharacterRigHelper.make_mat("#D49A6A", 0.72)
	var kurta := CharacterRigHelper.make_mat("#D9A441", 0.78)
	var collar := CharacterRigHelper.make_mat("#F2E8CF", 0.8)
	var pants := CharacterRigHelper.make_mat("#2B2D42", 0.85)
	var hair := CharacterRigHelper.make_mat("#1C1A19", 0.85)
	var shoes := CharacterRigHelper.make_mat("#4A2F1C", 0.75)

	var rig := Node3D.new()
	rig.name = "RigRoot"
	add_child(rig)

	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0.0, 0.78, 0.0)
	rig.add_child(torso)
	CharacterRigHelper.add_box(torso, "BodyMesh", Vector3(0.42, 0.56, 0.24), Vector3(0.0, 0.28, 0.0), kurta)
	CharacterRigHelper.add_box(torso, "Collar", Vector3(0.22, 0.08, 0.25), Vector3(0.0, 0.55, 0.01), collar)

	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 0.62, 0.0)
	torso.add_child(head)
	CharacterRigHelper.add_box(head, "Skull", Vector3(0.28, 0.30, 0.28), Vector3(0.0, 0.15, 0.0), skin)
	CharacterRigHelper.add_box(head, "Hair", Vector3(0.30, 0.11, 0.31), Vector3(0.0, 0.28, -0.01), hair)
	CharacterRigHelper.add_box(head, "HairBack", Vector3(0.29, 0.20, 0.08), Vector3(0.0, 0.18, -0.13), hair)
	CharacterRigHelper.add_box(head, "EyeL", Vector3(0.045, 0.045, 0.03), Vector3(-0.06, 0.17, 0.145), pants)
	CharacterRigHelper.add_box(head, "EyeR", Vector3(0.045, 0.045, 0.03), Vector3(0.06, 0.17, 0.145), pants)

	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(-0.27, 0.50, 0.0)
	torso.add_child(left_arm)
	CharacterRigHelper.add_capsule(left_arm, "Sleeve", 0.065, 0.22, Vector3(0.0, -0.10, 0.0), kurta)
	CharacterRigHelper.add_capsule(left_arm, "Forearm", 0.055, 0.30, Vector3(0.0, -0.32, 0.0), skin)

	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(0.27, 0.50, 0.0)
	torso.add_child(right_arm)
	CharacterRigHelper.add_capsule(right_arm, "Sleeve", 0.065, 0.22, Vector3(0.0, -0.10, 0.0), kurta)
	CharacterRigHelper.add_capsule(right_arm, "Forearm", 0.055, 0.30, Vector3(0.0, -0.32, 0.0), skin)

	var left_leg := Node3D.new()
	left_leg.name = "LeftLeg"
	left_leg.position = Vector3(-0.11, 0.78, 0.0)
	rig.add_child(left_leg)
	CharacterRigHelper.add_box(left_leg, "LegMesh", Vector3(0.16, 0.68, 0.18), Vector3(0.0, -0.36, 0.0), pants)
	CharacterRigHelper.add_box(left_leg, "Shoe", Vector3(0.17, 0.09, 0.24), Vector3(0.0, -0.73, 0.03), shoes)

	var right_leg := Node3D.new()
	right_leg.name = "RightLeg"
	right_leg.position = Vector3(0.11, 0.78, 0.0)
	rig.add_child(right_leg)
	CharacterRigHelper.add_box(right_leg, "LegMesh", Vector3(0.16, 0.68, 0.18), Vector3(0.0, -0.36, 0.0), pants)
	CharacterRigHelper.add_box(right_leg, "Shoe", Vector3(0.17, 0.09, 0.24), Vector3(0.0, -0.73, 0.03), shoes)


func _build_animations() -> void:
	var lib := AnimationLibrary.new()

	# 1. Idle (gentle breathing)
	var idle := Animation.new()
	idle.length = 2.0
	idle.loop_mode = Animation.LOOP_LINEAR
	CharacterRigHelper.add_pos_track(idle, ^"RigRoot/Torso:position", [
		{"t": 0.0, "v": Vector3(0, 0.78, 0)},
		{"t": 1.0, "v": Vector3(0, 0.80, 0)},
		{"t": 2.0, "v": Vector3(0, 0.78, 0)},
	])
	CharacterRigHelper.add_rot_track(idle, ^"RigRoot/Torso/LeftArm:rotation", [{"t": 0.0, "v": Vector3(0, 0, 0.08)}])
	CharacterRigHelper.add_rot_track(idle, ^"RigRoot/Torso/RightArm:rotation", [{"t": 0.0, "v": Vector3(0, 0, -0.08)}])
	CharacterRigHelper.add_rot_track(idle, ^"RigRoot/LeftLeg:rotation", [{"t": 0.0, "v": Vector3.ZERO}])
	CharacterRigHelper.add_rot_track(idle, ^"RigRoot/RightLeg:rotation", [{"t": 0.0, "v": Vector3.ZERO}])
	lib.add_animation(&"idle", idle)

	# 2. Walk
	var walk := Animation.new()
	walk.length = 0.8
	walk.loop_mode = Animation.LOOP_LINEAR
	CharacterRigHelper.add_rot_track(walk, ^"RigRoot/LeftLeg:rotation", [
		{"t": 0.0, "v": Vector3(0.55, 0, 0)},
		{"t": 0.4, "v": Vector3(-0.55, 0, 0)},
		{"t": 0.8, "v": Vector3(0.55, 0, 0)},
	])
	CharacterRigHelper.add_rot_track(walk, ^"RigRoot/RightLeg:rotation", [
		{"t": 0.0, "v": Vector3(-0.55, 0, 0)},
		{"t": 0.4, "v": Vector3(0.55, 0, 0)},
		{"t": 0.8, "v": Vector3(-0.55, 0, 0)},
	])
	CharacterRigHelper.add_rot_track(walk, ^"RigRoot/Torso/LeftArm:rotation", [
		{"t": 0.0, "v": Vector3(-0.45, 0, 0.08)},
		{"t": 0.4, "v": Vector3(0.45, 0, 0.08)},
		{"t": 0.8, "v": Vector3(-0.45, 0, 0.08)},
	])
	CharacterRigHelper.add_rot_track(walk, ^"RigRoot/Torso/RightArm:rotation", [
		{"t": 0.0, "v": Vector3(0.45, 0, -0.08)},
		{"t": 0.4, "v": Vector3(-0.45, 0, -0.08)},
		{"t": 0.8, "v": Vector3(0.45, 0, -0.08)},
	])
	lib.add_animation(&"walk", walk)

	# 3. Run
	var run := Animation.new()
	run.length = 0.5
	run.loop_mode = Animation.LOOP_LINEAR
	CharacterRigHelper.add_rot_track(run, ^"RigRoot/LeftLeg:rotation", [
		{"t": 0.0, "v": Vector3(0.85, 0, 0)},
		{"t": 0.25, "v": Vector3(-0.85, 0, 0)},
		{"t": 0.5, "v": Vector3(0.85, 0, 0)},
	])
	CharacterRigHelper.add_rot_track(run, ^"RigRoot/RightLeg:rotation", [
		{"t": 0.0, "v": Vector3(-0.85, 0, 0)},
		{"t": 0.25, "v": Vector3(0.85, 0, 0)},
		{"t": 0.5, "v": Vector3(-0.85, 0, 0)},
	])
	CharacterRigHelper.add_rot_track(run, ^"RigRoot/Torso:rotation", [{"t": 0.0, "v": Vector3(0.18, 0, 0)}])
	CharacterRigHelper.add_rot_track(run, ^"RigRoot/Torso/LeftArm:rotation", [
		{"t": 0.0, "v": Vector3(-0.85, 0, 0.1)},
		{"t": 0.25, "v": Vector3(0.85, 0, 0.1)},
		{"t": 0.5, "v": Vector3(-0.85, 0, 0.1)},
	])
	CharacterRigHelper.add_rot_track(run, ^"RigRoot/Torso/RightArm:rotation", [
		{"t": 0.0, "v": Vector3(0.85, 0, -0.1)},
		{"t": 0.25, "v": Vector3(-0.85, 0, -0.1)},
		{"t": 0.5, "v": Vector3(0.85, 0, -0.1)},
	])
	lib.add_animation(&"run", run)

	# 4. Inspect (lean forward, reach right hand)
	var inspect := Animation.new()
	inspect.length = 0.8
	CharacterRigHelper.add_rot_track(inspect, ^"RigRoot/Torso:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.3, "v": Vector3(0.22, 0, 0)},
		{"t": 0.8, "v": Vector3.ZERO},
	])
	CharacterRigHelper.add_rot_track(inspect, ^"RigRoot/Torso/RightArm:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.3, "v": Vector3(-1.1, 0, -0.15)},
		{"t": 0.8, "v": Vector3.ZERO},
	])
	lib.add_animation(&"inspect", inspect)

	# 5. Confused (head scratch)
	var confused := Animation.new()
	confused.length = 1.2
	CharacterRigHelper.add_rot_track(confused, ^"RigRoot/Torso/Head:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.3, "v": Vector3(0, 0, 0.22)},
		{"t": 0.9, "v": Vector3(0, 0, 0.22)},
		{"t": 1.2, "v": Vector3.ZERO},
	])
	CharacterRigHelper.add_rot_track(confused, ^"RigRoot/Torso/RightArm:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.3, "v": Vector3(-2.1, 0, -0.35)},
		{"t": 0.9, "v": Vector3(-2.25, 0, -0.35)},
		{"t": 1.2, "v": Vector3.ZERO},
	])
	lib.add_animation(&"confused", confused)

	# 6. Frustrated (facepalm / head drop)
	var frustrated := Animation.new()
	frustrated.length = 1.2
	CharacterRigHelper.add_rot_track(frustrated, ^"RigRoot/Torso/Head:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.25, "v": Vector3(0.32, 0, 0)},
		{"t": 0.95, "v": Vector3(0.32, 0, 0)},
		{"t": 1.2, "v": Vector3.ZERO},
	])
	CharacterRigHelper.add_rot_track(frustrated, ^"RigRoot/Torso/RightArm:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.25, "v": Vector3(-2.0, -0.45, -0.25)},
		{"t": 0.95, "v": Vector3(-2.0, -0.45, -0.25)},
		{"t": 1.2, "v": Vector3.ZERO},
	])
	lib.add_animation(&"frustrated", frustrated)

	# 7. Celebrate (both arms up + hop)
	var celebrate := Animation.new()
	celebrate.length = 1.2
	CharacterRigHelper.add_pos_track(celebrate, ^"RigRoot/Torso:position", [
		{"t": 0.0, "v": Vector3(0, 0.78, 0)},
		{"t": 0.3, "v": Vector3(0, 0.98, 0)},
		{"t": 0.6, "v": Vector3(0, 0.78, 0)},
		{"t": 0.9, "v": Vector3(0, 0.92, 0)},
		{"t": 1.2, "v": Vector3(0, 0.78, 0)},
	])
	CharacterRigHelper.add_rot_track(celebrate, ^"RigRoot/Torso/LeftArm:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.25, "v": Vector3(-2.6, 0, 0.35)},
		{"t": 1.0, "v": Vector3(-2.6, 0, 0.35)},
		{"t": 1.2, "v": Vector3.ZERO},
	])
	CharacterRigHelper.add_rot_track(celebrate, ^"RigRoot/Torso/RightArm:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.25, "v": Vector3(-2.6, 0, -0.35)},
		{"t": 1.0, "v": Vector3(-2.6, 0, -0.35)},
		{"t": 1.2, "v": Vector3.ZERO},
	])
	lib.add_animation(&"celebrate", celebrate)

	anim_player.add_animation_library(&"", lib)
