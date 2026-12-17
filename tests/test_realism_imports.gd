extends SceneTree
## Structural checks of actual imported assets, separate from visual acceptance.
var failures: int = 0
var checks: int = 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func run() -> void:
	var model: Node3D = load("res://assets/feasibility/character/man-in-t-shirt-rigged.glb").instantiate()
	root.add_child(model)
	var skeletons := model.find_children("*", "Skeleton3D", true, false)
	check(skeletons.size() == 1, "One imported skeleton required")
	var skeleton: Skeleton3D = skeletons[0] as Skeleton3D
	check(skeleton.get_bone_count() == 24, "Expected 24 source bones")
	var players := model.find_children("*", "AnimationPlayer", true, false)
	check(players.size() == 1, "AnimationPlayer imported")
	var player: AnimationPlayer = players[0] as AnimationPlayer
	for clip: String in ["walk", "run"]:
		check(player.has_animation(clip), "Missing clip: " + clip)
		player.play(clip)
		player.advance(0.15)
		var before: Transform3D = skeleton.get_bone_pose(0)
		player.advance(0.25)
		check(not before.is_equal_approx(skeleton.get_bone_pose(0)), "Clip changes bone pose: " + clip)
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		check(mesh.skin != null and mesh.skin.get_bind_count() > 0, "Skin has bind poses")
		check(mesh.get_node_or_null(mesh.skeleton) is Skeleton3D, "Mesh resolves its skeleton")
		var bounds: AABB = mesh.get_aabb()
		check(bounds.size.y > 1.6 and bounds.size.y < 1.9, "Character mesh is metre-scaled")
		var material := mesh.get_active_material(0) as StandardMaterial3D
		check(material != null and material.albedo_texture != null, "Albedo imported")
		check(material != null and material.normal_enabled and material.normal_texture != null, "Normal map imported")
	var chair: Node3D = load("res://assets/feasibility/painted_chair/painted_wooden_chair_02.gltf").instantiate()
	root.add_child(chair)
	var chair_meshes := chair.find_children("*", "MeshInstance3D", true, false)
	check(not chair_meshes.is_empty(), "Chair mesh imported")
	for node in chair_meshes:
		var mesh := node as MeshInstance3D
		var material := mesh.get_active_material(0) as StandardMaterial3D
		check(material != null and material.albedo_texture != null, "Chair albedo imported")
		check(material != null and material.normal_enabled, "Chair normal map enabled")
		check(material != null and material.roughness_texture != null, "Chair roughness imported")
	print("Realism import checks: ", checks - failures, " passed, ", failures, " failed")
	model.free()
	chair.free()
	quit(1 if failures > 0 else 0)
