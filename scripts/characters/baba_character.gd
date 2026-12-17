class_name BabaCharacter
extends Node3D
## Stylized articulated low-poly 3D model and AnimationTree controller for Baba (The Evaluator).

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
		["arms_crossed_idle", "foot_tap", "check_watch", "head_shake", "facepalm", "approve", "handover"],
		"arms_crossed_idle"
	)
	_playback = anim_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if _playback != null:
		_playback.start(&"arms_crossed_idle")


func _process(delta: float) -> void:
	if _action_lock_timer > 0.0:
		_action_lock_timer = maxf(0.0, _action_lock_timer - delta)
		if _action_lock_timer <= 0.0 and _playback != null:
			_playback.travel(&"arms_crossed_idle")


func play_reaction(state_name: StringName, hold_sec: float = 1.4) -> void:
	if _playback == null:
		return
	_action_lock_timer = hold_sec
	_playback.travel(state_name)


func _build_visual_rig() -> void:
	var skin := CharacterRigHelper.make_mat("#C98E60", 0.72)
	var shirt := CharacterRigHelper.make_mat("#6E8B74", 0.8)
	var pants := CharacterRigHelper.make_mat("#4A4E5A", 0.85)
	var hair := CharacterRigHelper.make_mat("#A8ACB5", 0.85)
	var moustache_mat := CharacterRigHelper.make_mat("#35363D", 0.85)
	var watch_mat := CharacterRigHelper.make_mat("#D9A441", 0.35)
	var shoes := CharacterRigHelper.make_mat("#3A2516", 0.78)

	var rig := Node3D.new()
	rig.name = "RigRoot"
	add_child(rig)

	var torso := Node3D.new()
	torso.name = "Torso"
	torso.position = Vector3(0.0, 0.80, 0.0)
	rig.add_child(torso)
	CharacterRigHelper.add_box(torso, "BodyMesh", Vector3(0.48, 0.60, 0.28), Vector3(0.0, 0.30, 0.0), shirt)
	CharacterRigHelper.add_box(torso, "PocketPen", Vector3(0.03, 0.09, 0.03), Vector3(-0.11, 0.42, 0.145), watch_mat)

	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0.0, 0.66, 0.0)
	torso.add_child(head)
	CharacterRigHelper.add_box(head, "Skull", Vector3(0.30, 0.31, 0.29), Vector3(0.0, 0.155, 0.0), skin)
	CharacterRigHelper.add_box(head, "HairTop", Vector3(0.31, 0.08, 0.30), Vector3(0.0, 0.29, -0.01), hair)
	CharacterRigHelper.add_box(head, "BrowL", Vector3(0.08, 0.025, 0.03), Vector3(-0.065, 0.21, 0.15), moustache_mat)
	CharacterRigHelper.add_box(head, "BrowR", Vector3(0.08, 0.025, 0.03), Vector3(0.065, 0.21, 0.15), moustache_mat)
	CharacterRigHelper.add_box(head, "Moustache", Vector3(0.14, 0.04, 0.035), Vector3(0.0, 0.10, 0.155), moustache_mat)

	var left_arm := Node3D.new()
	left_arm.name = "LeftArm"
	left_arm.position = Vector3(-0.30, 0.52, 0.0)
	torso.add_child(left_arm)
	CharacterRigHelper.add_capsule(left_arm, "Sleeve", 0.07, 0.22, Vector3(0.0, -0.10, 0.0), shirt)
	CharacterRigHelper.add_capsule(left_arm, "Forearm", 0.058, 0.30, Vector3(0.0, -0.32, 0.0), skin)
	CharacterRigHelper.add_box(left_arm, "Watch", Vector3(0.07, 0.04, 0.07), Vector3(0.0, -0.40, 0.0), watch_mat)

	var right_arm := Node3D.new()
	right_arm.name = "RightArm"
	right_arm.position = Vector3(0.30, 0.52, 0.0)
	torso.add_child(right_arm)
	CharacterRigHelper.add_capsule(right_arm, "Sleeve", 0.07, 0.22, Vector3(0.0, -0.10, 0.0), shirt)
	CharacterRigHelper.add_capsule(right_arm, "Forearm", 0.058, 0.30, Vector3(0.0, -0.32, 0.0), skin)

	var left_leg := Node3D.new()
	left_leg.name = "LeftLeg"
	left_leg.position = Vector3(-0.12, 0.80, 0.0)
	rig.add_child(left_leg)
	CharacterRigHelper.add_box(left_leg, "LegMesh", Vector3(0.18, 0.70, 0.20), Vector3(0.0, -0.37, 0.0), pants)
	CharacterRigHelper.add_box(left_leg, "Shoe", Vector3(0.19, 0.09, 0.25), Vector3(0.0, -0.75, 0.03), shoes)

	var right_leg := Node3D.new()
	right_leg.name = "RightLeg"
	right_leg.position = Vector3(0.12, 0.80, 0.0)
	rig.add_child(right_leg)
	CharacterRigHelper.add_box(right_leg, "LegMesh", Vector3(0.18, 0.70, 0.20), Vector3(0.0, -0.37, 0.0), pants)
	CharacterRigHelper.add_box(right_leg, "Shoe", Vector3(0.19, 0.09, 0.25), Vector3(0.0, -0.75, 0.03), shoes)


