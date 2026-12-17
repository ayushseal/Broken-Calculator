class_name AudioManagerNode
extends Node
## Offline procedural audio system with bus routing, polyphony, and voice-over-music ducking.

const SAMPLE_RATE: int = 22050

var _sfx_key: AudioStreamPlayer
var _sfx_chirp: AudioStreamPlayer
var _sfx_error: AudioStreamPlayer
var _sfx_victory: AudioStreamPlayer
var _sfx_cassette: AudioStreamPlayer
var _sfx_clock_tick: AudioStreamPlayer
var _voice_baba: AudioStreamPlayer
var _amb_fan: AudioStreamPlayer
var _music_player: AudioStreamPlayer
var _music_tension: AudioStreamPlayer
var _music_mood: StringName = &"calm"
var _music_tween: Tween = null


func _ready() -> void:
	_setup_players()
	_setup_ducking()
	if not DisplayServer.get_name().contains("headless"):
		_amb_fan.play()
		_music_player.play()


func _setup_players() -> void:
	_sfx_key = _make_player("SFXKey", &"SFX", 4, _gen_key_click())
	_sfx_chirp = _make_player("SFXChirp", &"SFX", 2, _gen_tone(980.0, 0.055, 0.22, false))
	_sfx_error = _make_player("SFXError", &"SFX", 2, _gen_error_buzz())
	_sfx_victory = _make_player("SFXVictory", &"SFX", 1, _gen_victory_chime())
	_sfx_cassette = _make_player("SFXCassette", &"SFX", 1, _gen_tone(190.0, 0.08, 0.3, true))
	_sfx_clock_tick = _make_player("SFXClockTick", &"Ambience", 1, _gen_tone(1600.0, 0.015, 0.10, false))
	_voice_baba = _make_player("VoiceBaba", &"Voice", 1, _gen_baba_ahem())
	_amb_fan = _make_player("AmbFan", &"Ambience", 1, _gen_fan_hum(), true)
	_amb_fan.volume_db = -14.0
	_music_player = _make_player("MusicTheme", &"Music", 1, _gen_nostalgic_loop(), true)
	_music_player.volume_db = -10.0
	_music_tension = _make_player("MusicTension", &"Music", 1, _gen_tension_loop(), true)
	_music_tension.volume_db = -40.0


