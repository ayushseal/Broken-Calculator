class_name OpeningCinematic
extends Node
## Skippable opening sequence introducing Baba, the Casio fx-991CW, and Dadu's broken calculator.

signal cinematic_finished()

var _is_playing: bool = false
var _cam: Camera3D = null
var _hud: GameHUD = null
var _player: PlayerController = null
var _baba: Node3D = null
var _calc: Node3D = null
var _casio: Node3D = null


func start(parent_scene: Node3D, hud: GameHUD, player: PlayerController, baba: Node3D, calc: Node3D, casio: Node3D) -> void:
	_hud = hud
	_player = player
	_baba = baba
	_calc = calc
	_casio = casio
	_is_playing = true

	_player.set_exploration_active(false)
	_cam = Camera3D.new()
	_cam.fov = 48.0
	parent_scene.add_child(_cam)
	_cam.make_current()

	_run_sequence()


func _unhandled_input(event: InputEvent) -> void:
	if not _is_playing:
		return
	if event.is_action_pressed("cancel") or event.is_action_pressed("interact") or (event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_SPACE):
		_finish()
		get_viewport().set_input_as_handled()


func _run_sequence() -> void:
	_hud.set_prompt("Press [Space] or [Esc] to Skip Intro")

	# Beat 1: Baba & the coveted Casio fx-991CW
	var casio_pos: Vector3 = _casio.global_position
	_cam.global_position = casio_pos + Vector3(0.6, 0.55, 1.45)
	_cam.look_at(casio_pos + Vector3(0.0, 0.05, 0.0), Vector3.UP)
	_hud.set_dialogue("Baba: \"Look closely. A brand-new Casio fx-991CW. All yours...\"")
	if _baba.has_method("play_reaction"):
		_baba.call("play_reaction", &"handover", 1.8)
	await get_tree().create_timer(2.0).timeout
	if not _is_playing or not is_inside_tree():
		return

	# Beat 2: Baba pulls back
	var baba_pos: Vector3 = _baba.global_position
	_cam.global_position = baba_pos + Vector3(-0.6, 1.65, 1.8)
	_cam.look_at(baba_pos + Vector3(0.0, 1.35, 0.0), Vector3.UP)
	_hud.set_dialogue("Baba: \"...IF you prove you can survive Dadu's old calculator first!\"")
	if _baba.has_method("play_reaction"):
		_baba.call("play_reaction", &"head_shake", 1.4)
	await get_tree().create_timer(2.0).timeout
	if not _is_playing or not is_inside_tree():
		return

	# Beat 3: Dramatic close-up on Dadu's Calculator
	var calc_pos: Vector3 = _calc.global_position
	_cam.global_position = calc_pos + Vector3(0.18, 0.24, 0.30)
	_cam.look_at(calc_pos + Vector3(0.0, 0.02, -0.04), Vector3.UP)
	_hud.set_dialogue("The Calculator: *smug electrical hum*")
	var am: Node = get_node_or_null("/root/AudioManager")
	if am != null:
		am.call("play_lcd_chirp")
	await get_tree().create_timer(1.8).timeout
	if not _is_playing or not is_inside_tree():
		return

	_finish()


func _finish() -> void:
	if not _is_playing:
		return
	_is_playing = false
	if is_instance_valid(_cam):
		_cam.queue_free()
		_cam = null
	_hud.set_prompt("")
	_player.set_exploration_active(true)
	cinematic_finished.emit()
