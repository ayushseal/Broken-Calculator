extends Node3D
## Reversible visual dressing. Puzzle objects, collision and signals retain their owners.
var room: Node3D
var wood: StandardMaterial3D

func _ready() -> void:
	room = get_parent() as Node3D
	var plaster := ShaderMaterial.new()
	plaster.shader = preload("res://assets/shaders/interior_paint.gdshader")
	plaster.set_shader_parameter("plaster_color", preload("res://assets/hero_corner/painted_plaster_wall/Diffuse.jpg"))
	var floor_mat: StandardMaterial3D = pbr("brown_floor_tiles", 0.5)
	(room.get_node("Environment/Floor/MeshInstance3D") as MeshInstance3D).material_override = floor_mat
	for wall: String in ["NorthWall", "SouthWall", "EastWall", "WestWall"]:
		(room.get_node("Environment/" + wall + "/MeshInstance3D") as MeshInstance3D).material_override = plaster
	for path: String in ["Environment/SunWindow", "Environment/CurtainL", "Environment/CurtainR", "Environment/DustMotes"]:
		(room.get_node(path) as Node3D).hide()
	(room.get_node("Environment/DustMotes") as CPUParticles3D).emitting = false
	(room.get_node("Environment/NorthWall/MeshInstance3D") as MeshInstance3D).hide()
	box("WallLeft", Vector3(4.5, 3.6, 0.25), Vector3(-3.75, 1.8, -5), plaster)
	box("WallRight", Vector3(4.5, 3.6, 0.25), Vector3(3.75, 1.8, -5), plaster)
	box("WallBelowWindow", Vector3(3, 1.1, 0.25), Vector3(0, 0.55, -5), plaster)
	box("WindowLintel", Vector3(3, 0.6, 0.25), Vector3(0, 3.3, -5), plaster)
	wood = StandardMaterial3D.new()
	wood.albedo_color = Color(0.24, 0.12, 0.055)
	wood.roughness = 0.5
	for x: float in [-1.5, 0.0, 1.5]:
		box("WindowStile", Vector3(0.075, 1.96, 0.14), Vector3(x, 2.05, -4.82), wood)
	for y: float in [1.1, 2.05, 3.0]:
		box("WindowRail", Vector3(3.1, 0.075, 0.14), Vector3(0, y, -4.82), wood)
	box("WindowSill", Vector3(3.25, 0.07, 0.32), Vector3(0, 1.065, -4.74), wood)
	(room.get_node("Environment/WallClock") as Node3D).position.x = -2.5
	(room.get_node("WallCalendar") as Node3D).position.x = -2.5
	(room.get_node("FamilyChart") as Node3D).position.x = 3.1
	(room.get_node("DaduPhoto") as Node3D).position.x = 2.2
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.08, 0.09, 0.08)
	iron.metallic = 0.7
	iron.roughness = 0.45
	for x: float in [-1.15, -0.78, -0.4, 0.4, 0.78, 1.15]:
		box("SecurityGrille", Vector3(0.016, 1.8, 0.016), Vector3(x, 2.05, -4.96), iron)
	box("CurtainRod", Vector3(3.8, 0.025, 0.025), Vector3(0, 3.15, -4.52), iron)
	curtain(-1.48)
	curtain(1.48)
	for x: float in [-5.9, 5.9]:
		box("SideSkirting", Vector3(0.06, 0.12, 10), Vector3(x, 0.06, 0), wood)
	box("NorthSkirting", Vector3(12, 0.12, 0.06), Vector3(0, 0.06, -4.82), wood)
	var desk: Node3D = room.get_node("DaduDesk") as Node3D
	desk.position.z = -4.05
	(desk.get_node("DeskMesh") as MeshInstance3D).hide()
	var table: Node3D = preload("res://assets/hero_corner/wooden_table_02/wooden_table_02.gltf").instantiate()
	add_child(table)
	var mesh := table.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var bounds: AABB = mesh.transform * mesh.get_aabb()
	table.scale = Vector3(1.6 / bounds.size.x, 0.76 / bounds.size.y, 0.85 / bounds.size.z)
	table.position = Vector3(-bounds.get_center().x * table.scale.x, -bounds.position.y * table.scale.y, -4.05 - bounds.get_center().z * table.scale.z)
	var focus: Camera3D = room.get_node("CalcFocusCamera") as Camera3D
	focus.position.z -= 1.45
	var chair: Node3D = preload("res://assets/feasibility/painted_chair/painted_wooden_chair_02.gltf").instantiate()
	add_child(chair)
	chair.position = Vector3(-1.18, 0, -3.75)
	chair.rotation.y = 0.7
	var collision := StaticBody3D.new()
	chair.add_child(collision)
	var shape := CollisionShape3D.new()
	var chair_box := BoxShape3D.new()
	chair_box.size = Vector3(0.48, 0.85, 0.48)
	shape.shape = chair_box
	shape.position.y = 0.425
	collision.add_child(shape)
	# Original notebook: layered cover, page block, binding and readable native text.
	var cover := StandardMaterial3D.new()
	cover.albedo_color = Color(0.13, 0.26, 0.23)
	cover.roughness = 0.9
	box("NotebookCover", Vector3(0.23, 0.025, 0.3), Vector3(0.46, 0.779, -4.07), cover)
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.85, 0.79, 0.62)
	paper.roughness = 1.0
	box("NotebookPages", Vector3(0.215, 0.018, 0.285), Vector3(0.465, 0.79, -4.07), paper)
	for i in range(7):
		box("PencilRule", Vector3(0.15, 0.0005, 0.001), Vector3(0.46, 0.8, -4.15 + i * 0.025), cover)
	var note := Label3D.new()
	note.text = "DADU'S NOTES\nCHECK THE WIRING\n1984"
	note.font_size = 40
	note.pixel_size = 0.00055
	note.modulate = Color(0.12, 0.14, 0.11)
	note.outline_size = 0
	note.rotation_degrees.x = -90
	note.position = Vector3(0.46, 0.801, -4.03)
	add_child(note)
	(room.get_node("DaduDesk/NoteMesh") as MeshInstance3D).hide()
	(room.get_node("BabaNPC") as Node3D).position.z -= 0.8
	lighting()
	print("HERO_CORNER_READY")

