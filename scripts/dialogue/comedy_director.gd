class_name ComedyDirector
extends Node
## Cooldown-aware, context-sensitive comedy event director for Baba, TV, Dadu, and hidden gags.

signal comedy_line_triggered(line: String, baba_anim: StringName)

const IDLE_LINES: Array[String] = [
	"Baba: \"Should I bring tea, or are we finishing this today?\"",
	"Baba: \"The ceiling fan is turning faster than your mental arithmetic.\"",
	"Baba: \"In my time, we didn't even have a working '=' key.\"",
]

const IDLE_LINES_BN: Array[String] = [
	"বাবা: \"চা নিয়ে আসবো, নাকি আজকের মধ্যেই শেষ করবে?\"",
	"বাবা: \"সিলিং ফ্যানটা তোমার মাথার চেয়েও দ্রুত ঘুরছে।\"",
	"বাবা: \"আমাদের সময়ে তো '=' বোতামটাই ঠিকমতো কাজ করতো না!\"",
]

const TV_LINES: Array[String] = [
	"TV News: \"Breaking News: Vintage calculator requests a different operator.\"",
	"TV News: \"Live Bulletin: 100% chance of fatherly disappointment in the living room.\"",
	"Baba: \"No cricket on TV until you finish Dadu's test!\"",
]

const TV_LINES_BN: Array[String] = [
	"টিভি খবর: \"ব্রেকিং নিউজ: পুরোনো ক্যালকুলেটর নতুন অপারেটর দাবি করেছে।\"",
	"টিভি খবর: \"বসার ঘরে আজ শতভাগ বাবার হতাশার সম্ভাবনা।\"",
	"বাবা: \"দাদুর পরীক্ষা শেষ না হলে টিভিতে কোনো ক্রিকেট নয়!\"",
]

const CASSETTE_LINES: Array[String] = [
	"Dadu (Cassette): \"The labels on the keys are merely polite suggestions.\"",
	"Dadu (Cassette): \"A broken wire does not destroy truth. It merely translates it.\"",
	"Dadu (Cassette): \"If your father checks his watch, multiply with confidence.\"",
]

const CASSETTE_LINES_BN: Array[String] = [
	"দাদু (ক্যাসেট): \"বোতামের ওপরের লেখাগুলো শুধুই ভদ্রতার খাতিরে দেওয়া।\"",
	"দাদু (ক্যাসেট): \"তার ছিঁড়ে গেলে সত্যি হারায় না, শুধু রূপ বদলায়।\"",
	"দাদু (ক্যাসেট): \"বাবা ঘড়ি দেখলে আত্মবিশ্বাসের সাথে গুণ করে ফেলো।\"",
]

var _cooldowns: Dictionary[String, float] = {}
var _idle_elapsed: float = 0.0
var _tv_idx: int = 0
var _idle_idx: int = 0
var _enabled: bool = true


func set_enabled(enabled: bool) -> void:
	_enabled = enabled


func reset_idle_timer() -> void:
	_idle_elapsed = 0.0


func _process(delta: float) -> void:
	for k: String in _cooldowns.keys():
		_cooldowns[k] = maxf(0.0, _cooldowns[k] - delta)
		if _cooldowns[k] <= 0.0:
			_cooldowns.erase(k)

	if not _enabled:
		return
	_idle_elapsed += delta
	if _idle_elapsed >= 18.0 and not _cooldowns.has("idle_baba"):
		_idle_elapsed = 0.0
		_cooldowns["idle_baba"] = 22.0
		var pool: Array[String] = IDLE_LINES_BN if _get_lang() == "bn" else IDLE_LINES
		var line: String = pool[_idle_idx % pool.size()]
		_idle_idx += 1
		var anim: StringName = &"check_watch" if (_idle_idx % 2 == 0) else &"foot_tap"
		comedy_line_triggered.emit(line, anim)


func get_next_tv_line() -> String:
	var pool: Array[String] = TV_LINES_BN if _get_lang() == "bn" else TV_LINES
	var line: String = pool[_tv_idx % pool.size()]
	_tv_idx += 1
	return line


static func get_cassette_line(index: int, lang: String = "en") -> String:
	var pool: Array[String] = CASSETTE_LINES_BN if lang == "bn" else CASSETTE_LINES
	return pool[index % pool.size()]


func _get_lang() -> String:
	if not is_inside_tree():
		return "en"
	var gs: Node = get_node_or_null("/root/GameState")
	return str(gs.get("language")) if gs != null else "en"


func check_easter_egg_input(raw_buffer: String) -> String:
	if _cooldowns.has("easter_" + raw_buffer):
		return ""
	match raw_buffer:
		"404":
			_cooldowns["easter_404"] = 30.0
			return "Calculator: \"404 — Mathematical confidence not found.\""
		"007":
			_cooldowns["easter_007"] = 30.0
			return "Baba: \"Licensed to fail? Focus on the problem!\""
		"42":
			_cooldowns["easter_42"] = 30.0
			return "Dadu's Margin Note: \"42 is the answer to everything, except Baba's question.\""
		_:
			return ""
