class_name Calculator3D
extends Node3D
## Production hero 3D vintage calculator with beveled casing, solar strip, pixel-face LCD, and glitch FX.

@export var engine_path: NodePath

@onready var body_pivot: Node3D = $BodyPivot
@onready var casing_mesh: MeshInstance3D = $BodyPivot/CasingMesh
@onready var feet_root: Node3D = $BodyPivot/FeetRoot
@onready var deck_mount: Node3D = $BodyPivot/DeckMount
@onready var solar_bezel: MeshInstance3D = $BodyPivot/DeckMount/SolarBezel
@onready var solar_cells_root: Node3D = $BodyPivot/DeckMount/SolarBezel/SolarCellsRoot
@onready var lcd_bezel: MeshInstance3D = $BodyPivot/DeckMount/LCDBezel
@onready var lcd_screen: MeshInstance3D = $BodyPivot/DeckMount/LCDScreen
@onready var keypad_tray: MeshInstance3D = $BodyPivot/DeckMount/KeypadTray
@onready var keys_root: Node3D = $BodyPivot/DeckMount/KeysRoot
@onready var error_sparks: CPUParticles3D = $BodyPivot/DeckMount/ErrorSparks
@onready var victory_sparkles: CPUParticles3D = $BodyPivot/DeckMount/VictorySparkles
@onready var lcd_viewport: SubViewport = $LCDViewport
@onready var lcd_display: CalculatorLCDDisplay = $LCDViewport/LCDDisplay

var _engine: CalculatorEngine = null
var _key_nodes: Dictionary[String, Node3D] = {}
var _key_rest_y: Dictionary[String, float] = {}
var _base_body_pos: Vector3 = Vector3.ZERO
var _shake_trauma: float = 0.0
var _glitch_amount: float = 0.0
var _recent_press_times: Array[float] = []

const KEY_LAYOUT: Array[Dictionary] = [
	{"id": "(", "label": "(", "col": 0.0, "row": 0, "wide": false, "accent": false},
	{"id": ")", "label": ")", "col": 1.0, "row": 0, "wide": false, "accent": false},
	{"id": "C", "label": "C", "col": 2.0, "row": 0, "wide": false, "accent": true},
	{"id": "BACK", "label": "⌫", "col": 3.0, "row": 0, "wide": false, "accent": true},

	{"id": "7", "label": "7", "col": 0.0, "row": 1, "wide": false, "accent": false},
	{"id": "8", "label": "8", "col": 1.0, "row": 1, "wide": false, "accent": false},
	{"id": "9", "label": "9", "col": 2.0, "row": 1, "wide": false, "accent": false},
	{"id": "/", "label": "÷", "col": 3.0, "row": 1, "wide": false, "accent": false},

	{"id": "4", "label": "4", "col": 0.0, "row": 2, "wide": false, "accent": false},
	{"id": "5", "label": "5", "col": 1.0, "row": 2, "wide": false, "accent": false},
	{"id": "6", "label": "6", "col": 2.0, "row": 2, "wide": false, "accent": false},
	{"id": "*", "label": "×", "col": 3.0, "row": 2, "wide": false, "accent": false},

	{"id": "1", "label": "1", "col": 0.0, "row": 3, "wide": false, "accent": false},
	{"id": "2", "label": "2", "col": 1.0, "row": 3, "wide": false, "accent": false},
	{"id": "3", "label": "3", "col": 2.0, "row": 3, "wide": false, "accent": false},
	{"id": "-", "label": "-", "col": 3.0, "row": 3, "wide": false, "accent": false},

	{"id": "0", "label": "0", "col": 0.5, "row": 4, "wide": true, "accent": false},
	{"id": "=", "label": "=", "col": 2.0, "row": 4, "wide": false, "accent": true},
	{"id": "+", "label": "+", "col": 3.0, "row": 4, "wide": false, "accent": false},
]


func _ready() -> void:
	_base_body_pos = body_pivot.position
	_build_hero_housing()
	_build_keypad()
	_wire_lcd_shader()

	if not engine_path.is_empty():
		var node: Node = get_node_or_null(engine_path)
		if node is CalculatorEngine:
			bind_engine(node as CalculatorEngine)


func _wire_lcd_shader() -> void:
	var mat: Material = lcd_screen.material_override
	if mat is ShaderMaterial:
		(mat as ShaderMaterial).set_shader_parameter("lcd_tex", lcd_viewport.get_texture())


