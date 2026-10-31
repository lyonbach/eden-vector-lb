class_name SoundSystem
extends Node

var enabled: bool = true
var music: AudioStreamPlayer
var voices: Array[AudioStreamPlayer] = []
var sounds: Dictionary = {}
var track: String = ""
var voice_index: int = 0
var variants: Dictionary = {}
var counters: Dictionary = {}
var last_blast: int = -1000
var master_limiter: AudioEffectHardLimiter

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		enabled = false
		return
	music = AudioStreamPlayer.new()
	music.volume_db = -8.0
	add_child(music)
	music.finished.connect(func(): music.play() if enabled else null)
	master_limiter = AudioEffectHardLimiter.new(); master_limiter.ceiling_db = -1.0; master_limiter.release = 0.12
	AudioServer.add_bus_effect(0, master_limiter)
	for i in 18:
		var voice = AudioStreamPlayer.new()
		voice.volume_db = -12.0
		add_child(voice)
		voices.append(voice)
		voice.set_meta("group", "blast" if i < 6 else "weapon" if i < 12 else "ui")
	for key in ["pulse", "plasma", "magma", "microwave", "side_plasma", "hybrid", "radio", "laser", "side_pulse", "side_laser", "pickup", "impact", "explosion", "upgrade", "nova", "missile", "repair", "warning"]:
		sounds[key] = load("res://assets/audio/%s.wav" % key)
	for key in ["pulse", "explosion_small", "explosion_medium", "explosion_large", "explosion_boss"]:
		var files: Array = []
		for index in (2 if key in ["explosion_large", "explosion_boss"] else 3):
			files.append(load("res://assets/audio/%s_%d.wav" % [key, index + 1]))
		variants[key] = files
	set_track("menu")

func set_track(name: String) -> void:
	if name == track:
		return
	track = name
	if music == null:
		return
	music.stream = load("res://assets/audio/%s.wav" % name).duplicate()
	if music.stream is AudioStreamWAV:
		music.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		music.stream.loop_end = int(music.stream.get_length() * music.stream.mix_rate)
	if enabled:
		music.play()

func effect(name: String) -> void:
	if not enabled or (not sounds.has(name) and not variants.has(name)) or voices.is_empty():
		return
	var blast = name.begins_with("explosion") or name == "nova"
	if blast and not name in ["explosion_boss", "nova"]:
		if Time.get_ticks_msec() - last_blast < 45: return
		last_blast = Time.get_ticks_msec()
	var group = "blast" if blast else "weapon" if name in ["pulse", "laser", "plasma", "magma", "microwave", "side_pulse", "side_laser", "side_plasma", "hybrid", "missile"] else "ui"
	var pool = voices.filter(func(v): return v.get_meta("group") == group)
	var voice: AudioStreamPlayer = pool[voice_index % pool.size()]
	for candidate in pool:
		if not candidate.playing: voice = candidate; break
	voice_index += 1
	if variants.has(name):
		var index = int(counters.get(name, 0)); counters[name] = index + 1
		voice.stream = variants[name][index % variants[name].size()]
	else: voice.stream = sounds[name]
	voice.volume_db = -5.0 if name == "explosion_boss" else -7.0 if name == "nova" else -8.0 if name == "explosion_large" else -11.0 if blast else -20.0 if name in ["pickup", "side_pulse", "side_laser", "radio"] else -15.0
	voice.play()

func toggle() -> bool:
	if music == null:
		return false
	enabled = not enabled
	AudioServer.set_bus_mute(0, not enabled)
	if enabled and not music.playing:
		music.play()
	return enabled

func suspend(paused: bool) -> void:
	if music == null:
		return
	music.stream_paused = paused
	if paused:
		for voice in voices:
			voice.stop()

func stop_all() -> void:
	enabled = false
	if music != null:
		music.stream_paused = false; music.stop(); music.stream = null
	for voice in voices:
		voice.stream_paused = false; voice.stop(); voice.stream = null
	sounds.clear()
	variants.clear()

func _exit_tree() -> void:
	stop_all()
	if master_limiter != null:
		for index in range(AudioServer.get_bus_effect_count(0) - 1, -1, -1):
			if AudioServer.get_bus_effect(0, index) == master_limiter: AudioServer.remove_bus_effect(0, index)
		master_limiter = null
