class_name CalculatorEngine
extends Node
## Evaluates physical keypad input through the active KeyMappingManager and emits LCD/reaction signals.

signal display_changed(display_text: String)
signal key_pressed_visual(key_id: String)
signal evaluation_succeeded(result_text: String, value: float)
signal evaluation_failed(reason: String, physical_expr: String)
signal calculator_quip(quip_text: String)

const MAX_INPUT_LENGTH: int = 18

var _buffer: String = ""
var _mapping: KeyMappingManager = KeyMappingManager.new()
var _target_value: float = 0.0
var _parser: ExpressionParser = ExpressionParser.new()
var _locked: bool = false
var _just_evaluated: bool = false


func configure(mapping: KeyMappingManager, target_value: float) -> void:
	_mapping = mapping if mapping != null else KeyMappingManager.new()
	_target_value = target_value
	clear()


func set_locked(locked: bool) -> void:
	_locked = locked


func get_display_text() -> String:
	if _buffer.is_empty():
		return "0"
	return _format_for_lcd(_buffer)


func get_raw_buffer() -> String:
	return _buffer


func press_key(key_id: String) -> void:
	if _locked:
		return
	key_pressed_visual.emit(key_id)

	match key_id:
		"C":
			clear()
		"BACK":
			backspace()
		"=":
			evaluate_current()
		"0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "+", "-", "*", "/", "(", ")":
			if _just_evaluated:
				_buffer = ""
				_just_evaluated = false
			if _buffer.length() >= MAX_INPUT_LENGTH:
				calculator_quip.emit("PERSONAL SPACE")
				return
			_buffer += key_id
			display_changed.emit(get_display_text())
		_:
			pass


func clear() -> void:
	_buffer = ""
	_just_evaluated = false
	display_changed.emit("0")


func backspace() -> void:
	if _just_evaluated:
		clear()
		return
	if _buffer.length() > 0:
		_buffer = _buffer.substr(0, _buffer.length() - 1)
	display_changed.emit(get_display_text())


func evaluate_current() -> void:
	if _buffer.is_empty():
		calculator_quip.emit("TRY AGAIN")
		evaluation_failed.emit("EMPTY", "")
		return

	var physical_expr: String = _buffer
	_just_evaluated = true
	var internal_expr: String = _mapping.translate_physical_to_internal(physical_expr)
	var result: ExpressionParser.ParseResult = _parser.evaluate(internal_expr)

	if not result.ok:
		var quip: String = "ERR"
		if result.error_code == ExpressionParser.ErrorCode.ERR_DIV_ZERO:
			quip = "DIV/0 LOL"
		else:
			quip = "HUMAN ERROR"
		calculator_quip.emit(quip)
		display_changed.emit(quip)
		evaluation_failed.emit(result.error_message, physical_expr)
		return

	var result_str: String = _format_number(result.value)
	display_changed.emit(result_str)

	if absf(result.value - _target_value) < 1e-4:
		calculator_quip.emit("ACCEPTABLE")
		evaluation_succeeded.emit(result_str, result.value)
	else:
		calculator_quip.emit("LOL (%s)" % result_str)
		evaluation_failed.emit("WRONG_VALUE:%s" % result_str, physical_expr)


func _format_for_lcd(raw: String) -> String:
	return raw.replace("*", "×").replace("/", "÷")


func _format_number(val: float) -> String:
	if absf(val - roundf(val)) < 1e-5:
		return str(int(roundf(val)))
	return "%.2f" % val