func bind_engine(engine: CalculatorEngine) -> void:
	_engine = engine
	if not _engine.display_changed.is_connected(_on_display_changed):
		_engine.display_changed.connect(_on_display_changed)
	if not _engine.key_pressed_visual.is_connected(_on_key_pressed_visual):
		_engine.key_pressed_visual.connect(_on_key_pressed_visual)
	if not _engine.calculator_quip.is_connected(_on_calculator_quip):
		_engine.calculator_quip.connect(_on_calculator_quip)
	if not _engine.evaluation_succeeded.is_connected(_on_evaluation_succeeded):
		_engine.evaluation_succeeded.connect(_on_evaluation_succeeded)
	if not _engine.evaluation_failed.is_connected(_on_evaluation_failed):
		_engine.evaluation_failed.connect(_on_evaluation_failed)
	_on_display_changed(_engine.get_display_text())


func _process(delta: float) -> void:
	if _shake_trauma > 0.0:
		_shake_trauma = maxf(_shake_trauma - 2.4 * delta, 0.0)
		var amt: float = _shake_trauma * _shake_trauma * 0.012
		body_pivot.position = _base_body_pos + Vector3(
			sin(Time.get_ticks_msec() * 0.065) * amt,
			0.0,
			cos(Time.get_ticks_msec() * 0.075) * amt
		)
	else:
		body_pivot.position = _base_body_pos

	if _glitch_amount > 0.0:
		_glitch_amount = maxf(_glitch_amount - 1.8 * delta, 0.0)
		var mat: Material = lcd_screen.material_override
		if mat is ShaderMaterial:
			(mat as ShaderMaterial).set_shader_parameter("glitch_amount", _glitch_amount)


func _build_hero_housing() -> void:
	casing_mesh.mesh = CalculatorMeshBuilder.build_wedge_casing(0.28, 0.40, 0.032, 0.056, 0.012)

	var bezel_box := BoxMesh.new()
	bezel_box.size = Vector3(0.230, 0.008, 0.072)
	lcd_bezel.mesh = bezel_box

	var tray_box := BoxMesh.new()
	tray_box.size = Vector3(0.238, 0.006, 0.228)
	keypad_tray.mesh = tray_box

	var solar_frame := BoxMesh.new()
	solar_frame.size = Vector3(0.104, 0.007, 0.026)
	solar_bezel.mesh = solar_frame

	for c: Node in solar_cells_root.get_children():
		c.queue_free()
	var cell_mat := StandardMaterial3D.new()
	cell_mat.albedo_color = Color("#3A281E")
	cell_mat.roughness = 0.25
	cell_mat.metallic = 0.35
	for idx: int in range(4):
		var cell := MeshInstance3D.new()
		var cm := BoxMesh.new()
		cm.size = Vector3(0.021, 0.003, 0.018)
		cell.mesh = cm
		cell.material_override = cell_mat
		cell.position = Vector3(-0.035 + idx * 0.0235, 0.0035, 0.0)
		solar_cells_root.add_child(cell)

	for f: Node in feet_root.get_children():
		f.queue_free()
	var foot_mat := StandardMaterial3D.new()
	foot_mat.albedo_color = Color("#1A1C22")
	foot_mat.roughness = 0.9
	for corner: Vector2 in [Vector2(-0.11, -0.17), Vector2(0.11, -0.17), Vector2(-0.11, 0.17), Vector2(0.11, 0.17)]:
		var foot := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.012
		cyl.bottom_radius = 0.012
		cyl.height = 0.004
		foot.mesh = cyl
		foot.material_override = foot_mat
		foot.position = Vector3(corner.x, -0.002, corner.y)
		feet_root.add_child(foot)


func _build_keypad() -> void:
	for child: Node in keys_root.get_children():
		child.queue_free()
	_key_nodes.clear()
	_key_rest_y.clear()

	var dark_mat := StandardMaterial3D.new()
	dark_mat.albedo_color = Color("#2B2D42")
	dark_mat.roughness = 0.38

	var accent_mat := StandardMaterial3D.new()
	accent_mat.albedo_color = Color("#D9A441")
	accent_mat.roughness = 0.35

	var normal_key_mesh: ArrayMesh = CalculatorMeshBuilder.build_beveled_keycap(0.044, 0.035, 0.014, 0.004)
	var wide_key_mesh: ArrayMesh = CalculatorMeshBuilder.build_beveled_keycap(0.096, 0.035, 0.014, 0.004)

	for item: Dictionary in KEY_LAYOUT:
		var key_id: String = item["id"]
		var label_text: String = item["label"]
		var col: float = float(item["col"])
		var row: int = int(item["row"])
		var is_wide: bool = bool(item["wide"])
		var is_accent: bool = bool(item["accent"])

		var key_root := Node3D.new()
		key_root.name = "Key_%s" % key_id.replace("/", "DIV").replace("*", "MUL").replace("+", "ADD").replace("-", "SUB").replace("=", "EQ").replace("(", "LPAR").replace(")", "RPAR")
		var x_pos: float = -0.078 + col * 0.052
		var z_pos: float = -0.018 + row * 0.042
		key_root.position = Vector3(x_pos, 0.003, z_pos)

		var mesh_inst := MeshInstance3D.new()
		mesh_inst.mesh = wide_key_mesh if is_wide else normal_key_mesh
		mesh_inst.material_override = accent_mat if is_accent else dark_mat
		key_root.add_child(mesh_inst)

		var lbl := Label3D.new()
		lbl.text = label_text
		lbl.position = Vector3(0.0, 0.0155, 0.0)
		lbl.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		lbl.pixel_size = 0.0011
		lbl.font_size = 20
		lbl.outline_size = 0
		lbl.modulate = Color("#20222E") if is_accent else Color("#F2E8CF")
		key_root.add_child(lbl)

		var hit_body := StaticBody3D.new()
		hit_body.collision_layer = 8
		hit_body.collision_mask = 0
		hit_body.set_meta("key_id", key_id)
		var col_shape := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.098 if is_wide else 0.046, 0.024, 0.038)
		col_shape.shape = shape
		hit_body.add_child(col_shape)
		key_root.add_child(hit_body)

		keys_root.add_child(key_root)
		_key_nodes[key_id] = key_root
		_key_rest_y[key_id] = key_root.position.y


