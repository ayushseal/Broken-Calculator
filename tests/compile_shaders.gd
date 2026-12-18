# Headless shader compile check
# Run: godot --headless --path . --script res://tests/compile_shaders.gd
extends SceneTree

const SHADERS: Array[String] = [
	"res://assets/shaders/interior_paint.gdshader",
	"res://assets/shaders/worn_plastic.gdshader",
	"res://assets/shaders/lcd_screen.gdshader",
]


func _initialize() -> void:
	var failed: int = 0
	var passed: int = 0
	for path: String in SHADERS:
		var sh: Shader = load(path) as Shader
		if sh != null and not sh.code.is_empty():
			passed += 1
		else:
			failed += 1
			push_error("FAIL shader load: %s" % path)
	print("Shader Check Results: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
