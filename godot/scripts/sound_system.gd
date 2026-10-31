class_name SoundSystem
extends Node

var enabled: bool = true
var music: AudioStreamPlayer
var voices: Array[AudioStreamPlayer] = []
var sounds: Dictionary = {}
var track: String = ""
var voice_index: int = 0

func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		enabled = false
		return
	music = AudioStreamPlayer.new()
	music.volume_db = -13.0
	add_child(music)
	music.finished.connect(func(): music.play() if enabled else null)
	for i in 12:
		var voice = AudioStreamPlayer.new()
		voice.volume_db = -12.0
		add_child(voice)
		voices.append(voice)
	for key in ["pulse", "laser", "side_pulse", "side_laser", "pickup", "impact", "explosion", "upgrade", "nova", "missile", "repair", "warning"]:
		sounds[key] = load("res://assets/audio/%s.wav" % key)
	set_track("menu")

func set_track(name: String) -> void:
	if name == track:
		return
	track = name
	if music == null:
		return
	music.stream = load("res://assets/audio/%s.wav" % name)
	if enabled:
		music.play()

func effect(name: String) -> void:
	if not enabled or not sounds.has(name) or voices.is_empty():
		return
	var voice = voices[voice_index % voices.size()]
	voice_index += 1
	voice.stream = sounds[name]
	voice.volume_db = -22.0 if name in ["pulse", "side_pulse", "side_laser"] else -16.0 if name == "pickup" else -12.0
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

func _exit_tree() -> void:
	if music != null:
		music.stop(); music.stream = null
	for voice in voices:
		voice.stop(); voice.stream = null
	sounds.clear()