func _trigger_glitch(amount: float) -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	var reduced: bool = gs != null and bool(gs.get("reduce_shake"))
	if not reduced:
		_shake_trauma = maxf(_shake_trauma, amount * 0.85)
		_glitch_amount = maxf(_glitch_amount, amount)


func _on_display_changed(text: String) -> void:
	if lcd_display != null:
		lcd_display.set_display(text)
	if text == "0":
		if lcd_display != null:
			lcd_display.set_status("DADU-84")
			lcd_display.set_face_mood(CalculatorLCDDisplay.FaceMood.IDLE)
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null and text != "0":
		am.call("play_lcd_chirp")


func _on_calculator_quip(quip: String) -> void:
	if lcd_display != null:
		lcd_display.set_status(quip)
		if quip == "ACCEPTABLE":
			lcd_display.set_face_mood(CalculatorLCDDisplay.FaceMood.VICTORIOUS)
		elif quip.begins_with("LOL"):
			lcd_display.set_face_mood(CalculatorLCDDisplay.FaceMood.SMUG)
		elif quip == "PERSONAL SPACE" or quip == "DIV/0 LOL":
			lcd_display.set_face_mood(CalculatorLCDDisplay.FaceMood.ANGRY)
		else:
			lcd_display.set_face_mood(CalculatorLCDDisplay.FaceMood.CONFUSED)

	if quip == "ACCEPTABLE":
		var am: Node = get_node_or_null("/root/AudioManager")
		if am != null:
			am.call("play_victory")


func _on_evaluation_succeeded(_result_text: String, _value: float) -> void:
	_glitch_amount = 0.0
	var mat: Material = lcd_screen.material_override
	if mat is ShaderMaterial:
		(mat as ShaderMaterial).set_shader_parameter("glitch_amount", 0.0)
	if lcd_display != null:
		lcd_display.set_face_mood(CalculatorLCDDisplay.FaceMood.VICTORIOUS)
	if victory_sparkles != null:
		victory_sparkles.restart()
		victory_sparkles.emitting = true


func _on_evaluation_failed(reason: String, _expr: String) -> void:
	_trigger_glitch(0.85)
	var gs: Node = get_node_or_null("/root/GameState")
	var reduced: bool = gs != null and bool(gs.get("reduce_shake"))
	if not reduced and error_sparks != null:
		error_sparks.restart()
		error_sparks.emitting = true
	if lcd_display != null and reason.begins_with("WRONG_VALUE"):
		lcd_display.set_face_mood(CalculatorLCDDisplay.FaceMood.SMUG)
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_error")


func _on_key_pressed_visual(key_id: String) -> void:
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_key_click")

	# Detect rapid button mashing for comedic reaction
	var now_sec: float = Time.get_ticks_msec() / 1000.0
	_recent_press_times.append(now_sec)
	while _recent_press_times.size() > 0 and now_sec - _recent_press_times[0] > 1.0:
		_recent_press_times.remove_at(0)
	if _recent_press_times.size() >= 6:
		if lcd_display != null:
			lcd_display.set_status("ERR: PERSONAL SPACE")
			lcd_display.set_face_mood(CalculatorLCDDisplay.FaceMood.ANGRY)
		_trigger_glitch(0.5)

	if not _key_nodes.has(key_id):
		return
	var node: Node3D = _key_nodes[key_id]
	var rest_y: float = _key_rest_y[key_id]
	node.position.y = rest_y
	var tween: Tween = create_tween()
	tween.tween_property(node, "position:y", rest_y - 0.008, 0.04).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "position:y", rest_y, 0.085).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
