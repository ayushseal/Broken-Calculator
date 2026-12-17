class_name KeyMappingManager
extends RefCounted
## Manages deterministic 1-to-1 physical-to-internal key mappings for the broken calculator.

const DIGITS: Array[String] = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
const OPERATORS: Array[String] = ["+", "-", "*", "/"]

var digit_map: Dictionary[String, String] = {}
var op_map: Dictionary[String, String] = {}
var reverse_digit_map: Dictionary[String, String] = {}
var reverse_op_map: Dictionary[String, String] = {}


func _init() -> void:
	reset_identity()


func reset_identity() -> void:
	digit_map.clear()
	op_map.clear()
	reverse_digit_map.clear()
	reverse_op_map.clear()
	for d: String in DIGITS:
		digit_map[d] = d
		reverse_digit_map[d] = d
	for op: String in OPERATORS:
		op_map[op] = op
		reverse_op_map[op] = op


func set_explicit_mapping(new_digit_map: Dictionary[String, String], new_op_map: Dictionary[String, String]) -> void:
	digit_map = new_digit_map.duplicate()
	op_map = new_op_map.duplicate()
	_rebuild_reverse_maps()


func generate_mapping(rng: RandomNumberGenerator, swap_digits: int, swap_ops: int) -> void:
	reset_identity()
	_shuffle_subset(DIGITS, digit_map, rng, clampi(swap_digits, 0, DIGITS.size()))
	_shuffle_subset(OPERATORS, op_map, rng, clampi(swap_ops, 0, OPERATORS.size()))
	_rebuild_reverse_maps()


func _shuffle_subset(keys: Array[String], target_map: Dictionary[String, String], rng: RandomNumberGenerator, count: int) -> void:
	if count < 2:
		return
	var pool: Array[String] = keys.duplicate()
	for i: int in range(pool.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: String = pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	var chosen: Array[String] = []
	for idx: int in range(count):
		chosen.append(pool[idx])
	# Rotate chosen keys by 1 so every chosen key maps to a different key (derangement).
	for idx: int in range(chosen.size()):
		var phys: String = chosen[idx]
		var internal: String = chosen[(idx + 1) % chosen.size()]
		target_map[phys] = internal


func _rebuild_reverse_maps() -> void:
	reverse_digit_map.clear()
	reverse_op_map.clear()
	for phys: String in digit_map.keys():
		var internal: String = digit_map[phys]
		reverse_digit_map[internal] = phys
	for phys: String in op_map.keys():
		var internal: String = op_map[phys]
		reverse_op_map[internal] = phys


func map_physical_char(ch: String) -> String:
	if digit_map.has(ch):
		return digit_map[ch]
	if op_map.has(ch):
		return op_map[ch]
	return ch


func map_internal_char(ch: String) -> String:
	if reverse_digit_map.has(ch):
		return reverse_digit_map[ch]
	if reverse_op_map.has(ch):
		return reverse_op_map[ch]
	return ch


func translate_physical_to_internal(physical_expr: String) -> String:
	var out: String = ""
	for i: int in range(physical_expr.length()):
		var ch: String = physical_expr.substr(i, 1)
		out += map_physical_char(ch)
	return out


func translate_internal_to_physical(internal_expr: String) -> String:
	var out: String = ""
	for i: int in range(internal_expr.length()):
		var ch: String = internal_expr.substr(i, 1)
		out += map_internal_char(ch)
	return out


func is_valid_bijection() -> bool:
	return _is_bijection(DIGITS, digit_map) and _is_bijection(OPERATORS, op_map)


func _is_bijection(expected_keys: Array[String], mapping: Dictionary[String, String]) -> bool:
	if mapping.size() != expected_keys.size():
		return false
	var seen_values: Dictionary[String, bool] = {}
	for k: String in expected_keys:
		if not mapping.has(k):
			return false
		var v: String = mapping[k]
		if not expected_keys.has(v):
			return false
		if seen_values.has(v):
			return false
		seen_values[v] = true
	return true
