# Headless AnimationTree state machine verification for HeirCharacter and BabaCharacter
# Run: godot --headless --path . --script res://tests/test_animation_states.gd
extends SceneTree

const HEIR_STATES: Array[StringName] = [&"idle", &"walk", &"run", &"inspect", &"confused", &"frustrated", &"celebrate"]
const BABA_STATES: Array[StringName] = [&"arms_crossed_idle", &"foot_tap", &"check_watch", &"head_shake", &"facepalm", &"approve", &"handover"]


func _initialize() -> void:
	var passed: int = 0
	var failed: int = 0

	var heir: Node = (load("res://scenes/characters/heir_character.tscn") as PackedScene).instantiate()
	var baba: Node = (load("res://scenes/characters/baba_character.tscn") as PackedScene).instantiate()
	root.add_child(heir)
	root.add_child(baba)
	await process_frame

	var r_heir: Array[int] = await _verify_rig(heir, HEIR_STATES, "Heir")
	passed += r_heir[0]
	failed += r_heir[1]

	var r_baba: Array[int] = await _verify_rig(baba, BABA_STATES, "Baba")
	passed += r_baba[0]
	failed += r_baba[1]

	heir.queue_free()
	baba.queue_free()
	await process_frame
	print("Animation State Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _verify_rig(rig: Node, states: Array[StringName], label: String) -> Array[int]:
	var p: int = 0
	var f: int = 0
	var ap: AnimationPlayer = rig.get_node("AnimationPlayer") as AnimationPlayer
	var at: AnimationTree = rig.get_node("AnimationTree") as AnimationTree
	var pb: AnimationNodeStateMachinePlayback = at.get("parameters/playback") as AnimationNodeStateMachinePlayback

	if at.active and pb != null:
		p += 1
	else:
		f += 1
		push_error("FAIL %s: AnimationTree inactive or playback null" % label)
		return [p, f]

	for st: StringName in states:
		if ap.has_animation(st):
			p += 1
		else:
			f += 1
			push_error("FAIL %s: missing animation %s" % [label, st])
		pb.travel(st)
		await create_timer(0.25).timeout
		if pb.get_current_node() == st:
			p += 1
		else:
			f += 1
			push_error("FAIL %s: travel(%s) reached %s" % [label, st, pb.get_current_node()])
	return [p, f]