func pbr(asset: String, repeats: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load("res://assets/hero_corner/" + asset + "/Diffuse.jpg") as Texture2D
	mat.normal_enabled = true
	mat.normal_texture = load("res://assets/hero_corner/" + asset + "/nor_gl.jpg") as Texture2D
	mat.normal_scale = 0.45
	var packed := load("res://assets/hero_corner/" + asset + "/arm.jpg") as Texture2D
	mat.roughness_texture = packed
	mat.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	mat.ao_enabled = true
	mat.ao_texture = packed
	mat.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE * repeats
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return mat

func box(label: String, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	add_child(instance)
	return instance

func curtain(center_x: float) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fabric := StandardMaterial3D.new()
	fabric.albedo_color = Color(0.61, 0.39, 0.16)
	fabric.roughness = 0.96
	fabric.cull_mode = BaseMaterial3D.CULL_DISABLED
	for y in range(24):
		for x in range(40):
			for offset: Vector2i in [Vector2i(0,0), Vector2i(1,0), Vector2i(0,1), Vector2i(1,0), Vector2i(1,1), Vector2i(0,1)]:
				var u: float = float(x + offset.x) / 40.0
				var v: float = float(y + offset.y) / 24.0
				var spread: float = lerpf(0.65, 0.9, v)
				surface.set_uv(Vector2(u, v))
				surface.add_vertex(Vector3(center_x + (u - 0.5) * spread, 3.1 - v * 2.6 + 0.025 * sin(u * TAU * 5.0) * v, -4.5 + sin(u * TAU * 6) * 0.065 + 0.02 * sin(v * PI)))
	surface.generate_normals()
	var instance := MeshInstance3D.new()
	instance.name = "PleatedCurtain"
	instance.mesh = surface.commit()
	instance.material_override = fabric
	add_child(instance)

func lighting() -> void:
	var env_node: WorldEnvironment = room.get_node("WorldEnvironment") as WorldEnvironment
	var env := env_node.environment.duplicate() as Environment
	env_node.environment = env
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.73, 0.79, 0.9)
	env.ambient_light_energy = 0.35
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.ssao_radius = 0.5
	env.ssao_intensity = 1.0
	env.glow_enabled = false
	var sun: DirectionalLight3D = room.get_node("SunLight") as DirectionalLight3D
	sun.rotation_degrees = Vector3(-28, -155, 0)
	sun.light_angular_distance = 1.0
	var bounce := OmniLight3D.new()
	bounce.name = "WindowBounceApproximation"
	bounce.position = Vector3(0, 2.2, -4.4)
	bounce.light_color = Color(1.0, 0.86, 0.67)
	bounce.light_energy = 1.5
	bounce.omni_range = 4.0
	add_child(bounce)
