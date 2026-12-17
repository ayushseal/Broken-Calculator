class_name CharacterRigHelper
extends RefCounted
## Shared procedural low-poly character mesh and AnimationTree builder helpers.


static func make_mat(hex: String, roughness: float = 0.78) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = roughness
	return m


static func add_box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mi.mesh = box
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


static func add_capsule(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var cap := CapsuleMesh.new()
	cap.radius = radius
	cap.height = height
	mi.mesh = cap
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


static func add_rot_track(anim: Animation, path: NodePath, keys: Array[Dictionary]) -> void:
	var track: int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, path)
	anim.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	for k: Dictionary in keys:
		anim.track_insert_key(track, float(k["t"]), k["v"])


static func add_pos_track(anim: Animation, path: NodePath, keys: Array[Dictionary]) -> void:
	var track: int = anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(track, path)
	anim.track_set_interpolation_type(track, Animation.INTERPOLATION_LINEAR)
	for k: Dictionary in keys:
		anim.track_insert_key(track, float(k["t"]), k["v"])


static func build_state_machine(anim_player: AnimationPlayer, anim_tree: AnimationTree, states: Array[String], initial_state: String) -> void:
	var sm := AnimationNodeStateMachine.new()
	for i: int in range(states.size()):
		var st_name: String = states[i]
		var node := AnimationNodeAnimation.new()
		node.animation = StringName(st_name)
		sm.add_node(StringName(st_name), node, Vector2(i * 150.0, 80.0))

	# Connect every state bidirectionally to initial_state (and between states) so travel() always finds a valid path
	for st_name: String in states:
		if st_name == initial_state:
			continue
		var tr_to := AnimationNodeStateMachineTransition.new()
		tr_to.xfade_time = 0.08
		sm.add_transition(StringName(initial_state), StringName(st_name), tr_to)

		var tr_back := AnimationNodeStateMachineTransition.new()
		tr_back.xfade_time = 0.08
		sm.add_transition(StringName(st_name), StringName(initial_state), tr_back)

	# Also allow walk <-> run directly
	if states.has("walk") and states.has("run"):
		var tr_wr := AnimationNodeStateMachineTransition.new()
		tr_wr.xfade_time = 0.08
		sm.add_transition(&"walk", &"run", tr_wr)
		var tr_rw := AnimationNodeStateMachineTransition.new()
		tr_rw.xfade_time = 0.08
		sm.add_transition(&"run", &"walk", tr_rw)

	var start_tr := AnimationNodeStateMachineTransition.new()
	sm.add_transition(&"Start", StringName(initial_state), start_tr)

	anim_tree.tree_root = sm
	anim_tree.anim_player = anim_tree.get_path_to(anim_player)
	anim_tree.active = true
