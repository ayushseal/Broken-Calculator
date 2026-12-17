class_name DialogueCatalogue
extends RefCounted
## Locally authored, bilingual (English / Bengali) context-sensitive dialogue catalogue.

const WIN_LINES: Array[String] = [
	"Baba: \"Acceptable. Your grandfather would have been mildly impressed.\"",
	"Baba: \"Hmm. Not terrible. Maybe the Casio is not a complete waste of money.\"",
	"Baba: \"Two in a row? Don't let it get to your head.\"",
]

const WIN_LINES_BN: Array[String] = [
	"বাবা: \"মন্দ না। দাদু থাকলে হয়তো একটু খুশি হতেন।\"",
	"বাবা: \"হুঁ। ক্যাসিও কেনাটা তাহলে একেবারে জলে যাবে না।\"",
	"বাবা: \"পরপর দুটো? বেশি ওড়ার দরকার নেই।\"",
]

const FAIL_LINES: Array[String] = [
	"Baba: \"Dadu managed this with one hand.\"",
	"Baba: \"The calculator is broken, but apparently so is your mathematics.\"",
	"Baba: \"Your father is reconsidering the purchase.\"",
]

const FAIL_LINES_BN: Array[String] = [
	"বাবা: \"দাদু তো এটা এক হাতেই করতেন!\"",
	"বাবা: \"ক্যালকুলেটরটা ভাঙা ঠিকই, তবে তোমার অঙ্কটাও সুবিধের নয়।\"",
	"বাবা: \"আমি নতুন ক্যাসিও কেনার কথাটা আবার ভাবছি।\"",
]

const REPEATED_FAIL_LINES: Array[String] = [
	"Baba: \"Would you like me to call your mathematics teacher?\"",
	"Baba: \"Your grandfather used this for forty years.\"",
	"Baba: \"Even the battery is disappointed.\"",
]

const REPEATED_FAIL_LINES_BN: Array[String] = [
	"বাবা: \"তোমার অঙ্কের স্যারকে কি ফোন করবো?\"",
	"বাবা: \"দাদু চল্লিশ বছর ধরে এটা চালিয়েছেন।\"",
	"বাবা: \"ব্যাটারিটা পর্যন্ত হতাশ হয়ে গেছে।\"",
]

const OUT_OF_ATTEMPTS_LINE: String = "Baba: \"Enough! Clear the desk and start over before I lock the Casio in the cupboard.\""
const OUT_OF_ATTEMPTS_LINE_BN: String = "বাবা: \"ব্যস! সব মুছে আবার শুরু করো, নইলে ক্যাসিও আলমারিতে তুলে রাখবো।\""


static func get_win_line(streak: int, lang: String = "en") -> String:
	var pool: Array[String] = WIN_LINES_BN if lang == "bn" else WIN_LINES
	var idx: int = clampi(streak - 1, 0, pool.size() - 1)
	return pool[idx]


static func get_failure_line(consecutive_failures: int, reason: String, lang: String = "en") -> String:
	if reason.contains("Division by zero"):
		return "বাবা: \"শূন্য দিয়ে ভাগ? ঘরটা কি উড়িয়ে দেবে নাকি?\"" if lang == "bn" else "Baba: \"Dividing by zero? Are you trying to blow up the living room?\""
	if not reason.begins_with("WRONG_VALUE") and not reason.is_empty():
		return "বাবা: \"আগে ঠিক করে চিহ্ন বসাও! পরপর দুটো চিহ্ন দিলে অঙ্ক হয় না।\"" if lang == "bn" else "Baba: \"Check your syntax! Even broken wires can't evaluate broken operators.\""
	if consecutive_failures >= 3:
		var r_pool: Array[String] = REPEATED_FAIL_LINES_BN if lang == "bn" else REPEATED_FAIL_LINES
		var r_idx: int = (consecutive_failures - 3) % r_pool.size()
		return r_pool[r_idx]
	var pool: Array[String] = FAIL_LINES_BN if lang == "bn" else FAIL_LINES
	var idx: int = (maxi(1, consecutive_failures) - 1) % pool.size()
	return pool[idx]


static func get_out_of_attempts_line(lang: String = "en") -> String:
	return OUT_OF_ATTEMPTS_LINE_BN if lang == "bn" else OUT_OF_ATTEMPTS_LINE
