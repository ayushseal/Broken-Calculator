class_name PlayerController
extends CharacterBody3D
## Third-person greybox player controller with SpringArm3D orbit camera and interaction scanning.

signal prompt_changed(prompt_text: String)
signal interacted_with(interactable: Interactable)

@export var walk_speed: float = 4.2
@export var sprint_speed: float = 6.5
@export var mouse_sensitivity: float = 0.0025
@export var camera_min_pitch_deg: float = -55.0
@export var camera_max_pitch_deg: float = 30.0

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var visual_mesh: Node3D = $VisualMesh
@onready var interact_area: Area3D = $InteractArea

var _yaw: float = 0.0
var _pitch: float = deg_to_rad(-18.0)
var _exploration_active: bool = true
var _is_orbiting: bool = false
var _gravity: float = 9.8
var _current_target: Interactable = null


func _ready() -> void:
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	add_to_group("player")
	camera_pivot.rotation = Vector3(_pitch, _yaw, 0.0)


func set_exploration_active(active: bool) -> void:
	_exploration_active = active
	if active:
		camera.make_current()
	else:
		_is_orbiting = false
		velocity = Vector3.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if not _exploration_active:
		return

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_is_orbiting = mb.pressed
	elif event is InputEventMouseMotion and _is_orbiting:
		var mm := event as InputEventMouseMotion
		_yaw -= mm.relative.x * mouse_sensitivity
		_pitch = clampf(
			_pitch - mm.relative.y * mouse_sensitivity,
			deg_to_rad(camera_min_pitch_deg),
			deg_to_rad(camera_max_pitch_deg)
		)
		camera_pivot.rotation = Vector3(_pitch, _yaw, 0.0)

	if event.is_action_pressed("interact") and _current_target != null:
		if visual_mesh.has_method("play_reaction"):
			visual_mesh.call("play_reaction", &"inspect", 0.75)
		_current_target.trigger(self)
		interacted_with.emit(_current_target)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	if _exploration_active:
		var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		var cam_basis: Basis = Basis(Vector3.UP, _yaw)
		var move_dir: Vector3 = (cam_basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
		var sprinting: bool = Input.is_action_pressed("sprint")
		var speed: float = sprint_speed if sprinting else walk_speed

		if move_dir.length_squared() > 0.001:
			velocity.x = move_dir.x * speed
			velocity.z = move_dir.z * speed
			var target_angle: float = atan2(move_dir.x, move_dir.z)
			visual_mesh.rotation.y = lerp_angle(visual_mesh.rotation.y, target_angle, 1.0 - exp(-12.0 * delta))
		else:
			velocity.x = move_toward(velocity.x, 0.0, speed * 10.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, speed * 10.0 * delta)

		if visual_mesh.has_method("set_locomotion"):
			var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
			visual_mesh.call("set_locomotion", horiz_speed, sprinting)

		_update_interactable_target()
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		if visual_mesh.has_method("set_locomotion"):
			visual_mesh.call("set_locomotion", 0.0, false)

	move_and_slide()


func _update_interactable_target() -> void:
	var areas: Array[Area3D] = interact_area.get_overlapping_areas()
	var best: Interactable = null
	var best_dist: float = INF
	for a: Area3D in areas:
		if a is Interactable:
			var d: float = global_position.distance_squared_to(a.global_position)
			if d < best_dist:
				best_dist = d
				best = a as Interactable

	if best != _current_target:
		_current_target = best
		if _current_target != null:
			prompt_changed.emit("[E] %s" % _current_target.prompt_text)
		else:
			prompt_changed.emit("")