func _make_player(node_name: String, bus_name: StringName, poly: int, stream: AudioStream, looping: bool = false) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = node_name
	p.bus = bus_name
	p.max_polyphony = poly
	if looping and stream is AudioStreamWAV:
		(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	p.stream = stream
	add_child(p)
	return p


func _setup_ducking() -> void:
	var music_idx: int = AudioServer.get_bus_index(&"Music")
	if music_idx == -1:
		return
	var duck := AudioEffectCompressor.new()
	duck.sidechain = &"Voice"
	duck.threshold = -28.0
	duck.ratio = 6.0
	duck.attack_us = 2000.0
	duck.release_ms = 380.0
	AudioServer.add_bus_effect(music_idx, duck)


func play_key_click() -> void:
	_sfx_key.pitch_scale = randf_range(0.94, 1.06)
	_sfx_key.play()


func play_lcd_chirp() -> void:
	_sfx_chirp.pitch_scale = randf_range(0.98, 1.04)
	_sfx_chirp.play()


func play_error() -> void:
	_sfx_error.play()


func play_victory() -> void:
	_sfx_victory.play()


func play_baba_reaction() -> void:
	_voice_baba.pitch_scale = randf_range(0.95, 1.03)
	_voice_baba.play()


func play_cassette_click() -> void:
	_sfx_cassette.play()


func play_clock_tick() -> void:
	_sfx_clock_tick.pitch_scale = randf_range(0.97, 1.03)
	_sfx_clock_tick.play()


func set_music_mood(mood: StringName, fade_sec: float = 1.2) -> void:
	if mood == _music_mood:
		return
	_music_mood = mood
	if DisplayServer.get_name().contains("headless"):
		return
	if not _music_tension.playing:
		_music_tension.play()
	if _music_tween != null and _music_tween.is_valid():
		_music_tween.kill()
	_music_tween = create_tween().set_parallel(true)
	if mood == &"exam":
		_music_tween.tween_property(_music_player, "volume_db", -40.0, fade_sec)
		_music_tween.tween_property(_music_tension, "volume_db", -10.0, fade_sec)
	else:
		_music_tween.tween_property(_music_player, "volume_db", -10.0, fade_sec)
		_music_tween.tween_property(_music_tension, "volume_db", -40.0, fade_sec)


func set_bus_volume(bus_name: StringName, slider01: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var gain: float = clampf(slider01, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, gain <= 0.0)
	if gain > 0.0:
		AudioServer.set_bus_volume_linear(idx, gain * gain)


func _gen_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i: int in range(samples.size()):
		var s: int = clampi(int(samples[i] * 32767.0), -32768, 32767)
		bytes.encode_s16(i * 2, s)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


func _gen_key_click() -> AudioStreamWAV:
	var count: int = int(SAMPLE_RATE * 0.035)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i: int in range(count):
		var t: float = float(i) / SAMPLE_RATE
		var env: float = exp(-t * 140.0)
		var click: float = sin(TAU * 1350.0 * t) * 0.6 + sin(TAU * 320.0 * t) * 0.4
		buf[i] = click * env * 0.55
	return _gen_wav(buf)


func _gen_tone(freq: float, dur: float, amp: float, is_square: bool) -> AudioStreamWAV:
	var count: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i: int in range(count):
		var t: float = float(i) / SAMPLE_RATE
		var env: float = exp(-t * (6.0 / dur))
		var wave: float = sin(TAU * freq * t)
		if is_square:
			wave = 1.0 if wave >= 0.0 else -1.0
		buf[i] = wave * env * amp
	return _gen_wav(buf)


func _gen_error_buzz() -> AudioStreamWAV:
	var count: int = int(SAMPLE_RATE * 0.24)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i: int in range(count):
		var t: float = float(i) / SAMPLE_RATE
		var freq: float = lerpf(210.0, 120.0, t / 0.24)
		var env: float = (1.0 - t / 0.24)
		var saw: float = fmod(t * freq, 1.0) * 2.0 - 1.0
		buf[i] = saw * env * 0.35
	return _gen_wav(buf)


func _gen_victory_chime() -> AudioStreamWAV:
	var notes: Array[float] = [523.25, 659.25, 783.99, 1046.5]
	var note_dur: float = 0.11
	var total: int = int(SAMPLE_RATE * note_dur * notes.size())
	var buf := PackedFloat32Array()
	buf.resize(total)
	for n_idx: int in range(notes.size()):
		var freq: float = notes[n_idx]
		var start_i: int = int(n_idx * note_dur * SAMPLE_RATE)
		var len_i: int = int(note_dur * SAMPLE_RATE)
		for j: int in range(len_i):
			var idx: int = start_i + j
			if idx >= total:
				break
			var t: float = float(j) / SAMPLE_RATE
			var env: float = exp(-t * 10.0)
			buf[idx] = sin(TAU * freq * t) * env * 0.35
	return _gen_wav(buf)


func _gen_baba_ahem() -> AudioStreamWAV:
	var count: int = int(SAMPLE_RATE * 0.18)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i: int in range(count):
		var t: float = float(i) / SAMPLE_RATE
		var env: float = sin(PI * clampf(t / 0.18, 0.0, 1.0))
		buf[i] = (sin(TAU * 155.0 * t) * 0.6 + sin(TAU * 230.0 * t) * 0.4) * env * 0.35
	return _gen_wav(buf)


func _gen_fan_hum() -> AudioStreamWAV:
	var dur: float = 1.0
	var count: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(count)
	for i: int in range(count):
		var t: float = float(i) / SAMPLE_RATE
		var pulse: float = 0.7 + 0.3 * sin(TAU * 3.0 * t)
		buf[i] = sin(TAU * 60.0 * t) * pulse * 0.12
	return _gen_wav(buf)


func _gen_nostalgic_loop() -> AudioStreamWAV:
	var dur: float = 2.0
	var count: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(count)
	# Warm Cmaj7-like drone (exact integer cycles in 2.0s for seamless loop)
	var freqs: Array[float] = [261.0, 329.0, 392.0, 494.0]
	for i: int in range(count):
		var t: float = float(i) / SAMPLE_RATE
		var sum: float = 0.0
		for f: float in freqs:
			sum += sin(TAU * f * t)
		buf[i] = (sum / freqs.size()) * 0.14
	return _gen_wav(buf)


func _gen_tension_loop() -> AudioStreamWAV:
	var dur: float = 2.0
	var count: int = int(SAMPLE_RATE * dur)
	var buf := PackedFloat32Array()
	buf.resize(count)
	# Minor suspended pulse (110Hz, 165Hz, 233Hz with 2Hz rhythmic pulse)
	var freqs: Array[float] = [110.0, 165.0, 233.0]
	for i: int in range(count):
		var t: float = float(i) / SAMPLE_RATE
		var pulse: float = 0.65 + 0.35 * sin(TAU * 2.0 * t)
		var sum: float = 0.0
		for f: float in freqs:
			sum += sin(TAU * f * t)
		buf[i] = (sum / freqs.size()) * pulse * 0.16
	return _gen_wav(buf)