func _build_animations() -> void:
	var lib := AnimationLibrary.new()

	# 1. Arms-crossed stern idle
	var idle := Animation.new()
	idle.length = 2.2
	idle.loop_mode = Animation.LOOP_LINEAR
	CharacterRigHelper.add_pos_track(idle, ^"RigRoot/Torso:position", [
		{"t": 0.0, "v": Vector3(0, 0.80, 0)},
		{"t": 1.1, "v": Vector3(0, 0.815, 0)},
		{"t": 2.2, "v": Vector3(0, 0.80, 0)},
	])
	CharacterRigHelper.add_rot_track(idle, ^"RigRoot/Torso/LeftArm:rotation", [{"t": 0.0, "v": Vector3(-0.95, 0.55, 0.2)}])
	CharacterRigHelper.add_rot_track(idle, ^"RigRoot/Torso/RightArm:rotation", [{"t": 0.0, "v": Vector3(-0.95, -0.55, -0.2)}])
	CharacterRigHelper.add_rot_track(idle, ^"RigRoot/Torso/Head:rotation", [{"t": 0.0, "v": Vector3.ZERO}])
	CharacterRigHelper.add_rot_track(idle, ^"RigRoot/RightLeg:rotation", [{"t": 0.0, "v": Vector3.ZERO}])
	lib.add_animation(&"arms_crossed_idle", idle)

	# 2. Impatient foot tap
	var tap := Animation.new()
	tap.length = 0.6
	tap.loop_mode = Animation.LOOP_LINEAR
	CharacterRigHelper.add_rot_track(tap, ^"RigRoot/Torso/LeftArm:rotation", [{"t": 0.0, "v": Vector3(-0.95, 0.55, 0.2)}])
	CharacterRigHelper.add_rot_track(tap, ^"RigRoot/Torso/RightArm:rotation", [{"t": 0.0, "v": Vector3(-0.95, -0.55, -0.2)}])
	CharacterRigHelper.add_rot_track(tap, ^"RigRoot/RightLeg:rotation", [
		{"t": 0.0, "v": Vector3(-0.18, 0, 0)},
		{"t": 0.3, "v": Vector3(0.05, 0, 0)},
		{"t": 0.6, "v": Vector3(-0.18, 0, 0)},
	])
	lib.add_animation(&"foot_tap", tap)

	# 3. Check watch
	var watch := Animation.new()
	watch.length = 1.4
	CharacterRigHelper.add_rot_track(watch, ^"RigRoot/Torso/LeftArm:rotation", [
		{"t": 0.0, "v": Vector3(-0.95, 0.55, 0.2)},
		{"t": 0.35, "v": Vector3(-1.35, 0.85, 0.15)},
		{"t": 1.05, "v": Vector3(-1.35, 0.85, 0.15)},
		{"t": 1.4, "v": Vector3(-0.95, 0.55, 0.2)},
	])
	CharacterRigHelper.add_rot_track(watch, ^"RigRoot/Torso/Head:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.35, "v": Vector3(0.28, -0.25, 0)},
		{"t": 1.05, "v": Vector3(0.28, -0.25, 0)},
		{"t": 1.4, "v": Vector3.ZERO},
	])
	lib.add_animation(&"check_watch", watch)

	# 4. Disappointed head shake
	var shake := Animation.new()
	shake.length = 1.2
	CharacterRigHelper.add_rot_track(shake, ^"RigRoot/Torso/Head:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.25, "v": Vector3(0.08, 0.35, 0)},
		{"t": 0.55, "v": Vector3(0.08, -0.35, 0)},
		{"t": 0.85, "v": Vector3(0.08, 0.25, 0)},
		{"t": 1.2, "v": Vector3.ZERO},
	])
	lib.add_animation(&"head_shake", shake)

	# 5. Facepalm
	var facepalm := Animation.new()
	facepalm.length = 1.4
	CharacterRigHelper.add_rot_track(facepalm, ^"RigRoot/Torso/RightArm:rotation", [
		{"t": 0.0, "v": Vector3(-0.95, -0.55, -0.2)},
		{"t": 0.3, "v": Vector3(-2.1, -0.35, -0.2)},
		{"t": 1.05, "v": Vector3(-2.1, -0.35, -0.2)},
		{"t": 1.4, "v": Vector3(-0.95, -0.55, -0.2)},
	])
	CharacterRigHelper.add_rot_track(facepalm, ^"RigRoot/Torso/Head:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.3, "v": Vector3(0.32, 0, 0)},
		{"t": 1.05, "v": Vector3(0.32, 0, 0)},
		{"t": 1.4, "v": Vector3.ZERO},
	])
	lib.add_animation(&"facepalm", facepalm)

	# 6. Reluctant approval nod
	var approve := Animation.new()
	approve.length = 1.0
	CharacterRigHelper.add_rot_track(approve, ^"RigRoot/Torso/Head:rotation", [
		{"t": 0.0, "v": Vector3.ZERO},
		{"t": 0.3, "v": Vector3(0.28, 0, 0)},
		{"t": 0.6, "v": Vector3(-0.05, 0, 0)},
		{"t": 1.0, "v": Vector3.ZERO},
	])
	lib.add_animation(&"approve", approve)

	# 7. Handover (both arms extended)
	var handover := Animation.new()
	handover.length = 1.4
	CharacterRigHelper.add_rot_track(handover, ^"RigRoot/Torso/LeftArm:rotation", [
		{"t": 0.0, "v": Vector3(-0.95, 0.55, 0.2)},
		{"t": 0.4, "v": Vector3(-1.25, 0.15, 0.05)},
		{"t": 1.4, "v": Vector3(-1.25, 0.15, 0.05)},
	])
	CharacterRigHelper.add_rot_track(handover, ^"RigRoot/Torso/RightArm:rotation", [
		{"t": 0.0, "v": Vector3(-0.95, -0.55, -0.2)},
		{"t": 0.4, "v": Vector3(-1.25, -0.15, -0.05)},
		{"t": 1.4, "v": Vector3(-1.25, -0.15, -0.05)},
	])
	lib.add_animation(&"handover", handover)

	anim_player.add_animation_library(&"", lib)
