class_name CalculatorMeshBuilder
extends RefCounted
## Procedural low-poly beveled mesh builder for the vintage hero calculator and keycaps.


static func build_wedge_casing(width: float, depth: float, front_h: float, back_h: float, bevel: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var hx: float = width * 0.5
	var hz: float = depth * 0.5
	var ihx: float = hx - bevel
	var ihz: float = hz - bevel

	# Bottom rectangle (y = 0)
	var b0 := Vector3(-hx, 0.0, -hz) # back-left
	var b1 := Vector3(hx, 0.0, -hz)  # back-right
	var b2 := Vector3(hx, 0.0, hz)   # front-right
	var b3 := Vector3(-hx, 0.0, hz)  # front-left

	# Shoulder ring before top chamfer
	var s_back_y: float = back_h - bevel * 0.65
	var s_front_y: float = front_h - bevel * 0.65
	var s0 := Vector3(-hx, s_back_y, -hz)
	var s1 := Vector3(hx, s_back_y, -hz)
	var s2 := Vector3(hx, s_front_y, hz)
	var s3 := Vector3(-hx, s_front_y, hz)

	# Top beveled deck (slightly inset)
	var t0 := Vector3(-ihx, back_h, -ihz)
	var t1 := Vector3(ihx, back_h, -ihz)
	var t2 := Vector3(ihx, front_h, ihz)
	var t3 := Vector3(-ihx, front_h, ihz)

	# Top deck (clockwise looking down from +Y)
	_add_quad(st, t0, t1, t2, t3, Vector2(0, 0), Vector2(1, 1))
	# Bottom (clockwise looking up from -Y)
	_add_quad(st, b3, b2, b1, b0, Vector2(0, 0), Vector2(1, 1))

	# Vertical sides (clockwise looking from outside)
	_add_quad(st, b0, b1, s1, s0, Vector2(0, 0), Vector2(1, 0.4)) # back (-Z)
	_add_quad(st, b1, b2, s2, s1, Vector2(0, 0), Vector2(1, 0.4)) # right (+X)
	_add_quad(st, b2, b3, s3, s2, Vector2(0, 0), Vector2(1, 0.4)) # front (+Z)
	_add_quad(st, b3, b0, s0, s3, Vector2(0, 0), Vector2(1, 0.4)) # left (-X)

	# Chamfer bevel ring (clockwise looking from outside)
	_add_quad(st, s0, s1, t1, t0, Vector2(0, 0.4), Vector2(1, 0.6))
	_add_quad(st, s1, s2, t2, t1, Vector2(0, 0.4), Vector2(1, 0.6))
	_add_quad(st, s2, s3, t3, t2, Vector2(0, 0.4), Vector2(1, 0.6))
	_add_quad(st, s3, s0, t0, t3, Vector2(0, 0.4), Vector2(1, 0.6))

	st.generate_normals()
	return st.commit()


static func build_beveled_keycap(width: float, depth: float, height: float, inset: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var hx: float = width * 0.5
	var hz: float = depth * 0.5
	var tx: float = maxf(0.004, hx - inset)
	var tz: float = maxf(0.004, hz - inset)

	var b0 := Vector3(-hx, 0.0, -hz)
	var b1 := Vector3(hx, 0.0, -hz)
	var b2 := Vector3(hx, 0.0, hz)
	var b3 := Vector3(-hx, 0.0, hz)

	var t0 := Vector3(-tx, height, -tz)
	var t1 := Vector3(tx, height, -tz)
	var t2 := Vector3(tx, height, tz)
	var t3 := Vector3(-tx, height, tz)

	_add_quad(st, t0, t1, t2, t3, Vector2(0, 0), Vector2(1, 1))
	_add_quad(st, b3, b2, b1, b0, Vector2(0, 0), Vector2(1, 1))
	_add_quad(st, b0, b1, t1, t0, Vector2(0, 0), Vector2(1, 1))
	_add_quad(st, b1, b2, t2, t1, Vector2(0, 0), Vector2(1, 1))
	_add_quad(st, b2, b3, t3, t2, Vector2(0, 0), Vector2(1, 1))
	_add_quad(st, b3, b0, t0, t3, Vector2(0, 0), Vector2(1, 1))

	st.generate_normals()
	return st.commit()


static func _add_quad(st: SurfaceTool, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, uv_min: Vector2, uv_max: Vector2) -> void:
	st.set_uv(Vector2(uv_min.x, uv_min.y))
	st.add_vertex(p0)
	st.set_uv(Vector2(uv_max.x, uv_min.y))
	st.add_vertex(p1)
	st.set_uv(Vector2(uv_max.x, uv_max.y))
	st.add_vertex(p2)

	st.set_uv(Vector2(uv_min.x, uv_min.y))
	st.add_vertex(p0)
	st.set_uv(Vector2(uv_max.x, uv_max.y))
	st.add_vertex(p2)
	st.set_uv(Vector2(uv_min.x, uv_max.y))
	st.add_vertex(p3)
