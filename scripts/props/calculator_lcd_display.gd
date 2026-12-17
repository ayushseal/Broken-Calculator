class_name CalculatorLCDDisplay
extends Control
## Renders the olive segmented LCD screen with animated 16x16 pixel-art calculator expressions.

enum FaceMood {
	IDLE,
	BLINK,
	SMUG,
	CONFUSED,
	ANGRY,
	VICTORIOUS,
}

const LCD_BG := Color("#9BA88D")
const LCD_INK := Color("#1E2419")
const LCD_GHOST := Color("#8B987D")

const FACE_PATTERNS: Dictionary[int, Array] = {
	FaceMood.IDLE: [
		"....########....",
		"..##........##..",
		".#............#.",
		"#..............#",
		"#..###....###..#",
		"#..#.#....#.#..#",
		"#..###....###..#",
		"#..............#",
		"#..............#",
		"#......##......#",
		"#..............#",
		"#...########...#",
		".#............#.",
		"..##........##..",
		"....########....",
		"................",
	],
	FaceMood.BLINK: [
		"....########....",
		"..##........##..",
		".#............#.",
		"#..............#",
		"#..............#",
		"#..###....###..#",
		"#..............#",
		"#..............#",
		"#..............#",
		"#......##......#",
		"#..............#",
		"#...########...#",
		".#............#.",
		"..##........##..",
		"....########....",
		"................",
	],
	FaceMood.SMUG: [
		"....########....",
		"..##........##..",
		".#............#.",
		"#..###.........#",
		"#.........###..#",
		"#..##.....##...#",
		"#..............#",
		"#..............#",
		"#......##......#",
		"#..............#",
		"#...#......##..#",
		"#....#######...#",
		".#............#.",
		"..##........##..",
		"....########....",
		"................",
	],
	FaceMood.CONFUSED: [
		"....########....",
		"..##........##..",
		".#............#.",
		"#..###.........#",
		"#..#.#....###..#",
		"#..###....#.#..#",
		"#.........###..#",
		"#..............#",
		"#......##......#",
		"#..............#",
		"#....####......#",
		"#........##....#",
		".#............#.",
		"..##........##..",
		"....########....",
		"................",
	],
	FaceMood.ANGRY: [
		"....########....",
		"..##........##..",
		".#............#.",
		"#.##........##.#",
		"#...##....##...#",
		"#..##......##..#",
		"#..............#",
		"#......##......#",
		"#..............#",
		"#...########...#",
		"#..#.#.#.#.#...#",
		"#..............#",
		".#............#.",
		"..##........##..",
		"....########....",
		"................",
	],
	FaceMood.VICTORIOUS: [
		"....########....",
		"..##........##..",
		".#............#.",
		"#..............#",
		"#.############.#",
		"#.#...#..#...#.#",
		"#..###....###..#",
		"#..............#",
		"#......##......#",
		"#..#........#..#",
		"#...########...#",
		"#..............#",
		".#............#.",
		"..##........##..",
		"....########....",
		"................",
	],
}

@onready var bg_rect: ColorRect = $Background
@onready var face_rect: TextureRect = $HBox/FaceRect
@onready var status_label: Label = $HBox/RightVBox/StatusLabel
@onready var main_label: Label = $HBox/RightVBox/MainLabel

var _face_textures: Dictionary[int, ImageTexture] = {}
var _current_mood: FaceMood = FaceMood.IDLE
var _blink_timer: float = 2.5
var _is_blinking: bool = false


func _ready() -> void:
	bg_rect.color = LCD_BG
	status_label.add_theme_color_override("font_color", LCD_INK)
	main_label.add_theme_color_override("font_color", LCD_INK)
	_build_face_textures()
	set_face_mood(FaceMood.IDLE)


func _process(delta: float) -> void:
	if _current_mood != FaceMood.IDLE:
		return
	_blink_timer -= delta
	if _blink_timer <= 0.0:
		_is_blinking = not _is_blinking
		if _is_blinking:
			face_rect.texture = _face_textures[FaceMood.BLINK]
			_blink_timer = 0.14
		else:
			face_rect.texture = _face_textures[FaceMood.IDLE]
			_blink_timer = randf_range(2.2, 4.2)


func set_display(main_text: String, status_text: String = "") -> void:
	if main_label != null:
		main_label.text = main_text
	if status_label != null and not status_text.is_empty():
		status_label.text = status_text


func set_status(status_text: String) -> void:
	if status_label != null:
		status_label.text = status_text


func set_face_mood(mood: FaceMood) -> void:
	_current_mood = mood
	_is_blinking = false
	if face_rect != null and _face_textures.has(mood):
		face_rect.texture = _face_textures[mood]


func _build_face_textures() -> void:
	for mood_key: int in FACE_PATTERNS.keys():
		var rows: Array = FACE_PATTERNS[mood_key]
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for y: int in range(16):
			var row_str: String = str(rows[y])
			for x: int in range(16):
				var ch: String = row_str.substr(x, 1)
				if ch == "#":
					img.set_pixel(x, y, LCD_INK)
				else:
					img.set_pixel(x, y, Color(LCD_GHOST.r, LCD_GHOST.g, LCD_GHOST.b, 0.25))
		_face_textures[mood_key] = ImageTexture.create_from_image(img)
